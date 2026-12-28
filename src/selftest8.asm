.intel_syntax noprefix

# ===========================================================================
# Slice 8 self-test: ScheduledTick heap, Level, chunk light storage
# ===========================================================================

.section .bss
.align 16
s8_spec:   .zero 32
s8_out:    .zero 40
s8_ea:     .zero 40
s8_eb:     .zero 40
s8_ec:     .zero 40
s8_ed:     .zero 40
s8_ee:     .zero 40
s8_drain:  .zero 400

.section .rodata
# --- tickqueue names ---
nm8_tq_create:      .asciz "tq.create.nonnull"
nm8_tq_count0:      .asciz "tq.create.count=0"
nm8_tq_cap_init:    .asciz "tq.create(2).capacity=2"
nm8_tq_next_empty:  .asciz "tq.empty.nextTrigger=-1"
nm8_tq_peek_empty:  .asciz "tq.empty.peek=0"
nm8_tq_pop_empty:   .asciz "tq.empty.pop=0"
nm8_tq_sched1:      .asciz "tq.schedule[0]=1"
nm8_tq_sched2:      .asciz "tq.schedule[1]=1"
nm8_tq_sched3:      .asciz "tq.schedule[2]=1"
nm8_tq_sched4:      .asciz "tq.schedule[3]=1"
nm8_tq_sched5:      .asciz "tq.schedule[4]=1"
nm8_tq_sched6:      .asciz "tq.schedule[5]=1"
nm8_tq_sched7:      .asciz "tq.schedule[6]=1"
nm8_tq_count7:      .asciz "tq.after7.count=7"
nm8_tq_cap8:        .asciz "tq.after7.grownCapacity=8"
nm8_tq_next25:      .asciz "tq.after7.nextTrigger=25"
nm8_tq_peek_ret:    .asciz "tq.peek.ret=1"
nm8_tq_peek_trig:   .asciz "tq.peek.trigger=25"
nm8_tq_peek_state:  .asciz "tq.peek.state=66"
nm8_tq_pop1:        .asciz "tq.pop[0].ret=1"
nm8_tq_po1_trig:    .asciz "tq.pop[0].trigger=25"
nm8_tq_po1_x:       .asciz "tq.pop[0].x=-1"
nm8_tq_po1_y:       .asciz "tq.pop[0].y=-64"
nm8_tq_po1_z:       .asciz "tq.pop[0].z=-1"
nm8_tq_po1_state:   .asciz "tq.pop[0].state=66"
nm8_tq_po1_prio:    .asciz "tq.pop[0].priority=0"
nm8_tq_po1_seq:     .asciz "tq.pop[0].subTickOrder=5"
nm8_tq_peek2_ret:   .asciz "tq.afterPop1.peek=1"
nm8_tq_peek2_trig:  .asciz "tq.afterPop1.peek.trigger=50"
nm8_tq_peek2_state: .asciz "tq.afterPop1.peek.state=22"
nm8_tq_pop2:        .asciz "tq.pop[1].ret=1"
nm8_tq_po2_trig:    .asciz "tq.pop[1].trigger=50"
nm8_tq_po2_state:   .asciz "tq.pop[1].state=22"
nm8_tq_pop3:        .asciz "tq.pop[2].ret=1"
nm8_tq_po3_trig:    .asciz "tq.pop[2].trigger=50"
nm8_tq_po3_state:   .asciz "tq.pop[2].state=55"
nm8_tq_pop4:        .asciz "tq.pop[3].ret=1"
nm8_tq_po4_trig:    .asciz "tq.pop[3].trigger=100"
nm8_tq_po4_state:   .asciz "tq.pop[3].state=11"
nm8_tq_pop5:        .asciz "tq.pop[4].ret=1"
nm8_tq_po5_trig:    .asciz "tq.pop[4].trigger=100"
nm8_tq_po5_state:   .asciz "tq.pop[4].state=44"
nm8_tq_pop6:        .asciz "tq.pop[5].ret=1"
nm8_tq_po6_trig:    .asciz "tq.pop[5].trigger=100"
nm8_tq_po6_state:   .asciz "tq.pop[5].state=33"
nm8_tq_pop7:        .asciz "tq.pop[6].ret=1"
nm8_tq_po7_trig:    .asciz "tq.pop[6].trigger=100"
nm8_tq_po7_state:   .asciz "tq.pop[6].state=77"
nm8_tq_count0b:     .asciz "tq.after7.count=0"
nm8_tq_next_none:   .asciz "tq.after7.nextTrigger=-1"
nm8_tq_peek0b:      .asciz "tq.after7.peek=0"
nm8_tq_pop0b:       .asciz "tq.after7.pop=0"
nm8_tq_clear:       .asciz "tq.clear=1"
nm8_tq_clear_cnt:   .asciz "tq.clear.count=0"
nm8_tq_clear_next:  .asciz "tq.clear.nextTrigger=-1"
nm8_tq_drain_empty: .asciz "tq.drain.empty=0"
nm8_tq_ds1:         .asciz "tq.drain.sched[0]=1"
nm8_tq_ds2:         .asciz "tq.drain.sched[1]=1"
nm8_tq_ds3:         .asciz "tq.drain.sched[2]=1"
nm8_tq_ds4:         .asciz "tq.drain.sched[3]=1"
nm8_tq_ds5:         .asciz "tq.drain.sched[4]=1"
nm8_tq_dnext10:     .asciz "tq.drain.nextTrigger=10"
nm8_tq_drain_at0:   .asciz "tq.drain(current=0)=0"
nm8_tq_drain20:     .asciz "tq.drain(current=20,max8)=3"
nm8_tq_drain20_s0s: .asciz "tq.drain[0].state=1"
nm8_tq_drain20_s1s: .asciz "tq.drain[1].state=2"
nm8_tq_drain20_s2s: .asciz "tq.drain[2].state=3"
nm8_tq_drain20_s0t: .asciz "tq.drain[0].trigger=10"
nm8_tq_drain20_s1t: .asciz "tq.drain[1].trigger=20"
nm8_tq_drain20_s2t: .asciz "tq.drain[2].trigger=20"
nm8_tq_dnext30:     .asciz "tq.drain.nextTrigger=30"
nm8_tq_drain100:    .asciz "tq.drain(current=100,max1)=1"
nm8_tq_drain100_s0: .asciz "tq.drain(max1)[0].state=4"
nm8_tq_dnext40:     .asciz "tq.drain.nextTrigger=40"
nm8_tq_drain40:     .asciz "tq.drain(current=40,max4)=1"
nm8_tq_drain40_s0:  .asciz "tq.drain(40)[0].state=5"
nm8_tq_dfinal_cnt:  .asciz "tq.drain.final.count=0"
nm8_tq_dfinal_next: .asciz "tq.drain.final.nextTrigger=-1"
nm8_tq_dfinal0:     .asciz "tq.drain.final(current=40)=0"
nm8_tq_bad_max:     .asciz "tq.drain(max=0)=-1"
nm8_tq_bad_out:     .asciz "tq.drain(out=NULL)=-1"
nm8_tq_bad_q:       .asciz "tq.drain(q=NULL)=-1"
nm8_tq_sched_nullq: .asciz "tq.schedule(q=NULL)=0"
nm8_tq_sched_nulls: .asciz "tq.schedule(spec=NULL)=0"
nm8_tq_clear_null:  .asciz "tq.clear(NULL)=0"
nm8_tq_count_null:  .asciz "tq.count(NULL)=0"
nm8_tq_peek_null:   .asciz "tq.peek(NULL)=0"
nm8_tq_pop_null:    .asciz "tq.pop(NULL)=0"
nm8_tq_next_null:   .asciz "tq.nextTrigger(NULL)=-1"
nm8_tq_cap_null:    .asciz "tq.capacity(NULL)=0"
nm8_tq_create_def:  .asciz "tq.create(0).nonnull"
nm8_tq_create_dcap: .asciz "tq.create(0).capacity=16"
nm8_tq_create_dcnt: .asciz "tq.create(0).count=0"
nm8_tq_ol_ab:       .asciz "tq.orderLess(10/0,10/1)=1"
nm8_tq_ol_ba:       .asciz "tq.orderLess(10/1,10/0)=0"
nm8_tq_ol_ca:       .asciz "tq.orderLess(9/2,10/0)=1"
nm8_tq_ol_aa:       .asciz "tq.orderLess(self,self)=0"
nm8_tq_ol_ef:       .asciz "tq.orderLess(seq5,seq4)=0"
nm8_tq_ol_fe:       .asciz "tq.orderLess(seq4,seq5)=1"
nm8_tq_stress_cnt:  .asciz "tq.stress.count=64"
nm8_tq_stress_cap:  .asciz "tq.stress.capacity=64"
nm8_tq_stress_sched: .asciz "tq.stress.scheduleAllSucceeded"
nm8_tq_stress_viol: .asciz "tq.stress.monotonicViolations=0"
nm8_tq_stress_sum:  .asciz "tq.stress.stateSum=2080"
nm8_tq_stress_cnt0: .asciz "tq.stress.finalCount=0"
nm8_tq_stress_next: .asciz "tq.stress.finalNextTrigger=-1"
nm8_tq_stress_pop0: .asciz "tq.stress.finalPop=0"

# --- level names ---
nm8_lv_create:      .asciz "level.create.nonnull"
nm8_lv_seed:        .asciz "level.seed=987654321"
nm8_lv_gt0:         .asciz "level.gameTime=0"
nm8_lv_dt0:         .asciz "level.dayTime=0"
nm8_lv_cc0:         .asciz "level.chunkCount=0"
nm8_lv_rand:        .asciz "level.random.nonnull"
nm8_lv_tq:          .asciz "level.tickQueue.nonnull"
nm8_lv_air:         .asciz "level.getBlock(missingChunk)=0"
nm8_lv_bady320:     .asciz "level.getBlock(y=320)=-1"
nm8_lv_badym65:     .asciz "level.getBlock(y=-65)=-1"
nm8_lv_get_null:    .asciz "level.getBlock(NULL)=-1"
nm8_lv_set1:        .asciz "level.setBlock(17,64,-3)=1"
nm8_lv_cc1:         .asciz "level.chunkCount=1"
nm8_lv_get42:       .asciz "level.getBlock(17,64,-3)=42"
nm8_lv_nb_xm:       .asciz "level.neighbor(16,64,-3)=0"
nm8_lv_nb_ym:       .asciz "level.neighbor(17,63,-3)=0"
nm8_lv_nb_zm:       .asciz "level.neighbor(17,64,-4)=0"
nm8_lv_nb_zp:       .asciz "level.neighbor(17,64,-2)=0"
nm8_lv_find0:       .asciz "level.findChunk(1,-1)=0"
nm8_lv_findnone:    .asciz "level.findChunk(0,0)=-1"
nm8_lv_entry_nn:    .asciz "level.chunkEntry(0).nonnull"
nm8_lv_entry_cx:    .asciz "level.chunkEntry(0).cx=1"
nm8_lv_entry_cz:    .asciz "level.chunkEntry(0).cz=-1"
nm8_lv_entry_grid:  .asciz "level.chunkEntry(0).gridNonnull"
nm8_lv_getchunk_eq: .asciz "level.getChunk(1,-1)==entry.grid"
nm8_lv_getchunk0:   .asciz "level.getChunk(0,0)=NULL"
nm8_lv_entry1:      .asciz "level.chunkEntry(1)=NULL"
nm8_lv_entryneg:    .asciz "level.chunkEntry(-1)=NULL"
nm8_lv_set7:        .asciz "level.setBlock(16,-64,-16)=1"
nm8_lv_get7:        .asciz "level.getBlock(16,-64,-16)=7"
nm8_lv_still42:     .asciz "level.getBlock(17,64,-3) still 42"
nm8_lv_cc1b:        .asciz "level.chunkCount still 1"
nm8_lv_set99:       .asciz "level.setBlock(0,319,0)=1"
nm8_lv_cc2:         .asciz "level.chunkCount=2"
nm8_lv_get99:       .asciz "level.getBlock(0,319,0)=99"
nm8_lv_badset320:   .asciz "level.setBlock(y=320)=0"
nm8_lv_badsetm65:   .asciz "level.setBlock(y=-65)=0"
nm8_lv_badset_null: .asciz "level.setBlock(NULL)=0"
nm8_lv_cc2b:        .asciz "level.chunkCount still 2"
nm8_lv_goc1:        .asciz "level.getOrCreate(-2,3).nonnull"
nm8_lv_cc3:         .asciz "level.chunkCount=3"
nm8_lv_goc_same:    .asciz "level.getOrCreate(-2,3) stable"
nm8_lv_cc3b:        .asciz "level.chunkCount still 3"
nm8_lv_getnegair:   .asciz "level.getBlock(-25,0,55)=0"
nm8_lv_set123:      .asciz "level.setBlock(-25,0,55)=1"
nm8_lv_get123:      .asciz "level.getBlock(-25,0,55)=123"
nm8_lv_unload1:     .asciz "level.unloadChunk(1,-1)=1"
nm8_lv_cc2c:        .asciz "level.chunkCount=2 after unload"
nm8_lv_unloaded_nul: .asciz "level.getChunk(1,-1)=NULL"
nm8_lv_unloaded_air: .asciz "level.getBlock(unloaded)=0"
nm8_lv_unloaded2:   .asciz "level.getBlock(unloaded bottom)=0"
nm8_lv_unload1b:    .asciz "level.unloadChunk(1,-1) again=0"
nm8_lv_get99b:      .asciz "level.getBlock(0,319,0) still 99"
nm8_lv_get123b:     .asciz "level.getBlock(-25,0,55) still 123"
nm8_lv_unload00:    .asciz "level.unloadChunk(0,0)=1"
nm8_lv_cc1c:        .asciz "level.chunkCount=1 after swap-unload"
nm8_lv_swap_grid:   .asciz "level swapped chunk(-2,3) grid intact"
nm8_lv_get123c:     .asciz "level.getBlock(-25,0,55) survives swap"
nm8_lv_get99gone:   .asciz "level.getBlock(0,319,0)=0 after unload"
nm8_lv_goc00:       .asciz "level.getOrCreate(0,0) recreates"
nm8_lv_cc2d:        .asciz "level.chunkCount=2 after recreate"
nm8_lv_recreated_air: .asciz "level.recreated(0,319,0)=0"
nm8_lv_unloadneg:   .asciz "level.unloadChunk(-2,3)=1"
nm8_lv_cc1d:        .asciz "level.chunkCount=1 final"
nm8_lv_neg_gone:    .asciz "level.getChunk(-2,3)=NULL"
nm8_lv_tick20:      .asciz "level.tick(20)=1"
nm8_lv_gt20:        .asciz "level.gameTime=20"
nm8_lv_dt20:        .asciz "level.dayTime=20"
nm8_lv_tick5:       .asciz "level.tick(5)=1"
nm8_lv_gt25:        .asciz "level.gameTime=25"
nm8_lv_dt25:        .asciz "level.dayTime=25"
nm8_lv_tickneg:     .asciz "level.tick(-1)=0"
nm8_lv_gt25b:       .asciz "level.gameTime=25 unchanged"
nm8_lv_dt25b:       .asciz "level.dayTime=25 unchanged"
nm8_lv_rng0:        .asciz "level.nextRandomInt[0] matches Legacy(seed)"
nm8_lv_rng1:        .asciz "level.nextRandomInt[1] matches Legacy(seed)"
nm8_lv_rng2:        .asciz "level.nextRandomInt[2] matches Legacy(seed)"
nm8_lv_sched_time:  .asciz "level.setGameTime(0)"
nm8_lv_sched_day:   .asciz "level.setDayTime(0)"
nm8_lv_sched_null_s: .asciz "level.scheduleTick(spec=NULL)=0"
nm8_lv_sched_null_l: .asciz "level.scheduleTick(level=NULL)=0"
nm8_lv_ls1:         .asciz "level.scheduleTick[0]=1"
nm8_lv_ls2:         .asciz "level.scheduleTick[1]=1"
nm8_lv_ls3:         .asciz "level.scheduleTick[2]=1"
nm8_lv_ls4:         .asciz "level.scheduleTick[3]=1"
nm8_lv_lnext5:      .asciz "level.nextTickTrigger=5"
nm8_lv_lt5:         .asciz "level.tick(5)=1 (schedule)"
nm8_lv_lgt5:        .asciz "level.gameTime=5"
nm8_lv_ld5:         .asciz "level.drainDue(gameTime=5)=2"
nm8_lv_ld5_s0:      .asciz "level.drainDue[0].state=500"
nm8_lv_ld5_s1:      .asciz "level.drainDue[1].state=700"
nm8_lv_ld5_t0:      .asciz "level.drainDue[0].trigger=5"
nm8_lv_ld5_t1:      .asciz "level.drainDue[1].trigger=5"
nm8_lv_lnext12:     .asciz "level.nextTickTrigger=12"
nm8_lv_ld5b:        .asciz "level.drainDue again at 5=0"
nm8_lv_lt0:         .asciz "level.tick(0)=1"
nm8_lv_lt7:         .asciz "level.tick(7)=1"
nm8_lv_lgt12:       .asciz "level.gameTime=12"
nm8_lv_ld12:        .asciz "level.drainDue(gameTime=12)=1"
nm8_lv_ld12_s0:     .asciz "level.drainDue[0].state=600"
nm8_lv_lnext20:     .asciz "level.nextTickTrigger=20"
nm8_lv_lt8:         .asciz "level.tick(8)=1"
nm8_lv_lgt20:       .asciz "level.gameTime=20"
nm8_lv_ld20max1:    .asciz "level.drainDue(max=1)=1"
nm8_lv_ld20_s0:     .asciz "level.drainDue(max=1)[0].state=800"
nm8_lv_ld_final0:   .asciz "level.drainDue final=0"
nm8_lv_lnext_none:  .asciz "level.nextTickTrigger=-1"
nm8_lv_ld_badmax:   .asciz "level.drainDue(max=0)=-1"
nm8_lv_ld_badlv:    .asciz "level.drainDue(level=NULL)=-1"

# --- light names ---
nm8_cl_create:      .asciz "light.create.nonnull"
nm8_cl_lc0:         .asciz "light.init.layers=0"
nm8_cl_get0:        .asciz "light.getBlock(0,0)=0"
nm8_cl_hb0:         .asciz "light.init.hasBlockLayer(0)=0"
nm8_cl_bl0:         .asciz "light.init.blockLayer(0)=NULL"
nm8_cl_set01:       .asciz "light.setBlock(0,0,7)=1"
nm8_cl_hb1:         .asciz "light.hasBlockLayer(0)=1"
nm8_cl_lc1:         .asciz "light.layers=1"
nm8_cl_get7:        .asciz "light.getBlock(0,0)=7"
nm8_cl_get1_0:      .asciz "light.getBlock(0,1)=0 (default)"
nm8_cl_bl1:         .asciz "light.blockLayer(0).nonnull"
nm8_cl_sl0:         .asciz "light.skyLayer(0)=NULL before sky set"
nm8_cl_set4095:     .asciz "light.setBlock(0,4095,15)=1"
nm8_cl_get4095:     .asciz "light.getBlock(0,4095)=15"
nm8_cl_get7b:       .asciz "light.getBlock(0,0) still 7"
nm8_cl_lc1b:        .asciz "light.layers still 1"
nm8_cl_bl_same:     .asciz "light.blockLayer(0) stable ptr"
nm8_cl_oob_get:     .asciz "light.getBlock(index=4096)=-1"
nm8_cl_oob_set:     .asciz "light.setBlock(index=4096)=0"
nm8_cl_sec24_get:   .asciz "light.getBlock(section=24)=-1"
nm8_cl_sec24_set:   .asciz "light.setBlock(section=24)=0"
nm8_cl_sec23_set:   .asciz "light.setBlock(23,0,3)=1"
nm8_cl_lc2:         .asciz "light.layers=2"
nm8_cl_sec23_get:   .asciz "light.getBlock(23,0)=3"
nm8_cl_sec22_get:   .asciz "light.getBlock(22,0)=0"
nm8_cl_sky0_set:    .asciz "light.setSky(0,0,15)=1"
nm8_cl_lc3:         .asciz "light.layers=3"
nm8_cl_sky0_get:    .asciz "light.getSky(0,0)=15"
nm8_cl_get7c:       .asciz "light.getBlock(0,0) still 7 after sky"
nm8_cl_sky23_set:   .asciz "light.setSky(23,4095,11)=1"
nm8_cl_lc4:         .asciz "light.layers=4"
nm8_cl_sky23_get:   .asciz "light.getSky(23,4095)=11"
nm8_cl_sl23:        .asciz "light.skyLayer(23).nonnull"

nm8_cl2_create:     .asciz "light.cl2.create.nonnull"
nm8_cl2_lc0:        .asciz "light.cl2.init.layers=0"
nm8_cl2_s1:         .asciz "light.cl2.setBlockXYZ(3,64,5,9)=1"
nm8_cl2_g1:         .asciz "light.cl2.getBlockXYZ(3,64,5)=9"
nm8_cl2_g1lay:      .asciz "light.cl2.getBlock(section8,index83)=9"
nm8_cl2_g1n:        .asciz "light.cl2.getBlockXYZ(3,63,5)=0"
nm8_cl2_s2:         .asciz "light.cl2.setBlockXYZ(15,80,15,14)=1"
nm8_cl2_g2:         .asciz "light.cl2.getBlockXYZ(15,80,15)=14"
nm8_cl2_g2lay:      .asciz "light.cl2.getBlock(section9,index255)=14"
nm8_cl2_s3:         .asciz "light.cl2.setBlockXYZ(1,68,2,5)=1"
nm8_cl2_g3:         .asciz "light.cl2.getBlockXYZ(1,68,2)=5"
nm8_cl2_g3lay:      .asciz "light.cl2.getBlock(section8,index1057)=5"
nm8_cl2_s4:         .asciz "light.cl2.setBlockXYZ(0,-64,0,6)=1"
nm8_cl2_g4:         .asciz "light.cl2.getBlockXYZ(0,-64,0)=6"
nm8_cl2_g4lay:      .asciz "light.cl2.getBlock(section0,index0)=6"
nm8_cl2_s5:         .asciz "light.cl2.setBlockXYZ(0,319,0,8)=1"
nm8_cl2_g5:         .asciz "light.cl2.getBlockXYZ(0,319,0)=8"
nm8_cl2_g5lay:      .asciz "light.cl2.getBlock(section23,index3840)=8"
nm8_cl2_lc4:        .asciz "light.cl2.layers=4"
nm8_cl2_hb8:        .asciz "light.cl2.hasBlockLayer(8)=1"
nm8_cl2_hb7:        .asciz "light.cl2.hasBlockLayer(7)=0"
nm8_cl2_badx_s:     .asciz "light.cl2.setBlockXYZ(x=16)=0"
nm8_cl2_badx_g:     .asciz "light.cl2.getBlockXYZ(x=16)=-1"
nm8_cl2_badz_s:     .asciz "light.cl2.setBlockXYZ(z=-1)=0"
nm8_cl2_badz_g:     .asciz "light.cl2.getBlockXYZ(z=-1)=-1"
nm8_cl2_bady_s:     .asciz "light.cl2.setBlockXYZ(y=320)=0"
nm8_cl2_bady_g:     .asciz "light.cl2.getBlockXYZ(y=320)=-1"
nm8_cl2_badym_s:    .asciz "light.cl2.setBlockXYZ(y=-65)=0"
nm8_cl2_badym_g:    .asciz "light.cl2.getBlockXYZ(y=-65)=-1"
nm8_cl2_sky_s:      .asciz "light.cl2.setSkyXYZ(1,2,3,12)=1"
nm8_cl2_sky_g:      .asciz "light.cl2.getSkyXYZ(1,2,3)=12"
nm8_cl2_sky_l:      .asciz "light.cl2.getSky(section4,index561)=12"
nm8_cl2_sky_def:    .asciz "light.cl2.getSkyXYZ(0,0,0)=0"
nm8_cl2_lc5:        .asciz "light.cl2.layers=5"
nm8_cl2_hs4:        .asciz "light.cl2.hasSkyLayer(4)=1"
nm8_cl2_sky_badx_s: .asciz "light.cl2.setSkyXYZ(x=16)=0"
nm8_cl2_sky_badx_g: .asciz "light.cl2.getSkyXYZ(x=16)=-1"
nm8_cl2_sky_bady_s: .asciz "light.cl2.setSkyXYZ(y=320)=0"
nm8_cl2_sky_bady_g: .asciz "light.cl2.getSkyXYZ(y=320)=-1"

nm8_cl3_create:     .asciz "light.cl3.create.nonnull"
nm8_cl3_fill:       .asciz "light.cl3.fillSection(8,13,15)=1"
nm8_cl3_lc2:        .asciz "light.cl3.layers=2"
nm8_cl3_hb8:        .asciz "light.cl3.hasBlockLayer(8)=1"
nm8_cl3_hs8:        .asciz "light.cl3.hasSkyLayer(8)=1"
nm8_cl3_gb0:        .asciz "light.cl3.getBlock(8,0)=13"
nm8_cl3_gb4095:     .asciz "light.cl3.getBlock(8,4095)=13"
nm8_cl3_gs777:      .asciz "light.cl3.getSky(8,777)=15"
nm8_cl3_gb7:        .asciz "light.cl3.getBlock(7,0)=0"
nm8_cl3_gs7:        .asciz "light.cl3.getSky(7,0)=0"
nm8_cl3_set:        .asciz "light.cl3.setBlock(8,5,2)=1"
nm8_cl3_gb5:        .asciz "light.cl3.getBlock(8,5)=2"
nm8_cl3_gb6:        .asciz "light.cl3.getBlock(8,6)=13"
nm8_cl3_refill:     .asciz "light.cl3.fillSection(8,0,6)=1"
nm8_cl3_hb8b:       .asciz "light.cl3.hasBlockLayer(8)=0 after zero-fill"
nm8_cl3_hs8b:       .asciz "light.cl3.hasSkyLayer(8)=1"
nm8_cl3_lc1:        .asciz "light.cl3.layers=1"
nm8_cl3_gb5b:       .asciz "light.cl3.getBlock(8,5)=0 after zero-fill"
nm8_cl3_gs0:        .asciz "light.cl3.getSky(8,0)=6"
nm8_cl3_gs4095:     .asciz "light.cl3.getSky(8,4095)=6"
nm8_cl3_fillbad:    .asciz "light.cl3.fillSection(section=24)=0"

nm8_cl4_create:     .asciz "light.cl4.create.nonnull"
nm8_cl4_fill:       .asciz "light.cl4.fillSection(4,15,15)=1"
nm8_cl4_lc2:        .asciz "light.cl4.layers=2"
nm8_cl4_clear:      .asciz "light.cl4.clearSection(4)=1"
nm8_cl4_lc0:        .asciz "light.cl4.layers=0 after clear"
nm8_cl4_gb:         .asciz "light.cl4.getBlock(4,0)=0"
nm8_cl4_gs:         .asciz "light.cl4.getSky(4,0)=0"
nm8_cl4_hb:         .asciz "light.cl4.hasBlockLayer(4)=0"
nm8_cl4_hs:         .asciz "light.cl4.hasSkyLayer(4)=0"
nm8_cl4_clearbad:   .asciz "light.cl4.clearSection(30)=0"

nm8_cl_null_gb:     .asciz "light.getBlock(NULL)=-1"
nm8_cl_null_sb:     .asciz "light.setBlock(NULL)=0"
nm8_cl_null_gs:     .asciz "light.getSky(NULL)=-1"
nm8_cl_null_ss:     .asciz "light.setSky(NULL)=0"
nm8_cl_null_gbx:    .asciz "light.getBlockXYZ(NULL)=-1"
nm8_cl_null_sbx:    .asciz "light.setBlockXYZ(NULL)=0"
nm8_cl_null_gsx:    .asciz "light.getSkyXYZ(NULL)=-1"
nm8_cl_null_ssx:    .asciz "light.setSkyXYZ(NULL)=0"
nm8_cl_null_fill:   .asciz "light.fillSection(NULL)=0"
nm8_cl_null_clear:  .asciz "light.clearSection(NULL)=0"
nm8_cl_null_lc:     .asciz "light.layerCount(NULL)=0"
nm8_cl_null_bl:     .asciz "light.blockLayer(NULL)=0"
nm8_cl_null_sl:     .asciz "light.skyLayer(NULL)=0"
nm8_cl_null_hb:     .asciz "light.hasBlockLayer(NULL)=0"
nm8_cl_null_hs:     .asciz "light.hasSkyLayer(NULL)=0"

# --- macros ---
.macro CHK_RAX exp, name
    mov     rdi, rax
    mov     rsi, \exp
    lea     rdx, [rip + \name]
    call    rt_check_eq
.endm

.macro CHK_OUT64 off, exp, name
    mov     rdi, qword ptr [rip + s8_out + \off]
    mov     rsi, \exp
    lea     rdx, [rip + \name]
    call    rt_check_eq
.endm

.macro CHK_OUT32 off, exp, name
    movsxd  rdi, dword ptr [rip + s8_out + \off]
    mov     rsi, \exp
    lea     rdx, [rip + \name]
    call    rt_check_eq
.endm

.section .text

# r12 = tick queue; args: rdi=trigger, esi=x, edx=y, ecx=z, r8d=state, r9d=prio
.type s8_sched6, @function
s8_sched6:
    mov     qword ptr [rip + s8_spec], rdi
    mov     dword ptr [rip + s8_spec + 8], esi
    mov     dword ptr [rip + s8_spec + 12], edx
    mov     dword ptr [rip + s8_spec + 16], ecx
    mov     dword ptr [rip + s8_spec + 20], r8d
    mov     dword ptr [rip + s8_spec + 24], r9d
    mov     rdi, r12
    lea     rsi, [rip + s8_spec]
    jmp     tick_queue_schedule

# r13 = level; same arg convention
.type s8_lsched6, @function
s8_lsched6:
    mov     qword ptr [rip + s8_spec], rdi
    mov     dword ptr [rip + s8_spec + 8], esi
    mov     dword ptr [rip + s8_spec + 12], edx
    mov     dword ptr [rip + s8_spec + 16], ecx
    mov     dword ptr [rip + s8_spec + 20], r8d
    mov     dword ptr [rip + s8_spec + 24], r9d
    mov     rdi, r13
    lea     rsi, [rip + s8_spec]
    jmp     level_schedule_tick

.type s8_pop_out, @function
# r12=q; calls tick_queue_pop into s8_out; returns eax
s8_pop_out:
    mov     rdi, r12
    lea     rsi, [rip + s8_out]
    jmp     tick_queue_pop

# ===========================================================================
.global selftest8_main
.type selftest8_main, @function
selftest8_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15

# ======================= TickQueue: basic heap ============================
    mov     edi, 2
    call    tick_queue_create
    mov     r12, rax
    xor     eax, eax
    test    r12, r12
    setne   al
    CHK_RAX 1, nm8_tq_create

    mov     rdi, r12
    call    tick_queue_count
    CHK_RAX 0, nm8_tq_count0

    mov     rdi, r12
    call    tick_queue_capacity
    CHK_RAX 2, nm8_tq_cap_init

    mov     rdi, r12
    call    tick_queue_next_trigger
    CHK_RAX -1, nm8_tq_next_empty

    mov     rdi, r12
    lea     rsi, [rip + s8_out]
    call    tick_queue_peek
    CHK_RAX 0, nm8_tq_peek_empty

    call    s8_pop_out
    CHK_RAX 0, nm8_tq_pop_empty

    # 7 scheduled ticks with mixed triggers / priorities / insertion order
    mov     edi, 100
    mov     esi, 1
    mov     edx, 2
    mov     ecx, 3
    mov     r8d, 11
    xor     r9d, r9d
    call    s8_sched6
    CHK_RAX 1, nm8_tq_sched1

    mov     edi, 50
    mov     esi, -4
    mov     edx, 64
    mov     ecx, -7
    mov     r8d, 22
    xor     r9d, r9d
    call    s8_sched6
    CHK_RAX 1, nm8_tq_sched2

    mov     edi, 100
    mov     esi, 5
    mov     edx, 6
    mov     ecx, 7
    mov     r8d, 33
    mov     r9d, 1
    call    s8_sched6
    CHK_RAX 1, nm8_tq_sched3

    mov     edi, 100
    mov     esi, 8
    mov     edx, 9
    mov     ecx, 10
    mov     r8d, 44
    xor     r9d, r9d
    call    s8_sched6
    CHK_RAX 1, nm8_tq_sched4

    mov     edi, 50
    mov     esi, 2
    mov     edx, 3
    mov     ecx, 4
    mov     r8d, 55
    mov     r9d, 2
    call    s8_sched6
    CHK_RAX 1, nm8_tq_sched5

    mov     edi, 25
    mov     esi, -1
    mov     edx, -64
    mov     ecx, -1
    mov     r8d, 66
    xor     r9d, r9d
    call    s8_sched6
    CHK_RAX 1, nm8_tq_sched6

    mov     edi, 100
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 77
    mov     r9d, 1
    call    s8_sched6
    CHK_RAX 1, nm8_tq_sched7

    mov     rdi, r12
    call    tick_queue_count
    CHK_RAX 7, nm8_tq_count7

    mov     rdi, r12
    call    tick_queue_capacity
    CHK_RAX 8, nm8_tq_cap8

    mov     rdi, r12
    call    tick_queue_next_trigger
    CHK_RAX 25, nm8_tq_next25

    mov     rdi, r12
    lea     rsi, [rip + s8_out]
    call    tick_queue_peek
    CHK_RAX 1, nm8_tq_peek_ret
    CHK_OUT64 0, 25, nm8_tq_peek_trig
    CHK_OUT32 20, 66, nm8_tq_peek_state

    # pop 0: (25, -1, -64, -1, state=66, prio=0, seq=5)
    call    s8_pop_out
    CHK_RAX 1, nm8_tq_pop1
    CHK_OUT64 0, 25, nm8_tq_po1_trig
    CHK_OUT32 8, -1, nm8_tq_po1_x
    CHK_OUT32 12, -64, nm8_tq_po1_y
    CHK_OUT32 16, -1, nm8_tq_po1_z
    CHK_OUT32 20, 66, nm8_tq_po1_state
    CHK_OUT32 24, 0, nm8_tq_po1_prio
    CHK_OUT64 32, 5, nm8_tq_po1_seq

    mov     rdi, r12
    lea     rsi, [rip + s8_out]
    call    tick_queue_peek
    CHK_RAX 1, nm8_tq_peek2_ret
    CHK_OUT64 0, 50, nm8_tq_peek2_trig
    CHK_OUT32 20, 22, nm8_tq_peek2_state

    # pop 1: (50, prio 0, seq 1, state 22)
    call    s8_pop_out
    CHK_RAX 1, nm8_tq_pop2
    CHK_OUT64 0, 50, nm8_tq_po2_trig
    CHK_OUT32 20, 22, nm8_tq_po2_state

    # pop 2: (50, prio 2, seq 4, state 55)
    call    s8_pop_out
    CHK_RAX 1, nm8_tq_pop3
    CHK_OUT64 0, 50, nm8_tq_po3_trig
    CHK_OUT32 20, 55, nm8_tq_po3_state

    # pop 3: (100, prio 0, seq 0, state 11)
    call    s8_pop_out
    CHK_RAX 1, nm8_tq_pop4
    CHK_OUT64 0, 100, nm8_tq_po4_trig
    CHK_OUT32 20, 11, nm8_tq_po4_state

    # pop 4: (100, prio 0, seq 3, state 44)
    call    s8_pop_out
    CHK_RAX 1, nm8_tq_pop5
    CHK_OUT64 0, 100, nm8_tq_po5_trig
    CHK_OUT32 20, 44, nm8_tq_po5_state

    # pop 5: (100, prio 1, seq 2, state 33)
    call    s8_pop_out
    CHK_RAX 1, nm8_tq_pop6
    CHK_OUT64 0, 100, nm8_tq_po6_trig
    CHK_OUT32 20, 33, nm8_tq_po6_state

    # pop 6: (100, prio 1, seq 6, state 77)
    call    s8_pop_out
    CHK_RAX 1, nm8_tq_pop7
    CHK_OUT64 0, 100, nm8_tq_po7_trig
    CHK_OUT32 20, 77, nm8_tq_po7_state

    mov     rdi, r12
    call    tick_queue_count
    CHK_RAX 0, nm8_tq_count0b

    mov     rdi, r12
    call    tick_queue_next_trigger
    CHK_RAX -1, nm8_tq_next_none

    mov     rdi, r12
    lea     rsi, [rip + s8_out]
    call    tick_queue_peek
    CHK_RAX 0, nm8_tq_peek0b

    call    s8_pop_out
    CHK_RAX 0, nm8_tq_pop0b

# ======================= TickQueue: clear + drain =========================
    mov     rdi, r12
    call    tick_queue_clear
    CHK_RAX 1, nm8_tq_clear
    mov     rdi, r12
    call    tick_queue_count
    CHK_RAX 0, nm8_tq_clear_cnt
    mov     rdi, r12
    call    tick_queue_next_trigger
    CHK_RAX -1, nm8_tq_clear_next
    mov     rdi, r12
    xor     esi, esi
    lea     rdx, [rip + s8_drain]
    mov     ecx, 8
    call    tick_queue_drain_due
    CHK_RAX 0, nm8_tq_drain_empty

    mov     edi, 10
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 1
    xor     r9d, r9d
    call    s8_sched6
    CHK_RAX 1, nm8_tq_ds1
    mov     edi, 20
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 2
    xor     r9d, r9d
    call    s8_sched6
    CHK_RAX 1, nm8_tq_ds2
    mov     edi, 20
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 3
    mov     r9d, 1
    call    s8_sched6
    CHK_RAX 1, nm8_tq_ds3
    mov     edi, 30
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 4
    xor     r9d, r9d
    call    s8_sched6
    CHK_RAX 1, nm8_tq_ds4
    mov     edi, 40
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 5
    xor     r9d, r9d
    call    s8_sched6
    CHK_RAX 1, nm8_tq_ds5

    mov     rdi, r12
    call    tick_queue_next_trigger
    CHK_RAX 10, nm8_tq_dnext10

    mov     rdi, r12
    xor     esi, esi
    lea     rdx, [rip + s8_drain]
    mov     ecx, 8
    call    tick_queue_drain_due
    CHK_RAX 0, nm8_tq_drain_at0

    mov     rdi, r12
    mov     esi, 20
    lea     rdx, [rip + s8_drain]
    mov     ecx, 8
    call    tick_queue_drain_due
    CHK_RAX 3, nm8_tq_drain20
    movsxd  rdi, dword ptr [rip + s8_drain + 20]
    mov     rsi, 1
    lea     rdx, [rip + nm8_tq_drain20_s0s]
    call    rt_check_eq
    movsxd  rdi, dword ptr [rip + s8_drain + 60]
    mov     rsi, 2
    lea     rdx, [rip + nm8_tq_drain20_s1s]
    call    rt_check_eq
    movsxd  rdi, dword ptr [rip + s8_drain + 100]
    mov     rsi, 3
    lea     rdx, [rip + nm8_tq_drain20_s2s]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + s8_drain + 0]
    mov     rsi, 10
    lea     rdx, [rip + nm8_tq_drain20_s0t]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + s8_drain + 40]
    mov     rsi, 20
    lea     rdx, [rip + nm8_tq_drain20_s1t]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + s8_drain + 80]
    mov     rsi, 20
    lea     rdx, [rip + nm8_tq_drain20_s2t]
    call    rt_check_eq

    mov     rdi, r12
    call    tick_queue_next_trigger
    CHK_RAX 30, nm8_tq_dnext30

    mov     rdi, r12
    mov     esi, 100
    lea     rdx, [rip + s8_drain]
    mov     ecx, 1
    call    tick_queue_drain_due
    CHK_RAX 1, nm8_tq_drain100
    movsxd  rdi, dword ptr [rip + s8_drain + 20]
    mov     rsi, 4
    lea     rdx, [rip + nm8_tq_drain100_s0]
    call    rt_check_eq

    mov     rdi, r12
    call    tick_queue_next_trigger
    CHK_RAX 40, nm8_tq_dnext40

    mov     rdi, r12
    mov     esi, 40
    lea     rdx, [rip + s8_drain]
    mov     ecx, 4
    call    tick_queue_drain_due
    CHK_RAX 1, nm8_tq_drain40
    movsxd  rdi, dword ptr [rip + s8_drain + 20]
    mov     rsi, 5
    lea     rdx, [rip + nm8_tq_drain40_s0]
    call    rt_check_eq

    mov     rdi, r12
    call    tick_queue_count
    CHK_RAX 0, nm8_tq_dfinal_cnt
    mov     rdi, r12
    call    tick_queue_next_trigger
    CHK_RAX -1, nm8_tq_dfinal_next
    mov     rdi, r12
    mov     esi, 40
    lea     rdx, [rip + s8_drain]
    mov     ecx, 8
    call    tick_queue_drain_due
    CHK_RAX 0, nm8_tq_dfinal0

    # bad arguments
    mov     rdi, r12
    xor     esi, esi
    lea     rdx, [rip + s8_drain]
    xor     ecx, ecx
    call    tick_queue_drain_due
    CHK_RAX -1, nm8_tq_bad_max
    mov     rdi, r12
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 4
    call    tick_queue_drain_due
    CHK_RAX -1, nm8_tq_bad_out
    xor     edi, edi
    xor     esi, esi
    lea     rdx, [rip + s8_drain]
    mov     ecx, 4
    call    tick_queue_drain_due
    CHK_RAX -1, nm8_tq_bad_q

    xor     edi, edi
    lea     rsi, [rip + s8_spec]
    call    tick_queue_schedule
    CHK_RAX 0, nm8_tq_sched_nullq
    mov     rdi, r12
    xor     esi, esi
    call    tick_queue_schedule
    CHK_RAX 0, nm8_tq_sched_nulls

    xor     edi, edi
    call    tick_queue_clear
    CHK_RAX 0, nm8_tq_clear_null
    xor     edi, edi
    call    tick_queue_count
    CHK_RAX 0, nm8_tq_count_null
    xor     edi, edi
    lea     rsi, [rip + s8_out]
    call    tick_queue_peek
    CHK_RAX 0, nm8_tq_peek_null
    xor     edi, edi
    lea     rsi, [rip + s8_out]
    call    tick_queue_pop
    CHK_RAX 0, nm8_tq_pop_null
    xor     edi, edi
    call    tick_queue_next_trigger
    CHK_RAX -1, nm8_tq_next_null
    xor     edi, edi
    call    tick_queue_capacity
    CHK_RAX 0, nm8_tq_cap_null

    # default capacity
    xor     edi, edi
    call    tick_queue_create
    mov     rbx, rax
    xor     eax, eax
    test    rbx, rbx
    setne   al
    CHK_RAX 1, nm8_tq_create_def
    mov     rdi, rbx
    call    tick_queue_capacity
    CHK_RAX 16, nm8_tq_create_dcap
    mov     rdi, rbx
    call    tick_queue_count
    CHK_RAX 0, nm8_tq_create_dcnt

# ======================= TickQueue: orderLess direct ======================
    mov     qword ptr [rip + s8_ea + 0], 10
    mov     dword ptr [rip + s8_ea + 24], 0
    mov     qword ptr [rip + s8_ea + 32], 0
    mov     qword ptr [rip + s8_eb + 0], 10
    mov     dword ptr [rip + s8_eb + 24], 1
    mov     qword ptr [rip + s8_eb + 32], 0
    mov     qword ptr [rip + s8_ec + 0], 9
    mov     dword ptr [rip + s8_ec + 24], 2
    mov     qword ptr [rip + s8_ec + 32], 99
    mov     qword ptr [rip + s8_ee + 0], 10
    mov     dword ptr [rip + s8_ee + 24], 0
    mov     qword ptr [rip + s8_ee + 32], 5
    mov     qword ptr [rip + s8_ed + 0], 10
    mov     dword ptr [rip + s8_ed + 24], 0
    mov     qword ptr [rip + s8_ed + 32], 4

    lea     rdi, [rip + s8_ea]
    lea     rsi, [rip + s8_eb]
    call    tick_queue_order_less
    CHK_RAX 1, nm8_tq_ol_ab
    lea     rdi, [rip + s8_eb]
    lea     rsi, [rip + s8_ea]
    call    tick_queue_order_less
    CHK_RAX 0, nm8_tq_ol_ba
    lea     rdi, [rip + s8_ec]
    lea     rsi, [rip + s8_ea]
    call    tick_queue_order_less
    CHK_RAX 1, nm8_tq_ol_ca
    lea     rdi, [rip + s8_ea]
    lea     rsi, [rip + s8_ea]
    call    tick_queue_order_less
    CHK_RAX 0, nm8_tq_ol_aa
    lea     rdi, [rip + s8_ee]
    lea     rsi, [rip + s8_ed]
    call    tick_queue_order_less
    CHK_RAX 0, nm8_tq_ol_ef
    lea     rdi, [rip + s8_ed]
    lea     rsi, [rip + s8_ee]
    call    tick_queue_order_less
    CHK_RAX 1, nm8_tq_ol_fe

# ======================= TickQueue: 64-entry stress =======================
    mov     rdi, r12
    call    tick_queue_clear
    xor     ebx, ebx
    xor     ebp, ebp
.Ls8_sched_loop:
    cmp     ebx, 64
    jae     .Ls8_sched_done
    mov     rdi, rbx
    imul    rdi, rdi, 37
    and     rdi, 63
    mov     esi, ebx
    mov     edx, ebx
    add     edx, 10
    mov     ecx, ebx
    neg     ecx
    mov     r8d, ebx
    inc     r8d
    mov     r9d, ebx
    and     r9d, 1
    call    s8_sched6
    test    eax, eax
    jz      .Ls8_sched_fail
    inc     rbx
    jmp     .Ls8_sched_loop
.Ls8_sched_fail:
    mov     ebp, -1
.Ls8_sched_done:
    mov     eax, 64
    sub     eax, ebx
    CHK_RAX 0, nm8_tq_stress_sched
    mov     rdi, r12
    call    tick_queue_count
    CHK_RAX 64, nm8_tq_stress_cnt
    mov     rdi, r12
    call    tick_queue_capacity
    CHK_RAX 64, nm8_tq_stress_cap

    xor     ebx, ebx                # i
    xor     ebp, ebp                # state sum
    xor     r14d, r14d              # violations
    mov     r15, -1                 # last trigger
.Ls8_pop_loop:
    cmp     ebx, 64
    jae     .Ls8_pop_done
    call    s8_pop_out
    test    eax, eax
    jz      .Ls8_pop_broken
    mov     rax, qword ptr [rip + s8_out]
    cmp     rax, r15
    jge     .Ls8_pop_mono_ok
    inc     r14d
.Ls8_pop_mono_ok:
    mov     r15, rax
    movsxd  rax, dword ptr [rip + s8_out + 20]
    add     rbp, rax
    inc     ebx
    jmp     .Ls8_pop_loop
.Ls8_pop_broken:
    mov     r14d, 999
.Ls8_pop_done:
    mov     rdi, r14
    xor     esi, esi
    lea     rdx, [rip + nm8_tq_stress_viol]
    call    rt_check_eq
    mov     rdi, rbp
    mov     rsi, 2080
    lea     rdx, [rip + nm8_tq_stress_sum]
    call    rt_check_eq
    mov     rdi, r12
    call    tick_queue_count
    CHK_RAX 0, nm8_tq_stress_cnt0
    mov     rdi, r12
    call    tick_queue_next_trigger
    CHK_RAX -1, nm8_tq_stress_next
    call    s8_pop_out
    CHK_RAX 0, nm8_tq_stress_pop0

# ======================= Level =============================================
    mov     edi, 987654321
    call    level_create
    mov     r13, rax
    xor     eax, eax
    test    r13, r13
    setne   al
    CHK_RAX 1, nm8_lv_create

    mov     rdi, r13
    call    level_get_seed
    CHK_RAX 987654321, nm8_lv_seed

    mov     rdi, r13
    call    level_get_game_time
    CHK_RAX 0, nm8_lv_gt0
    mov     rdi, r13
    call    level_get_day_time
    CHK_RAX 0, nm8_lv_dt0
    mov     rdi, r13
    call    level_chunk_count
    CHK_RAX 0, nm8_lv_cc0

    mov     rdi, r13
    call    level_random
    test    rax, rax
    setne   al
    movzx   eax, al
    CHK_RAX 1, nm8_lv_rand

    mov     rdi, r13
    call    level_tick_queue
    test    rax, rax
    setne   al
    movzx   eax, al
    CHK_RAX 1, nm8_lv_tq

    mov     rdi, r13
    mov     esi, 5
    mov     edx, 64
    mov     ecx, 5
    call    level_get_block
    CHK_RAX 0, nm8_lv_air

    mov     rdi, r13
    mov     esi, 5
    mov     edx, 320
    mov     ecx, 5
    call    level_get_block
    CHK_RAX -1, nm8_lv_bady320

    mov     rdi, r13
    mov     esi, 5
    mov     edx, -65
    mov     ecx, 5
    call    level_get_block
    CHK_RAX -1, nm8_lv_badym65

    xor     edi, edi
    mov     esi, 5
    mov     edx, 64
    mov     ecx, 5
    call    level_get_block
    CHK_RAX -1, nm8_lv_get_null

    # first block: (17,64,-3) -> chunk (1,-1)
    mov     rdi, r13
    mov     esi, 17
    mov     edx, 64
    mov     ecx, -3
    mov     r8d, 42
    call    level_set_block
    CHK_RAX 1, nm8_lv_set1

    mov     rdi, r13
    call    level_chunk_count
    CHK_RAX 1, nm8_lv_cc1

    mov     rdi, r13
    mov     esi, 17
    mov     edx, 64
    mov     ecx, -3
    call    level_get_block
    CHK_RAX 42, nm8_lv_get42

    mov     rdi, r13
    mov     esi, 16
    mov     edx, 64
    mov     ecx, -3
    call    level_get_block
    CHK_RAX 0, nm8_lv_nb_xm
    mov     rdi, r13
    mov     esi, 17
    mov     edx, 63
    mov     ecx, -3
    call    level_get_block
    CHK_RAX 0, nm8_lv_nb_ym
    mov     rdi, r13
    mov     esi, 17
    mov     edx, 64
    mov     ecx, -4
    call    level_get_block
    CHK_RAX 0, nm8_lv_nb_zm
    mov     rdi, r13
    mov     esi, 17
    mov     edx, 64
    mov     ecx, -2
    call    level_get_block
    CHK_RAX 0, nm8_lv_nb_zp

    mov     rdi, r13
    mov     esi, 1
    mov     edx, -1
    call    level_find_chunk_index
    CHK_RAX 0, nm8_lv_find0
    mov     rdi, r13
    xor     esi, esi
    xor     edx, edx
    call    level_find_chunk_index
    CHK_RAX -1, nm8_lv_findnone

    mov     rdi, r13
    xor     esi, esi
    call    level_chunk_entry
    mov     rbx, rax
    xor     eax, eax
    test    rbx, rbx
    setne   al
    CHK_RAX 1, nm8_lv_entry_nn
    movsxd  rdi, dword ptr [rbx + 0]
    mov     rsi, 1
    lea     rdx, [rip + nm8_lv_entry_cx]
    call    rt_check_eq
    movsxd  rdi, dword ptr [rbx + 4]
    mov     rsi, -1
    lea     rdx, [rip + nm8_lv_entry_cz]
    call    rt_check_eq
    mov     rax, qword ptr [rbx + 8]
    test    rax, rax
    setne   al
    movzx   eax, al
    CHK_RAX 1, nm8_lv_entry_grid
    mov     rdi, r13
    mov     esi, 1
    mov     edx, -1
    call    level_get_chunk
    mov     rdi, rax
    mov     rsi, qword ptr [rbx + 8]
    lea     rdx, [rip + nm8_lv_getchunk_eq]
    call    rt_check_eq
    mov     rdi, r13
    xor     esi, esi
    xor     edx, edx
    call    level_get_chunk
    CHK_RAX 0, nm8_lv_getchunk0
    mov     rdi, r13
    mov     esi, 1
    call    level_chunk_entry
    CHK_RAX 0, nm8_lv_entry1
    mov     rdi, r13
    mov     esi, -1
    call    level_chunk_entry
    CHK_RAX 0, nm8_lv_entryneg

    mov     rdi, r13
    mov     esi, 16
    mov     edx, -64
    mov     ecx, -16
    mov     r8d, 7
    call    level_set_block
    CHK_RAX 1, nm8_lv_set7
    mov     rdi, r13
    mov     esi, 16
    mov     edx, -64
    mov     ecx, -16
    call    level_get_block
    CHK_RAX 7, nm8_lv_get7
    mov     rdi, r13
    mov     esi, 17
    mov     edx, 64
    mov     ecx, -3
    call    level_get_block
    CHK_RAX 42, nm8_lv_still42
    mov     rdi, r13
    call    level_chunk_count
    CHK_RAX 1, nm8_lv_cc1b

    mov     rdi, r13
    xor     esi, esi
    mov     edx, 319
    xor     ecx, ecx
    mov     r8d, 99
    call    level_set_block
    CHK_RAX 1, nm8_lv_set99
    mov     rdi, r13
    call    level_chunk_count
    CHK_RAX 2, nm8_lv_cc2
    mov     rdi, r13
    xor     esi, esi
    mov     edx, 319
    xor     ecx, ecx
    call    level_get_block
    CHK_RAX 99, nm8_lv_get99

    mov     rdi, r13
    mov     esi, 5
    mov     edx, 320
    mov     ecx, 5
    mov     r8d, 1
    call    level_set_block
    CHK_RAX 0, nm8_lv_badset320
    mov     rdi, r13
    mov     esi, 5
    mov     edx, -65
    mov     ecx, 5
    mov     r8d, 1
    call    level_set_block
    CHK_RAX 0, nm8_lv_badsetm65
    xor     edi, edi
    mov     esi, 5
    mov     edx, 64
    mov     ecx, 5
    mov     r8d, 1
    call    level_set_block
    CHK_RAX 0, nm8_lv_badset_null
    mov     rdi, r13
    call    level_chunk_count
    CHK_RAX 2, nm8_lv_cc2b

    # create chunk (-2,3) explicitly, then set block at (-25,0,55)
    mov     rdi, r13
    mov     esi, -2
    mov     edx, 3
    call    level_get_or_create_chunk
    mov     r14, rax
    xor     eax, eax
    test    r14, r14
    setne   al
    CHK_RAX 1, nm8_lv_goc1
    mov     rdi, r13
    call    level_chunk_count
    CHK_RAX 3, nm8_lv_cc3
    mov     rdi, r13
    mov     esi, -2
    mov     edx, 3
    call    level_get_or_create_chunk
    mov     rdi, rax
    mov     rsi, r14
    lea     rdx, [rip + nm8_lv_goc_same]
    call    rt_check_eq
    mov     rdi, r13
    call    level_chunk_count
    CHK_RAX 3, nm8_lv_cc3b

    mov     rdi, r13
    mov     esi, -25
    xor     edx, edx
    mov     ecx, 55
    call    level_get_block
    CHK_RAX 0, nm8_lv_getnegair
    mov     rdi, r13
    mov     esi, -25
    xor     edx, edx
    mov     ecx, 55
    mov     r8d, 123
    call    level_set_block
    CHK_RAX 1, nm8_lv_set123
    mov     rdi, r13
    mov     esi, -25
    xor     edx, edx
    mov     ecx, 55
    call    level_get_block
    CHK_RAX 123, nm8_lv_get123

    # unload chunk (1,-1)
    mov     rdi, r13
    mov     esi, 1
    mov     edx, -1
    call    level_unload_chunk
    CHK_RAX 1, nm8_lv_unload1
    mov     rdi, r13
    call    level_chunk_count
    CHK_RAX 2, nm8_lv_cc2c
    mov     rdi, r13
    mov     esi, 1
    mov     edx, -1
    call    level_get_chunk
    CHK_RAX 0, nm8_lv_unloaded_nul
    mov     rdi, r13
    mov     esi, 17
    mov     edx, 64
    mov     ecx, -3
    call    level_get_block
    CHK_RAX 0, nm8_lv_unloaded_air
    mov     rdi, r13
    mov     esi, 16
    mov     edx, -64
    mov     ecx, -16
    call    level_get_block
    CHK_RAX 0, nm8_lv_unloaded2
    mov     rdi, r13
    mov     esi, 1
    mov     edx, -1
    call    level_unload_chunk
    CHK_RAX 0, nm8_lv_unload1b
    mov     rdi, r13
    xor     esi, esi
    mov     edx, 319
    xor     ecx, ecx
    call    level_get_block
    CHK_RAX 99, nm8_lv_get99b
    mov     rdi, r13
    mov     esi, -25
    xor     edx, edx
    mov     ecx, 55
    call    level_get_block
    CHK_RAX 123, nm8_lv_get123b

    # unload (0,0) -> last entry (-2,3) should be swapped into slot 0
    mov     rdi, r13
    xor     esi, esi
    xor     edx, edx
    call    level_unload_chunk
    CHK_RAX 1, nm8_lv_unload00
    mov     rdi, r13
    call    level_chunk_count
    CHK_RAX 1, nm8_lv_cc1c
    mov     rdi, r13
    mov     esi, -2
    mov     edx, 3
    call    level_get_chunk
    mov     rdi, rax
    mov     rsi, r14
    lea     rdx, [rip + nm8_lv_swap_grid]
    call    rt_check_eq
    mov     rdi, r13
    mov     esi, -25
    xor     edx, edx
    mov     ecx, 55
    call    level_get_block
    CHK_RAX 123, nm8_lv_get123c
    mov     rdi, r13
    xor     esi, esi
    mov     edx, 319
    xor     ecx, ecx
    call    level_get_block
    CHK_RAX 0, nm8_lv_get99gone

    mov     rdi, r13
    xor     esi, esi
    xor     edx, edx
    call    level_get_or_create_chunk
    test    rax, rax
    setne   al
    movzx   eax, al
    CHK_RAX 1, nm8_lv_goc00
    mov     rdi, r13
    call    level_chunk_count
    CHK_RAX 2, nm8_lv_cc2d
    mov     rdi, r13
    xor     esi, esi
    mov     edx, 319
    xor     ecx, ecx
    call    level_get_block
    CHK_RAX 0, nm8_lv_recreated_air
    mov     rdi, r13
    mov     esi, -2
    mov     edx, 3
    call    level_unload_chunk
    CHK_RAX 1, nm8_lv_unloadneg
    mov     rdi, r13
    call    level_chunk_count
    CHK_RAX 1, nm8_lv_cc1d
    mov     rdi, r13
    mov     esi, -2
    mov     edx, 3
    call    level_get_chunk
    CHK_RAX 0, nm8_lv_neg_gone

    # clock
    mov     rdi, r13
    mov     esi, 20
    call    level_tick
    CHK_RAX 1, nm8_lv_tick20
    mov     rdi, r13
    call    level_get_game_time
    CHK_RAX 20, nm8_lv_gt20
    mov     rdi, r13
    call    level_get_day_time
    CHK_RAX 20, nm8_lv_dt20
    mov     rdi, r13
    mov     esi, 5
    call    level_tick
    CHK_RAX 1, nm8_lv_tick5
    mov     rdi, r13
    call    level_get_game_time
    CHK_RAX 25, nm8_lv_gt25
    mov     rdi, r13
    call    level_get_day_time
    CHK_RAX 25, nm8_lv_dt25
    mov     rdi, r13
    mov     esi, -1
    call    level_tick
    CHK_RAX 0, nm8_lv_tickneg
    mov     rdi, r13
    call    level_get_game_time
    CHK_RAX 25, nm8_lv_gt25b
    mov     rdi, r13
    call    level_get_day_time
    CHK_RAX 25, nm8_lv_dt25b

    # deterministic random: level's LegacyRandomSource(seed) must match fresh one
    mov     edi, 987654321
    call    legacy_random_create
    mov     r15, rax
    mov     rdi, r15
    call    legacy_random_next_int
    mov     ebx, eax
    mov     rdi, r13
    call    level_next_random_int
    movsxd  rdi, eax
    movsxd  rsi, ebx
    lea     rdx, [rip + nm8_lv_rng0]
    call    rt_check_eq
    mov     rdi, r15
    call    legacy_random_next_int
    mov     ebx, eax
    mov     rdi, r13
    call    level_next_random_int
    movsxd  rdi, eax
    movsxd  rsi, ebx
    lea     rdx, [rip + nm8_lv_rng1]
    call    rt_check_eq
    mov     rdi, r15
    call    legacy_random_next_int
    mov     ebx, eax
    mov     rdi, r13
    call    level_next_random_int
    movsxd  rdi, eax
    movsxd  rsi, ebx
    lea     rdx, [rip + nm8_lv_rng2]
    call    rt_check_eq

    # level-integrated tick queue
    mov     rdi, r13
    xor     esi, esi
    call    level_set_game_time
    mov     rdi, r13
    call    level_get_game_time
    CHK_RAX 0, nm8_lv_sched_time
    mov     rdi, r13
    xor     esi, esi
    call    level_set_day_time
    mov     rdi, r13
    call    level_get_day_time
    CHK_RAX 0, nm8_lv_sched_day

    mov     rdi, r13
    xor     esi, esi
    call    level_schedule_tick
    CHK_RAX 0, nm8_lv_sched_null_s
    xor     edi, edi
    lea     rsi, [rip + s8_spec]
    call    level_schedule_tick
    CHK_RAX 0, nm8_lv_sched_null_l

    mov     edi, 5
    mov     esi, 1
    mov     edx, 2
    mov     ecx, 3
    mov     r8d, 500
    xor     r9d, r9d
    call    s8_lsched6
    CHK_RAX 1, nm8_lv_ls1
    mov     edi, 12
    mov     esi, 1
    mov     edx, 2
    mov     ecx, 3
    mov     r8d, 600
    xor     r9d, r9d
    call    s8_lsched6
    CHK_RAX 1, nm8_lv_ls2
    mov     edi, 5
    mov     esi, 4
    mov     edx, 5
    mov     ecx, 6
    mov     r8d, 700
    xor     r9d, r9d
    call    s8_lsched6
    CHK_RAX 1, nm8_lv_ls3
    mov     edi, 20
    mov     esi, 7
    mov     edx, 8
    mov     ecx, 9
    mov     r8d, 800
    xor     r9d, r9d
    call    s8_lsched6
    CHK_RAX 1, nm8_lv_ls4

    mov     rdi, r13
    call    level_next_tick_trigger
    CHK_RAX 5, nm8_lv_lnext5

    mov     rdi, r13
    mov     esi, 5
    call    level_tick
    CHK_RAX 1, nm8_lv_lt5
    mov     rdi, r13
    call    level_get_game_time
    CHK_RAX 5, nm8_lv_lgt5

    mov     rdi, r13
    lea     rsi, [rip + s8_drain]
    mov     edx, 8
    call    level_drain_due_ticks
    CHK_RAX 2, nm8_lv_ld5
    movsxd  rdi, dword ptr [rip + s8_drain + 20]
    mov     rsi, 500
    lea     rdx, [rip + nm8_lv_ld5_s0]
    call    rt_check_eq
    movsxd  rdi, dword ptr [rip + s8_drain + 60]
    mov     rsi, 700
    lea     rdx, [rip + nm8_lv_ld5_s1]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + s8_drain + 0]
    mov     rsi, 5
    lea     rdx, [rip + nm8_lv_ld5_t0]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + s8_drain + 40]
    mov     rsi, 5
    lea     rdx, [rip + nm8_lv_ld5_t1]
    call    rt_check_eq
    mov     rdi, r13
    call    level_next_tick_trigger
    CHK_RAX 12, nm8_lv_lnext12
    mov     rdi, r13
    lea     rsi, [rip + s8_drain]
    mov     edx, 8
    call    level_drain_due_ticks
    CHK_RAX 0, nm8_lv_ld5b

    mov     rdi, r13
    xor     esi, esi
    call    level_tick
    CHK_RAX 1, nm8_lv_lt0
    mov     rdi, r13
    mov     esi, 7
    call    level_tick
    CHK_RAX 1, nm8_lv_lt7
    mov     rdi, r13
    call    level_get_game_time
    CHK_RAX 12, nm8_lv_lgt12
    mov     rdi, r13
    lea     rsi, [rip + s8_drain]
    mov     edx, 8
    call    level_drain_due_ticks
    CHK_RAX 1, nm8_lv_ld12
    movsxd  rdi, dword ptr [rip + s8_drain + 20]
    mov     rsi, 600
    lea     rdx, [rip + nm8_lv_ld12_s0]
    call    rt_check_eq
    mov     rdi, r13
    call    level_next_tick_trigger
    CHK_RAX 20, nm8_lv_lnext20

    mov     rdi, r13
    mov     esi, 8
    call    level_tick
    CHK_RAX 1, nm8_lv_lt8
    mov     rdi, r13
    call    level_get_game_time
    CHK_RAX 20, nm8_lv_lgt20
    mov     rdi, r13
    lea     rsi, [rip + s8_drain]
    mov     edx, 1
    call    level_drain_due_ticks
    CHK_RAX 1, nm8_lv_ld20max1
    movsxd  rdi, dword ptr [rip + s8_drain + 20]
    mov     rsi, 800
    lea     rdx, [rip + nm8_lv_ld20_s0]
    call    rt_check_eq
    mov     rdi, r13
    lea     rsi, [rip + s8_drain]
    mov     edx, 8
    call    level_drain_due_ticks
    CHK_RAX 0, nm8_lv_ld_final0
    mov     rdi, r13
    call    level_next_tick_trigger
    CHK_RAX -1, nm8_lv_lnext_none
    mov     rdi, r13
    lea     rsi, [rip + s8_drain]
    xor     edx, edx
    call    level_drain_due_ticks
    CHK_RAX -1, nm8_lv_ld_badmax
    xor     edi, edi
    lea     rsi, [rip + s8_drain]
    mov     edx, 8
    call    level_drain_due_ticks
    CHK_RAX -1, nm8_lv_ld_badlv

# ======================= Light ============================================
    call    chunk_light_create
    mov     r14, rax
    xor     eax, eax
    test    r14, r14
    setne   al
    CHK_RAX 1, nm8_cl_create

    mov     rdi, r14
    call    chunk_light_layer_count
    CHK_RAX 0, nm8_cl_lc0
    mov     rdi, r14
    xor     esi, esi
    xor     edx, edx
    call    chunk_light_get_block
    CHK_RAX 0, nm8_cl_get0
    mov     rdi, r14
    xor     esi, esi
    call    chunk_light_has_block_layer
    CHK_RAX 0, nm8_cl_hb0
    mov     rdi, r14
    xor     esi, esi
    call    chunk_light_block_layer
    CHK_RAX 0, nm8_cl_bl0

    mov     rdi, r14
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 7
    call    chunk_light_set_block
    CHK_RAX 1, nm8_cl_set01
    mov     rdi, r14
    xor     esi, esi
    call    chunk_light_has_block_layer
    CHK_RAX 1, nm8_cl_hb1
    mov     rdi, r14
    call    chunk_light_layer_count
    CHK_RAX 1, nm8_cl_lc1
    mov     rdi, r14
    xor     esi, esi
    xor     edx, edx
    call    chunk_light_get_block
    CHK_RAX 7, nm8_cl_get7
    mov     rdi, r14
    xor     esi, esi
    mov     edx, 1
    call    chunk_light_get_block
    CHK_RAX 0, nm8_cl_get1_0
    mov     rdi, r14
    xor     esi, esi
    call    chunk_light_block_layer
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   eax, al
    CHK_RAX 1, nm8_cl_bl1
    mov     rdi, r14
    xor     esi, esi
    call    chunk_light_sky_layer
    CHK_RAX 0, nm8_cl_sl0

    mov     rdi, r14
    xor     esi, esi
    mov     edx, 4095
    mov     ecx, 15
    call    chunk_light_set_block
    CHK_RAX 1, nm8_cl_set4095
    mov     rdi, r14
    xor     esi, esi
    mov     edx, 4095
    call    chunk_light_get_block
    CHK_RAX 15, nm8_cl_get4095
    mov     rdi, r14
    xor     esi, esi
    xor     edx, edx
    call    chunk_light_get_block
    CHK_RAX 7, nm8_cl_get7b
    mov     rdi, r14
    call    chunk_light_layer_count
    CHK_RAX 1, nm8_cl_lc1b
    mov     rdi, r14
    xor     esi, esi
    call    chunk_light_block_layer
    mov     rdi, rax
    mov     rsi, rbx
    lea     rdx, [rip + nm8_cl_bl_same]
    call    rt_check_eq

    mov     rdi, r14
    xor     esi, esi
    mov     edx, 4096
    call    chunk_light_get_block
    CHK_RAX -1, nm8_cl_oob_get
    mov     rdi, r14
    xor     esi, esi
    mov     edx, 4096
    mov     ecx, 3
    call    chunk_light_set_block
    CHK_RAX 0, nm8_cl_oob_set
    mov     rdi, r14
    mov     esi, 24
    xor     edx, edx
    call    chunk_light_get_block
    CHK_RAX -1, nm8_cl_sec24_get
    mov     rdi, r14
    mov     esi, 24
    xor     edx, edx
    mov     ecx, 3
    call    chunk_light_set_block
    CHK_RAX 0, nm8_cl_sec24_set

    mov     rdi, r14
    mov     esi, 23
    xor     edx, edx
    mov     ecx, 3
    call    chunk_light_set_block
    CHK_RAX 1, nm8_cl_sec23_set
    mov     rdi, r14
    call    chunk_light_layer_count
    CHK_RAX 2, nm8_cl_lc2
    mov     rdi, r14
    mov     esi, 23
    xor     edx, edx
    call    chunk_light_get_block
    CHK_RAX 3, nm8_cl_sec23_get
    mov     rdi, r14
    mov     esi, 22
    xor     edx, edx
    call    chunk_light_get_block
    CHK_RAX 0, nm8_cl_sec22_get

    mov     rdi, r14
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 15
    call    chunk_light_set_sky
    CHK_RAX 1, nm8_cl_sky0_set
    mov     rdi, r14
    call    chunk_light_layer_count
    CHK_RAX 3, nm8_cl_lc3
    mov     rdi, r14
    xor     esi, esi
    xor     edx, edx
    call    chunk_light_get_sky
    CHK_RAX 15, nm8_cl_sky0_get
    mov     rdi, r14
    xor     esi, esi
    xor     edx, edx
    call    chunk_light_get_block
    CHK_RAX 7, nm8_cl_get7c
    mov     rdi, r14
    mov     esi, 23
    mov     edx, 4095
    mov     ecx, 11
    call    chunk_light_set_sky
    CHK_RAX 1, nm8_cl_sky23_set
    mov     rdi, r14
    call    chunk_light_layer_count
    CHK_RAX 4, nm8_cl_lc4
    mov     rdi, r14
    mov     esi, 23
    mov     edx, 4095
    call    chunk_light_get_sky
    CHK_RAX 11, nm8_cl_sky23_get
    mov     rdi, r14
    mov     esi, 23
    call    chunk_light_sky_layer
    test    rax, rax
    setne   al
    movzx   eax, al
    CHK_RAX 1, nm8_cl_sl23

    # cl2: XYZ coordinate mapping
    call    chunk_light_create
    mov     r15, rax
    xor     eax, eax
    test    r15, r15
    setne   al
    CHK_RAX 1, nm8_cl2_create
    mov     rdi, r15
    call    chunk_light_layer_count
    CHK_RAX 0, nm8_cl2_lc0

    mov     rdi, r15
    mov     esi, 3
    mov     edx, 64
    mov     ecx, 5
    mov     r8d, 9
    call    chunk_light_set_block_xyz
    CHK_RAX 1, nm8_cl2_s1
    mov     rdi, r15
    mov     esi, 3
    mov     edx, 64
    mov     ecx, 5
    call    chunk_light_get_block_xyz
    CHK_RAX 9, nm8_cl2_g1
    mov     rdi, r15
    mov     esi, 8
    mov     edx, 83
    call    chunk_light_get_block
    CHK_RAX 9, nm8_cl2_g1lay
    mov     rdi, r15
    mov     esi, 3
    mov     edx, 63
    mov     ecx, 5
    call    chunk_light_get_block_xyz
    CHK_RAX 0, nm8_cl2_g1n

    mov     rdi, r15
    mov     esi, 15
    mov     edx, 80
    mov     ecx, 15
    mov     r8d, 14
    call    chunk_light_set_block_xyz
    CHK_RAX 1, nm8_cl2_s2
    mov     rdi, r15
    mov     esi, 15
    mov     edx, 80
    mov     ecx, 15
    call    chunk_light_get_block_xyz
    CHK_RAX 14, nm8_cl2_g2
    mov     rdi, r15
    mov     esi, 9
    mov     edx, 255
    call    chunk_light_get_block
    CHK_RAX 14, nm8_cl2_g2lay

    mov     rdi, r15
    mov     esi, 1
    mov     edx, 68
    mov     ecx, 2
    mov     r8d, 5
    call    chunk_light_set_block_xyz
    CHK_RAX 1, nm8_cl2_s3
    mov     rdi, r15
    mov     esi, 1
    mov     edx, 68
    mov     ecx, 2
    call    chunk_light_get_block_xyz
    CHK_RAX 5, nm8_cl2_g3
    mov     rdi, r15
    mov     esi, 8
    mov     edx, 1057
    call    chunk_light_get_block
    CHK_RAX 5, nm8_cl2_g3lay

    mov     rdi, r15
    xor     esi, esi
    mov     edx, -64
    xor     ecx, ecx
    mov     r8d, 6
    call    chunk_light_set_block_xyz
    CHK_RAX 1, nm8_cl2_s4
    mov     rdi, r15
    xor     esi, esi
    mov     edx, -64
    xor     ecx, ecx
    call    chunk_light_get_block_xyz
    CHK_RAX 6, nm8_cl2_g4
    mov     rdi, r15
    xor     esi, esi
    xor     edx, edx
    call    chunk_light_get_block
    CHK_RAX 6, nm8_cl2_g4lay

    mov     rdi, r15
    xor     esi, esi
    mov     edx, 319
    xor     ecx, ecx
    mov     r8d, 8
    call    chunk_light_set_block_xyz
    CHK_RAX 1, nm8_cl2_s5
    mov     rdi, r15
    xor     esi, esi
    mov     edx, 319
    xor     ecx, ecx
    call    chunk_light_get_block_xyz
    CHK_RAX 8, nm8_cl2_g5
    mov     rdi, r15
    mov     esi, 23
    mov     edx, 3840
    call    chunk_light_get_block
    CHK_RAX 8, nm8_cl2_g5lay

    mov     rdi, r15
    call    chunk_light_layer_count
    CHK_RAX 4, nm8_cl2_lc4
    mov     rdi, r15
    mov     esi, 8
    call    chunk_light_has_block_layer
    CHK_RAX 1, nm8_cl2_hb8
    mov     rdi, r15
    mov     esi, 7
    call    chunk_light_has_block_layer
    CHK_RAX 0, nm8_cl2_hb7

    # invalid coords
    mov     rdi, r15
    mov     esi, 16
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 1
    call    chunk_light_set_block_xyz
    CHK_RAX 0, nm8_cl2_badx_s
    mov     rdi, r15
    mov     esi, 16
    xor     edx, edx
    xor     ecx, ecx
    call    chunk_light_get_block_xyz
    CHK_RAX -1, nm8_cl2_badx_g
    mov     rdi, r15
    xor     esi, esi
    xor     edx, edx
    mov     ecx, -1
    mov     r8d, 1
    call    chunk_light_set_block_xyz
    CHK_RAX 0, nm8_cl2_badz_s
    mov     rdi, r15
    xor     esi, esi
    xor     edx, edx
    mov     ecx, -1
    call    chunk_light_get_block_xyz
    CHK_RAX -1, nm8_cl2_badz_g
    mov     rdi, r15
    xor     esi, esi
    mov     edx, 320
    xor     ecx, ecx
    mov     r8d, 1
    call    chunk_light_set_block_xyz
    CHK_RAX 0, nm8_cl2_bady_s
    mov     rdi, r15
    xor     esi, esi
    mov     edx, 320
    xor     ecx, ecx
    call    chunk_light_get_block_xyz
    CHK_RAX -1, nm8_cl2_bady_g
    mov     rdi, r15
    xor     esi, esi
    mov     edx, -65
    xor     ecx, ecx
    mov     r8d, 1
    call    chunk_light_set_block_xyz
    CHK_RAX 0, nm8_cl2_badym_s
    mov     rdi, r15
    xor     esi, esi
    mov     edx, -65
    xor     ecx, ecx
    call    chunk_light_get_block_xyz
    CHK_RAX -1, nm8_cl2_badym_g

    # sky light xyz
    mov     rdi, r15
    mov     esi, 1
    mov     edx, 2
    mov     ecx, 3
    mov     r8d, 12
    call    chunk_light_set_sky_xyz
    CHK_RAX 1, nm8_cl2_sky_s
    mov     rdi, r15
    mov     esi, 1
    mov     edx, 2
    mov     ecx, 3
    call    chunk_light_get_sky_xyz
    CHK_RAX 12, nm8_cl2_sky_g
    mov     rdi, r15
    mov     esi, 4
    mov     edx, 561
    call    chunk_light_get_sky
    CHK_RAX 12, nm8_cl2_sky_l
    mov     rdi, r15
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    call    chunk_light_get_sky_xyz
    CHK_RAX 0, nm8_cl2_sky_def
    mov     rdi, r15
    call    chunk_light_layer_count
    CHK_RAX 5, nm8_cl2_lc5
    mov     rdi, r15
    mov     esi, 4
    call    chunk_light_has_sky_layer
    CHK_RAX 1, nm8_cl2_hs4
    mov     rdi, r15
    mov     esi, 16
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 1
    call    chunk_light_set_sky_xyz
    CHK_RAX 0, nm8_cl2_sky_badx_s
    mov     rdi, r15
    mov     esi, 16
    xor     edx, edx
    xor     ecx, ecx
    call    chunk_light_get_sky_xyz
    CHK_RAX -1, nm8_cl2_sky_badx_g
    mov     rdi, r15
    xor     esi, esi
    mov     edx, 320
    xor     ecx, ecx
    mov     r8d, 1
    call    chunk_light_set_sky_xyz
    CHK_RAX 0, nm8_cl2_sky_bady_s
    mov     rdi, r15
    xor     esi, esi
    mov     edx, 320
    xor     ecx, ecx
    call    chunk_light_get_sky_xyz
    CHK_RAX -1, nm8_cl2_sky_bady_g

    # cl3: fill_section / zero-fill
    call    chunk_light_create
    mov     rbx, rax
    xor     eax, eax
    test    rbx, rbx
    setne   al
    CHK_RAX 1, nm8_cl3_create
    mov     rdi, rbx
    mov     esi, 8
    mov     edx, 13
    mov     ecx, 15
    call    chunk_light_fill_section
    CHK_RAX 1, nm8_cl3_fill
    mov     rdi, rbx
    call    chunk_light_layer_count
    CHK_RAX 2, nm8_cl3_lc2
    mov     rdi, rbx
    mov     esi, 8
    call    chunk_light_has_block_layer
    CHK_RAX 1, nm8_cl3_hb8
    mov     rdi, rbx
    mov     esi, 8
    call    chunk_light_has_sky_layer
    CHK_RAX 1, nm8_cl3_hs8
    mov     rdi, rbx
    mov     esi, 8
    xor     edx, edx
    call    chunk_light_get_block
    CHK_RAX 13, nm8_cl3_gb0
    mov     rdi, rbx
    mov     esi, 8
    mov     edx, 4095
    call    chunk_light_get_block
    CHK_RAX 13, nm8_cl3_gb4095
    mov     rdi, rbx
    mov     esi, 8
    mov     edx, 777
    call    chunk_light_get_sky
    CHK_RAX 15, nm8_cl3_gs777
    mov     rdi, rbx
    mov     esi, 7
    xor     edx, edx
    call    chunk_light_get_block
    CHK_RAX 0, nm8_cl3_gb7
    mov     rdi, rbx
    mov     esi, 7
    xor     edx, edx
    call    chunk_light_get_sky
    CHK_RAX 0, nm8_cl3_gs7
    mov     rdi, rbx
    mov     esi, 8
    mov     edx, 5
    mov     ecx, 2
    call    chunk_light_set_block
    CHK_RAX 1, nm8_cl3_set
    mov     rdi, rbx
    mov     esi, 8
    mov     edx, 5
    call    chunk_light_get_block
    CHK_RAX 2, nm8_cl3_gb5
    mov     rdi, rbx
    mov     esi, 8
    mov     edx, 6
    call    chunk_light_get_block
    CHK_RAX 13, nm8_cl3_gb6

    mov     rdi, rbx
    mov     esi, 8
    xor     edx, edx
    mov     ecx, 6
    call    chunk_light_fill_section
    CHK_RAX 1, nm8_cl3_refill
    mov     rdi, rbx
    mov     esi, 8
    call    chunk_light_has_block_layer
    CHK_RAX 0, nm8_cl3_hb8b
    mov     rdi, rbx
    mov     esi, 8
    call    chunk_light_has_sky_layer
    CHK_RAX 1, nm8_cl3_hs8b
    mov     rdi, rbx
    call    chunk_light_layer_count
    CHK_RAX 1, nm8_cl3_lc1
    mov     rdi, rbx
    mov     esi, 8
    mov     edx, 5
    call    chunk_light_get_block
    CHK_RAX 0, nm8_cl3_gb5b
    mov     rdi, rbx
    mov     esi, 8
    xor     edx, edx
    call    chunk_light_get_sky
    CHK_RAX 6, nm8_cl3_gs0
    mov     rdi, rbx
    mov     esi, 8
    mov     edx, 4095
    call    chunk_light_get_sky
    CHK_RAX 6, nm8_cl3_gs4095
    mov     rdi, rbx
    mov     esi, 24
    mov     edx, 1
    mov     ecx, 1
    call    chunk_light_fill_section
    CHK_RAX 0, nm8_cl3_fillbad

    # cl4: clear_section
    call    chunk_light_create
    mov     rbp, rax
    xor     eax, eax
    test    rbp, rbp
    setne   al
    CHK_RAX 1, nm8_cl4_create
    mov     rdi, rbp
    mov     esi, 4
    mov     edx, 15
    mov     ecx, 15
    call    chunk_light_fill_section
    CHK_RAX 1, nm8_cl4_fill
    mov     rdi, rbp
    call    chunk_light_layer_count
    CHK_RAX 2, nm8_cl4_lc2
    mov     rdi, rbp
    mov     esi, 4
    call    chunk_light_clear_section
    CHK_RAX 1, nm8_cl4_clear
    mov     rdi, rbp
    call    chunk_light_layer_count
    CHK_RAX 0, nm8_cl4_lc0
    mov     rdi, rbp
    mov     esi, 4
    xor     edx, edx
    call    chunk_light_get_block
    CHK_RAX 0, nm8_cl4_gb
    mov     rdi, rbp
    mov     esi, 4
    xor     edx, edx
    call    chunk_light_get_sky
    CHK_RAX 0, nm8_cl4_gs
    mov     rdi, rbp
    mov     esi, 4
    call    chunk_light_has_block_layer
    CHK_RAX 0, nm8_cl4_hb
    mov     rdi, rbp
    mov     esi, 4
    call    chunk_light_has_sky_layer
    CHK_RAX 0, nm8_cl4_hs
    mov     rdi, rbp
    mov     esi, 30
    call    chunk_light_clear_section
    CHK_RAX 0, nm8_cl4_clearbad

    # NULL handling
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    call    chunk_light_get_block
    CHK_RAX -1, nm8_cl_null_gb
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 1
    call    chunk_light_set_block
    CHK_RAX 0, nm8_cl_null_sb
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    call    chunk_light_get_sky
    CHK_RAX -1, nm8_cl_null_gs
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 1
    call    chunk_light_set_sky
    CHK_RAX 0, nm8_cl_null_ss
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    call    chunk_light_get_block_xyz
    CHK_RAX -1, nm8_cl_null_gbx
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 1
    call    chunk_light_set_block_xyz
    CHK_RAX 0, nm8_cl_null_sbx
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    call    chunk_light_get_sky_xyz
    CHK_RAX -1, nm8_cl_null_gsx
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 1
    call    chunk_light_set_sky_xyz
    CHK_RAX 0, nm8_cl_null_ssx
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    call    chunk_light_fill_section
    CHK_RAX 0, nm8_cl_null_fill
    xor     edi, edi
    xor     esi, esi
    call    chunk_light_clear_section
    CHK_RAX 0, nm8_cl_null_clear
    xor     edi, edi
    call    chunk_light_layer_count
    CHK_RAX 0, nm8_cl_null_lc
    xor     edi, edi
    xor     esi, esi
    call    chunk_light_block_layer
    CHK_RAX 0, nm8_cl_null_bl
    xor     edi, edi
    xor     esi, esi
    call    chunk_light_sky_layer
    CHK_RAX 0, nm8_cl_null_sl
    xor     edi, edi
    xor     esi, esi
    call    chunk_light_has_block_layer
    CHK_RAX 0, nm8_cl_null_hb
    xor     edi, edi
    xor     esi, esi
    call    chunk_light_has_sky_layer
    CHK_RAX 0, nm8_cl_null_hs

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
