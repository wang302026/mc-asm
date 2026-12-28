.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 17 - World <-> Anvil .mca file persistence
#
# Bridges World chunks to an on-disk region file:
#   save: region_create(rx,rz) -> anvil_world_save_all(world, region, comp)
#         -> openat(O_WRONLY|O_CREAT|O_TRUNC, 0644) -> write region image
#   load: openat(O_RDONLY) -> size (lseek END) -> rt_alloc/read whole file
#         -> region_from_bytes -> patch region coords -> anvil_world_load_all
#
# Only the standard .mca image written by region_serialize/region_buffer is
# stored (8192-byte aligned, 4096-byte sectors). Compression selector:
# 1 = gzip stored-block, 2 = zlib stored-block, 3 = raw MCAS snapshot.
#
# API:
#   world_file_save(rdi=world, rsi=path, edx=rx, ecx=rz, r8d=compression)
#       -> rax bytes written, or -1 on error
#   world_file_load(rdi=world, rsi=path, edx=rx, ecx=rz)
#       -> rax chunks loaded (>=0), or -1 on bad args/io/format
# ---------------------------------------------------------------------------

.equ WO_RG_RX, 16
.equ WO_RG_RZ, 20
.equ WO_MAX_FILE, 134217728          # region.asm RG_MAX_BYTES

.equ AT_FDCWD, -100
.equ O_RDONLY, 0
.equ O_WRONLY_CREAT_TRUNC, 577       # 1 | 64 | 512
.equ WO_MODE_0644, 420

.section .text

# ---------------------------------------------------------------
# world_file_save(rdi=world, rsi=path, edx=rx, ecx=rz, r8d=compression)
#                 -> rax bytes written or -1
# ---------------------------------------------------------------
.global world_file_save
.type world_file_save, @function
world_file_save:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 8
    mov     rbx, rdi                # world
    mov     r12, rsi                # path
    mov     r13d, edx               # rx
    mov     r14d, ecx               # rz
    mov     r15d, r8d               # compression
    test    rbx, rbx
    jz      .Lwofs_bad
    test    r12, r12
    jz      .Lwofs_bad
    cmp     r15d, 1
    jb      .Lwofs_bad
    cmp     r15d, 3
    ja      .Lwofs_bad
    mov     edi, r13d
    mov     esi, r14d
    call    region_create
    test    rax, rax
    jz      .Lwofs_bad
    mov     rbp, rax                # region
    mov     rdi, rbx
    mov     rsi, rbp
    mov     edx, r15d
    call    anvil_world_save_all
    test    eax, eax
    js      .Lwofs_bad
    # write region buffer directly
    mov     rdi, rbp
    call    region_buffer
    mov     r14, rax                # buffer pointer
    mov     rdi, rbp
    call    region_byte_size
    test    eax, eax
    jz      .Lwofs_bad
    mov     r15d, eax               # total bytes (region max 128 MiB fits)
    mov     eax, 257                # openat(AT_FDCWD, path, flags, mode)
    mov     edi, AT_FDCWD
    mov     rsi, r12
    mov     edx, O_WRONLY_CREAT_TRUNC
    mov     r10d, WO_MODE_0644
    syscall
    test    rax, rax
    js      .Lwofs_bad
    mov     r13d, eax               # fd
    xor     ebx, ebx                # total written
.Lwofs_write:
    cmp     ebx, r15d
    jae     .Lwofs_close_ok
    mov     edx, r15d
    sub     edx, ebx
    lea     rsi, [r14 + rbx]
    mov     edi, r13d
    mov     eax, 1                  # write
    syscall
    test    rax, rax
    jg      .Lwofs_wrote
    cmp     rax, -4                 # EINTR
    je      .Lwofs_write
    jmp     .Lwofs_close_fail
.Lwofs_wrote:
    add     ebx, eax
    jmp     .Lwofs_write
.Lwofs_close_ok:
    mov     eax, 3
    mov     edi, r13d
    syscall
    mov     eax, ebx
    jmp     .Lwofs_ret
.Lwofs_close_fail:
    mov     eax, 3
    mov     edi, r13d
    syscall
.Lwofs_bad:
    mov     rax, -1
.Lwofs_ret:
    add     rsp, 8
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------
# world_file_load(rdi=world, rsi=path, edx=rx, ecx=rz)
#                 -> rax chunks loaded or -1
# ---------------------------------------------------------------
.global world_file_load
.type world_file_load, @function
world_file_load:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 32                 # [0]=size, [8]=fd, [16]=read off
    mov     rbx, rdi                # world
    mov     r12, rsi                # path
    mov     r13d, edx               # rx
    mov     r14d, ecx               # rz
    mov     qword ptr [rsp + 8], -1
    test    rbx, rbx
    jz      .Lwofl_bad
    test    r12, r12
    jz      .Lwofl_bad
    mov     eax, 257                # openat(AT_FDCWD, path, O_RDONLY, 0)
    mov     edi, AT_FDCWD
    mov     rsi, r12
    xor     edx, edx
    xor     r10d, r10d
    syscall
    test    rax, rax
    js      .Lwofl_bad
    mov     r15d, eax               # fd
    mov     qword ptr [rsp + 8], rax
    # size = lseek(fd, 0, SEEK_END)
    mov     eax, 8
    mov     edi, r15d
    xor     esi, esi
    mov     edx, 2
    syscall
    test    rax, rax
    js      .Lwofl_close_fail
    mov     qword ptr [rsp + 0], rax
    cmp     rax, 8192
    jb      .Lwofl_close_fail
    test    eax, 4095
    jnz     .Lwofl_close_fail
    cmp     rax, WO_MAX_FILE
    ja      .Lwofl_close_fail
    # seek back to start
    mov     eax, 8
    mov     edi, r15d
    xor     esi, esi
    xor     edx, edx
    syscall
    test    rax, rax
    js      .Lwofl_close_fail
    # allocate whole image
    mov     rdi, qword ptr [rsp + 0]
    call    rt_alloc
    test    rax, rax
    jz      .Lwofl_close_fail
    mov     rbp, rax                # image buffer
    mov     qword ptr [rsp + 16], 0 # read offset
.Lwofl_read:
    mov     rdx, qword ptr [rsp + 0]
    mov     rcx, qword ptr [rsp + 16]
    cmp     rcx, rdx
    jae     .Lwofl_read_done
    sub     rdx, rcx
    lea     rsi, [rbp + rcx]
    mov     edi, r15d
    xor     eax, eax                # read
    syscall
    test    rax, rax
    jg      .Lwofl_read_got
    cmp     rax, -4                 # EINTR
    je      .Lwofl_read
    jmp     .Lwofl_close_fail
.Lwofl_read_got:
    add     qword ptr [rsp + 16], rax
    jmp     .Lwofl_read
.Lwofl_read_done:
    mov     eax, 3                  # close
    mov     edi, r15d
    syscall
    mov     qword ptr [rsp + 8], -1
    mov     rdi, rbp
    mov     rsi, qword ptr [rsp + 0]
    call    region_from_bytes
    test    rax, rax
    jz      .Lwofl_bad
    mov     rbp, rax                # region
    mov     dword ptr [rbp + WO_RG_RX], r13d
    mov     dword ptr [rbp + WO_RG_RZ], r14d
    mov     rdi, rbx
    mov     rsi, rbp
    call    anvil_world_load_all
    jmp     .Lwofl_ret
.Lwofl_close_fail:
    mov     eax, 3
    mov     edi, r15d
    syscall
    mov     qword ptr [rsp + 8], -1
.Lwofl_bad:
    mov     rax, -1
.Lwofl_ret:
    add     rsp, 32
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
