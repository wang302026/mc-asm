.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 31 - Text command script -> InputState
#
# Lets a scripted demo or a line-oriented stdin console drive the same
# InputState used by the client frame loop.
#
# Grammar (one command per NUL-terminated line, surrounding whitespace ignored):
#   +w | -w | +s | -s | +a | -a | +d | -d
#   +space | -space | +shift | -shift | +ctrl | -ctrl
#   attack down | attack up | use down | use up
#   mouse <dx> <dy>
#   hotbar <delta>
#   clear
#   # comment      // comment      (empty lines also ignored)
#
# API:
#   input_script_apply(rdi=InputState, rsi=line_cstr)
#       -> eax 1 applied / 0 blank-or-comment / -1 invalid command
# ---------------------------------------------------------------------------

.equ IS_ENTRY_PTR, 0
.equ IS_ENTRY_LEN, 8
.equ IS_ENTRY_ACTION, 12
.equ IS_ENTRY_ARG1, 16
.equ IS_ENTRY_ARG2, 20
.equ IS_ENTRY_SIZE, 24

.equ IS_ACT_KEY, 1
.equ IS_ACT_BUTTON, 2
.equ IS_ACT_CLEAR, 3

.equ SYS_none, 0

.section .rodata
s_pw:    .ascii "+w"
s_mw:    .ascii "-w"
s_ps:    .ascii "+s"
s_ms:    .ascii "-s"
s_pa:    .ascii "+a"
s_ma:    .ascii "-a"
s_pd:    .ascii "+d"
s_md:    .ascii "-d"
s_psp:   .ascii "+space"
s_msp:   .ascii "-space"
s_psh:   .ascii "+shift"
s_msh:   .ascii "-shift"
s_pct:   .ascii "+ctrl"
s_mct:   .ascii "-ctrl"
s_atk_d: .ascii "attack down"
s_atk_u: .ascii "attack up"
s_use_d: .ascii "use down"
s_use_u: .ascii "use up"
s_clear: .ascii "clear"
s_mouse: .ascii "mouse"
s_hotbar:.ascii "hotbar"

.align 8
is_table:
    .quad s_pw
    .long 2, IS_ACT_KEY, 0, 1
    .quad s_mw
    .long 2, IS_ACT_KEY, 0, 0
    .quad s_ps
    .long 2, IS_ACT_KEY, 1, 1
    .quad s_ms
    .long 2, IS_ACT_KEY, 1, 0
    .quad s_pa
    .long 2, IS_ACT_KEY, 2, 1
    .quad s_ma
    .long 2, IS_ACT_KEY, 2, 0
    .quad s_pd
    .long 2, IS_ACT_KEY, 3, 1
    .quad s_md
    .long 2, IS_ACT_KEY, 3, 0
    .quad s_psp
    .long 6, IS_ACT_KEY, 4, 1
    .quad s_msp
    .long 6, IS_ACT_KEY, 4, 0
    .quad s_psh
    .long 6, IS_ACT_KEY, 5, 1
    .quad s_msh
    .long 6, IS_ACT_KEY, 5, 0
    .quad s_pct
    .long 5, IS_ACT_KEY, 6, 1
    .quad s_mct
    .long 5, IS_ACT_KEY, 6, 0
    .quad s_atk_d
    .long 11, IS_ACT_BUTTON, 0, 1
    .quad s_atk_u
    .long 9, IS_ACT_BUTTON, 0, 0
    .quad s_use_d
    .long 8, IS_ACT_BUTTON, 1, 1
    .quad s_use_u
    .long 6, IS_ACT_BUTTON, 1, 0
    .quad s_clear
    .long 5, IS_ACT_CLEAR, 0, 0
is_table_end:

.section .text

# script_ws(edi=char) -> eax 1 if space/tab/CR/LF
.type script_ws, @function
script_ws:
    mov     eax, edi
    cmp     al, ' '
    je      .Lsws_yes
    cmp     al, 9
    je      .Lsws_yes
    cmp     al, 10
    je      .Lsws_yes
    cmp     al, 13
    je      .Lsws_yes
    xor     eax, eax
    ret
.Lsws_yes:
    mov     eax, 1
    ret

# script_parse_int(rdi=ptr, rsi=end, rdx=out_dword)
#   -> rax = pointer after integer, or 0 on failure/overflow
.type script_parse_int, @function
script_parse_int:
    mov     r8, rdi                     # p
    mov     r9, rsi                     # end
    mov     r10, rdx                    # out
.Lspi_skip1:
    cmp     r8, r9
    jae     .Lspi_fail
    movzx   eax, byte ptr [r8]
    cmp     al, ' '
    je      .Lspi_skip1_inc
    cmp     al, 9
    je      .Lspi_skip1_inc
    jmp     .Lspi_sign
.Lspi_skip1_inc:
    inc     r8
    jmp     .Lspi_skip1
.Lspi_sign:
    mov     r11d, 1                     # sign
    cmp     al, '-'
    jne     .Lspi_plus
    mov     r11d, -1
    inc     r8
    jmp     .Lspi_digits_start
.Lspi_plus:
    cmp     al, '+'
    jne     .Lspi_digits_start
    inc     r8
.Lspi_digits_start:
    xor     ecx, ecx                    # digit count
    xor     rax, rax                    # magnitude (64-bit)
.Lspi_digit_loop:
    cmp     r8, r9
    jae     .Lspi_digits_end
    movzx   edx, byte ptr [r8]
    sub     edx, '0'
    cmp     edx, 9
    ja      .Lspi_digits_end
    imul    rax, rax, 10
    add     rax, rdx
    cmp     rax, 2147483647
    ja      .Lspi_fail
    inc     r8
    inc     ecx
    jmp     .Lspi_digit_loop
.Lspi_digits_end:
    test    ecx, ecx
    jz      .Lspi_fail
    test    r11d, r11d
    jns     .Lspi_store
    neg     eax
.Lspi_store:
    mov     dword ptr [r10], eax
    mov     rax, r8
    ret
.Lspi_fail:
    xor     eax, eax
    ret

# script_skip_ws(rdi=p, rsi=end) -> rax=p
.type script_skip_ws, @function
script_skip_ws:
    mov     rax, rdi
.Lssw_loop:
    cmp     rax, rsi
    jae     .Lssw_done
    movzx   ecx, byte ptr [rax]
    cmp     cl, ' '
    je      .Lssw_inc
    cmp     cl, 9
    je      .Lssw_inc
    jmp     .Lssw_done
.Lssw_inc:
    inc     rax
    jmp     .Lssw_loop
.Lssw_done:
    ret

# ---------------------------------------------------------------------------
.global input_script_apply
.type input_script_apply, @function
input_script_apply:
    test    rdi, rdi
    jz      .Lisa_bad_direct
    test    rsi, rsi
    jz      .Lisa_bad_direct
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 32
    mov     rbx, rdi                    # input
    mov     r12, rsi                    # line start
    # trim leading whitespace
.Lisa_lead:
    movzx   eax, byte ptr [r12]
    test    al, al
    jz      .Lisa_blank
    cmp     al, ' '
    je      .Lisa_lead_inc
    cmp     al, 9
    je      .Lisa_lead_inc
    cmp     al, 13
    je      .Lisa_lead_inc
    cmp     al, 10
    je      .Lisa_lead_inc
    jmp     .Lisa_comment
.Lisa_lead_inc:
    inc     r12
    jmp     .Lisa_lead
.Lisa_comment:
    cmp     byte ptr [r12], '#'
    je      .Lisa_blank
    cmp     byte ptr [r12], '/'
    jne     .Lisa_measure
    cmp     byte ptr [r12 + 1], '/'
    je      .Lisa_blank
.Lisa_measure:
    mov     rdi, r12
    call    rt_strlen
    mov     r13, rax                    # length
.Lisa_trim:
    test    r13, r13
    jz      .Lisa_blank
    movzx   eax, byte ptr [r12 + r13 - 1]
    cmp     al, ' '
    je      .Lisa_trim_dec
    cmp     al, 9
    je      .Lisa_trim_dec
    cmp     al, 13
    je      .Lisa_trim_dec
    cmp     al, 10
    je      .Lisa_trim_dec
    jmp     .Lisa_table
.Lisa_trim_dec:
    dec     r13
    jmp     .Lisa_trim

.Lisa_table:
    lea     r14, [rip + is_table]
    lea     r15, [rip + is_table_end]
.Lisa_table_loop:
    cmp     r14, r15
    jae     .Lisa_prefix
    mov     eax, dword ptr [r14 + IS_ENTRY_LEN]
    cmp     rax, r13
    jne     .Lisa_table_next
    mov     rdi, r12
    mov     rsi, qword ptr [r14 + IS_ENTRY_PTR]
    mov     rdx, r13
    call    rt_memcmp
    test    eax, eax
    jnz     .Lisa_table_next
    mov     eax, dword ptr [r14 + IS_ENTRY_ACTION]
    cmp     eax, IS_ACT_KEY
    je      .Lisa_act_key
    cmp     eax, IS_ACT_BUTTON
    je      .Lisa_act_button
    # clear
    mov     rdi, rbx
    call    input_clear
    mov     eax, 1
    jmp     .Lisa_done
.Lisa_act_key:
    mov     rdi, rbx
    mov     esi, dword ptr [r14 + IS_ENTRY_ARG1]
    mov     edx, dword ptr [r14 + IS_ENTRY_ARG2]
    call    input_set_key
    test    eax, eax
    js      .Lisa_bad
    mov     eax, 1
    jmp     .Lisa_done
.Lisa_act_button:
    mov     rdi, rbx
    mov     esi, dword ptr [r14 + IS_ENTRY_ARG1]
    mov     edx, dword ptr [r14 + IS_ENTRY_ARG2]
    call    input_set_button
    test    eax, eax
    js      .Lisa_bad
    mov     eax, 1
    jmp     .Lisa_done
.Lisa_table_next:
    add     r14, IS_ENTRY_SIZE
    jmp     .Lisa_table_loop

.Lisa_prefix:
    # mouse / hotbar variable-argument commands
    cmp     r13, 5
    jb      .Lisa_bad
    mov     rdi, r12
    lea     rsi, [rip + s_mouse]
    mov     edx, 5
    call    rt_memcmp
    test    eax, eax
    jnz     .Lisa_try_hotbar
    cmp     r13, 5
    je      .Lisa_bad
    movzx   eax, byte ptr [r12 + 5]
    cmp     al, ' '
    jne     .Lisa_bad
    lea     r14, [r12 + 5]
    lea     r15, [r12 + r13]
    mov     rdi, r14
    mov     rsi, r15
    lea     rdx, [rsp + 0]
    call    script_parse_int
    test    rax, rax
    jz      .Lisa_bad
    mov     rdi, rax
    mov     rsi, r15
    call    script_skip_ws
    cmp     rax, r15
    jae     .Lisa_bad
    mov     rdi, rax
    mov     rsi, r15
    lea     rdx, [rsp + 4]
    call    script_parse_int
    test    rax, rax
    jz      .Lisa_bad
    mov     rdi, rax
    mov     rsi, r15
    call    script_skip_ws
    cmp     rax, r15
    jb      .Lisa_bad
    mov     rdi, rbx
    mov     esi, dword ptr [rsp + 0]
    mov     edx, dword ptr [rsp + 4]
    call    input_mouse_move
    test    eax, eax
    jz      .Lisa_bad
    mov     eax, 1
    jmp     .Lisa_done
.Lisa_try_hotbar:
    cmp     r13, 6
    jb      .Lisa_bad
    mov     rdi, r12
    lea     rsi, [rip + s_hotbar]
    mov     edx, 6
    call    rt_memcmp
    test    eax, eax
    jnz     .Lisa_bad
    cmp     r13, 6
    je      .Lisa_bad
    movzx   eax, byte ptr [r12 + 6]
    cmp     al, ' '
    jne     .Lisa_bad
    lea     rdi, [r12 + 6]
    lea     rsi, [r12 + r13]
    lea     rdx, [rsp + 0]
    call    script_parse_int
    test    rax, rax
    jz      .Lisa_bad
    mov     rdi, rax
    lea     rsi, [r12 + r13]
    call    script_skip_ws
    lea     rcx, [r12 + r13]
    cmp     rax, rcx
    jb      .Lisa_bad
    mov     rdi, rbx
    mov     esi, dword ptr [rsp + 0]
    call    input_hotbar_scroll
    test    eax, eax
    jz      .Lisa_bad
    mov     eax, 1
    jmp     .Lisa_done
.Lisa_blank:
    xor     eax, eax
    jmp     .Lisa_done
.Lisa_bad:
    mov     eax, -1
.Lisa_done:
    add     rsp, 32
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lisa_bad_direct:
    mov     eax, -1
    ret

.section .note.GNU-stack,"",@progbits
