.intel_syntax noprefix

# ---------------------------------------------------------------------------
# sniffer_dig.asm — 嗅探兽嗅探/寻找/挖掘状态机
#
# 内存结构（16 字节）：
#   +0 state dword 0..3（0 空闲 1 嗅探 2 寻找 3 挖掘）
#   +4 timer dword 0..4800
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# 状态迁移：
#   start: 仅 state==0 -> state1, timer=400 返回 1；否则 0；NULL 0
#   tick: state0 -> 0
#         timer--；若仍 >0 -> 0
#         state1(timer 400 到期) -> state2, timer=4800 返回 0
#         state2(4800 到期) -> state3, timer=1200 返回 0
#         state3(1200 到期) -> state0, timer=0 返回 1（挖掘完成）
#         NULL -> -1
#   reset: 全 0 返回 1；NULL 0
#
# 线格式（24 字节）：
#   +0 magic dword = 'SNF1' = 0x31464E53
#   +4 state, +8 timer, +12 reserved, +16 reserved qword 0
#   校验：state≤3；state0→timer0；state1→1..400；state2→1..4800；state3→1..1200
# ---------------------------------------------------------------------------

.set SD_STATE, 0
.set SD_TIMER, 4
.set SD_SIZE, 16
.set SD_WIRE, 24
.set SD_MAGIC, 0x31464E53
.set SD_SNIFF_TIME, 400
.set SD_SEARCH_TIME, 4800
.set SD_DIG_TIME, 1200

.section .text

.global sniffer_dig_create
.type sniffer_dig_create, @function
sniffer_dig_create:
    sub     rsp, 8
    mov     edi, SD_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lsn_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lsn_cr_ret:
    add     rsp, 8
    ret

.global sniffer_dig_get_state
.type sniffer_dig_get_state, @function
sniffer_dig_get_state:
    test    rdi, rdi
    jz      .Lsn_bad
    mov     eax, dword ptr [rdi + SD_STATE]
    ret
.Lsn_bad:
    mov     eax, -1
    ret

.global sniffer_dig_get_timer
.type sniffer_dig_get_timer, @function
sniffer_dig_get_timer:
    test    rdi, rdi
    jz      .Lsn_bad
    mov     eax, dword ptr [rdi + SD_TIMER]
    ret

.global sniffer_dig_is_digging
.type sniffer_dig_is_digging, @function
sniffer_dig_is_digging:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsn_id_ret
    cmp     dword ptr [rdi + SD_STATE], 3
    jne     .Lsn_id_ret
    mov     eax, 1
.Lsn_id_ret:
    ret

.global sniffer_dig_start
.type sniffer_dig_start, @function
sniffer_dig_start:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsn_st_ret
    cmp     dword ptr [rdi + SD_STATE], 0
    jne     .Lsn_st_ret
    mov     dword ptr [rdi + SD_STATE], 1
    mov     dword ptr [rdi + SD_TIMER], SD_SNIFF_TIME
    mov     eax, 1
.Lsn_st_ret:
    ret

.global sniffer_dig_tick
.type sniffer_dig_tick, @function
sniffer_dig_tick:
    test    rdi, rdi
    jz      .Lsn_tk_null
    mov     eax, dword ptr [rdi + SD_STATE]
    test    eax, eax
    jz      .Lsn_tk_zero
    mov     ecx, dword ptr [rdi + SD_TIMER]
    dec     ecx
    test    ecx, ecx
    jle     .Lsn_tk_expire
    mov     dword ptr [rdi + SD_TIMER], ecx
    xor     eax, eax
    ret
.Lsn_tk_expire:
    cmp     eax, 1
    je      .Lsn_tk_to2
    cmp     eax, 2
    je      .Lsn_tk_to3
    mov     dword ptr [rdi + SD_STATE], 0
    mov     dword ptr [rdi + SD_TIMER], 0
    mov     eax, 1
    ret
.Lsn_tk_to2:
    mov     dword ptr [rdi + SD_STATE], 2
    mov     dword ptr [rdi + SD_TIMER], SD_SEARCH_TIME
    xor     eax, eax
    ret
.Lsn_tk_to3:
    mov     dword ptr [rdi + SD_STATE], 3
    mov     dword ptr [rdi + SD_TIMER], SD_DIG_TIME
    xor     eax, eax
    ret
.Lsn_tk_zero:
    xor     eax, eax
    ret
.Lsn_tk_null:
    mov     eax, -1
    ret

.global sniffer_dig_reset
.type sniffer_dig_reset, @function
sniffer_dig_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsn_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lsn_rs_ret:
    ret

.global sniffer_dig_copy
.type sniffer_dig_copy, @function
sniffer_dig_copy:
    test    rdi, rdi
    jz      .Lsn_cp_bad
    test    rsi, rsi
    jz      .Lsn_cp_bad
    mov     edx, SD_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lsn_cp_bad:
    xor     eax, eax
    ret

.global sniffer_dig_equals
.type sniffer_dig_equals, @function
sniffer_dig_equals:
    cmp     rdi, rsi
    je      .Lsn_eq_yes
    test    rdi, rdi
    jz      .Lsn_eq_no
    test    rsi, rsi
    jz      .Lsn_eq_no
    mov     eax, dword ptr [rdi + SD_STATE]
    cmp     eax, dword ptr [rsi + SD_STATE]
    jne     .Lsn_eq_no
    mov     eax, dword ptr [rdi + SD_TIMER]
    cmp     eax, dword ptr [rsi + SD_TIMER]
    jne     .Lsn_eq_no
.Lsn_eq_yes:
    mov     eax, 1
    ret
.Lsn_eq_no:
    xor     eax, eax
    ret

.global sniffer_dig_clear
.type sniffer_dig_clear, @function
sniffer_dig_clear:
    test    rdi, rdi
    jz      .Lsn_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lsn_cl_ret:
    ret

# edi=state, esi=timer -> eax 1/0
.type sn_fields_valid, @function
sn_fields_valid:
    cmp     edi, 3
    ja      .Lsn_fv_bad
    test    edi, edi
    jz      .Lsn_fv0
    cmp     edi, 1
    je      .Lsn_fv1
    cmp     edi, 2
    je      .Lsn_fv2
    cmp     esi, 1
    jb      .Lsn_fv_bad
    cmp     esi, SD_DIG_TIME
    ja      .Lsn_fv_bad
    mov     eax, 1
    ret
.Lsn_fv2:
    cmp     esi, 1
    jb      .Lsn_fv_bad
    cmp     esi, SD_SEARCH_TIME
    ja      .Lsn_fv_bad
    mov     eax, 1
    ret
.Lsn_fv1:
    cmp     esi, 1
    jb      .Lsn_fv_bad
    cmp     esi, SD_SNIFF_TIME
    ja      .Lsn_fv_bad
    mov     eax, 1
    ret
.Lsn_fv0:
    test    esi, esi
    jnz     .Lsn_fv_bad
    mov     eax, 1
    ret
.Lsn_fv_bad:
    xor     eax, eax
    ret

.global sniffer_dig_serialize
.type sniffer_dig_serialize, @function
sniffer_dig_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsn_ser_ret
    test    rsi, rsi
    jz      .Lsn_ser_ret
    cmp     edx, SD_WIRE
    jl      .Lsn_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + SD_STATE]
    mov     esi, dword ptr [rbx + SD_TIMER]
    call    sn_fields_valid
    test    eax, eax
    jz      .Lsn_ser_bad
    mov     dword ptr [r12 + 0], SD_MAGIC
    mov     eax, dword ptr [rbx + SD_STATE]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + SD_TIMER]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, SD_WIRE
    jmp     .Lsn_ser_pop
.Lsn_ser_bad:
    xor     eax, eax
.Lsn_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lsn_ser_ret:
    ret

.global sniffer_dig_deserialize
.type sniffer_dig_deserialize, @function
sniffer_dig_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsn_de_ret
    cmp     esi, SD_WIRE
    jl      .Lsn_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], SD_MAGIC
    jne     .Lsn_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    sn_fields_valid
    test    eax, eax
    jz      .Lsn_de_no
    call    sniffer_dig_create
    test    rax, rax
    jz      .Lsn_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + SD_STATE], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + SD_TIMER], ecx
    jmp     .Lsn_de_ret
.Lsn_de_no:
    xor     eax, eax
.Lsn_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
