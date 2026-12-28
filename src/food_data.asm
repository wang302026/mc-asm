.intel_syntax noprefix

# ---------------------------------------------------------------------------
# food_data.asm — 玩家饥饿/饱和度/消耗度（整数定标简化版）
#
# 定标：
#   food_level          dword 0..20
#   saturation_half     dword 0..40（半格为单位，40 = 20.0）
#   exhaustion_quarters dword 0..1000（1/4 格为单位，16 = 4.0 阈值）
#   tick_timer          dword 0..80
#
# 内存结构（16 字节）：
#   +0  food_level
#   +4  saturation_half
#   +8  exhaustion_quarters
#   +12 tick_timer
#
# 默认 create：food=20, sat=10（5.0）, exhaustion=0, timer=0
#
# 线格式（32 字节）：
#   +0  magic dword = 'FOD1' = 0x31444F46
#   +4  food_level
#   +8  saturation_half
#   +12 exhaustion_quarters
#   +16 tick_timer
#   +20 reserved 12B
#
# API：
#   food_data_create()
#   food_data_get_food / set_food(0..20)
#   food_data_get_saturation / set_saturation(0..40)
#   food_data_get_exhaustion / add_exhaustion(q >=0, clamp 1000) -> 1/0
#   food_data_get_timer / set_timer(0..80)
#   food_data_tick(this) -> 1 本次触发消耗 / 0 无 / -1 NULL
#       若 exhaustion >= 16：-16；若 sat>0 则 sat=max(0,sat-2)，
#       否则 food_level=max(0,food-1)；返回 1。
#   food_data_eat(this, food 1..20, sat 0..40, can_always_eat 0/1) -> 1/0
#   food_data_can_sprint(this) -> food>6 / 0 NULL
#   food_data_is_starving(this) -> food<=0 / 0 NULL
#   copy/equals/clear/serialize/deserialize
# ---------------------------------------------------------------------------

.set FD_FOOD, 0
.set FD_SAT,  4
.set FD_EXH,  8
.set FD_TIMER, 12
.set FD_SIZE, 16
.set FD_WIRE, 32
.set FD_MAGIC, 0x31444F46
.set FD_EXH_THRESHOLD, 16

.section .text

.global food_data_create
.type food_data_create, @function
food_data_create:
    sub     rsp, 8
    mov     edi, FD_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lfdcr_ret
    mov     dword ptr [rax + FD_FOOD], 20
    mov     dword ptr [rax + FD_SAT], 10
    mov     dword ptr [rax + FD_EXH], 0
    mov     dword ptr [rax + FD_TIMER], 0
.Lfdcr_ret:
    add     rsp, 8
    ret

.global food_data_get_food
.type food_data_get_food, @function
food_data_get_food:
    test    rdi, rdi
    jz      .Lfdgf_bad
    mov     eax, dword ptr [rdi + FD_FOOD]
    ret
.Lfdgf_bad:
    mov     eax, -1
    ret

.global food_data_set_food
.type food_data_set_food, @function
food_data_set_food:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lfdsf_ret
    test    esi, esi
    js      .Lfdsf_ret
    cmp     esi, 20
    jg      .Lfdsf_ret
    mov     dword ptr [rdi + FD_FOOD], esi
    test    esi, esi
    jnz     .Lfdsf_ok
    mov     dword ptr [rdi + FD_SAT], 0
.Lfdsf_ok:
    mov     eax, 1
.Lfdsf_ret:
    ret

.global food_data_get_saturation
.type food_data_get_saturation, @function
food_data_get_saturation:
    test    rdi, rdi
    jz      .Lfdgs_bad
    mov     eax, dword ptr [rdi + FD_SAT]
    ret
.Lfdgs_bad:
    mov     eax, -1
    ret

.global food_data_set_saturation
.type food_data_set_saturation, @function
food_data_set_saturation:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lfdss_ret
    test    esi, esi
    js      .Lfdss_ret
    cmp     esi, 40
    jg      .Lfdss_ret
    cmp     dword ptr [rdi + FD_FOOD], 0
    jne     .Lfdss_store
    test    esi, esi
    jnz     .Lfdss_ret
.Lfdss_store:
    mov     dword ptr [rdi + FD_SAT], esi
    mov     eax, 1
.Lfdss_ret:
    ret

.global food_data_get_exhaustion
.type food_data_get_exhaustion, @function
food_data_get_exhaustion:
    test    rdi, rdi
    jz      .Lfdge_bad
    mov     eax, dword ptr [rdi + FD_EXH]
    ret
.Lfdge_bad:
    mov     eax, -1
    ret

.global food_data_add_exhaustion
.type food_data_add_exhaustion, @function
food_data_add_exhaustion:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lfdae_ret
    test    esi, esi
    js      .Lfdae_ret
    mov     ecx, dword ptr [rdi + FD_EXH]
    add     ecx, esi
    cmp     ecx, 1000
    jle     .Lfdae_store
    mov     ecx, 1000
.Lfdae_store:
    mov     dword ptr [rdi + FD_EXH], ecx
    mov     eax, 1
.Lfdae_ret:
    ret

.global food_data_get_timer
.type food_data_get_timer, @function
food_data_get_timer:
    test    rdi, rdi
    jz      .Lfdgt_bad
    mov     eax, dword ptr [rdi + FD_TIMER]
    ret
.Lfdgt_bad:
    mov     eax, -1
    ret

.global food_data_set_timer
.type food_data_set_timer, @function
food_data_set_timer:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lfdst_ret
    test    esi, esi
    js      .Lfdst_ret
    cmp     esi, 80
    jg      .Lfdst_ret
    mov     dword ptr [rdi + FD_TIMER], esi
    mov     eax, 1
.Lfdst_ret:
    ret

.global food_data_tick
.type food_data_tick, @function
food_data_tick:
    test    rdi, rdi
    jz      .Lfdtk_null
    mov     eax, dword ptr [rdi + FD_EXH]
    cmp     eax, FD_EXH_THRESHOLD
    jl      .Lfdtk_zero
    sub     eax, FD_EXH_THRESHOLD
    mov     dword ptr [rdi + FD_EXH], eax
    mov     ecx, dword ptr [rdi + FD_SAT]
    test    ecx, ecx
    jle     .Lfdtk_food
    sub     ecx, 2
    jns     .Lfdtk_sat_set
    xor     ecx, ecx
.Lfdtk_sat_set:
    mov     dword ptr [rdi + FD_SAT], ecx
    mov     eax, 1
    ret
.Lfdtk_food:
    mov     ecx, dword ptr [rdi + FD_FOOD]
    test    ecx, ecx
    jle     .Lfdtk_one
    dec     ecx
    mov     dword ptr [rdi + FD_FOOD], ecx
.Lfdtk_one:
    mov     eax, 1
    ret
.Lfdtk_zero:
    xor     eax, eax
    ret
.Lfdtk_null:
    mov     eax, -1
    ret

.global food_data_eat
.type food_data_eat, @function
food_data_eat:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lfdeat_ret
    cmp     esi, 1
    jl      .Lfdeat_ret
    cmp     esi, 20
    jg      .Lfdeat_ret
    test    edx, edx
    js      .Lfdeat_ret
    cmp     edx, 40
    jg      .Lfdeat_ret
    cmp     ecx, 1
    ja      .Lfdeat_ret
    cmp     dword ptr [rdi + FD_FOOD], 20
    jl      .Lfdeat_ok
    test    ecx, ecx
    jz      .Lfdeat_ret
.Lfdeat_ok:
    mov     r8d, dword ptr [rdi + FD_FOOD]
    add     r8d, esi
    cmp     r8d, 20
    jle     .Lfdeat_food_ok
    mov     r8d, 20
.Lfdeat_food_ok:
    mov     dword ptr [rdi + FD_FOOD], r8d
    mov     r9d, dword ptr [rdi + FD_SAT]
    add     r9d, edx
    cmp     r9d, 40
    jle     .Lfdeat_sat_ok
    mov     r9d, 40
.Lfdeat_sat_ok:
    mov     dword ptr [rdi + FD_SAT], r9d
    mov     eax, 1
.Lfdeat_ret:
    ret

.global food_data_can_sprint
.type food_data_can_sprint, @function
food_data_can_sprint:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lfdcs_ret
    cmp     dword ptr [rdi + FD_FOOD], 6
    jle     .Lfdcs_ret
    mov     eax, 1
.Lfdcs_ret:
    ret

.global food_data_is_starving
.type food_data_is_starving, @function
food_data_is_starving:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lfdstv_ret
    cmp     dword ptr [rdi + FD_FOOD], 0
    jg      .Lfdstv_ret
    mov     eax, 1
.Lfdstv_ret:
    ret

.global food_data_copy
.type food_data_copy, @function
food_data_copy:
    test    rdi, rdi
    jz      .Lfdcp_bad
    test    rsi, rsi
    jz      .Lfdcp_bad
    mov     edx, FD_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lfdcp_bad:
    xor     eax, eax
    ret

.global food_data_equals
.type food_data_equals, @function
food_data_equals:
    cmp     rdi, rsi
    je      .Lfdeq_yes
    test    rdi, rdi
    jz      .Lfdeq_no
    test    rsi, rsi
    jz      .Lfdeq_no
    xor     ecx, ecx
.Lfdeq_loop:
    cmp     ecx, FD_SIZE
    jge     .Lfdeq_yes
    movsxd  r8, ecx
    mov     eax, dword ptr [rdi + r8]
    cmp     eax, dword ptr [rsi + r8]
    jne     .Lfdeq_no
    add     ecx, 4
    jmp     .Lfdeq_loop
.Lfdeq_yes:
    mov     eax, 1
    ret
.Lfdeq_no:
    xor     eax, eax
    ret

.global food_data_clear
.type food_data_clear, @function
food_data_clear:
    test    rdi, rdi
    jz      .Lfdcl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lfdcl_ret:
    ret

.global food_data_serialize
.type food_data_serialize, @function
food_data_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lfdser_ret
    test    rsi, rsi
    jz      .Lfdser_ret
    cmp     edx, FD_WIRE
    jl      .Lfdser_ret
    mov     ecx, dword ptr [rdi + FD_FOOD]
    cmp     ecx, 0
    jl      .Lfdser_ret
    cmp     ecx, 20
    jg      .Lfdser_ret
    mov     r8d, dword ptr [rdi + FD_SAT]
    cmp     r8d, 0
    jl      .Lfdser_ret
    cmp     r8d, 40
    jg      .Lfdser_ret
    test    ecx, ecx
    jnz     .Lfdser_food_ok
    test    r8d, r8d
    jnz     .Lfdser_ret
.Lfdser_food_ok:
    mov     r9d, dword ptr [rdi + FD_EXH]
    cmp     r9d, 0
    jl      .Lfdser_ret
    cmp     r9d, 1000
    jg      .Lfdser_ret
    mov     r10d, dword ptr [rdi + FD_TIMER]
    cmp     r10d, 0
    jl      .Lfdser_ret
    cmp     r10d, 80
    jg      .Lfdser_ret
    mov     dword ptr [rsi + 0], FD_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], r8d
    mov     dword ptr [rsi + 12], r9d
    mov     dword ptr [rsi + 16], r10d
    mov     dword ptr [rsi + 20], 0
    mov     qword ptr [rsi + 24], 0
    mov     eax, FD_WIRE
.Lfdser_ret:
    ret

.global food_data_deserialize
.type food_data_deserialize, @function
food_data_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lfdd_ret
    cmp     esi, FD_WIRE
    jl      .Lfdd_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], FD_MAGIC
    jne     .Lfdd_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, 0
    jl      .Lfdd_no
    cmp     ecx, 20
    jg      .Lfdd_no
    mov     edx, dword ptr [rbx + 8]
    cmp     edx, 0
    jl      .Lfdd_no
    cmp     edx, 40
    jg      .Lfdd_no
    test    ecx, ecx
    jnz     .Lfdd_food_ok
    test    edx, edx
    jnz     .Lfdd_no
.Lfdd_food_ok:
    mov     r8d, dword ptr [rbx + 12]
    cmp     r8d, 0
    jl      .Lfdd_no
    cmp     r8d, 1000
    jg      .Lfdd_no
    mov     r9d, dword ptr [rbx + 16]
    cmp     r9d, 0
    jl      .Lfdd_no
    cmp     r9d, 80
    jg      .Lfdd_no
    call    food_data_create
    test    rax, rax
    jz      .Lfdd_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + FD_FOOD], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + FD_SAT], ecx
    mov     ecx, dword ptr [rbx + 12]
    mov     dword ptr [rax + FD_EXH], ecx
    mov     ecx, dword ptr [rbx + 16]
    mov     dword ptr [rax + FD_TIMER], ecx
    jmp     .Lfdd_ret
.Lfdd_no:
    xor     eax, eax
.Lfdd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
