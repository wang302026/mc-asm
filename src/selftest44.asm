.intel_syntax noprefix

# ---------------------------------------------------------------------------
# selftest44.asm — Slice 43: official 26.3 environment attributes + lightmap
#
# Covers:
#   - SkyEnvRef.java cross-check: 128 (tick x weather) records for
#     FOG_COLOR / SKY_LIGHT_COLOR / SKY_LIGHT_FACTOR / SKY_LIGHT_LEVEL /
#     BEES_STAY_IN_HIVE / full-sky lightmap (bit-exact float32 bits)
#   - exhaustive FNV-1a hash over all 24,000 ticks x 8 weather combos
#     (192,000 evaluations = 960,000 32-bit values + 192,000 bees bits)
#   - raw weather clamping and thunder-is-rain-gated semantics
#   - bees day.json window [12542, 23460) boundaries + weather OR
#   - raster_set_tint RGB multiply/rounding/mask/reset
#   - world_render_frame terrain lightmap integration: noon clear identity,
#     midnight/rain/thunder tint, flags bit2-only clears weather, reset white
# ---------------------------------------------------------------------------

.equ T44_N, 32 * 32
.equ T44_WW, 64
.equ T44_WH, 48
.equ T44_WN, T44_WW * T44_WH

.section .bss
.align 16
t44_fb:    .skip T44_N * 4
t44_zb:    .skip T44_N * 4
t44_wfb:   .skip T44_WN * 4
t44_wzb:   .skip T44_WN * 4
t44_cam:   .skip 544
t44_tgt:   .skip 96

.section .rodata
.align 8
t44_zero:   .double 0.0
t44_one:    .double 1.0
t44_two:    .double 2.0
t44_m1:     .double -1.0
t44_r025:   .double 0.25
t44_r05:    .double 0.5
t44_aspect: .double 1.3333333333333333
t44_camx:   .double 8.0
t44_camy:   .double 72.0
t44_camz:   .double 30.0
t44_yaw:    .double 180.0
t44_pitch:  .double 25.0

.align 8
t44_wx:
    .double 0.0, 0.0, 0.25, 0.0, 0.5, 0.0, 1.0, 0.0
    .double 0.5, 0.5, 1.0, 1.0, 1.0, 0.5, 0.25, 1.0

.align 16
t44_vw0: .float 0.0, 0.0, 0.5
         .long 0x00ffffff
t44_vw1: .float 8.0, 0.0, 0.5
         .long 0x00ffffff
t44_vw2: .float 0.0, 8.0, 0.5
         .long 0x00ffffff
t44_vc0: .float 0.0, 0.0, 0.5
         .long 0x00c08040
t44_vc1: .float 8.0, 0.0, 0.5
         .long 0x00c08040
t44_vc2: .float 0.0, 8.0, 0.5
         .long 0x00c08040
t44_vf0: .float 0.0, 0.0, 0.5
         .long 0x00ff00ff
t44_vf1: .float 8.0, 0.0, 0.5
         .long 0x00ff00ff
t44_vf2: .float 0.0, 8.0, 0.5
         .long 0x00ff00ff

# 128 records: tick, wxIndex, fog, slc, lm, factorBits, levelBits, bees
.align 8
t44_table_records:
    .long 0, 0, 0xb2c9ed, 0xcbcbff, 0xb3b3de, 0x3f340c7c, 0x41630467, 0
    .long 0, 1, 0x9cafd6, 0xc4c4ff, 0xaaaad9, 0x3f2ac84f, 0x4156480f, 1
    .long 0, 2, 0x8596be, 0xbebeff, 0xa1a1d3, 0x3f218422, 0x41498bb7, 1
    .long 0, 3, 0x58648e, 0xb1b1ff, 0x9090c8, 0x3f0efbc8, 0x41301307, 1
    .long 0, 4, 0x7e8eb0, 0xbabaff, 0x9c9cd0, 0x3f1c5e00, 0x4142780f, 1
    .long 0, 5, 0x2c3146, 0xa0a0ff, 0x7878b7, 0x3eeb009a, 0x410d0d14, 1
    .long 0, 6, 0x535d7b, 0xacacff, 0x8989c3, 0x3f0720fe, 0x41254760, 1
    .long 0, 7, 0x91a3c4, 0xc0c0ff, 0xa4a4d5, 0x3f246970, 0x414d8692, 1
    .long 100, 0, 0xbcd4fa, 0xd2d2ff, 0xbdbde3, 0x3f3e73fb, 0x416cc75a, 0
    .long 100, 1, 0xa5b9e1, 0xcbcbff, 0xb3b3de, 0x3f345fb8, 0x415f47c7, 1
    .long 100, 2, 0x8d9fc8, 0xc4c4ff, 0xa9a9d8, 0x3f2a4b76, 0x4151c834, 1
    .long 100, 3, 0x5d6996, 0xb6b6ff, 0x9696cd, 0x3f1622f0, 0x4136c90e, 1
    .long 100, 4, 0x8596ba, 0xc0c0ff, 0xa4a4d5, 0x3f24b1b3, 0x414a4810, 1
    .long 100, 5, 0x2e344a, 0xa3a3ff, 0x7d7dbb, 0x3ef4d670, 0x4111aa3a, 1
    .long 100, 6, 0x586382, 0xb0b0ff, 0x8e8ec7, 0x3f0d97c4, 0x412b57ea, 1
    .long 100, 7, 0x99acce, 0xc6c6ff, 0xacacda, 0x3f2d71ca, 0x41560012, 1
    .long 133, 0, 0xc0d8ff, 0xd4d4ff, 0xc1c1e5, 0x3f41e2ef, 0x41700000, 0
    .long 133, 1, 0xa7bce5, 0xcdcdff, 0xb6b6df, 0x3f378a01, 0x41624000, 1
    .long 133, 2, 0x8fa1cc, 0xc6c6ff, 0xacacda, 0x3f2d3114, 0x41548000, 1
    .long 133, 3, 0x5f6b99, 0xb8b8ff, 0x9999ce, 0x3f187f38, 0x41390000, 1
    .long 133, 4, 0x8899bd, 0xc2c2ff, 0xa7a7d7, 0x3f277129, 0x414cdc10, 1
    .long 133, 5, 0x2f354b, 0xa4a4ff, 0x7e7ebc, 0x3ef81553, 0x41133000, 1
    .long 133, 6, 0x596484, 0xb2b2ff, 0x9090c9, 0x3f0fb9d6, 0x412d5840, 1
    .long 133, 7, 0x9bafd2, 0xc8c8ff, 0xafafdc, 0x3f306cde, 0x4158cc00, 1
    .long 730, 0, 0xc0d8ff, 0xffffff, 0xffffff, 0x3f800000, 0x41700000, 0
    .long 730, 1, 0xa7bce5, 0xf4f4ff, 0xf3f3fc, 0x3f70cccd, 0x41624000, 1
    .long 730, 2, 0x8fa1cc, 0xeaeaff, 0xe2e2f5, 0x3f61999a, 0x41548000, 1
    .long 730, 3, 0x5f6b99, 0xd5d5ff, 0xc2c2e6, 0x3f433333, 0x41390000, 1
    .long 730, 4, 0x8899bd, 0xe4e4ff, 0xd9d9f1, 0x3f592767, 0x414cdc10, 1
    .long 730, 5, 0x2f354b, 0xb9b9ff, 0x9a9acf, 0x3f196666, 0x41133000, 1
    .long 730, 6, 0x596484, 0xccccff, 0xb5b5df, 0x3f3650cd, 0x412d5840, 1
    .long 730, 7, 0x9bafd2, 0xededff, 0xe7e7f7, 0x3f66599a, 0x4158cc00, 1
    .long 6000, 0, 0xc0d8ff, 0xffffff, 0xffffff, 0x3f800000, 0x41700000, 0
    .long 6000, 1, 0xa7bce5, 0xf4f4ff, 0xf3f3fc, 0x3f70cccd, 0x41624000, 1
    .long 6000, 2, 0x8fa1cc, 0xeaeaff, 0xe2e2f5, 0x3f61999a, 0x41548000, 1
    .long 6000, 3, 0x5f6b99, 0xd5d5ff, 0xc2c2e6, 0x3f433333, 0x41390000, 1
    .long 6000, 4, 0x8899bd, 0xe4e4ff, 0xd9d9f1, 0x3f592767, 0x414cdc10, 1
    .long 6000, 5, 0x2f354b, 0xb9b9ff, 0x9a9acf, 0x3f196666, 0x41133000, 1
    .long 6000, 6, 0x596484, 0xccccff, 0xb5b5df, 0x3f3650cd, 0x412d5840, 1
    .long 6000, 7, 0x9bafd2, 0xededff, 0xe7e7f7, 0x3f66599a, 0x4158cc00, 1
    .long 11270, 0, 0xc0d8ff, 0xffffff, 0xffffff, 0x3f800000, 0x41700000, 0
    .long 11270, 1, 0xa7bce5, 0xf4f4ff, 0xf3f3fc, 0x3f70cccd, 0x41624000, 1
    .long 11270, 2, 0x8fa1cc, 0xeaeaff, 0xe2e2f5, 0x3f61999a, 0x41548000, 1
    .long 11270, 3, 0x5f6b99, 0xd5d5ff, 0xc2c2e6, 0x3f433333, 0x41390000, 1
    .long 11270, 4, 0x8899bd, 0xe4e4ff, 0xd9d9f1, 0x3f592767, 0x414cdc10, 1
    .long 11270, 5, 0x2f354b, 0xb9b9ff, 0x9a9acf, 0x3f196666, 0x41133000, 1
    .long 11270, 6, 0x596484, 0xccccff, 0xb5b5df, 0x3f3650cd, 0x412d5840, 1
    .long 11270, 7, 0x9bafd2, 0xededff, 0xe7e7f7, 0x3f66599a, 0x4158cc00, 1
    .long 11867, 0, 0xc0d8ff, 0xd4d4ff, 0xc1c1e5, 0x3f41e2ef, 0x41700000, 0
    .long 11867, 1, 0xa7bce5, 0xcdcdff, 0xb6b6df, 0x3f378a01, 0x41624000, 1
    .long 11867, 2, 0x8fa1cc, 0xc6c6ff, 0xacacda, 0x3f2d3114, 0x41548000, 1
    .long 11867, 3, 0x5f6b99, 0xb8b8ff, 0x9999ce, 0x3f187f38, 0x41390000, 1
    .long 11867, 4, 0x8899bd, 0xc2c2ff, 0xa7a7d7, 0x3f277129, 0x414cdc10, 1
    .long 11867, 5, 0x2f354b, 0xa4a4ff, 0x7e7ebc, 0x3ef81553, 0x41133000, 1
    .long 11867, 6, 0x596484, 0xb2b2ff, 0x9090c9, 0x3f0fb9d6, 0x412d5840, 1
    .long 11867, 7, 0x9bafd2, 0xc8c8ff, 0xafafdc, 0x3f306cde, 0x4158cc00, 1
    .long 12542, 0, 0x7c8ba7, 0xa4a4ff, 0x7e7ebb, 0x3ef750ae, 0x412e1c1d, 1
    .long 12542, 1, 0x6c7a96, 0xa1a1ff, 0x7a7ab8, 0x3eed97fa, 0x412581eb, 1
    .long 12542, 2, 0x5d6886, 0x9d9dff, 0x7575b4, 0x3ee3df46, 0x411ce7b8, 1
    .long 12542, 3, 0x3d4564, 0x9797ff, 0x6c6cac, 0x3ed06dde, 0x410bb354, 1
    .long 12542, 4, 0x58637c, 0x9c9cff, 0x7373b2, 0x3ede7864, 0x4118200a, 1
    .long 12542, 5, 0x1e2232, 0x8e8eff, 0x6161a1, 0x3eb5b1ef, 0x40e81694, 1
    .long 12542, 6, 0x3a4157, 0x9494ff, 0x6969a9, 0x3ec8304e, 0x4104689f, 1
    .long 12542, 7, 0x64718a, 0x9e9eff, 0x7777b5, 0x3ee6e8fe, 0x411f97e8, 1
    .long 12841, 0, 0x5e6a81, 0x8f8fff, 0x6262a2, 0x3eb918fc, 0x4110ec43, 1
    .long 12841, 1, 0x525c74, 0x8d8dff, 0x6060a0, 0x3eb43ca2, 0x410a99ce, 1
    .long 12841, 2, 0x464f67, 0x8b8bff, 0x5e5e9e, 0x3eaf6048, 0x41044758, 1
    .long 12841, 3, 0x2f344d, 0x8888ff, 0x5a5a99, 0x3ea5a794, 0x40ef44dc, 1
    .long 12841, 4, 0x434b5f, 0x8b8bff, 0x5d5d9c, 0x3eacacd7, 0x4100c407, 1
    .long 12841, 5, 0x171a26, 0x8484ff, 0x545492, 0x3e98499c, 0x40cc7f58, 1
    .long 12841, 6, 0x2c3143, 0x8787ff, 0x585897, 0x3ea188cc, 0x40e48d10, 1
    .long 12841, 7, 0x4c566a, 0x8c8cff, 0x5e5e9e, 0x3eb0e524, 0x4106411d, 1
    .long 13140, 0, 0x40485a, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40e778d4, 1
    .long 13140, 1, 0x383f51, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40df6364, 1
    .long 13140, 2, 0x303648, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40d74df3, 1
    .long 13140, 3, 0x202436, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40c72312, 1
    .long 13140, 4, 0x2d3343, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40d2d00a, 1
    .long 13140, 5, 0x0f111a, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40b0e81c, 1
    .long 13140, 6, 0x1e212e, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40c048e6, 1
    .long 13140, 7, 0x343a4a, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40d9d4a6, 1
    .long 13670, 0, 0x0b0c16, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40800000, 1
    .long 13670, 1, 0x090b13, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40800000, 1
    .long 13670, 2, 0x080911, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40800000, 1
    .long 13670, 3, 0x05060d, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40800000, 1
    .long 13670, 4, 0x080910, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40800000, 1
    .long 13670, 5, 0x020306, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40800000, 1
    .long 13670, 6, 0x05050b, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40800000, 1
    .long 13670, 7, 0x090a12, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40800000, 1
    .long 18000, 0, 0x0b0c16, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40800000, 1
    .long 18000, 1, 0x090b13, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40800000, 1
    .long 18000, 2, 0x080911, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40800000, 1
    .long 18000, 3, 0x05060d, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40800000, 1
    .long 18000, 4, 0x080910, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40800000, 1
    .long 18000, 5, 0x020306, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40800000, 1
    .long 18000, 6, 0x05050b, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40800000, 1
    .long 18000, 7, 0x090a12, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40800000, 1
    .long 22330, 0, 0x0b0c16, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40800000, 1
    .long 22330, 1, 0x090b13, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40800000, 1
    .long 22330, 2, 0x080911, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40800000, 1
    .long 22330, 3, 0x05060d, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40800000, 1
    .long 22330, 4, 0x080910, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40800000, 1
    .long 22330, 5, 0x020306, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40800000, 1
    .long 22330, 6, 0x05050b, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40800000, 1
    .long 22330, 7, 0x090a12, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40800000, 1
    .long 22860, 0, 0x40485a, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40e778d5, 1
    .long 22860, 1, 0x383f51, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40df6364, 1
    .long 22860, 2, 0x303648, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40d74df4, 1
    .long 22860, 3, 0x202436, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40c72312, 1
    .long 22860, 4, 0x2d3343, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40d2d00a, 1
    .long 22860, 5, 0x0f111a, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40b0e81d, 1
    .long 22860, 6, 0x1e212e, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40c048e6, 1
    .long 22860, 7, 0x343a4a, 0x7a7aff, 0x474781, 0x3e75c28f, 0x40d9d4a7, 1
    .long 23460, 0, 0x7c8ca8, 0xa4a4ff, 0x7e7ebc, 0x3ef7bb38, 0x412e4e18, 0
    .long 23460, 1, 0x6c7a97, 0xa1a1ff, 0x7a7ab8, 0x3eedfa31, 0x4125affe, 1
    .long 23460, 2, 0x5d6886, 0x9e9eff, 0x7575b4, 0x3ee4392a, 0x411d11e4, 1
    .long 23460, 3, 0x3e4564, 0x9797ff, 0x6d6dad, 0x3ed0b71d, 0x410bd5b0, 1
    .long 23460, 4, 0x58637c, 0x9c9cff, 0x7373b2, 0x3edecda8, 0x4118480a, 1
    .long 23460, 5, 0x1e2232, 0x8e8eff, 0x6161a1, 0x3eb5e44a, 0x40e845d2, 1
    .long 23460, 6, 0x3a4157, 0x9494ff, 0x6969a9, 0x3ec8727e, 0x410487ac, 1
    .long 23460, 7, 0x65718a, 0x9f9fff, 0x7777b6, 0x3ee7457c, 0x411fc34c, 1
    .long 23999, 0, 0xb2c8ed, 0xcbcbff, 0xb3b3de, 0x3f33f1da, 0x4162eb6b, 0
    .long 23999, 1, 0x9cafd5, 0xc4c4ff, 0xaaaad9, 0x3f2aafc2, 0x41563107, 1
    .long 23999, 2, 0x8596be, 0xbebeff, 0xa1a1d3, 0x3f216daa, 0x414976a2, 1
    .long 23999, 3, 0x58648e, 0xb1b1ff, 0x9090c8, 0x3f0ee979, 0x413001da, 1
    .long 23999, 4, 0x7e8eb0, 0xbabaff, 0x9c9cd0, 0x3f1c48b0, 0x41426410, 1
    .long 23999, 5, 0x2c3146, 0xa0a0ff, 0x7878b7, 0x3eeae76d, 0x410d0146, 1
    .long 23999, 6, 0x535d7b, 0xacacff, 0x8888c3, 0x3f071073, 0x412537da, 1
    .long 23999, 7, 0x90a3c3, 0xc0c0ff, 0xa4a4d5, 0x3f245251, 0x414d70e2, 1

.equ T44_REC_COUNT, 128
.equ T44_REC_SIZE, 32

# assertion labels
s44_tab_fog:   .asciz "s44.table.fog"
s44_tab_slc:   .asciz "s44.table.sky_light_color"
s44_tab_lm:    .asciz "s44.table.lightmap"
s44_tab_fb:    .asciz "s44.table.factor_bits"
s44_tab_lb:    .asciz "s44.table.level_bits"
s44_tab_bees:  .asciz "s44.table.bees"

s44_hi_fog:    .asciz "s44.clamp.2,3.fog=1,1"
s44_hi_slc:    .asciz "s44.clamp.2,3.slc=1,1"
s44_hi_lm:     .asciz "s44.clamp.2,3.lm=1,1"
s44_hi_fb:     .asciz "s44.clamp.2,3.factor=1,1"
s44_hi_lb:     .asciz "s44.clamp.2,3.level=1,1"
s44_hi_bees:   .asciz "s44.clamp.2,3.bees=1,1"
s44_lo_fog:    .asciz "s44.clamp.-1,-1.fog=0,0"
s44_lo_slc:    .asciz "s44.clamp.-1,-1.slc=0,0"
s44_lo_lm:     .asciz "s44.clamp.-1,-1.lm=0,0"
s44_lo_fb:     .asciz "s44.clamp.-1,-1.factor=0,0"
s44_lo_lb:     .asciz "s44.clamp.-1,-1.level=0,0"
s44_lo_bees:   .asciz "s44.clamp.-1,-1.bees=0,0"

s44_gate_fog:  .asciz "s44.gate.r0t1.fog=c0d8ff"
s44_gate_slc:  .asciz "s44.gate.r0t1.slc=ffffff"
s44_gate_lm:   .asciz "s44.gate.r0t1.lm=ffffff"
s44_gate_fb:   .asciz "s44.gate.r0t1.factor=1.0"
s44_gate_lb:   .asciz "s44.gate.r0t1.level=15"
s44_gate_bees: .asciz "s44.gate.r0t1.bees=0"
s44_mix_fog:   .asciz "s44.gate.r0.25t1.fog=9bafd2"
s44_mix_slc:   .asciz "s44.gate.r0.25t1.slc=ededff"
s44_mix_lm:    .asciz "s44.gate.r0.25t1.lm=e7e7f7"
s44_mix_fb:    .asciz "s44.gate.r0.25t1.factor_bits=3f66599a"
s44_mix_lb:    .asciz "s44.gate.r0.25t1.level_bits=4158cc00"
s44_mix_bees:  .asciz "s44.gate.r0.25t1.bees=1"

s44_bees_0:    .asciz "s44.bees.t12541.clear=0"
s44_bees_1:    .asciz "s44.bees.t12542.clear=1"
s44_bees_2:    .asciz "s44.bees.t23459.clear=1"
s44_bees_3:    .asciz "s44.bees.t23460.clear=0"
s44_bees_4:    .asciz "s44.bees.t23999.clear=0"
s44_bees_5:    .asciz "s44.bees.t0.clear=0"
s44_bees_6:    .asciz "s44.bees.t12542.r2=1"
s44_bees_7:    .asciz "s44.bees.t23460.r0.25=1"
s44_bees_8:    .asciz "s44.bees.t23460.r0t1=0"
s44_bees_9:    .asciz "s44.bees.t0.r0.25t1=1"
s44_bees_10:   .asciz "s44.bees.t0.rn1tn1=0"
s44_bees_11:   .asciz "s44.bees.t23460.r0.5t0.5=1"

s44_hash:      .asciz "s44.hash.fnv64.192000.combos=b72f6d3fd951de82"

s44_rs_ret:    .asciz "s44.raster.set_tint.ret=1"
s44_rs_white:  .asciz "s44.raster.tint.default.white=ffffff"
s44_rs_ret5:   .asciz "s44.raster.set_tint.white.ret=1"
s44_rs_8080:   .asciz "s44.raster.tint.808080.white=808080"
s44_rs_ret2:   .asciz "s44.raster.set_tint2.ret=1"
s44_rs_round:  .asciz "s44.raster.tint.c08040.807f40=604010"
s44_rs_ret3:   .asciz "s44.raster.set_tint3.ret=1"
s44_rs_mask:   .asciz "s44.raster.tint.ff123456.white=123456"
s44_rs_ret4:   .asciz "s44.raster.set_tint_white.ret=1"
s44_rs_reset:  .asciz "s44.raster.tint.reset.abcdef=abcdef"

s44_w_create:  .asciz "s44.world.create=nonnull"
s44_w_table:   .asciz "s44.world.table=nonnull"
s44_w_chunk:   .asciz "s44.world.chunk=nonnull"
s44_w_drawn:   .asciz "s44.world.legacy.drawn>10"
s44_w_found:   .asciz "s44.world.terrain.pixel.found"
s44_w_noon:    .asciz "s44.world.noon.clear.eq.legacy.base"
s44_w_night:   .asciz "s44.world.night.clear.tinted"
s44_w_b2only:  .asciz "s44.world.night.bit2only.weather0.tinted"
s44_w_rain:    .asciz "s44.world.noon.rain1.tinted"
s44_w_thund:   .asciz "s44.world.noon.thunder1.tinted"
s44_w_nrain:   .asciz "s44.world.night.rain1.tinted"
s44_w_reset:   .asciz "s44.world.tint.reset.after.frame=ff00ff"

.section .text

.macro T44_EQ exp, lbl
    mov     edi, eax
    mov     esi, \exp
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.macro T44_TRI va, vb, vc, flags
    mov     rdi, r12
    mov     esi, 32
    mov     edx, 32
    mov     rcx, r13
    lea     r8, [rip + \va]
    lea     r9, [rip + \vb]
    sub     rsp, 16
    lea     rax, [rip + \vc]
    mov     qword ptr [rsp], rax
    mov     qword ptr [rsp + 8], \flags
    call    raster_triangle
    add     rsp, 16
.endm

# ---------------------------------------------------------------------------
# t44_mul_tint(edi=0x00RRGGBB color, esi=0x00RRGGBB tint) -> eax
# Independent reference: round_half_up(channel * tint / 255) = (p*c + 127)/255.
# (Mathematically identical to the rasterizer fast reciprocal for all 0..255)
# ---------------------------------------------------------------------------
.type t44_mul_tint, @function
t44_mul_tint:
    mov     r8d, edi
    mov     r9d, esi
    # R
    mov     eax, r8d
    shr     eax, 16
    and     eax, 255
    mov     ecx, r9d
    shr     ecx, 16
    and     ecx, 255
    imul    eax, ecx
    add     eax, 127
    xor     edx, edx
    mov     ecx, 255
    div     ecx
    mov     r10d, eax
    shl     r10d, 16
    # G
    mov     eax, r8d
    shr     eax, 8
    and     eax, 255
    mov     ecx, r9d
    shr     ecx, 8
    and     ecx, 255
    imul    eax, ecx
    add     eax, 127
    xor     edx, edx
    mov     ecx, 255
    div     ecx
    shl     eax, 8
    or      r10d, eax
    # B
    mov     eax, r8d
    and     eax, 255
    mov     ecx, r9d
    and     ecx, 255
    imul    eax, ecx
    add     eax, 127
    xor     edx, edx
    mov     ecx, 255
    div     ecx
    or      r10d, eax
    mov     eax, r10d
    ret

# ---------------------------------------------------------------------------
# t44_mix32(rdi=FNV hash, eax=value) -> rax = updated FNV-1a hash
# Uses only caller-saved registers (ABI-clean; deep_audit 0 issues).
# ---------------------------------------------------------------------------
.type t44_mix32, @function
t44_mix32:
    mov     r8, rdi
    mov     ecx, 4
    mov     r9, 0x100000001b3
.L44m_loop:
    movzx   edx, al
    xor     r8, rdx
    imul    r8, r9
    shr     eax, 8
    dec     ecx
    jnz     .L44m_loop
    mov     rax, r8
    ret

# ---------------------------------------------------------------------------
# t44_world_render(rdi=world, rsi=table, rdx=camera, rcx=target) -> eax
# Simple passthrough wrapper to keep call sites readable.
# ---------------------------------------------------------------------------
.type t44_world_render, @function
t44_world_render:
    jmp     world_render_frame

.global selftest44_main
.type selftest44_main, @function
selftest44_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 96

    # ===================== 1. 128-entry Java-reference table =============
    lea     rbx, [rip + t44_table_records]
    mov     r15d, T44_REC_COUNT
.L44_tab_loop:
    mov     r13d, dword ptr [rbx + 0]       # tick
    mov     r14d, dword ptr [rbx + 4]       # wx index
    lea     r10, [rip + t44_wx]
    mov     r11, r14
    shl     r11, 4                          # wxidx*16 bytes (2 doubles)
    mov     rdi, r13
    movsd   xmm0, qword ptr [r10 + r11]
    movsd   xmm1, qword ptr [r10 + r11 + 8]
    call    sky_env_fog_color
    cmp     eax, dword ptr [rbx + 8]
    sete    al
    movzx   eax, al
    T44_EQ  1, s44_tab_fog

    lea     r10, [rip + t44_wx]
    mov     r11, r14
    shl     r11, 4
    mov     rdi, r13
    movsd   xmm0, qword ptr [r10 + r11]
    movsd   xmm1, qword ptr [r10 + r11 + 8]
    call    sky_env_sky_light_color
    cmp     eax, dword ptr [rbx + 12]
    sete    al
    movzx   eax, al
    T44_EQ  1, s44_tab_slc

    lea     r10, [rip + t44_wx]
    mov     r11, r14
    shl     r11, 4
    mov     rdi, r13
    movsd   xmm0, qword ptr [r10 + r11]
    movsd   xmm1, qword ptr [r10 + r11 + 8]
    call    sky_env_lightmap_rgb
    cmp     eax, dword ptr [rbx + 16]
    sete    al
    movzx   eax, al
    T44_EQ  1, s44_tab_lm

    lea     r10, [rip + t44_wx]
    mov     r11, r14
    shl     r11, 4
    mov     rdi, r13
    movsd   xmm0, qword ptr [r10 + r11]
    movsd   xmm1, qword ptr [r10 + r11 + 8]
    call    sky_env_sky_light_factor
    cvtsd2ss xmm0, xmm0
    movd    eax, xmm0
    cmp     eax, dword ptr [rbx + 20]
    sete    al
    movzx   eax, al
    T44_EQ  1, s44_tab_fb

    lea     r10, [rip + t44_wx]
    mov     r11, r14
    shl     r11, 4
    mov     rdi, r13
    movsd   xmm0, qword ptr [r10 + r11]
    movsd   xmm1, qword ptr [r10 + r11 + 8]
    call    sky_env_sky_light_level
    cvtsd2ss xmm0, xmm0
    movd    eax, xmm0
    cmp     eax, dword ptr [rbx + 24]
    sete    al
    movzx   eax, al
    T44_EQ  1, s44_tab_lb

    lea     r10, [rip + t44_wx]
    mov     r11, r14
    shl     r11, 4
    mov     rdi, r13
    movsd   xmm0, qword ptr [r10 + r11]
    movsd   xmm1, qword ptr [r10 + r11 + 8]
    call    sky_env_bees_stay_in_hive
    cmp     eax, dword ptr [rbx + 28]
    sete    al
    movzx   eax, al
    T44_EQ  1, s44_tab_bees

    add     rbx, T44_REC_SIZE
    dec     r15d
    jnz     .L44_tab_loop

    # ===================== 2. weather clamping ===========================
    # raw (2.0, 3.0) must equal clamped (1.0, 1.0) at tick 6000
    # compare raw (2.0,3.0) against clamped reference (1.0,1.0)
    sub     rsp, 96
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t44_two]
    movsd   xmm1, qword ptr [rip + t44_two]
    call    sky_env_fog_color
    mov     dword ptr [rsp + 0], eax
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t44_two]
    movsd   xmm1, qword ptr [rip + t44_two]
    call    sky_env_sky_light_color
    mov     dword ptr [rsp + 4], eax
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t44_two]
    movsd   xmm1, qword ptr [rip + t44_two]
    call    sky_env_lightmap_rgb
    mov     dword ptr [rsp + 8], eax
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t44_two]
    movsd   xmm1, qword ptr [rip + t44_two]
    call    sky_env_sky_light_factor
    cvtsd2ss xmm0, xmm0
    movd    dword ptr [rsp + 12], xmm0
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t44_two]
    movsd   xmm1, qword ptr [rip + t44_two]
    call    sky_env_sky_light_level
    cvtsd2ss xmm0, xmm0
    movd    dword ptr [rsp + 16], xmm0
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t44_two]
    movsd   xmm1, qword ptr [rip + t44_two]
    call    sky_env_bees_stay_in_hive
    mov     dword ptr [rsp + 20], eax
    # reference clamped (1,1)
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t44_one]
    movsd   xmm1, qword ptr [rip + t44_one]
    call    sky_env_fog_color
    mov     edi, dword ptr [rsp + 0]
    mov     esi, eax
    lea     rdx, [rip + s44_hi_fog]
    call    rt_check_eq
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t44_one]
    movsd   xmm1, qword ptr [rip + t44_one]
    call    sky_env_sky_light_color
    mov     edi, dword ptr [rsp + 4]
    mov     esi, eax
    lea     rdx, [rip + s44_hi_slc]
    call    rt_check_eq
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t44_one]
    movsd   xmm1, qword ptr [rip + t44_one]
    call    sky_env_lightmap_rgb
    mov     edi, dword ptr [rsp + 8]
    mov     esi, eax
    lea     rdx, [rip + s44_hi_lm]
    call    rt_check_eq
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t44_one]
    movsd   xmm1, qword ptr [rip + t44_one]
    call    sky_env_sky_light_factor
    cvtsd2ss xmm0, xmm0
    movd    eax, xmm0
    mov     edi, dword ptr [rsp + 12]
    mov     esi, eax
    lea     rdx, [rip + s44_hi_fb]
    call    rt_check_eq
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t44_one]
    movsd   xmm1, qword ptr [rip + t44_one]
    call    sky_env_sky_light_level
    cvtsd2ss xmm0, xmm0
    movd    eax, xmm0
    mov     edi, dword ptr [rsp + 16]
    mov     esi, eax
    lea     rdx, [rip + s44_hi_lb]
    call    rt_check_eq
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t44_one]
    movsd   xmm1, qword ptr [rip + t44_one]
    call    sky_env_bees_stay_in_hive
    mov     edi, dword ptr [rsp + 20]
    mov     esi, eax
    lea     rdx, [rip + s44_hi_bees]
    call    rt_check_eq

    # raw (-1.0, -1.0) must equal clamped (0.0, 0.0)
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t44_m1]
    movsd   xmm1, qword ptr [rip + t44_m1]
    call    sky_env_fog_color
    mov     dword ptr [rsp + 0], eax
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t44_m1]
    movsd   xmm1, qword ptr [rip + t44_m1]
    call    sky_env_sky_light_color
    mov     dword ptr [rsp + 4], eax
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t44_m1]
    movsd   xmm1, qword ptr [rip + t44_m1]
    call    sky_env_lightmap_rgb
    mov     dword ptr [rsp + 8], eax
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t44_m1]
    movsd   xmm1, qword ptr [rip + t44_m1]
    call    sky_env_sky_light_factor
    cvtsd2ss xmm0, xmm0
    movd    dword ptr [rsp + 12], xmm0
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t44_m1]
    movsd   xmm1, qword ptr [rip + t44_m1]
    call    sky_env_sky_light_level
    cvtsd2ss xmm0, xmm0
    movd    dword ptr [rsp + 16], xmm0
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t44_m1]
    movsd   xmm1, qword ptr [rip + t44_m1]
    call    sky_env_bees_stay_in_hive
    mov     dword ptr [rsp + 20], eax
    mov     rdi, 6000
    xorps   xmm0, xmm0
    xorps   xmm1, xmm1
    call    sky_env_fog_color
    mov     edi, dword ptr [rsp + 0]
    mov     esi, eax
    lea     rdx, [rip + s44_lo_fog]
    call    rt_check_eq
    mov     rdi, 6000
    xorps   xmm0, xmm0
    xorps   xmm1, xmm1
    call    sky_env_sky_light_color
    mov     edi, dword ptr [rsp + 4]
    mov     esi, eax
    lea     rdx, [rip + s44_lo_slc]
    call    rt_check_eq
    mov     rdi, 6000
    xorps   xmm0, xmm0
    xorps   xmm1, xmm1
    call    sky_env_lightmap_rgb
    mov     edi, dword ptr [rsp + 8]
    mov     esi, eax
    lea     rdx, [rip + s44_lo_lm]
    call    rt_check_eq
    mov     rdi, 6000
    xorps   xmm0, xmm0
    xorps   xmm1, xmm1
    call    sky_env_sky_light_factor
    cvtsd2ss xmm0, xmm0
    movd    eax, xmm0
    mov     edi, dword ptr [rsp + 12]
    mov     esi, eax
    lea     rdx, [rip + s44_lo_fb]
    call    rt_check_eq
    mov     rdi, 6000
    xorps   xmm0, xmm0
    xorps   xmm1, xmm1
    call    sky_env_sky_light_level
    cvtsd2ss xmm0, xmm0
    movd    eax, xmm0
    mov     edi, dword ptr [rsp + 16]
    mov     esi, eax
    lea     rdx, [rip + s44_lo_lb]
    call    rt_check_eq
    mov     rdi, 6000
    xorps   xmm0, xmm0
    xorps   xmm1, xmm1
    call    sky_env_bees_stay_in_hive
    mov     edi, dword ptr [rsp + 20]
    mov     esi, eax
    lea     rdx, [rip + s44_lo_bees]
    call    rt_check_eq
    add     rsp, 96

    # ===================== 3. thunder is rain-gated ======================
    # raw (0, 1) is identical to clear weather at tick 6000
    mov     rdi, 6000
    xorps   xmm0, xmm0
    movsd   xmm1, qword ptr [rip + t44_one]
    call    sky_env_fog_color
    T44_EQ  0x00c0d8ff, s44_gate_fog
    mov     rdi, 6000
    xorps   xmm0, xmm0
    movsd   xmm1, qword ptr [rip + t44_one]
    call    sky_env_sky_light_color
    T44_EQ  0x00ffffff, s44_gate_slc
    mov     rdi, 6000
    xorps   xmm0, xmm0
    movsd   xmm1, qword ptr [rip + t44_one]
    call    sky_env_lightmap_rgb
    T44_EQ  0x00ffffff, s44_gate_lm
    mov     rdi, 6000
    xorps   xmm0, xmm0
    movsd   xmm1, qword ptr [rip + t44_one]
    call    sky_env_sky_light_factor
    cvtsd2ss xmm0, xmm0
    movd    eax, xmm0
    T44_EQ  0x3f800000, s44_gate_fb
    mov     rdi, 6000
    xorps   xmm0, xmm0
    movsd   xmm1, qword ptr [rip + t44_one]
    call    sky_env_sky_light_level
    cvtsd2ss xmm0, xmm0
    movd    eax, xmm0
    T44_EQ  0x41700000, s44_gate_lb
    mov     rdi, 6000
    xorps   xmm0, xmm0
    movsd   xmm1, qword ptr [rip + t44_one]
    call    sky_env_bees_stay_in_hive
    T44_EQ  0, s44_gate_bees

    # raw (0.25, 1.0): thunder layer = 0.25*1, rain remainder = 0
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t44_r025]
    movsd   xmm1, qword ptr [rip + t44_one]
    call    sky_env_fog_color
    T44_EQ  0x009bafd2, s44_mix_fog
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t44_r025]
    movsd   xmm1, qword ptr [rip + t44_one]
    call    sky_env_sky_light_color
    T44_EQ  0x00ededff, s44_mix_slc
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t44_r025]
    movsd   xmm1, qword ptr [rip + t44_one]
    call    sky_env_lightmap_rgb
    T44_EQ  0x00e7e7f7, s44_mix_lm
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t44_r025]
    movsd   xmm1, qword ptr [rip + t44_one]
    call    sky_env_sky_light_factor
    cvtsd2ss xmm0, xmm0
    movd    eax, xmm0
    T44_EQ  0x3f66599a, s44_mix_fb
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t44_r025]
    movsd   xmm1, qword ptr [rip + t44_one]
    call    sky_env_sky_light_level
    cvtsd2ss xmm0, xmm0
    movd    eax, xmm0
    T44_EQ  0x4158cc00, s44_mix_lb
    mov     rdi, 6000
    movsd   xmm0, qword ptr [rip + t44_r025]
    movsd   xmm1, qword ptr [rip + t44_one]
    call    sky_env_bees_stay_in_hive
    T44_EQ  1, s44_mix_bees

    # ===================== 4. BEES_STAY_IN_HIVE boundaries ===============
    mov     rdi, 12541
    xorps   xmm0, xmm0
    xorps   xmm1, xmm1
    call    sky_env_bees_stay_in_hive
    T44_EQ  0, s44_bees_0
    mov     rdi, 12542
    xorps   xmm0, xmm0
    xorps   xmm1, xmm1
    call    sky_env_bees_stay_in_hive
    T44_EQ  1, s44_bees_1
    mov     rdi, 23459
    xorps   xmm0, xmm0
    xorps   xmm1, xmm1
    call    sky_env_bees_stay_in_hive
    T44_EQ  1, s44_bees_2
    mov     rdi, 23460
    xorps   xmm0, xmm0
    xorps   xmm1, xmm1
    call    sky_env_bees_stay_in_hive
    T44_EQ  0, s44_bees_3
    mov     rdi, 23999
    xorps   xmm0, xmm0
    xorps   xmm1, xmm1
    call    sky_env_bees_stay_in_hive
    T44_EQ  0, s44_bees_4
    mov     rdi, 0
    xorps   xmm0, xmm0
    xorps   xmm1, xmm1
    call    sky_env_bees_stay_in_hive
    T44_EQ  0, s44_bees_5
    mov     rdi, 12542
    movsd   xmm0, qword ptr [rip + t44_two]
    xorps   xmm1, xmm1
    call    sky_env_bees_stay_in_hive
    T44_EQ  1, s44_bees_6
    mov     rdi, 23460
    movsd   xmm0, qword ptr [rip + t44_r025]
    xorps   xmm1, xmm1
    call    sky_env_bees_stay_in_hive
    T44_EQ  1, s44_bees_7
    mov     rdi, 23460
    xorps   xmm0, xmm0
    movsd   xmm1, qword ptr [rip + t44_one]
    call    sky_env_bees_stay_in_hive
    T44_EQ  0, s44_bees_8
    mov     rdi, 0
    movsd   xmm0, qword ptr [rip + t44_r025]
    movsd   xmm1, qword ptr [rip + t44_one]
    call    sky_env_bees_stay_in_hive
    T44_EQ  1, s44_bees_9
    mov     rdi, 0
    movsd   xmm0, qword ptr [rip + t44_m1]
    movsd   xmm1, qword ptr [rip + t44_m1]
    call    sky_env_bees_stay_in_hive
    T44_EQ  0, s44_bees_10
    mov     rdi, 23460
    movsd   xmm0, qword ptr [rip + t44_r05]
    movsd   xmm1, qword ptr [rip + t44_r05]
    call    sky_env_bees_stay_in_hive
    T44_EQ  1, s44_bees_11

    # ===================== 5. exhaustive 192,000-case FNV-1a hash =======
    mov     r12, 0xcbf29ce484222325
    xor     r13d, r13d                      # tick
.L44_hash_tick:
    cmp     r13d, 24000
    jge     .L44_hash_done
    xor     r14d, r14d                      # wx
.L44_hash_wx:
    cmp     r14d, 8
    jge     .L44_hash_next_tick
    lea     r10, [rip + t44_wx]
    mov     r11, r14
    shl     r11, 4
    mov     rdi, r13
    movsd   xmm0, qword ptr [r10 + r11]
    movsd   xmm1, qword ptr [r10 + r11 + 8]
    call    sky_env_fog_color
    mov     rdi, r12
    call    t44_mix32
    mov     r12, rax
    lea     r10, [rip + t44_wx]
    mov     r11, r14
    shl     r11, 4
    mov     rdi, r13
    movsd   xmm0, qword ptr [r10 + r11]
    movsd   xmm1, qword ptr [r10 + r11 + 8]
    call    sky_env_sky_light_color
    mov     rdi, r12
    call    t44_mix32
    mov     r12, rax
    lea     r10, [rip + t44_wx]
    mov     r11, r14
    shl     r11, 4
    mov     rdi, r13
    movsd   xmm0, qword ptr [r10 + r11]
    movsd   xmm1, qword ptr [r10 + r11 + 8]
    call    sky_env_lightmap_rgb
    mov     rdi, r12
    call    t44_mix32
    mov     r12, rax
    lea     r10, [rip + t44_wx]
    mov     r11, r14
    shl     r11, 4
    mov     rdi, r13
    movsd   xmm0, qword ptr [r10 + r11]
    movsd   xmm1, qword ptr [r10 + r11 + 8]
    call    sky_env_sky_light_factor
    cvtsd2ss xmm0, xmm0
    movd    eax, xmm0
    mov     rdi, r12
    call    t44_mix32
    mov     r12, rax
    lea     r10, [rip + t44_wx]
    mov     r11, r14
    shl     r11, 4
    mov     rdi, r13
    movsd   xmm0, qword ptr [r10 + r11]
    movsd   xmm1, qword ptr [r10 + r11 + 8]
    call    sky_env_sky_light_level
    cvtsd2ss xmm0, xmm0
    movd    eax, xmm0
    mov     rdi, r12
    call    t44_mix32
    mov     r12, rax
    lea     r10, [rip + t44_wx]
    mov     r11, r14
    shl     r11, 4
    mov     rdi, r13
    movsd   xmm0, qword ptr [r10 + r11]
    movsd   xmm1, qword ptr [r10 + r11 + 8]
    call    sky_env_bees_stay_in_hive
    movzx   eax, al
    xor     r12, rax
    mov     r9, 0x100000001b3
    imul    r12, r9
    inc     r14d
    jmp     .L44_hash_wx
.L44_hash_next_tick:
    inc     r13d
    jmp     .L44_hash_tick
.L44_hash_done:
    mov     rdi, r12
    mov     rsi, 0xb72f6d3fd951de82
    lea     rdx, [rip + s44_hash]
    call    rt_check_eq

    # ===================== 6. raster_set_tint ============================
    lea     r12, [rip + t44_fb]
    lea     r13, [rip + t44_zb]
    xor     edi, edi
    call    raster_set_texture
    xor     edi, edi
    call    raster_set_sampler
    xor     edi, edi
    call    raster_set_alpha_test
    mov     edi, 1
    mov     esi, 1
    call    raster_set_uv_scale
    # clear to 0
    mov     rdi, r12
    mov     esi, 32
    mov     edx, 32
    xor     ecx, ecx
    call    raster_clear
    # default white tint: draw white triangle -> white pixel
    mov     edi, 0x00ffffff
    call    raster_set_tint
    T44_EQ  1, s44_rs_ret
    mov     rdi, r12
    mov     esi, 32
    mov     edx, 32
    xor     ecx, ecx
    call    raster_clear
    T44_TRI t44_vw0, t44_vw1, t44_vw2, 0
    mov     edi, dword ptr [r12]
    mov     esi, 0x00ffffff
    lea     rdx, [rip + s44_rs_white]
    call    rt_check_eq
    # Test 0x808080 tint on white -> 0x808080
    mov     edi, 0x00808080
    call    raster_set_tint
    T44_EQ  1, s44_rs_ret2
    mov     rdi, r12
    mov     esi, 32
    mov     edx, 32
    xor     ecx, ecx
    call    raster_clear
    T44_TRI t44_vw0, t44_vw1, t44_vw2, 0
    mov     edi, dword ptr [r12]
    mov     esi, 0x00808080
    lea     rdx, [rip + s44_rs_8080]
    call    rt_check_eq
    # c08040 color * 807f40 tint -> 604010
    mov     edi, 0x00807f40
    call    raster_set_tint
    T44_EQ  1, s44_rs_ret3
    mov     rdi, r12
    mov     esi, 32
    mov     edx, 32
    xor     ecx, ecx
    call    raster_clear
    T44_TRI t44_vc0, t44_vc1, t44_vc2, 0
    mov     edi, dword ptr [r12]
    mov     esi, 0x00604010
    lea     rdx, [rip + s44_rs_round]
    call    rt_check_eq
    # high byte of tint must be masked: ff123456 -> 123456
    mov     edi, 0xff123456
    call    raster_set_tint
    T44_EQ  1, s44_rs_ret4
    mov     rdi, r12
    mov     esi, 32
    mov     edx, 32
    xor     ecx, ecx
    call    raster_clear
    T44_TRI t44_vw0, t44_vw1, t44_vw2, 0
    mov     edi, dword ptr [r12]
    mov     esi, 0x00123456
    lea     rdx, [rip + s44_rs_mask]
    call    rt_check_eq
    # reset white and draw abcdef? reuse t44_vf (ff00ff) -> check exact ff00ff
    mov     edi, 0x00ffffff
    call    raster_set_tint
    T44_EQ  1, s44_rs_ret5
    mov     rdi, r12
    mov     esi, 32
    mov     edx, 32
    xor     ecx, ecx
    call    raster_clear
    T44_TRI t44_vf0, t44_vf1, t44_vf2, 0
    mov     edi, dword ptr [r12]
    mov     esi, 0x00ff00ff
    lea     rdx, [rip + s44_rs_reset]
    call    rt_check_eq

    # ===================== 7. world_render terrain lightmap =============
    call    rt_arena_init
    mov     edi, 4443
    call    world_create
    mov     rbx, rax
    test    rbx, rbx
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + s44_w_create]
    call    rt_check_eq
    call    bb_builtin_table
    mov     rbp, rax
    test    rbp, rbp
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + s44_w_table]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    call    world_get_or_create_chunk
    test    rax, rax
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + s44_w_chunk]
    call    rt_check_eq
    # 16x16 stone platform at y=63
    xor     r12d, r12d
.L44_plat_x:
    xor     r13d, r13d
.L44_plat_z:
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, 63
    mov     ecx, r13d
    mov     r8d, 1
    call    world_set_block
    inc     r13d
    cmp     r13d, 16
    jl      .L44_plat_z
    inc     r12d
    cmp     r12d, 16
    jl      .L44_plat_x
    # camera
    lea     rdi, [rip + t44_cam]
    movsd   xmm0, qword ptr [rip + t44_aspect]
    call    camera_init
    lea     rdi, [rip + t44_cam]
    movsd   xmm0, qword ptr [rip + t44_camx]
    movsd   xmm1, qword ptr [rip + t44_camy]
    movsd   xmm2, qword ptr [rip + t44_camz]
    call    camera_set_position
    lea     rdi, [rip + t44_cam]
    movsd   xmm0, qword ptr [rip + t44_yaw]
    movsd   xmm1, qword ptr [rip + t44_pitch]
    call    camera_set_rotation
    # target legacy: flags=1, sky=1
    lea     r14, [rip + t44_tgt]
    lea     rax, [rip + t44_wfb]
    mov     qword ptr [r14 + 0], rax
    lea     rax, [rip + t44_wzb]
    mov     qword ptr [r14 + 8], rax
    mov     dword ptr [r14 + 16], T44_WW
    mov     dword ptr [r14 + 20], T44_WH
    mov     dword ptr [r14 + 24], 1
    mov     dword ptr [r14 + 28], 0x00000001
    mov     dword ptr [r14 + 32], 0x00000001
    mov     dword ptr [r14 + 36], 1
    mov     qword ptr [r14 + 40], 0
    mov     qword ptr [r14 + 48], 0
    mov     qword ptr [r14 + 56], 6000
    movsd   xmm0, qword ptr [rip + t44_zero]
    movsd   qword ptr [r14 + 64], xmm0
    movsd   qword ptr [r14 + 72], xmm0
    # render legacy
    mov     rdi, rbx
    mov     rsi, rbp
    lea     rdx, [rip + t44_cam]
    mov     rcx, r14
    call    t44_world_render
    mov     dword ptr [rsp + 24], eax
    mov     edi, eax
    mov     esi, 10
    call    t44_gt
    T44_EQ  1, s44_w_drawn
    # scan first drawn terrain pixel (zbuf < 1.0, fb nonzero and != sky 1)
    xor     ecx, ecx
    mov     dword ptr [rsp + 8], 0          # found flag
.L44_scan:
    cmp     ecx, T44_WN
    jge     .L44_scan_done
    lea     r10, [rip + t44_wzb]
    mov     eax, dword ptr [r10 + rcx*4]
    cmp     eax, 0x3f800000
    jae     .L44_scan_next
    lea     r10, [rip + t44_wfb]
    mov     eax, dword ptr [r10 + rcx*4]
    test    eax, eax
    jz      .L44_scan_next
    cmp     eax, 0x00000001
    je      .L44_scan_next
    mov     dword ptr [rsp + 0], eax        # base colour
    mov     dword ptr [rsp + 4], ecx        # base index
    mov     dword ptr [rsp + 8], 1
    jmp     .L44_scan_done
.L44_scan_next:
    inc     ecx
    jmp     .L44_scan
.L44_scan_done:
    mov     edi, dword ptr [rsp + 8]
    mov     esi, 1
    lea     rdx, [rip + s44_w_found]
    call    rt_check_eq

    # noon clear (flags bit2|bit3): lm=ffffff -> terrain pixel equals legacy base
    mov     dword ptr [r14 + 36], 13
    mov     qword ptr [r14 + 56], 6000
    xorps   xmm0, xmm0
    xorps   xmm1, xmm1
    movsd   qword ptr [r14 + 64], xmm0
    movsd   qword ptr [r14 + 72], xmm1
    mov     rdi, rbx
    mov     rsi, rbp
    lea     rdx, [rip + t44_cam]
    mov     rcx, r14
    call    t44_world_render
    lea     r10, [rip + t44_wfb]
    mov     ecx, dword ptr [rsp + 4]
    mov     edi, dword ptr [r10 + rcx*4]
    mov     esi, dword ptr [rsp + 0]
    lea     rdx, [rip + s44_w_noon]
    call    rt_check_eq

    # helper macro-like sequence: compare pixel to base * expected_lm
    # night clear (18000, 0,0): lm=474781
    mov     dword ptr [r14 + 36], 13
    mov     qword ptr [r14 + 56], 18000
    xorps   xmm0, xmm0
    xorps   xmm1, xmm1
    movsd   qword ptr [r14 + 64], xmm0
    movsd   qword ptr [r14 + 72], xmm1
    mov     rdi, rbx
    mov     rsi, rbp
    lea     rdx, [rip + t44_cam]
    mov     rcx, r14
    call    t44_world_render
    lea     r10, [rip + t44_wfb]
    mov     ecx, dword ptr [rsp + 4]
    mov     r15d, dword ptr [r10 + rcx*4]
    mov     edi, dword ptr [rsp + 0]
    mov     esi, 0x00474781
    call    t44_mul_tint
    mov     edi, r15d
    mov     esi, eax
    lea     rdx, [rip + s44_w_night]
    call    rt_check_eq

    # midnight flags bit2 only (5): weather fields ignored -> clear lm 474781
    mov     dword ptr [r14 + 36], 5
    mov     qword ptr [r14 + 56], 18000
    movsd   xmm0, qword ptr [rip + t44_one]
    movsd   qword ptr [r14 + 64], xmm0
    movsd   qword ptr [r14 + 72], xmm0
    mov     rdi, rbx
    mov     rsi, rbp
    lea     rdx, [rip + t44_cam]
    mov     rcx, r14
    call    t44_world_render
    lea     r10, [rip + t44_wfb]
    mov     ecx, dword ptr [rsp + 4]
    mov     r15d, dword ptr [r10 + rcx*4]
    mov     edi, dword ptr [rsp + 0]
    mov     esi, 0x00474781
    call    t44_mul_tint
    mov     edi, r15d
    mov     esi, eax
    lea     rdx, [rip + s44_w_b2only]
    call    rt_check_eq

    # noon rain=1, thunder=0 -> lm=c2c2e6
    mov     dword ptr [r14 + 36], 13
    mov     qword ptr [r14 + 56], 6000
    movsd   xmm0, qword ptr [rip + t44_one]
    xorps   xmm1, xmm1
    movsd   qword ptr [r14 + 64], xmm0
    movsd   qword ptr [r14 + 72], xmm1
    mov     rdi, rbx
    mov     rsi, rbp
    lea     rdx, [rip + t44_cam]
    mov     rcx, r14
    call    t44_world_render
    lea     r10, [rip + t44_wfb]
    mov     ecx, dword ptr [rsp + 4]
    mov     r15d, dword ptr [r10 + rcx*4]
    mov     edi, dword ptr [rsp + 0]
    mov     esi, 0x00c2c2e6
    call    t44_mul_tint
    mov     edi, r15d
    mov     esi, eax
    lea     rdx, [rip + s44_w_rain]
    call    rt_check_eq

    # noon rain=1, thunder=1 -> lm=9a9acf
    mov     dword ptr [r14 + 36], 13
    mov     qword ptr [r14 + 56], 6000
    movsd   xmm0, qword ptr [rip + t44_one]
    movsd   xmm1, qword ptr [rip + t44_one]
    movsd   qword ptr [r14 + 64], xmm0
    movsd   qword ptr [r14 + 72], xmm1
    mov     rdi, rbx
    mov     rsi, rbp
    lea     rdx, [rip + t44_cam]
    mov     rcx, r14
    call    t44_world_render
    lea     r10, [rip + t44_wfb]
    mov     ecx, dword ptr [rsp + 4]
    mov     r15d, dword ptr [r10 + rcx*4]
    mov     edi, dword ptr [rsp + 0]
    mov     esi, 0x009a9acf
    call    t44_mul_tint
    mov     edi, r15d
    mov     esi, eax
    lea     rdx, [rip + s44_w_thund]
    call    rt_check_eq

    # night rain=1, thunder=0 -> lm=474781 (same as night clear)
    mov     dword ptr [r14 + 36], 13
    mov     qword ptr [r14 + 56], 18000
    movsd   xmm0, qword ptr [rip + t44_one]
    xorps   xmm1, xmm1
    movsd   qword ptr [r14 + 64], xmm0
    movsd   qword ptr [r14 + 72], xmm1
    mov     rdi, rbx
    mov     rsi, rbp
    lea     rdx, [rip + t44_cam]
    mov     rcx, r14
    call    t44_world_render
    lea     r10, [rip + t44_wfb]
    mov     ecx, dword ptr [rsp + 4]
    mov     r15d, dword ptr [r10 + rcx*4]
    mov     edi, dword ptr [rsp + 0]
    mov     esi, 0x00474781
    call    t44_mul_tint
    mov     edi, r15d
    mov     esi, eax
    lea     rdx, [rip + s44_w_nrain]
    call    rt_check_eq

    # world_render_frame must restore white tint: draw ff00ff triangle after render
    lea     r12, [rip + t44_fb]
    lea     r13, [rip + t44_zb]
    mov     rdi, r12
    mov     esi, 32
    mov     edx, 32
    xor     ecx, ecx
    call    raster_clear
    T44_TRI t44_vf0, t44_vf1, t44_vf2, 0
    mov     edi, dword ptr [r12]
    mov     esi, 0x00ff00ff
    lea     rdx, [rip + s44_w_reset]
    call    rt_check_eq
    # restore white tint for any later tests
    mov     edi, 0x00ffffff
    call    raster_set_tint

    add     rsp, 96
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# t44_gt(edi=a, esi=b) -> eax = (a > b) ? 1 : 0
# ---------------------------------------------------------------------------
.type t44_gt, @function
t44_gt:
    cmp     edi, esi
    setg    al
    movzx   eax, al
    ret

.section .note.GNU-stack,"",@progbits
