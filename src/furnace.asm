.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 13 - Furnace block entity: fuel burning, cooking progress, output
#
# Furnace (128 bytes, arena):
#   +0   qword RecipeRegistry*
#   +8   ItemStack input  (32)
#   +40  ItemStack fuel   (32)
#   +72  ItemStack output (32)
#   +104 dword burnTime remaining
#   +108 dword burnTimeTotal (current burn's full duration)
#   +112 dword cookTime
#   +116 dword cookTimeTotal
#   +120 dword currentRecipe index or -1
#   +124 dword reserved
#
# furnace_tick(rdi) -> eax flags:
#   bit0 lit after tick, bit1 fuel consumed this tick, bit2 item smelted
#
# Built-in fuel values: coal(113)=1600, coal_block(123)=16000, oak_log(100)=300,
# planks(101)=300, stick(102)=100, crafting_table(103)=300, chest(105)=300,
# lava_bucket(124)=20000.
#
# API:
#   furnace_create(rdi=recipeRegistry) -> rax Furnace* or 0
#   furnace_input/fuel/output(rdi) -> rax ItemStack* (embedded)
#   furnace_burn_time/burn_time_total/cook_time/cook_time_total(rdi) -> eax
#   furnace_current_recipe(rdi) -> eax index or -1
#   furnace_set_input(rdi, rsi=stack32) -> eax 1
#   furnace_set_fuel(rdi, rsi=stack32) -> eax 1
#   furnace_set_output(rdi, rsi=stack32) -> eax 1
#   furnace_clear(rdi)
#   furnace_fuel_value(edi=itemId) -> eax ticks
#   furnace_can_smelt(rdi) -> eax 0/1
#   furnace_tick(rdi) -> eax flags
#   furnace_run_ticks(rdi, esi=ticks) -> eax items smelted
#   furnace_insert_item(rdi=furnace, esi=itemId, edx=count, ecx=asFuel)
#       -> eax accepted count
#   furnace_extract_output(rdi, rsi=outStack32) -> eax moved count
#   furnace_output_has(rdi, esi=itemId, edx=minCount) -> eax 0/1
# ---------------------------------------------------------------------------

.equ FN_RECIPES, 0
.equ FN_INPUT, 8
.equ FN_FUEL, 40
.equ FN_OUTPUT, 72
.equ FN_BURNTIME, 104
.equ FN_BURNTOTAL, 108
.equ FN_COOKTIME, 112
.equ FN_COOKTOTAL, 116
.equ FN_RECIPE, 120
.equ FN_SIZE, 128
.equ FN_STACK_SIZE, 32

.equ IT_COUNT, 4
.equ IT_DAMAGE, 8
.equ FUEL_MAX_STACK, 64

.section .rodata
.align 4
fn_fuel_table:
    .long 113, 1600
    .long 123, 16000
    .long 100, 300
    .long 101, 300
    .long 102, 100
    .long 103, 300
    .long 105, 300
    .long 124, 20000
    .long 0, 0

.section .text

# ---------------------------------------------------------------
# furnace_create(rdi=recipeRegistry) -> rax Furnace* or 0
# ---------------------------------------------------------------
.global furnace_create
.type furnace_create, @function
furnace_create:
    push    rbx
    mov     rbx, rdi
    mov     edi, FN_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lfnc_fail
    push    rax
    mov     rdi, rax
    xor     esi, esi
    mov     edx, FN_SIZE
    call    rt_memset
    pop     rax
    mov     qword ptr [rax + FN_RECIPES], rbx
    mov     dword ptr [rax + FN_RECIPE], -1
    jmp     .Lfnc_ret
.Lfnc_fail:
    xor     eax, eax
.Lfnc_ret:
    pop     rbx
    ret

.global furnace_input
.type furnace_input, @function
furnace_input:
    lea     rax, [rdi + FN_INPUT]
    ret

.global furnace_fuel
.type furnace_fuel, @function
furnace_fuel:
    lea     rax, [rdi + FN_FUEL]
    ret

.global furnace_output
.type furnace_output, @function
furnace_output:
    lea     rax, [rdi + FN_OUTPUT]
    ret

.macro FN_U32_GET name, off
.global \name
.type \name, @function
\name:
    test    rdi, rdi
    jz      .L\name\()_z
    mov     eax, dword ptr [rdi + \off]
    ret
.L\name\()_z:
    xor     eax, eax
    ret
.endm

FN_U32_GET furnace_burn_time, FN_BURNTIME
FN_U32_GET furnace_burn_time_total, FN_BURNTOTAL
FN_U32_GET furnace_cook_time, FN_COOKTIME
FN_U32_GET furnace_cook_time_total, FN_COOKTOTAL
FN_U32_GET furnace_current_recipe, FN_RECIPE

# ---------------------------------------------------------------
# furnace_set_input/fuel/output(rdi=furnace, rsi=stack32) -> eax 1
# ---------------------------------------------------------------
.macro FN_SET_SLOT name, off
.global \name
.type \name, @function
\name:
    test    rdi, rdi
    jz      .L\name\()_fail
    test    rsi, rsi
    jz      .L\name\()_fail
    push    rbx
    lea     rbx, [rdi + \off]
    mov     rdi, rbx
    mov     edx, FN_STACK_SIZE
    call    rt_memcpy
    mov     eax, 1
    pop     rbx
    ret
.L\name\()_fail:
    xor     eax, eax
    ret
.endm

FN_SET_SLOT furnace_set_input, FN_INPUT
FN_SET_SLOT furnace_set_fuel, FN_FUEL
FN_SET_SLOT furnace_set_output, FN_OUTPUT

.global furnace_clear
.type furnace_clear, @function
furnace_clear:
    push    rbx
    mov     rbx, rdi
    test    rbx, rbx
    jz      .Lfncl_done
    lea     rdi, [rbx + FN_INPUT]
    xor     esi, esi
    mov     edx, FN_SIZE - FN_INPUT
    call    rt_memset
    mov     dword ptr [rbx + FN_RECIPE], -1
.Lfncl_done:
    pop     rbx
    ret

# ---------------------------------------------------------------
# furnace_fuel_value(edi=itemId) -> eax ticks
# ---------------------------------------------------------------
.global furnace_fuel_value
.type furnace_fuel_value, @function
furnace_fuel_value:
    lea     rcx, [rip + fn_fuel_table]
.Lfnfv_loop:
    mov     eax, dword ptr [rcx]
    test    eax, eax
    jz      .Lfnfv_zero
    cmp     eax, edi
    je      .Lfnfv_hit
    add     rcx, 8
    jmp     .Lfnfv_loop
.Lfnfv_hit:
    mov     eax, dword ptr [rcx + 4]
    ret
.Lfnfv_zero:
    xor     eax, eax
    ret

# ---------------------------------------------------------------
# furnace_can_smelt(rdi=furnace) -> eax 0/1
# ---------------------------------------------------------------
.global furnace_can_smelt
.type furnace_can_smelt, @function
furnace_can_smelt:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    test    rbx, rbx
    jz      .Lfncs_no
    mov     eax, dword ptr [rbx + FN_INPUT + 0]
    test    eax, eax
    jz      .Lfncs_no
    mov     ecx, dword ptr [rbx + FN_INPUT + IT_COUNT]
    test    ecx, ecx
    jz      .Lfncs_no
    mov     rdi, qword ptr [rbx + FN_RECIPES]
    test    rdi, rdi
    jz      .Lfncs_no
    mov     esi, eax
    call    recipe_find_smelting
    test    eax, eax
    js      .Lfncs_no
    mov     r12d, eax
    mov     rcx, qword ptr [rbx + FN_RECIPES]
    mov     rcx, qword ptr [rcx + 8]
    mov     rax, r12
    imul    rax, rax, 80
    add     rax, rcx
    mov     r13, rax
    mov     r8d, dword ptr [r13 + 16]   # result item
    mov     r9d, dword ptr [r13 + 20]   # result count
    test    r8d, r8d
    jz      .Lfncs_no
    test    r9d, r9d
    jz      .Lfncs_no
    mov     eax, dword ptr [rbx + FN_OUTPUT + 0]
    test    eax, eax
    jz      .Lfncs_yes
    cmp     eax, r8d
    jne     .Lfncs_no
    mov     eax, dword ptr [rbx + FN_OUTPUT + IT_COUNT]
    add     eax, r9d
    cmp     eax, FUEL_MAX_STACK
    ja      .Lfncs_no
.Lfncs_yes:
    mov     eax, 1
    jmp     .Lfncs_ret
.Lfncs_no:
    xor     eax, eax
.Lfncs_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# internal: fn_find_recipe(rdi=furnace) -> eax index or -1
# ---------------------------------------------------------------
.type fn_find_recipe, @function
fn_find_recipe:
    push    rbx
    mov     rbx, rdi
    mov     eax, dword ptr [rbx + FN_INPUT + 0]
    test    eax, eax
    jz      .Lffr_none
    mov     rdi, qword ptr [rbx + FN_RECIPES]
    test    rdi, rdi
    jz      .Lffr_none
    mov     esi, eax
    call    recipe_find_smelting
    pop     rbx
    ret
.Lffr_none:
    mov     eax, -1
    pop     rbx
    ret

# ---------------------------------------------------------------
# furnace_tick(rdi=furnace) -> eax flags
# ---------------------------------------------------------------
.global furnace_tick
.type furnace_tick, @function
furnace_tick:
    push    rbx
    push    r12
    push    r13
    push    r14
    sub     rsp, 16
    mov     rbx, rdi
    test    rbx, rbx
    jz      .Lfnt_zero
    xor     r12d, r12d            # flags
    # burn remaining ticks down
    mov     eax, dword ptr [rbx + FN_BURNTIME]
    test    eax, eax
    jz      .Lfnt_no_dec
    dec     eax
    mov     dword ptr [rbx + FN_BURNTIME], eax
.Lfnt_no_dec:
    mov     rdi, rbx
    call    furnace_can_smelt
    test    eax, eax
    jnz     .Lfnt_can
    mov     dword ptr [rbx + FN_COOKTIME], 0
    cmp     dword ptr [rbx + FN_BURNTIME], 0
    je      .Lfnt_ret_flags
    or      r12d, 1
    jmp     .Lfnt_ret_flags
.Lfnt_can:
    # refuel if not burning
    cmp     dword ptr [rbx + FN_BURNTIME], 0
    jne     .Lfnt_lit
    mov     eax, dword ptr [rbx + FN_FUEL + 0]
    test    eax, eax
    jz      .Lfnt_no_fuel
    mov     ecx, dword ptr [rbx + FN_FUEL + IT_COUNT]
    test    ecx, ecx
    jz      .Lfnt_no_fuel
    mov     edi, eax
    call    furnace_fuel_value
    test    eax, eax
    jz      .Lfnt_no_fuel
    mov     r13d, eax
    # consume one fuel item
    dec     dword ptr [rbx + FN_FUEL + IT_COUNT]
    jnz     .Lfnt_fuel_left
    lea     rdi, [rbx + FN_FUEL]
    xor     esi, esi
    mov     edx, FN_STACK_SIZE
    call    rt_memset
.Lfnt_fuel_left:
    mov     dword ptr [rbx + FN_BURNTIME], r13d
    mov     dword ptr [rbx + FN_BURNTOTAL], r13d
    or      r12d, 2
.Lfnt_lit:
    or      r12d, 1
    mov     rdi, rbx
    call    fn_find_recipe
    test    eax, eax
    js      .Lfnt_no_fuel
    mov     r13d, eax
    mov     dword ptr [rbx + FN_RECIPE], r13d
    mov     rcx, qword ptr [rbx + FN_RECIPES]
    mov     rcx, qword ptr [rcx + 8]
    mov     rax, r13
    imul    rax, rax, 80
    add     rax, rcx
    mov     r14, rax               # Recipe*
    mov     eax, dword ptr [r14 + 24]   # cook time
    test    eax, eax
    jnz     .Lfnt_have_cook
    mov     eax, 200
.Lfnt_have_cook:
    mov     dword ptr [rbx + FN_COOKTOTAL], eax
    mov     ecx, dword ptr [rbx + FN_COOKTIME]
    inc     ecx
    mov     dword ptr [rbx + FN_COOKTIME], ecx
    cmp     ecx, eax
    jb      .Lfnt_ret_flags
    # finish smelt
    mov     r8d, dword ptr [r14 + 16]   # result item
    mov     r9d, dword ptr [r14 + 20]   # result count
    mov     eax, dword ptr [rbx + FN_OUTPUT + 0]
    test    eax, eax
    jnz     .Lfnt_add_out
    mov     dword ptr [rbx + FN_OUTPUT + 0], r8d
    mov     dword ptr [rbx + FN_OUTPUT + IT_COUNT], r9d
    mov     dword ptr [rbx + FN_OUTPUT + IT_DAMAGE], 0
    jmp     .Lfnt_consume_in
.Lfnt_add_out:
    add     dword ptr [rbx + FN_OUTPUT + IT_COUNT], r9d
.Lfnt_consume_in:
    dec     dword ptr [rbx + FN_INPUT + IT_COUNT]
    jnz     .Lfnt_in_left
    lea     rdi, [rbx + FN_INPUT]
    xor     esi, esi
    mov     edx, FN_STACK_SIZE
    call    rt_memset
.Lfnt_in_left:
    mov     dword ptr [rbx + FN_COOKTIME], 0
    mov     dword ptr [rbx + FN_RECIPE], -1
    or      r12d, 4
    jmp     .Lfnt_ret_flags
.Lfnt_no_fuel:
    mov     dword ptr [rbx + FN_COOKTIME], 0
.Lfnt_ret_flags:
    mov     eax, r12d
    jmp     .Lfnt_ret
.Lfnt_zero:
    xor     eax, eax
.Lfnt_ret:
    add     rsp, 16
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# furnace_run_ticks(rdi=furnace, esi=ticks) -> eax items smelted
# ---------------------------------------------------------------
.global furnace_run_ticks
.type furnace_run_ticks, @function
furnace_run_ticks:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12d, esi
    xor     r13d, r13d
    test    rbx, rbx
    jz      .Lfnrt_done
.Lfnrt_loop:
    test    r12d, r12d
    jle     .Lfnrt_done
    mov     rdi, rbx
    call    furnace_tick
    test    eax, 4
    jz      .Lfnrt_next
    inc     r13d
.Lfnrt_next:
    dec     r12d
    jmp     .Lfnrt_loop
.Lfnrt_done:
    mov     eax, r13d
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# furnace_insert_item(rdi=furnace, esi=itemId, edx=count, ecx=asFuel)
#   -> eax accepted count
# ---------------------------------------------------------------
.global furnace_insert_item
.type furnace_insert_item, @function
furnace_insert_item:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 40
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     dword ptr [rsp+32], ecx
    test    rbx, rbx
    jz      .Lfnii_zero
    test    r12d, r12d
    jz      .Lfnii_zero
    test    r13d, r13d
    jle     .Lfnii_zero
    # build local stack
    mov     rdi, rsp
    mov     esi, r12d
    mov     edx, r13d
    xor     ecx, ecx
    call    item_stack_init
    mov     eax, dword ptr [rsp+32]
    test    eax, eax
    jnz     .Lfnii_slot_fuel
    lea     r12, [rbx + FN_INPUT]
    jmp     .Lfnii_slot
.Lfnii_slot_fuel:
    lea     r12, [rbx + FN_FUEL]
.Lfnii_slot:
    mov     eax, dword ptr [r12 + 0]
    test    eax, eax
    jz      .Lfnii_empty
    cmp     eax, dword ptr [rsp + 0]
    jne     .Lfnii_zero
    mov     eax, dword ptr [r12 + IT_COUNT]
    mov     ecx, FUEL_MAX_STACK
    sub     ecx, eax
    jle     .Lfnii_zero
    cmp     ecx, dword ptr [rsp + IT_COUNT]
    jle     .Lfnii_have_room
    mov     ecx, dword ptr [rsp + IT_COUNT]
.Lfnii_have_room:
    mov     r13d, ecx
    add     dword ptr [r12 + IT_COUNT], ecx
    mov     eax, r13d
    jmp     .Lfnii_ret
.Lfnii_empty:
    mov     eax, dword ptr [rsp + IT_COUNT]
    cmp     eax, FUEL_MAX_STACK
    jle     .Lfnii_put
    mov     eax, FUEL_MAX_STACK
.Lfnii_put:
    mov     r13d, eax
    mov     rdi, r12
    mov     rsi, rsp
    mov     edx, FN_STACK_SIZE
    call    rt_memcpy
    mov     dword ptr [r12 + IT_COUNT], r13d
    mov     eax, r13d
    jmp     .Lfnii_ret
.Lfnii_zero:
    xor     eax, eax
.Lfnii_ret:
    add     rsp, 40
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# furnace_extract_output(rdi=furnace, rsi=outStack32) -> eax moved
# ---------------------------------------------------------------
.global furnace_extract_output
.type furnace_extract_output, @function
furnace_extract_output:
    push    rbx
    push    r12
    mov     rbx, rdi
    mov     r12, rsi
    test    rbx, rbx
    jz      .Lfneo_zero
    test    r12, r12
    jz      .Lfneo_zero
    mov     eax, dword ptr [rbx + FN_OUTPUT]
    test    eax, eax
    jz      .Lfneo_zero
    mov     rdi, r12
    lea     rsi, [rbx + FN_OUTPUT]
    mov     edx, FN_STACK_SIZE
    call    rt_memcpy
    mov     eax, dword ptr [rbx + FN_OUTPUT + IT_COUNT]
    push    rax
    lea     rdi, [rbx + FN_OUTPUT]
    xor     esi, esi
    mov     edx, FN_STACK_SIZE
    call    rt_memset
    pop     rax
    jmp     .Lfneo_ret
.Lfneo_zero:
    xor     eax, eax
.Lfneo_ret:
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# furnace_output_has(rdi=furnace, esi=itemId, edx=minCount) -> eax 0/1
# ---------------------------------------------------------------
.global furnace_output_has
.type furnace_output_has, @function
furnace_output_has:
    test    rdi, rdi
    jz      .Lfnoh_no
    test    esi, esi
    jz      .Lfnoh_no
    test    edx, edx
    jle     .Lfnoh_no
    cmp     dword ptr [rdi + FN_OUTPUT], esi
    jne     .Lfnoh_no
    cmp     dword ptr [rdi + FN_OUTPUT + IT_COUNT], edx
    jl      .Lfnoh_no
    mov     eax, 1
    ret
.Lfnoh_no:
    xor     eax, eax
    ret

.section .note.GNU-stack,"",@progbits
