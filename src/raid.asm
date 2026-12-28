.intel_syntax noprefix

# ---------------------------------------------------------------------------
# raid.asm — 袭击（raid）状态：0 idle / 1 active / 2 victory
#
# 内存结构（16 字节）：
#   +0  wave   dword 0..10
#   +4  status dword 0..2
#   +8  omen   dword 0..5
#   +12 reserved dword 0
#
# 状态约束：
#   status0 (idle)   : wave==0 且 omen==0
#   status1 (active) : wave 1..10，omen 0..5
#   status2 (victory): wave 1..10，omen 0..5
#
# API：
#   raid_create() -> status0 wave0 omen0
#   raid_get_wave / get_status / get_omen（NULL -1）
#   raid_start(this, omen 0..5): 仅 idle 成功 -> status1 wave1 omen=arg，返回 1/0
#   raid_next_wave(this): 仅 active 且 wave<10 -> wave++ 返回 1；否则 0
#   raid_win(this): 仅 active -> status2 返回 1；否则 0
#   raid_reset(this): 恢复 idle -> 1/0
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'RAI1' = 0x31494152
#   +4 wave
#   +8 status
#   +12 omen
#   +16 reserved qword 0
# ---------------------------------------------------------------------------

.set RD_WAVE, 0
.set RD_STATUS, 4
.set RD_OMEN, 8
.set RD_SIZE, 16
.set RD_WIRE, 24
.set RD_MAGIC, 0x31494152
.set RD_MAX_WAVE, 10
.set RD_MAX_OMEN, 5

.section .text

.global raid_create
.type raid_create, @function
raid_create:
    sub     rsp, 8
    mov     edi, RD_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lrdcr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lrdcr_ret:
    add     rsp, 8
    ret

.global raid_get_wave
.type raid_get_wave, @function
raid_get_wave:
    test    rdi, rdi
    jz      .Lrdgw_bad
    mov     eax, dword ptr [rdi + RD_WAVE]
    ret
.Lrdgw_bad:
    mov     eax, -1
    ret

.global raid_get_status
.type raid_get_status, @function
raid_get_status:
    test    rdi, rdi
    jz      .Lrdgs_bad
    mov     eax, dword ptr [rdi + RD_STATUS]
    ret
.Lrdgs_bad:
    mov     eax, -1
    ret

.global raid_get_omen
.type raid_get_omen, @function
raid_get_omen:
    test    rdi, rdi
    jz      .Lrdgo_bad
    mov     eax, dword ptr [rdi + RD_OMEN]
    ret
.Lrdgo_bad:
    mov     eax, -1
    ret

.global raid_start
.type raid_start, @function
raid_start:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lrdst_ret
    cmp     dword ptr [rdi + RD_STATUS], 0
    jne     .Lrdst_ret
    cmp     esi, RD_MAX_OMEN
    ja      .Lrdst_ret
    mov     dword ptr [rdi + RD_WAVE], 1
    mov     dword ptr [rdi + RD_STATUS], 1
    mov     dword ptr [rdi + RD_OMEN], esi
    mov     eax, 1
.Lrdst_ret:
    ret

.global raid_next_wave
.type raid_next_wave, @function
raid_next_wave:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lrdnw_ret
    cmp     dword ptr [rdi + RD_STATUS], 1
    jne     .Lrdnw_ret
    mov     ecx, dword ptr [rdi + RD_WAVE]
    cmp     ecx, RD_MAX_WAVE
    jae     .Lrdnw_ret
    inc     ecx
    mov     dword ptr [rdi + RD_WAVE], ecx
    mov     eax, 1
.Lrdnw_ret:
    ret

.global raid_win
.type raid_win, @function
raid_win:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lrdwn_ret
    cmp     dword ptr [rdi + RD_STATUS], 1
    jne     .Lrdwn_ret
    mov     dword ptr [rdi + RD_STATUS], 2
    mov     eax, 1
.Lrdwn_ret:
    ret

.global raid_reset
.type raid_reset, @function
raid_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lrdrs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lrdrs_ret:
    ret

.global raid_copy
.type raid_copy, @function
raid_copy:
    test    rdi, rdi
    jz      .Lrdcp_bad
    test    rsi, rsi
    jz      .Lrdcp_bad
    mov     edx, RD_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lrdcp_bad:
    xor     eax, eax
    ret

.global raid_equals
.type raid_equals, @function
raid_equals:
    cmp     rdi, rsi
    je      .Lrdeq_yes
    test    rdi, rdi
    jz      .Lrdeq_no
    test    rsi, rsi
    jz      .Lrdeq_no
    mov     eax, dword ptr [rdi + RD_WAVE]
    cmp     eax, dword ptr [rsi + RD_WAVE]
    jne     .Lrdeq_no
    mov     eax, dword ptr [rdi + RD_STATUS]
    cmp     eax, dword ptr [rsi + RD_STATUS]
    jne     .Lrdeq_no
    mov     eax, dword ptr [rdi + RD_OMEN]
    cmp     eax, dword ptr [rsi + RD_OMEN]
    jne     .Lrdeq_no
.Lrdeq_yes:
    mov     eax, 1
    ret
.Lrdeq_no:
    xor     eax, eax
    ret

.global raid_clear
.type raid_clear, @function
raid_clear:
    test    rdi, rdi
    jz      .Lrdcl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lrdcl_ret:
    ret

.global raid_serialize
.type raid_serialize, @function
raid_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lrdser_ret
    test    rsi, rsi
    jz      .Lrdser_ret
    cmp     edx, RD_WIRE
    jl      .Lrdser_ret
    mov     r8d, dword ptr [rdi + RD_WAVE]
    cmp     r8d, RD_MAX_WAVE
    ja      .Lrdser_ret
    mov     ecx, dword ptr [rdi + RD_STATUS]
    cmp     ecx, 2
    ja      .Lrdser_ret
    mov     r9d, dword ptr [rdi + RD_OMEN]
    cmp     r9d, RD_MAX_OMEN
    ja      .Lrdser_ret
    test    ecx, ecx
    jz      .Lrdser_idle
    cmp     r8d, 1
    jb      .Lrdser_ret
    jmp     .Lrdser_ok
.Lrdser_idle:
    test    r8d, r8d
    jnz     .Lrdser_ret
    test    r9d, r9d
    jnz     .Lrdser_ret
.Lrdser_ok:
    mov     dword ptr [rsi + 0], RD_MAGIC
    mov     dword ptr [rsi + 4], r8d
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], r9d
    mov     qword ptr [rsi + 16], 0
    mov     eax, RD_WIRE
.Lrdser_ret:
    ret

.global raid_deserialize
.type raid_deserialize, @function
raid_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lrdd_ret
    cmp     esi, RD_WIRE
    jl      .Lrdd_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], RD_MAGIC
    jne     .Lrdd_no
    mov     r8d, dword ptr [rbx + 4]
    cmp     r8d, RD_MAX_WAVE
    ja      .Lrdd_no
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, 2
    ja      .Lrdd_no
    mov     r9d, dword ptr [rbx + 12]
    cmp     r9d, RD_MAX_OMEN
    ja      .Lrdd_no
    test    ecx, ecx
    jz      .Lrdd_idle
    cmp     r8d, 1
    jb      .Lrdd_no
    jmp     .Lrdd_ok
.Lrdd_idle:
    test    r8d, r8d
    jnz     .Lrdd_no
    test    r9d, r9d
    jnz     .Lrdd_no
.Lrdd_ok:
    call    raid_create
    test    rax, rax
    jz      .Lrdd_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + RD_WAVE], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + RD_STATUS], ecx
    mov     ecx, dword ptr [rbx + 12]
    mov     dword ptr [rax + RD_OMEN], ecx
    jmp     .Lrdd_ret
.Lrdd_no:
    xor     eax, eax
.Lrdd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
