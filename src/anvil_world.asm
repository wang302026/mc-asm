.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 - Anvil region bridge: World <-> Region (.mca) chunk persistence
#
# Combines chunkio.asm MCAS v1 snapshots with region.asm Anvil containers:
#   save_chunk: world_save_chunk_snapshot -> optional zlib/gzip compress ->
#               region_set_chunk(region, cx, cz, payload, len, compression)
#   load_chunk: region_get_chunk -> world_load_chunk_snapshot -> LevelChunk*
#   save_all:   iterate World chunks whose (cx>>5,cz>>5) equals region(rx,rz)
#   load_all:   scan region location table (1024 slots) and load each chunk
#
# Compression:
#   1 = gzip (gzip_compress_stored), 2 = zlib (zlib_compress_stored),
#   3 = raw MCAS snapshot (no wrapper). Stored-block DEFLATE is used.
#
# Static scratch buffers are safe for the single-threaded server:
#   aw_scratch: 640,000 bytes (MCAS max snapshot)
#   aw_comp:    640,200 bytes (stored-block wrapper overhead)
#
# API:
#   anvil_world_save_chunk(rdi=world, rsi=region, edx=cx, ecx=cz,
#                          r8d=compression) -> eax 1/0
#   anvil_world_load_chunk(rdi=world, rsi=region, edx=cx, ecx=cz)
#                          -> rax LevelChunk* or 0
#   anvil_world_save_all(rdi=world, rsi=region, edx=compression)
#                          -> eax chunks saved
#   anvil_world_load_all(rdi=world, rsi=region) -> eax chunks loaded
# ---------------------------------------------------------------------------

.equ AW_SCRATCH_CAP, 640000
.equ AW_COMP_CAP, 640200
.equ RG_BUF, 0
.equ RG_RX, 16
.equ RG_RZ, 20

.section .bss
.align 16
aw_scratch: .skip AW_SCRATCH_CAP
aw_comp:    .skip AW_COMP_CAP

.section .text

# ---------------------------------------------------------------
# anvil_world_save_chunk(rdi=world, rsi=region, edx=cx, ecx=cz,
#                        r8d=compression) -> eax 1/0
# stack locals: 0 payload ptr, 8 payload len
# ---------------------------------------------------------------
.global anvil_world_save_chunk
.type anvil_world_save_chunk, @function
anvil_world_save_chunk:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24
    mov     rbx, rdi               # world
    mov     r12, rsi               # region
    mov     r13d, edx              # cx
    mov     r14d, ecx              # cz
    mov     r15d, r8d              # compression
    test    rbx, rbx
    jz      .Laws_fail
    test    r12, r12
    jz      .Laws_fail
    cmp     r15d, 1
    jb      .Laws_fail
    cmp     r15d, 3
    ja      .Laws_fail
    # snapshot into aw_scratch
    mov     rdi, rbx
    mov     esi, r13d
    mov     edx, r14d
    lea     rcx, [rip + aw_scratch]
    mov     r8d, AW_SCRATCH_CAP
    call    world_save_chunk_snapshot
    test    rdx, rdx
    jz      .Laws_fail
    test    rax, rax
    jz      .Laws_fail
    mov     qword ptr [rsp + 8], rax   # snapshot len
    # choose encoding
    cmp     r15d, 3
    je      .Laws_raw
    cmp     r15d, 2
    je      .Laws_zlib
    # gzip
    lea     rdi, [rip + aw_scratch]
    mov     rsi, qword ptr [rsp + 8]
    lea     rdx, [rip + aw_comp]
    mov     ecx, AW_COMP_CAP
    call    gzip_compress_stored
    test    rax, rax
    jz      .Laws_fail
    mov     qword ptr [rsp + 8], rax
    lea     rax, [rip + aw_comp]
    mov     qword ptr [rsp + 0], rax
    jmp     .Laws_store
.Laws_zlib:
    lea     rdi, [rip + aw_scratch]
    mov     rsi, qword ptr [rsp + 8]
    lea     rdx, [rip + aw_comp]
    mov     ecx, AW_COMP_CAP
    call    zlib_compress_stored
    test    rax, rax
    jz      .Laws_fail
    mov     qword ptr [rsp + 8], rax
    lea     rax, [rip + aw_comp]
    mov     qword ptr [rsp + 0], rax
    jmp     .Laws_store
.Laws_raw:
    lea     rax, [rip + aw_scratch]
    mov     qword ptr [rsp + 0], rax
.Laws_store:
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, r14d
    mov     rcx, qword ptr [rsp + 0]
    mov     r8, qword ptr [rsp + 8]
    mov     r9d, r15d
    call    region_set_chunk
    jmp     .Laws_ret
.Laws_fail:
    xor     eax, eax
.Laws_ret:
    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# anvil_world_load_chunk(rdi=world, rsi=region, edx=cx, ecx=cz)
#                        -> rax LevelChunk* or 0
# ---------------------------------------------------------------
.global anvil_world_load_chunk
.type anvil_world_load_chunk, @function
anvil_world_load_chunk:
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi               # world
    mov     r12, rsi               # region
    mov     r13d, edx
    mov     r14d, ecx
    test    rbx, rbx
    jz      .Lawl_fail
    test    r12, r12
    jz      .Lawl_fail
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, r14d
    lea     rcx, [rip + aw_scratch]
    mov     r8d, AW_SCRATCH_CAP
    call    region_get_chunk
    test    rax, rax
    jle     .Lawl_fail
    mov     rdx, rax               # len
    mov     rdi, rbx
    lea     rsi, [rip + aw_scratch]
    call    world_load_chunk_snapshot
    test    rax, rax
    jz      .Lawl_fail
    jmp     .Lawl_ret
.Lawl_fail:
    xor     eax, eax
.Lawl_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# anvil_world_save_all(rdi=world, rsi=region, edx=compression)
#                      -> eax chunks saved
# stack locals: 0 cx, 4 cz, 8 count, 12 compression
# ---------------------------------------------------------------
.global anvil_world_save_all
.type anvil_world_save_all, @function
anvil_world_save_all:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 32
    mov     rbx, rdi               # world
    mov     r12, rsi               # region
    mov     dword ptr [rsp + 12], edx
    mov     dword ptr [rsp + 8], 0 # count
    xor     r13d, r13d             # index
    test    rbx, rbx
    jz      .Lawsa_done
    test    r12, r12
    jz      .Lawsa_done
    mov     rdi, rbx
    call    world_chunk_count
    mov     r14d, eax              # total
.Lawsa_loop:
    cmp     r13d, r14d
    jae     .Lawsa_done
    mov     rdi, rbx
    mov     esi, r13d
    call    world_chunk_at
    test    rax, rax
    jz      .Lawsa_next
    mov     ecx, dword ptr [rax + 0]   # cx
    mov     edx, dword ptr [rax + 4]   # cz
    # region match: (cx>>5)==regionX && (cz>>5)==regionZ
    mov     eax, ecx
    sar     eax, 5
    cmp     eax, dword ptr [r12 + RG_RX]
    jne     .Lawsa_next
    mov     eax, edx
    sar     eax, 5
    cmp     eax, dword ptr [r12 + RG_RZ]
    jne     .Lawsa_next
    mov     dword ptr [rsp + 0], ecx
    mov     dword ptr [rsp + 4], edx
    mov     rdi, rbx
    mov     rsi, r12
    mov     edx, dword ptr [rsp + 0]
    mov     ecx, dword ptr [rsp + 4]
    mov     r8d, dword ptr [rsp + 12]
    call    anvil_world_save_chunk
    test    eax, eax
    jz      .Lawsa_next
    inc     dword ptr [rsp + 8]
.Lawsa_next:
    inc     r13d
    jmp     .Lawsa_loop
.Lawsa_done:
    mov     eax, dword ptr [rsp + 8]
    add     rsp, 32
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------
# anvil_world_load_all(rdi=world, rsi=region) -> eax chunks loaded
# stack locals: 0 cx, 4 cz, 8 count, 12 czBase
# ---------------------------------------------------------------
.global anvil_world_load_all
.type anvil_world_load_all, @function
anvil_world_load_all:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 32
    mov     rbx, rdi               # world
    mov     r12, rsi               # region
    mov     dword ptr [rsp + 8], 0
    test    rbx, rbx
    jz      .Lawla_done
    test    r12, r12
    jz      .Lawla_done
    mov     rax, qword ptr [r12 + RG_BUF]
    test    rax, rax
    jz      .Lawla_done
    mov     r13d, dword ptr [r12 + RG_RX]
    shl     r13d, 5                # cx base
    mov     r14d, dword ptr [r12 + RG_RZ]
    shl     r14d, 5                # cz base
    xor     r15d, r15d             # idx 0..1023
.Lawla_loop:
    cmp     r15d, 1024
    jae     .Lawla_done
    mov     rax, qword ptr [r12 + RG_BUF]
    mov     eax, dword ptr [rax + r15*4]
    bswap   eax
    test    eax, eax
    jz      .Lawla_next
    # cx = base + (idx & 31), cz = base + (idx >> 5)
    mov     ecx, r15d
    and     ecx, 31
    add     ecx, r13d
    mov     edx, r15d
    shr     edx, 5
    add     edx, r14d
    mov     dword ptr [rsp + 0], ecx
    mov     dword ptr [rsp + 4], edx
    mov     rdi, rbx
    mov     rsi, r12
    mov     edx, dword ptr [rsp + 0]
    mov     ecx, dword ptr [rsp + 4]
    call    anvil_world_load_chunk
    test    rax, rax
    jz      .Lawla_next
    inc     dword ptr [rsp + 8]
.Lawla_next:
    inc     r15d
    jmp     .Lawla_loop
.Lawla_done:
    mov     eax, dword ptr [rsp + 8]
    add     rsp, 32
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
