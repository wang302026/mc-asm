.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 6 - SNBT text parser -> NBT arena object tree
#
#   snbt_parse(rdi=text ptr, rsi=len) -> rax=root NBT node or 0
#
# Supports: compounds {}, lists [], typed arrays [B;..]/[I;..]/[L;..],
# quoted strings ('..' / "..") with \\ \' \" \n \r \t \b \f \uXXXX escapes,
# unquoted bare strings, true/false bytes, integer suffixes b/s/l,
# floating point (decimal/exponent, d/D double, f/F float), whitespace,
# optional trailing commas. Trailing non-whitespace input is rejected.
# Lists require homogeneous element types (as NBT lists do).
# ---------------------------------------------------------------------------

.equ NBT_TYPE, 0
.equ NBT_NAME_LEN, 4
.equ NBT_NAME_PTR, 8
.equ NBT_VALUE, 16
.equ NBT_COUNT, 24
.equ NBT_ELEM_TYPE, 28

.equ SX_TEXT, 0
.equ SX_END, 8
.equ SX_POS, 16
.equ SX_DEPTH, 24

.section .text

# internal: allocate zeroed NBT node with type edi -> rax
.type sx_new_node, @function
sx_new_node:
    push    rbx
    mov     ebx, edi
    mov     edi, 32
    call    rt_alloc
    test    rax, rax
    jz      .Lsxn_ret
    push    rdi
    push    rax
    mov     rdi, rax
    xor     esi, esi
    mov     edx, 32
    call    rt_memset
    pop     rax
    pop     rdi
    mov     dword ptr [rax + NBT_TYPE], ebx
.Lsxn_ret:
    pop     rbx
    ret

# internal: arena copy of len bytes (allocates max(len,1)); rax=copy or 0
.type sx_dup, @function
sx_dup:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     rdi, rsi
    test    rdi, rdi
    jnz     .Lsxd_alloc
    mov     edi, 1
.Lsxd_alloc:
    call    rt_alloc
    test    rax, rax
    jz      .Lsxd_ret
    mov     r13, rax
    test    r12, r12
    jz      .Lsxd_done
    mov     rdi, r13
    mov     rsi, rbx
    mov     rdx, r12
    call    rt_memcpy
.Lsxd_done:
    mov     rax, r13
.Lsxd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

# internal skip whitespace: rdi=ctx
.type sx_skip_ws, @function
sx_skip_ws:
    mov     rax, qword ptr [rdi + SX_POS]
    mov     rcx, qword ptr [rdi + SX_END]
.Lsxw_loop:
    cmp     rax, rcx
    jae     .Lsxw_done
    movzx   edx, byte ptr [rax]
    cmp     edx, ' '
    je      .Lsxw_next
    cmp     edx, 9
    je      .Lsxw_next
    cmp     edx, 10
    je      .Lsxw_next
    cmp     edx, 13
    je      .Lsxw_next
    jmp     .Lsxw_done
.Lsxw_next:
    inc     rax
    jmp     .Lsxw_loop
.Lsxw_done:
    mov     qword ptr [rdi + SX_POS], rax
    ret

# internal expect char: rdi=ctx, esi=char -> eax 1/0
.type sx_expect, @function
sx_expect:
    push    rbx
    push    r12
    mov     rbx, rdi
    mov     r12d, esi
    call    sx_skip_ws
    mov     rax, qword ptr [rbx + SX_POS]
    cmp     rax, qword ptr [rbx + SX_END]
    jae     .Lsxe_no
    cmp     byte ptr [rax], r12b
    jne     .Lsxe_no
    inc     rax
    mov     qword ptr [rbx + SX_POS], rax
    mov     eax, 1
    jmp     .Lsxe_ret
.Lsxe_no:
    xor     eax, eax
.Lsxe_ret:
    pop     r12
    pop     rbx
    ret

# internal grow ptr array: rdi=old, esi=old_count, edx=new_cap -> rax=new or0
.type sx_grow_ptrs, @function
sx_grow_ptrs:
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     rdi, r13
    shl     rdi, 3
    call    rt_alloc
    test    rax, rax
    jz      .Lsxg_ret
    mov     r14, rax
    test    rbx, rbx
    jz      .Lsxg_done
    test    r12d, r12d
    jz      .Lsxg_done
    mov     rdi, r14
    mov     rsi, rbx
    mov     edx, r12d
    shl     rdx, 3
    call    rt_memcpy
.Lsxg_done:
    mov     rax, r14
.Lsxg_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# internal grow byte buffer: rdi=old, esi=old_bytes, edx=new_cap_bytes -> rax=new or0
.type sx_grow_bytes, @function
sx_grow_bytes:
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     rdi, r13
    call    rt_alloc
    test    rax, rax
    jz      .Lsxgb_ret
    mov     r14, rax
    test    rbx, rbx
    jz      .Lsxgb_done
    test    r12d, r12d
    jz      .Lsxgb_done
    mov     rdi, r14
    mov     rsi, rbx
    mov     edx, r12d
    call    rt_memcpy
.Lsxgb_done:
    mov     rax, r14
.Lsxgb_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# internal read bare token into arena: rdi=ctx -> rax=copy ptr, rdx=len (0,0=empty)
.type sx_read_bare, @function
sx_read_bare:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    call    sx_skip_ws
    mov     r12, qword ptr [rbx + SX_POS]
    mov     r13, r12
    mov     rcx, qword ptr [rbx + SX_END]
.Lsxrb_loop:
    cmp     r13, rcx
    jae     .Lsxrb_done
    movzx   edx, byte ptr [r13]
    cmp     edx, ' '
    je      .Lsxrb_done
    cmp     edx, 9
    je      .Lsxrb_done
    cmp     edx, 10
    je      .Lsxrb_done
    cmp     edx, 13
    je      .Lsxrb_done
    cmp     edx, ','
    je      .Lsxrb_done
    cmp     edx, '}'
    je      .Lsxrb_done
    cmp     edx, ']'
    je      .Lsxrb_done
    cmp     edx, ':'
    je      .Lsxrb_done
    cmp     edx, '{'
    je      .Lsxrb_done
    cmp     edx, '['
    je      .Lsxrb_done
    cmp     edx, ';'
    je      .Lsxrb_done
    cmp     edx, '='
    je      .Lsxrb_done
    inc     r13
    jmp     .Lsxrb_loop
.Lsxrb_done:
    mov     qword ptr [rbx + SX_POS], r13
    mov     rsi, r13
    sub     rsi, r12
    test    rsi, rsi
    jz      .Lsxrb_empty
    push    rsi
    mov     rdi, r12
    call    sx_dup
    pop     rdx
    jmp     .Lsxrb_ret
.Lsxrb_empty:
    xor     eax, eax
    xor     edx, edx
.Lsxrb_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

# internal read quoted string into arena: rdi=ctx (pos at quote) -> rax=ptr, rdx=len (0,0=fail)
.type sx_read_quoted, @function
sx_read_quoted:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    mov     rax, qword ptr [rbx + SX_POS]
    movzx   r15d, byte ptr [rax]
    inc     rax
    mov     qword ptr [rbx + SX_POS], rax
    mov     r12, qword ptr [rbx + SX_END]
    sub     r12, rax
    inc     r12                   # max output bytes
    mov     rdi, r12
    call    rt_alloc
    test    rax, rax
    jz      .Lsxrq_fail
    mov     rbp, rax              # out base
    mov     r13, rax              # out cursor
    mov     r14, rax              # start
.Lsxrq_loop:
    mov     rcx, qword ptr [rbx + SX_POS]
    cmp     rcx, qword ptr [rbx + SX_END]
    jae     .Lsxrq_fail
    movzx   eax, byte ptr [rcx]
    inc     rcx
    mov     qword ptr [rbx + SX_POS], rcx
    cmp     eax, r15d
    je      .Lsxrq_done
    cmp     eax, '\\'
    jne     .Lsxrq_plain
    # escape
    cmp     rcx, qword ptr [rbx + SX_END]
    jae     .Lsxrq_fail
    movzx   eax, byte ptr [rcx]
    inc     rcx
    mov     qword ptr [rbx + SX_POS], rcx
    cmp     eax, 'n'
    je      .Lsxrq_nl
    cmp     eax, 't'
    je      .Lsxrq_tab
    cmp     eax, 'r'
    je      .Lsxrq_cr
    cmp     eax, 'b'
    je      .Lsxrq_bs
    cmp     eax, 'f'
    je      .Lsxrq_ff
    cmp     eax, '\\'
    je      .Lsxrq_plain
    cmp     eax, '"'
    je      .Lsxrq_plain
    cmp     eax, 39
    je      .Lsxrq_plain
    cmp     eax, 'u'
    je      .Lsxrq_unicode
    jmp     .Lsxrq_fail
.Lsxrq_nl:
    mov     eax, 10
    jmp     .Lsxrq_plain
.Lsxrq_tab:
    mov     eax, 9
    jmp     .Lsxrq_plain
.Lsxrq_cr:
    mov     eax, 13
    jmp     .Lsxrq_plain
.Lsxrq_bs:
    mov     eax, 8
    jmp     .Lsxrq_plain
.Lsxrq_ff:
    mov     eax, 12
    jmp     .Lsxrq_plain
.Lsxrq_unicode:
    # 4 hex digits -> UTF-8 encode BMP codepoint
    xor     r8d, r8d
    mov     r9d, 4
.Lsxrq_u_loop:
    cmp     rcx, qword ptr [rbx + SX_END]
    jae     .Lsxrq_fail
    movzx   eax, byte ptr [rcx]
    inc     rcx
    mov     qword ptr [rbx + SX_POS], rcx
    cmp     eax, '0'
    jb      .Lsxrq_fail
    cmp     eax, '9'
    jbe     .Lsxrq_u_dig
    or      eax, 0x20
    cmp     eax, 'a'
    jb      .Lsxrq_fail
    cmp     eax, 'f'
    ja      .Lsxrq_fail
    sub     eax, 'a' - 10
    jmp     .Lsxrq_u_add
.Lsxrq_u_dig:
    sub     eax, '0'
.Lsxrq_u_add:
    shl     r8d, 4
    or      r8d, eax
    dec     r9d
    jnz     .Lsxrq_u_loop
    cmp     r8d, 0x7F
    jbe     .Lsxrq_u_ascii
    cmp     r8d, 0x7FF
    jbe     .Lsxrq_u_two
    # three bytes
    mov     eax, r8d
    shr     eax, 12
    or      eax, 0xE0
    mov     byte ptr [r13], al
    inc     r13
    mov     eax, r8d
    shr     eax, 6
    and     eax, 0x3F
    or      eax, 0x80
    mov     byte ptr [r13], al
    inc     r13
    mov     eax, r8d
    and     eax, 0x3F
    or      eax, 0x80
    mov     byte ptr [r13], al
    inc     r13
    jmp     .Lsxrq_loop
.Lsxrq_u_two:
    mov     eax, r8d
    shr     eax, 6
    or      eax, 0xC0
    mov     byte ptr [r13], al
    inc     r13
    mov     eax, r8d
    and     eax, 0x3F
    or      eax, 0x80
    mov     byte ptr [r13], al
    inc     r13
    jmp     .Lsxrq_loop
.Lsxrq_u_ascii:
    mov     eax, r8d
.Lsxrq_plain:
    mov     byte ptr [r13], al
    inc     r13
    jmp     .Lsxrq_loop
.Lsxrq_done:
    mov     rax, rbp
    mov     rdx, r13
    sub     rdx, rbp
    jmp     .Lsxrq_ret
.Lsxrq_fail:
    xor     eax, eax
    xor     edx, edx
.Lsxrq_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# internal parse signed decimal integer token (no suffix): rdi=ptr, rsi=len
# -> rax=value, rdx=ok
.type sx_parse_i64_core, @function
sx_parse_i64_core:
    xor     r8d, r8d               # index
    xor     r9d, r9d               # negative flag
    test    rsi, rsi
    jz      .Lspi_fail
    movzx   eax, byte ptr [rdi]
    cmp     eax, '-'
    jne     .Lspi_plus
    mov     r9d, 1
    inc     r8
    jmp     .Lspi_digits
.Lspi_plus:
    cmp     eax, '+'
    jne     .Lspi_digits
    inc     r8
.Lspi_digits:
    cmp     r8, rsi
    jae     .Lspi_fail
    xor     r10, r10               # accumulator
    mov     r11, 0x7fffffffffffffff
    cmp     r9d, 1
    jne     .Lspi_loop
    mov     r11, 0x8000000000000000
.Lspi_loop:
    cmp     r8, rsi
    jae     .Lspi_done
    movzx   eax, byte ptr [rdi + r8]
    cmp     eax, '0'
    jb      .Lspi_fail
    cmp     eax, '9'
    ja      .Lspi_fail
    sub     eax, '0'
    mov     rcx, 10
    imul    r10, rcx
    jo      .Lspi_fail
    mov     rcx, rax
    add     r10, rcx
    jc      .Lspi_fail
    cmp     r10, r11
    ja      .Lspi_fail
    inc     r8
    jmp     .Lspi_loop
.Lspi_done:
    mov     rax, r10
    test    r9d, r9d
    jz      .Lspi_ok
    neg     rax
.Lspi_ok:
    mov     edx, 1
    ret
.Lspi_fail:
    xor     eax, eax
    xor     edx, edx
    ret

# internal parse number token: rdi=ptr, rsi=len -> rax=node or 0
.type sx_parse_number, @function
sx_parse_number:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi               # ptr
    mov     r12, rsi               # len
    test    r12, r12
    jz      .Lspn_fail
    # true / false
    cmp     r12, 4
    jne     .Lspn_not_bool
    cmp     dword ptr [rbx], 0x65757274   # "true"
    jne     .Lspn_not_bool
    mov     edi, 1
    call    sx_new_node
    test    rax, rax
    jz      .Lspn_fail
    mov     qword ptr [rax + NBT_VALUE], 1
    jmp     .Lspn_ret
.Lspn_not_bool:
    cmp     r12, 5
    jne     .Lspn_num
    cmp     dword ptr [rbx], 0x736c6166   # "fals"
    jne     .Lspn_num
    cmp     byte ptr [rbx + 4], 'e'
    jne     .Lspn_num
    mov     edi, 1
    call    sx_new_node
    test    rax, rax
    jz      .Lspn_fail
    mov     qword ptr [rax + NBT_VALUE], 0
    jmp     .Lspn_ret
.Lspn_num:
    # suffix detection
    xor     r13d, r13d             # suffix char (lowercase) or 0
    mov     r14, r12               # core length
    movzx   eax, byte ptr [rbx + r12 - 1]
    mov     ecx, eax
    or      ecx, 0x20
    cmp     ecx, 'b'
    je      .Lspn_suf
    cmp     ecx, 's'
    je      .Lspn_suf
    cmp     ecx, 'l'
    je      .Lspn_suf
    cmp     ecx, 'f'
    je      .Lspn_suf
    cmp     ecx, 'd'
    je      .Lspn_suf
    jmp     .Lspn_scan
.Lspn_suf:
    mov     r13d, ecx
    dec     r14
    test    r14, r14
    jz      .Lspn_fail
.Lspn_scan:
    # scan core for '.', 'e/E' and validate charset
    xor     r15d, r15d             # flags: bit0 dot, bit1 exp, bit2 digit
    xor     ecx, ecx
.Lspn_scan_loop:
    cmp     rcx, r14
    jae     .Lspn_scanned
    movzx   eax, byte ptr [rbx + rcx]
    cmp     eax, '0'
    jb      .Lspn_sc_notdig
    cmp     eax, '9'
    ja      .Lspn_sc_notdig
    or      r15d, 4
    inc     rcx
    jmp     .Lspn_scan_loop
.Lspn_sc_notdig:
    cmp     eax, '.'
    je      .Lspn_dot
    cmp     eax, 'e'
    je      .Lspn_exp
    cmp     eax, 'E'
    je      .Lspn_exp
    cmp     eax, '+'
    je      .Lspn_sign
    cmp     eax, '-'
    je      .Lspn_sign
    jmp     .Lspn_fail
.Lspn_dot:
    test    r15d, 1
    jnz     .Lspn_fail
    or      r15d, 1
    inc     rcx
    jmp     .Lspn_scan_loop
.Lspn_exp:
    test    r15d, 2
    jnz     .Lspn_fail
    or      r15d, 2
    inc     rcx
    # optional sign after e
    cmp     rcx, r14
    jae     .Lspn_fail
    movzx   eax, byte ptr [rbx + rcx]
    cmp     eax, '+'
    je      .Lspn_exp_sign
    cmp     eax, '-'
    jne     .Lspn_scan_loop
.Lspn_exp_sign:
    inc     rcx
    jmp     .Lspn_scan_loop
.Lspn_sign:
    # sign only allowed at position 0
    test    rcx, rcx
    jz      .Lspn_sign_ok
    jmp     .Lspn_fail
.Lspn_sign_ok:
    inc     rcx
    jmp     .Lspn_scan_loop
.Lspn_scanned:
    test    r15d, 4
    jz      .Lspn_fail
    # decide integer vs floating
    test    r15d, 3
    jnz     .Lspn_float
    cmp     r13d, 'f'
    je      .Lspn_float
    cmp     r13d, 'd'
    je      .Lspn_float
    # integer: parse core
    mov     rdi, rbx
    mov     rsi, r14
    call    sx_parse_i64_core
    test    rdx, rdx
    jz      .Lspn_fail
    # choose tag by suffix or default int
    cmp     r13d, 'b'
    je      .Lspn_int_byte
    cmp     r13d, 's'
    je      .Lspn_int_short
    cmp     r13d, 'l'
    je      .Lspn_int_long
    # default int 32-bit, no suffix
    test    r13d, r13d
    jnz     .Lspn_fail
    movsxd  rcx, eax
    cmp     rax, rcx
    jne     .Lspn_fail
    mov     edi, 3
    push    rax
    call    sx_new_node
    pop     rcx
    test    rax, rax
    jz      .Lspn_fail
    mov     dword ptr [rax + NBT_VALUE], ecx
    jmp     .Lspn_ret
.Lspn_int_byte:
    cmp     rax, -128
    jl      .Lspn_fail
    cmp     rax, 127
    jg      .Lspn_fail
    mov     edi, 1
    push    rax
    call    sx_new_node
    pop     rcx
    test    rax, rax
    jz      .Lspn_fail
    movzx   ecx, cl
    mov     qword ptr [rax + NBT_VALUE], rcx
    jmp     .Lspn_ret
.Lspn_int_short:
    cmp     rax, -32768
    jl      .Lspn_fail
    cmp     rax, 32767
    jg      .Lspn_fail
    mov     edi, 2
    push    rax
    call    sx_new_node
    pop     rcx
    test    rax, rax
    jz      .Lspn_fail
    movzx   ecx, cx
    mov     qword ptr [rax + NBT_VALUE], rcx
    jmp     .Lspn_ret
.Lspn_int_long:
    mov     edi, 4
    push    rax
    call    sx_new_node
    pop     rcx
    test    rax, rax
    jz      .Lspn_fail
    mov     qword ptr [rax + NBT_VALUE], rcx
    jmp     .Lspn_ret
.Lspn_float:
    # manual decimal parse: sign, digits, frac count, exponent
    xor     r8d, r8d               # index
    xor     r9d, r9d               # negative
    movzx   eax, byte ptr [rbx]
    cmp     eax, '-'
    jne     .Lspn_fl_plus
    mov     r9d, 1
    inc     r8
    jmp     .Lspn_fl_scan
.Lspn_fl_plus:
    cmp     eax, '+'
    jne     .Lspn_fl_scan
    inc     r8
.Lspn_fl_scan:
    xorpd   xmm0, xmm0             # mantissa double
    xor     r10d, r10d             # frac digits count
    xor     r11d, r11d             # seen dot
    xor     r15d, r15d             # explicit exponent
    xor     ecx, ecx               # exp sign negative
.Lspn_fl_loop:
    cmp     r8, r14
    jae     .Lspn_fl_finish
    movzx   eax, byte ptr [rbx + r8]
    cmp     eax, '0'
    jb      .Lspn_fl_other
    cmp     eax, '9'
    ja      .Lspn_fl_other
    sub     eax, '0'
    mulsd   xmm0, qword ptr [rip + .Lten]
    cvtsi2sd xmm1, eax
    addsd   xmm0, xmm1
    test    r11d, r11d
    jz      .Lspn_fl_next
    inc     r10d
.Lspn_fl_next:
    inc     r8
    jmp     .Lspn_fl_loop
.Lspn_fl_other:
    cmp     eax, '.'
    jne     .Lspn_fl_exp
    mov     r11d, 1
    inc     r8
    jmp     .Lspn_fl_loop
.Lspn_fl_exp:
    cmp     eax, 'e'
    je      .Lspn_fl_exp_go
    cmp     eax, 'E'
    jne     .Lspn_fail
.Lspn_fl_exp_go:
    inc     r8
    cmp     r8, r14
    jae     .Lspn_fail
    movzx   eax, byte ptr [rbx + r8]
    cmp     eax, '-'
    jne     .Lspn_fl_exp_plus
    mov     ecx, 1
    inc     r8
    jmp     .Lspn_fl_exp_digits
.Lspn_fl_exp_plus:
    cmp     eax, '+'
    jne     .Lspn_fl_exp_digits
    inc     r8
.Lspn_fl_exp_digits:
    cmp     r8, r14
    jae     .Lspn_fl_finish
    movzx   eax, byte ptr [rbx + r8]
    cmp     eax, '0'
    jb      .Lspn_fail
    cmp     eax, '9'
    ja      .Lspn_fail
    sub     eax, '0'
    imul    r15d, r15d, 10
    add     r15d, eax
    cmp     r15d, 400
    ja      .Lspn_fail
    inc     r8
    jmp     .Lspn_fl_exp_digits
.Lspn_fl_finish:
    # effective exponent = (exp_neg ? -r15 : r15) - frac_digits
    test    ecx, ecx
    jz      .Lspn_fl_pos
    neg     r15d
.Lspn_fl_pos:
    sub     r15d, r10d
    test    r15d, r15d
    jz      .Lspn_fl_sign
    js      .Lspn_fl_div
.Lspn_fl_mul_loop:
    mulsd   xmm0, qword ptr [rip + .Lten]
    dec     r15d
    jnz     .Lspn_fl_mul_loop
    jmp     .Lspn_fl_sign
.Lspn_fl_div:
    neg     r15d
    cmp     r15d, 400
    ja      .Lspn_fail
.Lspn_fl_div_loop:
    divsd   xmm0, qword ptr [rip + .Lten]
    dec     r15d
    jnz     .Lspn_fl_div_loop
.Lspn_fl_sign:
    test    r9d, r9d
    jz      .Lspn_fl_type
    xorpd   xmm0, xmmword ptr [rip + .Lsignbit]
.Lspn_fl_type:
    cmp     r13d, 'f'
    je      .Lspn_float32
    mov     edi, 6
    sub     rsp, 8
    movsd   qword ptr [rsp], xmm0
    call    sx_new_node
    movsd   xmm0, qword ptr [rsp]
    add     rsp, 8
    test    rax, rax
    jz      .Lspn_fail
    movsd   qword ptr [rax + NBT_VALUE], xmm0
    jmp     .Lspn_ret
.Lspn_float32:
    cvtsd2ss xmm0, xmm0
    movd    r12d, xmm0
    mov     edi, 5
    call    sx_new_node
    test    rax, rax
    jz      .Lspn_fail
    mov     dword ptr [rax + NBT_VALUE], r12d
    jmp     .Lspn_ret
.Lspn_fail:
    xor     eax, eax
.Lspn_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# internal parse string value (quoted or bare) -> NBT String node
.type sx_parse_string, @function
sx_parse_string:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    call    sx_skip_ws
    mov     rax, qword ptr [rbx + SX_POS]
    cmp     rax, qword ptr [rbx + SX_END]
    jae     .Lsxs_fail
    movzx   ecx, byte ptr [rax]
    cmp     ecx, '"'
    je      .Lsxs_quoted
    cmp     ecx, 39
    je      .Lsxs_quoted
    mov     rdi, rbx
    call    sx_read_bare
    test   rdx, rdx
    jz      .Lsxs_fail
    mov     r12, rax
    mov     r13, rdx
    jmp     .Lsxs_node
.Lsxs_quoted:
    mov     rdi, rbx
    call    sx_read_quoted
    test    rdx, rdx
    jz      .Lsxs_fail
    mov     r12, rax
    mov     r13, rdx
.Lsxs_node:
    mov     edi, 8
    call    sx_new_node
    test    rax, rax
    jz      .Lsxs_fail
    mov     qword ptr [rax + NBT_VALUE], r12
    mov     dword ptr [rax + NBT_COUNT], r13d
    jmp     .Lsxs_ret
.Lsxs_fail:
    xor     eax, eax
.Lsxs_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

# internal parse compound: rdi=ctx -> rax=node or 0
.type sx_parse_compound, @function
sx_parse_compound:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24
    mov     rbx, rdi
    inc     qword ptr [rbx + SX_DEPTH]
    cmp     qword ptr [rbx + SX_DEPTH], 512
    ja      .Lsxc_fail_dec
    mov     rdi, rbx
    mov     esi, '{'
    call    sx_expect
    test    eax, eax
    jz      .Lsxc_fail_dec
    mov     edi, 10
    call    sx_new_node
    test    rax, rax
    jz      .Lsxc_fail_dec
    mov     rbp, rax               # node
    mov     r12, 0                 # children ptr
    xor     r13d, r13d             # count
    mov     r14d, 4                # cap
    mov     edi, 32
    call    rt_alloc
    test    rax, rax
    jz      .Lsxc_fail_dec
    mov     r12, rax
    mov     qword ptr [rbp + NBT_VALUE], r12
    mov     dword ptr [rbp + NBT_COUNT], 0
.Lsxc_loop:
    mov     rdi, rbx
    call    sx_skip_ws
    mov     rax, qword ptr [rbx + SX_POS]
    cmp     rax, qword ptr [rbx + SX_END]
    jae     .Lsxc_fail_dec
    cmp     byte ptr [rax], '}'
    je      .Lsxc_close
    # read key
    movzx   ecx, byte ptr [rax]
    cmp     ecx, '"'
    je      .Lsxc_key_quoted
    cmp     ecx, 39
    je      .Lsxc_key_quoted
    mov     rdi, rbx
    call    sx_read_bare
    test    rdx, rdx
    jz      .Lsxc_fail_dec
    mov     qword ptr [rsp], rax   # key ptr
    mov     qword ptr [rsp + 8], rdx  # key len
    jmp     .Lsxc_key_ok
.Lsxc_key_quoted:
    mov     rdi, rbx
    call    sx_read_quoted
    test    rdx, rdx
    jz      .Lsxc_fail_dec
    mov     qword ptr [rsp], rax
    mov     qword ptr [rsp + 8], rdx
.Lsxc_key_ok:
    mov     rdi, rbx
    mov     esi, ':'
    call    sx_expect
    test    eax, eax
    jz      .Lsxc_fail_dec
    mov     rdi, rbx
    call    sx_parse_value
    test    rax, rax
    jz      .Lsxc_fail_dec
    mov     r15, rax               # child
    # attach name
    mov     rcx, qword ptr [rsp]
    mov     rdx, qword ptr [rsp + 8]
    mov     qword ptr [r15 + NBT_NAME_PTR], rcx
    mov     dword ptr [r15 + NBT_NAME_LEN], edx
    # grow if count == cap
    cmp     r13d, r14d
    jb      .Lsxc_store
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, r14d
    shl     edx, 1
    call    sx_grow_ptrs
    test    rax, rax
    jz      .Lsxc_fail_dec
    mov     r12, rax
    shl     r14d, 1
    mov     qword ptr [rbp + NBT_VALUE], r12
.Lsxc_store:
    mov     qword ptr [r12 + r13 * 8], r15
    inc     r13d
    mov     dword ptr [rbp + NBT_COUNT], r13d
    # comma or }
    mov     rdi, rbx
    call    sx_skip_ws
    mov     rax, qword ptr [rbx + SX_POS]
    cmp     rax, qword ptr [rbx + SX_END]
    jae     .Lsxc_fail_dec
    cmp     byte ptr [rax], ','
    jne     .Lsxc_loop
    inc     rax
    mov     qword ptr [rbx + SX_POS], rax
    jmp     .Lsxc_loop
.Lsxc_close:
    inc     rax
    mov     qword ptr [rbx + SX_POS], rax
    dec     qword ptr [rbx + SX_DEPTH]
    mov     rax, rbp
    jmp     .Lsxc_ret
.Lsxc_fail_dec:
    dec     qword ptr [rbx + SX_DEPTH]
    xor     eax, eax
.Lsxc_ret:
    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# internal parse typed array: rdi=ctx, esi=tag type (7/11/12) -> rax=node or 0
# caller has already consumed "[B;" / "[I;" / "[L;"
.type sx_parse_array, @function
sx_parse_array:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24
    mov     rbx, rdi               # ctx
    mov     r15d, esi              # tag type
    mov     edi, esi
    call    sx_new_node
    test    rax, rax
    jz      .Lsxa_fail
    mov     qword ptr [rsp], rax   # node
    mov     r14d, 1                # element size
    cmp     r15d, 11
    jne     .Lsxa_notint
    mov     r14d, 4
.Lsxa_notint:
    cmp     r15d, 12
    jne     .Lsxa_cap
    mov     r14d, 8
.Lsxa_cap:
    mov     ebp, 16                # element capacity
    mov     edi, ebp
    imul    edi, r14d
    call    rt_alloc
    test    rax, rax
    jz      .Lsxa_fail
    mov     r13, rax               # data buffer
    mov     rax, qword ptr [rsp]
    mov     qword ptr [rax + NBT_VALUE], r13
    xor     r12d, r12d             # count
.Lsxa_loop:
    mov     rdi, rbx
    call    sx_skip_ws
    mov     rax, qword ptr [rbx + SX_POS]
    cmp     rax, qword ptr [rbx + SX_END]
    jae     .Lsxa_fail
    cmp     byte ptr [rax], ']'
    je      .Lsxa_close
    mov     rdi, rbx
    call    sx_read_bare
    test    rdx, rdx
    jz      .Lsxa_fail
    # strip matching suffix
    mov     ecx, edx
    cmp     r15d, 7
    jne     .Lsxa_chk_long
    movzx   r8d, byte ptr [rax + rdx - 1]
    or      r8d, 0x20
    cmp     r8d, 'b'
    jne     .Lsxa_have_tok
    dec     rdx
    jmp     .Lsxa_have_tok
.Lsxa_chk_long:
    cmp     r15d, 12
    jne     .Lsxa_have_tok
    movzx   r8d, byte ptr [rax + rdx - 1]
    or      r8d, 0x20
    cmp     r8d, 'l'
    jne     .Lsxa_have_tok
    dec     rdx
.Lsxa_have_tok:
    test    rdx, rdx
    jz      .Lsxa_fail
    push    rcx
    mov     rdi, rax
    mov     rsi, rdx
    call    sx_parse_i64_core
    pop     rcx
    test    rdx, rdx
    jz      .Lsxa_fail
    # range check
    cmp     r15d, 7
    jne     .Lsxa_chk_int
    cmp     rax, -128
    jl      .Lsxa_fail
    cmp     rax, 127
    jg      .Lsxa_fail
    jmp     .Lsxa_room
.Lsxa_chk_int:
    cmp     r15d, 11
    jne     .Lsxa_room
    movsxd  rcx, eax
    cmp     rax, rcx
    jne     .Lsxa_fail
.Lsxa_room:
    cmp     r12d, ebp
    jb      .Lsxa_write
    mov     rdi, r13
    mov     esi, r12d
    imul    esi, r14d
    mov     edx, ebp
    shl     edx, 1
    imul    edx, r14d
    call    sx_grow_bytes
    test    rax, rax
    jz      .Lsxa_fail
    mov     r13, rax
    shl     ebp, 1
    mov     rcx, qword ptr [rsp]
    mov     qword ptr [rcx + NBT_VALUE], r13
.Lsxa_write:
    mov     rcx, r12
    imul    rcx, r14
    cmp     r15d, 7
    je      .Lsxa_wbyte
    cmp     r15d, 11
    je      .Lsxa_wint
    bswap   rax
    mov     qword ptr [r13 + rcx], rax
    jmp     .Lsxa_wnext
.Lsxa_wint:
    bswap   eax
    mov     dword ptr [r13 + rcx], eax
    jmp     .Lsxa_wnext
.Lsxa_wbyte:
    mov     byte ptr [r13 + rcx], al
.Lsxa_wnext:
    inc     r12d
    mov     rdi, rbx
    call    sx_skip_ws
    mov     rax, qword ptr [rbx + SX_POS]
    cmp     rax, qword ptr [rbx + SX_END]
    jae     .Lsxa_fail
    cmp     byte ptr [rax], ','
    je      .Lsxa_comma
    cmp     byte ptr [rax], ']'
    je      .Lsxa_close
    jmp     .Lsxa_fail
.Lsxa_comma:
    inc     rax
    mov     qword ptr [rbx + SX_POS], rax
    jmp     .Lsxa_loop
.Lsxa_close:
    inc     rax
    mov     qword ptr [rbx + SX_POS], rax
    mov     rax, qword ptr [rsp]
    mov     dword ptr [rax + NBT_COUNT], r12d
    jmp     .Lsxa_ret
.Lsxa_fail:
    xor     eax, eax
.Lsxa_ret:
    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# internal parse list / typed array: rdi=ctx -> rax=node or 0
.type sx_parse_list, @function
sx_parse_list:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    inc     qword ptr [rbx + SX_DEPTH]
    cmp     qword ptr [rbx + SX_DEPTH], 512
    ja      .Lsxl_fail_dec
    mov     rdi, rbx
    mov     esi, '['
    call    sx_expect
    test    eax, eax
    jz      .Lsxl_fail_dec
    # typed array prefix? B;/I;/L;
    mov     rdi, rbx
    call    sx_skip_ws
    mov     rax, qword ptr [rbx + SX_POS]
    lea     rcx, [rax + 1]
    cmp     rcx, qword ptr [rbx + SX_END]
    jae     .Lsxl_normal
    cmp     byte ptr [rax + 1], ';'
    jne     .Lsxl_normal
    movzx   edx, byte ptr [rax]
    mov     r15d, 0
    cmp     edx, 'B'
    je      .Lsxl_arr_b
    cmp     edx, 'I'
    je      .Lsxl_arr_i
    cmp     edx, 'L'
    je      .Lsxl_arr_l
    jmp     .Lsxl_normal
.Lsxl_arr_b:
    mov     r15d, 7
    jmp     .Lsxl_typed
.Lsxl_arr_i:
    mov     r15d, 11
    jmp     .Lsxl_typed
.Lsxl_arr_l:
    mov     r15d, 12
.Lsxl_typed:
    add     rax, 2
    mov     qword ptr [rbx + SX_POS], rax
    mov     rdi, rbx
    mov     esi, r15d
    call    sx_parse_array
    mov     r15, rax
    dec     qword ptr [rbx + SX_DEPTH]
    mov     rax, r15
    jmp     .Lsxl_ret
.Lsxl_normal:
    mov     edi, 9
    call    sx_new_node
    test    rax, rax
    jz      .Lsxl_fail_dec
    mov     rbp, rax               # node
    mov     edi, 32
    call    rt_alloc
    test    rax, rax
    jz      .Lsxl_fail_dec
    mov     r12, rax               # children
    mov     qword ptr [rbp + NBT_VALUE], r12
    mov     dword ptr [rbp + NBT_COUNT], 0
    mov     dword ptr [rbp + NBT_ELEM_TYPE], 0
    xor     r13d, r13d             # count
    mov     r14d, 4                # cap
    mov     rdi, rbx
    call    sx_skip_ws
    mov     rax, qword ptr [rbx + SX_POS]
    cmp     rax, qword ptr [rbx + SX_END]
    jae     .Lsxl_fail_dec
    cmp     byte ptr [rax], ']'
    je      .Lsxl_close
    # first element
    mov     rdi, rbx
    call    sx_parse_value
    test    rax, rax
    jz      .Lsxl_fail_dec
    mov     r15, rax
    mov     eax, dword ptr [r15 + NBT_TYPE]
    test    eax, eax
    jz      .Lsxl_fail_dec
    mov     dword ptr [rbp + NBT_ELEM_TYPE], eax
    mov     qword ptr [r12], r15
    inc     r13d
    mov     dword ptr [rbp + NBT_COUNT], r13d
.Lsxl_loop:
    mov     rdi, rbx
    call    sx_skip_ws
    mov     rax, qword ptr [rbx + SX_POS]
    cmp     rax, qword ptr [rbx + SX_END]
    jae     .Lsxl_fail_dec
    cmp     byte ptr [rax], ','
    je      .Lsxl_comma
    cmp     byte ptr [rax], ']'
    je      .Lsxl_close
    jmp     .Lsxl_fail_dec
.Lsxl_comma:
    inc     rax
    mov     qword ptr [rbx + SX_POS], rax
    mov     rdi, rbx
    call    sx_skip_ws
    mov     rax, qword ptr [rbx + SX_POS]
    cmp     rax, qword ptr [rbx + SX_END]
    jae     .Lsxl_fail_dec
    cmp     byte ptr [rax], ']'
    je      .Lsxl_close
    mov     rdi, rbx
    call    sx_parse_value
    test    rax, rax
    jz      .Lsxl_fail_dec
    mov     r15, rax
    mov     eax, dword ptr [r15 + NBT_TYPE]
    cmp     eax, dword ptr [rbp + NBT_ELEM_TYPE]
    jne     .Lsxl_fail_dec
    cmp     r13d, r14d
    jb      .Lsxl_store
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, r14d
    shl     edx, 1
    call    sx_grow_ptrs
    test    rax, rax
    jz      .Lsxl_fail_dec
    mov     r12, rax
    shl     r14d, 1
    mov     qword ptr [rbp + NBT_VALUE], r12
.Lsxl_store:
    mov     qword ptr [r12 + r13 * 8], r15
    inc     r13d
    mov     dword ptr [rbp + NBT_COUNT], r13d
    jmp     .Lsxl_loop
.Lsxl_close:
    inc     rax
    mov     qword ptr [rbx + SX_POS], rax
    dec     qword ptr [rbx + SX_DEPTH]
    mov     rax, rbp
    jmp     .Lsxl_ret
.Lsxl_fail_dec:
    dec     qword ptr [rbx + SX_DEPTH]
    xor     eax, eax
.Lsxl_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# internal parse any value: rdi=ctx -> rax=node or 0
.type sx_parse_value, @function
sx_parse_value:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    cmp     qword ptr [rbx + SX_DEPTH], 512
    jae     .Lsxv_fail
    mov     rdi, rbx
    call    sx_skip_ws
    mov     rax, qword ptr [rbx + SX_POS]
    cmp     rax, qword ptr [rbx + SX_END]
    jae     .Lsxv_fail
    movzx   ecx, byte ptr [rax]
    cmp     ecx, '{'
    je      .Lsxv_compound
    cmp     ecx, '['
    je      .Lsxv_list
    cmp     ecx, '"'
    je      .Lsxv_string
    cmp     ecx, 39
    je      .Lsxv_string
    # bare token: try number, else string
    mov     rdi, rbx
    call    sx_read_bare
    test    rdx, rdx
    jz      .Lsxv_fail
    mov     r12, rax
    mov     r13, rdx
    mov     rdi, r12
    mov     rsi, r13
    call    sx_parse_number
    test    rax, rax
    jnz     .Lsxv_ret
    # numeric-looking bare token that failed validation is an error, not a string
    movzx   eax, byte ptr [r12]
    cmp     eax, '0'
    jb      .Lsxv_negchk
    cmp     eax, '9'
    jbe     .Lsxv_fail
.Lsxv_negchk:
    cmp     eax, '-'
    je      .Lsxv_fail
    cmp     eax, '+'
    je      .Lsxv_fail
    cmp     eax, '.'
    je      .Lsxv_fail
.Lsxv_strtok:
    mov     edi, 8
    call    sx_new_node
    test    rax, rax
    jz      .Lsxv_fail
    mov     qword ptr [rax + NBT_VALUE], r12
    mov     dword ptr [rax + NBT_COUNT], r13d
    jmp     .Lsxv_ret
.Lsxv_compound:
    mov     rdi, rbx
    call    sx_parse_compound
    jmp     .Lsxv_ret
.Lsxv_list:
    mov     rdi, rbx
    call    sx_parse_list
    jmp     .Lsxv_ret
.Lsxv_string:
    mov     rdi, rbx
    call    sx_parse_string
    jmp     .Lsxv_ret
.Lsxv_fail:
    xor     eax, eax
.Lsxv_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global snbt_parse
.type snbt_parse, @function
# rdi=text ptr, rsi=len -> rax=root node or 0
snbt_parse:
    push    rbx
    sub     rsp, 40
    test    rdi, rdi
    jz      .Lsnbt_fail
    test    rsi, rsi
    jz      .Lsnbt_fail
    mov     qword ptr [rsp + SX_TEXT], rdi
    lea     rax, [rdi + rsi]
    mov     qword ptr [rsp + SX_END], rax
    mov     qword ptr [rsp + SX_POS], rdi
    mov     qword ptr [rsp + SX_DEPTH], 0
    mov     rdi, rsp
    call    sx_parse_value
    test    rax, rax
    jz      .Lsnbt_fail
    mov     rbx, rax
    mov     rdi, rsp
    call    sx_skip_ws
    mov     rax, qword ptr [rsp + SX_POS]
    cmp     rax, qword ptr [rsp + SX_END]
    jne     .Lsnbt_fail
    mov     rax, rbx
    jmp     .Lsnbt_ret
.Lsnbt_fail:
    xor     eax, eax
.Lsnbt_ret:
    add     rsp, 40
    pop     rbx
    ret

.section .rodata
.align 8
.Lten: .double 10.0
.align 16
.Lsignbit: .quad 0x8000000000000000, 0

.section .note.GNU-stack,"",@progbits
