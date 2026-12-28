.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 phase 14 - Sign block entity text (4 lines, dye, glow, wax)
#
# SignData (224 bytes, zeroed at create):
#   +0    lines[4][48] bytes: each line up to 47 chars + NUL
#   +192  lineLens[4] dwords (0..47)
#   +208  color dword (0..15)
#   +212  glowing dword (0/1)
#   +216  waxed dword (0/1)
#   +220  pad dword
#   total 224
#
# Wire form (224 bytes):
#   +0   magic 0x314E4753 ("SGN1")
#   +4   color, +8 glowing, +12 waxed
#   +16  lineLens[4] dwords
#   +32  lines[4][48] bytes
#   total 224
#
# API:
#   sign_create() -> ptr
#   sign_set_line(rdi=sign, esi=line 0..3, rdx=ptr, ecx=len 0..47) -> 1/0
#   sign_get_line(rdi=sign, esi=line) -> rax ptr or 0
#   sign_line_len(rdi=sign, esi=line) -> eax or -1
#   sign_set_color(rdi=sign, esi=0..15) -> 1/0
#   sign_get_color(rdi=sign) -> eax or -1
#   sign_set_glowing(rdi=sign, esi=0/1) -> 1/0
#   sign_is_glowing(rdi=sign) -> 0/1
#   sign_wax(rdi=sign) -> 1 newly waxed, 2 already, 0 invalid
#   sign_is_waxed(rdi=sign) -> 0/1
#   sign_clear(rdi=sign) -> 1/0 (0 when waxed)
#   sign_copy(rdi=dst, rsi=src) -> 1/0
#   sign_text_length(rdi=sign) -> eax sum of line lengths or -1
#   sign_serialize(rdi=sign, rsi=out, edx=cap) -> eax 224 or 0
#   sign_deserialize(rdi=buf, rsi=len) -> rax sign or 0
# ---------------------------------------------------------------------------

.equ SG_LINES, 0
.equ SG_LINE_STRIDE, 48
.equ SG_LENS, 192
.equ SG_COLOR, 208
.equ SG_GLOWING, 212
.equ SG_WAXED, 216
.equ SG_BYTES, 224

.section .text

.global sign_create
.type sign_create, @function
sign_create:
    sub     rsp, 8
    mov     edi, SG_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Lsgc_ret
    mov     rdi, rax
    xor     esi, esi
    mov     edx, SG_BYTES
    call    rt_memset
.Lsgc_ret:
    add     rsp, 8
    ret

.global sign_set_line
.type sign_set_line, @function
# rdi=sign, esi=line, rdx=ptr, ecx=len -> 1/0
sign_set_line:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsgsl_ret
    cmp     dword ptr [rdi + SG_WAXED], 0
    jne     .Lsgsl_ret
    cmp     esi, 3
    ja      .Lsgsl_ret
    test    esi, esi
    js      .Lsgsl_ret
    cmp     ecx, 47
    ja      .Lsgsl_ret
    test    ecx, ecx
    js      .Lsgsl_ret
    test    ecx, ecx
    jz      .Lsgsl_ok
    test    rdx, rdx
    jz      .Lsgsl_ret
.Lsgsl_ok:
    push    rbx
    push    rbp
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12d, esi
    mov     rbp, rdx
    mov     r13d, ecx
    # clear line buffer
    mov     eax, r12d
    imul    eax, eax, SG_LINE_STRIDE
    lea     rdi, [rbx + rax]
    xor     esi, esi
    mov     edx, SG_LINE_STRIDE
    call    rt_memset
    test    r13d, r13d
    jz      .Lsgsl_store
    mov     eax, r12d
    imul    eax, eax, SG_LINE_STRIDE
    lea     rdi, [rbx + rax]
    mov     rsi, rbp
    mov     edx, r13d
    call    rt_memcpy
    mov     eax, r12d
    imul    eax, eax, SG_LINE_STRIDE
    lea     rdx, [rbx + rax]
    mov     byte ptr [rdx + r13], 0
.Lsgsl_store:
    mov     dword ptr [rbx + SG_LENS + r12*4], r13d
    mov     eax, 1
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
.Lsgsl_ret:
    ret

.global sign_get_line
.type sign_get_line, @function
sign_get_line:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsggl_ret
    cmp     esi, 3
    ja      .Lsggl_ret
    test    esi, esi
    js      .Lsggl_ret
    mov     eax, esi
    imul    eax, eax, SG_LINE_STRIDE
    lea     rdx, [rdi + rax]
    mov     rax, rdx
.Lsggl_ret:
    ret

.global sign_line_len
.type sign_line_len, @function
sign_line_len:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lsgl_l_ret
    cmp     esi, 3
    ja      .Lsgl_l_ret
    test    esi, esi
    js      .Lsgl_l_ret
    mov     eax, dword ptr [rdi + SG_LENS + rsi*4]
.Lsgl_l_ret:
    ret

.global sign_set_color
.type sign_set_color, @function
sign_set_color:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsgsc_ret
    cmp     dword ptr [rdi + SG_WAXED], 0
    jne     .Lsgsc_ret
    cmp     esi, 15
    ja      .Lsgsc_ret
    test    esi, esi
    js      .Lsgsc_ret
    mov     dword ptr [rdi + SG_COLOR], esi
    mov     eax, 1
.Lsgsc_ret:
    ret

.global sign_get_color
.type sign_get_color, @function
sign_get_color:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lsgcgc_ret
    mov     eax, dword ptr [rdi + SG_COLOR]
.Lsgcgc_ret:
    ret

.global sign_set_glowing
.type sign_set_glowing, @function
sign_set_glowing:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsgsg_ret
    cmp     dword ptr [rdi + SG_WAXED], 0
    jne     .Lsgsg_ret
    cmp     esi, 1
    ja      .Lsgsg_ret
    test    esi, esi
    js      .Lsgsg_ret
    mov     dword ptr [rdi + SG_GLOWING], esi
    mov     eax, 1
.Lsgsg_ret:
    ret

.global sign_is_glowing
.type sign_is_glowing, @function
sign_is_glowing:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsgsig_ret
    mov     eax, dword ptr [rdi + SG_GLOWING]
    and     eax, 1
.Lsgsig_ret:
    ret

.global sign_wax
.type sign_wax, @function
sign_wax:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsgw_ret
    cmp     dword ptr [rdi + SG_WAXED], 0
    jne     .Lsgw_already
    mov     dword ptr [rdi + SG_WAXED], 1
    mov     eax, 1
    ret
.Lsgw_already:
    mov     eax, 2
.Lsgw_ret:
    ret

.global sign_is_waxed
.type sign_is_waxed, @function
sign_is_waxed:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsgsw_ret
    mov     eax, dword ptr [rdi + SG_WAXED]
    and     eax, 1
.Lsgsw_ret:
    ret

.global sign_clear
.type sign_clear, @function
sign_clear:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsgcl_ret
    cmp     dword ptr [rdi + SG_WAXED], 0
    jne     .Lsgcl_ret
    push    rbx
    mov     rbx, rdi
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, SG_BYTES
    call    rt_memset
    mov     eax, 1
    pop     rbx
.Lsgcl_ret:
    ret

.global sign_copy
.type sign_copy, @function
# rdi=dst, rsi=src -> 1/0
sign_copy:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsgcp_ret
    test    rsi, rsi
    jz      .Lsgcp_ret
    push    rbx
    push    r12
    sub     rsp, 8
    mov     rbx, rdi
    mov     r12, rsi
    mov     rdi, rbx
    mov     rsi, r12
    mov     edx, SG_BYTES
    call    rt_memcpy
    mov     eax, 1
    add     rsp, 8
    pop     r12
    pop     rbx
.Lsgcp_ret:
    ret

.global sign_text_length
.type sign_text_length, @function
sign_text_length:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lsgtl_ret
    mov     eax, dword ptr [rdi + SG_LENS]
    add     eax, dword ptr [rdi + SG_LENS + 4]
    add     eax, dword ptr [rdi + SG_LENS + 8]
    add     eax, dword ptr [rdi + SG_LENS + 12]
.Lsgtl_ret:
    ret

.global sign_serialize
.type sign_serialize, @function
# rdi=sign, rsi=out, edx=cap -> 224 or 0
sign_serialize:
    push    rbx
    push    rbp
    push    r12
    test    rdi, rdi
    jz      .Lsgser_fail
    test    rsi, rsi
    jz      .Lsgser_fail
    cmp     edx, SG_BYTES
    jb      .Lsgser_fail
    mov     rbx, rdi
    mov     rbp, rsi
    mov     dword ptr [rbp + 0], 0x314E4753
    mov     eax, dword ptr [rbx + SG_COLOR]
    mov     dword ptr [rbp + 4], eax
    mov     eax, dword ptr [rbx + SG_GLOWING]
    mov     dword ptr [rbp + 8], eax
    mov     eax, dword ptr [rbx + SG_WAXED]
    mov     dword ptr [rbp + 12], eax
    # copy 16 bytes of lineLens
    mov     rax, qword ptr [rbx + SG_LENS]
    mov     qword ptr [rbp + 16], rax
    mov     rax, qword ptr [rbx + SG_LENS + 8]
    mov     qword ptr [rbp + 24], rax
    # copy 192 bytes of lines
    lea     rdi, [rbp + 32]
    lea     rsi, [rbx + SG_LINES]
    mov     edx, 192
    call    rt_memcpy
    mov     eax, SG_BYTES
    jmp     .Lsgser_ret
.Lsgser_fail:
    xor     eax, eax
.Lsgser_ret:
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global sign_deserialize
.type sign_deserialize, @function
# rdi=buf, rsi=len -> sign ptr or 0
sign_deserialize:
    push    rbx
    push    rbp
    push    r12
    push    r13
    mov     rbx, rdi
    mov     rbp, rsi
    test    rbx, rbx
    jz      .Lsgde_fail
    cmp     rbp, SG_BYTES
    jb      .Lsgde_fail
    cmp     dword ptr [rbx + 0], 0x314E4753
    jne     .Lsgde_fail
    mov     eax, dword ptr [rbx + 4]
    cmp     eax, 15
    ja      .Lsgde_fail
    mov     eax, dword ptr [rbx + 8]
    cmp     eax, 1
    ja      .Lsgde_fail
    mov     eax, dword ptr [rbx + 12]
    cmp     eax, 1
    ja      .Lsgde_fail
    xor     ecx, ecx
.Lsgde_val:
    cmp     ecx, 4
    jae     .Lsgde_valid
    mov     eax, dword ptr [rbx + 16 + rcx*4]
    cmp     eax, 47
    ja      .Lsgde_fail
    inc     ecx
    jmp     .Lsgde_val
.Lsgde_valid:
    mov     edi, SG_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Lsgde_fail
    mov     r12, rax
    mov     rdi, r12
    xor     esi, esi
    mov     edx, SG_BYTES
    call    rt_memset
    mov     eax, dword ptr [rbx + 4]
    mov     dword ptr [r12 + SG_COLOR], eax
    mov     eax, dword ptr [rbx + 8]
    mov     dword ptr [r12 + SG_GLOWING], eax
    mov     eax, dword ptr [rbx + 12]
    mov     dword ptr [r12 + SG_WAXED], eax
    mov     rax, qword ptr [rbx + 16]
    mov     qword ptr [r12 + SG_LENS], rax
    mov     rax, qword ptr [rbx + 24]
    mov     qword ptr [r12 + SG_LENS + 8], rax
    lea     rdi, [r12 + SG_LINES]
    lea     rsi, [rbx + 32]
    mov     edx, 192
    call    rt_memcpy
    # NUL terminate each line
    xor     ecx, ecx
.Lsgde_nul:
    cmp     ecx, 4
    jae     .Lsgde_ok
    mov     edx, dword ptr [r12 + SG_LENS + rcx*4]
    mov     eax, ecx
    imul    eax, eax, SG_LINE_STRIDE
    lea     rsi, [r12 + rax]
    mov     byte ptr [rsi + rdx], 0
    inc     ecx
    jmp     .Lsgde_nul
.Lsgde_ok:
    mov     rax, r12
    jmp     .Lsgde_ret
.Lsgde_fail:
    xor     eax, eax
.Lsgde_ret:
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
