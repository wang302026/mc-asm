.intel_syntax noprefix

# Slice 23 self-test: slime chunk RNG, structure templates/hut, cave carving.

.section .bss
.align 16
t23_world:     .skip 8
t23_caveworld: .skip 8

.section .rodata
.align 4
t23_dims24:  .long 2, 3, 4
t23_dims16:  .long 2, 2, 4
t23_dims0:   .long 0, 1, 1
t23_dims65:  .long 65, 1, 1
t23_origin1: .long 0, 70, 0
t23_origin2: .long 0, 80, 0
t23_palette: .long 101, 102, 103
t23_template:
    .byte 1, 0, 2, 0
    .byte 3, 0, 1, 0
    .byte 0, 0, 0, 0
    .byte 2, 0, 0, 1
t23_box:     .long 0, 0, 0, 15, 127, 15

.macro L23 name
\name\()_lbl: .asciz "\name"
.endm
L23 sl_s32_ff
L23 sl_s32_max
L23 sl_s32_min
L23 sl_s32_wrap
L23 sl_s32_zero
L23 sl_seed_000
L23 sl_seed_12345
L23 sl_seed_987
L23 sl_seed_42m15
L23 sl_seed_1_10_20
L23 sl_seed_2027_4_4
L23 sl_int10_0
L23 sl_int10_1
L23 sl_int10_42
L23 sl_int10_12345
L23 sl_int10_987
L23 sl_is_000
L23 sl_is_42_0_0
L23 sl_is_42_0_1
L23 sl_is_42_0_2
L23 sl_is_12345_3m2
L23 sl_is_12345_1_2
L23 sl_is_12345_2_1
L23 sl_region_42_3
L23 sl_region_12345_2
L23 sl_region_42_0
L23 sl_region_12345_0
L23 sl_region_42_32
L23 sl_region_neg
L23 st_vol_24
L23 st_vol_16
L23 st_vol_null
L23 st_vol_zero
L23 st_vol_65
L23 st_place6
L23 st_p_0_0
L23 st_p_0_2
L23 st_p_1_0
L23 st_p_1_2
L23 st_p_1y1_0
L23 st_p_1y1_3
L23 st_p_zero
L23 st_mode1_5
L23 st_mode1_keep
L23 st_mode1_new2
L23 st_mode1_new3
L23 st_null_world
L23 st_null_origin
L23 st_null_dims
L23 st_null_tmpl
L23 st_null_pal
L23 st_bad_mode
L23 st_bad_dims
L23 st_hut_97
L23 st_hut_floor
L23 st_hut_floor_c
L23 st_hut_roof
L23 st_hut_roof_c
L23 st_hut_wall
L23 st_hut_side
L23 st_hut_door
L23 st_hut_inside
L23 st_hut_door_wall
L23 st_hut_null
L23 st_hut_plank0
L23 st_hut_roof0
L23 cv_next_1
L23 cv_next_zero
L23 cv_mix_0
L23 cv_mix_2027
L23 cv_mix_cx1
L23 cv_fill
L23 cv_count_before
L23 cv_carve_314
L23 cv_stone_after
L23 cv_air_after
L23 cv_carve_again
L23 cv_stone_keep
L23 cv_wrong_stone
L23 cv_null_world
L23 cv_stone0
L23 cv_same_state

.section .text

.macro C23 reg, val, name
    mov     rdi, \reg
    mov     rsi, \val
    lea     rdx, [rip + \name\()_lbl]
    call    rt_check_eq
.endm

.macro GET23 world, x, y, z, want, name
    mov     rdi, qword ptr [rip + \world]
    mov     esi, \x
    mov     edx, \y
    mov     ecx, \z
    call    world_get_block
    mov     rdi, rax
    mov     rsi, \want
    lea     rdx, [rip + \name\()_lbl]
    call    rt_check_eq
.endm

.macro SET23 world, x, y, z, st
    mov     rdi, qword ptr [rip + \world]
    mov     esi, \x
    mov     edx, \y
    mov     ecx, \z
    mov     r8d, \st
    call    world_set_block
.endm

.global selftest23_main
.type selftest23_main, @function
selftest23_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 16

    # ================= slime_chunk =================
    mov     rdi, 0xffffffff
    call    slime_s32
    C23     rax, -1, sl_s32_ff
    mov     rdi, 0x7fffffff
    call    slime_s32
    C23     rax, 2147483647, sl_s32_max
    mov     rdi, 0x80000000
    call    slime_s32
    C23     rax, -2147483648, sl_s32_min
    mov     rdi, 0x100000000
    call    slime_s32
    C23     rax, 0, sl_s32_wrap
    xor     edi, edi
    call    slime_s32
    C23     rax, 0, sl_s32_zero

    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    call    slime_chunk_seed
    C23     rax, 0, sl_seed_000
    mov     edi, 12345
    mov     esi, 3
    mov     rdx, -2
    call    slime_chunk_seed
    C23     rax, 0x4bd8dfe, sl_seed_12345
    mov     edi, 987654321
    xor     esi, esi
    xor     edx, edx
    call    slime_chunk_seed
    C23     rax, 0x3ade68b1, sl_seed_987
    mov     edi, 42
    mov     rsi, -1
    mov     edx, 5
    call    slime_chunk_seed
    C23     rax, 0x69ad32f, sl_seed_42m15
    mov     edi, 1
    mov     esi, 10
    mov     edx, 20
    call    slime_chunk_seed
    C23     rax, 0x8a783203, sl_seed_1_10_20
    mov     edi, 2027
    mov     esi, 4
    mov     edx, 4
    call    slime_chunk_seed
    C23     rax, 0xa74df63, sl_seed_2027_4_4

    xor     edi, edi
    call    slime_next_int10
    C23     rax, 0, sl_int10_0
    mov     edi, 1
    call    slime_next_int10
    C23     rax, 5, sl_int10_1
    mov     edi, 42
    call    slime_next_int10
    C23     rax, 0, sl_int10_42
    mov     edi, 12345
    call    slime_next_int10
    C23     rax, 1, sl_int10_12345
    mov     edi, 987654321
    call    slime_next_int10
    C23     rax, 6, sl_int10_987

    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    call    slime_is_slime_chunk
    C23     rax, 1, sl_is_000
    mov     edi, 42
    xor     esi, esi
    xor     edx, edx
    call    slime_is_slime_chunk
    C23     rax, 1, sl_is_42_0_0
    mov     edi, 42
    xor     esi, esi
    mov     edx, 1
    call    slime_is_slime_chunk
    C23     rax, 1, sl_is_42_0_1
    mov     edi, 42
    xor     esi, esi
    mov     edx, 2
    call    slime_is_slime_chunk
    C23     rax, 0, sl_is_42_0_2
    mov     edi, 12345
    mov     esi, 3
    mov     rdx, -2
    call    slime_is_slime_chunk
    C23     rax, 0, sl_is_12345_3m2
    mov     edi, 12345
    mov     esi, 1
    mov     edx, 2
    call    slime_is_slime_chunk
    C23     rax, 1, sl_is_12345_1_2
    mov     edi, 12345
    mov     esi, 2
    mov     edx, 1
    call    slime_is_slime_chunk
    C23     rax, 1, sl_is_12345_2_1

    mov     edi, 42
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 3
    call    slime_chunk_region_count
    C23     rax, 5, sl_region_42_3
    mov     edi, 12345
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 2
    call    slime_chunk_region_count
    C23     rax, 3, sl_region_12345_2
    mov     edi, 42
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    call    slime_chunk_region_count
    C23     rax, 1, sl_region_42_0
    mov     edi, 12345
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    call    slime_chunk_region_count
    C23     rax, 0, sl_region_12345_0
    mov     edi, 42
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 32
    call    slime_chunk_region_count
    C23     rax, 428, sl_region_42_32
    mov     edi, 42
    xor     esi, esi
    xor     edx, edx
    mov     rcx, -1
    call    slime_chunk_region_count
    C23     rax, -1, sl_region_neg

    # ================= structure_gen =================
    lea     rdi, [rip + t23_dims24]
    call    structure_volume
    C23     rax, 24, st_vol_24
    lea     rdi, [rip + t23_dims16]
    call    structure_volume
    C23     rax, 16, st_vol_16
    xor     edi, edi
    call    structure_volume
    C23     rax, -1, st_vol_null
    lea     rdi, [rip + t23_dims0]
    call    structure_volume
    C23     rax, -1, st_vol_zero
    lea     rdi, [rip + t23_dims65]
    call    structure_volume
    C23     rax, -1, st_vol_65

    mov     edi, 2028
    call    world_create
    mov     qword ptr [rip + t23_world], rax
    mov     rdi, rax
    xor     esi, esi
    xor     edx, edx
    call    world_get_or_create_chunk

    mov     rdi, qword ptr [rip + t23_world]
    lea     rsi, [rip + t23_origin1]
    lea     rdx, [rip + t23_dims16]
    lea     rcx, [rip + t23_template]
    lea     r8,  [rip + t23_palette]
    xor     r9d, r9d
    call    structure_place
    C23     rax, 6, st_place6
    GET23   t23_world, 0, 70, 0, 101, st_p_0_0
    GET23   t23_world, 0, 70, 2, 102, st_p_0_2
    GET23   t23_world, 1, 70, 0, 103, st_p_1_0
    GET23   t23_world, 1, 70, 2, 101, st_p_1_2
    GET23   t23_world, 1, 71, 0, 102, st_p_1y1_0
    GET23   t23_world, 1, 71, 3, 101, st_p_1y1_3
    GET23   t23_world, 0, 71, 0, 0, st_p_zero

    SET23   t23_world, 0, 80, 0, 55
    mov     rdi, qword ptr [rip + t23_world]
    lea     rsi, [rip + t23_origin2]
    lea     rdx, [rip + t23_dims16]
    lea     rcx, [rip + t23_template]
    lea     r8,  [rip + t23_palette]
    mov     r9d, 1
    call    structure_place
    C23     rax, 5, st_mode1_5
    GET23   t23_world, 0, 80, 0, 55, st_mode1_keep
    GET23   t23_world, 0, 80, 2, 102, st_mode1_new2
    GET23   t23_world, 1, 81, 3, 101, st_mode1_new3

    xor     edi, edi
    lea     rsi, [rip + t23_origin1]
    lea     rdx, [rip + t23_dims16]
    lea     rcx, [rip + t23_template]
    lea     r8,  [rip + t23_palette]
    xor     r9d, r9d
    call    structure_place
    C23     rax, -1, st_null_world
    mov     rdi, qword ptr [rip + t23_world]
    xor     esi, esi
    lea     rdx, [rip + t23_dims16]
    lea     rcx, [rip + t23_template]
    lea     r8,  [rip + t23_palette]
    xor     r9d, r9d
    call    structure_place
    C23     rax, -1, st_null_origin
    mov     rdi, qword ptr [rip + t23_world]
    lea     rsi, [rip + t23_origin1]
    xor     edx, edx
    lea     rcx, [rip + t23_template]
    lea     r8,  [rip + t23_palette]
    xor     r9d, r9d
    call    structure_place
    C23     rax, -1, st_null_dims
    mov     rdi, qword ptr [rip + t23_world]
    lea     rsi, [rip + t23_origin1]
    lea     rdx, [rip + t23_dims16]
    xor     ecx, ecx
    lea     r8,  [rip + t23_palette]
    xor     r9d, r9d
    call    structure_place
    C23     rax, -1, st_null_tmpl
    mov     rdi, qword ptr [rip + t23_world]
    lea     rsi, [rip + t23_origin1]
    lea     rdx, [rip + t23_dims16]
    lea     rcx, [rip + t23_template]
    xor     r8d, r8d
    xor     r9d, r9d
    call    structure_place
    C23     rax, -1, st_null_pal
    mov     rdi, qword ptr [rip + t23_world]
    lea     rsi, [rip + t23_origin1]
    lea     rdx, [rip + t23_dims16]
    lea     rcx, [rip + t23_template]
    lea     r8,  [rip + t23_palette]
    mov     r9d, 2
    call    structure_place
    C23     rax, -1, st_bad_mode
    mov     rdi, qword ptr [rip + t23_world]
    lea     rsi, [rip + t23_origin1]
    lea     rdx, [rip + t23_dims0]
    lea     rcx, [rip + t23_template]
    lea     r8,  [rip + t23_palette]
    xor     r9d, r9d
    call    structure_place
    C23     rax, -1, st_bad_dims

    mov     rdi, qword ptr [rip + t23_world]
    mov     esi, 4
    mov     edx, 60
    mov     ecx, 4
    mov     r8d, 10
    mov     r9d, 11
    call    structure_place_hut
    C23     rax, 97, st_hut_97
    GET23   t23_world, 4, 60, 4, 10, st_hut_floor
    GET23   t23_world, 6, 60, 6, 10, st_hut_floor_c
    GET23   t23_world, 4, 64, 4, 11, st_hut_roof
    GET23   t23_world, 6, 64, 6, 11, st_hut_roof_c
    GET23   t23_world, 4, 61, 4, 10, st_hut_wall
    GET23   t23_world, 4, 61, 6, 10, st_hut_side
    GET23   t23_world, 6, 61, 4, 0, st_hut_door
    GET23   t23_world, 5, 61, 5, 0, st_hut_inside
    GET23   t23_world, 6, 61, 8, 10, st_hut_door_wall
    xor     edi, edi
    mov     esi, 4
    mov     edx, 60
    mov     ecx, 4
    mov     r8d, 10
    mov     r9d, 11
    call    structure_place_hut
    C23     rax, -1, st_hut_null
    mov     rdi, qword ptr [rip + t23_world]
    mov     esi, 4
    mov     edx, 60
    mov     ecx, 4
    xor     r8d, r8d
    mov     r9d, 11
    call    structure_place_hut
    C23     rax, -1, st_hut_plank0
    mov     rdi, qword ptr [rip + t23_world]
    mov     esi, 4
    mov     edx, 60
    mov     ecx, 4
    mov     r8d, 10
    xor     r9d, r9d
    call    structure_place_hut
    C23     rax, -1, st_hut_roof0

    # ================= cave_gen =================
    mov     edi, 1
    call    cave_next
    C23     rax, 0x42021, cv_next_1
    mov     edi, 0x6c8e9cf5
    call    cave_next
    C23     rax, 0x5d1c0cdd, cv_next_zero
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    call    cave_mix
    C23     rax, 0x6c8e9cf5, cv_mix_0
    mov     edi, 2027
    xor     esi, esi
    xor     edx, edx
    call    cave_mix
    C23     rax, 2027, cv_mix_2027
    xor     edi, edi
    mov     esi, 1
    xor     edx, edx
    call    cave_mix
    C23     rax, 0x9e3779b1, cv_mix_cx1

    mov     edi, 2027
    call    world_create
    mov     qword ptr [rip + t23_caveworld], rax
    mov     rdi, rax
    xor     esi, esi
    xor     edx, edx
    call    world_get_or_create_chunk
    mov     rdi, qword ptr [rip + t23_caveworld]
    lea     rsi, [rip + t23_box]
    mov     edx, 1
    call    edit_fill_box
    C23     rax, 32768, cv_fill
    mov     rdi, qword ptr [rip + t23_caveworld]
    lea     rsi, [rip + t23_box]
    mov     edx, 1
    call    edit_count_box
    C23     rax, 32768, cv_count_before
    mov     rdi, qword ptr [rip + t23_caveworld]
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 2027
    mov     r8d, 1
    xor     r9d, r9d
    call    cave_carve_chunk
    C23     rax, 314, cv_carve_314
    mov     rdi, qword ptr [rip + t23_caveworld]
    lea     rsi, [rip + t23_box]
    mov     edx, 1
    call    edit_count_box
    C23     rax, 32454, cv_stone_after
    mov     rdi, qword ptr [rip + t23_caveworld]
    lea     rsi, [rip + t23_box]
    xor     edx, edx
    call    edit_count_box
    C23     rax, 314, cv_air_after
    mov     rdi, qword ptr [rip + t23_caveworld]
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 2027
    mov     r8d, 1
    xor     r9d, r9d
    call    cave_carve_chunk
    C23     rax, 0, cv_carve_again
    mov     rdi, qword ptr [rip + t23_caveworld]
    lea     rsi, [rip + t23_box]
    mov     edx, 1
    call    edit_count_box
    C23     rax, 32454, cv_stone_keep
    mov     rdi, qword ptr [rip + t23_caveworld]
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 2027
    mov     r8d, 99
    xor     r9d, r9d
    call    cave_carve_chunk
    C23     rax, 0, cv_wrong_stone
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 2027
    mov     r8d, 1
    xor     r9d, r9d
    call    cave_carve_chunk
    C23     rax, -1, cv_null_world
    mov     rdi, qword ptr [rip + t23_caveworld]
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 2027
    xor     r8d, r8d
    mov     r9d, 1
    call    cave_carve_chunk
    C23     rax, -1, cv_stone0
    mov     rdi, qword ptr [rip + t23_caveworld]
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 2027
    mov     r8d, 1
    mov     r9d, 1
    call    cave_carve_chunk
    C23     rax, -1, cv_same_state

    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
