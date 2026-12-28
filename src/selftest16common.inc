.intel_syntax noprefix

.macro X1 fn, lbl, val
    mov     rdi, r13
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro X2 fn, arg, lbl, val
    mov     rdi, r13
    mov     esi, \arg
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro X1N fn, lbl, val
    xor     edi, edi
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro X2N fn, arg, lbl, val
    xor     edi, edi
    mov     esi, \arg
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro XRAW lbl, val
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro XSER fn, lbl, val
    mov     rdi, r13
    lea     rsi, [rip + x16_buf]
    mov     edx, 24
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro XSERN fn, lbl, val
    xor     edi, edi
    lea     rsi, [rip + x16_buf]
    mov     edx, 24
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro XSERC fn, lbl, val
    mov     rdi, r13
    lea     rsi, [rip + x16_buf]
    mov     edx, 23
    call    \fn
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro XWORD lbl, off, val
    mov     eax, dword ptr [rip + x16_buf + \off]
    mov     edi, eax
    mov     esi, \val
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro XDEN fn, lbl
    lea     rdi, [rip + x16_buf]
    mov     esi, 23
    call    \fn
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro XDMG fn, lbl, magic
    mov     dword ptr [rip + x16_buf], \magic
    lea     rdi, [rip + x16_buf]
    mov     esi, 24
    call    \fn
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro XDVAL fn, off, val, lbl
    mov     dword ptr [rip + x16_buf + \off], \val
    lea     rdi, [rip + x16_buf]
    mov     esi, 24
    call    \fn
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.macro XDOK fn, lbl
    lea     rdi, [rip + x16_buf]
    mov     esi, 24
    call    \fn
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + \lbl]
    call    t16x_chk
.endm

.section .bss
.align 16
x16_buf:    .skip 64
