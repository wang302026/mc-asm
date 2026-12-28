.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 10 - Item registry + ItemStack value type
#
# ItemType (64 bytes):
#   +0 dword id            +4 dword maxStackSize
#   +8 qword name cstr
#   +16 dword maxDamage    +20 dword rarity
#   +24 dword maxUseDuration +28 dword fireResistant
#   +32 dword foodNutrition +36 float foodSaturation
#   +40 dword flags        +44 dword reserved
#   +48 qword reserved2    +56 qword reserved3
#
# ItemRegistry (24 bytes): +0 count, +4 cap, +8 entries ptr (ItemType* array)
# ItemStack (32 bytes): +0 itemId dword, +4 count dword, +8 damage dword,
#   +12 dword reserved, +16 qword extra, +24 qword reserved2
#
# API:
#   item_type_create(rdi=id, rsi=name, edx=maxStack, ecx=maxDamage,
#                    r8d=rarity, r9d=flags) -> rax
#   item_type_id/max_stack/max_damage/rarity/flags(rdi) -> eax
#   item_type_fire_resistant/food_nutrition(rdi) -> eax
#   item_type_name(rdi) -> rax
#   item_type_food_saturation(rdi) -> xmm0 double
#   item_type_set_food(rdi, esi=nutrition, xmm0=saturation) -> eax
#   item_type_set_max_use(rdi, esi=duration) -> eax
#   item_registry_create() -> rax
#   item_register(rdi=reg, rsi=type) -> eax index / -1
#   item_registry_count(rdi) -> eax
#   item_registry_at(rdi, esi=index) -> rax
#   item_find_by_id(rdi=reg, esi=id) -> eax index / -1
#   item_find_by_name(rdi=reg, rsi=name) -> eax index / -1
#   item_registry_get_by_id(rdi=reg, esi=id) -> rax ItemType* or 0
#   item_stack_init(rdi=stack, esi=itemId, edx=count, ecx=damage) -> rax stack
#   item_stack_create(esi=itemId, edx=count, ecx=damage) -> rax ItemStack*
#   item_stack_get_item(rdi) -> eax
#   item_stack_get_count(rdi) -> eax
#   item_stack_get_damage(rdi) -> eax
#   item_stack_set_count(rdi, esi) -> eax
#   item_stack_set_damage(rdi, esi) -> eax
#   item_stack_is_empty(rdi) -> eax
#   item_stack_clear(rdi)
#   item_stack_copy(rdi=dst, rsi=src) -> rax dst
#   item_stack_max_stack(rdi=stack, rsi=reg) -> eax (0 if item missing)
#   item_stack_max_damage(rdi=stack, rsi=reg) -> eax
#   item_stack_is_stackable(rdi=stack, rsi=reg) -> eax 0/1
#   item_stack_is_damaged(rdi=stack, rsi=reg) -> eax 0/1
#   item_stack_is_valid(rdi=stack, rsi=reg) -> eax 0/1
#   item_stack_grow(rdi=stack, esi=amount, rdx=reg) -> eax actually added
#   item_stack_shrink(rdi=stack, esi=amount) -> eax actually removed
#   item_stack_split(rdi=stack, esi=amount, rdx=outStack) -> eax moved
#   item_stack_matches(rdi=a, rsi=b) -> eax 0/1 (id + damage)
#   item_stack_can_merge(rdi=a, rsi=b, rdx=reg) -> eax 0/1
#   item_stack_merge(rdi=a, rsi=b, rdx=reg) -> eax moved b->a
#   item_stack_hurt(rdi=stack, esi=amount, rdx=reg) -> eax broke 0/1
# ---------------------------------------------------------------------------

.equ IT_ID, 0
.equ IT_MAXSTACK, 4
.equ IT_NAME, 8
.equ IT_MAXDAMAGE, 16
.equ IT_RARITY, 20
.equ IT_MAXUSE, 24
.equ IT_FIRERES, 28
.equ IT_FOOD, 32
.equ IT_SAT, 36
.equ IT_FLAGS, 40
.equ IT_RESERVED, 44
.equ IT_RESERVED2, 48
.equ IT_RESERVED3, 56
.equ IT_SIZE, 64

.equ IR_COUNT, 0
.equ IR_CAP, 4
.equ IR_ENTRIES, 8
.equ IR_SIZE, 24
.equ IR_INIT_CAP, 8

.equ IS_ITEM, 0
.equ IS_COUNT, 4
.equ IS_DAMAGE, 8
.equ IS_RESERVED, 12
.equ IS_EXTRA, 16
.equ IS_RESERVED2, 24
.equ IS_SIZE, 32

.section .rodata
.align 8
item_zero: .double 0.0

.section .text

.global item_type_create
.type item_type_create, @function
item_type_create:
    # rdi=id, rsi=name, edx=maxStack, ecx=maxDamage, r8d=rarity, r9d=flags
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24
    mov     dword ptr [rsp], edi
    mov     r12, rsi
    mov     dword ptr [rsp + 4], edx
    mov     dword ptr [rsp + 8], ecx
    mov     dword ptr [rsp + 12], r8d
    mov     dword ptr [rsp + 16], r9d
    mov     edi, IT_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Litc_fail
    mov     rbx, rax
    mov     rdi, rax
    xor     esi, esi
    mov     edx, IT_SIZE
    call    rt_memset
    mov     eax, dword ptr [rsp]
    mov     dword ptr [rbx + IT_ID], eax
    mov     qword ptr [rbx + IT_NAME], r12
    mov     eax, dword ptr [rsp + 4]
    mov     dword ptr [rbx + IT_MAXSTACK], eax
    mov     eax, dword ptr [rsp + 8]
    mov     dword ptr [rbx + IT_MAXDAMAGE], eax
    mov     eax, dword ptr [rsp + 12]
    mov     dword ptr [rbx + IT_RARITY], eax
    mov     eax, dword ptr [rsp + 16]
    mov     dword ptr [rbx + IT_FLAGS], eax
    mov     rax, rbx
    jmp     .Litc_ret
.Litc_fail:
    xor     eax, eax
.Litc_ret:
    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.macro IT_GET32 name, off
.global \name
.type \name, @function
\name:
    xor     eax, eax
    test    rdi, rdi
    jz      .Litg_end_\@
    mov     eax, dword ptr [rdi + \off]
.Litg_end_\@:
    ret
.endm

IT_GET32 item_type_id, IT_ID
IT_GET32 item_type_max_stack, IT_MAXSTACK
IT_GET32 item_type_max_damage, IT_MAXDAMAGE
IT_GET32 item_type_rarity, IT_RARITY
IT_GET32 item_type_flags, IT_FLAGS
IT_GET32 item_type_fire_resistant, IT_FIRERES
IT_GET32 item_type_food_nutrition, IT_FOOD

.global item_type_name
.type item_type_name, @function
item_type_name:
    xor     eax, eax
    test    rdi, rdi
    jz      .Litn_ret
    mov     rax, qword ptr [rdi + IT_NAME]
.Litn_ret:
    ret

.global item_type_food_saturation
.type item_type_food_saturation, @function
item_type_food_saturation:
    pxor    xmm0, xmm0
    test    rdi, rdi
    jz      .Lits_ret
    movss   xmm0, dword ptr [rdi + IT_SAT]
    cvtss2sd xmm0, xmm0
.Lits_ret:
    ret

.global item_type_set_food
.type item_type_set_food, @function
item_type_set_food:
    test    rdi, rdi
    jz      .Litsf_fail
    mov     dword ptr [rdi + IT_FOOD], esi
    cvtsd2ss xmm1, xmm0
    movss   dword ptr [rdi + IT_SAT], xmm1
    mov     eax, 1
    ret
.Litsf_fail:
    xor     eax, eax
    ret

.global item_type_set_max_use
.type item_type_set_max_use, @function
item_type_set_max_use:
    test    rdi, rdi
    jz      .Litum_fail
    mov     dword ptr [rdi + IT_MAXUSE], esi
    mov     eax, 1
    ret
.Litum_fail:
    xor     eax, eax
    ret

# ---------- ItemRegistry ----------
.global item_registry_create
.type item_registry_create, @function
item_registry_create:
    push    rbx
    mov     edi, IR_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lirc_fail
    mov     rbx, rax
    mov     rdi, rax
    xor     esi, esi
    mov     edx, IR_SIZE
    call    rt_memset
    mov     dword ptr [rbx + IR_CAP], IR_INIT_CAP
    mov     edi, IR_INIT_CAP * 8
    call    rt_alloc
    test    rax, rax
    jz      .Lirc_fail
    mov     qword ptr [rbx + IR_ENTRIES], rax
    mov     rax, rbx
    pop     rbx
    ret
.Lirc_fail:
    xor     eax, eax
    pop     rbx
    ret

.global item_registry_count
.type item_registry_count, @function
item_registry_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lircc_ret
    mov     eax, dword ptr [rdi + IR_COUNT]
.Lircc_ret:
    ret

.global item_registry_at
.type item_registry_at, @function
item_registry_at:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lirca_ret
    test    esi, esi
    js      .Lirca_ret
    cmp     esi, dword ptr [rdi + IR_COUNT]
    jae     .Lirca_ret
    mov     rax, qword ptr [rdi + IR_ENTRIES]
    mov     rax, qword ptr [rax + rsi*8]
.Lirca_ret:
    ret

.global item_find_by_id
.type item_find_by_id, @function
item_find_by_id:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lifbi_ret
    mov     r8, qword ptr [rdi + IR_ENTRIES]
    mov     ecx, dword ptr [rdi + IR_COUNT]
    xor     r9d, r9d
.Lifbi_loop:
    cmp     r9d, ecx
    jae     .Lifbi_none
    mov     rax, qword ptr [r8 + r9*8]
    test    rax, rax
    jz      .Lifbi_next
    cmp     dword ptr [rax + IT_ID], esi
    je      .Lifbi_found
.Lifbi_next:
    inc     r9d
    jmp     .Lifbi_loop
.Lifbi_found:
    mov     eax, r9d
    jmp     .Lifbi_ret
.Lifbi_none:
    mov     eax, -1
.Lifbi_ret:
    ret

.global item_registry_get_by_id
.type item_registry_get_by_id, @function
item_registry_get_by_id:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lirgb_ret
    push    rbx
    mov     rbx, rdi
    call    item_find_by_id
    test    eax, eax
    js      .Lirgb_none
    mov     edx, eax
    mov     rcx, qword ptr [rbx + IR_ENTRIES]
    mov     rax, qword ptr [rcx + rdx*8]
    jmp     .Lirgb_pop
.Lirgb_none:
    xor     eax, eax
.Lirgb_pop:
    pop     rbx
.Lirgb_ret:
    ret

.global item_find_by_name
.type item_find_by_name, @function
item_find_by_name:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lifbn_ret
    test    rsi, rsi
    jz      .Lifbn_ret
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12, rsi
    xor     r13d, r13d
.Lifbn_loop:
    cmp     r13d, dword ptr [rbx + IR_COUNT]
    jae     .Lifbn_notfound
    mov     rax, qword ptr [rbx + IR_ENTRIES]
    mov     r14, qword ptr [rax + r13*8]
    test    r14, r14
    jz      .Lifbn_next
    mov     rdi, qword ptr [r14 + IT_NAME]
    test    rdi, rdi
    jz      .Lifbn_next
    mov     rsi, r12
    call    rt_strcmp
    test    eax, eax
    jz      .Lifbn_found
.Lifbn_next:
    inc     r13d
    jmp     .Lifbn_loop
.Lifbn_found:
    mov     eax, r13d
    jmp     .Lifbn_pop
.Lifbn_notfound:
    mov     eax, -1
.Lifbn_pop:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
.Lifbn_ret:
    ret

.global item_register
.type item_register, @function
item_register:
    push    rbx
    push    r12
    push    r13
    push    r14
    test    rdi, rdi
    jz      .Lir_fail
    test    rsi, rsi
    jz      .Lir_fail
    mov     rbx, rdi
    mov     r12, rsi
    mov     esi, dword ptr [r12 + IT_ID]
    call    item_find_by_id
    test    eax, eax
    js      .Lir_new
    mov     ecx, eax
    mov     rax, qword ptr [rbx + IR_ENTRIES]
    mov     qword ptr [rax + rcx*8], r12
    mov     eax, ecx
    jmp     .Lir_ret
.Lir_new:
    mov     eax, dword ptr [rbx + IR_COUNT]
    cmp     eax, dword ptr [rbx + IR_CAP]
    jb      .Lir_append
    mov     r13d, dword ptr [rbx + IR_CAP]
    shl     r13d, 1
    mov     edi, r13d
    shl     rdi, 3
    call    rt_alloc
    test    rax, rax
    jz      .Lir_fail
    mov     rdi, rax
    mov     rsi, qword ptr [rbx + IR_ENTRIES]
    mov     edx, dword ptr [rbx + IR_COUNT]
    shl     rdx, 3
    mov     r14, rax
    call    rt_memcpy
    mov     qword ptr [rbx + IR_ENTRIES], r14
    mov     dword ptr [rbx + IR_CAP], r13d
.Lir_append:
    mov     eax, dword ptr [rbx + IR_COUNT]
    mov     rcx, qword ptr [rbx + IR_ENTRIES]
    mov     qword ptr [rcx + rax*8], r12
    mov     r13d, eax
    inc     eax
    mov     dword ptr [rbx + IR_COUNT], eax
    mov     eax, r13d
    jmp     .Lir_ret
.Lir_fail:
    mov     eax, -1
.Lir_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------- ItemStack ----------
.global item_stack_init
.type item_stack_init, @function
item_stack_init:
    test    rdi, rdi
    jz      .Lisi_fail
    mov     dword ptr [rdi + IS_ITEM], esi
    mov     dword ptr [rdi + IS_COUNT], edx
    mov     dword ptr [rdi + IS_DAMAGE], ecx
    mov     dword ptr [rdi + IS_RESERVED], 0
    mov     qword ptr [rdi + IS_EXTRA], 0
    mov     qword ptr [rdi + IS_RESERVED2], 0
    mov     rax, rdi
    ret
.Lisi_fail:
    xor     eax, eax
    ret

.global item_stack_create
.type item_stack_create, @function
item_stack_create:
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     r12d, esi
    mov     r13d, edx
    mov     r14d, ecx
    mov     edi, IS_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lisc_fail
    mov     rbx, rax
    mov     rdi, rax
    mov     esi, r12d
    mov     edx, r13d
    mov     ecx, r14d
    call    item_stack_init
    mov     rax, rbx
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lisc_fail:
    xor     eax, eax
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.macro IS_GET32 name, off
.global \name
.type \name, @function
\name:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lisg_end_\@
    mov     eax, dword ptr [rdi + \off]
.Lisg_end_\@:
    ret
.endm

IS_GET32 item_stack_get_item, IS_ITEM
IS_GET32 item_stack_get_count, IS_COUNT
IS_GET32 item_stack_get_damage, IS_DAMAGE

.global item_stack_set_count
.type item_stack_set_count, @function
item_stack_set_count:
    test    rdi, rdi
    jz      .Lissc_fail
    test    esi, esi
    js      .Lissc_fail
    mov     dword ptr [rdi + IS_COUNT], esi
    mov     eax, 1
    ret
.Lissc_fail:
    xor     eax, eax
    ret

.global item_stack_set_damage
.type item_stack_set_damage, @function
item_stack_set_damage:
    test    rdi, rdi
    jz      .Lissd_fail
    test    esi, esi
    js      .Lissd_fail
    mov     dword ptr [rdi + IS_DAMAGE], esi
    mov     eax, 1
    ret
.Lissd_fail:
    xor     eax, eax
    ret

.global item_stack_is_empty
.type item_stack_is_empty, @function
item_stack_is_empty:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lisie_ret
    mov     ecx, dword ptr [rdi + IS_COUNT]
    test    ecx, ecx
    jle     .Lisie_yes
    cmp     dword ptr [rdi + IS_ITEM], 0
    jne     .Lisie_ret
.Lisie_yes:
    mov     eax, 1
.Lisie_ret:
    ret

.global item_stack_clear
.type item_stack_clear, @function
item_stack_clear:
    test    rdi, rdi
    jz      .Liscl_ret
    mov     dword ptr [rdi + IS_ITEM], 0
    mov     dword ptr [rdi + IS_COUNT], 0
    mov     dword ptr [rdi + IS_DAMAGE], 0
    mov     qword ptr [rdi + IS_EXTRA], 0
.Liscl_ret:
    ret

.global item_stack_copy
.type item_stack_copy, @function
item_stack_copy:
    test    rdi, rdi
    jz      .Liscp_fail
    test    rsi, rsi
    jz      .Liscp_fail
    mov     rax, qword ptr [rsi + 0]
    mov     qword ptr [rdi + 0], rax
    mov     rax, qword ptr [rsi + 8]
    mov     qword ptr [rdi + 8], rax
    mov     rax, qword ptr [rsi + 16]
    mov     qword ptr [rdi + 16], rax
    mov     rax, qword ptr [rsi + 24]
    mov     qword ptr [rdi + 24], rax
    mov     rax, rdi
    ret
.Liscp_fail:
    xor     eax, eax
    ret

.global item_stack_max_stack
.type item_stack_max_stack, @function
item_stack_max_stack:
    # rdi=stack, rsi=reg
    test    rdi, rdi
    jz      .Lisms_zero
    test    rsi, rsi
    jz      .Lisms_zero
    push    rbx
    mov     rbx, rdi
    mov     rdi, rsi
    mov     esi, dword ptr [rbx + IS_ITEM]
    call    item_registry_get_by_id
    test    rax, rax
    jz      .Lisms_pop_zero
    mov     eax, dword ptr [rax + IT_MAXSTACK]
    pop     rbx
    ret
.Lisms_pop_zero:
    pop     rbx
.Lisms_zero:
    xor     eax, eax
    ret

.global item_stack_max_damage
.type item_stack_max_damage, @function
item_stack_max_damage:
    test    rdi, rdi
    jz      .Lismd_zero
    test    rsi, rsi
    jz      .Lismd_zero
    push    rbx
    mov     rbx, rdi
    mov     rdi, rsi
    mov     esi, dword ptr [rbx + IS_ITEM]
    call    item_registry_get_by_id
    test    rax, rax
    jz      .Lismd_pop_zero
    mov     eax, dword ptr [rax + IT_MAXDAMAGE]
    pop     rbx
    ret
.Lismd_pop_zero:
    pop     rbx
.Lismd_zero:
    xor     eax, eax
    ret

.global item_stack_is_stackable
.type item_stack_is_stackable, @function
item_stack_is_stackable:
    sub     rsp, 8
    call    item_stack_max_stack
    cmp     eax, 1
    seta    al
    movzx   eax, al
    add     rsp, 8
    ret

.global item_stack_is_damaged
.type item_stack_is_damaged, @function
item_stack_is_damaged:
    test    rdi, rdi
    jz      .Lisd_no
    push    rbx
    mov     rbx, rdi
    call    item_stack_max_damage
    test    eax, eax
    jz      .Lisd_pop_no
    cmp     dword ptr [rbx + IS_DAMAGE], 0
    seta    al
    movzx   eax, al
    pop     rbx
    ret
.Lisd_pop_no:
    pop     rbx
.Lisd_no:
    xor     eax, eax
    ret

.global item_stack_is_valid
.type item_stack_is_valid, @function
item_stack_is_valid:
    # rdi=stack, rsi=reg -> count>0 and item exists and damage<=maxDamage
    test    rdi, rdi
    jz      .Lisv_no
    test    rsi, rsi
    jz      .Lisv_no
    cmp     dword ptr [rdi + IS_COUNT], 0
    jle     .Lisv_no
    push    rbx
    push    r12
    sub     rsp, 8
    mov     rbx, rdi
    mov     r12, rsi
    mov     esi, dword ptr [rbx + IS_ITEM]
    mov     rdi, r12
    call    item_registry_get_by_id
    test    rax, rax
    jz      .Lisv_pop_no
    mov     ecx, dword ptr [rax + IT_MAXDAMAGE]
    cmp     dword ptr [rbx + IS_DAMAGE], ecx
    jg      .Lisv_pop_no
    mov     ecx, dword ptr [rax + IT_MAXSTACK]
    test    ecx, ecx
    jz      .Lisv_pop_no
    cmp     dword ptr [rbx + IS_COUNT], ecx
    jg      .Lisv_pop_no
    mov     eax, 1
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.Lisv_pop_no:
    add     rsp, 8
    pop     r12
    pop     rbx
.Lisv_no:
    xor     eax, eax
    ret

.global item_stack_grow
.type item_stack_grow, @function
item_stack_grow:
    # rdi=stack, esi=amount, rdx=reg -> eax actually added
    test    rdi, rdi
    jz      .Lisg_fail
    test    esi, esi
    jle     .Lisg_fail
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13, rdx
    mov     rsi, r13
    call    item_stack_max_stack
    mov     r14d, eax               # max
    test    r14d, r14d
    jz      .Lisg_zero
    mov     eax, dword ptr [rbx + IS_COUNT]
    mov     ecx, r14d
    sub     ecx, eax
    jle     .Lisg_zero
    cmp     r12d, ecx
    jle     .Lisg_add
    mov     r12d, ecx
.Lisg_add:
    add     dword ptr [rbx + IS_COUNT], r12d
    mov     eax, r12d
    jmp     .Lisg_ret
.Lisg_zero:
    xor     eax, eax
.Lisg_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lisg_fail:
    xor     eax, eax
    ret

.global item_stack_shrink
.type item_stack_shrink, @function
item_stack_shrink:
    test    rdi, rdi
    jz      .Lissh_fail
    test    esi, esi
    jle     .Lissh_fail
    mov     eax, dword ptr [rdi + IS_COUNT]
    test    eax, eax
    jle     .Lissh_fail
    cmp     esi, eax
    jle     .Lissh_do
    mov     esi, eax
.Lissh_do:
    sub     eax, esi
    mov     dword ptr [rdi + IS_COUNT], eax
    test    eax, eax
    jnz     .Lissh_ret
    mov     dword ptr [rdi + IS_ITEM], 0
    mov     dword ptr [rdi + IS_DAMAGE], 0
    mov     qword ptr [rdi + IS_EXTRA], 0
.Lissh_ret:
    mov     eax, esi
    ret
.Lissh_fail:
    xor     eax, eax
    ret

.global item_stack_split
.type item_stack_split, @function
item_stack_split:
    # rdi=stack, esi=amount, rdx=outStack -> eax moved
    test    rdi, rdi
    jz      .Lissp_fail
    test    rdx, rdx
    jz      .Lissp_fail
    test    esi, esi
    jle     .Lissp_fail
    mov     eax, dword ptr [rdi + IS_COUNT]
    cmp     esi, eax
    jle     .Lissp_ok
    mov     esi, eax
.Lissp_ok:
    test    esi, esi
    jle     .Lissp_fail
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13, rdx
    mov     rdi, r13
    mov     esi, dword ptr [rbx + IS_ITEM]
    mov     edx, r12d
    mov     ecx, dword ptr [rbx + IS_DAMAGE]
    call    item_stack_init
    mov     rax, qword ptr [rbx + IS_EXTRA]
    mov     qword ptr [r13 + IS_EXTRA], rax
    sub     dword ptr [rbx + IS_COUNT], r12d
    mov     eax, dword ptr [rbx + IS_COUNT]
    test    eax, eax
    jnz     .Lissp_moved
    mov     dword ptr [rbx + IS_ITEM], 0
    mov     dword ptr [rbx + IS_DAMAGE], 0
    mov     qword ptr [rbx + IS_EXTRA], 0
.Lissp_moved:
    mov     eax, r12d
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lissp_fail:
    xor     eax, eax
    ret

.global item_stack_matches
.type item_stack_matches, @function
item_stack_matches:
    test    rdi, rdi
    jz      .Lism_no
    test    rsi, rsi
    jz      .Lism_no
    mov     eax, dword ptr [rdi + IS_ITEM]
    cmp     eax, dword ptr [rsi + IS_ITEM]
    jne     .Lism_no
    mov     eax, dword ptr [rdi + IS_DAMAGE]
    cmp     eax, dword ptr [rsi + IS_DAMAGE]
    jne     .Lism_no
    mov     eax, 1
    ret
.Lism_no:
    xor     eax, eax
    ret

.global item_stack_can_merge
.type item_stack_can_merge, @function
item_stack_can_merge:
    # rdi=a, rsi=b, rdx=reg
    push    rbx
    push    r12
    push    r13
    push    r14
    test    rdi, rdi
    jz      .Liscm_no
    test    rsi, rsi
    jz      .Liscm_no
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rdx
    call    item_stack_matches
    test    eax, eax
    jz      .Liscm_no
    mov     rdi, rbx
    mov     rsi, r13
    call    item_stack_is_stackable
    test    eax, eax
    jz      .Liscm_no
    mov     rdi, rbx
    mov     rsi, r13
    call    item_stack_max_stack
    mov     r14d, eax
    mov     eax, dword ptr [rbx + IS_COUNT]
    add     eax, dword ptr [r12 + IS_COUNT]
    cmp     eax, r14d
    jg      .Liscm_no
    mov     eax, 1
    jmp     .Liscm_ret
.Liscm_no:
    xor     eax, eax
.Liscm_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global item_stack_merge
.type item_stack_merge, @function
item_stack_merge:
    # rdi=a, rsi=b, rdx=reg -> eax moved amount
    push    rbx
    push    r12
    push    r13
    push    r14
    test    rdi, rdi
    jz      .Lismg_zero
    test    rsi, rsi
    jz      .Lismg_zero
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rdx
    call    item_stack_matches
    test    eax, eax
    jz      .Lismg_zero
    mov     rdi, rbx
    mov     rsi, r13
    call    item_stack_max_stack
    mov     r14d, eax
    test    r14d, r14d
    jz      .Lismg_zero
    mov     eax, dword ptr [rbx + IS_COUNT]
    mov     ecx, r14d
    sub     ecx, eax
    jle     .Lismg_zero
    mov     edx, dword ptr [r12 + IS_COUNT]
    cmp     edx, ecx
    jle     .Lismg_do
    mov     edx, ecx
.Lismg_do:
    test    edx, edx
    jle     .Lismg_zero
    add     dword ptr [rbx + IS_COUNT], edx
    sub     dword ptr [r12 + IS_COUNT], edx
    mov     eax, edx
    mov     ecx, dword ptr [r12 + IS_COUNT]
    test    ecx, ecx
    jnz     .Lismg_ret
    mov     dword ptr [r12 + IS_ITEM], 0
    mov     dword ptr [r12 + IS_DAMAGE], 0
    mov     qword ptr [r12 + IS_EXTRA], 0
    jmp     .Lismg_ret
.Lismg_zero:
    xor     eax, eax
.Lismg_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global item_stack_hurt
.type item_stack_hurt, @function
item_stack_hurt:
    # rdi=stack, esi=amount, rdx=reg -> eax 1 if broke
    test    rdi, rdi
    jz      .Lish_no
    test    esi, esi
    jle     .Lish_no
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13, rdx
    mov     rsi, r13
    call    item_stack_max_damage
    test    eax, eax
    jz      .Lish_pop_no
    mov     r14d, eax
    mov     eax, dword ptr [rbx + IS_DAMAGE]
    add     eax, r12d
    cmp     eax, r14d
    jge     .Lish_break
    mov     dword ptr [rbx + IS_DAMAGE], eax
    xor     eax, eax
    jmp     .Lish_ret
.Lish_break:
    mov     dword ptr [rbx + IS_DAMAGE], r14d
    mov     dword ptr [rbx + IS_COUNT], 0
    mov     dword ptr [rbx + IS_ITEM], 0
    mov     qword ptr [rbx + IS_EXTRA], 0
    mov     eax, 1
    jmp     .Lish_ret
.Lish_pop_no:
    xor     eax, eax
.Lish_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lish_no:
    xor     eax, eax
    ret

.section .note.GNU-stack,"",@progbits
