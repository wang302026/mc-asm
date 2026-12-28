.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 6 - block state property model + block registry core
#
# StateProperty (32 bytes, arena):
#   +0 name ptr       +8 name len (qword)
#   +16 values ptr    +24 count (dword)   ; values = count * 16-byte slices {ptr,len}
#
# StateDefinition (32 bytes, arena):
#   +0 prop_count dword  +4 state_count dword
#   +8 properties ptr qword (array of StateProperty*)
#   +16 multipliers ptr qword (dword array; radix multipliers)
#   +24 reserved
#   State id = sum(value_index_i * multiplier_i); multiplier_0=1.
#   state 0 is the all-first-values state (equivalent to StateDefinition.any()).
#
# BlockRegistry (24 bytes, arena):
#   +0 count dword  +4 total_states dword  +8 entries ptr qword  +16 cap dword
# BlockEntry (32 bytes, arena):
#   +0 Identifier* ptr  +8 StateDefinition* ptr
#   +16 global_base dword  +20 local_states dword  +24 default_local dword
#
# API:
#   state_property_create(rdi=name ptr, rsi=name len, rdx=values ptr, rcx=count) -> rax=prop or 0
#   state_property_value_count(rdi=prop) -> eax
#   state_property_name(rdi=prop) -> rax=ptr, rdx=len
#   state_property_value(rdi=prop, esi=index) -> rax=ptr, rdx=len (0,0 if bad)
#   state_property_index(rdi=prop, rsi=ptr, rdx=len) -> eax=index or -1
#   state_definition_create(rdi=props ptr array, rsi=prop_count) -> rax=def or 0
#   state_definition_property_count(rdi=def) -> eax
#   state_definition_state_count(rdi=def) -> eax
#   state_definition_property_at(rdi=def, esi=idx) -> rax=prop or 0
#   state_definition_find_property(rdi=def, rsi=name ptr, rdx=name len) -> eax idx or -1
#   state_definition_get_value_index(rdi=def, esi=state, edx=prop_idx) -> eax idx or -1
#   state_definition_set_value_index(rdi=def, esi=state, edx=prop_idx, ecx=value_idx) -> eax new state or -1
#   state_definition_cycle(rdi=def, esi=state, edx=prop_idx) -> eax new state or -1
#   block_registry_create() -> rax=registry or 0
#   block_registry_register(rdi=reg, rsi=Identifier*, rdx=StateDefinition*, ecx=default_local_state) -> eax block idx or -1
#   block_registry_size(rdi=reg) -> eax
#   block_registry_total_states(rdi=reg) -> eax
#   block_registry_get(rdi=reg, esi=block_idx) -> rax=entry or 0
#   block_registry_find(rdi=reg, rsi=Identifier*) -> eax block_idx or -1
#   block_registry_state_to_block(rdi=reg, esi=global_state) -> eax block_idx or -1, edx=local_state
#   block_registry_block_default_global(rdi=reg, esi=block_idx) -> eax global_state or -1
# ---------------------------------------------------------------------------

.equ PR_NAME_PTR, 0
.equ PR_NAME_LEN, 8
.equ PR_VALUES, 16
.equ PR_COUNT, 24
.equ PR_SIZE, 32

.equ SD_PROP_COUNT, 0
.equ SD_STATE_COUNT, 4
.equ SD_PROPS, 8
.equ SD_MULT, 16
.equ SD_SIZE, 32

.equ BR_COUNT, 0
.equ BR_TOTAL, 4
.equ BR_ENTRIES, 8
.equ BR_CAP, 16
.equ BR_SIZE, 24

.equ BE_ID, 0
.equ BE_DEF, 8
.equ BE_BASE, 16
.equ BE_LOCAL_COUNT, 20
.equ BE_DEFAULT, 24
.equ BE_SIZE, 32

.section .text

# internal dup bytes (len>0) -> rax copy or 0
.type s6_dup, @function
s6_dup:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     rdi, rsi
    call    rt_alloc
    test    rax, rax
    jz      .Ls6dup_fail
    mov     r13, rax
    mov     rdi, rax
    mov     rsi, rbx
    mov     rdx, r12
    call    rt_memcpy
    mov     rax, r13
    jmp     .Ls6dup_ret
.Ls6dup_fail:
    xor     eax, eax
.Ls6dup_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global state_property_create
.type state_property_create, @function
# rdi=name ptr, rsi=name len, rdx=values array ptr, rcx=count -> rax=prop or 0
state_property_create:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    mov     r12, rdi              # name ptr
    mov     r13, rsi              # name len
    mov     r14, rdx              # values ptr
    mov     r15, rcx              # count
    test    r12, r12
    jz      .Lspc_fail
    test    r13, r13
    jz      .Lspc_fail
    test    r14, r14
    jz      .Lspc_fail
    test    r15, r15
    jz      .Lspc_fail
    cmp     r15, 1024
    ja      .Lspc_fail
    mov     edi, PR_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lspc_fail
    mov     rbx, rax
    mov     qword ptr [rbx + PR_NAME_PTR], 0
    mov     qword ptr [rbx + PR_NAME_LEN], r13
    mov     qword ptr [rbx + PR_VALUES], 0
    mov     dword ptr [rbx + PR_COUNT], r15d
    mov     rdi, r12
    mov     rsi, r13
    call    s6_dup
    test    rax, rax
    jz      .Lspc_fail
    mov     qword ptr [rbx + PR_NAME_PTR], rax
    # allocate values slice array count*16
    mov     rdi, r15
    shl     rdi, 4
    call    rt_alloc
    test    rax, rax
    jz      .Lspc_fail
    mov     qword ptr [rbx + PR_VALUES], rax
    mov     rbp, rax              # dst array
    xor     ecx, ecx
.Lspc_vloop:
    cmp     rcx, r15
    jae     .Lspc_ok
    mov     r8, rcx
    shl     r8, 4
    mov     rdi, qword ptr [r14 + r8]        # src ptr
    mov     rsi, qword ptr [r14 + r8 + 8]    # src len
    test    rdi, rdi
    jz      .Lspc_fail
    test    rsi, rsi
    jz      .Lspc_fail
    push    rcx
    call    s6_dup
    pop     rcx
    test    rax, rax
    jz      .Lspc_fail
    mov     r8, rcx
    shl     r8, 4
    mov     qword ptr [rbp + r8], rax
    mov     r9, qword ptr [r14 + r8 + 8]
    mov     qword ptr [rbp + r8 + 8], r9
    inc     rcx
    jmp     .Lspc_vloop
.Lspc_ok:
    mov     rax, rbx
    jmp     .Lspc_ret
.Lspc_fail:
    xor     eax, eax
.Lspc_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global state_property_value_count
.type state_property_value_count, @function
state_property_value_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lspvc_ret
    mov     eax, dword ptr [rdi + PR_COUNT]
.Lspvc_ret:
    ret

.global state_property_name
.type state_property_name, @function
state_property_name:
    xor     eax, eax
    xor     edx, edx
    test    rdi, rdi
    jz      .Lspn_ret
    mov     rax, qword ptr [rdi + PR_NAME_PTR]
    mov     rdx, qword ptr [rdi + PR_NAME_LEN]
.Lspn_ret:
    ret

.global state_property_value
.type state_property_value, @function
state_property_value:
    xor     eax, eax
    xor     edx, edx
    test    rdi, rdi
    jz      .Lspv_ret
    mov     ecx, dword ptr [rdi + PR_COUNT]
    cmp     esi, ecx
    jae     .Lspv_ret
    mov     ecx, esi
    shl     rcx, 4
    add     rcx, qword ptr [rdi + PR_VALUES]
    mov     rax, qword ptr [rcx]
    mov     rdx, qword ptr [rcx + 8]
.Lspv_ret:
    ret

.global state_property_index
.type state_property_index, @function
# rdi=prop, rsi=ptr, rdx=len -> eax index or -1
state_property_index:
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rdx
    test    rbx, rbx
    jz      .Lspi_no
    xor     r14d, r14d
.Lspi_loop:
    cmp     r14d, dword ptr [rbx + PR_COUNT]
    jae     .Lspi_no
    mov     rax, qword ptr [rbx + PR_VALUES]
    mov     rcx, r14
    shl     rcx, 4
    cmp     qword ptr [rax + rcx + 8], r13
    jne     .Lspi_next
    mov     rdi, qword ptr [rax + rcx]
    mov     rsi, r12
    mov     rdx, r13
    call    rt_memcmp
    test    eax, eax
    jz      .Lspi_found
.Lspi_next:
    inc     r14d
    jmp     .Lspi_loop
.Lspi_found:
    mov     eax, r14d
    jmp     .Lspi_ret
.Lspi_no:
    mov     eax, -1
.Lspi_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global state_definition_create
.type state_definition_create, @function
# rdi=props ptr array, rsi=prop_count -> rax=def or 0
state_definition_create:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    mov     r12, rdi
    mov     r13, rsi
    cmp     r13, 1024
    ja      .Lsdc_fail
    mov     edi, SD_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lsdc_fail
    mov     rbx, rax
    mov     dword ptr [rbx + SD_PROP_COUNT], r13d
    mov     qword ptr [rbx + SD_PROPS], 0
    mov     qword ptr [rbx + SD_MULT], 0
    test    r13, r13
    jnz     .Lsdc_multi
    mov     dword ptr [rbx + SD_STATE_COUNT], 1
    mov     rax, rbx
    jmp     .Lsdc_ret
.Lsdc_multi:
    test    r12, r12
    jz      .Lsdc_fail
    # validate props and allocate copies
    mov     rdi, r13
    shl     rdi, 3
    call    rt_alloc
    test    rax, rax
    jz      .Lsdc_fail
    mov     qword ptr [rbx + SD_PROPS], rax
    mov     rbp, rax
    xor     ecx, ecx
.Lsdc_copy_props:
    cmp     rcx, r13
    jae     .Lsdc_props_done
    mov     rax, qword ptr [r12 + rcx * 8]
    test    rax, rax
    jz      .Lsdc_fail
    cmp     dword ptr [rax + PR_COUNT], 0
    je      .Lsdc_fail
    mov     qword ptr [rbp + rcx * 8], rax
    inc     rcx
    jmp     .Lsdc_copy_props
.Lsdc_props_done:
    mov     rdi, r13
    shl     rdi, 2
    call    rt_alloc
    test    rax, rax
    jz      .Lsdc_fail
    mov     qword ptr [rbx + SD_MULT], rax
    mov     r14, rax               # mult ptr
    mov     dword ptr [r14], 1
    mov     r15, 1                 # running product (64-bit)
    xor     ecx, ecx
.Lsdc_mult_loop:
    cmp     rcx, r13
    jae     .Lsdc_mult_done
    mov     rax, qword ptr [rbp + rcx * 8]
    mov     eax, dword ptr [rax + PR_COUNT]
    mov     r8, r15
    imul    r8, rax
    mov     rax, 0x7fffffff
    cmp     r8, rax
    ja      .Lsdc_fail
    # store next multiplier if not last
    lea     rdx, [rcx + 1]
    cmp     rdx, r13
    jae     .Lsdc_store_final
    mov     dword ptr [r14 + rdx * 4], r8d
.Lsdc_store_final:
    mov     r15, r8
    inc     rcx
    jmp     .Lsdc_mult_loop
.Lsdc_mult_done:
    mov     dword ptr [rbx + SD_STATE_COUNT], r15d
    mov     rax, rbx
    jmp     .Lsdc_ret
.Lsdc_fail:
    xor     eax, eax
.Lsdc_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global state_definition_property_count
.type state_definition_property_count, @function
state_definition_property_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsdp_ret
    mov     eax, dword ptr [rdi + SD_PROP_COUNT]
.Lsdp_ret:
    ret

.global state_definition_state_count
.type state_definition_state_count, @function
state_definition_state_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsdsc_ret
    mov     eax, dword ptr [rdi + SD_STATE_COUNT]
.Lsdsc_ret:
    ret

.global state_definition_property_at
.type state_definition_property_at, @function
state_definition_property_at:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsdpa_ret
    cmp     esi, dword ptr [rdi + SD_PROP_COUNT]
    jae     .Lsdpa_ret
    mov     rax, qword ptr [rdi + SD_PROPS]
    mov     ecx, esi
    mov     rax, qword ptr [rax + rcx * 8]
.Lsdpa_ret:
    ret

.global state_definition_find_property
.type state_definition_find_property, @function
# rdi=def, rsi=name ptr, rdx=name len -> eax index or -1
state_definition_find_property:
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rdx
    test    rbx, rbx
    jz      .Lsdfp_no
    xor     r14d, r14d
.Lsdfp_loop:
    cmp     r14d, dword ptr [rbx + SD_PROP_COUNT]
    jae     .Lsdfp_no
    mov     rax, qword ptr [rbx + SD_PROPS]
    mov     rdi, qword ptr [rax + r14 * 8]
    cmp     qword ptr [rdi + PR_NAME_LEN], r13
    jne     .Lsdfp_next
    mov     rdi, qword ptr [rdi + PR_NAME_PTR]
    mov     rsi, r12
    mov     rdx, r13
    call    rt_memcmp
    test    eax, eax
    jz      .Lsdfp_found
.Lsdfp_next:
    inc     r14d
    jmp     .Lsdfp_loop
.Lsdfp_found:
    mov     eax, r14d
    jmp     .Lsdfp_ret
.Lsdfp_no:
    mov     eax, -1
.Lsdfp_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global state_definition_get_value_index
.type state_definition_get_value_index, @function
# rdi=def, esi=state, edx=prop_idx -> eax value idx or -1
state_definition_get_value_index:
    test    rdi, rdi
    jz      .Lsdg_no
    mov     eax, dword ptr [rdi + SD_STATE_COUNT]
    cmp     esi, eax
    jae     .Lsdg_no
    mov     eax, dword ptr [rdi + SD_PROP_COUNT]
    cmp     edx, eax
    jae     .Lsdg_no
    mov     r8, qword ptr [rdi + SD_MULT]
    mov     r9d, edx
    mov     ecx, dword ptr [r8 + r9 * 4]      # mult
    mov     eax, esi
    xor     edx, edx
    div     ecx                                # eax = state / mult
    mov     r8, qword ptr [rdi + SD_PROPS]
    mov     r8, qword ptr [r8 + r9 * 8]        # prop
    mov     ecx, dword ptr [r8 + PR_COUNT]
    xor     edx, edx
    div     ecx
    mov     eax, edx
    ret
.Lsdg_no:
    mov     eax, -1
    ret

.global state_definition_set_value_index
.type state_definition_set_value_index, @function
# rdi=def, esi=state, edx=prop_idx, ecx=new_value_idx -> eax new state or -1
state_definition_set_value_index:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    mov     r12d, esi              # state
    mov     r13d, edx              # prop idx
    mov     r14d, ecx              # new value
    test    rbx, rbx
    jz      .Lsds_no
    mov     eax, dword ptr [rbx + SD_STATE_COUNT]
    cmp     r12d, eax
    jae     .Lsds_no
    mov     eax, dword ptr [rbx + SD_PROP_COUNT]
    cmp     r13d, eax
    jae     .Lsds_no
    mov     rax, qword ptr [rbx + SD_PROPS]
    mov     rax, qword ptr [rax + r13 * 8]
    cmp     r14d, dword ptr [rax + PR_COUNT]
    jae     .Lsds_no
    # old value index
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    call    state_definition_get_value_index
    cmp     eax, -1
    je      .Lsds_no
    mov     r15d, eax              # old
    sub     r14d, r15d             # delta value idx (signed)
    movsxd  r14, r14d
    mov     rax, qword ptr [rbx + SD_MULT]
    mov     ecx, dword ptr [rax + r13 * 4]
    imul    r14, rcx
    mov     eax, r12d
    add     rax, r14
    jmp     .Lsds_ret
.Lsds_no:
    mov     eax, -1
.Lsds_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global state_definition_cycle
.type state_definition_cycle, @function
# rdi=def, esi=state, edx=prop_idx -> eax new state or -1
state_definition_cycle:
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    test    rbx, rbx
    jz      .Lsdc2_no
    mov     eax, dword ptr [rbx + SD_STATE_COUNT]
    cmp     r12d, eax
    jae     .Lsdc2_no
    mov     eax, dword ptr [rbx + SD_PROP_COUNT]
    cmp     r13d, eax
    jae     .Lsdc2_no
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    call    state_definition_get_value_index
    cmp     eax, -1
    je      .Lsdc2_no
    mov     r14d, eax
    mov     rax, qword ptr [rbx + SD_PROPS]
    mov     rax, qword ptr [rax + r13 * 8]
    mov     ecx, dword ptr [rax + PR_COUNT]
    lea     edx, [r14 + 1]
    cmp     edx, ecx
    jb      .Lsdc2_go
    xor     edx, edx
.Lsdc2_go:
    mov     rdi, rbx
    mov     esi, r12d
    mov     ecx, edx
    mov     edx, r13d
    call    state_definition_set_value_index
    jmp     .Lsdc2_ret
.Lsdc2_no:
    mov     eax, -1
.Lsdc2_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------- BlockRegistry ----------------

.global block_registry_create
.type block_registry_create, @function
block_registry_create:
    push    rbx
    mov     edi, BR_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lbrc_fail
    mov     rbx, rax
    mov     dword ptr [rbx + BR_COUNT], 0
    mov     dword ptr [rbx + BR_TOTAL], 0
    mov     qword ptr [rbx + BR_ENTRIES], 0
    mov     dword ptr [rbx + BR_CAP], 8
    mov     edi, 8 * BE_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lbrc_fail
    mov     qword ptr [rbx + BR_ENTRIES], rax
    mov     rax, rbx
    jmp     .Lbrc_ret
.Lbrc_fail:
    xor     eax, eax
.Lbrc_ret:
    pop     rbx
    ret

.global block_registry_register
.type block_registry_register, @function
# rdi=reg, rsi=id, rdx=def, ecx=default_local -> eax block idx or -1
block_registry_register:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rdx
    mov     r14d, ecx
    test    rbx, rbx
    jz      .Lbrr_fail
    test    r12, r12
    jz      .Lbrr_fail
    test    r13, r13
    jz      .Lbrr_fail
    mov     eax, dword ptr [r13 + SD_STATE_COUNT]
    test    eax, eax
    jz      .Lbrr_fail
    cmp     r14d, eax
    jae     .Lbrr_fail
    # duplicate id check
    xor     ecx, ecx
.Lbrr_dup_loop:
    cmp     ecx, dword ptr [rbx + BR_COUNT]
    jae     .Lbrr_dup_done
    mov     rax, qword ptr [rbx + BR_ENTRIES]
    mov     rax, qword ptr [rax + rcx * 8]
    mov     rdi, qword ptr [rax + BE_ID]
    mov     rsi, r12
    push    rcx
    call    identifier_equals
    pop     rcx
    test    eax, eax
    jnz     .Lbrr_fail
    inc     ecx
    jmp     .Lbrr_dup_loop
.Lbrr_dup_done:
    # grow if needed
    mov     eax, dword ptr [rbx + BR_COUNT]
    cmp     eax, dword ptr [rbx + BR_CAP]
    jb      .Lbrr_cap_ok
    mov     ebp, dword ptr [rbx + BR_CAP]
    shl     ebp, 1
    mov     rdi, rbp
    shl     rdi, 3
    call    rt_alloc
    test    rax, rax
    jz      .Lbrr_fail
    mov     r15, rax
    mov     rdi, rax
    mov     rsi, qword ptr [rbx + BR_ENTRIES]
    mov     edx, dword ptr [rbx + BR_COUNT]
    shl     rdx, 3
    call    rt_memcpy
    mov     qword ptr [rbx + BR_ENTRIES], r15
    mov     dword ptr [rbx + BR_CAP], ebp
.Lbrr_cap_ok:
    mov     edi, BE_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lbrr_fail
    mov     r15, rax
    mov     qword ptr [r15 + BE_ID], r12
    mov     qword ptr [r15 + BE_DEF], r13
    mov     eax, dword ptr [rbx + BR_TOTAL]
    mov     dword ptr [r15 + BE_BASE], eax
    mov     ecx, dword ptr [r13 + SD_STATE_COUNT]
    mov     dword ptr [r15 + BE_LOCAL_COUNT], ecx
    mov     dword ptr [r15 + BE_DEFAULT], r14d
    # total += local count, overflow check against 2^31-1
    mov     rax, rax
    add     rax, rcx
    mov     rdx, 0x7fffffff
    cmp     rax, rdx
    ja      .Lbrr_fail
    mov     dword ptr [rbx + BR_TOTAL], eax
    mov     ecx, dword ptr [rbx + BR_COUNT]
    mov     rax, qword ptr [rbx + BR_ENTRIES]
    mov     qword ptr [rax + rcx * 8], r15
    inc     ecx
    mov     dword ptr [rbx + BR_COUNT], ecx
    mov     eax, ecx
    dec     eax
    jmp     .Lbrr_ret
.Lbrr_fail:
    mov     eax, -1
.Lbrr_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global block_registry_size
.type block_registry_size, @function
block_registry_size:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbrs_ret
    mov     eax, dword ptr [rdi + BR_COUNT]
.Lbrs_ret:
    ret

.global block_registry_total_states
.type block_registry_total_states, @function
block_registry_total_states:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbrts_ret
    mov     eax, dword ptr [rdi + BR_TOTAL]
.Lbrts_ret:
    ret

.global block_registry_get
.type block_registry_get, @function
block_registry_get:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbrg_ret
    cmp     esi, dword ptr [rdi + BR_COUNT]
    jae     .Lbrg_ret
    mov     rax, qword ptr [rdi + BR_ENTRIES]
    mov     ecx, esi
    mov     rax, qword ptr [rax + rcx * 8]
.Lbrg_ret:
    ret

.global block_registry_find
.type block_registry_find, @function
# rdi=reg, rsi=id -> eax block idx or -1
block_registry_find:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    test    rbx, rbx
    jz      .Lbrf_no
    test    r12, r12
    jz      .Lbrf_no
    xor     r13d, r13d
.Lbrf_loop:
    cmp     r13d, dword ptr [rbx + BR_COUNT]
    jae     .Lbrf_no
    mov     rax, qword ptr [rbx + BR_ENTRIES]
    mov     rax, qword ptr [rax + r13 * 8]
    mov     rdi, qword ptr [rax + BE_ID]
    mov     rsi, r12
    call    identifier_equals
    test    eax, eax
    jnz     .Lbrf_found
    inc     r13d
    jmp     .Lbrf_loop
.Lbrf_found:
    mov     eax, r13d
    jmp     .Lbrf_ret
.Lbrf_no:
    mov     eax, -1
.Lbrf_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global block_registry_state_to_block
.type block_registry_state_to_block, @function
# rdi=reg, esi=global_state -> eax block idx or -1, edx=local_state
block_registry_state_to_block:
    test    rdi, rdi
    jz      .Lbrsb_no
    mov     eax, dword ptr [rdi + BR_TOTAL]
    cmp     esi, eax
    jae     .Lbrsb_no
    xor     ecx, ecx
.Lbrsb_loop:
    cmp     ecx, dword ptr [rdi + BR_COUNT]
    jae     .Lbrsb_no
    mov     rax, qword ptr [rdi + BR_ENTRIES]
    mov     r8, qword ptr [rax + rcx * 8]
    mov     r9d, dword ptr [r8 + BE_BASE]
    cmp     esi, r9d
    jb      .Lbrsb_next
    mov     r10d, r9d
    add     r10d, dword ptr [r8 + BE_LOCAL_COUNT]
    cmp     esi, r10d
    jae     .Lbrsb_next
    mov     eax, esi
    sub     eax, r9d
    mov     edx, eax
    mov     eax, ecx
    ret
.Lbrsb_next:
    inc     ecx
    jmp     .Lbrsb_loop
.Lbrsb_no:
    mov     eax, -1
    xor     edx, edx
    ret

.global block_registry_block_default_global
.type block_registry_block_default_global, @function
# rdi=reg, esi=block_idx -> eax global state or -1
block_registry_block_default_global:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbrbd_bad
    cmp     esi, dword ptr [rdi + BR_COUNT]
    jae     .Lbrbd_bad
    mov     rax, qword ptr [rdi + BR_ENTRIES]
    mov     ecx, esi
    mov     rdx, qword ptr [rax + rcx * 8]
    mov     eax, dword ptr [rdx + BE_BASE]
    add     eax, dword ptr [rdx + BE_DEFAULT]
    ret
.Lbrbd_bad:
    mov     eax, -1
    ret

.section .note.GNU-stack,"",@progbits
