.intel_syntax noprefix

# selftest63.asm - Slice 63: structure layout blueprints + chunk-grid placement.
# Generated test harness (hand-maintained oracle tables derived from blueprint geometry).

.macro S63_EQ32 expect, name
    movsxd  rdi, eax
    mov     rsi, \expect
    lea     rdx, [rip + \name]
    call    rt_check_eq
.endm
.macro S63_RAX_EQ expect, name
    mov     rdi, rax
    mov     rsi, \expect
    lea     rdx, [rip + \name]
    call    rt_check_eq
.endm

.section .rodata
.align 4
s63_dim_expect:
    .long 1, 1, 1, 1, 0, 1, 1, 1, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .long 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0
    .long 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .long 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
s63_biome_expect:
    .long 0, 1, 1, 1
    .long 0, 1, 1, 1
    .long 0, 1, 1, 1
    .long 0, 0, 1, 0
    .long 1, 1, 1, 1
    .long 0, 0, 0, 1
    .long 0, 1, 0, 0
    .long 0, 1, 1, 1
    .long 1, 1, 1, 1
    .long 1, 1, 1, 1
    .long 1, 0, 0, 0
    .long 1, 0, 0, 0
    .long 0, 1, 1, 1
    .long 0, 1, 1, 1
    .long 1, 1, 1, 1
    .long 0, 1, 1, 1
    .long 0, 1, 0, 0
    .long 0, 1, 1, 1
    .long 0, 1, 1, 1
    .long 0, 1, 1, 1
    .long 0, 1, 0, 0
s63_depth_expect:
    .long 0, 24, 8, 0, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0, 20, 0, 0, 20, 0, 0
s63_bp_counts:
    .long 116, 573, 37, 368, 300, 122, 217, 159, 251, 34, 351, 43, 154, 53, 86, 405, 95, 119, 348, 81, 497
s63_signatures:
    .long -2, 0, -2, 313
    .long 0, 1, 0, 326
    .long 0, 1, 0, 329
    .long 0, 8, 0, 329
    .long 0, 8, 0, 326
    .long 0, 1, 2, 0
    .long 0, 1, 0, 334
    .long 0, 0, 0, 0
    .long 0, 1, 0, 331
    .long -4, 0, 0, 334
    .long 0, 1, 0, 329
    .long 0, 1, 0, 329
    .long 0, 1, 0, 333
    .long 0, 2, 0, 331
    .long 0, 3, 0, 300
    .long 0, 1, 0, 331
    .long 0, 4, 0, 333
    .long 0, 1, 0, 329
    .long 0, 2, 0, 333
    .long 0, 2, 0, 326
    .long 0, 3, 0, 333
s63_flag_bp:
    .long 1, 0, 0, 1, 1, 0, 1, 330, 0
    .long 1, 0, 0, 1, 1, 0, 1, 333, 1
    .long 1, 0, 0, 1, 1, 0, 1, 301, 2
    .long 1, 1, 0, 1, 1, 0, 1, 301, 1
    .long 1, 1, 0, 1, 1, 0, 1, 333, 2
    .long 1, 1, 0, 1, 1, 0, 1, 329, 1
    .long 1, 2, 0, 1, 1, 0, 1, 333, 2
    .long 0, 0, 0, 0, 0, 0, 0, 0, 0
s63_n_dim_d0_s0: .asciz "dim_d0_s0"
s63_n_dim_d0_s1: .asciz "dim_d0_s1"
s63_n_dim_d0_s2: .asciz "dim_d0_s2"
s63_n_dim_d0_s3: .asciz "dim_d0_s3"
s63_n_dim_d0_s4: .asciz "dim_d0_s4"
s63_n_dim_d0_s5: .asciz "dim_d0_s5"
s63_n_dim_d0_s6: .asciz "dim_d0_s6"
s63_n_dim_d0_s7: .asciz "dim_d0_s7"
s63_n_dim_d0_s8: .asciz "dim_d0_s8"
s63_n_dim_d0_s9: .asciz "dim_d0_s9"
s63_n_dim_d0_s10: .asciz "dim_d0_s10"
s63_n_dim_d0_s11: .asciz "dim_d0_s11"
s63_n_dim_d0_s12: .asciz "dim_d0_s12"
s63_n_dim_d0_s13: .asciz "dim_d0_s13"
s63_n_dim_d0_s14: .asciz "dim_d0_s14"
s63_n_dim_d0_s15: .asciz "dim_d0_s15"
s63_n_dim_d0_s16: .asciz "dim_d0_s16"
s63_n_dim_d0_s17: .asciz "dim_d0_s17"
s63_n_dim_d0_s18: .asciz "dim_d0_s18"
s63_n_dim_d0_s19: .asciz "dim_d0_s19"
s63_n_dim_d0_s20: .asciz "dim_d0_s20"
s63_n_dim_d1_s0: .asciz "dim_d1_s0"
s63_n_dim_d1_s1: .asciz "dim_d1_s1"
s63_n_dim_d1_s2: .asciz "dim_d1_s2"
s63_n_dim_d1_s3: .asciz "dim_d1_s3"
s63_n_dim_d1_s4: .asciz "dim_d1_s4"
s63_n_dim_d1_s5: .asciz "dim_d1_s5"
s63_n_dim_d1_s6: .asciz "dim_d1_s6"
s63_n_dim_d1_s7: .asciz "dim_d1_s7"
s63_n_dim_d1_s8: .asciz "dim_d1_s8"
s63_n_dim_d1_s9: .asciz "dim_d1_s9"
s63_n_dim_d1_s10: .asciz "dim_d1_s10"
s63_n_dim_d1_s11: .asciz "dim_d1_s11"
s63_n_dim_d1_s12: .asciz "dim_d1_s12"
s63_n_dim_d1_s13: .asciz "dim_d1_s13"
s63_n_dim_d1_s14: .asciz "dim_d1_s14"
s63_n_dim_d1_s15: .asciz "dim_d1_s15"
s63_n_dim_d1_s16: .asciz "dim_d1_s16"
s63_n_dim_d1_s17: .asciz "dim_d1_s17"
s63_n_dim_d1_s18: .asciz "dim_d1_s18"
s63_n_dim_d1_s19: .asciz "dim_d1_s19"
s63_n_dim_d1_s20: .asciz "dim_d1_s20"
s63_n_dim_d2_s0: .asciz "dim_d2_s0"
s63_n_dim_d2_s1: .asciz "dim_d2_s1"
s63_n_dim_d2_s2: .asciz "dim_d2_s2"
s63_n_dim_d2_s3: .asciz "dim_d2_s3"
s63_n_dim_d2_s4: .asciz "dim_d2_s4"
s63_n_dim_d2_s5: .asciz "dim_d2_s5"
s63_n_dim_d2_s6: .asciz "dim_d2_s6"
s63_n_dim_d2_s7: .asciz "dim_d2_s7"
s63_n_dim_d2_s8: .asciz "dim_d2_s8"
s63_n_dim_d2_s9: .asciz "dim_d2_s9"
s63_n_dim_d2_s10: .asciz "dim_d2_s10"
s63_n_dim_d2_s11: .asciz "dim_d2_s11"
s63_n_dim_d2_s12: .asciz "dim_d2_s12"
s63_n_dim_d2_s13: .asciz "dim_d2_s13"
s63_n_dim_d2_s14: .asciz "dim_d2_s14"
s63_n_dim_d2_s15: .asciz "dim_d2_s15"
s63_n_dim_d2_s16: .asciz "dim_d2_s16"
s63_n_dim_d2_s17: .asciz "dim_d2_s17"
s63_n_dim_d2_s18: .asciz "dim_d2_s18"
s63_n_dim_d2_s19: .asciz "dim_d2_s19"
s63_n_dim_d2_s20: .asciz "dim_d2_s20"
s63_n_dim_d3_s0: .asciz "dim_d3_s0"
s63_n_dim_d3_s1: .asciz "dim_d3_s1"
s63_n_dim_d3_s2: .asciz "dim_d3_s2"
s63_n_dim_d3_s3: .asciz "dim_d3_s3"
s63_n_dim_d3_s4: .asciz "dim_d3_s4"
s63_n_dim_d3_s5: .asciz "dim_d3_s5"
s63_n_dim_d3_s6: .asciz "dim_d3_s6"
s63_n_dim_d3_s7: .asciz "dim_d3_s7"
s63_n_dim_d3_s8: .asciz "dim_d3_s8"
s63_n_dim_d3_s9: .asciz "dim_d3_s9"
s63_n_dim_d3_s10: .asciz "dim_d3_s10"
s63_n_dim_d3_s11: .asciz "dim_d3_s11"
s63_n_dim_d3_s12: .asciz "dim_d3_s12"
s63_n_dim_d3_s13: .asciz "dim_d3_s13"
s63_n_dim_d3_s14: .asciz "dim_d3_s14"
s63_n_dim_d3_s15: .asciz "dim_d3_s15"
s63_n_dim_d3_s16: .asciz "dim_d3_s16"
s63_n_dim_d3_s17: .asciz "dim_d3_s17"
s63_n_dim_d3_s18: .asciz "dim_d3_s18"
s63_n_dim_d3_s19: .asciz "dim_d3_s19"
s63_n_dim_d3_s20: .asciz "dim_d3_s20"
s63_n_biome_s0_b0: .asciz "biome_s0_b0"
s63_n_biome_s0_b1: .asciz "biome_s0_b1"
s63_n_biome_s0_b2: .asciz "biome_s0_b2"
s63_n_biome_s0_b3: .asciz "biome_s0_b3"
s63_n_biome_s1_b0: .asciz "biome_s1_b0"
s63_n_biome_s1_b1: .asciz "biome_s1_b1"
s63_n_biome_s1_b2: .asciz "biome_s1_b2"
s63_n_biome_s1_b3: .asciz "biome_s1_b3"
s63_n_biome_s2_b0: .asciz "biome_s2_b0"
s63_n_biome_s2_b1: .asciz "biome_s2_b1"
s63_n_biome_s2_b2: .asciz "biome_s2_b2"
s63_n_biome_s2_b3: .asciz "biome_s2_b3"
s63_n_biome_s3_b0: .asciz "biome_s3_b0"
s63_n_biome_s3_b1: .asciz "biome_s3_b1"
s63_n_biome_s3_b2: .asciz "biome_s3_b2"
s63_n_biome_s3_b3: .asciz "biome_s3_b3"
s63_n_biome_s4_b0: .asciz "biome_s4_b0"
s63_n_biome_s4_b1: .asciz "biome_s4_b1"
s63_n_biome_s4_b2: .asciz "biome_s4_b2"
s63_n_biome_s4_b3: .asciz "biome_s4_b3"
s63_n_biome_s5_b0: .asciz "biome_s5_b0"
s63_n_biome_s5_b1: .asciz "biome_s5_b1"
s63_n_biome_s5_b2: .asciz "biome_s5_b2"
s63_n_biome_s5_b3: .asciz "biome_s5_b3"
s63_n_biome_s6_b0: .asciz "biome_s6_b0"
s63_n_biome_s6_b1: .asciz "biome_s6_b1"
s63_n_biome_s6_b2: .asciz "biome_s6_b2"
s63_n_biome_s6_b3: .asciz "biome_s6_b3"
s63_n_biome_s7_b0: .asciz "biome_s7_b0"
s63_n_biome_s7_b1: .asciz "biome_s7_b1"
s63_n_biome_s7_b2: .asciz "biome_s7_b2"
s63_n_biome_s7_b3: .asciz "biome_s7_b3"
s63_n_biome_s8_b0: .asciz "biome_s8_b0"
s63_n_biome_s8_b1: .asciz "biome_s8_b1"
s63_n_biome_s8_b2: .asciz "biome_s8_b2"
s63_n_biome_s8_b3: .asciz "biome_s8_b3"
s63_n_biome_s9_b0: .asciz "biome_s9_b0"
s63_n_biome_s9_b1: .asciz "biome_s9_b1"
s63_n_biome_s9_b2: .asciz "biome_s9_b2"
s63_n_biome_s9_b3: .asciz "biome_s9_b3"
s63_n_biome_s10_b0: .asciz "biome_s10_b0"
s63_n_biome_s10_b1: .asciz "biome_s10_b1"
s63_n_biome_s10_b2: .asciz "biome_s10_b2"
s63_n_biome_s10_b3: .asciz "biome_s10_b3"
s63_n_biome_s11_b0: .asciz "biome_s11_b0"
s63_n_biome_s11_b1: .asciz "biome_s11_b1"
s63_n_biome_s11_b2: .asciz "biome_s11_b2"
s63_n_biome_s11_b3: .asciz "biome_s11_b3"
s63_n_biome_s12_b0: .asciz "biome_s12_b0"
s63_n_biome_s12_b1: .asciz "biome_s12_b1"
s63_n_biome_s12_b2: .asciz "biome_s12_b2"
s63_n_biome_s12_b3: .asciz "biome_s12_b3"
s63_n_biome_s13_b0: .asciz "biome_s13_b0"
s63_n_biome_s13_b1: .asciz "biome_s13_b1"
s63_n_biome_s13_b2: .asciz "biome_s13_b2"
s63_n_biome_s13_b3: .asciz "biome_s13_b3"
s63_n_biome_s14_b0: .asciz "biome_s14_b0"
s63_n_biome_s14_b1: .asciz "biome_s14_b1"
s63_n_biome_s14_b2: .asciz "biome_s14_b2"
s63_n_biome_s14_b3: .asciz "biome_s14_b3"
s63_n_biome_s15_b0: .asciz "biome_s15_b0"
s63_n_biome_s15_b1: .asciz "biome_s15_b1"
s63_n_biome_s15_b2: .asciz "biome_s15_b2"
s63_n_biome_s15_b3: .asciz "biome_s15_b3"
s63_n_biome_s16_b0: .asciz "biome_s16_b0"
s63_n_biome_s16_b1: .asciz "biome_s16_b1"
s63_n_biome_s16_b2: .asciz "biome_s16_b2"
s63_n_biome_s16_b3: .asciz "biome_s16_b3"
s63_n_biome_s17_b0: .asciz "biome_s17_b0"
s63_n_biome_s17_b1: .asciz "biome_s17_b1"
s63_n_biome_s17_b2: .asciz "biome_s17_b2"
s63_n_biome_s17_b3: .asciz "biome_s17_b3"
s63_n_biome_s18_b0: .asciz "biome_s18_b0"
s63_n_biome_s18_b1: .asciz "biome_s18_b1"
s63_n_biome_s18_b2: .asciz "biome_s18_b2"
s63_n_biome_s18_b3: .asciz "biome_s18_b3"
s63_n_biome_s19_b0: .asciz "biome_s19_b0"
s63_n_biome_s19_b1: .asciz "biome_s19_b1"
s63_n_biome_s19_b2: .asciz "biome_s19_b2"
s63_n_biome_s19_b3: .asciz "biome_s19_b3"
s63_n_biome_s20_b0: .asciz "biome_s20_b0"
s63_n_biome_s20_b1: .asciz "biome_s20_b1"
s63_n_biome_s20_b2: .asciz "biome_s20_b2"
s63_n_biome_s20_b3: .asciz "biome_s20_b3"
s63_n_depth_s0: .asciz "depth_s0"
s63_n_depth_s1: .asciz "depth_s1"
s63_n_depth_s2: .asciz "depth_s2"
s63_n_depth_s3: .asciz "depth_s3"
s63_n_depth_s4: .asciz "depth_s4"
s63_n_depth_s5: .asciz "depth_s5"
s63_n_depth_s6: .asciz "depth_s6"
s63_n_depth_s7: .asciz "depth_s7"
s63_n_depth_s8: .asciz "depth_s8"
s63_n_depth_s9: .asciz "depth_s9"
s63_n_depth_s10: .asciz "depth_s10"
s63_n_depth_s11: .asciz "depth_s11"
s63_n_depth_s12: .asciz "depth_s12"
s63_n_depth_s13: .asciz "depth_s13"
s63_n_depth_s14: .asciz "depth_s14"
s63_n_depth_s15: .asciz "depth_s15"
s63_n_depth_s16: .asciz "depth_s16"
s63_n_depth_s17: .asciz "depth_s17"
s63_n_depth_s18: .asciz "depth_s18"
s63_n_depth_s19: .asciz "depth_s19"
s63_n_depth_s20: .asciz "depth_s20"
s63_n_bp_count: .asciz "bp_count"
s63_n_bp_sig_0: .asciz "bp_sig_0"
s63_n_bp_sig_1: .asciz "bp_sig_1"
s63_n_bp_sig_2: .asciz "bp_sig_2"
s63_n_bp_sig_3: .asciz "bp_sig_3"
s63_n_bp_sig_4: .asciz "bp_sig_4"
s63_n_bp_sig_5: .asciz "bp_sig_5"
s63_n_bp_sig_6: .asciz "bp_sig_6"
s63_n_bp_sig_7: .asciz "bp_sig_7"
s63_n_bp_sig_8: .asciz "bp_sig_8"
s63_n_bp_sig_9: .asciz "bp_sig_9"
s63_n_bp_sig_10: .asciz "bp_sig_10"
s63_n_bp_sig_11: .asciz "bp_sig_11"
s63_n_bp_sig_12: .asciz "bp_sig_12"
s63_n_bp_sig_13: .asciz "bp_sig_13"
s63_n_bp_sig_14: .asciz "bp_sig_14"
s63_n_bp_sig_15: .asciz "bp_sig_15"
s63_n_bp_sig_16: .asciz "bp_sig_16"
s63_n_bp_sig_17: .asciz "bp_sig_17"
s63_n_bp_sig_18: .asciz "bp_sig_18"
s63_n_bp_sig_19: .asciz "bp_sig_19"
s63_n_bp_sig_20: .asciz "bp_sig_20"
s63_n_bp_ptr_bad: .asciz "bp_ptr_bad"
s63_n_bp_bad_set: .asciz "bp_bad_set"
s63_n_bp_bad_grid: .asciz "bp_bad_grid"
s63_n_bp_flags_count: .asciz "bp_flags_count"
s63_n_bp_flag0: .asciz "bp_flag0"
s63_n_bp_flag1: .asciz "bp_flag1"
s63_n_bp_flag2: .asciz "bp_flag2"
s63_n_ground_100: .asciz "ground_100"
s63_n_ground_empty: .asciz "ground_empty"
s63_n_ground_badx: .asciz "ground_badx"
s63_n_ready0: .asciz "ready0"
s63_n_ring_count: .asciz "ring_count"
s63_n_ready63: .asciz "ready63"
s63_n_ready64: .asciz "ready64"
s63_n_mask_consistency: .asciz "mask_consistency"
s63_n_mask_any: .asciz "mask_any"
s63_n_mask_dimbad1: .asciz "mask_dimbad1"
s63_n_mask_dimbad3: .asciz "mask_dimbad3"
s63_n_mask_dim1_subset: .asciz "mask_dim1_subset"
s63_n_mask_dim2_subset: .asciz "mask_dim2_subset"
s63_n_find_village: .asciz "find_village"
s63_n_place_ok: .asciz "place_ok"
s63_n_place_nonair: .asciz "place_nonair"
s63_n_v_floor: .asciz "v_floor"
s63_n_v_beacon: .asciz "v_beacon"
s63_n_v_roof: .asciz "v_roof"
s63_n_place_bad_grid: .asciz "place_bad_grid"
s63_n_sh_ready0: .asciz "sh_ready0"
s63_n_sh_find_ring: .asciz "sh_find_ring"
s63_n_sh_place_ok: .asciz "sh_place_ok"
s63_n_sh_ready1: .asciz "sh_ready1"
s63_n_sh_mask_bit: .asciz "sh_mask_bit"
s63_n_sh_frame: .asciz "sh_frame"
s63_n_sh_portal: .asciz "sh_portal"
s63_n_final: .asciz "final"
bp_ptr_bad: .asciz "s63_n_bp_ptr_bad"
bp_bad_set: .asciz "s63_n_bp_bad_set"
bp_bad_grid: .asciz "s63_n_bp_bad_grid"
bp_flags_count: .asciz "s63_n_bp_flags_count"
bp_flag0: .asciz "s63_n_bp_flag0"
bp_flag1: .asciz "s63_n_bp_flag1"
bp_flag2: .asciz "s63_n_bp_flag2"
ground_100: .asciz "s63_n_ground_100"
ground_empty: .asciz "s63_n_ground_empty"
ground_badx: .asciz "s63_n_ground_badx"
ready0: .asciz "s63_n_ready0"
ring_count: .asciz "s63_n_ring_count"
ready63: .asciz "s63_n_ready63"
ready64: .asciz "s63_n_ready64"
mask_consistency: .asciz "s63_n_mask_consistency"
mask_any: .asciz "s63_n_mask_any"
mask_dimbad1: .asciz "s63_n_mask_dimbad1"
mask_dimbad3: .asciz "s63_n_mask_dimbad3"
mask_dim1_subset: .asciz "s63_n_mask_dim1_subset"
mask_dim2_subset: .asciz "s63_n_mask_dim2_subset"
find_village: .asciz "s63_n_find_village"
place_ok: .asciz "s63_n_place_ok"
place_nonair: .asciz "s63_n_place_nonair"
v_floor: .asciz "s63_n_v_floor"
v_beacon: .asciz "s63_n_v_beacon"
v_roof: .asciz "s63_n_v_roof"
place_bad_grid: .asciz "s63_n_place_bad_grid"
sh_ready0: .asciz "s63_n_sh_ready0"
sh_find_ring: .asciz "s63_n_sh_find_ring"
sh_place_ok: .asciz "s63_n_sh_place_ok"
sh_ready1: .asciz "s63_n_sh_ready1"
sh_mask_bit: .asciz "s63_n_sh_mask_bit"
sh_frame: .asciz "s63_n_sh_frame"
sh_portal: .asciz "s63_n_sh_portal"
final: .asciz "s63_n_final"

.section .text
.global selftest63_main
.type selftest63_main, @function
selftest63_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 104
    # locals: 0 grid, 8 gen, 16 cx, 20 cz, 24 mask, 28 found, 32 nonair_before,
    # 36 nonair_after, 40 biome, 44 idx, 48 out_xy[2], 56 temp
    mov     edi, 0
    mov     esi, 0
    call    sl_dim_allows
    S63_EQ32 1, s63_n_dim_d0_s0
    mov     edi, 1
    mov     esi, 0
    call    sl_dim_allows
    S63_EQ32 1, s63_n_dim_d0_s1
    mov     edi, 2
    mov     esi, 0
    call    sl_dim_allows
    S63_EQ32 1, s63_n_dim_d0_s2
    mov     edi, 3
    mov     esi, 0
    call    sl_dim_allows
    S63_EQ32 1, s63_n_dim_d0_s3
    mov     edi, 4
    mov     esi, 0
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d0_s4
    mov     edi, 5
    mov     esi, 0
    call    sl_dim_allows
    S63_EQ32 1, s63_n_dim_d0_s5
    mov     edi, 6
    mov     esi, 0
    call    sl_dim_allows
    S63_EQ32 1, s63_n_dim_d0_s6
    mov     edi, 7
    mov     esi, 0
    call    sl_dim_allows
    S63_EQ32 1, s63_n_dim_d0_s7
    mov     edi, 8
    mov     esi, 0
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d0_s8
    mov     edi, 9
    mov     esi, 0
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d0_s9
    mov     edi, 10
    mov     esi, 0
    call    sl_dim_allows
    S63_EQ32 1, s63_n_dim_d0_s10
    mov     edi, 11
    mov     esi, 0
    call    sl_dim_allows
    S63_EQ32 1, s63_n_dim_d0_s11
    mov     edi, 12
    mov     esi, 0
    call    sl_dim_allows
    S63_EQ32 1, s63_n_dim_d0_s12
    mov     edi, 13
    mov     esi, 0
    call    sl_dim_allows
    S63_EQ32 1, s63_n_dim_d0_s13
    mov     edi, 14
    mov     esi, 0
    call    sl_dim_allows
    S63_EQ32 1, s63_n_dim_d0_s14
    mov     edi, 15
    mov     esi, 0
    call    sl_dim_allows
    S63_EQ32 1, s63_n_dim_d0_s15
    mov     edi, 16
    mov     esi, 0
    call    sl_dim_allows
    S63_EQ32 1, s63_n_dim_d0_s16
    mov     edi, 17
    mov     esi, 0
    call    sl_dim_allows
    S63_EQ32 1, s63_n_dim_d0_s17
    mov     edi, 18
    mov     esi, 0
    call    sl_dim_allows
    S63_EQ32 1, s63_n_dim_d0_s18
    mov     edi, 19
    mov     esi, 0
    call    sl_dim_allows
    S63_EQ32 1, s63_n_dim_d0_s19
    mov     edi, 20
    mov     esi, 0
    call    sl_dim_allows
    S63_EQ32 1, s63_n_dim_d0_s20
    mov     edi, 0
    mov     esi, 1
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d1_s0
    mov     edi, 1
    mov     esi, 1
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d1_s1
    mov     edi, 2
    mov     esi, 1
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d1_s2
    mov     edi, 3
    mov     esi, 1
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d1_s3
    mov     edi, 4
    mov     esi, 1
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d1_s4
    mov     edi, 5
    mov     esi, 1
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d1_s5
    mov     edi, 6
    mov     esi, 1
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d1_s6
    mov     edi, 7
    mov     esi, 1
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d1_s7
    mov     edi, 8
    mov     esi, 1
    call    sl_dim_allows
    S63_EQ32 1, s63_n_dim_d1_s8
    mov     edi, 9
    mov     esi, 1
    call    sl_dim_allows
    S63_EQ32 1, s63_n_dim_d1_s9
    mov     edi, 10
    mov     esi, 1
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d1_s10
    mov     edi, 11
    mov     esi, 1
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d1_s11
    mov     edi, 12
    mov     esi, 1
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d1_s12
    mov     edi, 13
    mov     esi, 1
    call    sl_dim_allows
    S63_EQ32 1, s63_n_dim_d1_s13
    mov     edi, 14
    mov     esi, 1
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d1_s14
    mov     edi, 15
    mov     esi, 1
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d1_s15
    mov     edi, 16
    mov     esi, 1
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d1_s16
    mov     edi, 17
    mov     esi, 1
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d1_s17
    mov     edi, 18
    mov     esi, 1
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d1_s18
    mov     edi, 19
    mov     esi, 1
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d1_s19
    mov     edi, 20
    mov     esi, 1
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d1_s20
    mov     edi, 0
    mov     esi, 2
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d2_s0
    mov     edi, 1
    mov     esi, 2
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d2_s1
    mov     edi, 2
    mov     esi, 2
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d2_s2
    mov     edi, 3
    mov     esi, 2
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d2_s3
    mov     edi, 4
    mov     esi, 2
    call    sl_dim_allows
    S63_EQ32 1, s63_n_dim_d2_s4
    mov     edi, 5
    mov     esi, 2
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d2_s5
    mov     edi, 6
    mov     esi, 2
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d2_s6
    mov     edi, 7
    mov     esi, 2
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d2_s7
    mov     edi, 8
    mov     esi, 2
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d2_s8
    mov     edi, 9
    mov     esi, 2
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d2_s9
    mov     edi, 10
    mov     esi, 2
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d2_s10
    mov     edi, 11
    mov     esi, 2
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d2_s11
    mov     edi, 12
    mov     esi, 2
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d2_s12
    mov     edi, 13
    mov     esi, 2
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d2_s13
    mov     edi, 14
    mov     esi, 2
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d2_s14
    mov     edi, 15
    mov     esi, 2
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d2_s15
    mov     edi, 16
    mov     esi, 2
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d2_s16
    mov     edi, 17
    mov     esi, 2
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d2_s17
    mov     edi, 18
    mov     esi, 2
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d2_s18
    mov     edi, 19
    mov     esi, 2
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d2_s19
    mov     edi, 20
    mov     esi, 2
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d2_s20
    mov     edi, 0
    mov     esi, 3
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d3_s0
    mov     edi, 1
    mov     esi, 3
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d3_s1
    mov     edi, 2
    mov     esi, 3
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d3_s2
    mov     edi, 3
    mov     esi, 3
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d3_s3
    mov     edi, 4
    mov     esi, 3
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d3_s4
    mov     edi, 5
    mov     esi, 3
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d3_s5
    mov     edi, 6
    mov     esi, 3
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d3_s6
    mov     edi, 7
    mov     esi, 3
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d3_s7
    mov     edi, 8
    mov     esi, 3
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d3_s8
    mov     edi, 9
    mov     esi, 3
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d3_s9
    mov     edi, 10
    mov     esi, 3
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d3_s10
    mov     edi, 11
    mov     esi, 3
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d3_s11
    mov     edi, 12
    mov     esi, 3
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d3_s12
    mov     edi, 13
    mov     esi, 3
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d3_s13
    mov     edi, 14
    mov     esi, 3
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d3_s14
    mov     edi, 15
    mov     esi, 3
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d3_s15
    mov     edi, 16
    mov     esi, 3
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d3_s16
    mov     edi, 17
    mov     esi, 3
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d3_s17
    mov     edi, 18
    mov     esi, 3
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d3_s18
    mov     edi, 19
    mov     esi, 3
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d3_s19
    mov     edi, 20
    mov     esi, 3
    call    sl_dim_allows
    S63_EQ32 0, s63_n_dim_d3_s20
    mov     edi, 0
    mov     esi, 0
    call    sl_biome_allows
    S63_EQ32 0, s63_n_biome_s0_b0
    mov     edi, 0
    mov     esi, 1
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s0_b1
    mov     edi, 0
    mov     esi, 2
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s0_b2
    mov     edi, 0
    mov     esi, 3
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s0_b3
    mov     edi, 1
    mov     esi, 0
    call    sl_biome_allows
    S63_EQ32 0, s63_n_biome_s1_b0
    mov     edi, 1
    mov     esi, 1
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s1_b1
    mov     edi, 1
    mov     esi, 2
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s1_b2
    mov     edi, 1
    mov     esi, 3
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s1_b3
    mov     edi, 2
    mov     esi, 0
    call    sl_biome_allows
    S63_EQ32 0, s63_n_biome_s2_b0
    mov     edi, 2
    mov     esi, 1
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s2_b1
    mov     edi, 2
    mov     esi, 2
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s2_b2
    mov     edi, 2
    mov     esi, 3
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s2_b3
    mov     edi, 3
    mov     esi, 0
    call    sl_biome_allows
    S63_EQ32 0, s63_n_biome_s3_b0
    mov     edi, 3
    mov     esi, 1
    call    sl_biome_allows
    S63_EQ32 0, s63_n_biome_s3_b1
    mov     edi, 3
    mov     esi, 2
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s3_b2
    mov     edi, 3
    mov     esi, 3
    call    sl_biome_allows
    S63_EQ32 0, s63_n_biome_s3_b3
    mov     edi, 4
    mov     esi, 0
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s4_b0
    mov     edi, 4
    mov     esi, 1
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s4_b1
    mov     edi, 4
    mov     esi, 2
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s4_b2
    mov     edi, 4
    mov     esi, 3
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s4_b3
    mov     edi, 5
    mov     esi, 0
    call    sl_biome_allows
    S63_EQ32 0, s63_n_biome_s5_b0
    mov     edi, 5
    mov     esi, 1
    call    sl_biome_allows
    S63_EQ32 0, s63_n_biome_s5_b1
    mov     edi, 5
    mov     esi, 2
    call    sl_biome_allows
    S63_EQ32 0, s63_n_biome_s5_b2
    mov     edi, 5
    mov     esi, 3
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s5_b3
    mov     edi, 6
    mov     esi, 0
    call    sl_biome_allows
    S63_EQ32 0, s63_n_biome_s6_b0
    mov     edi, 6
    mov     esi, 1
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s6_b1
    mov     edi, 6
    mov     esi, 2
    call    sl_biome_allows
    S63_EQ32 0, s63_n_biome_s6_b2
    mov     edi, 6
    mov     esi, 3
    call    sl_biome_allows
    S63_EQ32 0, s63_n_biome_s6_b3
    mov     edi, 7
    mov     esi, 0
    call    sl_biome_allows
    S63_EQ32 0, s63_n_biome_s7_b0
    mov     edi, 7
    mov     esi, 1
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s7_b1
    mov     edi, 7
    mov     esi, 2
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s7_b2
    mov     edi, 7
    mov     esi, 3
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s7_b3
    mov     edi, 8
    mov     esi, 0
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s8_b0
    mov     edi, 8
    mov     esi, 1
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s8_b1
    mov     edi, 8
    mov     esi, 2
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s8_b2
    mov     edi, 8
    mov     esi, 3
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s8_b3
    mov     edi, 9
    mov     esi, 0
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s9_b0
    mov     edi, 9
    mov     esi, 1
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s9_b1
    mov     edi, 9
    mov     esi, 2
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s9_b2
    mov     edi, 9
    mov     esi, 3
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s9_b3
    mov     edi, 10
    mov     esi, 0
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s10_b0
    mov     edi, 10
    mov     esi, 1
    call    sl_biome_allows
    S63_EQ32 0, s63_n_biome_s10_b1
    mov     edi, 10
    mov     esi, 2
    call    sl_biome_allows
    S63_EQ32 0, s63_n_biome_s10_b2
    mov     edi, 10
    mov     esi, 3
    call    sl_biome_allows
    S63_EQ32 0, s63_n_biome_s10_b3
    mov     edi, 11
    mov     esi, 0
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s11_b0
    mov     edi, 11
    mov     esi, 1
    call    sl_biome_allows
    S63_EQ32 0, s63_n_biome_s11_b1
    mov     edi, 11
    mov     esi, 2
    call    sl_biome_allows
    S63_EQ32 0, s63_n_biome_s11_b2
    mov     edi, 11
    mov     esi, 3
    call    sl_biome_allows
    S63_EQ32 0, s63_n_biome_s11_b3
    mov     edi, 12
    mov     esi, 0
    call    sl_biome_allows
    S63_EQ32 0, s63_n_biome_s12_b0
    mov     edi, 12
    mov     esi, 1
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s12_b1
    mov     edi, 12
    mov     esi, 2
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s12_b2
    mov     edi, 12
    mov     esi, 3
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s12_b3
    mov     edi, 13
    mov     esi, 0
    call    sl_biome_allows
    S63_EQ32 0, s63_n_biome_s13_b0
    mov     edi, 13
    mov     esi, 1
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s13_b1
    mov     edi, 13
    mov     esi, 2
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s13_b2
    mov     edi, 13
    mov     esi, 3
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s13_b3
    mov     edi, 14
    mov     esi, 0
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s14_b0
    mov     edi, 14
    mov     esi, 1
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s14_b1
    mov     edi, 14
    mov     esi, 2
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s14_b2
    mov     edi, 14
    mov     esi, 3
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s14_b3
    mov     edi, 15
    mov     esi, 0
    call    sl_biome_allows
    S63_EQ32 0, s63_n_biome_s15_b0
    mov     edi, 15
    mov     esi, 1
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s15_b1
    mov     edi, 15
    mov     esi, 2
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s15_b2
    mov     edi, 15
    mov     esi, 3
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s15_b3
    mov     edi, 16
    mov     esi, 0
    call    sl_biome_allows
    S63_EQ32 0, s63_n_biome_s16_b0
    mov     edi, 16
    mov     esi, 1
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s16_b1
    mov     edi, 16
    mov     esi, 2
    call    sl_biome_allows
    S63_EQ32 0, s63_n_biome_s16_b2
    mov     edi, 16
    mov     esi, 3
    call    sl_biome_allows
    S63_EQ32 0, s63_n_biome_s16_b3
    mov     edi, 17
    mov     esi, 0
    call    sl_biome_allows
    S63_EQ32 0, s63_n_biome_s17_b0
    mov     edi, 17
    mov     esi, 1
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s17_b1
    mov     edi, 17
    mov     esi, 2
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s17_b2
    mov     edi, 17
    mov     esi, 3
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s17_b3
    mov     edi, 18
    mov     esi, 0
    call    sl_biome_allows
    S63_EQ32 0, s63_n_biome_s18_b0
    mov     edi, 18
    mov     esi, 1
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s18_b1
    mov     edi, 18
    mov     esi, 2
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s18_b2
    mov     edi, 18
    mov     esi, 3
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s18_b3
    mov     edi, 19
    mov     esi, 0
    call    sl_biome_allows
    S63_EQ32 0, s63_n_biome_s19_b0
    mov     edi, 19
    mov     esi, 1
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s19_b1
    mov     edi, 19
    mov     esi, 2
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s19_b2
    mov     edi, 19
    mov     esi, 3
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s19_b3
    mov     edi, 20
    mov     esi, 0
    call    sl_biome_allows
    S63_EQ32 0, s63_n_biome_s20_b0
    mov     edi, 20
    mov     esi, 1
    call    sl_biome_allows
    S63_EQ32 1, s63_n_biome_s20_b1
    mov     edi, 20
    mov     esi, 2
    call    sl_biome_allows
    S63_EQ32 0, s63_n_biome_s20_b2
    mov     edi, 20
    mov     esi, 3
    call    sl_biome_allows
    S63_EQ32 0, s63_n_biome_s20_b3
    mov     edi, 0
    mov     esi, -1
    call    sl_dim_allows
    S63_EQ32 0, s63_n_mask_dimbad1
    mov     edi, 0
    mov     esi, 3
    call    sl_dim_allows
    S63_EQ32 0, s63_n_mask_dimbad3
    mov     edi, 21
    mov     esi, 1
    call    sl_biome_allows
    S63_EQ32 0, s63_n_mask_consistency
    mov     edi, 0
    call    sl_set_depth
    S63_EQ32 0, s63_n_depth_s0
    mov     edi, 1
    call    sl_set_depth
    S63_EQ32 24, s63_n_depth_s1
    mov     edi, 2
    call    sl_set_depth
    S63_EQ32 8, s63_n_depth_s2
    mov     edi, 3
    call    sl_set_depth
    S63_EQ32 0, s63_n_depth_s3
    mov     edi, 4
    call    sl_set_depth
    S63_EQ32 0, s63_n_depth_s4
    mov     edi, 5
    call    sl_set_depth
    S63_EQ32 0, s63_n_depth_s5
    mov     edi, 6
    call    sl_set_depth
    S63_EQ32 0, s63_n_depth_s6
    mov     edi, 7
    call    sl_set_depth
    S63_EQ32 14, s63_n_depth_s7
    mov     edi, 8
    call    sl_set_depth
    S63_EQ32 0, s63_n_depth_s8
    mov     edi, 9
    call    sl_set_depth
    S63_EQ32 0, s63_n_depth_s9
    mov     edi, 10
    call    sl_set_depth
    S63_EQ32 0, s63_n_depth_s10
    mov     edi, 11
    call    sl_set_depth
    S63_EQ32 0, s63_n_depth_s11
    mov     edi, 12
    call    sl_set_depth
    S63_EQ32 0, s63_n_depth_s12
    mov     edi, 13
    call    sl_set_depth
    S63_EQ32 0, s63_n_depth_s13
    mov     edi, 14
    call    sl_set_depth
    S63_EQ32 0, s63_n_depth_s14
    mov     edi, 15
    call    sl_set_depth
    S63_EQ32 20, s63_n_depth_s15
    mov     edi, 16
    call    sl_set_depth
    S63_EQ32 0, s63_n_depth_s16
    mov     edi, 17
    call    sl_set_depth
    S63_EQ32 0, s63_n_depth_s17
    mov     edi, 18
    call    sl_set_depth
    S63_EQ32 20, s63_n_depth_s18
    mov     edi, 19
    call    sl_set_depth
    S63_EQ32 0, s63_n_depth_s19
    mov     edi, 20
    call    sl_set_depth
    S63_EQ32 0, s63_n_depth_s20
    mov     edi, 21
    call    sl_set_depth
    S63_EQ32 -1, s63_n_bp_ptr_bad
    mov     edi, 0
    call    sl_blueprint_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    S63_EQ32 1, s63_n_bpptr_0
    mov     edi, 1
    call    sl_blueprint_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    S63_EQ32 1, s63_n_bpptr_1
    mov     edi, 2
    call    sl_blueprint_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    S63_EQ32 1, s63_n_bpptr_2
    mov     edi, 3
    call    sl_blueprint_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    S63_EQ32 1, s63_n_bpptr_3
    mov     edi, 4
    call    sl_blueprint_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    S63_EQ32 1, s63_n_bpptr_4
    mov     edi, 5
    call    sl_blueprint_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    S63_EQ32 1, s63_n_bpptr_5
    mov     edi, 6
    call    sl_blueprint_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    S63_EQ32 1, s63_n_bpptr_6
    mov     edi, 7
    call    sl_blueprint_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    S63_EQ32 1, s63_n_bpptr_7
    mov     edi, 8
    call    sl_blueprint_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    S63_EQ32 1, s63_n_bpptr_8
    mov     edi, 9
    call    sl_blueprint_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    S63_EQ32 1, s63_n_bpptr_9
    mov     edi, 10
    call    sl_blueprint_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    S63_EQ32 1, s63_n_bpptr_10
    mov     edi, 11
    call    sl_blueprint_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    S63_EQ32 1, s63_n_bpptr_11
    mov     edi, 12
    call    sl_blueprint_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    S63_EQ32 1, s63_n_bpptr_12
    mov     edi, 13
    call    sl_blueprint_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    S63_EQ32 1, s63_n_bpptr_13
    mov     edi, 14
    call    sl_blueprint_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    S63_EQ32 1, s63_n_bpptr_14
    mov     edi, 15
    call    sl_blueprint_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    S63_EQ32 1, s63_n_bpptr_15
    mov     edi, 16
    call    sl_blueprint_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    S63_EQ32 1, s63_n_bpptr_16
    mov     edi, 17
    call    sl_blueprint_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    S63_EQ32 1, s63_n_bpptr_17
    mov     edi, 18
    call    sl_blueprint_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    S63_EQ32 1, s63_n_bpptr_18
    mov     edi, 19
    call    sl_blueprint_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    S63_EQ32 1, s63_n_bpptr_19
    mov     edi, 20
    call    sl_blueprint_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    S63_EQ32 1, s63_n_bpptr_20
    mov     edi, 21
    call    sl_blueprint_ptr
    S63_RAX_EQ 0, s63_n_bp_bad_set
    call    chunk_grid_create
    mov     qword ptr [rsp + 0], rax
    test    rax, rax
    jz      .Ls63_fail_grid
    xor     ebx, ebx
.Ls63_bp_loop:
    cmp     ebx, 21
    jge     .Ls63_bp_done
    mov     rdi, qword ptr [rsp + 0]
    call    chunk_grid_clear
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, ebx
    mov     edx, 8
    mov     ecx, 8
    mov     r8d, 100
    call    sl_place_blueprint_at
    movsxd  rdi, eax
    lea     rdx, [rip + s63_bp_counts]
    movsxd  rsi, dword ptr [rdx + rbx * 4]
    lea     rdx, [rip + s63_n_bp_count]
    call    rt_check_eq
    # signature
    lea     r12, [rip + s63_signatures]
    mov     eax, ebx
    imul    eax, eax, 16
    lea     r12, [r12 + rax]
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, dword ptr [r12 + 0]
    add     esi, 8
    mov     edx, dword ptr [r12 + 4]
    add     edx, 100
    mov     ecx, dword ptr [r12 + 8]
    add     ecx, 8
    call    chunk_grid_get_block
    movsxd  rdi, eax
    mov     esi, dword ptr [r12 + 12]
    lea     rdx, [rip + s63_n_bp_sig_0]
    call    rt_check_eq
    inc     ebx
    jmp     .Ls63_bp_loop
.Ls63_bp_done:
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, 21
    mov     edx, 8
    mov     ecx, 8
    mov     r8d, 100
    call    sl_place_blueprint_at
    S63_EQ32 -1, s63_n_bp_bad_set
    xor     edi, edi
    mov     esi, 0
    mov     edx, 8
    mov     ecx, 8
    mov     r8d, 100
    call    sl_place_blueprint_at
    S63_EQ32 -1, s63_n_bp_bad_grid
    mov     rdi, qword ptr [rsp + 0]
    call    chunk_grid_clear
    mov     rdi, qword ptr [rsp + 0]
    lea     rsi, [rip + s63_flag_bp]
    mov     edx, 8
    mov     ecx, 8
    mov     r8d, 100
    call    sl_exec_blueprint
    S63_EQ32 4, s63_n_bp_flags_count
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, 8
    mov     edx, 100
    mov     ecx, 8
    call    chunk_grid_get_block
    S63_EQ32 330, s63_n_bp_flag0
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, 9
    mov     edx, 100
    mov     ecx, 8
    call    chunk_grid_get_block
    S63_EQ32 333, s63_n_bp_flag1
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, 10
    mov     edx, 100
    mov     ecx, 8
    call    chunk_grid_get_block
    S63_EQ32 333, s63_n_bp_flag2
    mov     rdi, qword ptr [rsp + 0]
    call    chunk_grid_clear
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, 19
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 100
    call    sl_place_blueprint_at
    S63_EQ32 28, s63_n_mask_any
    mov     rdi, qword ptr [rsp + 0]
    call    chunk_grid_clear
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, 8
    mov     edx, 100
    mov     ecx, 8
    mov     r8d, 1
    call    chunk_grid_set_block
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, 8
    mov     edx, 101
    mov     ecx, 8
    mov     r8d, 3
    call    chunk_grid_set_block
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, 8
    mov     edx, 102
    mov     ecx, 8
    mov     r8d, 301
    call    chunk_grid_set_block
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, 8
    mov     edx, 103
    mov     ecx, 8
    mov     r8d, 300
    call    chunk_grid_set_block
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, 8
    mov     edx, 8
    call    sl_ground_y
    S63_EQ32 100, s63_n_ground_100
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, 2
    mov     edx, 2
    call    sl_ground_y
    S63_EQ32 -1, s63_n_ground_empty
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, 16
    mov     edx, 8
    call    sl_ground_y
    S63_EQ32 -1, s63_n_ground_badx
    call    biome_registry_default
    mov     r12, rax
    xor     edi, edi
    mov     rsi, r12
    xor     edx, edx
    mov     ecx, 63
    call    gen_create
    mov     qword ptr [rsp + 8], rax
    test    rax, rax
    jz      .Ls63_fail_grid
    call    sp_stronghold_rings_reset
    mov     edi, 63
    call    sp_stronghold_rings_ready
    S63_EQ32 0, s63_n_ready0
    mov     rdi, qword ptr [rsp + 8]
    mov     esi, 63
    call    sp_stronghold_rings_generate_gen
    S63_RAX_EQ 128, s63_n_ring_count
    mov     edi, 63
    call    sp_stronghold_rings_ready
    S63_EQ32 1, s63_n_ready63
    mov     edi, 64
    call    sp_stronghold_rings_ready
    S63_EQ32 0, s63_n_ready64
    mov     dword ptr [rsp + 56], 0
    lea     r13, [rip + s63_coords]
    mov     r14d, 0
.Ls63_mask_coord_loop:
    cmp     r14d, 4
    jge     .Ls63_mask_coords_done
    mov     eax, r14d
    shl     eax, 3
    lea     r12, [r13 + rax]
    mov     edi, 63
    mov     esi, dword ptr [r12 + 0]
    mov     edx, dword ptr [r12 + 4]
    xor     ecx, ecx
    call    sl_chunk_mask
    mov     dword ptr [rsp + 24], eax
    xor     ebx, ebx
    xor     ebp, ebp
.Ls63_mc_set:
    cmp     ebx, 21
    jge     .Ls63_mc_done
    mov     eax, dword ptr [rsp + 24]
    mov     ecx, ebx
    shr     eax, cl
    and     eax, 1
    mov     ebp, eax
    # direct: dim_allows && sp_is_structure_chunk
    mov     edi, ebx
    xor     esi, esi
    call    sl_dim_allows
    test    eax, eax
    jz      .Ls63_mc_bit0
    mov     edi, ebx
    call    ss_entry
    mov     rdi, rax
    mov     rsi, 63
    mov     edx, dword ptr [r12 + 0]
    mov     ecx, dword ptr [r12 + 4]
    call    sp_is_structure_chunk
    test    eax, eax
    setne   al
    movzx   eax, al
    jmp     .Ls63_mc_cmp
.Ls63_mc_bit0:
    xor     eax, eax
.Ls63_mc_cmp:
    cmp     eax, ebp
    je      .Ls63_mc_next
    inc     dword ptr [rsp + 56]
.Ls63_mc_next:
    inc     ebx
    jmp     .Ls63_mc_set
.Ls63_mc_done:
    inc     r14d
    jmp     .Ls63_mask_coord_loop
.Ls63_mask_coords_done:
    mov     eax, dword ptr [rsp + 56]
    S63_EQ32 0, s63_n_mask_consistency
    mov     dword ptr [rsp+28], 0
    mov     ebx, 0
.Ls63_scan_x:
    cmp     ebx, 300
    jge     .Ls63_scan_done
    mov     edi, 63
    mov     esi, ebx
    xor     edx, edx
    xor     ecx, ecx
    call    sl_chunk_mask
    test    eax, eax
    jz      .Ls63_scan_next
    mov     dword ptr [rsp+28], 1
    jmp     .Ls63_scan_done
.Ls63_scan_next:
    inc     ebx
    jmp     .Ls63_scan_x
.Ls63_scan_done:
    mov     eax, dword ptr [rsp+28]
    S63_EQ32 1, s63_n_mask_any
    mov     edi, 63
    mov     esi, 7
    mov     edx, -3
    mov     ecx, 1
    call    sl_chunk_mask
    and     eax, 4294958335
    S63_EQ32 0, s63_n_mask_dim1_subset
    mov     edi, 63
    mov     esi, 7
    mov     edx, -3
    mov     ecx, 2
    call    sl_chunk_mask
    and     eax, 4294967279
    S63_EQ32 0, s63_n_mask_dim2_subset
    mov     rdi, qword ptr [rsp + 0]
    call    chunk_grid_clear
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, 8
    mov     edx, 1
    call    chunk_grid_fill_section
    mov     dword ptr [rsp+28], 0
    xor     ebx, ebx
.Ls63_v_cx:
    cmp     ebx, 600
    jge     .Ls63_v_done
    xor     ebp, ebp
.Ls63_v_cz:
    cmp     ebp, 4
    jge     .Ls63_v_cx_next
    mov     edi, 63
    mov     esi, ebx
    mov     edx, ebp
    xor     ecx, ecx
    call    sl_chunk_mask
    test    eax, 0x80000
    jz      .Ls63_v_cz_next
    mov     esi, ebx
    shl     esi, 4
    add     esi, 8
    mov     edx, ebp
    shl     edx, 4
    add     edx, 8
    mov     edi, 63                     # seed 63: Slice 64 climate biome source
    call    cl_biome_at
    mov     edi, eax
    call    cl_structure_class
    test    eax, eax
    jz      .Ls63_v_cz_next
    mov     edi, 19
    mov     esi, eax
    call    sl_biome_allows
    test    eax, eax
    jz      .Ls63_v_cz_next
    mov     dword ptr [rsp+16], ebx
    mov     dword ptr [rsp+20], ebp
    mov     dword ptr [rsp+28], 1
    jmp     .Ls63_v_done
.Ls63_v_cz_next:
    inc     ebp
    jmp     .Ls63_v_cz
.Ls63_v_cx_next:
    inc     ebx
    jmp     .Ls63_v_cx
.Ls63_v_done:
    mov     eax, dword ptr [rsp+28]
    S63_EQ32 1, s63_n_find_village
    mov     rdi, qword ptr [rsp + 0]
    call    chunk_grid_non_air
    mov     dword ptr [rsp+32], eax
    mov     rdi, qword ptr [rsp + 0]
    mov     rsi, 63
    mov     edx, dword ptr [rsp+16]
    mov     ecx, dword ptr [rsp+20]
    xor     r8d, r8d
    mov     r9, qword ptr [rsp + 8]
    call    sl_place_dimension_structures
    mov     dword ptr [rsp+56], eax
    mov     eax, dword ptr [rsp+56]
    test    eax, eax
    setg    al
    movzx   eax, al
    S63_EQ32 1, s63_n_place_ok
    mov     rdi, qword ptr [rsp + 0]
    call    chunk_grid_non_air
    mov     dword ptr [rsp+36], eax
    mov     eax, dword ptr [rsp+36]
    cmp     eax, dword ptr [rsp+32]
    setg    al
    movzx   eax, al
    S63_EQ32 1, s63_n_place_nonair
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, 8
    mov     edx, 79
    mov     ecx, 8
    call    chunk_grid_get_block
    # Slice 64: set 19 now places the official village/plains/houses/plains_big_house_1.nbt
    # template (7x11x11, origin ox=8-3=5, oz=8-5=3).  Column (rec x=3,z=5) has
    # cobblestone at y+0, oak_planks at y+4 and oak_planks roof at y+10.
    S63_EQ32 341, s63_n_v_floor
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, 8
    mov     edx, 83
    mov     ecx, 8
    call    chunk_grid_get_block
    S63_EQ32 336, s63_n_v_beacon
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, 8
    mov     edx, 89
    mov     ecx, 8
    call    chunk_grid_get_block
    S63_EQ32 336, s63_n_v_roof
    xor     edi, edi
    mov     rsi, 63
    xor     edx, edx
    xor     ecx, ecx
    xor     r8d, r8d
    xor     r9d, r9d
    call    sl_place_dimension_structures
    S63_EQ32 -1, s63_n_place_bad_grid
    call    sp_stronghold_rings_reset
    mov     edi, 63
    call    sp_stronghold_rings_ready
    S63_EQ32 0, s63_n_sh_ready0
    mov     rdi, qword ptr [rsp + 8]
    mov     esi, 63
    call    sp_stronghold_rings_generate_gen
    mov     dword ptr [rsp+28], 0
    xor     ebx, ebx
.Ls63_sh_loop:
    cmp     ebx, 128
    jge     .Ls63_sh_done
    mov     edi, ebx
    lea     rsi, [rsp + 48]
    call    sp_stronghold_ring_at
    mov     esi, dword ptr [rsp + 48]
    shl     esi, 4
    add     esi, 8
    mov     edx, dword ptr [rsp + 52]
    shl     edx, 4
    add     edx, 8
    mov     rdi, qword ptr [rsp + 8]
    call    gen_biome_id_at
    test    eax, eax
    jz      .Ls63_sh_next
    mov     eax, dword ptr [rsp + 48]
    mov     dword ptr [rsp+16], eax
    mov     eax, dword ptr [rsp + 52]
    mov     dword ptr [rsp+20], eax
    mov     dword ptr [rsp+28], 1
    jmp     .Ls63_sh_done
.Ls63_sh_next:
    inc     ebx
    jmp     .Ls63_sh_loop
.Ls63_sh_done:
    mov     eax, dword ptr [rsp+28]
    S63_EQ32 1, s63_n_sh_find_ring
    call    sp_stronghold_rings_reset
    mov     rdi, qword ptr [rsp + 0]
    call    chunk_grid_clear
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, 8
    mov     edx, 1
    call    chunk_grid_fill_section
    mov     rdi, qword ptr [rsp + 0]
    mov     rsi, 63
    mov     edx, dword ptr [rsp+16]
    mov     ecx, dword ptr [rsp+20]
    xor     r8d, r8d
    mov     r9, qword ptr [rsp + 8]
    call    sl_place_dimension_structures
    mov     dword ptr [rsp+56], eax
    mov     eax, dword ptr [rsp+56]
    test    eax, eax
    setg    al
    movzx   eax, al
    S63_EQ32 1, s63_n_sh_place_ok
    mov     edi, 63
    call    sp_stronghold_rings_ready
    S63_EQ32 1, s63_n_sh_ready1
    mov     edi, 63
    mov     esi, dword ptr [rsp+16]
    mov     edx, dword ptr [rsp+20]
    xor     ecx, ecx
    call    sl_chunk_mask
    and     eax, 0x8000
    setne   al
    movzx   eax, al
    S63_EQ32 1, s63_n_sh_mask_bit
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, 7
    mov     edx, 60
    mov     ecx, 7
    call    chunk_grid_get_block
    S63_EQ32 335, s63_n_sh_frame
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, 8
    mov     edx, 60
    mov     ecx, 8
    call    chunk_grid_get_block
    S63_EQ32 331, s63_n_sh_portal
    jmp     .Ls63_done
.Ls63_fail_grid:
    mov     eax, 999
    S63_EQ32 0, s63_n_final
.Ls63_done:
    add     rsp, 104
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .rodata
.align 4
s63_coords:
    .long 0, 0, 12, -7, 123, 456, -500, 300
s63_n_bpptr_0: .asciz "bpptr_0"
s63_n_bpptr_1: .asciz "bpptr_1"
s63_n_bpptr_2: .asciz "bpptr_2"
s63_n_bpptr_3: .asciz "bpptr_3"
s63_n_bpptr_4: .asciz "bpptr_4"
s63_n_bpptr_5: .asciz "bpptr_5"
s63_n_bpptr_6: .asciz "bpptr_6"
s63_n_bpptr_7: .asciz "bpptr_7"
s63_n_bpptr_8: .asciz "bpptr_8"
s63_n_bpptr_9: .asciz "bpptr_9"
s63_n_bpptr_10: .asciz "bpptr_10"
s63_n_bpptr_11: .asciz "bpptr_11"
s63_n_bpptr_12: .asciz "bpptr_12"
s63_n_bpptr_13: .asciz "bpptr_13"
s63_n_bpptr_14: .asciz "bpptr_14"
s63_n_bpptr_15: .asciz "bpptr_15"
s63_n_bpptr_16: .asciz "bpptr_16"
s63_n_bpptr_17: .asciz "bpptr_17"
s63_n_bpptr_18: .asciz "bpptr_18"
s63_n_bpptr_19: .asciz "bpptr_19"
s63_n_bpptr_20: .asciz "bpptr_20"

.section .note.GNU-stack,"",@progbits
