.intel_syntax noprefix

# ---------------------------------------------------------------------------
# mob_effect.asm — 状态效果实例（效果 ID、持续时间、等级、标志）
#
# 内存结构（24 字节）：
#   +0  effect_id dword 1..1024
#   +4  duration  dword 0..1000000（0 表示已结束）
#   +8  amplifier dword 0..255
#   +12 flags     dword bit0 ambient, bit1 visible, bit2 show_icon,
#                       bit3 no_counter（其它位必须 0）
#   +16 reserved  qword
#
# 线格式（32 字节）：
#   +0  magic dword = 'MEF1' = 0x3146454D
#   +4  effect_id
#   +8  duration
#   +12 amplifier
#   +16 flags
#   +20 reserved 12B
#
# API：
#   mob_effect_create(effect_id, duration, amplifier, flags) -> ptr / NULL
#   mob_effect_get_effect_id / get_duration / get_amplifier / get_flags
#   mob_effect_is_ambient / is_visible / show_icon / no_counter -> 0/1（非法 0）
#   mob_effect_tick(this) -> 新 duration / -1 NULL
#   mob_effect_is_expired(this) -> 1 duration==0 / 0
#   mob_effect_merge(this, other) -> 1 被更强/更久同 ID 覆盖 / 0
#   copy/equals/clear/serialize/deserialize
# ---------------------------------------------------------------------------

.set ME_ID,   0
.set ME_DUR,  4
.set ME_AMP,  8
.set ME_FLAGS, 12
.set ME_SIZE, 24
.set ME_WIRE, 32
.set ME_MAGIC, 0x3146454D
.set ME_MAX_DUR, 1000000
.set ME_MAX_ID, 1024

.section .text

.global mob_effect_create
.type mob_effect_create, @function
mob_effect_create:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    xor     eax, eax
    test    edi, edi
    jle     .Lmec_ret
    cmp     edi, ME_MAX_ID
    jg      .Lmec_ret
    test    esi, esi
    js      .Lmec_ret
    cmp     esi, ME_MAX_DUR
    jg      .Lmec_ret
    test    edx, edx
    js      .Lmec_ret
    cmp     edx, 255
    jg      .Lmec_ret
    test    ecx, ~15
    jnz     .Lmec_ret
    mov     r12d, edi
    mov     r13d, esi
    mov     r14d, edx
    mov     r15d, ecx
    mov     edi, ME_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lmec_ret
    mov     dword ptr [rax + ME_ID], r12d
    mov     dword ptr [rax + ME_DUR], r13d
    mov     dword ptr [rax + ME_AMP], r14d
    mov     dword ptr [rax + ME_FLAGS], r15d
    mov     qword ptr [rax + 16], 0
.Lmec_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global mob_effect_get_effect_id
.type mob_effect_get_effect_id, @function
mob_effect_get_effect_id:
    test    rdi, rdi
    jz      .Lmegi_bad
    mov     eax, dword ptr [rdi + ME_ID]
    ret
.Lmegi_bad:
    mov     eax, -1
    ret

.global mob_effect_get_duration
.type mob_effect_get_duration, @function
mob_effect_get_duration:
    test    rdi, rdi
    jz      .Lmegd_bad
    mov     eax, dword ptr [rdi + ME_DUR]
    ret
.Lmegd_bad:
    mov     eax, -1
    ret

.global mob_effect_get_amplifier
.type mob_effect_get_amplifier, @function
mob_effect_get_amplifier:
    test    rdi, rdi
    jz      .Lmega_bad
    mov     eax, dword ptr [rdi + ME_AMP]
    ret
.Lmega_bad:
    mov     eax, -1
    ret

.global mob_effect_get_flags
.type mob_effect_get_flags, @function
mob_effect_get_flags:
    test    rdi, rdi
    jz      .Lmegf_bad
    mov     eax, dword ptr [rdi + ME_FLAGS]
    ret
.Lmegf_bad:
    mov     eax, -1
    ret

# helper: rdi=this, esi=bit -> eax 0/1, -1 null
.type mob_effect_flag, @function
mob_effect_flag:
    test    rdi, rdi
    jz      .Lmefl_bad
    mov     eax, dword ptr [rdi + ME_FLAGS]
    mov     ecx, esi
    shr     eax, cl
    and     eax, 1
    ret
.Lmefl_bad:
    mov     eax, -1
    ret

.global mob_effect_is_ambient
.type mob_effect_is_ambient, @function
mob_effect_is_ambient:
    xor     esi, esi
    jmp     mob_effect_flag

.global mob_effect_is_visible
.type mob_effect_is_visible, @function
mob_effect_is_visible:
    mov     esi, 1
    jmp     mob_effect_flag

.global mob_effect_show_icon
.type mob_effect_show_icon, @function
mob_effect_show_icon:
    mov     esi, 2
    jmp     mob_effect_flag

.global mob_effect_no_counter
.type mob_effect_no_counter, @function
mob_effect_no_counter:
    mov     esi, 3
    jmp     mob_effect_flag

.global mob_effect_tick
.type mob_effect_tick, @function
mob_effect_tick:
    test    rdi, rdi
    jz      .Lmetk_null
    mov     eax, dword ptr [rdi + ME_DUR]
    test    eax, eax
    jle     .Lmetk_ret
    dec     eax
    mov     dword ptr [rdi + ME_DUR], eax
.Lmetk_ret:
    ret
.Lmetk_null:
    mov     eax, -1
    ret

.global mob_effect_is_expired
.type mob_effect_is_expired, @function
mob_effect_is_expired:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lmeex_ret
    cmp     dword ptr [rdi + ME_DUR], 0
    jne     .Lmeex_ret
    mov     eax, 1
.Lmeex_ret:
    ret

.global mob_effect_merge
.type mob_effect_merge, @function
mob_effect_merge:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lmem_ret
    test    rsi, rsi
    jz      .Lmem_ret
    mov     ecx, dword ptr [rdi + ME_ID]
    cmp     ecx, dword ptr [rsi + ME_ID]
    jne     .Lmem_ret
    mov     ecx, dword ptr [rsi + ME_AMP]
    cmp     ecx, dword ptr [rdi + ME_AMP]
    jg      .Lmem_take
    jl      .Lmem_ret
    mov     ecx, dword ptr [rsi + ME_DUR]
    cmp     ecx, dword ptr [rdi + ME_DUR]
    jle     .Lmem_ret
.Lmem_take:
    mov     ecx, dword ptr [rsi + ME_DUR]
    mov     dword ptr [rdi + ME_DUR], ecx
    mov     ecx, dword ptr [rsi + ME_AMP]
    mov     dword ptr [rdi + ME_AMP], ecx
    mov     ecx, dword ptr [rsi + ME_FLAGS]
    mov     dword ptr [rdi + ME_FLAGS], ecx
    mov     eax, 1
.Lmem_ret:
    ret

.global mob_effect_copy
.type mob_effect_copy, @function
mob_effect_copy:
    test    rdi, rdi
    jz      .Lmecp_bad
    test    rsi, rsi
    jz      .Lmecp_bad
    mov     edx, ME_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lmecp_bad:
    xor     eax, eax
    ret

.global mob_effect_equals
.type mob_effect_equals, @function
mob_effect_equals:
    cmp     rdi, rsi
    je      .Lmeeq_yes
    test    rdi, rdi
    jz      .Lmeeq_no
    test    rsi, rsi
    jz      .Lmeeq_no
    xor     ecx, ecx
.Lmeeq_loop:
    cmp     ecx, 16
    jge     .Lmeeq_yes
    movsxd  r8, ecx
    mov     eax, dword ptr [rdi + r8]
    cmp     eax, dword ptr [rsi + r8]
    jne     .Lmeeq_no
    add     ecx, 4
    jmp     .Lmeeq_loop
.Lmeeq_yes:
    mov     eax, 1
    ret
.Lmeeq_no:
    xor     eax, eax
    ret

.global mob_effect_clear
.type mob_effect_clear, @function
mob_effect_clear:
    test    rdi, rdi
    jz      .Lmecl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     qword ptr [rdi + 16], 0
.Lmecl_ret:
    ret

.global mob_effect_serialize
.type mob_effect_serialize, @function
mob_effect_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lmeser_ret
    test    rsi, rsi
    jz      .Lmeser_ret
    cmp     edx, ME_WIRE
    jl      .Lmeser_ret
    mov     ecx, dword ptr [rdi + ME_ID]
    cmp     ecx, 1
    jl      .Lmeser_ret
    cmp     ecx, ME_MAX_ID
    jg      .Lmeser_ret
    mov     r8d, dword ptr [rdi + ME_DUR]
    test    r8d, r8d
    js      .Lmeser_ret
    cmp     r8d, ME_MAX_DUR
    jg      .Lmeser_ret
    mov     r9d, dword ptr [rdi + ME_AMP]
    test    r9d, r9d
    js      .Lmeser_ret
    cmp     r9d, 255
    jg      .Lmeser_ret
    mov     r10d, dword ptr [rdi + ME_FLAGS]
    test    r10d, ~15
    jnz     .Lmeser_ret
    mov     dword ptr [rsi + 0], ME_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], r8d
    mov     dword ptr [rsi + 12], r9d
    mov     dword ptr [rsi + 16], r10d
    mov     dword ptr [rsi + 20], 0
    mov     qword ptr [rsi + 24], 0
    mov     eax, ME_WIRE
.Lmeser_ret:
    ret

.global mob_effect_deserialize
.type mob_effect_deserialize, @function
mob_effect_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lmed_ret
    cmp     esi, ME_WIRE
    jl      .Lmed_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], ME_MAGIC
    jne     .Lmed_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, 1
    jl      .Lmed_no
    cmp     ecx, ME_MAX_ID
    jg      .Lmed_no
    mov     edx, dword ptr [rbx + 8]
    test    edx, edx
    js      .Lmed_no
    cmp     edx, ME_MAX_DUR
    jg      .Lmed_no
    mov     r8d, dword ptr [rbx + 12]
    test    r8d, r8d
    js      .Lmed_no
    cmp     r8d, 255
    jg      .Lmed_no
    mov     r9d, dword ptr [rbx + 16]
    test    r9d, ~15
    jnz     .Lmed_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    mov     edx, dword ptr [rbx + 12]
    mov     ecx, dword ptr [rbx + 16]
    call    mob_effect_create
    jmp     .Lmed_ret
.Lmed_no:
    xor     eax, eax
.Lmed_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
