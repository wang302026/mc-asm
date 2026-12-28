.intel_syntax noprefix

# ---------------------------------------------------------------------------
# brewing_stand_brew.asm — 酿造台燃料 0..20、酿造倒计时 0..400
#
# 内存结构（16 字节）：
#   +0 brew_time dword 0..400
#   +4 fuel      dword 0..20
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   brewing_stand_brew_create() -> 全 0
#   get_brew_time / get_fuel / is_brewing（brew_time>0）（NULL -1/0）
#   add_fuel(this, amount 1..20): 非法 0；fuel=min(20,fuel+amount) 返回 1
#   begin(this): brew_time!=0 或 fuel==0 返回 0；否则 fuel--, brew_time=400 返回 1
#   tick(this): brew_time==0 返回 0；否则 brew_time--，减到 0 返回 1
#   reset(this): 全 0 返回 1
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'BRW1' = 0x31575242
#   +4 brew_time, +8 fuel, +12 reserved, +16 reserved qword 0
#   校验：brew_time≤400；fuel≤20
# ---------------------------------------------------------------------------

.set BW_TIME, 0
.set BW_FUEL, 4
.set BW_SIZE, 16
.set BW_WIRE, 24
.set BW_MAGIC, 0x31575242
.set BW_TMAX, 400
.set BW_FMAX, 20

.section .text

.global brewing_stand_brew_create
.type brewing_stand_brew_create, @function
brewing_stand_brew_create:
    sub     rsp, 8
    mov     edi, BW_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lbw_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lbw_cr_ret:
    add     rsp, 8
    ret

.global brewing_stand_brew_get_brew_time
.type brewing_stand_brew_get_brew_time, @function
brewing_stand_brew_get_brew_time:
    test    rdi, rdi
    jz      .Lbw_bad
    mov     eax, dword ptr [rdi + BW_TIME]
    ret
.Lbw_bad:
    mov     eax, -1
    ret

.global brewing_stand_brew_get_fuel
.type brewing_stand_brew_get_fuel, @function
brewing_stand_brew_get_fuel:
    test    rdi, rdi
    jz      .Lbw_bad
    mov     eax, dword ptr [rdi + BW_FUEL]
    ret

.global brewing_stand_brew_is_brewing
.type brewing_stand_brew_is_brewing, @function
brewing_stand_brew_is_brewing:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbw_ib_ret
    cmp     dword ptr [rdi + BW_TIME], 0
    jne     .Lbw_ib_yes
    ret
.Lbw_ib_yes:
    mov     eax, 1
.Lbw_ib_ret:
    ret

.global brewing_stand_brew_add_fuel
.type brewing_stand_brew_add_fuel, @function
brewing_stand_brew_add_fuel:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbw_af_ret
    cmp     esi, 1
    jb      .Lbw_af_ret
    cmp     esi, BW_FMAX
    ja      .Lbw_af_ret
    mov     ecx, dword ptr [rdi + BW_FUEL]
    add     ecx, esi
    cmp     ecx, BW_FMAX
    jbe     .Lbw_af_store
    mov     ecx, BW_FMAX
.Lbw_af_store:
    mov     dword ptr [rdi + BW_FUEL], ecx
    mov     eax, 1
.Lbw_af_ret:
    ret

.global brewing_stand_brew_begin
.type brewing_stand_brew_begin, @function
brewing_stand_brew_begin:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbw_bg_ret
    cmp     dword ptr [rdi + BW_TIME], 0
    jne     .Lbw_bg_ret
    cmp     dword ptr [rdi + BW_FUEL], 0
    je      .Lbw_bg_ret
    dec     dword ptr [rdi + BW_FUEL]
    mov     dword ptr [rdi + BW_TIME], BW_TMAX
    mov     eax, 1
.Lbw_bg_ret:
    ret

.global brewing_stand_brew_tick
.type brewing_stand_brew_tick, @function
brewing_stand_brew_tick:
    test    rdi, rdi
    jz      .Lbw_tk_null
    mov     eax, dword ptr [rdi + BW_TIME]
    test    eax, eax
    jz      .Lbw_tk_zero
    dec     eax
    mov     dword ptr [rdi + BW_TIME], eax
    test    eax, eax
    jnz     .Lbw_tk_zero
    mov     eax, 1
    ret
.Lbw_tk_zero:
    xor     eax, eax
    ret
.Lbw_tk_null:
    mov     eax, -1
    ret

.global brewing_stand_brew_reset
.type brewing_stand_brew_reset, @function
brewing_stand_brew_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbw_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lbw_rs_ret:
    ret

.global brewing_stand_brew_copy
.type brewing_stand_brew_copy, @function
brewing_stand_brew_copy:
    test    rdi, rdi
    jz      .Lbw_cp_bad
    test    rsi, rsi
    jz      .Lbw_cp_bad
    mov     edx, BW_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lbw_cp_bad:
    xor     eax, eax
    ret

.global brewing_stand_brew_equals
.type brewing_stand_brew_equals, @function
brewing_stand_brew_equals:
    cmp     rdi, rsi
    je      .Lbw_eq_yes
    test    rdi, rdi
    jz      .Lbw_eq_no
    test    rsi, rsi
    jz      .Lbw_eq_no
    mov     eax, dword ptr [rdi + BW_TIME]
    cmp     eax, dword ptr [rsi + BW_TIME]
    jne     .Lbw_eq_no
    mov     eax, dword ptr [rdi + BW_FUEL]
    cmp     eax, dword ptr [rsi + BW_FUEL]
    jne     .Lbw_eq_no
.Lbw_eq_yes:
    mov     eax, 1
    ret
.Lbw_eq_no:
    xor     eax, eax
    ret

.global brewing_stand_brew_clear
.type brewing_stand_brew_clear, @function
brewing_stand_brew_clear:
    test    rdi, rdi
    jz      .Lbw_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lbw_cc_ret:
    ret

# edi=time, esi=fuel -> eax 1/0
.type bw_fields_valid, @function
bw_fields_valid:
    cmp     edi, BW_TMAX
    ja      .Lbw_fv_bad
    cmp     esi, BW_FMAX
    ja      .Lbw_fv_bad
    mov     eax, 1
    ret
.Lbw_fv_bad:
    xor     eax, eax
    ret

.global brewing_stand_brew_serialize
.type brewing_stand_brew_serialize, @function
brewing_stand_brew_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbw_ser_ret
    test    rsi, rsi
    jz      .Lbw_ser_ret
    cmp     edx, BW_WIRE
    jl      .Lbw_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + BW_TIME]
    mov     esi, dword ptr [rbx + BW_FUEL]
    call    bw_fields_valid
    test    eax, eax
    jz      .Lbw_ser_bad
    mov     dword ptr [r12 + 0], BW_MAGIC
    mov     eax, dword ptr [rbx + BW_TIME]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + BW_FUEL]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, BW_WIRE
    jmp     .Lbw_ser_pop
.Lbw_ser_bad:
    xor     eax, eax
.Lbw_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lbw_ser_ret:
    ret

.global brewing_stand_brew_deserialize
.type brewing_stand_brew_deserialize, @function
brewing_stand_brew_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbw_de_ret
    cmp     esi, BW_WIRE
    jl      .Lbw_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], BW_MAGIC
    jne     .Lbw_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    bw_fields_valid
    test    eax, eax
    jz      .Lbw_de_no
    call    brewing_stand_brew_create
    test    rax, rax
    jz      .Lbw_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + BW_TIME], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + BW_FUEL], ecx
    jmp     .Lbw_de_ret
.Lbw_de_no:
    xor     eax, eax
.Lbw_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
