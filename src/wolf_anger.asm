.intel_syntax noprefix

# ---------------------------------------------------------------------------
# wolf_anger.asm — 狼的愤怒值（0..100，>=35 视为敌对）
#
# 内存结构（16 字节）：
#   +0 anger dword 0..100
#   +4 tame  dword 0/1
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   wolf_anger_create(tame 0/1) -> 非法 tame 返回 NULL，否则 anger0
#   wolf_anger_get_anger / get_tame / is_tame / is_angry（anger>=35）
#   wolf_anger_provoke(this, amount 1..100): anger=min(100, anger+amount)，返回新 anger；
#       参数非法返回 -1；NULL -1
#   wolf_anger_calm(this, amount 0..100): anger=max(0, anger-amount)，返回新 anger；
#       参数非法 -1；NULL -1
#   wolf_anger_tick(this): anger>0 时 anger--，返回新 anger；NULL -1
#   wolf_anger_reset(this): anger=0，返回 1；NULL 0
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'WLF1' = 0x31464C57
#   +4 anger, +8 tame, +12 reserved, +16 reserved qword 0
# ---------------------------------------------------------------------------

.set WL_ANGER, 0
.set WL_TAME, 4
.set WL_SIZE, 16
.set WL_WIRE, 24
.set WL_MAGIC, 0x31464C57
.set WL_MAX_ANGER, 100
.set WL_ANGRY_AT, 35

.section .text

.global wolf_anger_create
.type wolf_anger_create, @function
wolf_anger_create:
    cmp     edi, 1
    ja      .Lwl_cr_bad
    push    rbx
    push    r12
    push    r13
    mov     ebx, edi
    mov     edi, WL_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lwl_cr_pop
    mov     dword ptr [rax + WL_ANGER], 0
    mov     dword ptr [rax + WL_TAME], ebx
    mov     dword ptr [rax + 8], 0
    mov     dword ptr [rax + 12], 0
.Lwl_cr_pop:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lwl_cr_bad:
    xor     eax, eax
    ret

.global wolf_anger_get_anger
.type wolf_anger_get_anger, @function
wolf_anger_get_anger:
    test    rdi, rdi
    jz      .Lwl_bad
    mov     eax, dword ptr [rdi + WL_ANGER]
    ret
.Lwl_bad:
    mov     eax, -1
    ret

.global wolf_anger_get_tame
.type wolf_anger_get_tame, @function
wolf_anger_get_tame:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwl_gt_ret
    mov     eax, dword ptr [rdi + WL_TAME]
.Lwl_gt_ret:
    ret

.global wolf_anger_is_tame
.type wolf_anger_is_tame, @function
wolf_anger_is_tame:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwl_it_ret
    mov     eax, dword ptr [rdi + WL_TAME]
.Lwl_it_ret:
    ret

.global wolf_anger_is_angry
.type wolf_anger_is_angry, @function
wolf_anger_is_angry:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwl_ia_ret
    cmp     dword ptr [rdi + WL_ANGER], WL_ANGRY_AT
    jb      .Lwl_ia_ret
    mov     eax, 1
.Lwl_ia_ret:
    ret

.global wolf_anger_provoke
.type wolf_anger_provoke, @function
wolf_anger_provoke:
    test    rdi, rdi
    jz      .Lwl_pv_bad
    cmp     esi, 1
    jb      .Lwl_pv_bad
    cmp     esi, WL_MAX_ANGER
    ja      .Lwl_pv_bad
    mov     eax, dword ptr [rdi + WL_ANGER]
    add     eax, esi
    cmp     eax, WL_MAX_ANGER
    jle     .Lwl_pv_store
    mov     eax, WL_MAX_ANGER
.Lwl_pv_store:
    mov     dword ptr [rdi + WL_ANGER], eax
    ret
.Lwl_pv_bad:
    mov     eax, -1
    ret

.global wolf_anger_calm
.type wolf_anger_calm, @function
wolf_anger_calm:
    test    rdi, rdi
    jz      .Lwl_cm_bad
    cmp     esi, WL_MAX_ANGER
    ja      .Lwl_cm_bad
    mov     eax, dword ptr [rdi + WL_ANGER]
    sub     eax, esi
    jge     .Lwl_cm_store
    xor     eax, eax
.Lwl_cm_store:
    mov     dword ptr [rdi + WL_ANGER], eax
    ret
.Lwl_cm_bad:
    mov     eax, -1
    ret

.global wolf_anger_tick
.type wolf_anger_tick, @function
wolf_anger_tick:
    test    rdi, rdi
    jz      .Lwl_tk_bad
    mov     eax, dword ptr [rdi + WL_ANGER]
    test    eax, eax
    jz      .Lwl_tk_ret
    dec     eax
    mov     dword ptr [rdi + WL_ANGER], eax
.Lwl_tk_ret:
    ret
.Lwl_tk_bad:
    mov     eax, -1
    ret

.global wolf_anger_reset
.type wolf_anger_reset, @function
wolf_anger_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwl_rs_ret
    mov     dword ptr [rdi + WL_ANGER], 0
    mov     eax, 1
.Lwl_rs_ret:
    ret

.global wolf_anger_copy
.type wolf_anger_copy, @function
wolf_anger_copy:
    test    rdi, rdi
    jz      .Lwl_cp_bad
    test    rsi, rsi
    jz      .Lwl_cp_bad
    mov     edx, WL_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lwl_cp_bad:
    xor     eax, eax
    ret

.global wolf_anger_equals
.type wolf_anger_equals, @function
wolf_anger_equals:
    cmp     rdi, rsi
    je      .Lwl_eq_yes
    test    rdi, rdi
    jz      .Lwl_eq_no
    test    rsi, rsi
    jz      .Lwl_eq_no
    mov     eax, dword ptr [rdi + WL_ANGER]
    cmp     eax, dword ptr [rsi + WL_ANGER]
    jne     .Lwl_eq_no
    mov     eax, dword ptr [rdi + WL_TAME]
    cmp     eax, dword ptr [rsi + WL_TAME]
    jne     .Lwl_eq_no
.Lwl_eq_yes:
    mov     eax, 1
    ret
.Lwl_eq_no:
    xor     eax, eax
    ret

.global wolf_anger_clear
.type wolf_anger_clear, @function
wolf_anger_clear:
    test    rdi, rdi
    jz      .Lwl_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lwl_cl_ret:
    ret

# edi=anger, esi=tame -> eax 1/0
.type wl_fields_valid, @function
wl_fields_valid:
    cmp     edi, WL_MAX_ANGER
    ja      .Lwl_fv_bad
    cmp     esi, 1
    ja      .Lwl_fv_bad
    mov     eax, 1
    ret
.Lwl_fv_bad:
    xor     eax, eax
    ret

.global wolf_anger_serialize
.type wolf_anger_serialize, @function
wolf_anger_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwl_ser_ret
    test    rsi, rsi
    jz      .Lwl_ser_ret
    cmp     edx, WL_WIRE
    jl      .Lwl_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + WL_ANGER]
    mov     esi, dword ptr [rbx + WL_TAME]
    call    wl_fields_valid
    test    eax, eax
    jz      .Lwl_ser_bad
    mov     dword ptr [r12 + 0], WL_MAGIC
    mov     eax, dword ptr [rbx + WL_ANGER]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + WL_TAME]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, WL_WIRE
    jmp     .Lwl_ser_pop
.Lwl_ser_bad:
    xor     eax, eax
.Lwl_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lwl_ser_ret:
    ret

.global wolf_anger_deserialize
.type wolf_anger_deserialize, @function
wolf_anger_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwl_de_ret
    cmp     esi, WL_WIRE
    jl      .Lwl_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], WL_MAGIC
    jne     .Lwl_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    wl_fields_valid
    test    eax, eax
    jz      .Lwl_de_no
    mov     edi, dword ptr [rbx + 8]
    call    wolf_anger_create
    test    rax, rax
    jz      .Lwl_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + WL_ANGER], ecx
    jmp     .Lwl_de_ret
.Lwl_de_no:
    xor     eax, eax
.Lwl_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
