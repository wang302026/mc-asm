.intel_syntax noprefix

# selftest53b.asm - Slice 53: Java 26.3 "Wilderness Bound" content rule layer

.section .rodata
.align 4
n53b_count:       .asciz "c263 count 30"
n53b_name0:       .asciz "c263 name dappled_forest"
n53b_name16:      .asciz "c263 name red_poplar_leaves"
n53b_name29:      .asciz "c263 name explorer_maps"
n53b_name30:      .asciz "c263 name out of range null"
n53b_kind0:       .asciz "c263 kind biome"
n53b_kind1:       .asciz "c263 kind block"
n53b_kind21:      .asciz "c263 kind structure"
n53b_kind28:      .asciz "c263 kind item family"
n53b_kind_bad:    .asciz "c263 kind out of range -1"
n53b_find_cush:   .asciz "c263 find cushion"
n53b_find_straw:  .asciz "c263 find straw_bed"
n53b_find_planks: .asciz "c263 find poplar_planks"
n53b_find_miss:   .asciz "c263 find missing -1"
n53b_find_null:   .asciz "c263 find null -1"
n53b_sap0:        .asciz "poplar sapling seed 0 red"
n53b_sap1:        .asciz "poplar sapling seed 1 orange"
n53b_sap2:        .asciz "poplar sapling seed 2 yellow"
n53b_sap3:        .asciz "poplar sapling seed 3 red wrap"
n53b_sap_m1:      .asciz "poplar sapling seed -1 yellow"
n53b_sap_m3:      .asciz "poplar sapling seed -3 red"
n53b_leaf0:       .asciz "poplar leaf variant 0 -> red block"
n53b_leaf1:       .asciz "poplar leaf variant 1 -> orange block"
n53b_leaf2:       .asciz "poplar leaf variant 2 -> yellow block"
n53b_leaf_bad:    .asciz "poplar leaf variant 3 -> -1"
n53b_mush_bm0:    .asciz "shelf mushroom small bonemeal -> large"
n53b_mush_bm1:    .asciz "shelf mushroom large bonemeal -> large"
n53b_mush_bm_bad: .asciz "shelf mushroom bonemeal invalid -1"
n53b_mush_drop0:  .asciz "shelf mushroom small drops 1"
n53b_mush_drop1:  .asciz "shelf mushroom large drops 2"
n53b_mush_drop_bad: .asciz "shelf mushroom invalid drops 0"
n53b_col0:        .asciz "cushion color 0 valid"
n53b_col15:       .asciz "cushion color 15 valid"
n53b_col16:       .asciz "cushion color 16 invalid"
n53b_col_m1:      .asciz "cushion color -1 invalid"
n53b_cc3:         .asciz "cushion 3 slabs color valid -> 1"
n53b_cc6:         .asciz "cushion 6 slabs -> 2"
n53b_cc2:         .asciz "cushion 2 slabs -> 0"
n53b_cc5:         .asciz "cushion 5 slabs -> 1"
n53b_cc_badcol:   .asciz "cushion invalid color -> 0"
n53b_place_ok:    .asciz "cushion place flat supported clear"
n53b_place_nosup: .asciz "cushion place no support"
n53b_place_noflat:.asciz "cushion place not flat"
n53b_place_neigh: .asciz "cushion place neighbor cushion rejected"
n53b_push:        .asciz "cushion not piston pushable"
n53b_breaksup:    .asciz "cushion breaks when support removed"
n53b_straw2:      .asciz "straw bed 2 hay -> 0"
n53b_straw3:      .asciz "straw bed 3 hay -> 4"
n53b_straw6:      .asciz "straw bed 6 hay -> 8"
n53b_straw7:      .asciz "straw bed 7 hay -> 8"
n53b_use_ok:      .asciz "straw bed overworld fresh use -> 1"
n53b_use_used:    .asciz "straw bed already used -> 0"
n53b_use_nether:  .asciz "straw bed nether -> -1"
n53b_use_end:     .asciz "straw bed end -> -1"
n53b_sets_spawn:  .asciz "straw bed never sets spawn"
n53b_stairs5:     .asciz "stairs 5 blocks -> 0"
n53b_stairs6:     .asciz "stairs 6 blocks -> 4"
n53b_stairs12:    .asciz "stairs 12 blocks -> 8"
n53b_slab2:       .asciz "slab 2 blocks -> 0"
n53b_slab3:       .asciz "slab 3 blocks -> 6"
n53b_slab6:       .asciz "slab 6 blocks -> 12"
n53b_colors:      .asciz "wool/concrete colors 16"
n53b_camp_count:  .asciz "abandoned camp biomes 18"
n53b_camp0:       .asciz "camp biome 0 meadow"
n53b_camp7:       .asciz "camp biome 7 dappled_forest"
n53b_camp17:      .asciz "camp biome 17 pale_garden"
n53b_camp18:      .asciz "camp biome 18 null"
n53b_map_count:   .asciz "explorer maps 16"
n53b_map0:        .asciz "explorer map 0 abandoned_camp_map"
n53b_map15:       .asciz "explorer map 15 woodland_mansion_map"
n53b_map16:       .asciz "explorer map 16 null"
n53b_portal_yes:  .asciz "spectator portal allowed"
n53b_portal_nop:  .asciz "spectator no portal denied"
n53b_portal_surv: .asciz "survival portal denied"
n53b_portal_crea: .asciz "creative portal denied"
n53b_gothic:      .asciz "gothic language not shipped -> 0"

s53b_a: .asciz "dappled_forest"
s53b_b: .asciz "cushion"
s53b_c: .asciz "straw_bed"
s53b_d: .asciz "poplar_planks"
s53b_e: .asciz "nope"
s53b_f: .asciz "meadow"
s53b_g: .asciz "pale_garden"
s53b_h: .asciz "abandoned_camp_map"
s53b_i: .asciz "woodland_mansion_map"
s53b_j: .asciz "red_poplar_leaves"
s53b_k: .asciz "explorer_maps"

.text
.macro T53B_EQ expect, name
    mov     edi, eax
    mov     esi, \expect
    lea     rdx, [rip + \name]
    call    rt_check_eq
.endm

.global selftest53b_main
.type selftest53b_main, @function
selftest53b_main:
    push    rbx
    sub     rsp, 16

    call    c263_count
    T53B_EQ 30, n53b_count
    xor     edi, edi
    call    c263_name
    mov     rdi, rax
    lea     rsi, [rip + s53b_a]
    call    rt_strcmp
    T53B_EQ 0, n53b_name0
    mov     edi, 16
    call    c263_name
    mov     rdi, rax
    lea     rsi, [rip + s53b_j]
    call    rt_strcmp
    T53B_EQ 0, n53b_name16
    mov     edi, 29
    call    c263_name
    mov     rdi, rax
    lea     rsi, [rip + s53b_k]
    call    rt_strcmp
    T53B_EQ 0, n53b_name29
    mov     edi, 30
    call    c263_name
    test    rax, rax
    sete    al
    movzx   eax, al
    T53B_EQ 1, n53b_name30
    xor     edi, edi
    call    c263_kind
    T53B_EQ 0, n53b_kind0
    mov     edi, 1
    call    c263_kind
    T53B_EQ 1, n53b_kind1
    mov     edi, 21
    call    c263_kind
    T53B_EQ 2, n53b_kind21
    mov     edi, 28
    call    c263_kind
    T53B_EQ 3, n53b_kind28
    mov     edi, 30
    call    c263_kind
    T53B_EQ -1, n53b_kind_bad
    lea     rdi, [rip + s53b_b]
    call    c263_find
    T53B_EQ 22, n53b_find_cush
    lea     rdi, [rip + s53b_c]
    call    c263_find
    T53B_EQ 23, n53b_find_straw
    lea     rdi, [rip + s53b_d]
    call    c263_find
    T53B_EQ 5, n53b_find_planks
    lea     rdi, [rip + s53b_e]
    call    c263_find
    T53B_EQ -1, n53b_find_miss
    xor     edi, edi
    call    c263_find
    T53B_EQ -1, n53b_find_null
    xor     edi, edi
    call    c263_poplar_sapling_variant
    T53B_EQ 0, n53b_sap0
    mov     edi, 1
    call    c263_poplar_sapling_variant
    T53B_EQ 1, n53b_sap1
    mov     edi, 2
    call    c263_poplar_sapling_variant
    T53B_EQ 2, n53b_sap2
    mov     edi, 3
    call    c263_poplar_sapling_variant
    T53B_EQ 0, n53b_sap3
    mov     edi, -1
    call    c263_poplar_sapling_variant
    T53B_EQ 2, n53b_sap_m1
    mov     edi, -3
    call    c263_poplar_sapling_variant
    T53B_EQ 0, n53b_sap_m3
    xor     edi, edi
    call    c263_poplar_leaf_block
    T53B_EQ 16, n53b_leaf0
    mov     edi, 1
    call    c263_poplar_leaf_block
    T53B_EQ 17, n53b_leaf1
    mov     edi, 2
    call    c263_poplar_leaf_block
    T53B_EQ 18, n53b_leaf2
    mov     edi, 3
    call    c263_poplar_leaf_block
    T53B_EQ -1, n53b_leaf_bad
    xor     edi, edi
    call    c263_shelf_mushroom_bonemeal
    T53B_EQ 1, n53b_mush_bm0
    mov     edi, 1
    call    c263_shelf_mushroom_bonemeal
    T53B_EQ 1, n53b_mush_bm1
    mov     edi, 2
    call    c263_shelf_mushroom_bonemeal
    T53B_EQ -1, n53b_mush_bm_bad
    xor     edi, edi
    call    c263_shelf_mushroom_drops
    T53B_EQ 1, n53b_mush_drop0
    mov     edi, 1
    call    c263_shelf_mushroom_drops
    T53B_EQ 2, n53b_mush_drop1
    mov     edi, 2
    call    c263_shelf_mushroom_drops
    T53B_EQ 0, n53b_mush_drop_bad
    xor     edi, edi
    call    c263_cushion_color_valid
    T53B_EQ 1, n53b_col0
    mov     edi, 15
    call    c263_cushion_color_valid
    T53B_EQ 1, n53b_col15
    mov     edi, 16
    call    c263_cushion_color_valid
    T53B_EQ 0, n53b_col16
    mov     edi, -1
    call    c263_cushion_color_valid
    T53B_EQ 0, n53b_col_m1
    mov     edi, 3
    mov     esi, 1
    call    c263_cushion_craft_count
    T53B_EQ 1, n53b_cc3
    mov     edi, 6
    mov     esi, 1
    call    c263_cushion_craft_count
    T53B_EQ 2, n53b_cc6
    mov     edi, 2
    mov     esi, 1
    call    c263_cushion_craft_count
    T53B_EQ 0, n53b_cc2
    mov     edi, 5
    mov     esi, 1
    call    c263_cushion_craft_count
    T53B_EQ 1, n53b_cc5
    mov     edi, 5
    xor     esi, esi
    call    c263_cushion_craft_count
    T53B_EQ 0, n53b_cc_badcol
    mov     edi, 1
    mov     esi, 1
    xor     edx, edx
    call    c263_cushion_can_place
    T53B_EQ 1, n53b_place_ok
    xor     edi, edi
    mov     esi, 1
    xor     edx, edx
    call    c263_cushion_can_place
    T53B_EQ 0, n53b_place_nosup
    mov     edi, 1
    xor     esi, esi
    xor     edx, edx
    call    c263_cushion_can_place
    T53B_EQ 0, n53b_place_noflat
    mov     edi, 1
    mov     esi, 1
    mov     edx, 1
    call    c263_cushion_can_place
    T53B_EQ 0, n53b_place_neigh
    call    c263_cushion_piston_pushable
    T53B_EQ 0, n53b_push
    call    c263_cushion_break_on_support_removed
    T53B_EQ 1, n53b_breaksup
    mov     edi, 2
    call    c263_straw_bed_craft_count
    T53B_EQ 0, n53b_straw2
    mov     edi, 3
    call    c263_straw_bed_craft_count
    T53B_EQ 4, n53b_straw3
    mov     edi, 6
    call    c263_straw_bed_craft_count
    T53B_EQ 8, n53b_straw6
    mov     edi, 7
    call    c263_straw_bed_craft_count
    T53B_EQ 8, n53b_straw7
    xor     edi, edi
    xor     esi, esi
    call    c263_straw_bed_use
    T53B_EQ 1, n53b_use_ok
    xor     edi, edi
    mov     esi, 1
    call    c263_straw_bed_use
    T53B_EQ 0, n53b_use_used
    mov     edi, 1
    xor     esi, esi
    call    c263_straw_bed_use
    T53B_EQ -1, n53b_use_nether
    mov     edi, 2
    xor     esi, esi
    call    c263_straw_bed_use
    T53B_EQ -1, n53b_use_end
    call    c263_straw_bed_sets_spawn
    T53B_EQ 0, n53b_sets_spawn
    mov     edi, 5
    call    c263_stairs_craft_count
    T53B_EQ 0, n53b_stairs5
    mov     edi, 6
    call    c263_stairs_craft_count
    T53B_EQ 4, n53b_stairs6
    mov     edi, 12
    call    c263_stairs_craft_count
    T53B_EQ 8, n53b_stairs12
    mov     edi, 2
    call    c263_slab_craft_count
    T53B_EQ 0, n53b_slab2
    mov     edi, 3
    call    c263_slab_craft_count
    T53B_EQ 6, n53b_slab3
    mov     edi, 6
    call    c263_slab_craft_count
    T53B_EQ 12, n53b_slab6
    call    c263_colors_count
    T53B_EQ 16, n53b_colors
    call    c263_abandoned_camp_biome_count
    T53B_EQ 18, n53b_camp_count
    xor     edi, edi
    call    c263_abandoned_camp_biome
    mov     rdi, rax
    lea     rsi, [rip + s53b_f]
    call    rt_strcmp
    T53B_EQ 0, n53b_camp0
    mov     edi, 7
    call    c263_abandoned_camp_biome
    mov     rdi, rax
    lea     rsi, [rip + s53b_a]
    call    rt_strcmp
    T53B_EQ 0, n53b_camp7
    mov     edi, 17
    call    c263_abandoned_camp_biome
    mov     rdi, rax
    lea     rsi, [rip + s53b_g]
    call    rt_strcmp
    T53B_EQ 0, n53b_camp17
    mov     edi, 18
    call    c263_abandoned_camp_biome
    test    rax, rax
    sete    al
    movzx   eax, al
    T53B_EQ 1, n53b_camp18
    call    c263_explorer_map_count
    T53B_EQ 16, n53b_map_count
    xor     edi, edi
    call    c263_explorer_map_name
    mov     rdi, rax
    lea     rsi, [rip + s53b_h]
    call    rt_strcmp
    T53B_EQ 0, n53b_map0
    mov     edi, 15
    call    c263_explorer_map_name
    mov     rdi, rax
    lea     rsi, [rip + s53b_i]
    call    rt_strcmp
    T53B_EQ 0, n53b_map15
    mov     edi, 16
    call    c263_explorer_map_name
    test    rax, rax
    sete    al
    movzx   eax, al
    T53B_EQ 1, n53b_map16
    mov     edi, 3
    mov     esi, 1
    call    c263_spectator_portal_allowed
    T53B_EQ 1, n53b_portal_yes
    mov     edi, 3
    xor     esi, esi
    call    c263_spectator_portal_allowed
    T53B_EQ 0, n53b_portal_nop
    xor     edi, edi
    mov     esi, 1
    call    c263_spectator_portal_allowed
    T53B_EQ 0, n53b_portal_surv
    mov     edi, 1
    mov     esi, 1
    call    c263_spectator_portal_allowed
    T53B_EQ 0, n53b_portal_crea
    call    c263_gothic_supported
    T53B_EQ 0, n53b_gothic

    add     rsp, 16
    pop     rbx
    ret
.size selftest53b_main, . - selftest53b_main

.section .note.GNU-stack,"",@progbits
