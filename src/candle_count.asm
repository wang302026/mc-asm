.intel_syntax noprefix

# candle_count — 蜡烛数量/点燃 candles 1..4 / lit 0/1
# 内存 16B: +0 candles 0..4; +4 lit 0..1; rest reserved
# wire 24B: magic 0x31434443, +4.. fields; rest 0
.set CDC_SIZE, 16
.set CDC_WIRE, 24
.set CDC_MAGIC, 0x31434443
.set CDC_CANDLES, 0
.set CDC_CANDLES_MAX, 4
.set CDC_LIT, 4
.set CDC_LIT_MAX, 1

.section .text

.global candle_count_create
.type candle_count_create, @function
candle_count_create:
    sub     rsp, 8
    mov     edi, CDC_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LCDC_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
    mov     dword ptr [rax + 0], 1
.LCDC_cr_ret:
    add     rsp, 8
    ret

.global candle_count_get_candles
.type candle_count_get_candles, @function
candle_count_get_candles:
    test    rdi, rdi
    jz      .LCDC_g_candles_bad
    mov     eax, dword ptr [rdi + CDC_CANDLES]
    ret
.LCDC_g_candles_bad:
    mov     eax, -1
    ret

.global candle_count_get_lit
.type candle_count_get_lit, @function
candle_count_get_lit:
    test    rdi, rdi
    jz      .LCDC_g_lit_bad
    mov     eax, dword ptr [rdi + CDC_LIT]
    ret
.LCDC_g_lit_bad:
    mov     eax, -1
    ret


.global candle_count_is_lit
.type candle_count_is_lit, @function
candle_count_is_lit:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCDC_il_ret
    cmp     dword ptr [rdi + CDC_LIT], 0
    je      .LCDC_il_ret
    mov     eax, 1
.LCDC_il_ret:
    ret

.global candle_count_add
.type candle_count_add, @function
candle_count_add:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCDC_ad_ret
    cmp     dword ptr [rdi + CDC_CANDLES], 4
    jae     .LCDC_ad_ret
    inc     dword ptr [rdi + CDC_CANDLES]
    mov     eax, 1
.LCDC_ad_ret:
    ret

.global candle_count_set_lit
.type candle_count_set_lit, @function
candle_count_set_lit:
    test    rdi, rdi
    jz      .LCDC_sl_zero
    xor     ecx, ecx
    test    esi, esi
    setnz   cl
    mov     eax, dword ptr [rdi + CDC_LIT]
    cmp     eax, ecx
    je      .LCDC_sl_zero
    mov     dword ptr [rdi + CDC_LIT], ecx
    mov     eax, 1
    ret
.LCDC_sl_zero:
    xor     eax, eax
    ret

.global candle_count_reset
.type candle_count_reset, @function
candle_count_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCDC_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     dword ptr [rdi + 0], 1
    mov     eax, 1
.LCDC_rs_ret:
    ret

.global candle_count_copy
.type candle_count_copy, @function
candle_count_copy:
    test    rdi, rdi
    jz      .LCDC_cp_bad
    test    rsi, rsi
    jz      .LCDC_cp_bad
    mov     edx, CDC_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LCDC_cp_bad:
    xor     eax, eax
    ret

.global candle_count_equals
.type candle_count_equals, @function
candle_count_equals:
    cmp     rdi, rsi
    je      .LCDC_eq_yes
    test    rdi, rdi
    jz      .LCDC_eq_no
    test    rsi, rsi
    jz      .LCDC_eq_no
    mov     eax, dword ptr [rdi + CDC_CANDLES]
    cmp     eax, dword ptr [rsi + CDC_CANDLES]
    jne     .LCDC_eq_no
    mov     eax, dword ptr [rdi + CDC_LIT]
    cmp     eax, dword ptr [rsi + CDC_LIT]
    jne     .LCDC_eq_no
.LCDC_eq_yes:
    mov     eax, 1
    ret
.LCDC_eq_no:
    xor     eax, eax
    ret

.global candle_count_clear
.type candle_count_clear, @function
candle_count_clear:
    test    rdi, rdi
    jz      .LCDC_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LCDC_cc_ret:
    ret

.global candle_count_serialize
.type candle_count_serialize, @function
candle_count_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LCDC_ser_ret
    test    rsi, rsi
    jz      .LCDC_ser_ret
    cmp     edx, CDC_WIRE
    jl      .LCDC_ser_ret
    mov     ecx, dword ptr [rdi + CDC_CANDLES]
    cmp     ecx, CDC_CANDLES_MAX
    ja      .LCDC_ser_ret
    mov     ecx, dword ptr [rdi + CDC_LIT]
    cmp     ecx, CDC_LIT_MAX
    ja      .LCDC_ser_ret
    cmp     dword ptr [rdi + CDC_CANDLES], 1
    jb      .LCDC_ser_ret
    mov     dword ptr [rsi + 0], CDC_MAGIC
    mov     ecx, dword ptr [rdi + CDC_CANDLES]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + CDC_LIT]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, CDC_WIRE
.LCDC_ser_ret:
    ret

.global candle_count_deserialize
.type candle_count_deserialize, @function
candle_count_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LCDC_de_ret
    cmp     esi, CDC_WIRE
    jl      .LCDC_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], CDC_MAGIC
    jne     .LCDC_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, CDC_CANDLES_MAX
    ja      .LCDC_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, CDC_LIT_MAX
    ja      .LCDC_de_no
    mov     r13, rcx
    cmp     r12, 1
    jb      .LCDC_de_no
    call    candle_count_create
    test    rax, rax
    jz      .LCDC_de_ret
    mov     dword ptr [rax + CDC_CANDLES], r12d
    mov     dword ptr [rax + CDC_LIT], r13d
    jmp     .LCDC_de_ret
.LCDC_de_no:
    xor     eax, eax
.LCDC_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
