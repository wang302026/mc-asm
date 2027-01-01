.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 10 - BlockBehaviour properties table
#
# BlockProps / BlockSpec (64 bytes, plain data):
#   +0  dword stateId          +4  dword flags
#   +8  float hardness         +12 float blastResistance
#   +16 dword lightEmission    +20 dword lightOpacity
#   +24 dword pushReaction     +28 dword instrument
#   +32 dword mapColor         +36 dword soundType
#   +40 qword collisionShape   +48 qword outlineShape
#   +56 qword reserved
#
# Flag bits:
#   0x001 solid        0x002 opaque        0x004 fullCube
#   0x008 liquid       0x010 air           0x020 gravity
#   0x040 randomTick   0x080 blockEntity
#
# BlockBehaviourTable (32 bytes, arena):
#   +0 dword count  +4 dword cap  +8 qword entries ptr (array of 64B specs)
#
# API:
#   bb_table_create() -> rax=table or 0
#   bb_table_count(rdi=table) -> eax
#   bb_find_index(rdi=table, esi=stateId) -> eax index or -1
#   bb_define(rdi=table, rsi=spec64) -> eax 1 ok / 0 bad
#   bb_get(rdi=table, esi=stateId) -> rax=spec ptr or 0
#   bb_remove(rdi=table, esi=stateId) -> eax 1 removed / 0
#   bb_query_flag(rdi=table, esi=stateId, edx=mask) -> eax 0/1
#   bb_is_solid / bb_is_opaque / bb_is_full_cube / bb_is_liquid
#   bb_is_air / bb_has_gravity / bb_has_random_ticks / bb_has_block_entity
#       (rdi=table, esi=stateId) -> eax 0/1
#   bb_get_u32_field(rdi=table, esi=stateId, edx=offset) -> eax value or 0
#   bb_get_light_emission / bb_get_light_opacity / bb_get_push_reaction /
#   bb_get_instrument / bb_get_map_color / bb_get_sound_type
#       (rdi=table, esi=stateId) -> eax value or 0
#   bb_get_f32_field(rdi=table, esi=stateId, edx=offset) -> xmm0 double (0.0 if missing)
#   bb_get_hardness / bb_get_blast_resistance -> xmm0 double
#   bb_get_ptr_field(rdi=table, esi=stateId, edx=offset) -> rax ptr or 0
#   bb_get_collision_shape / bb_get_outline_shape -> rax ptr or 0
#   bb_effective_flags(rdi=table, esi=stateId) -> eax flags or 0
#   bb_builtin_table() -> rax=table with 10 built-in states (0 air, 1 stone,
#       2 glass, 3 water, 4 sand, 5 torch, 6 grass_block, 7 chest,
#       8 lava, 9 powder_snow)
# ---------------------------------------------------------------------------

.equ BB_STATE, 0
.equ BB_FLAGS, 4
.equ BB_HARDNESS, 8
.equ BB_BLAST, 12
.equ BB_EMISSION, 16
.equ BB_OPACITY, 20
.equ BB_PUSH, 24
.equ BB_INSTRUMENT, 28
.equ BB_MAPCOLOR, 32
.equ BB_SOUND, 36
.equ BB_COLLISION, 40
.equ BB_OUTLINE, 48
.equ BB_RESERVED, 56
.equ BB_SPEC_SIZE, 64

.equ BB_TCOUNT, 0
.equ BB_TCAP, 4
.equ BB_TENTRIES, 8
.equ BB_TABLE_SIZE, 32
.equ BB_INIT_CAP, 16

.equ BB_F_SOLID, 0x01
.equ BB_F_OPAQUE, 0x02
.equ BB_F_FULLCUBE, 0x04
.equ BB_F_LIQUID, 0x08
.equ BB_F_AIR, 0x10
.equ BB_F_GRAVITY, 0x20
.equ BB_F_RANDOMTICK, 0x40
.equ BB_F_BLOCKENTITY, 0x80

.section .rodata
.align 8
bb_builtin_specs:
    # 0 air
    .long 0, BB_F_AIR
    .float 0.0, 0.0
    .long 0, 0, 0, 0, 0, 0
    .quad 0, 0, 0
    # 1 stone
    .long 1, BB_F_SOLID | BB_F_OPAQUE | BB_F_FULLCUBE
    .float 1.5, 6.0
    .long 0, 15, 0, 1, 0x7F7F7F, 1
    .quad 0, 0, 0
    # 2 glass
    .long 2, BB_F_SOLID | BB_F_FULLCUBE
    .float 0.3, 0.3
    .long 0, 0, 0, 1, 0xFFFFFF, 1
    .quad 0, 0, 0
    # 3 water (Java 26.3 Blocks.WATER: PushReaction.POPPED = 2)
    .long 3, BB_F_LIQUID
    .float 100.0, 100.0
    .long 0, 1, 2, 0, 0x3F76E4, 2
    .quad 0, 0, 0
    # 4 sand
    .long 4, BB_F_SOLID | BB_F_OPAQUE | BB_F_FULLCUBE | BB_F_GRAVITY
    .float 0.5, 0.5
    .long 0, 15, 0, 1, 0xDBD3A0, 3
    .quad 0, 0, 0
    # 5 torch (Java 26.3 Blocks.TORCH: PushReaction.POPPED = 2)
    .long 5, 0
    .float 0.0, 0.0
    .long 14, 0, 2, 0, 0, 4
    .quad 0, 0, 0
    # 6 grass_block
    .long 6, BB_F_SOLID | BB_F_OPAQUE | BB_F_FULLCUBE | BB_F_RANDOMTICK
    .float 0.6, 0.6
    .long 0, 15, 0, 1, 0x7FB238, 1
    .quad 0, 0, 0
    # 7 chest
    .long 7, BB_F_SOLID | BB_F_OPAQUE | BB_F_FULLCUBE | BB_F_BLOCKENTITY
    .float 2.5, 2.5
    .long 0, 0, 0, 1, 0xA0632E, 5
    .quad 0, 0, 0
    # 8 lava (Slice 47: official fluid block state id for fog auto-detection)
    # Java 26.3 Blocks.LAVA: PushReaction.POPPED = 2
    .long 8, BB_F_LIQUID
    .float 100.0, 100.0
    .long 15, 0, 2, 0, 0xD45A12, 2
    .quad 0, 0, 0
    # 9 powder_snow (Slice 47: official powder snow block state id for fog auto-detection)
    .long 9, BB_F_SOLID | BB_F_FULLCUBE
    .float 0.25, 0.25
    .long 0, 0, 0, 0, 0xF0F0F0, 12
    .quad 0, 0, 0
bb_builtin_specs_end:

.section .text

.global bb_table_create
.type bb_table_create, @function
bb_table_create:
    push    rbx
    mov     edi, BB_TABLE_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lbtc_fail
    mov     rbx, rax
    mov     rdi, rax
    xor     esi, esi
    mov     edx, BB_TABLE_SIZE
    call    rt_memset
    mov     dword ptr [rbx + BB_TCAP], BB_INIT_CAP
    mov     edi, BB_INIT_CAP * BB_SPEC_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lbtc_fail
    mov     qword ptr [rbx + BB_TENTRIES], rax
    mov     rax, rbx
    pop     rbx
    ret
.Lbtc_fail:
    xor     eax, eax
    pop     rbx
    ret

.global bb_table_count
.type bb_table_count, @function
bb_table_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbtcnt_ret
    mov     eax, dword ptr [rdi + BB_TCOUNT]
.Lbtcnt_ret:
    ret

.global bb_find_index
.type bb_find_index, @function
bb_find_index:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lbfi_ret
    mov     r8, qword ptr [rdi + BB_TENTRIES]
    mov     ecx, dword ptr [rdi + BB_TCOUNT]
    xor     r9d, r9d
.Lbfi_loop:
    cmp     r9d, ecx
    jae     .Lbfi_none
    mov     rax, r9
    shl     rax, 6
    add     rax, r8
    cmp     dword ptr [rax + BB_STATE], esi
    je      .Lbfi_found
    inc     r9d
    jmp     .Lbfi_loop
.Lbfi_found:
    mov     eax, r9d
    ret
.Lbfi_none:
    mov     eax, -1
.Lbfi_ret:
    ret

.global bb_get
.type bb_get, @function
bb_get:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbg_ret
    push    rbx
    mov     rbx, rdi
    call    bb_find_index
    test    eax, eax
    js      .Lbg_none
    mov     ecx, eax
    mov     rax, rcx
    shl     rax, 6
    add     rax, qword ptr [rbx + BB_TENTRIES]
    jmp     .Lbg_pop
.Lbg_none:
    xor     eax, eax                    # missing state returns NULL, not 0xFFFFFFFF
.Lbg_pop:
    pop     rbx
.Lbg_ret:
    ret

.global bb_define
.type bb_define, @function
bb_define:
    push    rbx
    push    r12
    push    r13
    push    r14
    test    rdi, rdi
    jz      .Lbdef_fail
    test    rsi, rsi
    jz      .Lbdef_fail
    mov     rbx, rdi
    mov     r12, rsi
    mov     esi, dword ptr [r12 + BB_STATE]
    test    esi, esi
    js      .Lbdef_fail
    call    bb_find_index
    test    eax, eax
    js      .Lbdef_new
    mov     ecx, eax
    shl     rcx, 6
    add     rcx, qword ptr [rbx + BB_TENTRIES]
    mov     rdi, rcx
    mov     rsi, r12
    mov     edx, BB_SPEC_SIZE
    call    rt_memcpy
    mov     eax, 1
    jmp     .Lbdef_ret
.Lbdef_new:
    mov     eax, dword ptr [rbx + BB_TCOUNT]
    cmp     eax, dword ptr [rbx + BB_TCAP]
    jb      .Lbdef_append
    mov     r13d, dword ptr [rbx + BB_TCAP]
    shl     r13d, 1
    mov     edi, r13d
    shl     rdi, 6
    call    rt_alloc
    test    rax, rax
    jz      .Lbdef_fail
    mov     rdi, rax
    mov     rsi, qword ptr [rbx + BB_TENTRIES]
    mov     edx, dword ptr [rbx + BB_TCOUNT]
    shl     rdx, 6
    mov     r14, rax
    call    rt_memcpy
    mov     qword ptr [rbx + BB_TENTRIES], r14
    mov     dword ptr [rbx + BB_TCAP], r13d
.Lbdef_append:
    mov     eax, dword ptr [rbx + BB_TCOUNT]
    mov     ecx, eax
    shl     rcx, 6
    add     rcx, qword ptr [rbx + BB_TENTRIES]
    mov     rdi, rcx
    mov     rsi, r12
    mov     edx, BB_SPEC_SIZE
    call    rt_memcpy
    inc     dword ptr [rbx + BB_TCOUNT]
    mov     eax, 1
    jmp     .Lbdef_ret
.Lbdef_fail:
    xor     eax, eax
.Lbdef_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global bb_remove
.type bb_remove, @function
bb_remove:
    push    rbx
    push    r12
    push    r13
    test    rdi, rdi
    jz      .Lbrm_fail
    mov     rbx, rdi
    mov     r12d, esi
    call    bb_find_index
    test    eax, eax
    js      .Lbrm_fail
    mov     r13d, eax
    mov     ecx, dword ptr [rbx + BB_TCOUNT]
    dec     ecx
    cmp     r13d, ecx
    je      .Lbrm_dec
    mov     rax, r13
    shl     rax, 6
    add     rax, qword ptr [rbx + BB_TENTRIES]
    mov     rsi, rcx
    shl     rsi, 6
    add     rsi, qword ptr [rbx + BB_TENTRIES]
    mov     rdi, rax
    mov     edx, BB_SPEC_SIZE
    call    rt_memcpy
.Lbrm_dec:
    dec     dword ptr [rbx + BB_TCOUNT]
    mov     eax, 1
    jmp     .Lbrm_ret
.Lbrm_fail:
    xor     eax, eax
.Lbrm_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global bb_query_flag
.type bb_query_flag, @function
bb_query_flag:
    push    rbx
    mov     ebx, edx
    call    bb_get
    test    rax, rax
    jz      .Lbqf_no
    mov     eax, dword ptr [rax + BB_FLAGS]
    and     eax, ebx
    setne   al
    movzx   eax, al
    pop     rbx
    ret
.Lbqf_no:
    xor     eax, eax
    pop     rbx
    ret

.macro BB_FLAG_WRAPPER name, mask
.global \name
.type \name, @function
\name:
    mov     edx, \mask
    jmp     bb_query_flag
.endm

BB_FLAG_WRAPPER bb_is_solid, BB_F_SOLID
BB_FLAG_WRAPPER bb_is_opaque, BB_F_OPAQUE
BB_FLAG_WRAPPER bb_is_full_cube, BB_F_FULLCUBE
BB_FLAG_WRAPPER bb_is_liquid, BB_F_LIQUID
BB_FLAG_WRAPPER bb_is_air, BB_F_AIR
BB_FLAG_WRAPPER bb_has_gravity, BB_F_GRAVITY
BB_FLAG_WRAPPER bb_has_random_ticks, BB_F_RANDOMTICK
BB_FLAG_WRAPPER bb_has_block_entity, BB_F_BLOCKENTITY

.global bb_get_u32_field
.type bb_get_u32_field, @function
bb_get_u32_field:
    push    rbx
    mov     ebx, edx
    call    bb_get
    test    rax, rax
    jz      .Lbgu32_zero
    mov     eax, dword ptr [rax + rbx]
    pop     rbx
    ret
.Lbgu32_zero:
    xor     eax, eax
    pop     rbx
    ret

.macro BB_U32_WRAPPER name, off
.global \name
.type \name, @function
\name:
    mov     edx, \off
    jmp     bb_get_u32_field
.endm

BB_U32_WRAPPER bb_get_light_emission, BB_EMISSION
BB_U32_WRAPPER bb_get_light_opacity, BB_OPACITY
BB_U32_WRAPPER bb_get_push_reaction, BB_PUSH
BB_U32_WRAPPER bb_get_instrument, BB_INSTRUMENT
BB_U32_WRAPPER bb_get_map_color, BB_MAPCOLOR
BB_U32_WRAPPER bb_get_sound_type, BB_SOUND
BB_U32_WRAPPER bb_effective_flags, BB_FLAGS

.global bb_get_f32_field
.type bb_get_f32_field, @function
bb_get_f32_field:
    push    rbx
    mov     ebx, edx
    call    bb_get
    test    rax, rax
    jz      .Lbgf32_zero
    movss   xmm0, dword ptr [rax + rbx]
    cvtss2sd xmm0, xmm0
    pop     rbx
    ret
.Lbgf32_zero:
    pxor    xmm0, xmm0
    pop     rbx
    ret

.global bb_get_hardness
.type bb_get_hardness, @function
bb_get_hardness:
    mov     edx, BB_HARDNESS
    jmp     bb_get_f32_field

.global bb_get_blast_resistance
.type bb_get_blast_resistance, @function
bb_get_blast_resistance:
    mov     edx, BB_BLAST
    jmp     bb_get_f32_field

.global bb_get_ptr_field
.type bb_get_ptr_field, @function
bb_get_ptr_field:
    push    rbx
    mov     ebx, edx
    call    bb_get
    test    rax, rax
    jz      .Lbgptr_zero
    mov     rax, qword ptr [rax + rbx]
    pop     rbx
    ret
.Lbgptr_zero:
    xor     eax, eax
    pop     rbx
    ret

.global bb_get_collision_shape
.type bb_get_collision_shape, @function
bb_get_collision_shape:
    mov     edx, BB_COLLISION
    jmp     bb_get_ptr_field

.global bb_get_outline_shape
.type bb_get_outline_shape, @function
bb_get_outline_shape:
    mov     edx, BB_OUTLINE
    jmp     bb_get_ptr_field

.global bb_builtin_table
.type bb_builtin_table, @function
bb_builtin_table:
    push    rbx
    push    r12
    push    r13
    call    bb_table_create
    test    rax, rax
    jz      .Lbbt_fail
    mov     rbx, rax
    lea     r12, [rip + bb_builtin_specs]
    lea     r13, [rip + bb_builtin_specs_end]
.Lbbt_loop:
    cmp     r12, r13
    jae     .Lbbt_done
    mov     rdi, rbx
    mov     rsi, r12
    call    bb_define
    test    eax, eax
    jz      .Lbbt_fail
    add     r12, BB_SPEC_SIZE
    jmp     .Lbbt_loop
.Lbbt_done:
    mov     rax, rbx
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lbbt_fail:
    xor     eax, eax
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
