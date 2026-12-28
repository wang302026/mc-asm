.intel_syntax noprefix

# ---------------------------------------------------------------------------
# sculk_catalyst.asm — 幽匿催发体绽放状态机（bloom / 阶段 / 倒计时）
#
# 内存结构（16 字节）：
#   +0  bloom dword 0/1
#   +4  phase dword 0 空闲, 1 绽放中, 2 消退中
#   +8  ticks dword 0..200 当前阶段剩余 tick
#   +12 reserved dword 0
#
# 状态转换：
#   bloom(): bloom==0 时 -> bloom=1, phase=1, ticks=100, 返回 1
#            已绽放或正在阶段中 -> 返回 0
#   tick():  phase=0 -> 返回 0
#            phase=1: ticks--, 归零转 phase=2 ticks=60，返回 1（转移）
#            phase=2: ticks--, 归零转 phase=0 bloom=0 ticks=0，返回 1（转移）
#            仅倒计时返回 0；NULL 返回 -1
#
# 线格式（24 字节）：
#   +0  magic dword = 'SCT1' = 0x31544353
#   +4  bloom
#   +8  phase
#   +12 ticks
#   +16 reserved qword 0
#
# 校验：bloom 0/1；phase 0..2；ticks 0..200；
#       bloom==0 时 phase==0 且 ticks==0；phase>0 时 bloom==1 且 ticks>0
#
# API：
#   sculk_catalyst_create()
#   sculk_catalyst_get_bloom / get_phase / get_ticks
#   sculk_catalyst_bloom(this) -> 1/0
#   sculk_catalyst_tick(this) -> 1 阶段转移 / 0 普通倒计时或空闲 / -1 NULL
#   copy/equals/clear/serialize/deserialize
# ---------------------------------------------------------------------------

.set SC_BLOOM, 0
.set SC_PHASE, 4
.set SC_TICKS, 8
.set SC_SIZE, 16
.set SC_WIRE, 24
.set SC_MAGIC, 0x31544353
.set SC_MAX_TICKS, 200

.section .text

.global sculk_catalyst_create
.type sculk_catalyst_create, @function
sculk_catalyst_create:
    sub     rsp, 8
    mov     edi, SC_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lsccr_ret
    mov     rdi, rax
    xor     esi, esi
    mov     edx, SC_SIZE
    call    rt_memset
.Lsccr_ret:
    add     rsp, 8
    ret

.global sculk_catalyst_get_bloom
.type sculk_catalyst_get_bloom, @function
sculk_catalyst_get_bloom:
    test    rdi, rdi
    jz      .Lscgb_bad
    mov     eax, dword ptr [rdi + SC_BLOOM]
    ret
.Lscgb_bad:
    mov     eax, -1
    ret

.global sculk_catalyst_get_phase
.type sculk_catalyst_get_phase, @function
sculk_catalyst_get_phase:
    test    rdi, rdi
    jz      .Lscgp_bad
    mov     eax, dword ptr [rdi + SC_PHASE]
    ret
.Lscgp_bad:
    mov     eax, -1
    ret

.global sculk_catalyst_get_ticks
.type sculk_catalyst_get_ticks, @function
sculk_catalyst_get_ticks:
    test    rdi, rdi
    jz      .Lscgt_bad
    mov     eax, dword ptr [rdi + SC_TICKS]
    ret
.Lscgt_bad:
    mov     eax, -1
    ret

.global sculk_catalyst_bloom
.type sculk_catalyst_bloom, @function
sculk_catalyst_bloom:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lscbl_ret
    cmp     dword ptr [rdi + SC_BLOOM], 0
    jne     .Lscbl_ret
    cmp     dword ptr [rdi + SC_PHASE], 0
    jne     .Lscbl_ret
    mov     dword ptr [rdi + SC_BLOOM], 1
    mov     dword ptr [rdi + SC_PHASE], 1
    mov     dword ptr [rdi + SC_TICKS], 100
    mov     eax, 1
.Lscbl_ret:
    ret

.global sculk_catalyst_tick
.type sculk_catalyst_tick, @function
sculk_catalyst_tick:
    test    rdi, rdi
    jz      .Lsctk_null
    mov     eax, dword ptr [rdi + SC_PHASE]
    test    eax, eax
    jz      .Lsctk_zero
    mov     ecx, dword ptr [rdi + SC_TICKS]
    dec     ecx
    test    ecx, ecx
    jg      .Lsctk_count
    cmp     eax, 1
    jne     .Lsctk_idle
    mov     dword ptr [rdi + SC_PHASE], 2
    mov     dword ptr [rdi + SC_TICKS], 60
    mov     eax, 1
    ret
.Lsctk_idle:
    mov     dword ptr [rdi + SC_PHASE], 0
    mov     dword ptr [rdi + SC_TICKS], 0
    mov     dword ptr [rdi + SC_BLOOM], 0
    mov     eax, 1
    ret
.Lsctk_count:
    mov     dword ptr [rdi + SC_TICKS], ecx
    xor     eax, eax
    ret
.Lsctk_zero:
    xor     eax, eax
    ret
.Lsctk_null:
    mov     eax, -1
    ret

.global sculk_catalyst_copy
.type sculk_catalyst_copy, @function
sculk_catalyst_copy:
    test    rdi, rdi
    jz      .Lsccp_bad
    test    rsi, rsi
    jz      .Lsccp_bad
    mov     edx, SC_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lsccp_bad:
    xor     eax, eax
    ret

.global sculk_catalyst_equals
.type sculk_catalyst_equals, @function
sculk_catalyst_equals:
    cmp     rdi, rsi
    je      .Lsceq_yes
    test    rdi, rdi
    jz      .Lsceq_no
    test    rsi, rsi
    jz      .Lsceq_no
    mov     eax, dword ptr [rdi + SC_BLOOM]
    cmp     eax, dword ptr [rsi + SC_BLOOM]
    jne     .Lsceq_no
    mov     eax, dword ptr [rdi + SC_PHASE]
    cmp     eax, dword ptr [rsi + SC_PHASE]
    jne     .Lsceq_no
    mov     eax, dword ptr [rdi + SC_TICKS]
    cmp     eax, dword ptr [rsi + SC_TICKS]
    jne     .Lsceq_no
.Lsceq_yes:
    mov     eax, 1
    ret
.Lsceq_no:
    xor     eax, eax
    ret

.global sculk_catalyst_clear
.type sculk_catalyst_clear, @function
sculk_catalyst_clear:
    test    rdi, rdi
    jz      .Lsccl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lsccl_ret:
    ret

.global sculk_catalyst_serialize
.type sculk_catalyst_serialize, @function
sculk_catalyst_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lscser_ret
    test    rsi, rsi
    jz      .Lscser_ret
    cmp     edx, SC_WIRE
    jl      .Lscser_ret
    mov     ecx, dword ptr [rdi + SC_BLOOM]
    cmp     ecx, 1
    ja      .Lscser_ret
    mov     r8d, dword ptr [rdi + SC_PHASE]
    cmp     r8d, 2
    ja      .Lscser_ret
    mov     r9d, dword ptr [rdi + SC_TICKS]
    cmp     r9d, SC_MAX_TICKS
    ja      .Lscser_ret
    test    ecx, ecx
    jnz     .Lscser_bloom_ok
    mov     eax, r8d
    or      eax, r9d
    jz      .Lscser_ok
    xor     eax, eax
    ret
.Lscser_bloom_ok:
    test    r8d, r8d
    jz      .Lscser_ok
    test    ecx, ecx
    jz      .Lscser_ret
    test    r9d, r9d
    jz      .Lscser_ret
.Lscser_ok:
    mov     dword ptr [rsi + 0], SC_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], r8d
    mov     dword ptr [rsi + 12], r9d
    mov     qword ptr [rsi + 16], 0
    mov     eax, SC_WIRE
.Lscser_ret:
    ret

.global sculk_catalyst_deserialize
.type sculk_catalyst_deserialize, @function
sculk_catalyst_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lscd_ret
    cmp     esi, SC_WIRE
    jl      .Lscd_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], SC_MAGIC
    jne     .Lscd_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, 1
    ja      .Lscd_no
    mov     r8d, dword ptr [rbx + 8]
    cmp     r8d, 2
    ja      .Lscd_no
    mov     r9d, dword ptr [rbx + 12]
    cmp     r9d, SC_MAX_TICKS
    ja      .Lscd_no
    test    ecx, ecx
    jnz     .Lscd_bloom_ok
    mov     eax, r8d
    or      eax, r9d
    jnz     .Lscd_no
.Lscd_bloom_ok:
    test    r8d, r8d
    jz      .Lscd_ok
    test    ecx, ecx
    jz      .Lscd_no
    test    r9d, r9d
    jz      .Lscd_no
.Lscd_ok:
    call    sculk_catalyst_create
    test    rax, rax
    jz      .Lscd_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + SC_BLOOM], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + SC_PHASE], ecx
    mov     ecx, dword ptr [rbx + 12]
    mov     dword ptr [rax + SC_TICKS], ecx
    jmp     .Lscd_ret
.Lscd_no:
    xor     eax, eax
.Lscd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
