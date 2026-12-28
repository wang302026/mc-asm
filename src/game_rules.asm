.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 12 - GameRules registry (boolean + integer rules, typed lookup)
#
# GameRules (32 bytes):
#   +0 dword count, +4 dword cap, +8 entries ptr (RuleEntry* array),
#   +16 qword reserved, +24 qword reserved2
# RuleEntry (32 bytes):
#   +0 qword name cstr, +8 dword type (0 bool, 1 int), +12 dword value,
#   +16 dword defaultValue, +20 dword minValue, +24 dword maxValue,
#   +28 dword reserved
#
# API:
#   gr_create() -> rax GameRules*
#   gr_register(rdi=gr, rsi=name, edx=type, ecx=default, r8d=min, r9d=max)
#       -> eax index or -1 (existing name updates bounds/default)
#   gr_count(rdi) -> eax
#   gr_entry_at(rdi, esi=index) -> rax RuleEntry* or 0
#   gr_find_index(rdi=gr, rsi=name) -> eax index or -1
#   gr_get_bool(rdi=gr, rsi=name) -> eax 0/1 (0 if unknown/non-bool)
#   gr_set_bool(rdi=gr, rsi=name, edx=0/1) -> eax 1/0
#   gr_get_int(rdi=gr, rsi=name) -> eax value (0 if unknown/non-int)
#   gr_set_int(rdi=gr, rsi=name, edx=value) -> eax 1/0 (clamps to bounds)
#   gr_reset(rdi=gr) -> eax count reset
#   gr_register_defaults(rdi=gr) -> eax number of rules registered
#   gr_count_bool(rdi=gr) -> eax
#   gr_count_int(rdi=gr) -> eax
# ---------------------------------------------------------------------------

.equ GR_COUNT, 0
.equ GR_CAP, 4
.equ GR_ENTRIES, 8
.equ GR_RESERVED, 16
.equ GR_RESERVED2, 24
.equ GR_SIZE, 32
.equ GR_INIT_CAP, 8

.equ GE_NAME, 0
.equ GE_TYPE, 8
.equ GE_VALUE, 12
.equ GE_DEFAULT, 16
.equ GE_MIN, 20
.equ GE_MAX, 24
.equ GE_RESERVED, 28
.equ GE_SIZE, 32

.section .rodata
gr_name_doDaylightCycle:        .asciz "doDaylightCycle"
gr_name_doWeatherCycle:         .asciz "doWeatherCycle"
gr_name_doMobSpawning:          .asciz "doMobSpawning"
gr_name_doFireTick:             .asciz "doFireTick"
gr_name_doTileDrops:            .asciz "doTileDrops"
gr_name_keepInventory:          .asciz "keepInventory"
gr_name_mobGriefing:            .asciz "mobGriefing"
gr_name_naturalRegeneration:    .asciz "naturalRegeneration"
gr_name_pvp:                    .asciz "pvp"
gr_name_commandBlocksEnabled:   .asciz "commandBlocksEnabled"
gr_name_randomTickSpeed:        .asciz "randomTickSpeed"
gr_name_spawnRadius:            .asciz "spawnRadius"
gr_name_maxEntityCramming:      .asciz "maxEntityCramming"
gr_name_fallDamage:             .asciz "fallDamage"
gr_name_freezeDamage:           .asciz "freezeDamage"
gr_name_waterSourceConversion:  .asciz "waterSourceConversion"
gr_name_lavaSourceConversion:   .asciz "lavaSourceConversion"
gr_name_playersSleepingPct:     .asciz "playersSleepingPercentage"
gr_name_maxCommandChainLength:  .asciz "maxCommandChainLength"
.align 8
gr_default_specs:
    # name ptr, type, default, min, max
    .quad gr_name_doDaylightCycle;      .long 0, 1, 0, 1
    .quad gr_name_doWeatherCycle;       .long 0, 1, 0, 1
    .quad gr_name_doMobSpawning;        .long 0, 1, 0, 1
    .quad gr_name_doFireTick;           .long 0, 1, 0, 1
    .quad gr_name_doTileDrops;          .long 0, 1, 0, 1
    .quad gr_name_keepInventory;        .long 0, 0, 0, 1
    .quad gr_name_mobGriefing;          .long 0, 1, 0, 1
    .quad gr_name_naturalRegeneration;  .long 0, 1, 0, 1
    .quad gr_name_pvp;                  .long 0, 1, 0, 1
    .quad gr_name_commandBlocksEnabled; .long 0, 1, 0, 1
    .quad gr_name_randomTickSpeed;      .long 1, 3, 0, 4096
    .quad gr_name_spawnRadius;          .long 1, 10, 0, 1000
    .quad gr_name_maxEntityCramming;    .long 1, 24, 0, 1000
    .quad gr_name_fallDamage;           .long 0, 1, 0, 1
    .quad gr_name_freezeDamage;         .long 0, 1, 0, 1
    .quad gr_name_waterSourceConversion; .long 0, 1, 0, 1
    .quad gr_name_lavaSourceConversion; .long 0, 1, 0, 1
    .quad gr_name_playersSleepingPct;   .long 1, 100, 0, 100
    .quad gr_name_maxCommandChainLength; .long 1, 65536, 0, 2147483647
gr_default_specs_end:

.section .text

.global gr_create
.type gr_create, @function
gr_create:
    push    rbx
    mov     edi, GR_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lgrc_fail
    mov     rbx, rax
    mov     rdi, rax
    xor     esi, esi
    mov     edx, GR_SIZE
    call    rt_memset
    mov     dword ptr [rbx + GR_CAP], GR_INIT_CAP
    mov     edi, GR_INIT_CAP * 8
    call    rt_alloc
    test    rax, rax
    jz      .Lgrc_fail
    mov     qword ptr [rbx + GR_ENTRIES], rax
    mov     rax, rbx
    pop     rbx
    ret
.Lgrc_fail:
    xor     eax, eax
    pop     rbx
    ret

.global gr_count
.type gr_count, @function
gr_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lgrcnt_ret
    mov     eax, dword ptr [rdi + GR_COUNT]
.Lgrcnt_ret:
    ret

.global gr_entry_at
.type gr_entry_at, @function
gr_entry_at:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lgrea_ret
    test    esi, esi
    js      .Lgrea_ret
    cmp     esi, dword ptr [rdi + GR_COUNT]
    jae     .Lgrea_ret
    mov     rax, qword ptr [rdi + GR_ENTRIES]
    mov     rax, qword ptr [rax + rsi*8]
.Lgrea_ret:
    ret

.global gr_find_index
.type gr_find_index, @function
gr_find_index:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lgrfi_ret
    test    rsi, rsi
    jz      .Lgrfi_ret
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12, rsi
    xor     r13d, r13d
.Lgrfi_loop:
    cmp     r13d, dword ptr [rbx + GR_COUNT]
    jae     .Lgrfi_none
    mov     rax, qword ptr [rbx + GR_ENTRIES]
    mov     r14, qword ptr [rax + r13*8]
    test    r14, r14
    jz      .Lgrfi_next
    mov     rdi, qword ptr [r14 + GE_NAME]
    mov     rsi, r12
    call    rt_strcmp
    test    eax, eax
    jz      .Lgrfi_found
.Lgrfi_next:
    inc     r13d
    jmp     .Lgrfi_loop
.Lgrfi_found:
    mov     eax, r13d
    jmp     .Lgrfi_pop
.Lgrfi_none:
    mov     eax, -1
.Lgrfi_pop:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
.Lgrfi_ret:
    ret

.global gr_register
.type gr_register, @function
gr_register:
    # rdi=gr, rsi=name, edx=type, ecx=default, r8d=min, r9d=max -> index/-1
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24
    test    rdi, rdi
    jz      .Lgrr_fail
    test    rsi, rsi
    jz      .Lgrr_fail
    cmp     edx, 1
    ja      .Lgrr_fail
    cmp     r8d, r9d
    jg      .Lgrr_fail
    cmp     ecx, r8d
    jl      .Lgrr_fail
    cmp     ecx, r9d
    jg      .Lgrr_fail
    mov     rbx, rdi
    mov     r12, rsi
    mov     dword ptr [rsp + 0], edx
    mov     dword ptr [rsp + 4], ecx
    mov     dword ptr [rsp + 8], r8d
    mov     dword ptr [rsp + 12], r9d
    call    gr_find_index
    test    eax, eax
    js      .Lgrr_new
    # update existing entry
    mov     ecx, eax
    mov     rax, qword ptr [rbx + GR_ENTRIES]
    mov     r13, qword ptr [rax + rcx*8]
    mov     eax, dword ptr [rsp + 4]
    mov     dword ptr [r13 + GE_DEFAULT], eax
    mov     dword ptr [r13 + GE_VALUE], eax
    mov     eax, dword ptr [rsp + 8]
    mov     dword ptr [r13 + GE_MIN], eax
    mov     eax, dword ptr [rsp + 12]
    mov     dword ptr [r13 + GE_MAX], eax
    mov     eax, ecx
    jmp     .Lgrr_ret
.Lgrr_new:
    mov     edi, GE_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lgrr_fail
    mov     r14, rax
    mov     rdi, rax
    xor     esi, esi
    mov     edx, GE_SIZE
    call    rt_memset
    mov     qword ptr [r14 + GE_NAME], r12
    mov     eax, dword ptr [rsp + 0]
    mov     dword ptr [r14 + GE_TYPE], eax
    mov     eax, dword ptr [rsp + 4]
    mov     dword ptr [r14 + GE_VALUE], eax
    mov     dword ptr [r14 + GE_DEFAULT], eax
    mov     eax, dword ptr [rsp + 8]
    mov     dword ptr [r14 + GE_MIN], eax
    mov     eax, dword ptr [rsp + 12]
    mov     dword ptr [r14 + GE_MAX], eax
    # grow if needed
    mov     eax, dword ptr [rbx + GR_COUNT]
    cmp     eax, dword ptr [rbx + GR_CAP]
    jb      .Lgrr_append
    mov     r15d, dword ptr [rbx + GR_CAP]
    shl     r15d, 1
    mov     edi, r15d
    shl     rdi, 3
    call    rt_alloc
    test    rax, rax
    jz      .Lgrr_fail
    mov     rdi, rax
    mov     rsi, qword ptr [rbx + GR_ENTRIES]
    mov     edx, dword ptr [rbx + GR_COUNT]
    shl     rdx, 3
    mov     qword ptr [rsp + 16], rax
    call    rt_memcpy
    mov     rax, qword ptr [rsp + 16]
    mov     qword ptr [rbx + GR_ENTRIES], rax
    mov     dword ptr [rbx + GR_CAP], r15d
.Lgrr_append:
    mov     eax, dword ptr [rbx + GR_COUNT]
    mov     rcx, qword ptr [rbx + GR_ENTRIES]
    mov     qword ptr [rcx + rax*8], r14
    mov     r13d, eax
    inc     eax
    mov     dword ptr [rbx + GR_COUNT], eax
    mov     eax, r13d
    jmp     .Lgrr_ret
.Lgrr_fail:
    mov     eax, -1
.Lgrr_ret:
    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global gr_get_bool
.type gr_get_bool, @function
gr_get_bool:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lgrgb_zero
    push    rbx
    mov     rbx, rdi
    call    gr_find_index
    test    eax, eax
    js      .Lgrgb_ret
    mov     ecx, eax
    mov     rax, qword ptr [rbx + GR_ENTRIES]
    mov     rcx, qword ptr [rax + rcx*8]
    cmp     dword ptr [rcx + GE_TYPE], 0
    jne     .Lgrgb_zero_pop
    mov     eax, dword ptr [rcx + GE_VALUE]
    test    eax, eax
    setne   al
    movzx   eax, al
.Lgrgb_ret:
    pop     rbx
    ret
.Lgrgb_zero_pop:
    xor     eax, eax
    pop     rbx
.Lgrgb_zero:
    ret

.global gr_set_bool
.type gr_set_bool, @function
gr_set_bool:
    # rdi=gr, rsi=name, edx=value -> eax 1/0
    test    rdi, rdi
    jz      .Lgrsb_fail
    push    rbx
    push    r12
    sub     rsp, 8
    mov     rbx, rdi
    mov     r12d, edx
    call    gr_find_index
    test    eax, eax
    js      .Lgrsb_pop_fail
    mov     ecx, eax
    mov     rax, qword ptr [rbx + GR_ENTRIES]
    mov     rcx, qword ptr [rax + rcx*8]
    cmp     dword ptr [rcx + GE_TYPE], 0
    jne     .Lgrsb_pop_fail
    xor     edx, edx
    test    r12d, r12d
    setne   dl
    mov     dword ptr [rcx + GE_VALUE], edx
    mov     eax, 1
    jmp     .Lgrsb_ret
.Lgrsb_pop_fail:
    xor     eax, eax
.Lgrsb_ret:
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.Lgrsb_fail:
    xor     eax, eax
    ret

.global gr_get_int
.type gr_get_int, @function
gr_get_int:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lgrgi_zero
    push    rbx
    mov     rbx, rdi
    call    gr_find_index
    test    eax, eax
    js      .Lgrgi_ret
    mov     ecx, eax
    mov     rax, qword ptr [rbx + GR_ENTRIES]
    mov     rcx, qword ptr [rax + rcx*8]
    cmp     dword ptr [rcx + GE_TYPE], 1
    jne     .Lgrgi_zero_pop
    mov     eax, dword ptr [rcx + GE_VALUE]
.Lgrgi_ret:
    pop     rbx
    ret
.Lgrgi_zero_pop:
    xor     eax, eax
    pop     rbx
.Lgrgi_zero:
    ret

.global gr_set_int
.type gr_set_int, @function
gr_set_int:
    # rdi=gr, rsi=name, edx=value -> eax 1/0 (clamped)
    test    rdi, rdi
    jz      .Lgrsi_fail
    push    rbx
    push    r12
    sub     rsp, 8
    mov     rbx, rdi
    mov     r12d, edx
    call    gr_find_index
    test    eax, eax
    js      .Lgrsi_pop_fail
    mov     ecx, eax
    mov     rax, qword ptr [rbx + GR_ENTRIES]
    mov     rcx, qword ptr [rax + rcx*8]
    cmp     dword ptr [rcx + GE_TYPE], 1
    jne     .Lgrsi_pop_fail
    cmp     r12d, dword ptr [rcx + GE_MIN]
    jge     .Lgrsi_hi
    mov     r12d, dword ptr [rcx + GE_MIN]
.Lgrsi_hi:
    cmp     r12d, dword ptr [rcx + GE_MAX]
    jle     .Lgrsi_store
    mov     r12d, dword ptr [rcx + GE_MAX]
.Lgrsi_store:
    mov     dword ptr [rcx + GE_VALUE], r12d
    mov     eax, 1
    jmp     .Lgrsi_ret
.Lgrsi_pop_fail:
    xor     eax, eax
.Lgrsi_ret:
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.Lgrsi_fail:
    xor     eax, eax
    ret

.global gr_reset
.type gr_reset, @function
gr_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lgrrset_ret
    xor     ecx, ecx
    mov     r8, qword ptr [rdi + GR_ENTRIES]
.Lgrrset_loop:
    cmp     ecx, dword ptr [rdi + GR_COUNT]
    jae     .Lgrrset_done
    mov     r9, qword ptr [r8 + rcx*8]
    test    r9, r9
    jz      .Lgrrset_next
    mov     edx, dword ptr [r9 + GE_DEFAULT]
    mov     dword ptr [r9 + GE_VALUE], edx
    inc     eax
.Lgrrset_next:
    inc     ecx
    jmp     .Lgrrset_loop
.Lgrrset_done:
.Lgrrset_ret:
    ret

.global gr_register_defaults
.type gr_register_defaults, @function
gr_register_defaults:
    test    rdi, rdi
    jz      .Lgrd_fail
    push    rbx
    push    r12
    push    r13
    push    r14
    sub     rsp, 24
    mov     rbx, rdi
    lea     r12, [rip + gr_default_specs]
    lea     r13, [rip + gr_default_specs_end]
    xor     r14d, r14d
.Lgrd_loop:
    cmp     r12, r13
    jae     .Lgrd_done
    mov     rdi, rbx
    mov     rsi, qword ptr [r12 + 0]
    mov     edx, dword ptr [r12 + 8]     # type
    mov     ecx, dword ptr [r12 + 12]    # default
    mov     r8d, dword ptr [r12 + 16]    # min
    mov     r9d, dword ptr [r12 + 20]    # max
    call    gr_register
    test    eax, eax
    js      .Lgrd_fail_pop
    inc     r14d
    add     r12, 24
    jmp     .Lgrd_loop
.Lgrd_done:
    mov     eax, r14d
    jmp     .Lgrd_ret
.Lgrd_fail_pop:
    mov     eax, -1
.Lgrd_ret:
    add     rsp, 24
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lgrd_fail:
    mov     eax, -1
    ret

.macro GR_COUNT_TYPE name, tp
.global \name
.type \name, @function
\name:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lgrct_end_\@
    xor     ecx, ecx
    xor     edx, edx
    mov     r8, qword ptr [rdi + GR_ENTRIES]
.Lgrct_loop_\@:
    cmp     ecx, dword ptr [rdi + GR_COUNT]
    jae     .Lgrct_done_\@
    mov     r9, qword ptr [r8 + rcx*8]
    cmp     dword ptr [r9 + GE_TYPE], \tp
    jne     .Lgrct_next_\@
    inc     edx
.Lgrct_next_\@:
    inc     ecx
    jmp     .Lgrct_loop_\@
.Lgrct_done_\@:
    mov     eax, edx
.Lgrct_end_\@:
    ret
.endm

GR_COUNT_TYPE gr_count_bool, 0
GR_COUNT_TYPE gr_count_int, 1

.section .note.GNU-stack,"",@progbits
