.intel_syntax noprefix

# ===========================================================================
# Slice 9 self-test: BitSet, PalettedContainer, LevelChunk facade, VoxelShape,
# intra-chunk light propagation
# ===========================================================================

.section .bss
.align 16
s9_spec:  .zero 32
s9_out:   .zero 40
s9_emis:  .zero 128
s9_drain: .zero 200

.section .rodata
.align 8
d_zero:     .double 0.0
d_half:     .double 0.5
d_one:      .double 1.0
d_1_5:      .double 1.5
d_two:      .double 2.0
d_2_5:      .double 2.5
d_three:    .double 3.0
d_13:       .double 13.0
d_neg1:     .double -1.0
d_neg_half: .double -0.5
d_ten:      .double 10.0
s9_st_nope: .asciz "NOPE"
s9_st_empt: .asciz "EMPT"

# --- bitset names ---
nm9_bs_create:    .asciz "bs.create(130).nonnull"
nm9_bs_size:      .asciz "bs.size=130"
nm9_bs_words:     .asciz "bs.wordCount=3"
nm9_bs_empty0:    .asciz "bs.init.isEmpty=1"
nm9_bs_card0:     .asciz "bs.init.cardinality=0"
nm9_bs_len0:      .asciz "bs.init.length=0"
nm9_bs_w0:        .asciz "bs.init.word(0)=0"
nm9_bs_woob:      .asciz "bs.word(3)=0 OOB"
nm9_bs_get0:      .asciz "bs.get(0)=0"
nm9_bs_getoob:    .asciz "bs.get(130)=-1"
nm9_bs_setoob:    .asciz "bs.set(130)=0"
nm9_bs_resetoob:  .asciz "bs.reset(130)=0"
nm9_bs_set0:      .asciz "bs.set(0)=1"
nm9_bs_set64:     .asciz "bs.set(64)=1"
nm9_bs_set127:    .asciz "bs.set(127)=1"
nm9_bs_set129:    .asciz "bs.set(129)=1"
nm9_bs_get0b:     .asciz "bs.get(0)=1"
nm9_bs_get64:     .asciz "bs.get(64)=1"
nm9_bs_get127:    .asciz "bs.get(127)=1"
nm9_bs_get129:    .asciz "bs.get(129)=1"
nm9_bs_get1:      .asciz "bs.get(1)=0"
nm9_bs_card4:     .asciz "bs.cardinality=4"
nm9_bs_len130:    .asciz "bs.length=130"
nm9_bs_empty0b:   .asciz "bs.isEmpty=0"
nm9_bs_ns0:       .asciz "bs.nextSet(0)=0"
nm9_bs_ns1:       .asciz "bs.nextSet(1)=64"
nm9_bs_ns65:      .asciz "bs.nextSet(65)=127"
nm9_bs_ns128:     .asciz "bs.nextSet(128)=129"
nm9_bs_ns129:     .asciz "bs.nextSet(129)=129"
nm9_bs_ns130:     .asciz "bs.nextSet(130)=-1"
nm9_bs_ps129:     .asciz "bs.prevSet(129)=129"
nm9_bs_ps128:     .asciz "bs.prevSet(128)=127"
nm9_bs_ps126:     .asciz "bs.prevSet(126)=64"
nm9_bs_ps63:      .asciz "bs.prevSet(63)=0"
nm9_bs_ps0:       .asciz "bs.prevSet(0)=0"
nm9_bs_psneg:     .asciz "bs.prevSet(-1)=-1"
nm9_bs_nc0:       .asciz "bs.nextClear(0)=1"
nm9_bs_nc127:     .asciz "bs.nextClear(127)=128"
nm9_bs_nc129:     .asciz "bs.nextClear(129)=-1"
nm9_bs_pc129:     .asciz "bs.prevClear(129)=128"
nm9_bs_pc127:     .asciz "bs.prevClear(127)=126"
nm9_bs_pc0:       .asciz "bs.prevClear(0)=-1"
nm9_bs_reset0:    .asciz "bs.reset(0)=1"
nm9_bs_get0c:     .asciz "bs.get(0)=0 after reset"
nm9_bs_ns0b:      .asciz "bs.nextSet(0)=64 after reset"
nm9_bs_flip0:     .asciz "bs.flip(0)=1"
nm9_bs_get0d:     .asciz "bs.get(0)=1 after flip"
nm9_bs_flip0b:    .asciz "bs.flip(0)=1 again"
nm9_bs_get0e:     .asciz "bs.get(0)=0 after flip"
nm9_bs_sv1:       .asciz "bs.setValue(5,1)=1"
nm9_bs_svget1:    .asciz "bs.get(5)=1"
nm9_bs_sv0:       .asciz "bs.setValue(5,0)=1"
nm9_bs_svget0:    .asciz "bs.get(5)=0"
nm9_bs_setall:    .asciz "bs.setAll=1"
nm9_bs_allcard:   .asciz "bs.setAll.cardinality=130"
nm9_bs_allg0:     .asciz "bs.setAll.get(0)=1"
nm9_bs_allg129:   .asciz "bs.setAll.get(129)=1"
nm9_bs_alloob:    .asciz "bs.setAll.get(130)=-1"
nm9_bs_alllen:    .asciz "bs.setAll.length=130"
nm9_bs_allnc:     .asciz "bs.setAll.nextClear=-1"
nm9_bs_allempty:  .asciz "bs.setAll.isEmpty=0"
nm9_bs_tailword:  .asciz "bs.setAll.word(2)=3 (masked tail)"
nm9_bs_clearall:  .asciz "bs.clearAll=1"
nm9_bs_card0b:    .asciz "bs.clearAll.cardinality=0"
nm9_bs_empty0c:   .asciz "bs.clearAll.isEmpty=1"
nm9_bs_len0b:     .asciz "bs.clearAll.length=0"
nm9_bs_ns0c:      .asciz "bs.clearAll.nextSet(0)=-1"
nm9_bs_ps0b:      .asciz "bs.clearAll.prevSet(129)=-1"
nm9_bs_nc0b:      .asciz "bs.clearAll.nextClear(0)=0"
nm9_bs_pc0b:      .asciz "bs.clearAll.prevClear(129)=129"
nm9_bs64_create:  .asciz "bs.create(64).nonnull"
nm9_bs64_words:   .asciz "bs64.wordCount=1"
nm9_bs64_setall:  .asciz "bs64.setAll=1"
nm9_bs64_w0:      .asciz "bs64.word(0)=-1 full 64 bits"
nm9_bs64_card:    .asciz "bs64.cardinality=64"
nm9_bs64_nc:      .asciz "bs64.nextClear=-1"
nm9_bs0_create:   .asciz "bs.create(0).nonnull"
nm9_bs0_size:     .asciz "bs0.size=0"
nm9_bs0_words:    .asciz "bs0.wordCount=0"
nm9_bs0_empty:    .asciz "bs0.isEmpty=1"
nm9_bs0_get:      .asciz "bs0.get(0)=-1"
nm9_bs0_set:      .asciz "bs0.set(0)=0"
nm9_bs0_setall:   .asciz "bs0.setAll=1"
nm9_bs0_clearall: .asciz "bs0.clearAll=1"
nm9_bs0_card:     .asciz "bs0.cardinality=0"
nm9_bs0_ns:       .asciz "bs0.nextSet(0)=-1"
nm9_bs0_ps:       .asciz "bs0.prevSet(0)=-1"
nm9_bs_w_null:    .asciz "bs.wordCount(NULL)=0"
nm9_bs_size_null: .asciz "bs.size(NULL)=0"
nm9_bs_get_null:  .asciz "bs.get(NULL)=-1"
nm9_bs_set_null:  .asciz "bs.set(NULL)=0"
nm9_bs_reset_null: .asciz "bs.reset(NULL)=0"
nm9_bs_flip_null: .asciz "bs.flip(NULL)=0"
nm9_bs_sv_null:   .asciz "bs.setValue(NULL)=0"
nm9_bs_card_null: .asciz "bs.cardinality(NULL)=0"
nm9_bs_empty_null: .asciz "bs.isEmpty(NULL)=1"
nm9_bs_len_null:  .asciz "bs.length(NULL)=0"
nm9_bs_ns_null:   .asciz "bs.nextSet(NULL)=-1"
nm9_bs_ps_null:   .asciz "bs.prevSet(NULL)=-1"
nm9_bs_clear_null: .asciz "bs.clearAll(NULL)=0"
nm9_bs_setall_null: .asciz "bs.setAll(NULL)=0"
nm9_bs_a_create:  .asciz "bs.a.create.nonnull"
nm9_bs_b_create:  .asciz "bs.b.create.nonnull"
nm9_bs_c_create:  .asciz "bs.c.create.nonnull"
nm9_bs_a_card:    .asciz "bs.a.cardinality=3"
nm9_bs_b_card:    .asciz "bs.b.cardinality=3"
nm9_bs_int_yes:   .asciz "bs.intersects(a,b)=1"
nm9_bs_int_no:    .asciz "bs.intersects(a,c)=0"
nm9_bs_eq_ab:     .asciz "bs.equals(a,b)=0"
nm9_bs_eq_aa:     .asciz "bs.equals(a,a)=1"
nm9_bs_eq_null:   .asciz "bs.equals(NULL,a)=0"
nm9_bs_and_ret:   .asciz "bs.and(c,b)=1"
nm9_bs_and_card:  .asciz "bs.and.cardinality=2"
nm9_bs_and_g2:    .asciz "bs.and.get(2)=1"
nm9_bs_and_g65:   .asciz "bs.and.get(65)=1"
nm9_bs_and_g0:    .asciz "bs.and.get(0)=0"
nm9_bs_and_g64:   .asciz "bs.and.get(64)=0"
nm9_bs_or_ret:    .asciz "bs.or(c,b)=1"
nm9_bs_or_card:   .asciz "bs.or.cardinality=4"
nm9_bs_or_g0:     .asciz "bs.or.get(0)=1"
nm9_bs_or_g64:    .asciz "bs.or.get(64)=1"
nm9_bs_xor_ret:   .asciz "bs.xor(c,b)=1"
nm9_bs_xor_card:  .asciz "bs.xor.cardinality=2"
nm9_bs_xor_g0:    .asciz "bs.xor.get(0)=1"
nm9_bs_xor_g2:    .asciz "bs.xor.get(2)=0"
nm9_bs_xor_g64:   .asciz "bs.xor.get(64)=1"
nm9_bs_andnot_ret: .asciz "bs.andNot(c,b)=1"
nm9_bs_andnot_card: .asciz "bs.andNot.cardinality=1"
nm9_bs_andnot_g0: .asciz "bs.andNot.get(0)=1"
nm9_bs_andnot_g2: .asciz "bs.andNot.get(2)=0"
nm9_bs_mismatch_and: .asciz "bs.and(a,bs64.nbits mismatch)=0"
nm9_bs_mismatch_or: .asciz "bs.or(a,bs64.nbits mismatch)=0"
nm9_bs_mismatch_eq: .asciz "bs.equals(a,bs64)=0"
nm9_bs_and_null:  .asciz "bs.and(a,NULL)=0"

# --- paletted container names ---
nm9_pc_create:    .asciz "pc.create(5).nonnull"
nm9_pc_get0:      .asciz "pc.single.get(0)=5"
nm9_pc_get4095:   .asciz "pc.single.get(4095)=5"
nm9_pc_bits0:     .asciz "pc.single.bits=0"
nm9_pc_mode0:     .asciz "pc.single.mode=0"
nm9_pc_pc1:       .asciz "pc.single.paletteCount=1"
nm9_pc_pa0:       .asciz "pc.single.paletteAt(0)=5"
nm9_pc_pa1:       .asciz "pc.single.paletteAt(1)=-1"
nm9_pc_cnt5:      .asciz "pc.single.count(5)=4096"
nm9_pc_cnt6:      .asciz "pc.single.count(6)=0"
nm9_pc_set0:      .asciz "pc.set(0,7)=1"
nm9_pc_mode1:     .asciz "pc.afterSet.mode=1"
nm9_pc_bits4:     .asciz "pc.afterSet.bits=4"
nm9_pc_pc2:       .asciz "pc.afterSet.paletteCount=2"
nm9_pc_pa0b:      .asciz "pc.afterSet.paletteAt(0)=5"
nm9_pc_pa1b:      .asciz "pc.afterSet.paletteAt(1)=7"
nm9_pc_get0b:     .asciz "pc.afterSet.get(0)=7"
nm9_pc_get1:      .asciz "pc.afterSet.get(1)=5"
nm9_pc_cnt5b:     .asciz "pc.afterSet.count(5)=4095"
nm9_pc_cnt7:      .asciz "pc.afterSet.count(7)=1"
nm9_pc_get4096:   .asciz "pc.get(4096)=-1"
nm9_pc_getneg:    .asciz "pc.get(-1)=-1"
nm9_pc_set4096:   .asciz "pc.set(4096)=0"
nm9_pc_setneg:    .asciz "pc.set(-1)=0"
nm9_pc_single_same: .asciz "pc.single.setSame=1"
nm9_pc_single_mode: .asciz "pc.single.setSame.mode=0"
nm9_pc_addret:    .asciz "pc.add14returns=14"
nm9_pc_bits4b:    .asciz "pc.after14.bits=4"
nm9_pc_pc16:      .asciz "pc.after14.paletteCount=16"
nm9_pc_g10:       .asciz "pc.after14.get(10)=100"
nm9_pc_g23:       .asciz "pc.after14.get(23)=113"
nm9_pc_g0c:       .asciz "pc.after14.get(0)=7"
nm9_pc_g1b:       .asciz "pc.after14.get(1)=5"
nm9_pc_grow:      .asciz "pc.set17th=1"
nm9_pc_bits8:     .asciz "pc.afterGrow.bits=8"
nm9_pc_pc17:      .asciz "pc.afterGrow.paletteCount=17"
nm9_pc_mode1b:    .asciz "pc.afterGrow.mode=1"
nm9_pc_isglob0:   .asciz "pc.afterGrow.isGlobal=0"
nm9_pc_g24:       .asciz "pc.afterGrow.get(24)=114"
nm9_pc_g23b:      .asciz "pc.afterGrow.get(23)=113"
nm9_pc_g10b:      .asciz "pc.afterGrow.get(10)=100"
nm9_pc_g1c:       .asciz "pc.afterGrow.get(1)=5"
nm9_pc_g0d:       .asciz "pc.afterGrow.get(0)=7"
nm9_pc_cnt5c:     .asciz "pc.afterGrow.count(5)=4080"
nm9_pc_cnt114:    .asciz "pc.afterGrow.count(114)=1"
nm9_pc_cnt7b:     .asciz "pc.afterGrow.count(7)=1"
nm9_pc_dup:       .asciz "pc.set(50,100)=1"
nm9_pc_dup_pc:    .asciz "pc.dup.paletteCount=17"
nm9_pc_dup_g:     .asciz "pc.dup.get(50)=100"
nm9_pc_dup_cnt:   .asciz "pc.dup.count(100)=2"
nm9_pc_pa16:      .asciz "pc.paletteAt(16)=114"
nm9_pc_pa17:      .asciz "pc.paletteAt(17)=-1"

nm9_pc2_create:   .asciz "pc2.create(0).nonnull"
nm9_pc2_loopok:   .asciz "pc2.fill255returns=255"
nm9_pc2_pc256:    .asciz "pc2.after255.paletteCount=256"
nm9_pc2_bits8:    .asciz "pc2.after255.bits=8"
nm9_pc2_mode1:    .asciz "pc2.after255.mode=1"
nm9_pc2_g0:       .asciz "pc2.get(0)=1000"
nm9_pc2_g254:     .asciz "pc2.get(254)=1254"
nm9_pc2_g255:     .asciz "pc2.get(255)=0"
nm9_pc2_g4095:    .asciz "pc2.get(4095)=0"
nm9_pc2_set257:   .asciz "pc2.set(255,9999)=1"
nm9_pc2_mode2:    .asciz "pc2.overflow.mode=2"
nm9_pc2_bits32:   .asciz "pc2.overflow.bits=32"
nm9_pc2_isglob:   .asciz "pc2.overflow.isGlobal=1"
nm9_pc2_pcneg:    .asciz "pc2.overflow.paletteCount=-1"
nm9_pc2_paneg:    .asciz "pc2.overflow.paletteAt(0)=-1"
nm9_pc2_g0b:      .asciz "pc2.overflow.get(0)=1000"
nm9_pc2_g254b:    .asciz "pc2.overflow.get(254)=1254"
nm9_pc2_g255b:    .asciz "pc2.overflow.get(255)=9999"
nm9_pc2_g4095b:   .asciz "pc2.overflow.get(4095)=0"
nm9_pc2_cnt9999:  .asciz "pc2.overflow.count(9999)=1"
nm9_pc2_cnt0:     .asciz "pc2.overflow.count(0)=3840"
nm9_pc2_set256:   .asciz "pc2.global.set(256,777)=1"
nm9_pc2_g256:     .asciz "pc2.global.get(256)=777"
nm9_pc2_fill:     .asciz "pc2.fill(42)=1"
nm9_pc2_fillmode: .asciz "pc2.fill.mode=0"
nm9_pc2_fillbits: .asciz "pc2.fill.bits=0"
nm9_pc2_fillglob: .asciz "pc2.fill.isGlobal=0"
nm9_pc2_fillg0:   .asciz "pc2.fill.get(0)=42"
nm9_pc2_fillg4095: .asciz "pc2.fill.get(4095)=42"
nm9_pc2_fillcnt:  .asciz "pc2.fill.count(42)=4096"
nm9_pc2_fillpc:   .asciz "pc2.fill.paletteCount=1"
nm9_pc2_fillpa0:  .asciz "pc2.fill.paletteAt(0)=42"
nm9_pc2_fillpa1:  .asciz "pc2.fill.paletteAt(1)=-1"

nm9_pc3_create:   .asciz "pc3.create(3).nonnull"
nm9_pc3_xyzset:   .asciz "pc3.setXYZ(2,3,4,9)=1"
nm9_pc3_xyzget:   .asciz "pc3.getXYZ(2,3,4)=9"
nm9_pc3_idx834:   .asciz "pc3.get(834)=9"
nm9_pc3_xyzdef:   .asciz "pc3.getXYZ(0,0,0)=3"
nm9_pc3_badxs:    .asciz "pc3.setXYZ(x=16)=0"
nm9_pc3_badxg:    .asciz "pc3.getXYZ(x=16)=-1"
nm9_pc3_badys:    .asciz "pc3.setXYZ(y=16)=0"
nm9_pc3_badyg:    .asciz "pc3.getXYZ(y=16)=-1"
nm9_pc3_badzs:    .asciz "pc3.setXYZ(z=16)=0"
nm9_pc3_badzg:    .asciz "pc3.getXYZ(z=16)=-1"

nm9_pc_null_get:  .asciz "pc.get(NULL)=-1"
nm9_pc_null_set:  .asciz "pc.set(NULL)=0"
nm9_pc_null_fill: .asciz "pc.fill(NULL)=0"
nm9_pc_null_cnt:  .asciz "pc.count(NULL)=0"
nm9_pc_null_pc:   .asciz "pc.paletteCount(NULL)=0"
nm9_pc_null_pa:   .asciz "pc.paletteAt(NULL)=-1"
nm9_pc_null_bits: .asciz "pc.bits(NULL)=-1"
nm9_pc_null_mode: .asciz "pc.mode(NULL)=-1"
nm9_pc_null_glob: .asciz "pc.isGlobal(NULL)=0"
nm9_pc_null_gx:   .asciz "pc.getXYZ(NULL)=-1"
nm9_pc_null_sx:   .asciz "pc.setXYZ(NULL)=0"

# --- levelchunk names ---
nm9_lc_create:    .asciz "lc.create.nonnull"
nm9_lc_x:         .asciz "lc.x=-3"
nm9_lc_z:         .asciz "lc.z=7"
nm9_lc_grid:      .asciz "lc.grid.nonnull"
nm9_lc_light:     .asciz "lc.light.nonnull"
nm9_lc_bticks:    .asciz "lc.blockTicks.nonnull"
nm9_lc_fticks:    .asciz "lc.fluidTicks.nonnull"
nm9_lc_status0:   .asciz "lc.status.init=0"
nm9_lc_full0:     .asciz "lc.init.isFull=0"
nm9_lc_setst11:   .asciz "lc.setStatus(11)=1"
nm9_lc_full1:     .asciz "lc.isFull=1 after FULL"
nm9_lc_status11:  .asciz "lc.status=11"
nm9_lc_setst12:   .asciz "lc.setStatus(12)=0"
nm9_lc_status11b: .asciz "lc.status still 11"
nm9_lc_setstneg:  .asciz "lc.setStatus(-1)=0"
nm9_lc_status11c: .asciz "lc.status still 11 after -1"
nm9_lc_st0_len:   .asciz "lc.statusName(0).len=5"
nm9_lc_st0_id:    .asciz "lc.statusId(EMPTY)=0"
nm9_lc_st11_len:  .asciz "lc.statusName(11).len=4"
nm9_lc_st11_id:   .asciz "lc.statusId(FULL)=11"
nm9_lc_st5_len:   .asciz "lc.statusName(5).len=7"
nm9_lc_st5_id:    .asciz "lc.statusId(SURFACE)=5"
nm9_lc_st_bad_ok: .asciz "lc.statusName(12).ok=0"
nm9_lc_st_bad_id: .asciz "lc.statusId(NOPE)=-1"
nm9_lc_st_prefix: .asciz "lc.statusId(EMPT)=-1"
nm9_lc_dirty0:    .asciz "lc.isDirty.init=0"
nm9_lc_cleardirty: .asciz "lc.clearDirty=1"
nm9_lc_hmr4_0:    .asciz "lc.heightmapReady(4)=0"
nm9_lc_hm4:       .asciz "lc.heightmap(4).nonnull"
nm9_lc_hmr4_1:    .asciz "lc.heightmapReady(4)=1"
nm9_lc_hm4_type:  .asciz "lc.heightmap(4).type=4"
nm9_lc_hmr0:      .asciz "lc.heightmapReady(0)=0 lazy"
nm9_lc_hm6:       .asciz "lc.heightmap(6)=0"
nm9_lc_hmr6:      .asciz "lc.heightmapReady(6)=0"
nm9_lc_hmneg:     .asciz "lc.heightmap(-1)=0"
nm9_lc_gb0:       .asciz "lc.getBlock(0,0,0)=0"
nm9_lc_gb_x16:    .asciz "lc.getBlock(x=16)=-1"
nm9_lc_gb_zneg:   .asciz "lc.getBlock(z=-1)=-1"
nm9_lc_sb1:       .asciz "lc.setBlock(2,64,3,10)=1"
nm9_lc_dirty1:    .asciz "lc.isDirty=1 after set"
nm9_lc_cleardirty2: .asciz "lc.clearDirty=1 second"
nm9_lc_dirty0b:   .asciz "lc.isDirty=0 after clear"
nm9_lc_sb2:       .asciz "lc.setBlock(5,100,6,20)=1"
nm9_lc_sb3:       .asciz "lc.setBlock(15,319,15,7)=1"
nm9_lc_sb4:       .asciz "lc.setBlock(0,-64,0,9)=1"
nm9_lc_gb1:       .asciz "lc.getBlock(2,64,3)=10"
nm9_lc_gb2:       .asciz "lc.getBlock(5,100,6)=20"
nm9_lc_gb3:       .asciz "lc.getBlock(15,319,15)=7"
nm9_lc_gb4:       .asciz "lc.getBlock(0,-64,0)=9"
nm9_lc_gb5:       .asciz "lc.getBlock(3,64,3)=0"
nm9_lc_sb_x16:    .asciz "lc.setBlock(x=16)=0"
nm9_lc_sb_zneg:   .asciz "lc.setBlock(z=-1)=0"
nm9_lc_sb_y320:   .asciz "lc.setBlock(y=320)=0"
nm9_lc_gb_y320:   .asciz "lc.getBlock(y=320)=-1"
nm9_lc_gb_ym65:   .asciz "lc.getBlock(y=-65)=-1"
nm9_lc_prime:     .asciz "lc.primeHeightmap(4)=1"
nm9_lc_hmt23:     .asciz "lc.hm4.highest(2,3)=64"
nm9_lc_hmt56:     .asciz "lc.hm4.highest(5,6)=100"
nm9_lc_hmt1515:   .asciz "lc.hm4.highest(15,15)=319"
nm9_lc_hmt00:     .asciz "lc.hm4.highest(0,0)=-64"
nm9_lc_hmt11:     .asciz "lc.hm4.highest(1,1)=-65 empty"
nm9_lc_sb5:       .asciz "lc.setBlock(2,200,3,30)=1"
nm9_lc_upd:       .asciz "lc.heightmapUpdateColumn(2,3)=1"
nm9_lc_hmt23b:    .asciz "lc.hm4.highest(2,3)=200 updated"
nm9_lc_hmt23_old: .asciz "lc.hm4.highest(5,6) still 100"
nm9_lc_prime2:    .asciz "lc.primeHeightmap(2,pred30)=1"
nm9_lc_hm2t23:    .asciz "lc.hm2.highest(2,3)=200"
nm9_lc_hm2t56:    .asciz "lc.hm2.highest(5,6)=-65 (state20 rejected)"
nm9_lc_hm2t1515:  .asciz "lc.hm2.highest(15,15)=-65 (state7 rejected)"
nm9_lc_hm2t00:    .asciz "lc.hm2.highest(0,0)=-65 (state9 rejected)"
nm9_lc_bl0:       .asciz "lc.blockLight(1,2,3)=0"
nm9_lc_blset:     .asciz "lc.setBlockLight(1,2,3,11)=1"
nm9_lc_blget:     .asciz "lc.blockLight(1,2,3)=11"
nm9_lc_sl0:       .asciz "lc.skyLight(1,2,3)=0"
nm9_lc_slset:     .asciz "lc.setSkyLight(7,64,8,15)=1"
nm9_lc_slget:     .asciz "lc.skyLight(7,64,8)=15"
nm9_lc_bl_badx_s: .asciz "lc.setBlockLight(x=16)=0"
nm9_lc_bl_badx_g: .asciz "lc.blockLight(x=16)=-1"
nm9_lc_fill:      .asciz "lc.fillSection(0,77,12,15)=1"
nm9_lc_fill_b:    .asciz "lc.fill.getBlock(5,-64,6)=77"
nm9_lc_fill_bl:   .asciz "lc.fill.blockLight(5,-64,6)=12"
nm9_lc_fill_sl:   .asciz "lc.fill.skyLight(5,-64,6)=15"
nm9_lc_fill_next: .asciz "lc.fill.getBlock(5,-48,6)=0 (next section)"
nm9_lc_fill_bad:  .asciz "lc.fillSection(24)=0"
nm9_lc_nonair:    .asciz "lc.nonAir=4100"
nm9_lc_bt1:       .asciz "lc.scheduleBlockTick[0]=1"
nm9_lc_bt2:       .asciz "lc.scheduleBlockTick[1]=1"
nm9_lc_ft1:       .asciz "lc.scheduleFluidTick[0]=1"
nm9_lc_bt_next5:  .asciz "lc.nextBlockTick=5"
nm9_lc_ft_next3:  .asciz "lc.nextFluidTick=3"
nm9_lc_bt_drain:  .asciz "lc.drainBlockTicks(10,max4)=2"
nm9_lc_bt_s0:     .asciz "lc.drainBlock[0].state=222"
nm9_lc_bt_s1:     .asciz "lc.drainBlock[1].state=111"
nm9_lc_bt_t0:     .asciz "lc.drainBlock[0].trigger=5"
nm9_lc_bt_t1:     .asciz "lc.drainBlock[1].trigger=10"
nm9_lc_bt_drain0: .asciz "lc.drainBlockTicks again=0"
nm9_lc_ft_drain:  .asciz "lc.drainFluidTicks(3,max4)=1"
nm9_lc_ft_s0:     .asciz "lc.drainFluid[0].state=333"
nm9_lc_bt_none:   .asciz "lc.nextBlockTick=-1"
nm9_lc_ft_none:   .asciz "lc.nextFluidTick=-1"
nm9_lc_drain_bad: .asciz "lc.drainBlockTicks(max=0)=-1"
nm9_lc_sched_null: .asciz "lc.scheduleBlockTick(NULL)=0"
nm9_lc_fsched_null: .asciz "lc.scheduleFluidTick(NULL)=0"
nm9_lc_x_null:    .asciz "lc.x(NULL)=0"
nm9_lc_z_null:    .asciz "lc.z(NULL)=0"
nm9_lc_status_null: .asciz "lc.status(NULL)=-1"
nm9_lc_setst_null: .asciz "lc.setStatus(NULL)=0"
nm9_lc_full_null: .asciz "lc.isFull(NULL)=0"
nm9_lc_grid_null: .asciz "lc.grid(NULL)=0"
nm9_lc_light_null: .asciz "lc.light(NULL)=0"
nm9_lc_bt_null:   .asciz "lc.blockTicks(NULL)=0"
nm9_lc_ft_null:   .asciz "lc.fluidTicks(NULL)=0"
nm9_lc_hm_null:   .asciz "lc.heightmap(NULL)=0"
nm9_lc_hmr_null:  .asciz "lc.heightmapReady(NULL)=0"
nm9_lc_prime_null: .asciz "lc.primeHeightmap(NULL)=0"
nm9_lc_gb_null:   .asciz "lc.getBlock(NULL)=-1"
nm9_lc_sb_null:   .asciz "lc.setBlock(NULL)=0"
nm9_lc_bl_null:   .asciz "lc.getBlockLight(NULL)=-1"
nm9_lc_sbl_null:  .asciz "lc.setBlockLight(NULL)=0"
nm9_lc_sl_null:   .asciz "lc.getSkyLight(NULL)=-1"
nm9_lc_ssl_null:  .asciz "lc.setSkyLight(NULL)=0"
nm9_lc_fill_null: .asciz "lc.fillSection(NULL)=0"
nm9_lc_drainb_null: .asciz "lc.drainBlockTicks(NULL)=-1"
nm9_lc_drainf_null: .asciz "lc.drainFluidTicks(NULL)=-1"
nm9_lc_bt_next_null: .asciz "lc.nextBlockTick(NULL)=-1"
nm9_lc_ft_next_null: .asciz "lc.nextFluidTick(NULL)=-1"
nm9_lc_nonair_null: .asciz "lc.nonAir(NULL)=-1"
nm9_lc_dirty_null: .asciz "lc.isDirty(NULL)=0"
nm9_lc_cdirty_null: .asciz "lc.clearDirty(NULL)=0"

# --- voxelshape names ---
nm9_vs_create:    .asciz "vs.A.create.nonnull"
nm9_vs_count0:    .asciz "vs.A.count=0"
nm9_vs_empty0:    .asciz "vs.A.isEmpty=1"
nm9_vs_box0_null: .asciz "vs.A.box(0)=NULL"
nm9_vs_minx_empty: .asciz "vs.A.empty.minX=0"
nm9_vs_maxz_empty: .asciz "vs.A.empty.maxZ=0"
nm9_vs_addA0:     .asciz "vs.A.addUnit[0]=1"
nm9_vs_addA1:     .asciz "vs.A.addUnit[1]=1"
nm9_vs_countA:    .asciz "vs.A.count=2"
nm9_vs_empty0b:   .asciz "vs.A.isEmpty=0"
nm9_vs_boxA0_nn:  .asciz "vs.A.box(0).nonnull"
nm9_vs_boxA2:     .asciz "vs.A.box(2)=NULL"
nm9_vs_minx:      .asciz "vs.A.minX=0"
nm9_vs_miny:      .asciz "vs.A.minY=0"
nm9_vs_minz:      .asciz "vs.A.minZ=0"
nm9_vs_maxx:      .asciz "vs.A.maxX=3"
nm9_vs_maxy:      .asciz "vs.A.maxY=1"
nm9_vs_maxz:      .asciz "vs.A.maxZ=1"
nm9_vs_degen:     .asciz "vs.A.addDegenerate=1"
nm9_vs_countA_degen: .asciz "vs.A.count=2 after degenerate"
nm9_vs_inverted:  .asciz "vs.A.addInverted=1"
nm9_vs_countA_inv: .asciz "vs.A.count=2 after inverted"
nm9_vs_pt1:       .asciz "vs.A.contains(0.5,0.5,0.5)=1"
nm9_vs_pt2:       .asciz "vs.A.contains(1,0.5,0.5)=0 boundary"
nm9_vs_pt3:       .asciz "vs.A.contains(2.5,0.5,0.5)=1"
nm9_vs_pt4:       .asciz "vs.A.contains(1.5,0.5,0.5)=0 gap"
nm9_vs_pt5:       .asciz "vs.A.contains(0,0,0)=1"
nm9_vs_pt6:       .asciz "vs.A.contains(0.5,1,0.5)=0"
nm9_vs_pt7:       .asciz "vs.A.contains(-0.5,0.5,0.5)=0"
nm9_vs_B_create:  .asciz "vs.B.create.nonnull"
nm9_vs_addB:      .asciz "vs.B.add(1..2)=1"
nm9_vs_D_create:  .asciz "vs.D.create.nonnull"
nm9_vs_addD:      .asciz "vs.D.add(0.5..2)=1"
nm9_vs_intAB:     .asciz "vs.intersects(A,B)=0 face touch"
nm9_vs_intAD:     .asciz "vs.intersects(A,D)=1"
nm9_vs_intDA:     .asciz "vs.intersects(D,A)=1"
nm9_vs_intA_null: .asciz "vs.intersects(A,NULL)=0"
nm9_vs_ptD1:      .asciz "vs.D.contains(1.5,1.5,1.5)=1"
nm9_vs_ptD2:      .asciz "vs.D.contains(2.5,1.5,1.5)=0"
nm9_vs_joinAB:    .asciz "vs.join(A,B).nonnull"
nm9_vs_join_cnt:  .asciz "vs.join(A,B).count=3"
nm9_vs_optAB:     .asciz "vs.optimize(join).nonnull"
nm9_vs_opt_cnt:   .asciz "vs.optimize(join).count=1"
nm9_vs_opt_minx:  .asciz "vs.optimize(join).minX=0"
nm9_vs_opt_maxx:  .asciz "vs.optimize(join).maxX=3"
nm9_vs_opt_miny:  .asciz "vs.optimize(join).minY=0"
nm9_vs_opt_maxy:  .asciz "vs.optimize(join).maxY=1"
nm9_vs_Acount_imm: .asciz "vs.A.count still 2 after join/optimize"
nm9_vs_Aopt:      .asciz "vs.optimize(A).nonnull"
nm9_vs_Aopt_cnt:  .asciz "vs.optimize(A).count=2 (gap not merged)"
nm9_vs_Y_create:  .asciz "vs.Y.create.nonnull"
nm9_vs_Y_add0:    .asciz "vs.Y.add[0]=1"
nm9_vs_Y_add1:    .asciz "vs.Y.add[1]=1"
nm9_vs_Y_opt:     .asciz "vs.optimize(Y).nonnull"
nm9_vs_Y_opt_cnt: .asciz "vs.optimize(Y).count=1"
nm9_vs_Y_miny:    .asciz "vs.optimize(Y).minY=0"
nm9_vs_Y_maxy:    .asciz "vs.optimize(Y).maxY=2"
nm9_vs_Z_create:  .asciz "vs.Z.create.nonnull"
nm9_vs_Z_add0:    .asciz "vs.Z.add[0]=1"
nm9_vs_Z_add1:    .asciz "vs.Z.add[1]=1"
nm9_vs_Z_opt:     .asciz "vs.optimize(Z).nonnull"
nm9_vs_Z_opt_cnt: .asciz "vs.optimize(Z).count=1"
nm9_vs_Z_minz:    .asciz "vs.optimize(Z).minZ=0"
nm9_vs_Z_maxz:    .asciz "vs.optimize(Z).maxZ=2"
nm9_vs_N_create:  .asciz "vs.N.create.nonnull"
nm9_vs_N_add0:    .asciz "vs.N.add[0]=1"
nm9_vs_N_add1:    .asciz "vs.N.add[1]=1"
nm9_vs_N_opt:     .asciz "vs.optimize(N).nonnull"
nm9_vs_N_opt_cnt: .asciz "vs.optimize(N).count=2 partial overlap"
nm9_vs_TR_create: .asciz "vs.translate(A).nonnull"
nm9_vs_TR_cnt:    .asciz "vs.translate(A).count=2"
nm9_vs_TR_minx:   .asciz "vs.translate(A).minX=10"
nm9_vs_TR_maxx:   .asciz "vs.translate(A).maxX=13"
nm9_vs_TR_miny:   .asciz "vs.translate(A).minY=0.5"
nm9_vs_TR_maxy:   .asciz "vs.translate(A).maxY=1.5"
nm9_vs_TR_minz:   .asciz "vs.translate(A).minZ=-1"
nm9_vs_TR_maxz:   .asciz "vs.translate(A).maxZ=0"
nm9_vs_A_imm:     .asciz "vs.A.minX still 0 after translate"
nm9_vs_intAT:     .asciz "vs.intersects(A,translate(A))=0"
nm9_vs_intTRD:    .asciz "vs.intersects(translate(A),D)=0"
nm9_vs_copy:      .asciz "vs.copy(A).nonnull"
nm9_vs_copy_cnt:  .asciz "vs.copy(A).count=2"
nm9_vs_C2_create: .asciz "vs.C2.create.nonnull"
nm9_vs_C2_add:    .asciz "vs.C2.addBox(A.box0)=1"
nm9_vs_C2_cnt:    .asciz "vs.C2.count=1"
nm9_vs_C2_minx:   .asciz "vs.C2.minX=0"
nm9_vs_C2_maxx:   .asciz "vs.C2.maxX=1"
nm9_vs_join_null1: .asciz "vs.join(NULL,A)=0"
nm9_vs_join_null2: .asciz "vs.join(A,NULL)=0"
nm9_vs_add_null:  .asciz "vs.addBox(NULL,box)=0"
nm9_vs_add_null2: .asciz "vs.addBox(box,NULL)=0"
nm9_vs_count_null: .asciz "vs.count(NULL)=0"
nm9_vs_box_null:  .asciz "vs.box(NULL,0)=0"
nm9_vs_empty_null: .asciz "vs.isEmpty(NULL)=1"
nm9_vs_copy_null: .asciz "vs.copy(NULL)=0"
nm9_vs_tr_null:   .asciz "vs.translate(NULL)=0"
nm9_vs_pt_null:   .asciz "vs.containsPoint(NULL)=0"
nm9_vs_opt_null:  .asciz "vs.optimize(NULL)=0"
nm9_vs_add6_null: .asciz "vs.addBox6(NULL)=0"

# --- lightengine names ---
nm9_le_pb1:       .asciz "le.block.propagate(single)=1"
nm9_le_c15:       .asciz "le.block.center=15"
nm9_le_xp:        .asciz "le.block.x+1=14"
nm9_le_xp2:       .asciz "le.block.x+2=13"
nm9_le_xm:        .asciz "le.block.x-1=14"
nm9_le_zp:        .asciz "le.block.z+1=14"
nm9_le_zm:        .asciz "le.block.z-1=14"
nm9_le_yp:        .asciz "le.block.y+1=14"
nm9_le_ym:        .asciz "le.block.y-1=14"
nm9_le_diag:      .asciz "le.block.diagonal(9,64,9)=13"
nm9_le_far0:      .asciz "le.block.(8,64,0)=7"
nm9_le_far15:     .asciz "le.block.(15,64,8)=8"
nm9_le_farx0:     .asciz "le.block.(0,64,8)=7"
nm9_le_corner0:   .asciz "le.block.corner(0,64,0)=0"
nm9_le_edge1:     .asciz "le.block.(0,64,1)=0 distance15"
nm9_le_edge2:     .asciz "le.block.(0,64,2)=1 distance14"
nm9_le_top0:      .asciz "le.block.(8,79,8)=0 dy15"
nm9_le_top1:      .asciz "le.block.(8,78,8)=1 dy14"
nm9_le_count1:    .asciz "le.block.countLit=3335"
nm9_le_multi:     .asciz "le.block.propagate(multi)=1"
nm9_le_mA:        .asciz "le.block.multi(2,64,2)=10"
nm9_le_mB:        .asciz "le.block.multi(3,64,3)=12"
nm9_le_mC:        .asciz "le.block.multi(3,64,2)=11"
nm9_le_mD:        .asciz "le.block.multi(2,64,3)=11"
nm9_le_mE:        .asciz "le.block.multi(4,64,3)=11"
nm9_le_mOld:      .asciz "le.block.multi(old center)=15 preserved"
nm9_le_cl2:       .asciz "le.cl2.create.nonnull"
nm9_le_badseeds:  .asciz "le.block.propagate(bad+clamped seeds)=1"
nm9_le_clamped:   .asciz "le.block.clamped emitter=15"
nm9_le_corner1:   .asciz "le.block.bottom corner=1"
nm9_le_skipped:   .asciz "le.block.invalid emitters skipped"
nm9_le_cl2_count: .asciz "le.block.countLit(cl2)=3038"
nm9_le_null_cl:   .asciz "le.block.propagate(NULL)=-1"
nm9_le_null_em:   .asciz "le.block.propagate(emitters=NULL,count=1)=-1"
nm9_le_negcnt:    .asciz "le.block.propagate(count=-1)=-1"
nm9_le_zeroem:    .asciz "le.block.propagate(NULL,0)=1"
nm9_le_cl3:       .asciz "le.cl3.sky.create.nonnull"
nm9_le_pre_sky:   .asciz "le.sky.preSet(0,319,0,3)=1"
nm9_le_pre_bl:    .asciz "le.sky.preSetBlockLight(1,2,3,9)=1"
nm9_le_sky:       .asciz "le.sky.propagate=1"
nm9_le_sky_top:   .asciz "le.sky.(0,319,0)=15"
nm9_le_sky_318:   .asciz "le.sky.(0,318,0)=15"
nm9_le_sky_bot:   .asciz "le.sky.(0,-64,0)=15"
nm9_le_sky_mid:   .asciz "le.sky.(8,100,8)=15"
nm9_le_sky_c2:    .asciz "le.sky.(15,-64,15)=15"
nm9_le_sky_cnt:   .asciz "le.sky.countLit=98304"
nm9_le_sky_bl:    .asciz "le.sky.blockLight(1,2,3) preserved=9"
nm9_le_sky_blcnt: .asciz "le.sky.blockLitCount=1"
nm9_le_sky_null:  .asciz "le.sky.propagate(NULL)=-1"
nm9_le_cl4:       .asciz "le.cl4.create.nonnull"
nm9_le_all:       .asciz "le.propagateAll(cl4)=1"
nm9_le_all_b:     .asciz "le.all.blockLitCount=3335"
nm9_le_all_s:     .asciz "le.all.skyLitCount=98304"
nm9_le_all_b0:    .asciz "le.all.block(8,64,8)=15"
nm9_le_all_s0:    .asciz "le.all.sky(0,-64,0)=15"
nm9_le_all_null:  .asciz "le.propagateAll(NULL)=-1"
nm9_le_all_nulle: .asciz "le.propagateAll(emitters=NULL)= -1"
nm9_le_badcl:     .asciz "le.countBlockLit(NULL)=0"
nm9_le_badsl:     .asciz "le.countSkyLit(NULL)=0"

# --- macros ---
.macro CHK9_RAX exp, name
    mov     rdi, rax
    mov     rsi, \exp
    lea     rdx, [rip + \name]
    call    rt_check_eq
.endm

.macro CHK9_EAXS exp, name
    movsxd  rdi, eax
    mov     rsi, \exp
    lea     rdx, [rip + \name]
    call    rt_check_eq
.endm

.macro CHK9_XMM0 mem, name
    movq    rdi, xmm0
    movq    rsi, qword ptr [rip + \mem]
    lea     rdx, [rip + \name]
    call    rt_check_eq
.endm

.macro LOAD9_BOX a, b, c, d, e, f
    movsd   xmm0, qword ptr [rip + \a]
    movsd   xmm1, qword ptr [rip + \b]
    movsd   xmm2, qword ptr [rip + \c]
    movsd   xmm3, qword ptr [rip + \d]
    movsd   xmm4, qword ptr [rip + \e]
    movsd   xmm5, qword ptr [rip + \f]
.endm

.section .text

# predicate used by heightmap prime test: state == 30
.type s9_pred_30, @function
s9_pred_30:
    xor     eax, eax
    cmp     edi, 30
    sete    al
    movzx   eax, al
    ret

# r12=levelchunk; args like sched6
.type s9_lc_btick6, @function
s9_lc_btick6:
    mov     qword ptr [rip + s9_spec], rdi
    mov     dword ptr [rip + s9_spec + 8], esi
    mov     dword ptr [rip + s9_spec + 12], edx
    mov     dword ptr [rip + s9_spec + 16], ecx
    mov     dword ptr [rip + s9_spec + 20], r8d
    mov     dword ptr [rip + s9_spec + 24], r9d
    mov     rdi, r12
    lea     rsi, [rip + s9_spec]
    jmp     level_chunk_schedule_block_tick

.type s9_lc_ftick6, @function
s9_lc_ftick6:
    mov     qword ptr [rip + s9_spec], rdi
    mov     dword ptr [rip + s9_spec + 8], esi
    mov     dword ptr [rip + s9_spec + 12], edx
    mov     dword ptr [rip + s9_spec + 16], ecx
    mov     dword ptr [rip + s9_spec + 20], r8d
    mov     dword ptr [rip + s9_spec + 24], r9d
    mov     rdi, r12
    lea     rsi, [rip + s9_spec]
    jmp     level_chunk_schedule_fluid_tick

# helper: write emitter at s9_emis + index*16
.type s9_emit_set, @function
# rdi=index, esi=x, edx=y, ecx=z, r8d=level
s9_emit_set:
    mov     rax, rdi
    shl     rax, 4
    lea     r9, [rip + s9_emis]
    add     r9, rax
    mov     dword ptr [r9], esi
    mov     dword ptr [r9 + 4], edx
    mov     dword ptr [r9 + 8], ecx
    mov     dword ptr [r9 + 12], r8d
    ret

.global selftest9_main
.type selftest9_main, @function
selftest9_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15

# =========================== BitSet =======================================
    mov     edi, 130
    call    bitset_create
    mov     r12, rax
    xor     eax, eax
    test    r12, r12
    setne   al
    CHK9_RAX 1, nm9_bs_create

    mov     rdi, r12
    call    bitset_size
    CHK9_RAX 130, nm9_bs_size
    mov     rdi, r12
    call    bitset_word_count
    CHK9_RAX 3, nm9_bs_words
    mov     rdi, r12
    call    bitset_is_empty
    CHK9_RAX 1, nm9_bs_empty0
    mov     rdi, r12
    call    bitset_cardinality
    CHK9_RAX 0, nm9_bs_card0
    mov     rdi, r12
    call    bitset_length
    CHK9_RAX 0, nm9_bs_len0
    mov     rdi, r12
    xor     esi, esi
    call    bitset_word
    CHK9_RAX 0, nm9_bs_w0
    mov     rdi, r12
    mov     esi, 3
    call    bitset_word
    CHK9_RAX 0, nm9_bs_woob
    mov     rdi, r12
    xor     esi, esi
    call    bitset_get
    CHK9_RAX 0, nm9_bs_get0
    mov     rdi, r12
    mov     esi, 130
    call    bitset_get
    CHK9_RAX -1, nm9_bs_getoob
    mov     rdi, r12
    mov     esi, 130
    call    bitset_set
    CHK9_RAX 0, nm9_bs_setoob
    mov     rdi, r12
    mov     esi, 130
    call    bitset_reset
    CHK9_RAX 0, nm9_bs_resetoob

    mov     rdi, r12
    xor     esi, esi
    call    bitset_set
    CHK9_RAX 1, nm9_bs_set0
    mov     rdi, r12
    mov     esi, 64
    call    bitset_set
    CHK9_RAX 1, nm9_bs_set64
    mov     rdi, r12
    mov     esi, 127
    call    bitset_set
    CHK9_RAX 1, nm9_bs_set127
    mov     rdi, r12
    mov     esi, 129
    call    bitset_set
    CHK9_RAX 1, nm9_bs_set129

    mov     rdi, r12
    xor     esi, esi
    call    bitset_get
    CHK9_RAX 1, nm9_bs_get0b
    mov     rdi, r12
    mov     esi, 64
    call    bitset_get
    CHK9_RAX 1, nm9_bs_get64
    mov     rdi, r12
    mov     esi, 127
    call    bitset_get
    CHK9_RAX 1, nm9_bs_get127
    mov     rdi, r12
    mov     esi, 129
    call    bitset_get
    CHK9_RAX 1, nm9_bs_get129
    mov     rdi, r12
    mov     esi, 1
    call    bitset_get
    CHK9_RAX 0, nm9_bs_get1
    mov     rdi, r12
    call    bitset_cardinality
    CHK9_RAX 4, nm9_bs_card4
    mov     rdi, r12
    call    bitset_length
    CHK9_RAX 130, nm9_bs_len130
    mov     rdi, r12
    call    bitset_is_empty
    CHK9_RAX 0, nm9_bs_empty0b

    mov     rdi, r12
    xor     esi, esi
    call    bitset_next_set_bit
    CHK9_RAX 0, nm9_bs_ns0
    mov     rdi, r12
    mov     esi, 1
    call    bitset_next_set_bit
    CHK9_RAX 64, nm9_bs_ns1
    mov     rdi, r12
    mov     esi, 65
    call    bitset_next_set_bit
    CHK9_RAX 127, nm9_bs_ns65
    mov     rdi, r12
    mov     esi, 128
    call    bitset_next_set_bit
    CHK9_RAX 129, nm9_bs_ns128
    mov     rdi, r12
    mov     esi, 129
    call    bitset_next_set_bit
    CHK9_RAX 129, nm9_bs_ns129
    mov     rdi, r12
    mov     esi, 130
    call    bitset_next_set_bit
    CHK9_RAX -1, nm9_bs_ns130
    mov     rdi, r12
    mov     esi, 129
    call    bitset_previous_set_bit
    CHK9_RAX 129, nm9_bs_ps129
    mov     rdi, r12
    mov     esi, 128
    call    bitset_previous_set_bit
    CHK9_RAX 127, nm9_bs_ps128
    mov     rdi, r12
    mov     esi, 126
    call    bitset_previous_set_bit
    CHK9_RAX 64, nm9_bs_ps126
    mov     rdi, r12
    mov     esi, 63
    call    bitset_previous_set_bit
    CHK9_RAX 0, nm9_bs_ps63
    mov     rdi, r12
    xor     esi, esi
    call    bitset_previous_set_bit
    CHK9_RAX 0, nm9_bs_ps0
    mov     rdi, r12
    mov     rsi, -1
    call    bitset_previous_set_bit
    CHK9_RAX -1, nm9_bs_psneg
    mov     rdi, r12
    xor     esi, esi
    call    bitset_next_clear_bit
    CHK9_RAX 1, nm9_bs_nc0
    mov     rdi, r12
    mov     esi, 127
    call    bitset_next_clear_bit
    CHK9_RAX 128, nm9_bs_nc127
    mov     rdi, r12
    mov     esi, 129
    call    bitset_next_clear_bit
    CHK9_RAX -1, nm9_bs_nc129
    mov     rdi, r12
    mov     esi, 129
    call    bitset_previous_clear_bit
    CHK9_RAX 128, nm9_bs_pc129
    mov     rdi, r12
    mov     esi, 127
    call    bitset_previous_clear_bit
    CHK9_RAX 126, nm9_bs_pc127
    mov     rdi, r12
    xor     esi, esi
    call    bitset_previous_clear_bit
    CHK9_RAX -1, nm9_bs_pc0

    mov     rdi, r12
    xor     esi, esi
    call    bitset_reset
    CHK9_RAX 1, nm9_bs_reset0
    mov     rdi, r12
    xor     esi, esi
    call    bitset_get
    CHK9_RAX 0, nm9_bs_get0c
    mov     rdi, r12
    xor     esi, esi
    call    bitset_next_set_bit
    CHK9_RAX 64, nm9_bs_ns0b

    mov     rdi, r12
    xor     esi, esi
    call    bitset_flip
    CHK9_RAX 1, nm9_bs_flip0
    mov     rdi, r12
    xor     esi, esi
    call    bitset_get
    CHK9_RAX 1, nm9_bs_get0d
    mov     rdi, r12
    xor     esi, esi
    call    bitset_flip
    CHK9_RAX 1, nm9_bs_flip0b
    mov     rdi, r12
    xor     esi, esi
    call    bitset_get
    CHK9_RAX 0, nm9_bs_get0e
    mov     rdi, r12
    mov     esi, 5
    mov     edx, 1
    call    bitset_set_value
    CHK9_RAX 1, nm9_bs_sv1
    mov     rdi, r12
    mov     esi, 5
    call    bitset_get
    CHK9_RAX 1, nm9_bs_svget1
    mov     rdi, r12
    mov     esi, 5
    xor     edx, edx
    call    bitset_set_value
    CHK9_RAX 1, nm9_bs_sv0
    mov     rdi, r12
    mov     esi, 5
    call    bitset_get
    CHK9_RAX 0, nm9_bs_svget0

    mov     rdi, r12
    call    bitset_set_all
    CHK9_RAX 1, nm9_bs_setall
    mov     rdi, r12
    call    bitset_cardinality
    CHK9_RAX 130, nm9_bs_allcard
    mov     rdi, r12
    xor     esi, esi
    call    bitset_get
    CHK9_RAX 1, nm9_bs_allg0
    mov     rdi, r12
    mov     esi, 129
    call    bitset_get
    CHK9_RAX 1, nm9_bs_allg129
    mov     rdi, r12
    mov     esi, 130
    call    bitset_get
    CHK9_RAX -1, nm9_bs_alloob
    mov     rdi, r12
    call    bitset_length
    CHK9_RAX 130, nm9_bs_alllen
    mov     rdi, r12
    mov     esi, 129
    call    bitset_next_clear_bit
    CHK9_RAX -1, nm9_bs_allnc
    mov     rdi, r12
    call    bitset_is_empty
    CHK9_RAX 0, nm9_bs_allempty
    mov     rdi, r12
    mov     esi, 2
    call    bitset_word
    CHK9_RAX 3, nm9_bs_tailword

    mov     rdi, r12
    call    bitset_clear_all
    CHK9_RAX 1, nm9_bs_clearall
    mov     rdi, r12
    call    bitset_cardinality
    CHK9_RAX 0, nm9_bs_card0b
    mov     rdi, r12
    call    bitset_is_empty
    CHK9_RAX 1, nm9_bs_empty0c
    mov     rdi, r12
    call    bitset_length
    CHK9_RAX 0, nm9_bs_len0b
    mov     rdi, r12
    xor     esi, esi
    call    bitset_next_set_bit
    CHK9_RAX -1, nm9_bs_ns0c
    mov     rdi, r12
    mov     esi, 129
    call    bitset_previous_set_bit
    CHK9_RAX -1, nm9_bs_ps0b
    mov     rdi, r12
    xor     esi, esi
    call    bitset_next_clear_bit
    CHK9_RAX 0, nm9_bs_nc0b
    mov     rdi, r12
    mov     esi, 129
    call    bitset_previous_clear_bit
    CHK9_RAX 129, nm9_bs_pc0b

    mov     edi, 64
    call    bitset_create
    mov     r13, rax
    xor     eax, eax
    test    r13, r13
    setne   al
    CHK9_RAX 1, nm9_bs64_create
    mov     rdi, r13
    call    bitset_word_count
    CHK9_RAX 1, nm9_bs64_words
    mov     rdi, r13
    call    bitset_set_all
    CHK9_RAX 1, nm9_bs64_setall
    mov     rdi, r13
    xor     esi, esi
    call    bitset_word
    CHK9_RAX -1, nm9_bs64_w0
    mov     rdi, r13
    call    bitset_cardinality
    CHK9_RAX 64, nm9_bs64_card
    mov     rdi, r13
    xor     esi, esi
    call    bitset_next_clear_bit
    CHK9_RAX -1, nm9_bs64_nc

    xor     edi, edi
    call    bitset_create
    mov     r14, rax
    xor     eax, eax
    test    r14, r14
    setne   al
    CHK9_RAX 1, nm9_bs0_create
    mov     rdi, r14
    call    bitset_size
    CHK9_RAX 0, nm9_bs0_size
    mov     rdi, r14
    call    bitset_word_count
    CHK9_RAX 0, nm9_bs0_words
    mov     rdi, r14
    call    bitset_is_empty
    CHK9_RAX 1, nm9_bs0_empty
    mov     rdi, r14
    xor     esi, esi
    call    bitset_get
    CHK9_RAX -1, nm9_bs0_get
    mov     rdi, r14
    xor     esi, esi
    call    bitset_set
    CHK9_RAX 0, nm9_bs0_set
    mov     rdi, r14
    call    bitset_set_all
    CHK9_RAX 1, nm9_bs0_setall
    mov     rdi, r14
    call    bitset_clear_all
    CHK9_RAX 1, nm9_bs0_clearall
    mov     rdi, r14
    call    bitset_cardinality
    CHK9_RAX 0, nm9_bs0_card
    mov     rdi, r14
    xor     esi, esi
    call    bitset_next_set_bit
    CHK9_RAX -1, nm9_bs0_ns
    mov     rdi, r14
    xor     esi, esi
    call    bitset_previous_set_bit
    CHK9_RAX -1, nm9_bs0_ps

    xor     edi, edi
    call    bitset_size
    CHK9_RAX 0, nm9_bs_size_null
    xor     edi, edi
    call    bitset_word_count
    CHK9_RAX 0, nm9_bs_w_null
    xor     edi, edi
    xor     esi, esi
    call    bitset_get
    CHK9_RAX -1, nm9_bs_get_null
    xor     edi, edi
    xor     esi, esi
    call    bitset_set
    CHK9_RAX 0, nm9_bs_set_null
    xor     edi, edi
    xor     esi, esi
    call    bitset_reset
    CHK9_RAX 0, nm9_bs_reset_null
    xor     edi, edi
    xor     esi, esi
    call    bitset_flip
    CHK9_RAX 0, nm9_bs_flip_null
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    call    bitset_set_value
    CHK9_RAX 0, nm9_bs_sv_null
    xor     edi, edi
    call    bitset_cardinality
    CHK9_RAX 0, nm9_bs_card_null
    xor     edi, edi
    call    bitset_is_empty
    CHK9_RAX 1, nm9_bs_empty_null
    xor     edi, edi
    call    bitset_length
    CHK9_RAX 0, nm9_bs_len_null
    xor     edi, edi
    xor     esi, esi
    call    bitset_next_set_bit
    CHK9_RAX -1, nm9_bs_ns_null
    xor     edi, edi
    xor     esi, esi
    call    bitset_previous_set_bit
    CHK9_RAX -1, nm9_bs_ps_null
    xor     edi, edi
    call    bitset_clear_all
    CHK9_RAX 0, nm9_bs_clear_null
    xor     edi, edi
    call    bitset_set_all
    CHK9_RAX 0, nm9_bs_setall_null

    # binary ops: a={0,2,65}, b={2,64,65}
    mov     edi, 70
    call    bitset_create
    mov     r15, rax
    xor     eax, eax
    test    r15, r15
    setne   al
    CHK9_RAX 1, nm9_bs_a_create
    mov     edi, 70
    call    bitset_create
    mov     rbx, rax
    xor     eax, eax
    test    rbx, rbx
    setne   al
    CHK9_RAX 1, nm9_bs_b_create
    mov     edi, 70
    call    bitset_create
    mov     rbp, rax
    xor     eax, eax
    test    rbp, rbp
    setne   al
    CHK9_RAX 1, nm9_bs_c_create
    mov     rdi, r15
    xor     esi, esi
    call    bitset_set
    mov     rdi, r15
    mov     esi, 2
    call    bitset_set
    mov     rdi, r15
    mov     esi, 65
    call    bitset_set
    mov     rdi, rbx
    mov     esi, 2
    call    bitset_set
    mov     rdi, rbx
    mov     esi, 64
    call    bitset_set
    mov     rdi, rbx
    mov     esi, 65
    call    bitset_set
    mov     rdi, r15
    call    bitset_cardinality
    CHK9_RAX 3, nm9_bs_a_card
    mov     rdi, rbx
    call    bitset_cardinality
    CHK9_RAX 3, nm9_bs_b_card
    mov     rdi, r15
    mov     rsi, rbx
    call    bitset_intersects
    CHK9_RAX 1, nm9_bs_int_yes
    mov     rdi, r15
    mov     rsi, rbp
    call    bitset_intersects
    CHK9_RAX 0, nm9_bs_int_no
    mov     rdi, r15
    mov     rsi, rbx
    call    bitset_equals
    CHK9_RAX 0, nm9_bs_eq_ab
    mov     rdi, r15
    mov     rsi, r15
    call    bitset_equals
    CHK9_RAX 1, nm9_bs_eq_aa
    xor     edi, edi
    mov     rsi, r15
    call    bitset_equals
    CHK9_RAX 0, nm9_bs_eq_null

    # and: c = a & b = {2,65}
    mov     rdi, rbp
    mov     rsi, r15
    call    bitset_or
    mov     rdi, rbp
    mov     rsi, rbx
    call    bitset_and
    CHK9_RAX 1, nm9_bs_and_ret
    mov     rdi, rbp
    call    bitset_cardinality
    CHK9_RAX 2, nm9_bs_and_card
    mov     rdi, rbp
    mov     esi, 2
    call    bitset_get
    CHK9_RAX 1, nm9_bs_and_g2
    mov     rdi, rbp
    mov     esi, 65
    call    bitset_get
    CHK9_RAX 1, nm9_bs_and_g65
    mov     rdi, rbp
    xor     esi, esi
    call    bitset_get
    CHK9_RAX 0, nm9_bs_and_g0
    mov     rdi, rbp
    mov     esi, 64
    call    bitset_get
    CHK9_RAX 0, nm9_bs_and_g64

    # or: c = a | b = {0,2,64,65}
    mov     rdi, rbp
    mov     rsi, r15
    call    bitset_or
    mov     rdi, rbp
    mov     rsi, rbx
    call    bitset_or
    CHK9_RAX 1, nm9_bs_or_ret
    mov     rdi, rbp
    call    bitset_cardinality
    CHK9_RAX 4, nm9_bs_or_card
    mov     rdi, rbp
    xor     esi, esi
    call    bitset_get
    CHK9_RAX 1, nm9_bs_or_g0
    mov     rdi, rbp
    mov     esi, 64
    call    bitset_get
    CHK9_RAX 1, nm9_bs_or_g64

    # xor: c = a ^ b = {0,64}
    mov     rdi, rbp
    call    bitset_clear_all
    mov     rdi, rbp
    mov     rsi, r15
    call    bitset_or
    mov     rdi, rbp
    mov     rsi, rbx
    call    bitset_xor
    CHK9_RAX 1, nm9_bs_xor_ret
    mov     rdi, rbp
    call    bitset_cardinality
    CHK9_RAX 2, nm9_bs_xor_card
    mov     rdi, rbp
    xor     esi, esi
    call    bitset_get
    CHK9_RAX 1, nm9_bs_xor_g0
    mov     rdi, rbp
    mov     esi, 2
    call    bitset_get
    CHK9_RAX 0, nm9_bs_xor_g2
    mov     rdi, rbp
    mov     esi, 64
    call    bitset_get
    CHK9_RAX 1, nm9_bs_xor_g64

    # andNot: c = a & ~b = {0}
    mov     rdi, rbp
    call    bitset_clear_all
    mov     rdi, rbp
    mov     rsi, r15
    call    bitset_or
    mov     rdi, rbp
    mov     rsi, rbx
    call    bitset_and_not
    CHK9_RAX 1, nm9_bs_andnot_ret
    mov     rdi, rbp
    call    bitset_cardinality
    CHK9_RAX 1, nm9_bs_andnot_card
    mov     rdi, rbp
    xor     esi, esi
    call    bitset_get
    CHK9_RAX 1, nm9_bs_andnot_g0
    mov     rdi, rbp
    mov     esi, 2
    call    bitset_get
    CHK9_RAX 0, nm9_bs_andnot_g2

    mov     rdi, r15
    mov     rsi, r13
    call    bitset_and
    CHK9_RAX 0, nm9_bs_mismatch_and
    mov     rdi, r15
    mov     rsi, r13
    call    bitset_or
    CHK9_RAX 0, nm9_bs_mismatch_or
    mov     rdi, r15
    mov     rsi, r13
    call    bitset_equals
    CHK9_RAX 0, nm9_bs_mismatch_eq
    mov     rdi, r15
    xor     esi, esi
    call    bitset_and
    CHK9_RAX 0, nm9_bs_and_null

# =========================== PalettedContainer ============================
    mov     edi, 5
    call    paletted_container_create
    mov     r12, rax
    xor     eax, eax
    test    r12, r12
    setne   al
    CHK9_RAX 1, nm9_pc_create

    mov     rdi, r12
    xor     esi, esi
    call    pc_get
    CHK9_RAX 5, nm9_pc_get0
    mov     rdi, r12
    mov     esi, 4095
    call    pc_get
    CHK9_RAX 5, nm9_pc_get4095
    mov     rdi, r12
    call    pc_bits
    CHK9_RAX 0, nm9_pc_bits0
    mov     rdi, r12
    call    pc_mode
    CHK9_RAX 0, nm9_pc_mode0
    mov     rdi, r12
    call    pc_palette_count
    CHK9_RAX 1, nm9_pc_pc1
    mov     rdi, r12
    xor     esi, esi
    call    pc_palette_at
    CHK9_RAX 5, nm9_pc_pa0
    mov     rdi, r12
    mov     esi, 1
    call    pc_palette_at
    CHK9_RAX -1, nm9_pc_pa1
    mov     rdi, r12
    mov     esi, 5
    call    pc_count
    CHK9_RAX 4096, nm9_pc_cnt5
    mov     rdi, r12
    mov     esi, 6
    call    pc_count
    CHK9_RAX 0, nm9_pc_cnt6

    mov     rdi, r12
    xor     esi, esi
    mov     edx, 7
    call    pc_set
    CHK9_RAX 1, nm9_pc_set0
    mov     rdi, r12
    call    pc_mode
    CHK9_RAX 1, nm9_pc_mode1
    mov     rdi, r12
    call    pc_bits
    CHK9_RAX 4, nm9_pc_bits4
    mov     rdi, r12
    call    pc_palette_count
    CHK9_RAX 2, nm9_pc_pc2
    mov     rdi, r12
    xor     esi, esi
    call    pc_palette_at
    CHK9_RAX 5, nm9_pc_pa0b
    mov     rdi, r12
    mov     esi, 1
    call    pc_palette_at
    CHK9_RAX 7, nm9_pc_pa1b
    mov     rdi, r12
    xor     esi, esi
    call    pc_get
    CHK9_RAX 7, nm9_pc_get0b
    mov     rdi, r12
    mov     esi, 1
    call    pc_get
    CHK9_RAX 5, nm9_pc_get1
    mov     rdi, r12
    mov     esi, 5
    call    pc_count
    CHK9_RAX 4095, nm9_pc_cnt5b
    mov     rdi, r12
    mov     esi, 7
    call    pc_count
    CHK9_RAX 1, nm9_pc_cnt7
    mov     rdi, r12
    mov     esi, 4096
    call    pc_get
    CHK9_RAX -1, nm9_pc_get4096
    mov     rdi, r12
    mov     rsi, -1
    call    pc_get
    CHK9_RAX -1, nm9_pc_getneg
    mov     rdi, r12
    mov     esi, 4096
    mov     edx, 7
    call    pc_set
    CHK9_RAX 0, nm9_pc_set4096
    mov     rdi, r12
    mov     rsi, -1
    mov     edx, 7
    call    pc_set
    CHK9_RAX 0, nm9_pc_setneg

    # fill 14 distinct states 100..113 at indices 10..23 -> palette count 16
    xor     ebx, ebx
    mov     ebp, 10
    xor     r15d, r15d
.Ls9_pc_loop14:
    cmp     ebx, 14
    jae     .Ls9_pc_loop14_done
    mov     rdi, r12
    mov     esi, ebp
    lea     edx, [ebx + 100]
    call    pc_set
    add     r15d, eax
    inc     ebx
    inc     ebp
    jmp     .Ls9_pc_loop14
.Ls9_pc_loop14_done:
    mov     eax, r15d
    CHK9_RAX 14, nm9_pc_addret
    mov     rdi, r12
    call    pc_bits
    CHK9_RAX 4, nm9_pc_bits4b
    mov     rdi, r12
    call    pc_palette_count
    CHK9_RAX 16, nm9_pc_pc16
    mov     rdi, r12
    mov     esi, 10
    call    pc_get
    CHK9_RAX 100, nm9_pc_g10
    mov     rdi, r12
    mov     esi, 23
    call    pc_get
    CHK9_RAX 113, nm9_pc_g23
    mov     rdi, r12
    xor     esi, esi
    call    pc_get
    CHK9_RAX 7, nm9_pc_g0c
    mov     rdi, r12
    mov     esi, 1
    call    pc_get
    CHK9_RAX 5, nm9_pc_g1b

    mov     rdi, r12
    mov     esi, 24
    mov     edx, 114
    call    pc_set
    CHK9_RAX 1, nm9_pc_grow
    mov     rdi, r12
    call    pc_bits
    CHK9_RAX 8, nm9_pc_bits8
    mov     rdi, r12
    call    pc_palette_count
    CHK9_RAX 17, nm9_pc_pc17
    mov     rdi, r12
    call    pc_mode
    CHK9_RAX 1, nm9_pc_mode1b
    mov     rdi, r12
    call    pc_is_global
    CHK9_RAX 0, nm9_pc_isglob0
    mov     rdi, r12
    mov     esi, 24
    call    pc_get
    CHK9_RAX 114, nm9_pc_g24
    mov     rdi, r12
    mov     esi, 23
    call    pc_get
    CHK9_RAX 113, nm9_pc_g23b
    mov     rdi, r12
    mov     esi, 10
    call    pc_get
    CHK9_RAX 100, nm9_pc_g10b
    mov     rdi, r12
    mov     esi, 1
    call    pc_get
    CHK9_RAX 5, nm9_pc_g1c
    mov     rdi, r12
    xor     esi, esi
    call    pc_get
    CHK9_RAX 7, nm9_pc_g0d
    mov     rdi, r12
    mov     esi, 5
    call    pc_count
    CHK9_RAX 4080, nm9_pc_cnt5c
    mov     rdi, r12
    mov     esi, 114
    call    pc_count
    CHK9_RAX 1, nm9_pc_cnt114
    mov     rdi, r12
    mov     esi, 7
    call    pc_count
    CHK9_RAX 1, nm9_pc_cnt7b
    mov     rdi, r12
    mov     esi, 50
    mov     edx, 100
    call    pc_set
    CHK9_RAX 1, nm9_pc_dup
    mov     rdi, r12
    call    pc_palette_count
    CHK9_RAX 17, nm9_pc_dup_pc
    mov     rdi, r12
    mov     esi, 50
    call    pc_get
    CHK9_RAX 100, nm9_pc_dup_g
    mov     rdi, r12
    mov     esi, 100
    call    pc_count
    CHK9_RAX 2, nm9_pc_dup_cnt
    mov     rdi, r12
    mov     esi, 16
    call    pc_palette_at
    CHK9_RAX 114, nm9_pc_pa16
    mov     rdi, r12
    mov     esi, 17
    call    pc_palette_at
    CHK9_RAX -1, nm9_pc_pa17

    # pc2: overflow to global mode
    xor     edi, edi
    call    paletted_container_create
    mov     r13, rax
    xor     eax, eax
    test    r13, r13
    setne   al
    CHK9_RAX 1, nm9_pc2_create
    xor     ebx, ebx
    xor     ebp, ebp
.Ls9_pc255_loop:
    cmp     ebx, 255
    jae     .Ls9_pc255_done
    mov     rdi, r13
    mov     esi, ebx
    lea     edx, [ebx + 1000]
    call    pc_set
    add     ebp, eax
    inc     ebx
    jmp     .Ls9_pc255_loop
.Ls9_pc255_done:
    mov     eax, ebp
    CHK9_RAX 255, nm9_pc2_loopok
    mov     rdi, r13
    call    pc_palette_count
    CHK9_RAX 256, nm9_pc2_pc256
    mov     rdi, r13
    call    pc_bits
    CHK9_RAX 8, nm9_pc2_bits8
    mov     rdi, r13
    call    pc_mode
    CHK9_RAX 1, nm9_pc2_mode1
    mov     rdi, r13
    xor     esi, esi
    call    pc_get
    CHK9_RAX 1000, nm9_pc2_g0
    mov     rdi, r13
    mov     esi, 254
    call    pc_get
    CHK9_RAX 1254, nm9_pc2_g254
    mov     rdi, r13
    mov     esi, 255
    call    pc_get
    CHK9_RAX 0, nm9_pc2_g255
    mov     rdi, r13
    mov     esi, 4095
    call    pc_get
    CHK9_RAX 0, nm9_pc2_g4095

    mov     rdi, r13
    mov     esi, 255
    mov     edx, 9999
    call    pc_set
    CHK9_RAX 1, nm9_pc2_set257
    mov     rdi, r13
    call    pc_mode
    CHK9_RAX 2, nm9_pc2_mode2
    mov     rdi, r13
    call    pc_bits
    CHK9_RAX 32, nm9_pc2_bits32
    mov     rdi, r13
    call    pc_is_global
    CHK9_RAX 1, nm9_pc2_isglob
    mov     rdi, r13
    call    pc_palette_count
    CHK9_RAX -1, nm9_pc2_pcneg
    mov     rdi, r13
    xor     esi, esi
    call    pc_palette_at
    CHK9_RAX -1, nm9_pc2_paneg
    mov     rdi, r13
    xor     esi, esi
    call    pc_get
    CHK9_RAX 1000, nm9_pc2_g0b
    mov     rdi, r13
    mov     esi, 254
    call    pc_get
    CHK9_RAX 1254, nm9_pc2_g254b
    mov     rdi, r13
    mov     esi, 255
    call    pc_get
    CHK9_RAX 9999, nm9_pc2_g255b
    mov     rdi, r13
    mov     esi, 4095
    call    pc_get
    CHK9_RAX 0, nm9_pc2_g4095b
    mov     rdi, r13
    mov     esi, 9999
    call    pc_count
    CHK9_RAX 1, nm9_pc2_cnt9999
    mov     rdi, r13
    xor     esi, esi
    call    pc_count
    CHK9_RAX 3840, nm9_pc2_cnt0
    mov     rdi, r13
    mov     esi, 256
    mov     edx, 777
    call    pc_set
    CHK9_RAX 1, nm9_pc2_set256
    mov     rdi, r13
    mov     esi, 256
    call    pc_get
    CHK9_RAX 777, nm9_pc2_g256

    mov     rdi, r13
    mov     esi, 42
    call    pc_fill
    CHK9_RAX 1, nm9_pc2_fill
    mov     rdi, r13
    call    pc_mode
    CHK9_RAX 0, nm9_pc2_fillmode
    mov     rdi, r13
    call    pc_bits
    CHK9_RAX 0, nm9_pc2_fillbits
    mov     rdi, r13
    call    pc_is_global
    CHK9_RAX 0, nm9_pc2_fillglob
    mov     rdi, r13
    xor     esi, esi
    call    pc_get
    CHK9_RAX 42, nm9_pc2_fillg0
    mov     rdi, r13
    mov     esi, 4095
    call    pc_get
    CHK9_RAX 42, nm9_pc2_fillg4095
    mov     rdi, r13
    mov     esi, 42
    call    pc_count
    CHK9_RAX 4096, nm9_pc2_fillcnt
    mov     rdi, r13
    call    pc_palette_count
    CHK9_RAX 1, nm9_pc2_fillpc
    mov     rdi, r13
    xor     esi, esi
    call    pc_palette_at
    CHK9_RAX 42, nm9_pc2_fillpa0
    mov     rdi, r13
    mov     esi, 1
    call    pc_palette_at
    CHK9_RAX -1, nm9_pc2_fillpa1

    # pc3: xyz mapping
    mov     edi, 3
    call    paletted_container_create
    mov     r14, rax
    xor     eax, eax
    test    r14, r14
    setne   al
    CHK9_RAX 1, nm9_pc3_create
    mov     rdi, r14
    mov     esi, 100
    mov     edx, 3
    call    pc_set
    CHK9_RAX 1, nm9_pc_single_same
    mov     rdi, r14
    call    pc_mode
    CHK9_RAX 0, nm9_pc_single_mode
    mov     rdi, r14
    mov     esi, 2
    mov     edx, 3
    mov     ecx, 4
    mov     r8d, 9
    call    pc_set_xyz
    CHK9_RAX 1, nm9_pc3_xyzset
    mov     rdi, r14
    mov     esi, 2
    mov     edx, 3
    mov     ecx, 4
    call    pc_get_xyz
    CHK9_RAX 9, nm9_pc3_xyzget
    mov     rdi, r14
    mov     esi, 834
    call    pc_get
    CHK9_RAX 9, nm9_pc3_idx834
    mov     rdi, r14
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    call    pc_get_xyz
    CHK9_RAX 3, nm9_pc3_xyzdef
    mov     rdi, r14
    mov     esi, 16
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 1
    call    pc_set_xyz
    CHK9_RAX 0, nm9_pc3_badxs
    mov     rdi, r14
    mov     esi, 16
    xor     edx, edx
    xor     ecx, ecx
    call    pc_get_xyz
    CHK9_RAX -1, nm9_pc3_badxg
    mov     rdi, r14
    xor     esi, esi
    mov     edx, 16
    xor     ecx, ecx
    mov     r8d, 1
    call    pc_set_xyz
    CHK9_RAX 0, nm9_pc3_badys
    mov     rdi, r14
    xor     esi, esi
    mov     edx, 16
    xor     ecx, ecx
    call    pc_get_xyz
    CHK9_RAX -1, nm9_pc3_badyg
    mov     rdi, r14
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 16
    mov     r8d, 1
    call    pc_set_xyz
    CHK9_RAX 0, nm9_pc3_badzs
    mov     rdi, r14
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 16
    call    pc_get_xyz
    CHK9_RAX -1, nm9_pc3_badzg

    # NULL handling
    xor     edi, edi
    xor     esi, esi
    call    pc_get
    CHK9_RAX -1, nm9_pc_null_get
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    call    pc_set
    CHK9_RAX 0, nm9_pc_null_set
    xor     edi, edi
    xor     esi, esi
    call    pc_fill
    CHK9_RAX 0, nm9_pc_null_fill
    xor     edi, edi
    xor     esi, esi
    call    pc_count
    CHK9_RAX 0, nm9_pc_null_cnt
    xor     edi, edi
    call    pc_palette_count
    CHK9_RAX 0, nm9_pc_null_pc
    xor     edi, edi
    xor     esi, esi
    call    pc_palette_at
    CHK9_RAX -1, nm9_pc_null_pa
    xor     edi, edi
    call    pc_bits
    CHK9_RAX -1, nm9_pc_null_bits
    xor     edi, edi
    call    pc_mode
    CHK9_RAX -1, nm9_pc_null_mode
    xor     edi, edi
    call    pc_is_global
    CHK9_RAX 0, nm9_pc_null_glob
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    call    pc_get_xyz
    CHK9_RAX -1, nm9_pc_null_gx
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    xor     r8d, r8d
    call    pc_set_xyz
    CHK9_RAX 0, nm9_pc_null_sx

# =========================== LevelChunk ===================================
    mov     edi, -3
    mov     esi, 7
    call    level_chunk_create
    mov     r12, rax
    xor     eax, eax
    test    r12, r12
    setne   al
    CHK9_RAX 1, nm9_lc_create
    mov     rdi, r12
    call    level_chunk_x
    CHK9_RAX -3, nm9_lc_x
    mov     rdi, r12
    call    level_chunk_z
    CHK9_RAX 7, nm9_lc_z
    mov     rdi, r12
    call    level_chunk_grid
    test    rax, rax
    setne   al
    movzx   eax, al
    CHK9_RAX 1, nm9_lc_grid
    mov     rdi, r12
    call    level_chunk_light
    test    rax, rax
    setne   al
    movzx   eax, al
    CHK9_RAX 1, nm9_lc_light
    mov     rdi, r12
    call    level_chunk_block_ticks
    test    rax, rax
    setne   al
    movzx   eax, al
    CHK9_RAX 1, nm9_lc_bticks
    mov     rdi, r12
    call    level_chunk_fluid_ticks
    test    rax, rax
    setne   al
    movzx   eax, al
    CHK9_RAX 1, nm9_lc_fticks
    mov     rdi, r12
    call    level_chunk_status
    CHK9_RAX 0, nm9_lc_status0
    mov     rdi, r12
    call    level_chunk_is_full
    CHK9_RAX 0, nm9_lc_full0
    mov     rdi, r12
    mov     esi, 11
    call    level_chunk_set_status
    CHK9_RAX 1, nm9_lc_setst11
    mov     rdi, r12
    call    level_chunk_is_full
    CHK9_RAX 1, nm9_lc_full1
    mov     rdi, r12
    call    level_chunk_status
    CHK9_RAX 11, nm9_lc_status11
    mov     rdi, r12
    mov     esi, 12
    call    level_chunk_set_status
    CHK9_RAX 0, nm9_lc_setst12
    mov     rdi, r12
    call    level_chunk_status
    CHK9_RAX 11, nm9_lc_status11b
    mov     rdi, r12
    mov     rsi, -1
    call    level_chunk_set_status
    CHK9_RAX 0, nm9_lc_setstneg
    mov     rdi, r12
    call    level_chunk_status
    CHK9_RAX 11, nm9_lc_status11c

    # status names
    xor     edi, edi
    call    level_chunk_status_name
    mov     rdi, rdx
    mov     rsi, 5
    lea     rdx, [rip + nm9_lc_st0_len]
    call    rt_check_eq
    xor     edi, edi
    call    level_chunk_status_name
    mov     rdi, rax
    mov     rsi, rdx
    call    level_chunk_status_id
    CHK9_RAX 0, nm9_lc_st0_id
    mov     edi, 11
    call    level_chunk_status_name
    mov     rdi, rdx
    mov     rsi, 4
    lea     rdx, [rip + nm9_lc_st11_len]
    call    rt_check_eq
    mov     edi, 11
    call    level_chunk_status_name
    mov     rdi, rax
    mov     rsi, rdx
    call    level_chunk_status_id
    CHK9_RAX 11, nm9_lc_st11_id
    mov     edi, 5
    call    level_chunk_status_name
    mov     rdi, rdx
    mov     rsi, 7
    lea     rdx, [rip + nm9_lc_st5_len]
    call    rt_check_eq
    mov     edi, 5
    call    level_chunk_status_name
    mov     rdi, rax
    mov     rsi, rdx
    call    level_chunk_status_id
    CHK9_RAX 5, nm9_lc_st5_id
    mov     edi, 12
    call    level_chunk_status_name
    mov     rdi, rcx
    xor     esi, esi
    lea     rdx, [rip + nm9_lc_st_bad_ok]
    call    rt_check_eq
    lea     rdi, [rip + s9_st_nope]
    mov     rsi, 4
    call    level_chunk_status_id
    CHK9_RAX -1, nm9_lc_st_bad_id
    lea     rdi, [rip + s9_st_empt]
    mov     rsi, 4
    call    level_chunk_status_id
    CHK9_RAX -1, nm9_lc_st_prefix

    mov     rdi, r12
    call    level_chunk_is_dirty
    CHK9_RAX 0, nm9_lc_dirty0
    mov     rdi, r12
    call    level_chunk_clear_dirty
    CHK9_RAX 1, nm9_lc_cleardirty

    # lazy heightmaps
    mov     rdi, r12
    mov     esi, 4
    call    level_chunk_heightmap_ready
    CHK9_RAX 0, nm9_lc_hmr4_0
    mov     rdi, r12
    mov     esi, 4
    call    level_chunk_heightmap
    mov     r13, rax
    xor     eax, eax
    test    r13, r13
    setne   al
    CHK9_RAX 1, nm9_lc_hm4
    mov     rdi, r12
    mov     esi, 4
    call    level_chunk_heightmap_ready
    CHK9_RAX 1, nm9_lc_hmr4_1
    mov     rdi, r13
    call    heightmap_get_type
    CHK9_RAX 4, nm9_lc_hm4_type
    mov     rdi, r12
    xor     esi, esi
    call    level_chunk_heightmap_ready
    CHK9_RAX 0, nm9_lc_hmr0
    mov     rdi, r12
    mov     esi, 6
    call    level_chunk_heightmap
    CHK9_RAX 0, nm9_lc_hm6
    mov     rdi, r12
    mov     esi, 6
    call    level_chunk_heightmap_ready
    CHK9_RAX 0, nm9_lc_hmr6
    mov     rdi, r12
    mov     rsi, -1
    call    level_chunk_heightmap
    CHK9_RAX 0, nm9_lc_hmneg

    # block get/set
    mov     rdi, r12
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    call    level_chunk_get_block
    CHK9_RAX 0, nm9_lc_gb0
    mov     rdi, r12
    mov     esi, 16
    xor     edx, edx
    xor     ecx, ecx
    call    level_chunk_get_block
    CHK9_RAX -1, nm9_lc_gb_x16
    mov     rdi, r12
    xor     esi, esi
    xor     edx, edx
    mov     ecx, -1
    call    level_chunk_get_block
    CHK9_RAX -1, nm9_lc_gb_zneg

    mov     rdi, r12
    mov     esi, 2
    mov     edx, 64
    mov     ecx, 3
    mov     r8d, 10
    call    level_chunk_set_block
    CHK9_RAX 1, nm9_lc_sb1
    mov     rdi, r12
    call    level_chunk_is_dirty
    CHK9_RAX 1, nm9_lc_dirty1
    mov     rdi, r12
    call    level_chunk_clear_dirty
    CHK9_RAX 1, nm9_lc_cleardirty2
    mov     rdi, r12
    call    level_chunk_is_dirty
    CHK9_RAX 0, nm9_lc_dirty0b
    mov     rdi, r12
    mov     esi, 5
    mov     edx, 100
    mov     ecx, 6
    mov     r8d, 20
    call    level_chunk_set_block
    CHK9_RAX 1, nm9_lc_sb2
    mov     rdi, r12
    mov     esi, 15
    mov     edx, 319
    mov     ecx, 15
    mov     r8d, 7
    call    level_chunk_set_block
    CHK9_RAX 1, nm9_lc_sb3
    mov     rdi, r12
    xor     esi, esi
    mov     edx, -64
    xor     ecx, ecx
    mov     r8d, 9
    call    level_chunk_set_block
    CHK9_RAX 1, nm9_lc_sb4
    mov     rdi, r12
    mov     esi, 2
    mov     edx, 64
    mov     ecx, 3
    call    level_chunk_get_block
    CHK9_RAX 10, nm9_lc_gb1
    mov     rdi, r12
    mov     esi, 5
    mov     edx, 100
    mov     ecx, 6
    call    level_chunk_get_block
    CHK9_RAX 20, nm9_lc_gb2
    mov     rdi, r12
    mov     esi, 15
    mov     edx, 319
    mov     ecx, 15
    call    level_chunk_get_block
    CHK9_RAX 7, nm9_lc_gb3
    mov     rdi, r12
    xor     esi, esi
    mov     edx, -64
    xor     ecx, ecx
    call    level_chunk_get_block
    CHK9_RAX 9, nm9_lc_gb4
    mov     rdi, r12
    mov     esi, 3
    mov     edx, 64
    mov     ecx, 3
    call    level_chunk_get_block
    CHK9_RAX 0, nm9_lc_gb5
    mov     rdi, r12
    mov     esi, 16
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 1
    call    level_chunk_set_block
    CHK9_RAX 0, nm9_lc_sb_x16
    mov     rdi, r12
    xor     esi, esi
    xor     edx, edx
    mov     ecx, -1
    mov     r8d, 1
    call    level_chunk_set_block
    CHK9_RAX 0, nm9_lc_sb_zneg
    mov     rdi, r12
    xor     esi, esi
    mov     edx, 320
    xor     ecx, ecx
    mov     r8d, 1
    call    level_chunk_set_block
    CHK9_RAX 0, nm9_lc_sb_y320
    mov     rdi, r12
    xor     esi, esi
    mov     edx, 320
    xor     ecx, ecx
    call    level_chunk_get_block
    CHK9_RAX -1, nm9_lc_gb_y320
    mov     rdi, r12
    xor     esi, esi
    mov     edx, -65
    xor     ecx, ecx
    call    level_chunk_get_block
    CHK9_RAX -1, nm9_lc_gb_ym65

    # heightmap prime / update
    mov     rdi, r12
    mov     esi, 4
    xor     edx, edx
    call    level_chunk_prime_heightmap
    CHK9_RAX 1, nm9_lc_prime
    mov     rdi, r13
    mov     esi, 2
    mov     edx, 3
    call    heightmap_get_highest_taken
    CHK9_EAXS 64, nm9_lc_hmt23
    mov     rdi, r13
    mov     esi, 5
    mov     edx, 6
    call    heightmap_get_highest_taken
    CHK9_EAXS 100, nm9_lc_hmt56
    mov     rdi, r13
    mov     esi, 15
    mov     edx, 15
    call    heightmap_get_highest_taken
    CHK9_EAXS 319, nm9_lc_hmt1515
    mov     rdi, r13
    xor     esi, esi
    xor     edx, edx
    call    heightmap_get_highest_taken
    CHK9_EAXS -64, nm9_lc_hmt00
    mov     rdi, r13
    mov     esi, 1
    mov     edx, 1
    call    heightmap_get_highest_taken
    CHK9_EAXS -65, nm9_lc_hmt11

    mov     rdi, r12
    mov     esi, 2
    mov     edx, 200
    mov     ecx, 3
    mov     r8d, 30
    call    level_chunk_set_block
    CHK9_RAX 1, nm9_lc_sb5
    mov     rdi, r12
    call    level_chunk_grid
    mov     rsi, rax
    mov     rdi, r13
    mov     edx, 2
    mov     ecx, 3
    xor     r8d, r8d
    call    heightmap_update_column
    CHK9_RAX 1, nm9_lc_upd
    mov     rdi, r13
    mov     esi, 2
    mov     edx, 3
    call    heightmap_get_highest_taken
    CHK9_EAXS 200, nm9_lc_hmt23b
    mov     rdi, r13
    mov     esi, 5
    mov     edx, 6
    call    heightmap_get_highest_taken
    CHK9_EAXS 100, nm9_lc_hmt23_old

    mov     rdi, r12
    mov     esi, 2
    lea     rdx, [rip + s9_pred_30]
    call    level_chunk_prime_heightmap
    CHK9_RAX 1, nm9_lc_prime2
    mov     rdi, r12
    mov     esi, 2
    call    level_chunk_heightmap
    mov     r13, rax
    mov     rdi, r13
    mov     esi, 2
    mov     edx, 3
    call    heightmap_get_highest_taken
    CHK9_EAXS 200, nm9_lc_hm2t23
    mov     rdi, r13
    mov     esi, 5
    mov     edx, 6
    call    heightmap_get_highest_taken
    CHK9_EAXS -65, nm9_lc_hm2t56
    mov     rdi, r13
    mov     esi, 15
    mov     edx, 15
    call    heightmap_get_highest_taken
    CHK9_EAXS -65, nm9_lc_hm2t1515
    mov     rdi, r13
    xor     esi, esi
    xor     edx, edx
    call    heightmap_get_highest_taken
    CHK9_EAXS -65, nm9_lc_hm2t00

    # light wrappers
    mov     rdi, r12
    mov     esi, 1
    mov     edx, 2
    mov     ecx, 3
    call    level_chunk_get_block_light
    CHK9_RAX 0, nm9_lc_bl0
    mov     rdi, r12
    mov     esi, 1
    mov     edx, 2
    mov     ecx, 3
    mov     r8d, 11
    call    level_chunk_set_block_light
    CHK9_RAX 1, nm9_lc_blset
    mov     rdi, r12
    mov     esi, 1
    mov     edx, 2
    mov     ecx, 3
    call    level_chunk_get_block_light
    CHK9_RAX 11, nm9_lc_blget
    mov     rdi, r12
    mov     esi, 1
    mov     edx, 2
    mov     ecx, 3
    call    level_chunk_get_sky_light
    CHK9_RAX 0, nm9_lc_sl0
    mov     rdi, r12
    mov     esi, 7
    mov     edx, 64
    mov     ecx, 8
    mov     r8d, 15
    call    level_chunk_set_sky_light
    CHK9_RAX 1, nm9_lc_slset
    mov     rdi, r12
    mov     esi, 7
    mov     edx, 64
    mov     ecx, 8
    call    level_chunk_get_sky_light
    CHK9_RAX 15, nm9_lc_slget
    mov     rdi, r12
    mov     esi, 16
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 1
    call    level_chunk_set_block_light
    CHK9_RAX 0, nm9_lc_bl_badx_s
    mov     rdi, r12
    mov     esi, 16
    xor     edx, edx
    xor     ecx, ecx
    call    level_chunk_get_block_light
    CHK9_RAX -1, nm9_lc_bl_badx_g

    mov     rdi, r12
    xor     esi, esi
    mov     edx, 77
    mov     ecx, 12
    mov     r8d, 15
    call    level_chunk_fill_section
    CHK9_RAX 1, nm9_lc_fill
    mov     rdi, r12
    mov     esi, 5
    mov     edx, -64
    mov     ecx, 6
    call    level_chunk_get_block
    CHK9_RAX 77, nm9_lc_fill_b
    mov     rdi, r12
    mov     esi, 5
    mov     edx, -64
    mov     ecx, 6
    call    level_chunk_get_block_light
    CHK9_RAX 12, nm9_lc_fill_bl
    mov     rdi, r12
    mov     esi, 5
    mov     edx, -64
    mov     ecx, 6
    call    level_chunk_get_sky_light
    CHK9_RAX 15, nm9_lc_fill_sl
    mov     rdi, r12
    mov     esi, 5
    mov     edx, -48
    mov     ecx, 6
    call    level_chunk_get_block
    CHK9_RAX 0, nm9_lc_fill_next
    mov     rdi, r12
    mov     esi, 24
    xor     edx, edx
    xor     ecx, ecx
    xor     r8d, r8d
    call    level_chunk_fill_section
    CHK9_RAX 0, nm9_lc_fill_bad
    mov     rdi, r12
    call    level_chunk_non_air
    CHK9_RAX 4100, nm9_lc_nonair

    # block/fluid tick queues
    mov     edi, 10
    mov     esi, 1
    mov     edx, 2
    mov     ecx, 3
    mov     r8d, 111
    xor     r9d, r9d
    call    s9_lc_btick6
    CHK9_RAX 1, nm9_lc_bt1
    mov     edi, 5
    mov     esi, 4
    mov     edx, 5
    mov     ecx, 6
    mov     r8d, 222
    xor     r9d, r9d
    call    s9_lc_btick6
    CHK9_RAX 1, nm9_lc_bt2
    mov     edi, 3
    mov     esi, 7
    mov     edx, 8
    mov     ecx, 9
    mov     r8d, 333
    xor     r9d, r9d
    call    s9_lc_ftick6
    CHK9_RAX 1, nm9_lc_ft1
    mov     rdi, r12
    call    level_chunk_next_block_tick
    CHK9_RAX 5, nm9_lc_bt_next5
    mov     rdi, r12
    call    level_chunk_next_fluid_tick
    CHK9_RAX 3, nm9_lc_ft_next3
    mov     rdi, r12
    mov     esi, 10
    lea     rdx, [rip + s9_drain]
    mov     ecx, 4
    call    level_chunk_drain_block_ticks
    CHK9_RAX 2, nm9_lc_bt_drain
    movsxd  rdi, dword ptr [rip + s9_drain + 20]
    mov     rsi, 222
    lea     rdx, [rip + nm9_lc_bt_s0]
    call    rt_check_eq
    movsxd  rdi, dword ptr [rip + s9_drain + 60]
    mov     rsi, 111
    lea     rdx, [rip + nm9_lc_bt_s1]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + s9_drain + 0]
    mov     rsi, 5
    lea     rdx, [rip + nm9_lc_bt_t0]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + s9_drain + 40]
    mov     rsi, 10
    lea     rdx, [rip + nm9_lc_bt_t1]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 10
    lea     rdx, [rip + s9_drain]
    mov     ecx, 4
    call    level_chunk_drain_block_ticks
    CHK9_RAX 0, nm9_lc_bt_drain0
    mov     rdi, r12
    mov     esi, 3
    lea     rdx, [rip + s9_drain]
    mov     ecx, 4
    call    level_chunk_drain_fluid_ticks
    CHK9_RAX 1, nm9_lc_ft_drain
    movsxd  rdi, dword ptr [rip + s9_drain + 20]
    mov     rsi, 333
    lea     rdx, [rip + nm9_lc_ft_s0]
    call    rt_check_eq
    mov     rdi, r12
    call    level_chunk_next_block_tick
    CHK9_RAX -1, nm9_lc_bt_none
    mov     rdi, r12
    call    level_chunk_next_fluid_tick
    CHK9_RAX -1, nm9_lc_ft_none
    mov     rdi, r12
    mov     esi, 10
    lea     rdx, [rip + s9_drain]
    xor     ecx, ecx
    call    level_chunk_drain_block_ticks
    CHK9_RAX -1, nm9_lc_drain_bad
    mov     rdi, r12
    xor     esi, esi
    call    level_chunk_schedule_block_tick
    CHK9_RAX 0, nm9_lc_sched_null
    mov     rdi, r12
    xor     esi, esi
    call    level_chunk_schedule_fluid_tick
    CHK9_RAX 0, nm9_lc_fsched_null

    # NULL handling for level chunk
    xor     edi, edi
    call    level_chunk_x
    CHK9_RAX 0, nm9_lc_x_null
    xor     edi, edi
    call    level_chunk_z
    CHK9_RAX 0, nm9_lc_z_null
    xor     edi, edi
    call    level_chunk_status
    CHK9_RAX -1, nm9_lc_status_null
    xor     edi, edi
    xor     esi, esi
    call    level_chunk_set_status
    CHK9_RAX 0, nm9_lc_setst_null
    xor     edi, edi
    call    level_chunk_is_full
    CHK9_RAX 0, nm9_lc_full_null
    xor     edi, edi
    call    level_chunk_grid
    CHK9_RAX 0, nm9_lc_grid_null
    xor     edi, edi
    call    level_chunk_light
    CHK9_RAX 0, nm9_lc_light_null
    xor     edi, edi
    call    level_chunk_block_ticks
    CHK9_RAX 0, nm9_lc_bt_null
    xor     edi, edi
    call    level_chunk_fluid_ticks
    CHK9_RAX 0, nm9_lc_ft_null
    xor     edi, edi
    xor     esi, esi
    call    level_chunk_heightmap
    CHK9_RAX 0, nm9_lc_hm_null
    xor     edi, edi
    xor     esi, esi
    call    level_chunk_heightmap_ready
    CHK9_RAX 0, nm9_lc_hmr_null
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    call    level_chunk_prime_heightmap
    CHK9_RAX 0, nm9_lc_prime_null
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    call    level_chunk_get_block
    CHK9_RAX -1, nm9_lc_gb_null
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    xor     r8d, r8d
    call    level_chunk_set_block
    CHK9_RAX 0, nm9_lc_sb_null
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    call    level_chunk_get_block_light
    CHK9_RAX -1, nm9_lc_bl_null
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    xor     r8d, r8d
    call    level_chunk_set_block_light
    CHK9_RAX 0, nm9_lc_sbl_null
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    call    level_chunk_get_sky_light
    CHK9_RAX -1, nm9_lc_sl_null
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    xor     r8d, r8d
    call    level_chunk_set_sky_light
    CHK9_RAX 0, nm9_lc_ssl_null
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    xor     r8d, r8d
    call    level_chunk_fill_section
    CHK9_RAX 0, nm9_lc_fill_null
    xor     edi, edi
    xor     esi, esi
    lea     rdx, [rip + s9_drain]
    mov     ecx, 1
    call    level_chunk_drain_block_ticks
    CHK9_RAX -1, nm9_lc_drainb_null
    xor     edi, edi
    xor     esi, esi
    lea     rdx, [rip + s9_drain]
    mov     ecx, 1
    call    level_chunk_drain_fluid_ticks
    CHK9_RAX -1, nm9_lc_drainf_null
    xor     edi, edi
    call    level_chunk_next_block_tick
    CHK9_RAX -1, nm9_lc_bt_next_null
    xor     edi, edi
    call    level_chunk_next_fluid_tick
    CHK9_RAX -1, nm9_lc_ft_next_null
    xor     edi, edi
    call    level_chunk_non_air
    CHK9_RAX -1, nm9_lc_nonair_null
    xor     edi, edi
    call    level_chunk_is_dirty
    CHK9_RAX 0, nm9_lc_dirty_null
    xor     edi, edi
    call    level_chunk_clear_dirty
    CHK9_RAX 0, nm9_lc_cdirty_null

# =========================== VoxelShape ===================================
    mov     edi, 2
    call    voxelshape_create
    mov     r12, rax
    xor     eax, eax
    test    r12, r12
    setne   al
    CHK9_RAX 1, nm9_vs_create
    mov     rdi, r12
    call    voxelshape_count
    CHK9_RAX 0, nm9_vs_count0
    mov     rdi, r12
    call    voxelshape_is_empty
    CHK9_RAX 1, nm9_vs_empty0
    mov     rdi, r12
    xor     esi, esi
    call    voxelshape_box
    CHK9_RAX 0, nm9_vs_box0_null
    mov     rdi, r12
    call    voxelshape_min_x
    CHK9_XMM0 d_zero, nm9_vs_minx_empty
    mov     rdi, r12
    call    voxelshape_max_z
    CHK9_XMM0 d_zero, nm9_vs_maxz_empty

    mov     rdi, r12
    LOAD9_BOX d_zero, d_zero, d_zero, d_one, d_one, d_one
    call    voxelshape_add_box6
    CHK9_RAX 1, nm9_vs_addA0
    mov     rdi, r12
    LOAD9_BOX d_two, d_zero, d_zero, d_three, d_one, d_one
    call    voxelshape_add_box6
    CHK9_RAX 1, nm9_vs_addA1
    mov     rdi, r12
    call    voxelshape_count
    CHK9_RAX 2, nm9_vs_countA
    mov     rdi, r12
    call    voxelshape_is_empty
    CHK9_RAX 0, nm9_vs_empty0b
    mov     rdi, r12
    xor     esi, esi
    call    voxelshape_box
    test    rax, rax
    setne   al
    movzx   eax, al
    CHK9_RAX 1, nm9_vs_boxA0_nn
    mov     rdi, r12
    mov     esi, 2
    call    voxelshape_box
    CHK9_RAX 0, nm9_vs_boxA2
    mov     rdi, r12
    call    voxelshape_min_x
    CHK9_XMM0 d_zero, nm9_vs_minx
    mov     rdi, r12
    call    voxelshape_min_y
    CHK9_XMM0 d_zero, nm9_vs_miny
    mov     rdi, r12
    call    voxelshape_min_z
    CHK9_XMM0 d_zero, nm9_vs_minz
    mov     rdi, r12
    call    voxelshape_max_x
    CHK9_XMM0 d_three, nm9_vs_maxx
    mov     rdi, r12
    call    voxelshape_max_y
    CHK9_XMM0 d_one, nm9_vs_maxy
    mov     rdi, r12
    call    voxelshape_max_z
    CHK9_XMM0 d_one, nm9_vs_maxz

    # degenerate / inverted boxes are ignored
    mov     rdi, r12
    LOAD9_BOX d_two, d_two, d_two, d_two, d_two, d_two
    call    voxelshape_add_box6
    CHK9_RAX 1, nm9_vs_degen
    mov     rdi, r12
    call    voxelshape_count
    CHK9_RAX 2, nm9_vs_countA_degen
    mov     rdi, r12
    LOAD9_BOX d_three, d_three, d_three, d_two, d_two, d_two
    call    voxelshape_add_box6
    CHK9_RAX 1, nm9_vs_inverted
    mov     rdi, r12
    call    voxelshape_count
    CHK9_RAX 2, nm9_vs_countA_inv

    # contains point
    mov     rdi, r12
    movsd   xmm0, qword ptr [rip + d_half]
    movsd   xmm1, qword ptr [rip + d_half]
    movsd   xmm2, qword ptr [rip + d_half]
    call    voxelshape_contains_point
    CHK9_RAX 1, nm9_vs_pt1
    mov     rdi, r12
    movsd   xmm0, qword ptr [rip + d_one]
    movsd   xmm1, qword ptr [rip + d_half]
    movsd   xmm2, qword ptr [rip + d_half]
    call    voxelshape_contains_point
    CHK9_RAX 0, nm9_vs_pt2
    mov     rdi, r12
    movsd   xmm0, qword ptr [rip + d_2_5]
    movsd   xmm1, qword ptr [rip + d_half]
    movsd   xmm2, qword ptr [rip + d_half]
    call    voxelshape_contains_point
    CHK9_RAX 1, nm9_vs_pt3
    mov     rdi, r12
    movsd   xmm0, qword ptr [rip + d_1_5]
    movsd   xmm1, qword ptr [rip + d_half]
    movsd   xmm2, qword ptr [rip + d_half]
    call    voxelshape_contains_point
    CHK9_RAX 0, nm9_vs_pt4
    mov     rdi, r12
    movsd   xmm0, qword ptr [rip + d_zero]
    movsd   xmm1, qword ptr [rip + d_zero]
    movsd   xmm2, qword ptr [rip + d_zero]
    call    voxelshape_contains_point
    CHK9_RAX 1, nm9_vs_pt5
    mov     rdi, r12
    movsd   xmm0, qword ptr [rip + d_half]
    movsd   xmm1, qword ptr [rip + d_one]
    movsd   xmm2, qword ptr [rip + d_half]
    call    voxelshape_contains_point
    CHK9_RAX 0, nm9_vs_pt6
    mov     rdi, r12
    movsd   xmm0, qword ptr [rip + d_neg_half]
    movsd   xmm1, qword ptr [rip + d_half]
    movsd   xmm2, qword ptr [rip + d_half]
    call    voxelshape_contains_point
    CHK9_RAX 0, nm9_vs_pt7

    # B (touching A at x=1..2) and D (overlapping)
    mov     edi, 1
    call    voxelshape_create
    mov     r13, rax
    xor     eax, eax
    test    r13, r13
    setne   al
    CHK9_RAX 1, nm9_vs_B_create
    mov     rdi, r13
    LOAD9_BOX d_one, d_zero, d_zero, d_two, d_one, d_one
    call    voxelshape_add_box6
    CHK9_RAX 1, nm9_vs_addB
    mov     edi, 1
    call    voxelshape_create
    mov     r14, rax
    xor     eax, eax
    test    r14, r14
    setne   al
    CHK9_RAX 1, nm9_vs_D_create
    mov     rdi, r14
    LOAD9_BOX d_half, d_half, d_half, d_two, d_two, d_two
    call    voxelshape_add_box6
    CHK9_RAX 1, nm9_vs_addD
    mov     rdi, r12
    mov     rsi, r13
    call    voxelshape_intersects
    CHK9_RAX 0, nm9_vs_intAB
    mov     rdi, r12
    mov     rsi, r14
    call    voxelshape_intersects
    CHK9_RAX 1, nm9_vs_intAD
    mov     rdi, r14
    mov     rsi, r12
    call    voxelshape_intersects
    CHK9_RAX 1, nm9_vs_intDA
    mov     rdi, r12
    xor     esi, esi
    call    voxelshape_intersects
    CHK9_RAX 0, nm9_vs_intA_null
    mov     rdi, r14
    movsd   xmm0, qword ptr [rip + d_1_5]
    movsd   xmm1, qword ptr [rip + d_1_5]
    movsd   xmm2, qword ptr [rip + d_1_5]
    call    voxelshape_contains_point
    CHK9_RAX 1, nm9_vs_ptD1
    mov     rdi, r14
    movsd   xmm0, qword ptr [rip + d_2_5]
    movsd   xmm1, qword ptr [rip + d_1_5]
    movsd   xmm2, qword ptr [rip + d_1_5]
    call    voxelshape_contains_point
    CHK9_RAX 0, nm9_vs_ptD2

    # join(A,B) -> 3 boxes; optimize -> 1 box 0..3
    mov     rdi, r12
    mov     rsi, r13
    call    voxelshape_join
    mov     r15, rax
    xor     eax, eax
    test    r15, r15
    setne   al
    CHK9_RAX 1, nm9_vs_joinAB
    mov     rdi, r15
    call    voxelshape_count
    CHK9_RAX 3, nm9_vs_join_cnt
    mov     rdi, r15
    call    voxelshape_optimize
    mov     rbx, rax
    xor     eax, eax
    test    rbx, rbx
    setne   al
    CHK9_RAX 1, nm9_vs_optAB
    mov     rdi, rbx
    call    voxelshape_count
    CHK9_RAX 1, nm9_vs_opt_cnt
    mov     rdi, rbx
    call    voxelshape_min_x
    CHK9_XMM0 d_zero, nm9_vs_opt_minx
    mov     rdi, rbx
    call    voxelshape_max_x
    CHK9_XMM0 d_three, nm9_vs_opt_maxx
    mov     rdi, rbx
    call    voxelshape_min_y
    CHK9_XMM0 d_zero, nm9_vs_opt_miny
    mov     rdi, rbx
    call    voxelshape_max_y
    CHK9_XMM0 d_one, nm9_vs_opt_maxy

    mov     rdi, r12
    call    voxelshape_count
    CHK9_RAX 2, nm9_vs_Acount_imm
    mov     rdi, r12
    call    voxelshape_optimize
    mov     rbx, rax
    xor     eax, eax
    test    rbx, rbx
    setne   al
    CHK9_RAX 1, nm9_vs_Aopt
    mov     rdi, rbx
    call    voxelshape_count
    CHK9_RAX 2, nm9_vs_Aopt_cnt

    # Y merge
    mov     edi, 2
    call    voxelshape_create
    mov     rbx, rax
    xor     eax, eax
    test    rbx, rbx
    setne   al
    CHK9_RAX 1, nm9_vs_Y_create
    mov     rdi, rbx
    LOAD9_BOX d_zero, d_zero, d_zero, d_one, d_one, d_one
    call    voxelshape_add_box6
    CHK9_RAX 1, nm9_vs_Y_add0
    mov     rdi, rbx
    LOAD9_BOX d_zero, d_one, d_zero, d_one, d_two, d_one
    call    voxelshape_add_box6
    CHK9_RAX 1, nm9_vs_Y_add1
    mov     rdi, rbx
    call    voxelshape_optimize
    mov     rbp, rax
    xor     eax, eax
    test    rbp, rbp
    setne   al
    CHK9_RAX 1, nm9_vs_Y_opt
    mov     rdi, rbp
    call    voxelshape_count
    CHK9_RAX 1, nm9_vs_Y_opt_cnt
    mov     rdi, rbp
    call    voxelshape_min_y
    CHK9_XMM0 d_zero, nm9_vs_Y_miny
    mov     rdi, rbp
    call    voxelshape_max_y
    CHK9_XMM0 d_two, nm9_vs_Y_maxy

    # Z merge
    mov     edi, 2
    call    voxelshape_create
    mov     rbx, rax
    xor     eax, eax
    test    rbx, rbx
    setne   al
    CHK9_RAX 1, nm9_vs_Z_create
    mov     rdi, rbx
    LOAD9_BOX d_zero, d_zero, d_zero, d_one, d_one, d_one
    call    voxelshape_add_box6
    CHK9_RAX 1, nm9_vs_Z_add0
    mov     rdi, rbx
    LOAD9_BOX d_zero, d_zero, d_one, d_one, d_one, d_two
    call    voxelshape_add_box6
    CHK9_RAX 1, nm9_vs_Z_add1
    mov     rdi, rbx
    call    voxelshape_optimize
    mov     rbp, rax
    xor     eax, eax
    test    rbp, rbp
    setne   al
    CHK9_RAX 1, nm9_vs_Z_opt
    mov     rdi, rbp
    call    voxelshape_count
    CHK9_RAX 1, nm9_vs_Z_opt_cnt
    mov     rdi, rbp
    call    voxelshape_min_z
    CHK9_XMM0 d_zero, nm9_vs_Z_minz
    mov     rdi, rbp
    call    voxelshape_max_z
    CHK9_XMM0 d_two, nm9_vs_Z_maxz

    # partial overlap along Y must not merge
    mov     edi, 2
    call    voxelshape_create
    mov     rbx, rax
    xor     eax, eax
    test    rbx, rbx
    setne   al
    CHK9_RAX 1, nm9_vs_N_create
    mov     rdi, rbx
    LOAD9_BOX d_zero, d_zero, d_zero, d_one, d_one, d_one
    call    voxelshape_add_box6
    CHK9_RAX 1, nm9_vs_N_add0
    mov     rdi, rbx
    LOAD9_BOX d_zero, d_half, d_zero, d_one, d_1_5, d_one
    call    voxelshape_add_box6
    CHK9_RAX 1, nm9_vs_N_add1
    mov     rdi, rbx
    call    voxelshape_optimize
    mov     rbp, rax
    xor     eax, eax
    test    rbp, rbp
    setne   al
    CHK9_RAX 1, nm9_vs_N_opt
    mov     rdi, rbp
    call    voxelshape_count
    CHK9_RAX 2, nm9_vs_N_opt_cnt

    # translate A by (10, 0.5, -1)
    mov     rdi, r12
    movsd   xmm0, qword ptr [rip + d_ten]
    movsd   xmm1, qword ptr [rip + d_half]
    movsd   xmm2, qword ptr [rip + d_neg1]
    call    voxelshape_translate
    mov     r15, rax
    xor     eax, eax
    test    r15, r15
    setne   al
    CHK9_RAX 1, nm9_vs_TR_create
    mov     rdi, r15
    call    voxelshape_count
    CHK9_RAX 2, nm9_vs_TR_cnt
    mov     rdi, r15
    call    voxelshape_min_x
    CHK9_XMM0 d_ten, nm9_vs_TR_minx
    mov     rdi, r15
    call    voxelshape_max_x
    CHK9_XMM0 d_13, nm9_vs_TR_maxx
    mov     rdi, r15
    call    voxelshape_min_y
    CHK9_XMM0 d_half, nm9_vs_TR_miny
    mov     rdi, r15
    call    voxelshape_max_y
    CHK9_XMM0 d_1_5, nm9_vs_TR_maxy
    mov     rdi, r15
    call    voxelshape_min_z
    CHK9_XMM0 d_neg1, nm9_vs_TR_minz
    mov     rdi, r15
    call    voxelshape_max_z
    CHK9_XMM0 d_zero, nm9_vs_TR_maxz
    mov     rdi, r12
    call    voxelshape_min_x
    CHK9_XMM0 d_zero, nm9_vs_A_imm
    mov     rdi, r12
    mov     rsi, r15
    call    voxelshape_intersects
    CHK9_RAX 0, nm9_vs_intAT
    mov     rdi, r15
    mov     rsi, r14
    call    voxelshape_intersects
    CHK9_RAX 0, nm9_vs_intTRD

    # copy and add_box
    mov     rdi, r12
    call    voxelshape_copy
    mov     rbx, rax
    xor     eax, eax
    test    rbx, rbx
    setne   al
    CHK9_RAX 1, nm9_vs_copy
    mov     rdi, rbx
    call    voxelshape_count
    CHK9_RAX 2, nm9_vs_copy_cnt
    mov     edi, 1
    call    voxelshape_create
    mov     rbx, rax
    xor     eax, eax
    test    rbx, rbx
    setne   al
    CHK9_RAX 1, nm9_vs_C2_create
    mov     rdi, r12
    xor     esi, esi
    call    voxelshape_box
    mov     rdi, rbx
    mov     rsi, rax
    call    voxelshape_add_box
    CHK9_RAX 1, nm9_vs_C2_add
    mov     rdi, rbx
    call    voxelshape_count
    CHK9_RAX 1, nm9_vs_C2_cnt
    mov     rdi, rbx
    call    voxelshape_min_x
    CHK9_XMM0 d_zero, nm9_vs_C2_minx
    mov     rdi, rbx
    call    voxelshape_max_x
    CHK9_XMM0 d_one, nm9_vs_C2_maxx

    # NULL handling
    xor     edi, edi
    mov     rsi, r13
    call    voxelshape_join
    CHK9_RAX 0, nm9_vs_join_null1
    mov     rdi, r12
    xor     esi, esi
    call    voxelshape_join
    CHK9_RAX 0, nm9_vs_join_null2
    xor     edi, edi
    mov     rsi, r12
    call    voxelshape_add_box
    CHK9_RAX 0, nm9_vs_add_null
    mov     rdi, r12
    xor     esi, esi
    call    voxelshape_add_box
    CHK9_RAX 0, nm9_vs_add_null2
    xor     edi, edi
    call    voxelshape_count
    CHK9_RAX 0, nm9_vs_count_null
    xor     edi, edi
    xor     esi, esi
    call    voxelshape_box
    CHK9_RAX 0, nm9_vs_box_null
    xor     edi, edi
    call    voxelshape_is_empty
    CHK9_RAX 1, nm9_vs_empty_null
    xor     edi, edi
    call    voxelshape_copy
    CHK9_RAX 0, nm9_vs_copy_null
    xor     edi, edi
    pxor    xmm0, xmm0
    pxor    xmm1, xmm1
    pxor    xmm2, xmm2
    call    voxelshape_translate
    CHK9_RAX 0, nm9_vs_tr_null
    xor     edi, edi
    pxor    xmm0, xmm0
    pxor    xmm1, xmm1
    pxor    xmm2, xmm2
    call    voxelshape_contains_point
    CHK9_RAX 0, nm9_vs_pt_null
    xor     edi, edi
    call    voxelshape_optimize
    CHK9_RAX 0, nm9_vs_opt_null
    xor     edi, edi
    LOAD9_BOX d_zero, d_zero, d_zero, d_one, d_one, d_one
    call    voxelshape_add_box6
    CHK9_RAX 0, nm9_vs_add6_null

# =========================== LightEngine ==================================
    call    chunk_light_create
    mov     r12, rax
    xor     edi, edi
    mov     esi, 8
    mov     edx, 64
    mov     ecx, 8
    mov     r8d, 15
    call    s9_emit_set
    mov     rdi, r12
    lea     rsi, [rip + s9_emis]
    mov     edx, 1
    call    light_engine_propagate_block
    CHK9_RAX 1, nm9_le_pb1

    mov     rdi, r12
    mov     esi, 8
    mov     edx, 64
    mov     ecx, 8
    call    chunk_light_get_block_xyz
    CHK9_RAX 15, nm9_le_c15
    mov     rdi, r12
    mov     esi, 9
    mov     edx, 64
    mov     ecx, 8
    call    chunk_light_get_block_xyz
    CHK9_RAX 14, nm9_le_xp
    mov     rdi, r12
    mov     esi, 10
    mov     edx, 64
    mov     ecx, 8
    call    chunk_light_get_block_xyz
    CHK9_RAX 13, nm9_le_xp2
    mov     rdi, r12
    mov     esi, 7
    mov     edx, 64
    mov     ecx, 8
    call    chunk_light_get_block_xyz
    CHK9_RAX 14, nm9_le_xm
    mov     rdi, r12
    mov     esi, 8
    mov     edx, 64
    mov     ecx, 9
    call    chunk_light_get_block_xyz
    CHK9_RAX 14, nm9_le_zp
    mov     rdi, r12
    mov     esi, 8
    mov     edx, 64
    mov     ecx, 7
    call    chunk_light_get_block_xyz
    CHK9_RAX 14, nm9_le_zm
    mov     rdi, r12
    mov     esi, 8
    mov     edx, 65
    mov     ecx, 8
    call    chunk_light_get_block_xyz
    CHK9_RAX 14, nm9_le_yp
    mov     rdi, r12
    mov     esi, 8
    mov     edx, 63
    mov     ecx, 8
    call    chunk_light_get_block_xyz
    CHK9_RAX 14, nm9_le_ym
    mov     rdi, r12
    mov     esi, 9
    mov     edx, 64
    mov     ecx, 9
    call    chunk_light_get_block_xyz
    CHK9_RAX 13, nm9_le_diag
    mov     rdi, r12
    mov     esi, 8
    mov     edx, 64
    xor     ecx, ecx
    call    chunk_light_get_block_xyz
    CHK9_RAX 7, nm9_le_far0
    mov     rdi, r12
    mov     esi, 15
    mov     edx, 64
    mov     ecx, 8
    call    chunk_light_get_block_xyz
    CHK9_RAX 8, nm9_le_far15
    mov     rdi, r12
    xor     esi, esi
    mov     edx, 64
    mov     ecx, 8
    call    chunk_light_get_block_xyz
    CHK9_RAX 7, nm9_le_farx0
    mov     rdi, r12
    xor     esi, esi
    mov     edx, 64
    xor     ecx, ecx
    call    chunk_light_get_block_xyz
    CHK9_RAX 0, nm9_le_corner0
    mov     rdi, r12
    xor     esi, esi
    mov     edx, 64
    mov     ecx, 1
    call    chunk_light_get_block_xyz
    CHK9_RAX 0, nm9_le_edge1
    mov     rdi, r12
    xor     esi, esi
    mov     edx, 64
    mov     ecx, 2
    call    chunk_light_get_block_xyz
    CHK9_RAX 1, nm9_le_edge2
    mov     rdi, r12
    mov     esi, 8
    mov     edx, 79
    mov     ecx, 8
    call    chunk_light_get_block_xyz
    CHK9_RAX 0, nm9_le_top0
    mov     rdi, r12
    mov     esi, 8
    mov     edx, 78
    mov     ecx, 8
    call    chunk_light_get_block_xyz
    CHK9_RAX 1, nm9_le_top1
    mov     rdi, r12
    call    light_engine_count_block_lit
    CHK9_RAX 3335, nm9_le_count1

    # multi emitters on the same chunk (monotone max)
    xor     edi, edi
    mov     esi, 2
    mov     edx, 64
    mov     ecx, 2
    mov     r8d, 10
    call    s9_emit_set
    mov     edi, 1
    mov     esi, 3
    mov     edx, 64
    mov     ecx, 3
    mov     r8d, 12
    call    s9_emit_set
    mov     rdi, r12
    lea     rsi, [rip + s9_emis]
    mov     edx, 2
    call    light_engine_propagate_block
    CHK9_RAX 1, nm9_le_multi
    mov     rdi, r12
    mov     esi, 2
    mov     edx, 64
    mov     ecx, 2
    call    chunk_light_get_block_xyz
    CHK9_RAX 10, nm9_le_mA
    mov     rdi, r12
    mov     esi, 3
    mov     edx, 64
    mov     ecx, 3
    call    chunk_light_get_block_xyz
    CHK9_RAX 12, nm9_le_mB
    mov     rdi, r12
    mov     esi, 3
    mov     edx, 64
    mov     ecx, 2
    call    chunk_light_get_block_xyz
    CHK9_RAX 11, nm9_le_mC
    mov     rdi, r12
    mov     esi, 2
    mov     edx, 64
    mov     ecx, 3
    call    chunk_light_get_block_xyz
    CHK9_RAX 11, nm9_le_mD
    mov     rdi, r12
    mov     esi, 4
    mov     edx, 64
    mov     ecx, 3
    call    chunk_light_get_block_xyz
    CHK9_RAX 11, nm9_le_mE
    mov     rdi, r12
    mov     esi, 8
    mov     edx, 64
    mov     ecx, 8
    call    chunk_light_get_block_xyz
    CHK9_RAX 15, nm9_le_mOld

    # cl2: invalid emitters, level clamping, bottom corner level 1
    call    chunk_light_create
    mov     r13, rax
    xor     eax, eax
    test    r13, r13
    setne   al
    CHK9_RAX 1, nm9_le_cl2

    xor     edi, edi
    mov     esi, 16
    mov     edx, 64
    mov     ecx, 0
    mov     r8d, 15
    call    s9_emit_set
    mov     edi, 1
    xor     esi, esi
    mov     edx, 64
    mov     ecx, -1
    mov     r8d, 15
    call    s9_emit_set
    mov     edi, 2
    mov     esi, 1
    mov     edx, 320
    mov     ecx, 1
    mov     r8d, 15
    call    s9_emit_set
    mov     edi, 3
    mov     esi, 1
    mov     edx, -65
    mov     ecx, 1
    mov     r8d, 15
    call    s9_emit_set
    mov     edi, 4
    mov     esi, 1
    mov     edx, 1
    mov     ecx, 1
    xor     r8d, r8d
    call    s9_emit_set
    mov     edi, 5
    mov     esi, 5
    mov     edx, 64
    mov     ecx, 5
    mov     r8d, 20
    call    s9_emit_set
    mov     edi, 6
    xor     esi, esi
    mov     edx, -64
    xor     ecx, ecx
    mov     r8d, 1
    call    s9_emit_set
    mov     rdi, r13
    lea     rsi, [rip + s9_emis]
    mov     edx, 7
    call    light_engine_propagate_block
    CHK9_RAX 1, nm9_le_badseeds
    mov     rdi, r13
    mov     esi, 5
    mov     edx, 64
    mov     ecx, 5
    call    chunk_light_get_block_xyz
    CHK9_RAX 15, nm9_le_clamped
    mov     rdi, r13
    xor     esi, esi
    mov     edx, -64
    xor     ecx, ecx
    call    chunk_light_get_block_xyz
    CHK9_RAX 1, nm9_le_corner1
    mov     rdi, r13
    mov     esi, 1
    mov     edx, 1
    mov     ecx, 1
    call    chunk_light_get_block_xyz
    CHK9_RAX 0, nm9_le_skipped
    mov     rdi, r13
    call    light_engine_count_block_lit
    CHK9_RAX 3038, nm9_le_cl2_count

    xor     edi, edi
    lea     rsi, [rip + s9_emis]
    mov     edx, 1
    call    light_engine_propagate_block
    CHK9_RAX -1, nm9_le_null_cl
    mov     rdi, r13
    xor     esi, esi
    mov     edx, 1
    call    light_engine_propagate_block
    CHK9_RAX -1, nm9_le_null_em
    mov     rdi, r13
    lea     rsi, [rip + s9_emis]
    mov     edx, -1
    call    light_engine_propagate_block
    CHK9_RAX -1, nm9_le_negcnt
    mov     rdi, r13
    xor     esi, esi
    xor     edx, edx
    call    light_engine_propagate_block
    CHK9_RAX 1, nm9_le_zeroem

    # cl3: sky flood + block light preservation
    call    chunk_light_create
    mov     r14, rax
    xor     eax, eax
    test    r14, r14
    setne   al
    CHK9_RAX 1, nm9_le_cl3
    mov     rdi, r14
    xor     esi, esi
    mov     edx, 319
    xor     ecx, ecx
    mov     r8d, 3
    call    chunk_light_set_sky_xyz
    CHK9_RAX 1, nm9_le_pre_sky
    mov     rdi, r14
    mov     esi, 1
    mov     edx, 2
    mov     ecx, 3
    mov     r8d, 9
    call    chunk_light_set_block_xyz
    CHK9_RAX 1, nm9_le_pre_bl
    mov     rdi, r14
    call    light_engine_propagate_sky
    CHK9_RAX 1, nm9_le_sky
    mov     rdi, r14
    xor     esi, esi
    mov     edx, 319
    xor     ecx, ecx
    call    chunk_light_get_sky_xyz
    CHK9_RAX 15, nm9_le_sky_top
    mov     rdi, r14
    xor     esi, esi
    mov     edx, 318
    xor     ecx, ecx
    call    chunk_light_get_sky_xyz
    CHK9_RAX 15, nm9_le_sky_318
    mov     rdi, r14
    xor     esi, esi
    mov     edx, -64
    xor     ecx, ecx
    call    chunk_light_get_sky_xyz
    CHK9_RAX 15, nm9_le_sky_bot
    mov     rdi, r14
    mov     esi, 8
    mov     edx, 100
    mov     ecx, 8
    call    chunk_light_get_sky_xyz
    CHK9_RAX 15, nm9_le_sky_mid
    mov     rdi, r14
    mov     esi, 15
    mov     edx, -64
    mov     ecx, 15
    call    chunk_light_get_sky_xyz
    CHK9_RAX 15, nm9_le_sky_c2
    mov     rdi, r14
    call    light_engine_count_sky_lit
    CHK9_RAX 98304, nm9_le_sky_cnt
    mov     rdi, r14
    mov     esi, 1
    mov     edx, 2
    mov     ecx, 3
    call    chunk_light_get_block_xyz
    CHK9_RAX 9, nm9_le_sky_bl
    mov     rdi, r14
    call    light_engine_count_block_lit
    CHK9_RAX 1, nm9_le_sky_blcnt
    xor     edi, edi
    call    light_engine_propagate_sky
    CHK9_RAX -1, nm9_le_sky_null

    # cl4: propagate_all
    call    chunk_light_create
    mov     r15, rax
    xor     eax, eax
    test    r15, r15
    setne   al
    CHK9_RAX 1, nm9_le_cl4
    xor     edi, edi
    mov     esi, 8
    mov     edx, 64
    mov     ecx, 8
    mov     r8d, 15
    call    s9_emit_set
    mov     rdi, r15
    lea     rsi, [rip + s9_emis]
    mov     edx, 1
    call    light_engine_propagate_all
    CHK9_RAX 1, nm9_le_all
    mov     rdi, r15
    call    light_engine_count_block_lit
    CHK9_RAX 3335, nm9_le_all_b
    mov     rdi, r15
    call    light_engine_count_sky_lit
    CHK9_RAX 98304, nm9_le_all_s
    mov     rdi, r15
    mov     esi, 8
    mov     edx, 64
    mov     ecx, 8
    call    chunk_light_get_block_xyz
    CHK9_RAX 15, nm9_le_all_b0
    mov     rdi, r15
    xor     esi, esi
    mov     edx, -64
    xor     ecx, ecx
    call    chunk_light_get_sky_xyz
    CHK9_RAX 15, nm9_le_all_s0
    xor     edi, edi
    lea     rsi, [rip + s9_emis]
    mov     edx, 1
    call    light_engine_propagate_all
    CHK9_RAX -1, nm9_le_all_null
    mov     rdi, r15
    xor     esi, esi
    mov     edx, 1
    call    light_engine_propagate_all
    CHK9_RAX -1, nm9_le_all_nulle
    xor     edi, edi
    call    light_engine_count_block_lit
    CHK9_RAX 0, nm9_le_badcl
    xor     edi, edi
    call    light_engine_count_sky_lit
    CHK9_RAX 0, nm9_le_badsl

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
