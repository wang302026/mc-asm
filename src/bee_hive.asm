.intel_syntax noprefix

# ---------------------------------------------------------------------------
# bee_hive.asm — 蜂巢：蜜蜂数量 0..3、蜂蜜等级 0..5、烟熏状态
#
# 内存结构（16 字节）：
#   +0 bees   dword 0..3
#   +4 honey  dword 0..5
#   +8 smoked dword 0/1
#   +12 reserved dword 0
#
# API：
#   bee_hive_create(bees 0..3, honey 0..5, smoked 0/1) -> 越界 NULL
#   bee_hive_get_bees / get_honey / is_smoked / is_full（honey==5）（NULL -1/0）
#   bee_hive_set_smoked(this, 0/1): 越界 0；变化 1，否则 0
#   bee_hive_add_bee(this): bees<3 -> bees++ 返回 1；已满 0；NULL 0
#   bee_hive_remove_bee(this): bees>0 -> bees-- 返回 1；空 0；NULL 0
#   bee_hive_tick(this): smoked==1 或 honey==5 -> 0；否则 honey++，到 5 的那次返回 1；NULL -1
#   bee_hive_harvest(this): 仅 honey==5 -> honey=0 返回 1；否则 0
#   bee_hive_reset(this): 全 0 返回 1
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'BHV1' = 0x31564842
#   +4 bees, +8 honey, +12 smoked, +16 reserved qword 0
# ---------------------------------------------------------------------------

.set BH_BEES, 0
.set BH_HONEY, 4
.set BH_SMOKED, 8
.set BH_SIZE, 16
.set BH_WIRE, 24
.set BH_MAGIC, 0x31564842
.set BH_MAX_BEES, 3
.set BH_MAX_HONEY, 5

.section .text

.global bee_hive_create
.type bee_hive_create, @function
bee_hive_create:
    cmp     edi, BH_MAX_BEES
    ja      .Lbh_cr_bad
    cmp     esi, BH_MAX_HONEY
    ja      .Lbh_cr_bad
    cmp     edx, 1
    ja      .Lbh_cr_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     ebx, edi
    mov     r12d, esi
    mov     r13d, edx
    mov     edi, BH_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lbh_cr_pop
    mov     dword ptr [rax + BH_BEES], ebx
    mov     dword ptr [rax + BH_HONEY], r12d
    mov     dword ptr [rax + BH_SMOKED], r13d
    mov     dword ptr [rax + 12], 0
.Lbh_cr_pop:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lbh_cr_bad:
    xor     eax, eax
    ret

.global bee_hive_get_bees
.type bee_hive_get_bees, @function
bee_hive_get_bees:
    test    rdi, rdi
    jz      .Lbh_bad
    mov     eax, dword ptr [rdi + BH_BEES]
    ret
.Lbh_bad:
    mov     eax, -1
    ret

.global bee_hive_get_honey
.type bee_hive_get_honey, @function
bee_hive_get_honey:
    test    rdi, rdi
    jz      .Lbh_bad
    mov     eax, dword ptr [rdi + BH_HONEY]
    ret

.global bee_hive_is_smoked
.type bee_hive_is_smoked, @function
bee_hive_is_smoked:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbh_is_ret
    mov     eax, dword ptr [rdi + BH_SMOKED]
.Lbh_is_ret:
    ret

.global bee_hive_is_full
.type bee_hive_is_full, @function
bee_hive_is_full:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbh_if_ret
    cmp     dword ptr [rdi + BH_HONEY], BH_MAX_HONEY
    jne     .Lbh_if_ret
    mov     eax, 1
.Lbh_if_ret:
    ret

.global bee_hive_set_smoked
.type bee_hive_set_smoked, @function
bee_hive_set_smoked:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbh_ss_ret
    cmp     esi, 1
    ja      .Lbh_ss_ret
    cmp     dword ptr [rdi + BH_SMOKED], esi
    je      .Lbh_ss_ret
    mov     dword ptr [rdi + BH_SMOKED], esi
    mov     eax, 1
.Lbh_ss_ret:
    ret

.global bee_hive_add_bee
.type bee_hive_add_bee, @function
bee_hive_add_bee:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbh_ab_ret
    cmp     dword ptr [rdi + BH_BEES], BH_MAX_BEES
    jae     .Lbh_ab_ret
    inc     dword ptr [rdi + BH_BEES]
    mov     eax, 1
.Lbh_ab_ret:
    ret

.global bee_hive_remove_bee
.type bee_hive_remove_bee, @function
bee_hive_remove_bee:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbh_rb_ret
    cmp     dword ptr [rdi + BH_BEES], 0
    je      .Lbh_rb_ret
    dec     dword ptr [rdi + BH_BEES]
    mov     eax, 1
.Lbh_rb_ret:
    ret

.global bee_hive_tick
.type bee_hive_tick, @function
bee_hive_tick:
    test    rdi, rdi
    jz      .Lbh_tk_null
    cmp     dword ptr [rdi + BH_SMOKED], 0
    jne     .Lbh_tk_zero
    mov     eax, dword ptr [rdi + BH_HONEY]
    cmp     eax, BH_MAX_HONEY
    jae     .Lbh_tk_zero
    inc     eax
    mov     dword ptr [rdi + BH_HONEY], eax
    cmp     eax, BH_MAX_HONEY
    je      .Lbh_tk_done
    xor     eax, eax
    ret
.Lbh_tk_done:
    mov     eax, 1
    ret
.Lbh_tk_zero:
    xor     eax, eax
    ret
.Lbh_tk_null:
    mov     eax, -1
    ret

.global bee_hive_harvest
.type bee_hive_harvest, @function
bee_hive_harvest:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbh_hv_ret
    cmp     dword ptr [rdi + BH_HONEY], BH_MAX_HONEY
    jne     .Lbh_hv_ret
    mov     dword ptr [rdi + BH_HONEY], 0
    mov     eax, 1
.Lbh_hv_ret:
    ret

.global bee_hive_reset
.type bee_hive_reset, @function
bee_hive_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbh_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lbh_rs_ret:
    ret

.global bee_hive_copy
.type bee_hive_copy, @function
bee_hive_copy:
    test    rdi, rdi
    jz      .Lbh_cp_bad
    test    rsi, rsi
    jz      .Lbh_cp_bad
    mov     edx, BH_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lbh_cp_bad:
    xor     eax, eax
    ret

.global bee_hive_equals
.type bee_hive_equals, @function
bee_hive_equals:
    cmp     rdi, rsi
    je      .Lbh_eq_yes
    test    rdi, rdi
    jz      .Lbh_eq_no
    test    rsi, rsi
    jz      .Lbh_eq_no
    mov     eax, dword ptr [rdi + BH_BEES]
    cmp     eax, dword ptr [rsi + BH_BEES]
    jne     .Lbh_eq_no
    mov     eax, dword ptr [rdi + BH_HONEY]
    cmp     eax, dword ptr [rsi + BH_HONEY]
    jne     .Lbh_eq_no
    mov     eax, dword ptr [rdi + BH_SMOKED]
    cmp     eax, dword ptr [rsi + BH_SMOKED]
    jne     .Lbh_eq_no
.Lbh_eq_yes:
    mov     eax, 1
    ret
.Lbh_eq_no:
    xor     eax, eax
    ret

.global bee_hive_clear
.type bee_hive_clear, @function
bee_hive_clear:
    test    rdi, rdi
    jz      .Lbh_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lbh_cl_ret:
    ret

# edi=bees, esi=honey, edx=smoked -> eax 1/0
.type bh_fields_valid, @function
bh_fields_valid:
    cmp     edi, BH_MAX_BEES
    ja      .Lbh_fv_bad
    cmp     esi, BH_MAX_HONEY
    ja      .Lbh_fv_bad
    cmp     edx, 1
    ja      .Lbh_fv_bad
    mov     eax, 1
    ret
.Lbh_fv_bad:
    xor     eax, eax
    ret

.global bee_hive_serialize
.type bee_hive_serialize, @function
bee_hive_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbh_ser_ret
    test    rsi, rsi
    jz      .Lbh_ser_ret
    cmp     edx, BH_WIRE
    jl      .Lbh_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + BH_BEES]
    mov     esi, dword ptr [rbx + BH_HONEY]
    mov     edx, dword ptr [rbx + BH_SMOKED]
    call    bh_fields_valid
    test    eax, eax
    jz      .Lbh_ser_bad
    mov     dword ptr [r12 + 0], BH_MAGIC
    mov     eax, dword ptr [rbx + BH_BEES]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + BH_HONEY]
    mov     dword ptr [r12 + 8], eax
    mov     eax, dword ptr [rbx + BH_SMOKED]
    mov     dword ptr [r12 + 12], eax
    mov     qword ptr [r12 + 16], 0
    mov     eax, BH_WIRE
    jmp     .Lbh_ser_pop
.Lbh_ser_bad:
    xor     eax, eax
.Lbh_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lbh_ser_ret:
    ret

.global bee_hive_deserialize
.type bee_hive_deserialize, @function
bee_hive_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbh_de_ret
    cmp     esi, BH_WIRE
    jl      .Lbh_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], BH_MAGIC
    jne     .Lbh_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    mov     edx, dword ptr [rbx + 12]
    call    bh_fields_valid
    test    eax, eax
    jz      .Lbh_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    mov     edx, dword ptr [rbx + 12]
    call    bee_hive_create
    jmp     .Lbh_de_ret
.Lbh_de_no:
    xor     eax, eax
.Lbh_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
