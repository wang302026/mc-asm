.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 9 - PalettedContainer (net.minecraft.world.level.chunk.PalettedContainer)
# for a 16x16x16 section (4096 entries), clean-room x86-64 implementation.
#
# Modes:
#   0 single   : every entry equals PC_SINGLE (bits=0)
#   1 palette  : u64 SimpleBitStorage holds palette indices, bits 4..8
#                (linear palette up to 1<<bits entries; grows 4 -> 8)
#   2 global   : u32[4096] holds states directly (after 256-entry overflow)
#
# Layout (48 bytes, arena):
#   +0  dword mode           +4  dword bits
#   +8  qword palette ptr    +16 dword palette_count  +20 dword palette_cap
#   +24 qword storage ptr (u64 raw SimpleBitStorage, bits 4/8)
#   +32 dword single value
#   +40 qword global ptr (u32[4096])
#
# ABI:
#   paletted_container_create(rdi=default_state) -> rax=pc or 0
#   pc_get(rdi=pc, esi=index) -> eax state or -1
#   pc_set(rdi=pc, esi=index, edx=state) -> eax ok
#   pc_get_xyz(rdi=pc, esi=x, edx=y, ecx=z) -> eax state or -1
#   pc_set_xyz(rdi=pc, esi=x, edx=y, ecx=z, r8d=state) -> eax ok
#   pc_fill(rdi=pc, esi=state) -> eax ok (reset to single state)
#   pc_count(rdi=pc, esi=state) -> eax occurrences among 4096 entries
#   pc_palette_count(rdi=pc) -> eax 1 (single), n (palette), -1 (global)
#   pc_palette_at(rdi=pc, esi=idx) -> eax state or -1
#   pc_bits(rdi=pc) -> eax bits (0/4/8/32) or -1
#   pc_mode(rdi=pc) -> eax 0/1/2 or -1
#   pc_is_global(rdi=pc) -> eax 0/1
# ---------------------------------------------------------------------------

.equ PC_MODE, 0
.equ PC_BITS, 4
.equ PC_PALETTE, 8
.equ PC_PALCOUNT, 16
.equ PC_PALCAP, 20
.equ PC_STORAGE, 24
.equ PC_SINGLE, 32
.equ PC_GLOBAL, 40
.equ PC_SIZE, 48
.equ PC_N, 4096

.section .text

# internal: rdi=palette, esi=count, edx=state -> eax index or -1
.type pc_find, @function
pc_find:
    xor     eax, eax
.Lpcf_loop:
    cmp     eax, esi
    jae     .Lpcf_no
    mov     ecx, eax
    cmp     dword ptr [rdi + rcx * 4], edx
    je      .Lpcf_ret
    inc     eax
    jmp     .Lpcf_loop
.Lpcf_no:
    mov     rax, -1
.Lpcf_ret:
    ret

# internal: edi=bits -> rax=new zero-filled raw storage or 0
.type pc_alloc_storage, @function
pc_alloc_storage:
    push    rbx
    push    r12
    mov     r12d, edi
    mov     esi, PC_N
    call    simple_bit_storage_required_longs
    test    rax, rax
    jz      .Lpcas_fail
    mov     rbx, rax                # longs
    shl     rax, 3
    mov     rdi, rax
    call    rt_alloc
    test    rax, rax
    jz      .Lpcas_fail
    mov     rdi, rax
    mov     esi, r12d               # bits
    mov     edx, PC_N
    xor     ecx, ecx                # fill value 0
    push    rax
    call    simple_bit_storage_fill
    pop     rax
.Lpcas_fail:
    pop     r12
    pop     rbx
    ret

# internal: rdi=pc, esi=newbits -> eax ok; re-packs indices into new storage
.type pc_promote_storage, @function
pc_promote_storage:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    mov     r12d, esi               # new bits
    mov     edi, r12d
    call    pc_alloc_storage
    test    rax, rax
    jz      .Lpcps_fail
    mov     r13, rax                # new raw
    mov     r14d, dword ptr [rbx + PC_BITS]  # old bits
    mov     rbp, qword ptr [rbx + PC_STORAGE]
    xor     r15d, r15d              # i
.Lpcps_loop:
    cmp     r15d, PC_N
    jae     .Lpcps_done
    mov     rdi, rbp
    mov     esi, r14d
    mov     edx, PC_N
    mov     ecx, r15d
    call    simple_bit_storage_get
    test    rdx, rdx
    jz      .Lpcps_fail
    mov     rdi, r13
    mov     esi, r12d
    mov     edx, PC_N
    mov     ecx, r15d
    mov     r8d, eax
    call    simple_bit_storage_set
    test    rdx, rdx
    jz      .Lpcps_fail
    inc     r15d
    jmp     .Lpcps_loop
.Lpcps_done:
    mov     qword ptr [rbx + PC_STORAGE], r13
    mov     dword ptr [rbx + PC_BITS], r12d
    mov     ecx, r12d
    mov     eax, 1
    shl     eax, cl
    mov     dword ptr [rbx + PC_PALCAP], eax
    mov     eax, 1
    jmp     .Lpcps_ret
.Lpcps_fail:
    xor     eax, eax
.Lpcps_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# internal: rdi=pc -> eax ok; expand 4096 indices to global u32 array
.type pc_promote_global, @function
pc_promote_global:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     edi, PC_N * 4
    call    rt_alloc
    test    rax, rax
    jz      .Lpcpg_fail
    mov     r12, rax                # global ptr
    mov     rbp, qword ptr [rbx + PC_STORAGE]
    mov     r13d, dword ptr [rbx + PC_BITS]
    xor     r14d, r14d
.Lpcpg_loop:
    cmp     r14d, PC_N
    jae     .Lpcpg_done
    mov     rdi, rbp
    mov     esi, r13d
    mov     edx, PC_N
    mov     ecx, r14d
    call    simple_bit_storage_get
    test    rdx, rdx
    jz      .Lpcpg_fail
    # validate palette index
    cmp     eax, dword ptr [rbx + PC_PALCOUNT]
    jae     .Lpcpg_fail
    mov     rcx, qword ptr [rbx + PC_PALETTE]
    mov     eax, dword ptr [rcx + rax * 4]
    mov     dword ptr [r12 + r14 * 4], eax
    inc     r14d
    jmp     .Lpcpg_loop
.Lpcpg_done:
    mov     qword ptr [rbx + PC_GLOBAL], r12
    mov     dword ptr [rbx + PC_MODE], 2
    mov     dword ptr [rbx + PC_BITS], 32
    mov     eax, 1
    jmp     .Lpcpg_ret
.Lpcpg_fail:
    xor     eax, eax
.Lpcpg_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global paletted_container_create
.type paletted_container_create, @function
paletted_container_create:
    push    rbx
    push    r12
    mov     r12d, edi
    mov     edi, PC_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lpcc_ret
    mov     rbx, rax
    mov     rdi, rax
    xor     esi, esi
    mov     edx, PC_SIZE
    call    rt_memset
    mov     dword ptr [rbx + PC_SINGLE], r12d
    mov     rax, rbx
.Lpcc_ret:
    pop     r12
    pop     rbx
    ret

.global pc_get
.type pc_get, @function
pc_get:
    test    rdi, rdi
    jz      .Lpcg_bad
    cmp     esi, PC_N - 1
    ja      .Lpcg_bad
    mov     eax, dword ptr [rdi + PC_MODE]
    test    eax, eax
    jz      .Lpcg_single
    cmp     eax, 2
    je      .Lpcg_global
    # palette mode
    push    rbx
    push    r12
    mov     rbx, rdi
    mov     r12d, esi
    mov     rdi, qword ptr [rbx + PC_STORAGE]
    mov     esi, dword ptr [rbx + PC_BITS]
    mov     edx, PC_N
    mov     ecx, r12d
    call    simple_bit_storage_get
    test    rdx, rdx
    jz      .Lpcg_pal_bad
    cmp     eax, dword ptr [rbx + PC_PALCOUNT]
    jae     .Lpcg_pal_bad
    mov     rcx, qword ptr [rbx + PC_PALETTE]
    mov     eax, dword ptr [rcx + rax * 4]
    pop     r12
    pop     rbx
    ret
.Lpcg_pal_bad:
    mov     rax, -1
    pop     r12
    pop     rbx
    ret
.Lpcg_single:
    mov     eax, dword ptr [rdi + PC_SINGLE]
    ret
.Lpcg_global:
    mov     rcx, qword ptr [rdi + PC_GLOBAL]
    mov     eax, dword ptr [rcx + rsi * 4]
    ret
.Lpcg_bad:
    mov     rax, -1
    ret

.global pc_set
.type pc_set, @function
pc_set:
    # rdi=pc, esi=index, edx=state
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    test    rbx, rbx
    jz      .Lpcs_fail
    cmp     r12d, PC_N - 1
    ja      .Lpcs_fail
    mov     eax, dword ptr [rbx + PC_MODE]
    cmp     eax, 2
    je      .Lpcs_global_store
    cmp     eax, 1
    je      .Lpcs_palette
    # ---- single mode ----
    cmp     r13d, dword ptr [rbx + PC_SINGLE]
    je      .Lpcs_ok_quick          # same as single: nothing to do
    # transition single -> palette(bits=4)
    mov     edi, 16 * 4
    call    rt_alloc
    test    rax, rax
    jz      .Lpcs_fail
    mov     rbp, rax                # palette
    mov     eax, dword ptr [rbx + PC_SINGLE]
    mov     dword ptr [rbp], eax
    mov     edi, 4
    call    pc_alloc_storage
    test    rax, rax
    jz      .Lpcs_fail
    mov     qword ptr [rbx + PC_PALETTE], rbp
    mov     dword ptr [rbx + PC_PALCOUNT], 1
    mov     dword ptr [rbx + PC_PALCAP], 16
    mov     qword ptr [rbx + PC_STORAGE], rax
    mov     dword ptr [rbx + PC_MODE], 1
    mov     dword ptr [rbx + PC_BITS], 4
    # fall through to palette add/set
.Lpcs_palette:
    mov     rbp, qword ptr [rbx + PC_PALETTE]
    mov     rdi, rbp
    mov     esi, dword ptr [rbx + PC_PALCOUNT]
    mov     edx, r13d
    call    pc_find
    test    eax, eax
    jns     .Lpcs_store_idx         # eax=palette index
    # not present: append if room
    mov     r14d, dword ptr [rbx + PC_PALCOUNT]
    cmp     r14d, dword ptr [rbx + PC_PALCAP]
    jb      .Lpcs_append
    # palette full: grow bits 4->8, or promote global at bits 8
    mov     eax, dword ptr [rbx + PC_BITS]
    cmp     eax, 8
    jae     .Lpcs_to_global
    mov     rdi, rbx
    mov     esi, eax
    shl     esi, 1
    call    pc_promote_storage
    test    eax, eax
    jz      .Lpcs_fail
.Lpcs_append:
    mov     eax, r14d
    mov     dword ptr [rbp + rax * 4], r13d
    inc     r14d
    mov     dword ptr [rbx + PC_PALCOUNT], r14d
    # eax = index
.Lpcs_store_idx:
    mov     rdi, qword ptr [rbx + PC_STORAGE]
    mov     esi, dword ptr [rbx + PC_BITS]
    mov     edx, PC_N
    mov     ecx, r12d
    mov     r8d, eax
    call    simple_bit_storage_set
    test    rdx, rdx
    jz      .Lpcs_fail
    jmp     .Lpcs_ok
.Lpcs_to_global:
    mov     rdi, rbx
    call    pc_promote_global
    test    eax, eax
    jz      .Lpcs_fail
.Lpcs_global_store:
    mov     rcx, qword ptr [rbx + PC_GLOBAL]
    mov     dword ptr [rcx + r12 * 4], r13d
.Lpcs_ok:
    mov     eax, 1
    jmp     .Lpcs_ret
.Lpcs_ok_quick:
    mov     eax, 1
    jmp     .Lpcs_ret
.Lpcs_fail:
    xor     eax, eax
.Lpcs_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global pc_fill
.type pc_fill, @function
pc_fill:
    test    rdi, rdi
    jz      .Lpcfill_bad
    mov     dword ptr [rdi + PC_MODE], 0
    mov     dword ptr [rdi + PC_BITS], 0
    mov     qword ptr [rdi + PC_PALETTE], 0
    mov     dword ptr [rdi + PC_PALCOUNT], 0
    mov     dword ptr [rdi + PC_PALCAP], 0
    mov     qword ptr [rdi + PC_STORAGE], 0
    mov     qword ptr [rdi + PC_GLOBAL], 0
    mov     dword ptr [rdi + PC_SINGLE], esi
    mov     eax, 1
    ret
.Lpcfill_bad:
    xor     eax, eax
    ret

.global pc_count
.type pc_count, @function
pc_count:
    test    rdi, rdi
    jz      .Lpccnt_zero
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12d, esi
    cmp     dword ptr [rbx + PC_MODE], 0
    jne     .Lpccnt_loop_init
    xor     eax, eax
    cmp     dword ptr [rbx + PC_SINGLE], r12d
    jne     .Lpccnt_ret
    mov     eax, PC_N
    jmp     .Lpccnt_ret
.Lpccnt_loop_init:
    xor     r13d, r13d              # i
    xor     r14d, r14d              # count
.Lpccnt_loop:
    cmp     r13d, PC_N
    jae     .Lpccnt_done
    mov     rdi, rbx
    mov     esi, r13d
    call    pc_get
    cmp     eax, r12d
    jne     .Lpccnt_next
    inc     r14d
.Lpccnt_next:
    inc     r13d
    jmp     .Lpccnt_loop
.Lpccnt_done:
    mov     eax, r14d
.Lpccnt_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lpccnt_zero:
    xor     eax, eax
    ret

.global pc_palette_count
.type pc_palette_count, @function
pc_palette_count:
    test    rdi, rdi
    jz      .Lpcpc_zero
    mov     eax, dword ptr [rdi + PC_MODE]
    test    eax, eax
    jz      .Lpcpc_one
    cmp     eax, 2
    je      .Lpcpc_global
    mov     eax, dword ptr [rdi + PC_PALCOUNT]
    ret
.Lpcpc_one:
    mov     eax, 1
    ret
.Lpcpc_global:
    mov     rax, -1
    ret
.Lpcpc_zero:
    xor     eax, eax
    ret

.global pc_palette_at
.type pc_palette_at, @function
pc_palette_at:
    test    rdi, rdi
    jz      .Lpcpa_bad
    mov     eax, dword ptr [rdi + PC_MODE]
    cmp     eax, 2
    je      .Lpcpa_bad
    test    eax, eax
    jnz     .Lpcpa_pal
    test    esi, esi
    jnz     .Lpcpa_bad
    mov     eax, dword ptr [rdi + PC_SINGLE]
    ret
.Lpcpa_pal:
    cmp     esi, dword ptr [rdi + PC_PALCOUNT]
    jae     .Lpcpa_bad
    mov     rcx, qword ptr [rdi + PC_PALETTE]
    mov     eax, dword ptr [rcx + rsi * 4]
    ret
.Lpcpa_bad:
    mov     rax, -1
    ret

.global pc_bits
.type pc_bits, @function
pc_bits:
    test    rdi, rdi
    jz      .Lpcb_bad
    mov     eax, dword ptr [rdi + PC_BITS]
    ret
.Lpcb_bad:
    mov     rax, -1
    ret

.global pc_mode
.type pc_mode, @function
pc_mode:
    test    rdi, rdi
    jz      .Lpcm_bad
    mov     eax, dword ptr [rdi + PC_MODE]
    ret
.Lpcm_bad:
    mov     rax, -1
    ret

.global pc_is_global
.type pc_is_global, @function
pc_is_global:
    test    rdi, rdi
    jz      .Lpcig_no
    xor     eax, eax
    cmp     dword ptr [rdi + PC_MODE], 2
    sete    al
    movzx   eax, al
    ret
.Lpcig_no:
    xor     eax, eax
    ret

.global pc_get_xyz
.type pc_get_xyz, @function
pc_get_xyz:
    # rdi=pc, esi=x, edx=y, ecx=z
    push    rbx
    mov     rbx, rdi
    cmp     esi, 15
    ja      .Lpcgx_bad
    cmp     edx, 15
    ja      .Lpcgx_bad
    cmp     ecx, 15
    ja      .Lpcgx_bad
    mov     eax, edx
    shl     eax, 8
    mov     edx, ecx
    shl     edx, 4
    or      eax, edx
    or      eax, esi
    mov     rdi, rbx
    mov     esi, eax
    call    pc_get
    pop     rbx
    ret
.Lpcgx_bad:
    mov     rax, -1
    pop     rbx
    ret

.global pc_set_xyz
.type pc_set_xyz, @function
pc_set_xyz:
    # rdi=pc, esi=x, edx=y, ecx=z, r8d=state
    push    rbx
    push    r12
    mov     rbx, rdi
    mov     r12d, r8d
    cmp     esi, 15
    ja      .Lpcsx_bad
    cmp     edx, 15
    ja      .Lpcsx_bad
    cmp     ecx, 15
    ja      .Lpcsx_bad
    mov     eax, edx
    shl     eax, 8
    mov     edx, ecx
    shl     edx, 4
    or      eax, edx
    or      eax, esi
    mov     rdi, rbx
    mov     esi, eax
    mov     edx, r12d
    call    pc_set
    pop     r12
    pop     rbx
    ret
.Lpcsx_bad:
    xor     eax, eax
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
