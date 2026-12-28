.intel_syntax noprefix

# ---------------------------------------------------------------------------
# camel_sit.asm — 骆驼坐下与起身 40 tick 状态
#
# 内存结构（16 字节）：
#   +0 sitting     dword 0/1
#   +4 stand_timer dword 0..40
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   camel_sit_create() -> 全 0
#   is_sitting / get_stand_timer（NULL -1） / can_move（sitting==0 && timer==0）
#   sit(this): sitting!=0 -> 0；否则 sitting=1 返回 1；NULL 0
#   stand(this): sitting!=1 -> 0；否则 sitting=0, stand_timer=40 返回 1；NULL 0
#   tick(this): sitting==1 -> 0；stand_timer==0 -> 0；否则 stand_timer--，减到 0 返回 1，否则 0；NULL -1
#   reset(this): 全 0 返回 1
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'CML1' = 0x314C4D43
#   +4 sitting, +8 stand_timer, +12 reserved, +16 reserved qword 0
#   校验：sitting≤1；stand_timer≤40；sitting==1 → stand_timer==0
# ---------------------------------------------------------------------------

.set CS_SIT, 0
.set CS_TIMER, 4
.set CS_SIZE, 16
.set CS_WIRE, 24
.set CS_MAGIC, 0x314C4D43
.set CS_MAX, 40

.section .text

.global camel_sit_create
.type camel_sit_create, @function
camel_sit_create:
    sub     rsp, 8
    mov     edi, CS_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lcs_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lcs_cr_ret:
    add     rsp, 8
    ret

.global camel_sit_is_sitting
.type camel_sit_is_sitting, @function
camel_sit_is_sitting:
    test    rdi, rdi
    jz      .Lcs_bad
    mov     eax, dword ptr [rdi + CS_SIT]
    ret
.Lcs_bad:
    mov     eax, -1
    ret

.global camel_sit_get_stand_timer
.type camel_sit_get_stand_timer, @function
camel_sit_get_stand_timer:
    test    rdi, rdi
    jz      .Lcs_bad
    mov     eax, dword ptr [rdi + CS_TIMER]
    ret

.global camel_sit_can_move
.type camel_sit_can_move, @function
camel_sit_can_move:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcs_cm_ret
    cmp     dword ptr [rdi + CS_SIT], 0
    jne     .Lcs_cm_ret
    cmp     dword ptr [rdi + CS_TIMER], 0
    jne     .Lcs_cm_ret
    mov     eax, 1
.Lcs_cm_ret:
    ret

.global camel_sit_sit
.type camel_sit_sit, @function
camel_sit_sit:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcs_si_ret
    cmp     dword ptr [rdi + CS_SIT], 0
    jne     .Lcs_si_ret
    mov     dword ptr [rdi + CS_SIT], 1
    mov     dword ptr [rdi + CS_TIMER], 0
    mov     eax, 1
.Lcs_si_ret:
    ret

.global camel_sit_stand
.type camel_sit_stand, @function
camel_sit_stand:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcs_st_ret
    cmp     dword ptr [rdi + CS_SIT], 1
    jne     .Lcs_st_ret
    mov     dword ptr [rdi + CS_SIT], 0
    mov     dword ptr [rdi + CS_TIMER], CS_MAX
    mov     eax, 1
.Lcs_st_ret:
    ret

.global camel_sit_tick
.type camel_sit_tick, @function
camel_sit_tick:
    test    rdi, rdi
    jz      .Lcs_tk_null
    cmp     dword ptr [rdi + CS_SIT], 0
    jne     .Lcs_tk_zero
    mov     eax, dword ptr [rdi + CS_TIMER]
    test    eax, eax
    jz      .Lcs_tk_zero
    dec     eax
    mov     dword ptr [rdi + CS_TIMER], eax
    test    eax, eax
    jnz     .Lcs_tk_zero
    mov     eax, 1
    ret
.Lcs_tk_zero:
    xor     eax, eax
    ret
.Lcs_tk_null:
    mov     eax, -1
    ret

.global camel_sit_reset
.type camel_sit_reset, @function
camel_sit_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcs_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lcs_rs_ret:
    ret

.global camel_sit_copy
.type camel_sit_copy, @function
camel_sit_copy:
    test    rdi, rdi
    jz      .Lcs_cp_bad
    test    rsi, rsi
    jz      .Lcs_cp_bad
    mov     edx, CS_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lcs_cp_bad:
    xor     eax, eax
    ret

.global camel_sit_equals
.type camel_sit_equals, @function
camel_sit_equals:
    cmp     rdi, rsi
    je      .Lcs_eq_yes
    test    rdi, rdi
    jz      .Lcs_eq_no
    test    rsi, rsi
    jz      .Lcs_eq_no
    mov     eax, dword ptr [rdi + CS_SIT]
    cmp     eax, dword ptr [rsi + CS_SIT]
    jne     .Lcs_eq_no
    mov     eax, dword ptr [rdi + CS_TIMER]
    cmp     eax, dword ptr [rsi + CS_TIMER]
    jne     .Lcs_eq_no
.Lcs_eq_yes:
    mov     eax, 1
    ret
.Lcs_eq_no:
    xor     eax, eax
    ret

.global camel_sit_clear
.type camel_sit_clear, @function
camel_sit_clear:
    test    rdi, rdi
    jz      .Lcs_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lcs_cl_ret:
    ret

# edi=sitting, esi=timer -> eax 1/0
.type cs_fields_valid, @function
cs_fields_valid:
    cmp     edi, 1
    ja      .Lcs_fv_bad
    cmp     esi, CS_MAX
    ja      .Lcs_fv_bad
    test    edi, edi
    jz      .Lcs_fv_ok
    test    esi, esi
    jnz     .Lcs_fv_bad
.Lcs_fv_ok:
    mov     eax, 1
    ret
.Lcs_fv_bad:
    xor     eax, eax
    ret

.global camel_sit_serialize
.type camel_sit_serialize, @function
camel_sit_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcs_ser_ret
    test    rsi, rsi
    jz      .Lcs_ser_ret
    cmp     edx, CS_WIRE
    jl      .Lcs_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + CS_SIT]
    mov     esi, dword ptr [rbx + CS_TIMER]
    call    cs_fields_valid
    test    eax, eax
    jz      .Lcs_ser_bad
    mov     dword ptr [r12 + 0], CS_MAGIC
    mov     eax, dword ptr [rbx + CS_SIT]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + CS_TIMER]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, CS_WIRE
    jmp     .Lcs_ser_pop
.Lcs_ser_bad:
    xor     eax, eax
.Lcs_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lcs_ser_ret:
    ret

.global camel_sit_deserialize
.type camel_sit_deserialize, @function
camel_sit_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcs_de_ret
    cmp     esi, CS_WIRE
    jl      .Lcs_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], CS_MAGIC
    jne     .Lcs_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    cs_fields_valid
    test    eax, eax
    jz      .Lcs_de_no
    call    camel_sit_create
    test    rax, rax
    jz      .Lcs_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + CS_SIT], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + CS_TIMER], ecx
    jmp     .Lcs_de_ret
.Lcs_de_no:
    xor     eax, eax
.Lcs_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
