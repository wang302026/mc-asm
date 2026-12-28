.intel_syntax noprefix

# ---------------------------------------------------------------------------
# goat_ram.asm — 山羊冲撞蓄力 100 tick 与冷却状态
#
# 内存结构（16 字节）：
#   +0 cooldown dword 0..100
#   +4 charging dword 0/1
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   goat_ram_create() -> 全 0
#   get_cooldown / is_charging（NULL -1）
#   start_charge(this): cooldown!=0 -> 0；否则 cooldown=100, charging=1 返回 1；NULL 0
#   tick(this): cooldown==0 -> 0；否则 cooldown--；减到 0 时 charging=0 并返回 1，否则 0；NULL -1
#   reset(this): 全 0 返回 1
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'GOT1' = 0x31544F47
#   +4 cooldown, +8 charging, +12 reserved, +16 reserved qword 0
#   校验：cooldown≤100；charging≤1；charging==1 → cooldown>=1
# ---------------------------------------------------------------------------

.set GR_CD, 0
.set GR_CHARGING, 4
.set GR_SIZE, 16
.set GR_WIRE, 24
.set GR_MAGIC, 0x31544F47
.set GR_MAX_CD, 100

.section .text

.global goat_ram_create
.type goat_ram_create, @function
goat_ram_create:
    sub     rsp, 8
    mov     edi, GR_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lgr_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lgr_cr_ret:
    add     rsp, 8
    ret

.global goat_ram_get_cooldown
.type goat_ram_get_cooldown, @function
goat_ram_get_cooldown:
    test    rdi, rdi
    jz      .Lgr_bad
    mov     eax, dword ptr [rdi + GR_CD]
    ret
.Lgr_bad:
    mov     eax, -1
    ret

.global goat_ram_is_charging
.type goat_ram_is_charging, @function
goat_ram_is_charging:
    test    rdi, rdi
    jz      .Lgr_bad
    mov     eax, dword ptr [rdi + GR_CHARGING]
    ret

.global goat_ram_start_charge
.type goat_ram_start_charge, @function
goat_ram_start_charge:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lgr_sc_ret
    cmp     dword ptr [rdi + GR_CD], 0
    jne     .Lgr_sc_ret
    mov     dword ptr [rdi + GR_CD], GR_MAX_CD
    mov     dword ptr [rdi + GR_CHARGING], 1
    mov     eax, 1
.Lgr_sc_ret:
    ret

.global goat_ram_tick
.type goat_ram_tick, @function
goat_ram_tick:
    test    rdi, rdi
    jz      .Lgr_tk_null
    mov     eax, dword ptr [rdi + GR_CD]
    test    eax, eax
    jz      .Lgr_tk_zero
    dec     eax
    mov     dword ptr [rdi + GR_CD], eax
    test    eax, eax
    jnz     .Lgr_tk_zero
    mov     dword ptr [rdi + GR_CHARGING], 0
    mov     eax, 1
    ret
.Lgr_tk_zero:
    xor     eax, eax
    ret
.Lgr_tk_null:
    mov     eax, -1
    ret

.global goat_ram_reset
.type goat_ram_reset, @function
goat_ram_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lgr_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lgr_rs_ret:
    ret

.global goat_ram_copy
.type goat_ram_copy, @function
goat_ram_copy:
    test    rdi, rdi
    jz      .Lgr_cp_bad
    test    rsi, rsi
    jz      .Lgr_cp_bad
    mov     edx, GR_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lgr_cp_bad:
    xor     eax, eax
    ret

.global goat_ram_equals
.type goat_ram_equals, @function
goat_ram_equals:
    cmp     rdi, rsi
    je      .Lgr_eq_yes
    test    rdi, rdi
    jz      .Lgr_eq_no
    test    rsi, rsi
    jz      .Lgr_eq_no
    mov     eax, dword ptr [rdi + GR_CD]
    cmp     eax, dword ptr [rsi + GR_CD]
    jne     .Lgr_eq_no
    mov     eax, dword ptr [rdi + GR_CHARGING]
    cmp     eax, dword ptr [rsi + GR_CHARGING]
    jne     .Lgr_eq_no
.Lgr_eq_yes:
    mov     eax, 1
    ret
.Lgr_eq_no:
    xor     eax, eax
    ret

.global goat_ram_clear
.type goat_ram_clear, @function
goat_ram_clear:
    test    rdi, rdi
    jz      .Lgr_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lgr_cl_ret:
    ret

# edi=cooldown, esi=charging -> eax 1/0
.type gr_fields_valid, @function
gr_fields_valid:
    cmp     edi, GR_MAX_CD
    ja      .Lgr_fv_bad
    cmp     esi, 1
    ja      .Lgr_fv_bad
    test    esi, esi
    jz      .Lgr_fv_ok
    test    edi, edi
    jz      .Lgr_fv_bad
.Lgr_fv_ok:
    mov     eax, 1
    ret
.Lgr_fv_bad:
    xor     eax, eax
    ret

.global goat_ram_serialize
.type goat_ram_serialize, @function
goat_ram_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lgr_ser_ret
    test    rsi, rsi
    jz      .Lgr_ser_ret
    cmp     edx, GR_WIRE
    jl      .Lgr_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + GR_CD]
    mov     esi, dword ptr [rbx + GR_CHARGING]
    call    gr_fields_valid
    test    eax, eax
    jz      .Lgr_ser_bad
    mov     dword ptr [r12 + 0], GR_MAGIC
    mov     eax, dword ptr [rbx + GR_CD]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + GR_CHARGING]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, GR_WIRE
    jmp     .Lgr_ser_pop
.Lgr_ser_bad:
    xor     eax, eax
.Lgr_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lgr_ser_ret:
    ret

.global goat_ram_deserialize
.type goat_ram_deserialize, @function
goat_ram_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lgr_de_ret
    cmp     esi, GR_WIRE
    jl      .Lgr_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], GR_MAGIC
    jne     .Lgr_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    gr_fields_valid
    test    eax, eax
    jz      .Lgr_de_no
    call    goat_ram_create
    test    rax, rax
    jz      .Lgr_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + GR_CD], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + GR_CHARGING], ecx
    jmp     .Lgr_de_ret
.Lgr_de_no:
    xor     eax, eax
.Lgr_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
