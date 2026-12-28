.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 13 - Anvil region file (.mca) container: read, write, compact
#
# Region (32 bytes, arena):
#   +0  qword buffer (8192-byte header + usedSectors*4096 payload)
#   +8  dword usedSectors (starts at 2: location + timestamp tables)
#   +12 dword totalSectors (allocated capacity)
#   +16 dword regionX      +20 dword regionZ
#   +24 qword lastTimestamp
#
# Layout follows Anvil:
#   4096-byte location table: BE u32 per chunk, hi24 = sector offset,
#     lo8 = sector count (sector 0/1 are the two header tables).
#   4096-byte timestamp table: BE u32 unix seconds.
#   chunk sector: BE u32 length-including-compression-byte, 1 compression
#     byte (1=gzip, 2=zlib, 3=uncompressed), payload.
#   entry index = (cx & 31) + ((cz & 31) << 5).
#
# API:
#   region_create(edi=rx, esi=rz) -> rax Region* or 0
#   region_from_bytes(rdi=buf, rsi=len) -> rax Region* or 0
#   region_buffer(rdi=region) -> rax buffer
#   region_byte_size(rdi=region) -> eax usedSectors*4096
#   region_sector_count(rdi=region) -> eax usedSectors
#   region_has_chunk(rdi=region, esi=cx, edx=cz) -> eax 0/1
#   region_chunk_info(rdi=region, esi=cx, edx=cz, rcx=outInfo16) -> eax 1/0
#       outInfo: +0 compression dword, +4 storedLen dword,
#                +8 sectorOffset dword, +12 sectorCount dword
#   region_set_chunk(rdi=region, esi=cx, edx=cz, rcx=payload, r8=len,
#                    r9d=compression 1..3) -> eax 1/0
#   region_get_chunk(rdi=region, esi=cx, edx=cz, rcx=out, r8=cap)
#       -> rax outputLen or -1
#   region_remove_chunk(rdi=region, esi=cx, edx=cz) -> eax 1 removed / 0
#   region_compact(rdi=region) -> eax usedSectors or 0
#   region_serialize(rdi=region, rsi=out, rdx=cap) -> rax bytes, rdx ok
# ---------------------------------------------------------------------------

.equ RG_BUF, 0
.equ RG_USED, 8
.equ RG_TOTAL, 12
.equ RG_RX, 16
.equ RG_RZ, 20
.equ RG_TIME, 24
.equ RG_SIZE, 32
.equ RG_INIT_SECTORS, 18
.equ RG_MAX_BYTES, 134217728

.section .rodata
.align 4
rg_magic_unused: .long 0

.section .text

# ---------------------------------------------------------------
# region_create(edi=rx, esi=rz) -> rax Region* or 0
# ---------------------------------------------------------------
.global region_create
.type region_create, @function
region_create:
    push    rbx
    push    r12
    push    r13
    mov     r12d, edi
    mov     r13d, esi
    mov     edi, RG_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lrgc_fail
    mov     rbx, rax
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, RG_SIZE
    call    rt_memset
    mov     edi, RG_INIT_SECTORS * 4096
    call    rt_alloc
    test    rax, rax
    jz      .Lrgc_fail
    mov     qword ptr [rbx + RG_BUF], rax
    mov     rdi, rax
    xor     esi, esi
    mov     edx, RG_INIT_SECTORS * 4096
    call    rt_memset
    mov     dword ptr [rbx + RG_USED], 2
    mov     dword ptr [rbx + RG_TOTAL], RG_INIT_SECTORS
    mov     dword ptr [rbx + RG_RX], r12d
    mov     dword ptr [rbx + RG_RZ], r13d
    mov     rax, rbx
    jmp     .Lrgc_ret
.Lrgc_fail:
    xor     eax, eax
.Lrgc_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# region_from_bytes(rdi=buf, rsi=len) -> rax Region* or 0
# Copies an on-disk .mca image into a fresh arena-backed Region.
# ---------------------------------------------------------------
.global region_from_bytes
.type region_from_bytes, @function
region_from_bytes:
    push    rbx
    push    r12
    push    r13
    mov     r12, rdi
    mov     r13, rsi
    cmp     r13, 8192
    jb      .Lrgfb_fail
    mov     rax, r13
    and     rax, 4095
    jnz     .Lrgfb_fail
    cmp     r13, RG_MAX_BYTES
    ja      .Lrgfb_fail
    mov     edi, RG_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lrgfb_fail
    mov     rbx, rax
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, RG_SIZE
    call    rt_memset
    mov     rdi, r13
    call    rt_alloc
    test    rax, rax
    jz      .Lrgfb_fail
    mov     qword ptr [rbx + RG_BUF], rax
    mov     rdi, rax
    mov     rsi, r12
    mov     rdx, r13
    call    rt_memcpy
    mov     rax, r13
    shr     rax, 12
    cmp     eax, 2
    jb      .Lrgfb_fail
    mov     dword ptr [rbx + RG_USED], eax
    mov     dword ptr [rbx + RG_TOTAL], eax
    mov     rax, rbx
    jmp     .Lrgfb_ret
.Lrgfb_fail:
    xor     eax, eax
.Lrgfb_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global region_buffer
.type region_buffer, @function
region_buffer:
    mov     rax, qword ptr [rdi + RG_BUF]
    ret

.global region_byte_size
.type region_byte_size, @function
region_byte_size:
    mov     eax, dword ptr [rdi + RG_USED]
    shl     eax, 12
    ret

.global region_sector_count
.type region_sector_count, @function
region_sector_count:
    mov     eax, dword ptr [rdi + RG_USED]
    ret

# ---------------------------------------------------------------
# region_grow(rdi=region, esi=needSectors) -> eax 1/0
# ---------------------------------------------------------------
.type region_grow, @function
region_grow:
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12d, esi
    mov     eax, dword ptr [rbx + RG_TOTAL]
    cmp     r12d, eax
    jbe     .Lrgg_ok
    mov     r13d, eax
.Lrgg_double:
    shl     r13d, 1
    cmp     r13d, r12d
    jb      .Lrgg_double
    mov     eax, r13d
    shl     rax, 12
    cmp     rax, RG_MAX_BYTES
    ja      .Lrgg_fail
    mov     rdi, rax
    call    rt_alloc
    test    rax, rax
    jz      .Lrgg_fail
    mov     r14, rax
    mov     rdi, r14
    xor     esi, esi
    mov     edx, r13d
    shl     rdx, 12
    push    rax
    call    rt_memset
    pop     rax
    mov     rdi, r14
    mov     rsi, qword ptr [rbx + RG_BUF]
    mov     edx, dword ptr [rbx + RG_USED]
    shl     rdx, 12
    call    rt_memcpy
    mov     qword ptr [rbx + RG_BUF], r14
    mov     dword ptr [rbx + RG_TOTAL], r13d
.Lrgg_ok:
    mov     eax, 1
    jmp     .Lrgg_ret
.Lrgg_fail:
    xor     eax, eax
.Lrgg_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# internal: region_slot(edi=cx, esi=cz) -> eax 0..1023
# ---------------------------------------------------------------
.type rg_slot, @function
rg_slot:
    mov     eax, edi
    and     eax, 31
    mov     ecx, esi
    and     ecx, 31
    shl     ecx, 5
    or      eax, ecx
    ret

# ---------------------------------------------------------------
# region_has_chunk(rdi=region, esi=cx, edx=cz) -> eax 0/1
# ---------------------------------------------------------------
.global region_has_chunk
.type region_has_chunk, @function
region_has_chunk:
    push    rbx
    mov     rbx, rdi
    mov     edi, esi
    mov     esi, edx
    call    rg_slot
    mov     rcx, qword ptr [rbx + RG_BUF]
    mov     eax, dword ptr [rcx + rax*4]
    bswap   eax
    test    eax, eax
    setnz   al
    movzx   eax, al
    pop     rbx
    ret

# ---------------------------------------------------------------
# region_chunk_info(rdi=region, esi=cx, edx=cz, rcx=out16) -> eax 1/0
# out: +0 compression, +4 storedLen (incl comp byte), +8 sectorOff, +12 count
# ---------------------------------------------------------------
.global region_chunk_info
.type region_chunk_info, @function
region_chunk_info:
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12, rcx
    mov     edi, esi
    mov     esi, edx
    call    rg_slot
    mov     r13, qword ptr [rbx + RG_BUF]
    mov     eax, dword ptr [r13 + rax*4]
    bswap   eax
    test    eax, eax
    jz      .Lrgci_fail
    mov     ecx, eax
    shr     ecx, 8                # sector offset
    mov     edx, eax
    and     edx, 255              # sector count
    test    edx, edx
    jz      .Lrgci_fail
    cmp     ecx, 2
    jb      .Lrgci_fail
    mov     r14d, ecx
    add     ecx, edx
    cmp     ecx, dword ptr [rbx + RG_USED]
    jbe     .Lrgci_bounds_ok
    # also accept images parsed with used=len/4096; anything past used is bad
    jmp     .Lrgci_fail
.Lrgci_bounds_ok:
    mov     eax, r14d
    shl     rax, 12
    mov     r8d, dword ptr [r13 + rax]
    bswap   r8d                    # stored length incl compression byte
    cmp     r8d, 1
    jb      .Lrgci_fail
    mov     r9d, r8d
    dec     r9d
    add     r9d, 5
    mov     eax, edx
    shl     eax, 12
    cmp     r9d, eax
    ja      .Lrgci_fail
    mov     eax, r14d
    shl     rax, 12
    movzx   r9d, byte ptr [r13 + rax + 4]
    cmp     r9d, 1
    jb      .Lrgci_fail
    cmp     r9d, 3
    ja      .Lrgci_fail
    mov     dword ptr [r12 + 0], r9d
    mov     dword ptr [r12 + 4], r8d
    mov     dword ptr [r12 + 8], r14d
    mov     dword ptr [r12 + 12], edx
    mov     eax, 1
    jmp     .Lrgci_ret
.Lrgci_fail:
    xor     eax, eax
.Lrgci_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# region_set_chunk(rdi=region, esi=cx, edx=cz, rcx=payload, r8=len,
#                  r9d=compression) -> eax 1/0
# Appends a new sector run at the end. Overwriting an existing chunk
# leaves the old run unreachable until region_compact is called.
# ---------------------------------------------------------------
.global region_set_chunk
.type region_set_chunk, @function
region_set_chunk:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    push    rbp
    sub     rsp, 24
    mov     rbx, rdi
    mov     r12d, esi              # cx
    mov     r13d, edx              # cz
    mov     r14, rcx               # payload
    mov     r15, r8                # len
    mov     ebp, r9d               # compression
    cmp     ebp, 1
    jb      .Lrgset_fail
    cmp     ebp, 3
    ja      .Lrgset_fail
    cmp     r15, RG_MAX_BYTES
    ja      .Lrgset_fail
    mov     rax, r15
    add     rax, 5
    add     rax, 4095
    shr     rax, 12
    mov     qword ptr [rsp+0], rax # need sectors
    test    rax, rax
    jz      .Lrgset_fail
    mov     rdi, rbx
    mov     esi, dword ptr [rbx + RG_USED]
    add     esi, eax
    call    region_grow
    test    eax, eax
    jz      .Lrgset_fail
    mov     eax, dword ptr [rbx + RG_USED]
    mov     dword ptr [rsp+8], eax # start sector
    mov     rcx, r15
    add     rcx, 5
    add     rcx, 4095
    shr     rcx, 12
    mov     dword ptr [rsp+12], ecx # sector count
    mov     rdx, rcx
    add     edx, eax
    mov     dword ptr [rbx + RG_USED], edx
    # zero target sector run
    mov     eax, dword ptr [rsp+8]
    shl     rax, 12
    add     rax, qword ptr [rbx + RG_BUF]
    mov     qword ptr [rsp+16], rax
    mov     rdi, rax
    xor     esi, esi
    mov     rdx, qword ptr [rsp+0]
    shl     rdx, 12
    call    rt_memset
    mov     rdi, qword ptr [rsp+16]
    mov     eax, r15d
    inc     eax
    bswap   eax
    mov     dword ptr [rdi], eax
    mov     byte ptr [rdi+4], bpl
    add     rdi, 5
    mov     rsi, r14
    mov     rdx, r15
    call    rt_memcpy
    # location table entry
    mov     edi, r12d
    mov     esi, r13d
    call    rg_slot
    mov     rcx, qword ptr [rbx + RG_BUF]
    mov     edx, dword ptr [rsp+8]
    shl     edx, 8
    or      edx, dword ptr [rsp+12]
    bswap   edx
    mov     dword ptr [rcx + rax*4], edx
    # timestamp table entry (unix seconds, syscall 201)
    push    rax
    mov     eax, 201
    xor     edi, edi
    syscall
    pop     rcx
    mov     rdx, qword ptr [rbx + RG_BUF]
    bswap   eax
    mov     dword ptr [rdx + 4096 + rcx*4], eax
    mov     rax, qword ptr [rsp+16]
    # remember last timestamp (unix seconds in host order)
    mov     eax, 201
    xor     edi, edi
    syscall
    mov     qword ptr [rbx + RG_TIME], rax
    mov     eax, 1
    jmp     .Lrgset_ret
.Lrgset_fail:
    xor     eax, eax
.Lrgset_ret:
    add     rsp, 24
    pop     rbp
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# region_get_chunk(rdi=region, esi=cx, edx=cz, rcx=out, r8=cap)
#   -> rax output length or -1
# Handles compression 1 gzip, 2 zlib, 3 stored.
# ---------------------------------------------------------------
.global region_get_chunk
.type region_get_chunk, @function
region_get_chunk:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 40
    mov     rbx, rdi
    mov     r12, rcx              # out
    mov     r13, r8               # cap
    mov     rcx, rsp
    call    region_chunk_info
    test    eax, eax
    jz      .Lrgget_fail
    mov     r14d, dword ptr [rsp+0]   # compression
    mov     r15d, dword ptr [rsp+4]
    dec     r15d                      # payload length
    mov     eax, dword ptr [rsp+8]
    shl     rax, 12
    add     rax, qword ptr [rbx + RG_BUF]
    add     rax, 5
    mov     rdi, rax                  # payload
    mov     esi, r15d                 # payload len
    cmp     r14d, 3
    je      .Lrgget_stored
    cmp     r14d, 2
    je      .Lrgget_zlib
    cmp     r14d, 1
    je      .Lrgget_gzip
    jmp     .Lrgget_fail
.Lrgget_stored:
    cmp     r15, r13
    ja      .Lrgget_fail
    mov     rdi, r12
    mov     rsi, rax
    mov     edx, r15d
    call    rt_memcpy
    mov     eax, r15d
    jmp     .Lrgget_ret
.Lrgget_zlib:
    mov     rdx, r12
    mov     rcx, r13
    call    zlib_decompress
    test    rdx, rdx
    jz      .Lrgget_fail
    jmp     .Lrgget_ret
.Lrgget_gzip:
    mov     rdx, r12
    mov     rcx, r13
    call    gzip_decompress
    test    rdx, rdx
    jz      .Lrgget_fail
    jmp     .Lrgget_ret
.Lrgget_fail:
    mov     rax, -1
.Lrgget_ret:
    add     rsp, 40
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# region_remove_chunk(rdi=region, esi=cx, edx=cz) -> eax 1 removed / 0
# ---------------------------------------------------------------
.global region_remove_chunk
.type region_remove_chunk, @function
region_remove_chunk:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    call    region_has_chunk
    test    eax, eax
    jz      .Lrgrem_none
    mov     edi, r12d
    mov     esi, r13d
    call    rg_slot
    mov     rcx, qword ptr [rbx + RG_BUF]
    mov     dword ptr [rcx + rax*4], 0
    mov     dword ptr [rcx + 4096 + rax*4], 0
    mov     eax, 1
    jmp     .Lrgrem_ret
.Lrgrem_none:
    xor     eax, eax
.Lrgrem_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# region_compact(rdi=region) -> eax new usedSectors or 0
# Rebuilds the file into a new buffer, dropping unreachable runs.
# ---------------------------------------------------------------
.global region_compact
.type region_compact, @function
region_compact:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    push    rbp
    sub     rsp, 40
    mov     rbx, rdi
    # new buffer same total sectors as old used (upper bound)
    mov     r12d, dword ptr [rbx + RG_USED]
    mov     r15d, r12d
    mov     rax, r12
    shl     rax, 12
    mov     rdi, rax
    call    rt_alloc
    test    rax, rax
    jz      .Lrgcmp_fail
    mov     r13, rax              # new buffer
    mov     rdi, r13
    xor     esi, esi
    mov     edx, r15d
    shl     rdx, 12
    call    rt_memset
    mov     r14, qword ptr [rbx + RG_BUF]  # old buffer
    mov     dword ptr [rsp+0], 2  # newUsed
    xor     ebp, ebp              # slot index
.Lrgcmp_loop:
    cmp     ebp, 1024
    jae     .Lrgcmp_done
    mov     eax, dword ptr [r14 + rbp*4]
    bswap   eax
    test    eax, eax
    jz      .Lrgcmp_next
    mov     ecx, eax
    shr     ecx, 8                # old offset
    mov     edx, eax
    and     edx, 255              # count
    test    edx, edx
    jz      .Lrgcmp_next
    cmp     ecx, 2
    jb      .Lrgcmp_next
    mov     r8d, ecx
    add     r8d, edx
    cmp     r8d, dword ptr [rbx + RG_USED]
    ja      .Lrgcmp_next
    # storedLen sanity
    mov     eax, ecx
    shl     rax, 12
    mov     r9d, dword ptr [r14 + rax]
    bswap   r9d
    cmp     r9d, 1
    jb      .Lrgcmp_next
    lea     r10d, [r9d + 4]
    mov     r8d, edx
    shl     r8d, 12
    cmp     r10d, r8d
    ja      .Lrgcmp_next
    # target offset
    mov     r8d, dword ptr [rsp+0]
    mov     dword ptr [rsp+4], r8d       # newOffset
    mov     dword ptr [rsp+8], edx       # count
    mov     rdi, r8
    shl     rdi, 12
    add     rdi, r13                     # dst sector
    mov     eax, ecx
    shl     rax, 12
    lea     rsi, [r14 + rax]             # src sector
    mov     edx, dword ptr [rsp+8]
    shl     rdx, 12
    call    rt_memcpy
    # update location + timestamp tables in new buffer
    mov     eax, dword ptr [rsp+4]
    shl     eax, 8
    or      eax, dword ptr [rsp+8]
    bswap   eax
    mov     dword ptr [r13 + rbp*4], eax
    mov     eax, dword ptr [r14 + 4096 + rbp*4]
    mov     dword ptr [r13 + 4096 + rbp*4], eax
    mov     eax, dword ptr [rsp+8]
    add     dword ptr [rsp+0], eax
.Lrgcmp_next:
    inc     ebp
    jmp     .Lrgcmp_loop
.Lrgcmp_done:
    mov     qword ptr [rbx + RG_BUF], r13
    mov     eax, dword ptr [rsp+0]
    mov     dword ptr [rbx + RG_USED], eax
    mov     dword ptr [rbx + RG_TOTAL], r15d
    jmp     .Lrgcmp_ret
.Lrgcmp_fail:
    xor     eax, eax
.Lrgcmp_ret:
    add     rsp, 40
    pop     rbp
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# region_serialize(rdi=region, rsi=out, rdx=cap) -> rax bytes, rdx ok
# ---------------------------------------------------------------
.global region_serialize
.type region_serialize, @function
region_serialize:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rdx
    mov     eax, dword ptr [rbx + RG_USED]
    shl     eax, 12
    cmp     rax, r13
    ja      .Lrgser_fail
    mov     rdx, rax
    push    rax
    mov     rdi, r12
    mov     rsi, qword ptr [rbx + RG_BUF]
    call    rt_memcpy
    pop     rax
    mov     edx, 1
    jmp     .Lrgser_ret
.Lrgser_fail:
    xor     eax, eax
    xor     edx, edx
.Lrgser_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
