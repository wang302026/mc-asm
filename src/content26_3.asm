.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 53 - Minecraft Java 26.3 "Wilderness Bound" content rule layer
#
# Clean-room assembly rules for the 26.3 release additions, derived from the
# official release article (minecraft.net/en-us/article/minecraft-java-edition-26-3):
#   Dappled Forest, Poplar trees/wood set, three Poplar leaf colors, Shelf
#   Mushrooms, Red Shrubs, Abandoned Camps (18 biome variants), 16 Explorer
#   Maps, Cushions, Straw Beds, Wool/Concrete Stairs & Slabs, spectator portal
#   interaction and Gothic language support.
#
# This module is a gameplay/data rule layer (registry + pure rules + tables).
# It is intentionally honest: block/item IDs are local 26.3 content indices,
# not yet wired into the 878-block / 1218-item registries or renderer.
#
# API:
#   c263_count(edi idx) -> eax count (30)
#   c263_name(edi idx) -> rax cstr or 0
#   c263_kind(edi idx) -> eax 0 biome / 1 block / 2 structure / 3 item-family / -1
#   c263_find(rdi cstr) -> eax index or -1
#   c263_poplar_sapling_variant(edi seed) -> eax 0 red / 1 orange / 2 yellow
#   c263_poplar_leaf_block(edi variant) -> eax content index 16..18 or -1
#   c263_shelf_mushroom_bonemeal(edi size 0/1) -> eax new size or -1
#   c263_shelf_mushroom_drops(edi size 0/1) -> eax 1 / 2 / 0
#   c263_cushion_color_valid(edi color) -> eax 0/1 (0..15)
#   c263_cushion_craft_count(edi slabs, esi color_valid) -> eax cushions
#   c263_cushion_can_place(edi support, esi flat, edx neighbor_cushion) -> 1/0
#   c263_cushion_piston_pushable() -> eax 0
#   c263_cushion_break_on_support_removed() -> eax 1
#   c263_straw_bed_craft_count(edi hay_bales) -> eax beds (3 -> 4)
#   c263_straw_bed_use(edi dim 0/1/2, esi already_used) -> eax 1 slept+destroyed,
#       0 already used, -1 illegal dimension (straw bed destroyed)
#   c263_straw_bed_sets_spawn() -> eax 0
#   c263_stairs_craft_count(edi blocks) -> eax stairs (6 -> 4)
#   c263_slab_craft_count(edi blocks) -> eax slabs (3 -> 6)
#   c263_colors_count() -> eax 16
#   c263_abandoned_camp_biome_count() -> eax 18
#   c263_abandoned_camp_biome(edi idx) -> rax cstr or 0
#   c263_explorer_map_count() -> eax 16
#   c263_explorer_map_name(edi idx) -> rax cstr or 0
#   c263_spectator_portal_allowed(edi game_mode, esi portal_present) -> eax 0/1
#   c263_gothic_supported() -> eax 0 (language pack not shipped yet)
# ---------------------------------------------------------------------------

.equ C263_BIOME, 0
.equ C263_BLOCK, 1
.equ C263_STRUCT, 2
.equ C263_ITEM_FAMILY, 3
.equ C263_COUNT, 30

.section .rodata
.align 4
c263_n0:  .asciz "dappled_forest"
c263_n1:  .asciz "poplar_log"
c263_n2:  .asciz "stripped_poplar_log"
c263_n3:  .asciz "poplar_wood"
c263_n4:  .asciz "stripped_poplar_wood"
c263_n5:  .asciz "poplar_planks"
c263_n6:  .asciz "poplar_stairs"
c263_n7:  .asciz "poplar_slab"
c263_n8:  .asciz "poplar_fence"
c263_n9:  .asciz "poplar_fence_gate"
c263_n10: .asciz "poplar_door"
c263_n11: .asciz "poplar_trapdoor"
c263_n12: .asciz "poplar_pressure_plate"
c263_n13: .asciz "poplar_button"
c263_n14: .asciz "poplar_sign"
c263_n15: .asciz "poplar_sapling"
c263_n16: .asciz "red_poplar_leaves"
c263_n17: .asciz "orange_poplar_leaves"
c263_n18: .asciz "yellow_poplar_leaves"
c263_n19: .asciz "shelf_mushroom"
c263_n20: .asciz "red_shrub"
c263_n21: .asciz "abandoned_camp"
c263_n22: .asciz "cushion"
c263_n23: .asciz "straw_bed"
c263_n24: .asciz "wool_stairs"
c263_n25: .asciz "wool_slab"
c263_n26: .asciz "concrete_stairs"
c263_n27: .asciz "concrete_slab"
c263_n28: .asciz "abandoned_camp_map"
c263_n29: .asciz "explorer_maps"

.align 8
c263_names:
    .quad c263_n0, c263_n1, c263_n2, c263_n3, c263_n4, c263_n5, c263_n6
    .quad c263_n7, c263_n8, c263_n9, c263_n10, c263_n11, c263_n12, c263_n13
    .quad c263_n14, c263_n15, c263_n16, c263_n17, c263_n18, c263_n19, c263_n20
    .quad c263_n21, c263_n22, c263_n23, c263_n24, c263_n25, c263_n26, c263_n27
    .quad c263_n28, c263_n29

.align 4
c263_kinds:
    .long C263_BIOME, C263_BLOCK, C263_BLOCK, C263_BLOCK, C263_BLOCK, C263_BLOCK
    .long C263_BLOCK, C263_BLOCK, C263_BLOCK, C263_BLOCK, C263_BLOCK, C263_BLOCK
    .long C263_BLOCK, C263_BLOCK, C263_BLOCK, C263_BLOCK, C263_BLOCK, C263_BLOCK
    .long C263_BLOCK, C263_BLOCK, C263_BLOCK, C263_STRUCT, C263_BLOCK, C263_BLOCK
    .long C263_BLOCK, C263_BLOCK, C263_BLOCK, C263_BLOCK, C263_ITEM_FAMILY, C263_ITEM_FAMILY

# 18 Abandoned Camp biome variants (official 26.3 release notes)
c263_camp_b0:  .asciz "meadow"
c263_camp_b1:  .asciz "cherry_grove"
c263_camp_b2:  .asciz "forest"
c263_camp_b3:  .asciz "birch_forest"
c263_camp_b4:  .asciz "old_growth_birch_forest"
c263_camp_b5:  .asciz "flower_forest"
c263_camp_b6:  .asciz "windswept_forest"
c263_camp_b7:  .asciz "dappled_forest"
c263_camp_b8:  .asciz "taiga"
c263_camp_b9:  .asciz "snowy_taiga"
c263_camp_b10: .asciz "old_growth_spruce_taiga"
c263_camp_b11: .asciz "old_growth_pine_taiga"
c263_camp_b12: .asciz "sparse_jungle"
c263_camp_b13: .asciz "bamboo_jungle"
c263_camp_b14: .asciz "swamp"
c263_camp_b15: .asciz "savanna"
c263_camp_b16: .asciz "wooded_badlands"
c263_camp_b17: .asciz "pale_garden"
.align 8
c263_camp_biomes:
    .quad c263_camp_b0, c263_camp_b1, c263_camp_b2, c263_camp_b3, c263_camp_b4
    .quad c263_camp_b5, c263_camp_b6, c263_camp_b7, c263_camp_b8, c263_camp_b9
    .quad c263_camp_b10, c263_camp_b11, c263_camp_b12, c263_camp_b13
    .quad c263_camp_b14, c263_camp_b15, c263_camp_b16, c263_camp_b17

# 16 Explorer Maps in 26.3 (official item sprites)
c263_map_0:  .asciz "abandoned_camp_map"
c263_map_1:  .asciz "buried_ancient_city_map"
c263_map_2:  .asciz "buried_mineshaft_map"
c263_map_3:  .asciz "buried_treasure_map"
c263_map_4:  .asciz "buried_trial_chambers_map"
c263_map_5:  .asciz "desert_pyramid_map"
c263_map_6:  .asciz "desert_village_map"
c263_map_7:  .asciz "jungle_pyramid_map"
c263_map_8:  .asciz "ocean_monument_map"
c263_map_9:  .asciz "plains_village_map"
c263_map_10: .asciz "savanna_village_map"
c263_map_11: .asciz "snowy_village_map"
c263_map_12: .asciz "swamp_hut_map"
c263_map_13: .asciz "taiga_village_map"
c263_map_14: .asciz "warm_ocean_ruins_map"
c263_map_15: .asciz "woodland_mansion_map"
.align 8
c263_explorer_maps:
    .quad c263_map_0, c263_map_1, c263_map_2, c263_map_3, c263_map_4
    .quad c263_map_5, c263_map_6, c263_map_7, c263_map_8, c263_map_9
    .quad c263_map_10, c263_map_11, c263_map_12, c263_map_13
    .quad c263_map_14, c263_map_15

.section .text

.global c263_count
.type c263_count, @function
c263_count:
    mov     eax, C263_COUNT
    ret

.global c263_name
.type c263_name, @function
c263_name:
    cmp     edi, C263_COUNT
    jae     .Lc263_name_null
    lea     rax, [rip + c263_names]
    mov     rax, qword ptr [rax + rdi*8]
    ret
.Lc263_name_null:
    xor     eax, eax
    ret

.global c263_kind
.type c263_kind, @function
c263_kind:
    cmp     edi, C263_COUNT
    jae     .Lc263_kind_bad
    lea     rax, [rip + c263_kinds]
    mov     eax, dword ptr [rax + rdi*4]
    ret
.Lc263_kind_bad:
    mov     eax, -1
    ret

.global c263_find
.type c263_find, @function
c263_find:
    test    rdi, rdi
    jz      .Lc263_find_bad
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    xor     r12d, r12d
.Lc263_find_loop:
    cmp     r12d, C263_COUNT
    jae     .Lc263_find_miss
    lea     rax, [rip + c263_names]
    mov     r13, qword ptr [rax + r12*8]
    mov     rdi, rbx
    mov     rsi, r13
    call    rt_strcmp
    test    eax, eax
    jz      .Lc263_find_hit
    inc     r12d
    jmp     .Lc263_find_loop
.Lc263_find_hit:
    mov     eax, r12d
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lc263_find_miss:
    mov     eax, -1
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lc263_find_bad:
    mov     eax, -1
    ret

# Poplar sapling grows into a random one of the 3 leaf variants
.global c263_poplar_sapling_variant
.type c263_poplar_sapling_variant, @function
c263_poplar_sapling_variant:
    mov     eax, edi
    cdq
    mov     ecx, 3
    idiv    ecx
    mov     eax, edx
    test    eax, eax
    jns     .Lc263_psv_ret
    add     eax, 3
.Lc263_psv_ret:
    ret

.global c263_poplar_leaf_block
.type c263_poplar_leaf_block, @function
c263_poplar_leaf_block:
    cmp     edi, 3
    jae     .Lc263_plb_bad
    lea     eax, [rdi + 16]
    ret
.Lc263_plb_bad:
    mov     eax, -1
    ret

# Shelf Mushroom: small -> large with bone meal; large stays large
.global c263_shelf_mushroom_bonemeal
.type c263_shelf_mushroom_bonemeal, @function
c263_shelf_mushroom_bonemeal:
    cmp     edi, 1
    ja      .Lc263_smb_bad
    mov     eax, 1
    ret
.Lc263_smb_bad:
    mov     eax, -1
    ret

# Shelf Mushroom drops: small 1, large 2
.global c263_shelf_mushroom_drops
.type c263_shelf_mushroom_drops, @function
c263_shelf_mushroom_drops:
    cmp     edi, 1
    ja      .Lc263_smd_bad
    lea     eax, [rdi + 1]
    ret
.Lc263_smd_bad:
    xor     eax, eax
    ret

.global c263_cushion_color_valid
.type c263_cushion_color_valid, @function
c263_cushion_color_valid:
    xor     eax, eax
    cmp     edi, 15
    setbe   al
    ret

# 3 Wool Slabs of the same color -> 1 Cushion
.global c263_cushion_craft_count
.type c263_cushion_craft_count, @function
c263_cushion_craft_count:
    xor     eax, eax
    test    esi, esi
    jz      .Lc263_ccc_ret
    cmp     edi, 3
    jb      .Lc263_ccc_ret
    mov     eax, edi
    xor     edx, edx
    mov     ecx, 3
    div     ecx
.Lc263_ccc_ret:
    ret

# Cushion may be placed only on a flat supported surface without another cushion
.global c263_cushion_can_place
.type c263_cushion_can_place, @function
c263_cushion_can_place:
    xor     eax, eax
    test    edi, edi
    jz      .Lc263_ccp_ret
    test    esi, esi
    jz      .Lc263_ccp_ret
    test    edx, edx
    jnz     .Lc263_ccp_ret
    mov     eax, 1
.Lc263_ccp_ret:
    ret

.global c263_cushion_piston_pushable
.type c263_cushion_piston_pushable, @function
c263_cushion_piston_pushable:
    xor     eax, eax
    ret

.global c263_cushion_break_on_support_removed
.type c263_cushion_break_on_support_removed, @function
c263_cushion_break_on_support_removed:
    mov     eax, 1
    ret

# 3 Hay Bales -> 4 Straw Beds
.global c263_straw_bed_craft_count
.type c263_straw_bed_craft_count, @function
c263_straw_bed_craft_count:
    xor     eax, eax
    cmp     edi, 3
    jb      .Lc263_sbc_ret
    mov     eax, edi
    xor     edx, edx
    mov     ecx, 3
    div     ecx
    shl     eax, 2
.Lc263_sbc_ret:
    ret

# Straw Bed use: overworld only, single use, destroys bed, never sets spawn
.global c263_straw_bed_use
.type c263_straw_bed_use, @function
c263_straw_bed_use:
    test    edi, edi
    jnz     .Lc263_sbu_bad_dim
    test    esi, esi
    jnz     .Lc263_sbu_used
    mov     eax, 1
    ret
.Lc263_sbu_used:
    xor     eax, eax
    ret
.Lc263_sbu_bad_dim:
    mov     eax, -1
    ret

.global c263_straw_bed_sets_spawn
.type c263_straw_bed_sets_spawn, @function
c263_straw_bed_sets_spawn:
    xor     eax, eax
    ret

# 6 blocks -> 4 stairs; 3 blocks -> 6 slabs (all 16 wool/concrete colors)
.global c263_stairs_craft_count
.type c263_stairs_craft_count, @function
c263_stairs_craft_count:
    xor     eax, eax
    cmp     edi, 6
    jb      .Lc263_scc_ret
    mov     eax, edi
    xor     edx, edx
    mov     ecx, 6
    div     ecx
    shl     eax, 2
.Lc263_scc_ret:
    ret

.global c263_slab_craft_count
.type c263_slab_craft_count, @function
c263_slab_craft_count:
    xor     eax, eax
    cmp     edi, 3
    jb      .Lc263_slc_ret
    mov     eax, edi
    xor     edx, edx
    mov     ecx, 3
    div     ecx
    imul    eax, 6
.Lc263_slc_ret:
    ret

.global c263_colors_count
.type c263_colors_count, @function
c263_colors_count:
    mov     eax, 16
    ret

.global c263_abandoned_camp_biome_count
.type c263_abandoned_camp_biome_count, @function
c263_abandoned_camp_biome_count:
    mov     eax, 18
    ret

.global c263_abandoned_camp_biome
.type c263_abandoned_camp_biome, @function
c263_abandoned_camp_biome:
    cmp     edi, 18
    jae     .Lc263_cb_bad
    lea     rax, [rip + c263_camp_biomes]
    mov     rax, qword ptr [rax + rdi*8]
    ret
.Lc263_cb_bad:
    xor     eax, eax
    ret

.global c263_explorer_map_count
.type c263_explorer_map_count, @function
c263_explorer_map_count:
    mov     eax, 16
    ret

.global c263_explorer_map_name
.type c263_explorer_map_name, @function
c263_explorer_map_name:
    cmp     edi, 16
    jae     .Lc263_em_bad
    lea     rax, [rip + c263_explorer_maps]
    mov     rax, qword ptr [rax + rdi*8]
    ret
.Lc263_em_bad:
    xor     eax, eax
    ret

# Spectator mode (3) may interact with a portal to teleport in 26.3
.global c263_spectator_portal_allowed
.type c263_spectator_portal_allowed, @function
c263_spectator_portal_allowed:
    xor     eax, eax
    cmp     edi, 3
    jne     .Lc263_spa_ret
    test    esi, esi
    jz      .Lc263_spa_ret
    mov     eax, 1
.Lc263_spa_ret:
    ret

# Honest capability probe: Gothic language pack is not shipped yet
.global c263_gothic_supported
.type c263_gothic_supported, @function
c263_gothic_supported:
    xor     eax, eax
    ret

.section .note.GNU-stack,"",@progbits
