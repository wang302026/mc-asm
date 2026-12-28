.intel_syntax noprefix

# ---------------------------------------------------------------------------
# note_block_pitch.asm — 音符盒乐器 0..15、音高 0..24
#
# 内存结构（16 字节）：
#   +0 instrument dword 0..15
#   +4 pitch      dword 0..24
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   note_block_pitch_create() -> instrument=0, pitch=0
#   get_instrument / get_pitch / get_pitch_clamped（pitch 钳制到 0..24）（NULL -1）
#   set_instrument(this, 0..15): 非法 0；变化 1，相同 0
#   set_pitch(this, 0..24): 非法 0；变化 1，相同 0
#   cycle_pitch(this): pitch==24 → 0，否则 pitch++，返回 1；NULL 0
#   reset(this): 全 0 返回 1
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'NTP1' = 0x3150544E
#   +4 instrument, +8 pitch, +12 reserved, +16 reserved qword 0
#   校验：instrument≤15；pitch≤24
# ---------------------------------------------------------------------------

.set NP_INST, 0
.set NP_PITCH, 4
.set NP_SIZE, 16
.set NP_WIRE, 24
.set NP_MAGIC, 0x3150544E
.set NP_IMAX, 15
.set NP_PMAX, 24

.section .text

.global note_block_pitch_create
.type note_block_pitch_create, @function
note_block_pitch_create:
    sub     rsp, 8
    mov     edi, NP_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lnp_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lnp_cr_ret:
    add     rsp, 8
    ret

.global note_block_pitch_get_instrument
.type note_block_pitch_get_instrument, @function
note_block_pitch_get_instrument:
    test    rdi, rdi
    jz      .Lnp_bad
    mov     eax, dword ptr [rdi + NP_INST]
    ret
.Lnp_bad:
    mov     eax, -1
    ret

.global note_block_pitch_get_pitch
.type note_block_pitch_get_pitch, @function
note_block_pitch_get_pitch:
    test    rdi, rdi
    jz      .Lnp_bad
    mov     eax, dword ptr [rdi + NP_PITCH]
    ret

.global note_block_pitch_set_instrument
.type note_block_pitch_set_instrument, @function
note_block_pitch_set_instrument:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lnp_si_ret
    cmp     esi, NP_IMAX
    ja      .Lnp_si_ret
    cmp     dword ptr [rdi + NP_INST], esi
    je      .Lnp_si_ret
    mov     dword ptr [rdi + NP_INST], esi
    mov     eax, 1
.Lnp_si_ret:
    ret

.global note_block_pitch_set_pitch
.type note_block_pitch_set_pitch, @function
note_block_pitch_set_pitch:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lnp_sp_ret
    cmp     esi, NP_PMAX
    ja      .Lnp_sp_ret
    cmp     dword ptr [rdi + NP_PITCH], esi
    je      .Lnp_sp_ret
    mov     dword ptr [rdi + NP_PITCH], esi
    mov     eax, 1
.Lnp_sp_ret:
    ret

.global note_block_pitch_cycle_pitch
.type note_block_pitch_cycle_pitch, @function
note_block_pitch_cycle_pitch:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lnp_cp_ret
    mov     ecx, dword ptr [rdi + NP_PITCH]
    cmp     ecx, NP_PMAX
    jae     .Lnp_cp_wrap
    inc     ecx
    mov     dword ptr [rdi + NP_PITCH], ecx
    mov     eax, 1
    ret
.Lnp_cp_wrap:
    mov     dword ptr [rdi + NP_PITCH], 0
    mov     eax, 1
.Lnp_cp_ret:
    ret

.global note_block_pitch_reset
.type note_block_pitch_reset, @function
note_block_pitch_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lnp_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lnp_rs_ret:
    ret

.global note_block_pitch_copy
.type note_block_pitch_copy, @function
note_block_pitch_copy:
    test    rdi, rdi
    jz      .Lnp_cp_bad
    test    rsi, rsi
    jz      .Lnp_cp_bad
    mov     edx, NP_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lnp_cp_bad:
    xor     eax, eax
    ret

.global note_block_pitch_equals
.type note_block_pitch_equals, @function
note_block_pitch_equals:
    cmp     rdi, rsi
    je      .Lnp_eq_yes
    test    rdi, rdi
    jz      .Lnp_eq_no
    test    rsi, rsi
    jz      .Lnp_eq_no
    mov     eax, dword ptr [rdi + NP_INST]
    cmp     eax, dword ptr [rsi + NP_INST]
    jne     .Lnp_eq_no
    mov     eax, dword ptr [rdi + NP_PITCH]
    cmp     eax, dword ptr [rsi + NP_PITCH]
    jne     .Lnp_eq_no
.Lnp_eq_yes:
    mov     eax, 1
    ret
.Lnp_eq_no:
    xor     eax, eax
    ret

.global note_block_pitch_clear
.type note_block_pitch_clear, @function
note_block_pitch_clear:
    test    rdi, rdi
    jz      .Lnp_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lnp_cc_ret:
    ret

# edi=instrument, esi=pitch -> eax 1/0
.type np_fields_valid, @function
np_fields_valid:
    cmp     edi, NP_IMAX
    ja      .Lnp_fv_bad
    cmp     esi, NP_PMAX
    ja      .Lnp_fv_bad
    mov     eax, 1
    ret
.Lnp_fv_bad:
    xor     eax, eax
    ret

.global note_block_pitch_serialize
.type note_block_pitch_serialize, @function
note_block_pitch_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lnp_ser_ret
    test    rsi, rsi
    jz      .Lnp_ser_ret
    cmp     edx, NP_WIRE
    jl      .Lnp_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + NP_INST]
    mov     esi, dword ptr [rbx + NP_PITCH]
    call    np_fields_valid
    test    eax, eax
    jz      .Lnp_ser_bad
    mov     dword ptr [r12 + 0], NP_MAGIC
    mov     eax, dword ptr [rbx + NP_INST]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + NP_PITCH]
    mov     dword ptr [r12 + 8], eax
    mov     dword ptr [r12 + 12], 0
    mov     qword ptr [r12 + 16], 0
    mov     eax, NP_WIRE
    jmp     .Lnp_ser_pop
.Lnp_ser_bad:
    xor     eax, eax
.Lnp_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lnp_ser_ret:
    ret

.global note_block_pitch_deserialize
.type note_block_pitch_deserialize, @function
note_block_pitch_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lnp_de_ret
    cmp     esi, NP_WIRE
    jl      .Lnp_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], NP_MAGIC
    jne     .Lnp_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    call    np_fields_valid
    test    eax, eax
    jz      .Lnp_de_no
    call    note_block_pitch_create
    test    rax, rax
    jz      .Lnp_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + NP_INST], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + NP_PITCH], ecx
    jmp     .Lnp_de_ret
.Lnp_de_no:
    xor     eax, eax
.Lnp_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
