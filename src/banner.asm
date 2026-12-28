.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 phase 16 - Banner (base color + up to 6 pattern layers)
#
# Banner (32 bytes):
#   +0   layerCount dword 0..6
#   +4   baseColor dword 0..15
#   +8   layers[6] x 4 bytes:
#          +0 pattern word 0..41
#          +2 color byte 0..15
#          +3 pad
#   total 32
#
# Wire (40 bytes):
#   +0  magic 0x31524E42 ("BNR1")
#   +4  baseColor dword
#   +8  layerCount dword
#   +12 reserved dword 0
#   +16 layers[6] x 4 (same layout)
#   total 40
#
# API:
#   banner_create() -> ptr
#   banner_set_base(rdi, esi color 0..15) -> 1/0
#   banner_base(rdi) -> eax or -1
#   banner_add_pattern(rdi, esi pattern 0..41, edx color 0..15) -> 1/0
#   banner_remove_last(rdi) -> 1/0
#   banner_count(rdi) -> eax 0..6 or -1
#   banner_layer_pattern(rdi, esi idx) -> eax or -1
#   banner_layer_color(rdi, esi idx) -> eax or -1
#   banner_copy(rdi dst, rsi src) -> 1/0
#   banner_equals(rdi, rsi) -> 1/0
#   banner_clear(rdi) -> void
#   banner_color_rgb(edi color 0..15) -> eax 0xRRGGBB or -1
#   banner_serialize(rdi, rsi out, edx cap) -> 40/0
#   banner_deserialize(rdi buf, rsi len) -> rax banner or 0
# ---------------------------------------------------------------------------

.equ BAN_LAYERS, 0
.equ BAN_BASE, 4
.equ BAN_ARR, 8
.equ BAN_MAX, 6
.equ BAN_PATTERNS, 42
.equ BAN_BYTES, 32
.equ BAN_WIRE, 40

.section .rodata
.align 4
banner_rgb_table:
    .long 0xF9FFFE, 0xF9801D, 0xC74EBD, 0x3AB3DA
    .long 0xFED83D, 0x80C71F, 0xF38BAA, 0x474F52
    .long 0x9D9D97, 0x169C9C, 0x8932B8, 0x3C44AA
    .long 0x835432, 0x5E7C16, 0xB02E26, 0x1D1D21

.section .text

.global banner_create
.type banner_create, @function
banner_create:
    sub     rsp, 8
    mov     edi, BAN_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Lbc_ret
    mov     rdi, rax
    xor     esi, esi
    mov     edx, BAN_BYTES
    call    rt_memset
.Lbc_ret:
    add     rsp, 8
    ret

.global banner_set_base
.type banner_set_base, @function
# rdi=banner, esi=color 0..15 -> 1/0
banner_set_base:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbsb_ret
    cmp     esi, 15
    ja      .Lbsb_ret
    test    esi, esi
    js      .Lbsb_ret
    mov     dword ptr [rdi + BAN_BASE], esi
    mov     eax, 1
.Lbsb_ret:
    ret

.global banner_base
.type banner_base, @function
banner_base:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lbb_ret
    mov     eax, dword ptr [rdi + BAN_BASE]
.Lbb_ret:
    ret

.global banner_add_pattern
.type banner_add_pattern, @function
# rdi=banner, esi=pattern 0..41, edx=color 0..15 -> 1 ok, 0 invalid/full
banner_add_pattern:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbap_ret
    cmp     esi, BAN_PATTERNS - 1
    ja      .Lbap_ret
    test    esi, esi
    js      .Lbap_ret
    cmp     edx, 15
    ja      .Lbap_ret
    test    edx, edx
    js      .Lbap_ret
    mov     ecx, dword ptr [rdi + BAN_LAYERS]
    cmp     ecx, BAN_MAX
    jae     .Lbap_ret
    test    ecx, ecx
    js      .Lbap_ret
    mov     eax, ecx
    shl     eax, 2
    lea     r8, [rdi + BAN_ARR]
    add     r8, rax
    mov     word ptr [r8], si
    mov     byte ptr [r8 + 2], dl
    mov     byte ptr [r8 + 3], 0
    inc     ecx
    mov     dword ptr [rdi + BAN_LAYERS], ecx
    mov     eax, 1
.Lbap_ret:
    ret

.global banner_remove_last
.type banner_remove_last, @function
# rdi=banner -> 1 removed, 0 empty/invalid
banner_remove_last:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbrl_ret
    mov     ecx, dword ptr [rdi + BAN_LAYERS]
    cmp     ecx, 1
    jb      .Lbrl_ret
    cmp     ecx, BAN_MAX
    ja      .Lbrl_ret
    dec     ecx
    mov     dword ptr [rdi + BAN_LAYERS], ecx
    mov     eax, ecx
    shl     eax, 2
    lea     r8, [rdi + BAN_ARR]
    add     r8, rax
    mov     dword ptr [r8], 0
    mov     eax, 1
.Lbrl_ret:
    ret

.global banner_count
.type banner_count, @function
banner_count:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lbcn_ret
    mov     eax, dword ptr [rdi + BAN_LAYERS]
    cmp     eax, BAN_MAX
    ja      .Lbcn_bad
.Lbcn_ret:
    ret
.Lbcn_bad:
    mov     eax, -1
    ret

# internal: layer ptr; rdi=banner, esi=idx -> rax ptr or 0
.type banner_layer_ptr, @function
banner_layer_ptr:
    test    rdi, rdi
    jz      .Lblp_bad
    test    esi, esi
    js      .Lblp_bad
    cmp     esi, BAN_MAX - 1
    ja      .Lblp_bad
    mov     eax, dword ptr [rdi + BAN_LAYERS]
    cmp     eax, BAN_MAX
    ja      .Lblp_bad
    cmp     esi, eax
    jae     .Lblp_bad
    mov     eax, esi
    shl     eax, 2
    lea     rdx, [rdi + BAN_ARR]
    add     rax, rdx
    ret
.Lblp_bad:
    xor     eax, eax
    ret

.global banner_layer_pattern
.type banner_layer_pattern, @function
banner_layer_pattern:
    sub     rsp, 8
    call    banner_layer_ptr
    test    rax, rax
    jz      .Lblpat_bad
    movzx   eax, word ptr [rax]
    add     rsp, 8
    ret
.Lblpat_bad:
    mov     eax, -1
    add     rsp, 8
    ret

.global banner_layer_color
.type banner_layer_color, @function
banner_layer_color:
    sub     rsp, 8
    call    banner_layer_ptr
    test    rax, rax
    jz      .Lblcol_bad
    movzx   eax, byte ptr [rax + 2]
    add     rsp, 8
    ret
.Lblcol_bad:
    mov     eax, -1
    add     rsp, 8
    ret

.global banner_copy
.type banner_copy, @function
# rdi=dst, rsi=src -> 1/0
banner_copy:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbcp_ret
    test    rsi, rsi
    jz      .Lbcp_ret
    cmp     rdi, rsi
    je      .Lbcp_same
    mov     eax, dword ptr [rsi + BAN_LAYERS]
    cmp     eax, BAN_MAX
    ja      .Lbcp_bad
    mov     ecx, dword ptr [rsi + BAN_BASE]
    cmp     ecx, 15
    ja      .Lbcp_bad
    mov     dword ptr [rdi + BAN_LAYERS], eax
    mov     dword ptr [rdi + BAN_BASE], ecx
    xor     ecx, ecx
.Lbcp_loop:
    cmp     ecx, BAN_MAX
    jae     .Lbcp_ok
    mov     edx, ecx
    shl     edx, 2
    lea     r8, [rsi + BAN_ARR]
    lea     r9, [rdi + BAN_ARR]
    mov     r10d, dword ptr [r8 + rdx]
    mov     dword ptr [r9 + rdx], r10d
    inc     ecx
    jmp     .Lbcp_loop
.Lbcp_same:
    mov     eax, 1
    ret
.Lbcp_ok:
    mov     eax, 1
    ret
.Lbcp_bad:
    xor     eax, eax
.Lbcp_ret:
    ret

.global banner_equals
.type banner_equals, @function
# rdi=a, rsi=b -> 1/0
banner_equals:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbeq_ret
    test    rsi, rsi
    jz      .Lbeq_ret
    mov     ecx, dword ptr [rdi + BAN_LAYERS]
    cmp     ecx, BAN_MAX
    ja      .Lbeq_len
    cmp     ecx, dword ptr [rsi + BAN_LAYERS]
    jne     .Lbeq_ret
    mov     edx, dword ptr [rdi + BAN_BASE]
    cmp     edx, dword ptr [rsi + BAN_BASE]
    jne     .Lbeq_ret
    mov     r8d, ecx                   # layerCount
    xor     ecx, ecx
.Lbeq_loop:
    cmp     ecx, r8d
    jae     .Lbeq_yes
    mov     edx, ecx
    shl     edx, 2
    lea     r9, [rdi + BAN_ARR]
    lea     r10, [rsi + BAN_ARR]
    movzx   eax, word ptr [r9 + rdx]
    cmp     ax, word ptr [r10 + rdx]
    jne     .Lbeq_no
    movzx   eax, byte ptr [r9 + rdx + 2]
    cmp     al, byte ptr [r10 + rdx + 2]
    jne     .Lbeq_no
    inc     ecx
    jmp     .Lbeq_loop
.Lbeq_yes:
    mov     eax, 1
    ret
.Lbeq_len:
    xor     eax, eax
    ret
.Lbeq_no:
    xor     eax, eax
.Lbeq_ret:
    ret

.global banner_clear
.type banner_clear, @function
banner_clear:
    test    rdi, rdi
    jz      .Lbcl_ret
    mov     dword ptr [rdi + BAN_LAYERS], 0
    mov     dword ptr [rdi + BAN_BASE], 0
    mov     qword ptr [rdi + BAN_ARR], 0
    mov     qword ptr [rdi + BAN_ARR + 8], 0
    mov     qword ptr [rdi + BAN_ARR + 16], 0
.Lbcl_ret:
    ret

.global banner_color_rgb
.type banner_color_rgb, @function
# edi=color 0..15 -> eax packed RGB or -1
banner_color_rgb:
    mov     eax, -1
    cmp     edi, 15
    ja      .Lbcr_ret
    test    edi, edi
    js      .Lbcr_ret
    lea     rdx, [rip + banner_rgb_table]
    mov     eax, dword ptr [rdx + rdi*4]
.Lbcr_ret:
    ret

# internal: validate a 32-byte banner struct -> eax 1/0
.type banner_validate, @function
banner_validate:
    test    rdi, rdi
    jz      .Lbv_bad
    mov     ecx, dword ptr [rdi + BAN_LAYERS]
    cmp     ecx, BAN_MAX
    ja      .Lbv_bad
    mov     edx, dword ptr [rdi + BAN_BASE]
    cmp     edx, 15
    ja      .Lbv_bad
    xor     r8d, r8d
.Lbv_loop:
    cmp     r8d, ecx
    jae     .Lbv_ok
    mov     eax, r8d
    shl     eax, 2
    lea     r9, [rdi + BAN_ARR]
    add     r9, rax
    movzx   eax, word ptr [r9]
    cmp     eax, BAN_PATTERNS - 1
    ja      .Lbv_bad
    movzx   eax, byte ptr [r9 + 2]
    cmp     eax, 15
    ja      .Lbv_bad
    inc     r8d
    jmp     .Lbv_loop
.Lbv_ok:
    mov     eax, 1
    ret
.Lbv_bad:
    xor     eax, eax
    ret

.global banner_serialize
.type banner_serialize, @function
# rdi=banner, rsi=out, edx=cap -> 40/0
banner_serialize:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     rbp, rsi
    mov     r12d, edx
    xor     eax, eax
    test    rbx, rbx
    jz      .Lbser_ret
    test    rbp, rbp
    jz      .Lbser_ret
    cmp     r12d, BAN_WIRE
    jb      .Lbser_ret
    mov     rdi, rbx
    call    banner_validate
    test    eax, eax
    jz      .Lbser_bad
    mov     rdi, rbp
    xor     esi, esi
    mov     edx, BAN_WIRE
    call    rt_memset
    mov     dword ptr [rbp], 0x31524E42
    mov     eax, dword ptr [rbx + BAN_BASE]
    mov     dword ptr [rbp + 4], eax
    mov     eax, dword ptr [rbx + BAN_LAYERS]
    mov     dword ptr [rbp + 8], eax
    xor     ecx, ecx
.Lbser_loop:
    cmp     ecx, BAN_MAX
    jae     .Lbser_ok
    mov     eax, ecx
    shl     eax, 2
    lea     r8, [rbx + BAN_ARR]
    lea     r9, [rbp + 16]
    mov     r10d, dword ptr [r8 + rax]
    mov     dword ptr [r9 + rax], r10d
    inc     ecx
    jmp     .Lbser_loop
.Lbser_ok:
    mov     eax, BAN_WIRE
    jmp     .Lbser_ret
.Lbser_bad:
    xor     eax, eax
.Lbser_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global banner_deserialize
.type banner_deserialize, @function
# rdi=buf, rsi=len -> rax banner or 0
banner_deserialize:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     rbp, rsi
    xor     eax, eax
    test    rbx, rbx
    jz      .Lbde_ret
    cmp     rbp, BAN_WIRE
    jb      .Lbde_ret
    cmp     dword ptr [rbx], 0x31524E42
    jne     .Lbde_ret
    mov     eax, dword ptr [rbx + 4]
    cmp     eax, 15
    ja      .Lbde_bad
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, BAN_MAX
    ja      .Lbde_bad
    xor     r8d, r8d
.Lbde_loop:
    cmp     r8d, ecx
    jae     .Lbde_valid
    mov     eax, r8d
    shl     eax, 2
    lea     r9, [rbx + 16]
    add     r9, rax
    movzx   eax, word ptr [r9]
    cmp     eax, BAN_PATTERNS - 1
    ja      .Lbde_bad
    movzx   eax, byte ptr [r9 + 2]
    cmp     eax, 15
    ja      .Lbde_bad
    inc     r8d
    jmp     .Lbde_loop
.Lbde_valid:
    mov     edi, BAN_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Lbde_ret
    mov     r12, rax
    mov     rdi, r12
    xor     esi, esi
    mov     edx, BAN_BYTES
    call    rt_memset
    mov     eax, dword ptr [rbx + 4]
    mov     dword ptr [r12 + BAN_BASE], eax
    mov     eax, dword ptr [rbx + 8]
    mov     dword ptr [r12 + BAN_LAYERS], eax
    xor     ecx, ecx
.Lbde_copy:
    cmp     ecx, BAN_MAX
    jae     .Lbde_done
    mov     eax, ecx
    shl     eax, 2
    lea     r8, [rbx + 16]
    lea     r9, [r12 + BAN_ARR]
    mov     r10d, dword ptr [r8 + rax]
    mov     dword ptr [r9 + rax], r10d
    inc     ecx
    jmp     .Lbde_copy
.Lbde_done:
    mov     rax, r12
    jmp     .Lbde_ret
.Lbde_bad:
    xor     eax, eax
.Lbde_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
