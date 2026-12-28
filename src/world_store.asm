.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 19 - Directory-level Anvil world store
#
# Convention: a world directory contains one region file per 32x32 chunk
# region, named "r.<rx>.<rz>.mca" (rx/rz signed decimal).
#
# API:
#   world_store_region_path(rdi=out, esi=cap, rdx=dir_cstr, ecx=rx, r8d=rz)
#       -> eax bytes written (excluding NUL) or -1
#   world_store_parse_region_name(rdi=name_cstr, rsi=rx_out, rdx=rz_out)
#       -> eax 1 valid / 0 invalid (writes two dwords on success)
#   world_store_save(rdi=world, rsi=dir_cstr, edx=compression)
#       -> eax region files saved or -1
#   world_store_load(rdi=world, rsi=dir_cstr)
#       -> eax region files loaded or -1
#   world_store_find_region(rdi=world, esi=rx, edx=rz) -> eax chunk count
#       in region (0 if none, -1 bad world)
#
# world_store_save ignores mkdir's result (an already existing directory
# returns EEXIST; a truly bad path will fail in world_file_save). Region
# pairs are deduplicated with an O(n^2) scan over chunk entries; only
# regions that actually contain chunks are written.
# world_store_load scans with getdents64 in directory order and loads each
# valid r.x.z.mca file. Leading zeros in coordinates are accepted on load;
# saving always emits canonical decimal.
# ---------------------------------------------------------------------------

.equ WS_LINE_MAX, 240
.equ WS_PATH_CAP, 240
.equ WS_OPEN_FLAGS, 0x10000          # O_RDONLY | O_DIRECTORY

.equ SYS_close, 3
.equ SYS_mkdir, 83
.equ SYS_getdents64, 217
.equ SYS_openat, 257
.equ AT_FDCWD, -100

.equ WS_DENT_RECLEN, 16
.equ WS_DENT_NAME, 19

.section .rodata
ws_slash_r:   .asciz "/r."
ws_mca:       .asciz "mca"

.section .text

# ---------------------------------------------------------------------------
# ws_write_int(rdi=dst, esi=signed value) -> rax=address after digits
# Caller guarantees at least 16 bytes of output space.
# ---------------------------------------------------------------------------
ws_write_int:
    push    rbx
    sub     rsp, 24
    mov     rbx, rdi
    movsxd  rax, esi
    test    rax, rax
    jns     .Lws_int_pos
    mov     byte ptr [rbx], '-'
    inc     rbx
    neg     rax
.Lws_int_pos:
    lea     r8, [rsp + 16]              # build digits backwards
    xor     ecx, ecx
    mov     r9, 10
.Lws_int_loop:
    xor     edx, edx
    div     r9
    add     dl, '0'
    dec     r8
    mov     byte ptr [r8], dl
    inc     ecx
    test    rax, rax
    jnz     .Lws_int_loop
.Lws_int_copy:
    movzx   eax, byte ptr [r8]
    mov     byte ptr [rbx], al
    inc     rbx
    inc     r8
    dec     ecx
    jnz     .Lws_int_copy
    mov     rax, rbx
    add     rsp, 24
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# world_store_region_path
# ---------------------------------------------------------------------------
.global world_store_region_path
.type world_store_region_path, @function
world_store_region_path:
    test    rdi, rdi
    jz      .Lws_rp_fail
    test    rdx, rdx
    jz      .Lws_rp_fail
    cmp     esi, 40
    jl      .Lws_rp_fail
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi                    # out
    mov     r12d, esi                   # cap
    mov     r13, rdx                    # dir
    mov     r14d, ecx                   # rx
    mov     r15d, r8d                   # rz
    mov     rdi, r13
    call    rt_strlen
    cmp     rax, WS_LINE_MAX
    ja      .Lws_rp_fail_pop
    lea     rcx, [rax + 40]
    cmp     rcx, r12
    ja      .Lws_rp_fail_pop
    xor     ecx, ecx
.Lws_rp_copy:
    movzx   edx, byte ptr [r13 + rcx]
    test    dl, dl
    jz      .Lws_rp_copied
    mov     byte ptr [rbx + rcx], dl
    inc     rcx
    jmp     .Lws_rp_copy
.Lws_rp_copied:
    lea     rdi, [rbx + rcx]
    lea     rsi, [rip + ws_slash_r]
.Lws_rp_sr:
    movzx   eax, byte ptr [rsi]
    test    al, al
    jz      .Lws_rp_sr_done
    mov     byte ptr [rdi], al
    inc     rdi
    inc     rsi
    jmp     .Lws_rp_sr
.Lws_rp_sr_done:
    mov     esi, r14d
    call    ws_write_int
    mov     byte ptr [rax], '.'
    lea     rdi, [rax + 1]
    mov     esi, r15d
    call    ws_write_int
    mov     byte ptr [rax], '.'
    lea     rdi, [rax + 1]
    lea     rsi, [rip + ws_mca]
.Lws_rp_mca:
    movzx   edx, byte ptr [rsi]
    mov     byte ptr [rdi], dl
    test    dl, dl
    jz      .Lws_rp_done
    inc     rdi
    inc     rsi
    jmp     .Lws_rp_mca
.Lws_rp_done:
    sub     rdi, rbx
    mov     rax, rdi
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lws_rp_fail:
    mov     rax, -1
    ret
.Lws_rp_fail_pop:
    mov     rax, -1
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# world_store_parse_region_name
# ---------------------------------------------------------------------------
.global world_store_parse_region_name
.type world_store_parse_region_name, @function
world_store_parse_region_name:
    test    rdi, rdi
    jz      .Lws_pn_bad
    test    rsi, rsi
    jz      .Lws_pn_bad
    test    rdx, rdx
    jz      .Lws_pn_bad
    cmp     byte ptr [rdi], 'r'
    jne     .Lws_pn_bad
    cmp     byte ptr [rdi + 1], '.'
    jne     .Lws_pn_bad
    add     rdi, 2
    # ---- first signed integer ----
    xor     r9d, r9d                    # negative flag
    cmp     byte ptr [rdi], '-'
    jne     .Lws_pn_a_pos
    mov     r9d, 1
    inc     rdi
.Lws_pn_a_pos:
    xor     r10d, r10d
    xor     ecx, ecx
.Lws_pn_a_loop:
    movzx   eax, byte ptr [rdi]
    cmp     al, '0'
    jb      .Lws_pn_a_end
    cmp     al, '9'
    ja      .Lws_pn_a_end
    imul    r10, r10, 10
    sub     eax, '0'
    add     r10, rax
    inc     rdi
    inc     ecx
    jmp     .Lws_pn_a_loop
.Lws_pn_a_end:
    test    ecx, ecx
    jz      .Lws_pn_bad
    cmp     al, '.'
    jne     .Lws_pn_bad
    test    r9d, r9d
    jz      .Lws_pn_a_signed
    neg     r10
.Lws_pn_a_signed:
    mov     r11d, r10d
    inc     rdi                         # skip '.'
    # ---- second signed integer ----
    xor     r9d, r9d
    cmp     byte ptr [rdi], '-'
    jne     .Lws_pn_b_pos
    mov     r9d, 1
    inc     rdi
.Lws_pn_b_pos:
    xor     r10d, r10d
    xor     ecx, ecx
.Lws_pn_b_loop:
    movzx   eax, byte ptr [rdi]
    cmp     al, '0'
    jb      .Lws_pn_b_end
    cmp     al, '9'
    ja      .Lws_pn_b_end
    imul    r10, r10, 10
    sub     eax, '0'
    add     r10, rax
    inc     rdi
    inc     ecx
    jmp     .Lws_pn_b_loop
.Lws_pn_b_end:
    test    ecx, ecx
    jz      .Lws_pn_bad
    cmp     al, '.'
    jne     .Lws_pn_bad
    test    r9d, r9d
    jz      .Lws_pn_b_signed
    neg     r10
.Lws_pn_b_signed:
    inc     rdi
    cmp     byte ptr [rdi], 'm'
    jne     .Lws_pn_bad
    cmp     byte ptr [rdi + 1], 'c'
    jne     .Lws_pn_bad
    cmp     byte ptr [rdi + 2], 'a'
    jne     .Lws_pn_bad
    cmp     byte ptr [rdi + 3], 0
    jne     .Lws_pn_bad
    mov     dword ptr [rsi], r11d
    mov     dword ptr [rdx], r10d
    mov     eax, 1
    ret
.Lws_pn_bad:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
# world_store_save(rdi=world, rsi=dir, edx=compression) -> eax regions / -1
# Stack layout (272 bytes): path[240] @0, pairptr @256, unique @264, i @268
# ---------------------------------------------------------------------------
.global world_store_save
.type world_store_save, @function
world_store_save:
    test    rdi, rdi
    jz      .Lws_sv_fail
    test    rsi, rsi
    jz      .Lws_sv_fail
    cmp     edx, 1
    jl      .Lws_sv_fail
    cmp     edx, 3
    jg      .Lws_sv_fail
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 272
    mov     rbx, rdi                    # world
    mov     r12, rsi                    # dir
    mov     r13d, edx                   # compression

    # mkdir(dir, 0755); EEXIST / other errors ignored
    mov     eax, SYS_mkdir
    mov     rdi, r12
    mov     esi, 0x1ED
    syscall

    mov     rdi, rbx
    call    world_chunk_count
    mov     r14d, eax                   # chunk count
    test    r14d, r14d
    jle     .Lws_sv_zero

    mov     edi, r14d
    shl     edi, 3                      # chunkCount * 8 bytes of pairs
    call    rt_alloc
    test    rax, rax
    jz      .Lws_sv_fail_pop
    mov     qword ptr [rsp + 256], rax  # pairs
    mov     dword ptr [rsp + 264], 0    # unique count
    mov     dword ptr [rsp + 268], 0    # i

.Lws_sv_collect:
    mov     eax, dword ptr [rsp + 268]
    cmp     eax, r14d
    jge     .Lws_sv_write
    mov     rdi, rbx
    mov     esi, eax
    call    world_chunk_at
    test    rax, rax
    jz      .Lws_sv_cnext
    mov     ecx, dword ptr [rax + 0]    # cx
    mov     edx, dword ptr [rax + 4]    # cz
    sar     ecx, 5                      # rx
    sar     edx, 5                      # rz
    mov     r8, qword ptr [rsp + 256]
    xor     r9d, r9d
.Lws_sv_dedup:
    cmp     r9d, dword ptr [rsp + 264]
    jge     .Lws_sv_append
    movsxd  r10, r9d
    cmp     dword ptr [r8 + r10*8], ecx
    jne     .Lws_sv_dnext
    cmp     dword ptr [r8 + r10*8 + 4], edx
    je      .Lws_sv_cnext
.Lws_sv_dnext:
    inc     r9d
    jmp     .Lws_sv_dedup
.Lws_sv_append:
    mov     r9d, dword ptr [rsp + 264]
    movsxd  r10, r9d
    mov     dword ptr [r8 + r10*8], ecx
    mov     dword ptr [r8 + r10*8 + 4], edx
    inc     dword ptr [rsp + 264]
.Lws_sv_cnext:
    inc     dword ptr [rsp + 268]
    jmp     .Lws_sv_collect

.Lws_sv_write:
    xor     r15d, r15d                  # regions saved
.Lws_sv_wloop:
    cmp     r15d, dword ptr [rsp + 264]
    jge     .Lws_sv_ret
    mov     r8, qword ptr [rsp + 256]
    movsxd  r10, r15d
    mov     ecx, dword ptr [r8 + r10*8]
    mov     r11d, dword ptr [r8 + r10*8 + 4]
    lea     rdi, [rsp]
    mov     esi, WS_PATH_CAP
    mov     rdx, r12
    # r8d would clobber pairs ptr; reload rz via stack local? use r11d -> r8d
    mov     r8d, r11d
    call    world_store_region_path
    test    eax, eax
    js      .Lws_sv_fail_pop
    mov     r8, qword ptr [rsp + 256]
    movsxd  r10, r15d
    mov     edx, dword ptr [r8 + r10*8]       # rx
    mov     ecx, dword ptr [r8 + r10*8 + 4]   # rz
    mov     rdi, rbx
    lea     rsi, [rsp]
    mov     r8d, r13d
    call    world_file_save
    test    rax, rax
    js      .Lws_sv_fail_pop
    inc     r15d
    jmp     .Lws_sv_wloop
.Lws_sv_ret:
    mov     eax, r15d
    add     rsp, 272
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lws_sv_zero:
    xor     eax, eax
    add     rsp, 272
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lws_sv_fail_pop:
    add     rsp, 272
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
.Lws_sv_fail:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
# world_store_load(rdi=world, rsi=dir) -> eax regions loaded / -1
# Stack frame 4392:
#   +0    path[240]
#   +256  getdents buffer[4096]
#   +4352 rx dword
#   +4356 rz dword
#   +4360 dir_len dword
#   +4364 reclen dword
#   +4376 loaded qword
# ---------------------------------------------------------------------------
.global world_store_load
.type world_store_load, @function
world_store_load:
    test    rdi, rdi
    jz      .Lws_ld_fail
    test    rsi, rsi
    jz      .Lws_ld_fail
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 4392
    mov     rbx, rdi
    mov     r12, rsi
    mov     qword ptr [rsp + 4376], 0

    mov     rdi, r12
    call    rt_strlen
    cmp     rax, WS_LINE_MAX - 2
    ja      .Lws_ld_fail_pop
    mov     dword ptr [rsp + 4360], eax
    mov     rcx, rax
    xor     rdx, rdx
.Lws_ld_dircopy:
    cmp     rdx, rcx
    jae     .Lws_ld_dirdone
    movzx   eax, byte ptr [r12 + rdx]
    mov     byte ptr [rsp + rdx], al
    inc     rdx
    jmp     .Lws_ld_dircopy
.Lws_ld_dirdone:
    mov     byte ptr [rsp + rcx], 0

    mov     eax, SYS_openat
    mov     edi, AT_FDCWD
    mov     rsi, r12
    mov     edx, WS_OPEN_FLAGS
    xor     r10d, r10d
    syscall
    test    rax, rax
    js      .Lws_ld_fail_pop
    mov     r13d, eax                   # dir fd

.Lws_ld_getdents:
    mov     eax, SYS_getdents64
    mov     edi, r13d
    lea     rsi, [rsp + 256]
    mov     edx, 4096
    syscall
    test    rax, rax
    js      .Lws_ld_err_close
    jz      .Lws_ld_done
    mov     r14, rax                    # bytes returned
    mov     r15, 0                      # offset

.Lws_ld_dent:
    cmp     r15, r14
    jae     .Lws_ld_getdents
    lea     rbp, [rsp + 256]
    add     rbp, r15                    # dentry pointer
    movzx   eax, word ptr [rbp + WS_DENT_RECLEN]
    test    eax, eax
    jz      .Lws_ld_getdents
    mov     dword ptr [rsp + 4364], eax

    lea     rdi, [rbp + WS_DENT_NAME]
    lea     rsi, [rsp + 4352]
    lea     rdx, [rsp + 4356]
    call    world_store_parse_region_name
    test    eax, eax
    jz      .Lws_ld_next

    # path = dir + "/" + d_name (bounded by WS_PATH_CAP - 1)
    mov     ecx, dword ptr [rsp + 4360]
    mov     byte ptr [rsp + rcx], '/'
    inc     ecx
    lea     rsi, [rbp + WS_DENT_NAME]
.Lws_ld_ncopy:
    movzx   eax, byte ptr [rsi]
    test    al, al
    jz      .Lws_ld_nterm
    cmp     ecx, WS_PATH_CAP - 1
    jae     .Lws_ld_next                # name would overflow path buffer
    mov     byte ptr [rsp + rcx], al
    inc     ecx
    inc     rsi
    jmp     .Lws_ld_ncopy
.Lws_ld_nterm:
    mov     byte ptr [rsp + rcx], 0
    mov     rdi, rbx
    lea     rsi, [rsp]
    mov     edx, dword ptr [rsp + 4352]
    mov     ecx, dword ptr [rsp + 4356]
    call    world_file_load
    test    rax, rax
    js      .Lws_ld_err_close
    inc     qword ptr [rsp + 4376]
.Lws_ld_next:
    mov     eax, dword ptr [rsp + 4364]
    add     r15, rax
    jmp     .Lws_ld_dent

.Lws_ld_done:
    mov     eax, SYS_close
    mov     edi, r13d
    syscall
    mov     rax, qword ptr [rsp + 4376]
    add     rsp, 4392
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lws_ld_err_close:
    mov     eax, SYS_close
    mov     edi, r13d
    syscall
.Lws_ld_fail_pop:
    add     rsp, 4392
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
.Lws_ld_fail:
    mov     rax, -1
    ret

# ---------------------------------------------------------------------------
# world_store_find_region(rdi=world, esi=rx, edx=rz) -> eax count / -1
# ---------------------------------------------------------------------------
.global world_store_find_region
.type world_store_find_region, @function
world_store_find_region:
    test    rdi, rdi
    jz      .Lws_fr_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    xor     r14d, r14d                  # index
    xor     r15d, r15d                  # count
.Lws_fr_loop:
    mov     rdi, rbx
    call    world_chunk_count
    cmp     r14d, eax
    jge     .Lws_fr_done
    mov     rdi, rbx
    mov     esi, r14d
    call    world_chunk_at
    test    rax, rax
    jz      .Lws_fr_next
    mov     ecx, dword ptr [rax + 0]
    mov     edx, dword ptr [rax + 4]
    sar     ecx, 5
    sar     edx, 5
    cmp     ecx, r12d
    jne     .Lws_fr_next
    cmp     edx, r13d
    jne     .Lws_fr_next
    inc     r15d
.Lws_fr_next:
    inc     r14d
    jmp     .Lws_fr_loop
.Lws_fr_done:
    mov     eax, r15d
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lws_fr_bad:
    mov     rax, -1
    ret

.section .note.GNU-stack,"",@progbits
