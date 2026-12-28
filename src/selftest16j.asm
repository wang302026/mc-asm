.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 16 batch J selftests: totem, xp_orb, villager_xp, raid
# ---------------------------------------------------------------------------

.section .bss
.align 16
s16j_buf:  .skip 64
s16j_buf2: .skip 64

.section .rodata
# totem
n_tt_cre: .asciz "totem.create.nonnull"
n_tt_u0:  .asciz "totem.create.used0"
n_tt_rf0: .asciz "totem.refill.unused0"
n_tt_use: .asciz "totem.use.1"
n_tt_u1:  .asciz "totem.use.used1"
n_tt_use2:.asciz "totem.use.again0"
n_tt_rf1: .asciz "totem.refill.1"
n_tt_u0b: .asciz "totem.refill.used0"
n_tt_gn:  .asciz "totem.is_used.null0"
n_tt_un:  .asciz "totem.use.null0"
n_tt_rn:  .asciz "totem.refill.null0"
n_tt_cpn: .asciz "totem.copy.null0"
n_tt_cp:  .asciz "totem.copy.1"
n_tt_eq:  .asciz "totem.copy.equals1"
n_tt_eq0: .asciz "totem.mutated.equals0"
n_tt_cp2: .asciz "totem.copy.restore1"
n_tt_sern:.asciz "totem.ser.null0"
n_tt_serc:.asciz "totem.ser.cap15_0"
n_tt_ser: .asciz "totem.ser.len16"
n_tt_serm:.asciz "totem.ser.magic"
n_tt_seru:.asciz "totem.ser.used1"
n_tt_serr:.asciz "totem.ser.reserved0"
n_tt_serb:.asciz "totem.ser.used2_0"
n_tt_den: .asciz "totem.deser.len15_0"
n_tt_dem: .asciz "totem.deser.bad_magic0"
n_tt_de:  .asciz "totem.deser.ok"
n_tt_deeq:.asciz "totem.deser.equals1"
n_tt_deb: .asciz "totem.deser.used2_0"
n_tt_clr: .asciz "totem.clear.resets"

# xp_orb
n_xo_cre: .asciz "xp_orb.create.nonnull"
n_xo_cr0: .asciz "xp_orb.create.0_null"
n_xo_crm: .asciz "xp_orb.create.32768_null"
n_xo_v:   .asciz "xp_orb.create.value123"
n_xo_a:   .asciz "xp_orb.create.age0"
n_xo_tk:  .asciz "xp_orb.tick.age1"
n_xo_ex0: .asciz "xp_orb.expired.age1_0"
n_xo_add: .asciz "xp_orb.add.1000_1123"
n_xo_gn:  .asciz "xp_orb.gets.null_m1"
n_xo_tn:  .asciz "xp_orb.tick.null_m1"
n_xo_en:  .asciz "xp_orb.expired.null0"
n_xo_an:  .asciz "xp_orb.add.null0"
n_xo_mn:  .asciz "xp_orb.merge.null0"
n_xo_mg:  .asciz "xp_orb.merge.50_1173"
n_xo_add0:.asciz "xp_orb.add.0_keep"
n_xo_addn:.asciz "xp_orb.add.neg_0"
n_xo_cl1: .asciz "xp_orb.add.clamp_to_32700"
n_xo_cl2: .asciz "xp_orb.merge.clamp_to_32750"
n_xo_cl3: .asciz "xp_orb.merge.clamp_to_32767"
n_xo_t6000:.asciz "xp_orb.tick.age6000"
n_xo_ex1: .asciz "xp_orb.expired.age6000_1"
n_xo_tcap:.asciz "xp_orb.tick.cap6000"
n_xo_cpn: .asciz "xp_orb.copy.null0"
n_xo_cp:  .asciz "xp_orb.copy.1"
n_xo_eq:  .asciz "xp_orb.copy.equals1"
n_xo_eq0: .asciz "xp_orb.mutated.equals0"
n_xo_cp2: .asciz "xp_orb.copy.restore1"
n_xo_sern:.asciz "xp_orb.ser.null0"
n_xo_serc:.asciz "xp_orb.ser.cap15_0"
n_xo_ser: .asciz "xp_orb.ser.len16"
n_xo_serm:.asciz "xp_orb.ser.magic"
n_xo_serv:.asciz "xp_orb.ser.value1173"
n_xo_sera:.asciz "xp_orb.ser.age1"
n_xo_serr:.asciz "xp_orb.ser.reserved0"
n_xo_serb1:.asciz "xp_orb.ser.value0_0"
n_xo_serb2:.asciz "xp_orb.ser.value32768_0"
n_xo_serb3:.asciz "xp_orb.ser.age6001_0"
n_xo_den: .asciz "xp_orb.deser.len15_0"
n_xo_dem: .asciz "xp_orb.deser.bad_magic0"
n_xo_de:  .asciz "xp_orb.deser.ok"
n_xo_deeq:.asciz "xp_orb.deser.equals1"
n_xo_deb1:.asciz "xp_orb.deser.value0_0"
n_xo_deb2:.asciz "xp_orb.deser.value32768_0"
n_xo_deb3:.asciz "xp_orb.deser.age6001_0"
n_xo_clr: .asciz "xp_orb.clear.resets"

# villager_xp
n_vx_cre: .asciz "villager_xp.create.nonnull"
n_vx_l1:  .asciz "villager_xp.create.level1"
n_vx_x0:  .asciz "villager_xp.create.total0"
n_vx_n10: .asciz "villager_xp.create.next10"
n_vx_a0:  .asciz "villager_xp.add.0_level1"
n_vx_a9:  .asciz "villager_xp.add.9_level1"
n_vx_n1:  .asciz "villager_xp.total9.next1"
n_vx_a1:  .asciz "villager_xp.add.1_level2"
n_vx_x10: .asciz "villager_xp.level2.total10"
n_vx_n60: .asciz "villager_xp.level2.next60"
n_vx_a60: .asciz "villager_xp.add.60_level3"
n_vx_n80: .asciz "villager_xp.level3.next80"
n_vx_a80: .asciz "villager_xp.add.80_level4"
n_vx_n100:.asciz "villager_xp.level4.next100"
n_vx_a100:.asciz "villager_xp.add.100_level5"
n_vx_x250:.asciz "villager_xp.level5.total250"
n_vx_n0:  .asciz "villager_xp.level5.next0"
n_vx_a1000:.asciz "villager_xp.add.1000_level5"
n_vx_x1250:.asciz "villager_xp.level5.total1250"
n_vx_ab:  .asciz "villager_xp.add.1001_m1"
n_vx_gl:  .asciz "villager_xp.gets.null_m1"
n_vx_gn2: .asciz "villager_xp.gets.null_m1_b"
n_vx_an:  .asciz "villager_xp.add.null_m1"
n_vx_nn:  .asciz "villager_xp.next.null_m1"
n_vx_rn:  .asciz "villager_xp.reset.null0"
n_vx_rst: .asciz "villager_xp.reset.1"
n_vx_rl1: .asciz "villager_xp.reset.level1"
n_vx_rx0: .asciz "villager_xp.reset.total0"
n_vx_a75: .asciz "villager_xp.add.75_level3"
n_vx_cpn: .asciz "villager_xp.copy.null0"
n_vx_cp:  .asciz "villager_xp.copy.1"
n_vx_eq:  .asciz "villager_xp.copy.equals1"
n_vx_eq0: .asciz "villager_xp.mutated.equals0"
n_vx_cp2: .asciz "villager_xp.copy.restore1"
n_vx_sern:.asciz "villager_xp.ser.null0"
n_vx_serc:.asciz "villager_xp.ser.cap15_0"
n_vx_ser: .asciz "villager_xp.ser.len16"
n_vx_serm:.asciz "villager_xp.ser.magic"
n_vx_serl:.asciz "villager_xp.ser.level3"
n_vx_serx:.asciz "villager_xp.ser.total75"
n_vx_serr:.asciz "villager_xp.ser.reserved0"
n_vx_serb1:.asciz "villager_xp.ser.level1_total75_0"
n_vx_serb2:.asciz "villager_xp.ser.level4_total75_0"
n_vx_serb3:.asciz "villager_xp.ser.total32768_0"
n_vx_serb4:.asciz "villager_xp.ser.level6_total75_0"
n_vx_den: .asciz "villager_xp.deser.len15_0"
n_vx_dem: .asciz "villager_xp.deser.bad_magic0"
n_vx_de:  .asciz "villager_xp.deser.ok"
n_vx_deeq:.asciz "villager_xp.deser.equals1"
n_vx_deb1:.asciz "villager_xp.deser.level1_total75_0"
n_vx_deb2:.asciz "villager_xp.deser.total32768_0"
n_vx_deb3:.asciz "villager_xp.deser.level4_total75_0"
n_vx_clr: .asciz "villager_xp.clear.resets"

# raid
n_rd_cre: .asciz "raid.create.nonnull"
n_rd_s0:  .asciz "raid.create.status0"
n_rd_w0:  .asciz "raid.create.wave0"
n_rd_o0:  .asciz "raid.create.omen0"
n_rd_nw0: .asciz "raid.next_wave.idle0"
n_rd_w0a: .asciz "raid.win.idle0"
n_rd_st6: .asciz "raid.start.omen6_0"
n_rd_st:  .asciz "raid.start.omen3_1"
n_rd_s1:  .asciz "raid.start.status1"
n_rd_w1:  .asciz "raid.start.wave1"
n_rd_o3:  .asciz "raid.start.omen3"
n_rd_st2: .asciz "raid.start.again0"
n_rd_nw1: .asciz "raid.next_wave.1"
n_rd_w2:  .asciz "raid.next_wave.wave2"
n_rd_w10: .asciz "raid.next_wave.wave10"
n_rd_nw0b:.asciz "raid.next_wave.at10_0"
n_rd_w10b:.asciz "raid.next_wave.wave10_kept"
n_rd_win: .asciz "raid.win.1"
n_rd_s2:  .asciz "raid.win.status2"
n_rd_win0:.asciz "raid.win.again0"
n_rd_nw0c:.asciz "raid.next_wave.victory0"
n_rd_rst: .asciz "raid.reset.1"
n_rd_s0b: .asciz "raid.reset.status0"
n_rd_w0b: .asciz "raid.reset.wave0"
n_rd_o0b: .asciz "raid.reset.omen0"
n_rd_rn:  .asciz "raid.reset.null0"
n_rd_gn:  .asciz "raid.gets.null_m1"
n_rd_gn2: .asciz "raid.gets.null_m1_b"
n_rd_stn: .asciz "raid.start.null0"
n_rd_nwn: .asciz "raid.next_wave.null0"
n_rd_wn:  .asciz "raid.win.null0"
n_rd_cpn: .asciz "raid.copy.null0"
n_rd_cp:  .asciz "raid.copy.1"
n_rd_eq:  .asciz "raid.copy.equals1"
n_rd_eq0: .asciz "raid.mutated.equals0"
n_rd_cp2: .asciz "raid.copy.restore1"
n_rd_sern:.asciz "raid.ser.null0"
n_rd_serc:.asciz "raid.ser.cap23_0"
n_rd_ser: .asciz "raid.ser.len24"
n_rd_serm:.asciz "raid.ser.magic"
n_rd_serw:.asciz "raid.ser.wave1"
n_rd_sers:.asciz "raid.ser.status1"
n_rd_sero:.asciz "raid.ser.omen2"
n_rd_serr:.asciz "raid.ser.reserved0"
n_rd_serb1:.asciz "raid.ser.wave11_0"
n_rd_serb2:.asciz "raid.ser.status3_0"
n_rd_serb3:.asciz "raid.ser.omen6_0"
n_rd_serb4:.asciz "raid.ser.idle_wave1_0"
n_rd_serb5:.asciz "raid.ser.idle_omen1_0"
n_rd_serb6:.asciz "raid.ser.active_wave0_0"
n_rd_den: .asciz "raid.deser.len23_0"
n_rd_dem: .asciz "raid.deser.bad_magic0"
n_rd_de:  .asciz "raid.deser.ok"
n_rd_deeq:.asciz "raid.deser.equals1"
n_rd_deb1:.asciz "raid.deser.wave11_0"
n_rd_deb2:.asciz "raid.deser.status3_0"
n_rd_deb3:.asciz "raid.deser.omen6_0"
n_rd_deb4:.asciz "raid.deser.idle_wave1_0"
n_rd_deb5:.asciz "raid.deser.idle_omen1_0"
n_rd_deb6:.asciz "raid.deser.active_wave0_0"
n_rd_clr: .asciz "raid.clear.resets"

.section .text

.type t16j_chk, @function
t16j_chk:
    jmp     rt_check_eq

.global selftest16j_main
.type selftest16j_main, @function
selftest16j_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# ================================== totem ==================================
    call    totem_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_tt_cre]
    call    t16j_chk
    mov     rdi, rbx
    call    totem_is_used
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_tt_u0]
    call    t16j_chk
    mov     rdi, rbx
    call    totem_refill
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_tt_rf0]
    call    t16j_chk
    mov     rdi, rbx
    call    totem_use
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_tt_use]
    call    t16j_chk
    mov     rdi, rbx
    call    totem_is_used
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_tt_u1]
    call    t16j_chk
    mov     rdi, rbx
    call    totem_use
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_tt_use2]
    call    t16j_chk
    mov     rdi, rbx
    call    totem_refill
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_tt_rf1]
    call    t16j_chk
    mov     rdi, rbx
    call    totem_is_used
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_tt_u0b]
    call    t16j_chk
    xor     edi, edi
    call    totem_is_used
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_tt_gn]
    call    t16j_chk
    xor     edi, edi
    call    totem_use
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_tt_un]
    call    t16j_chk
    xor     edi, edi
    call    totem_refill
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_tt_rn]
    call    t16j_chk
    mov     rdi, rbx
    call    totem_use
    call    totem_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    totem_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_tt_cpn]
    call    t16j_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    totem_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_tt_cp]
    call    t16j_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    totem_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_tt_eq]
    call    t16j_chk
    mov     rdi, r12
    call    totem_refill
    mov     rdi, r12
    mov     rsi, rbx
    call    totem_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_tt_eq0]
    call    t16j_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    totem_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_tt_cp2]
    call    t16j_chk
    xor     edi, edi
    lea     rsi, [rip + s16j_buf]
    mov     edx, 16
    call    totem_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_tt_sern]
    call    t16j_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16j_buf]
    mov     edx, 15
    call    totem_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_tt_serc]
    call    t16j_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16j_buf]
    mov     edx, 16
    call    totem_serialize
    mov     edi, eax
    mov     esi, 16
    lea     rdx, [rip + n_tt_ser]
    call    t16j_chk
    mov     edi, dword ptr [rip + s16j_buf]
    mov     esi, 0x31544F54
    lea     rdx, [rip + n_tt_serm]
    call    t16j_chk
    mov     edi, dword ptr [rip + s16j_buf + 4]
    mov     esi, 1
    lea     rdx, [rip + n_tt_seru]
    call    t16j_chk
    mov     edi, dword ptr [rip + s16j_buf + 8]
    xor     esi, esi
    lea     rdx, [rip + n_tt_serr]
    call    t16j_chk
    mov     edi, dword ptr [rip + s16j_buf + 12]
    xor     esi, esi
    lea     rdx, [rip + n_tt_serr]
    call    t16j_chk
    mov     dword ptr [rbx + 0], 2
    mov     rdi, rbx
    lea     rsi, [rip + s16j_buf2]
    mov     edx, 16
    call    totem_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_tt_serb]
    call    t16j_chk
    mov     dword ptr [rbx + 0], 1
    lea     rdi, [rip + s16j_buf]
    mov     esi, 15
    call    totem_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_tt_den]
    call    t16j_chk
    lea     rdi, [rip + s16j_buf2]
    lea     rsi, [rip + s16j_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16j_buf2], 0x31544F55
    lea     rdi, [rip + s16j_buf2]
    mov     esi, 16
    call    totem_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_tt_dem]
    call    t16j_chk
    lea     rdi, [rip + s16j_buf]
    mov     esi, 16
    call    totem_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_tt_de]
    call    t16j_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    totem_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_tt_deeq]
    call    t16j_chk
    lea     rdi, [rip + s16j_buf2]
    lea     rsi, [rip + s16j_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16j_buf2 + 4], 2
    lea     rdi, [rip + s16j_buf2]
    mov     esi, 16
    call    totem_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_tt_deb]
    call    t16j_chk
    mov     rdi, rbx
    call    totem_clear
    mov     rdi, rbx
    call    totem_is_used
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_tt_clr]
    call    t16j_chk

# ================================== xp_orb =================================
    mov     edi, 0
    call    xp_orb_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_xo_cr0]
    call    t16j_chk
    mov     edi, 32768
    call    xp_orb_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_xo_crm]
    call    t16j_chk
    mov     edi, 123
    call    xp_orb_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_xo_cre]
    call    t16j_chk
    mov     rdi, rbx
    call    xp_orb_get_value
    mov     edi, eax
    mov     esi, 123
    lea     rdx, [rip + n_xo_v]
    call    t16j_chk
    mov     rdi, rbx
    call    xp_orb_get_age
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xo_a]
    call    t16j_chk
    mov     rdi, rbx
    call    xp_orb_tick
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_xo_tk]
    call    t16j_chk
    mov     rdi, rbx
    call    xp_orb_is_expired
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xo_ex0]
    call    t16j_chk
    mov     rdi, rbx
    mov     esi, 1000
    call    xp_orb_add_value
    mov     edi, eax
    mov     esi, 1123
    lea     rdx, [rip + n_xo_add]
    call    t16j_chk
    mov     edi, 50
    call    xp_orb_create
    mov     r12, rax
    mov     rdi, rbx
    mov     rsi, r12
    call    xp_orb_merge
    mov     edi, eax
    mov     esi, 1173
    lea     rdx, [rip + n_xo_mg]
    call    t16j_chk
    mov     rdi, rbx
    xor     esi, esi
    call    xp_orb_add_value
    mov     edi, eax
    mov     esi, 1173
    lea     rdx, [rip + n_xo_add0]
    call    t16j_chk
    mov     rdi, rbx
    mov     esi, -1
    call    xp_orb_add_value
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xo_addn]
    call    t16j_chk
    mov     dword ptr [rbx + 0], 32700
    mov     rdi, rbx
    mov     rsi, r12
    call    xp_orb_merge
    mov     edi, eax
    mov     esi, 32750
    lea     rdx, [rip + n_xo_cl2]
    call    t16j_chk
    mov     dword ptr [r12 + 0], 100
    mov     rdi, rbx
    mov     rsi, r12
    call    xp_orb_merge
    mov     edi, eax
    mov     esi, 32767
    lea     rdx, [rip + n_xo_cl3]
    call    t16j_chk
    mov     edi, 32700
    call    xp_orb_create
    mov     r13, rax
    mov     rdi, r13
    mov     esi, 1000
    call    xp_orb_add_value
    mov     edi, eax
    mov     esi, 32767
    lea     rdx, [rip + n_xo_cl1]
    call    t16j_chk
    mov     dword ptr [rbx + 0], 1123
    xor     edi, edi
    call    xp_orb_get_value
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_xo_gn]
    call    t16j_chk
    xor     edi, edi
    call    xp_orb_get_age
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_xo_gn]
    call    t16j_chk
    xor     edi, edi
    call    xp_orb_tick
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_xo_tn]
    call    t16j_chk
    xor     edi, edi
    call    xp_orb_is_expired
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xo_en]
    call    t16j_chk
    xor     edi, edi
    mov     esi, 5
    call    xp_orb_add_value
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xo_an]
    call    t16j_chk
    xor     edi, edi
    mov     rsi, rbx
    call    xp_orb_merge
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xo_mn]
    call    t16j_chk
    mov     dword ptr [r12 + 0], 50
    mov     rdi, rbx
    mov     rsi, r12
    call    xp_orb_merge
    mov     edi, eax
    mov     esi, 1173
    lea     rdx, [rip + n_xo_mg]
    call    t16j_chk
    mov     dword ptr [rbx + 0], 1173
    mov     dword ptr [rbx + 4], 5999
    mov     rdi, rbx
    call    xp_orb_tick
    mov     edi, eax
    mov     esi, 6000
    lea     rdx, [rip + n_xo_t6000]
    call    t16j_chk
    mov     rdi, rbx
    call    xp_orb_is_expired
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_xo_ex1]
    call    t16j_chk
    mov     rdi, rbx
    call    xp_orb_tick
    mov     edi, eax
    mov     esi, 6000
    lea     rdx, [rip + n_xo_tcap]
    call    t16j_chk
    mov     dword ptr [rbx + 4], 1
    mov     edi, 1173
    call    xp_orb_create
    mov     r13, rax
    xor     edi, edi
    mov     rsi, rbx
    call    xp_orb_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xo_cpn]
    call    t16j_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    xp_orb_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_xo_cp]
    call    t16j_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    xp_orb_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_xo_eq]
    call    t16j_chk
    mov     rdi, r13
    call    xp_orb_tick
    mov     rdi, r13
    mov     rsi, rbx
    call    xp_orb_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xo_eq0]
    call    t16j_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    xp_orb_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_xo_cp2]
    call    t16j_chk
    xor     edi, edi
    lea     rsi, [rip + s16j_buf]
    mov     edx, 16
    call    xp_orb_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xo_sern]
    call    t16j_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16j_buf]
    mov     edx, 15
    call    xp_orb_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xo_serc]
    call    t16j_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16j_buf]
    mov     edx, 16
    call    xp_orb_serialize
    mov     edi, eax
    mov     esi, 16
    lea     rdx, [rip + n_xo_ser]
    call    t16j_chk
    mov     edi, dword ptr [rip + s16j_buf]
    mov     esi, 0x314F5058
    lea     rdx, [rip + n_xo_serm]
    call    t16j_chk
    mov     edi, dword ptr [rip + s16j_buf + 4]
    mov     esi, 1173
    lea     rdx, [rip + n_xo_serv]
    call    t16j_chk
    mov     edi, dword ptr [rip + s16j_buf + 8]
    mov     esi, 1
    lea     rdx, [rip + n_xo_sera]
    call    t16j_chk
    mov     edi, dword ptr [rip + s16j_buf + 12]
    xor     esi, esi
    lea     rdx, [rip + n_xo_serr]
    call    t16j_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    xp_orb_copy
    mov     dword ptr [r13 + 0], 0
    mov     rdi, r13
    lea     rsi, [rip + s16j_buf2]
    mov     edx, 16
    call    xp_orb_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xo_serb1]
    call    t16j_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    xp_orb_copy
    mov     dword ptr [r13 + 0], 32768
    mov     rdi, r13
    lea     rsi, [rip + s16j_buf2]
    mov     edx, 16
    call    xp_orb_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xo_serb2]
    call    t16j_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    xp_orb_copy
    mov     dword ptr [r13 + 4], 6001
    mov     rdi, r13
    lea     rsi, [rip + s16j_buf2]
    mov     edx, 16
    call    xp_orb_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xo_serb3]
    call    t16j_chk
    lea     rdi, [rip + s16j_buf]
    mov     esi, 15
    call    xp_orb_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_xo_den]
    call    t16j_chk
    lea     rdi, [rip + s16j_buf2]
    lea     rsi, [rip + s16j_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16j_buf2], 0x314F5059
    lea     rdi, [rip + s16j_buf2]
    mov     esi, 16
    call    xp_orb_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_xo_dem]
    call    t16j_chk
    lea     rdi, [rip + s16j_buf]
    mov     esi, 16
    call    xp_orb_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_xo_de]
    call    t16j_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    xp_orb_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_xo_deeq]
    call    t16j_chk
    lea     rdi, [rip + s16j_buf2]
    lea     rsi, [rip + s16j_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16j_buf2 + 4], 0
    lea     rdi, [rip + s16j_buf2]
    mov     esi, 16
    call    xp_orb_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_xo_deb1]
    call    t16j_chk
    lea     rdi, [rip + s16j_buf2]
    lea     rsi, [rip + s16j_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16j_buf2 + 4], 32768
    lea     rdi, [rip + s16j_buf2]
    mov     esi, 16
    call    xp_orb_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_xo_deb2]
    call    t16j_chk
    lea     rdi, [rip + s16j_buf2]
    lea     rsi, [rip + s16j_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16j_buf2 + 8], 6001
    lea     rdi, [rip + s16j_buf2]
    mov     esi, 16
    call    xp_orb_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_xo_deb3]
    call    t16j_chk
    mov     rdi, rbx
    call    xp_orb_clear
    mov     rdi, rbx
    call    xp_orb_get_value
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xo_clr]
    call    t16j_chk
    mov     rdi, rbx
    call    xp_orb_get_age
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_xo_clr]
    call    t16j_chk

# =============================== villager_xp ===============================
    call    villager_xp_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_vx_cre]
    call    t16j_chk
    mov     rdi, rbx
    call    villager_xp_get_level
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_vx_l1]
    call    t16j_chk
    mov     rdi, rbx
    call    villager_xp_get_total_xp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vx_x0]
    call    t16j_chk
    mov     rdi, rbx
    call    villager_xp_xp_to_next
    mov     edi, eax
    mov     esi, 10
    lea     rdx, [rip + n_vx_n10]
    call    t16j_chk
    mov     rdi, rbx
    xor     esi, esi
    call    villager_xp_add
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_vx_a0]
    call    t16j_chk
    mov     rdi, rbx
    mov     esi, 9
    call    villager_xp_add
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_vx_a9]
    call    t16j_chk
    mov     rdi, rbx
    call    villager_xp_xp_to_next
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_vx_n1]
    call    t16j_chk
    mov     rdi, rbx
    mov     esi, 1
    call    villager_xp_add
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_vx_a1]
    call    t16j_chk
    mov     rdi, rbx
    call    villager_xp_get_total_xp
    mov     edi, eax
    mov     esi, 10
    lea     rdx, [rip + n_vx_x10]
    call    t16j_chk
    mov     rdi, rbx
    call    villager_xp_xp_to_next
    mov     edi, eax
    mov     esi, 60
    lea     rdx, [rip + n_vx_n60]
    call    t16j_chk
    mov     rdi, rbx
    mov     esi, 60
    call    villager_xp_add
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_vx_a60]
    call    t16j_chk
    mov     rdi, rbx
    call    villager_xp_xp_to_next
    mov     edi, eax
    mov     esi, 80
    lea     rdx, [rip + n_vx_n80]
    call    t16j_chk
    mov     rdi, rbx
    mov     esi, 80
    call    villager_xp_add
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_vx_a80]
    call    t16j_chk
    mov     rdi, rbx
    call    villager_xp_xp_to_next
    mov     edi, eax
    mov     esi, 100
    lea     rdx, [rip + n_vx_n100]
    call    t16j_chk
    mov     rdi, rbx
    mov     esi, 100
    call    villager_xp_add
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + n_vx_a100]
    call    t16j_chk
    mov     rdi, rbx
    call    villager_xp_get_total_xp
    mov     edi, eax
    mov     esi, 250
    lea     rdx, [rip + n_vx_x250]
    call    t16j_chk
    mov     rdi, rbx
    call    villager_xp_xp_to_next
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vx_n0]
    call    t16j_chk
    mov     rdi, rbx
    mov     esi, 1000
    call    villager_xp_add
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + n_vx_a1000]
    call    t16j_chk
    mov     rdi, rbx
    call    villager_xp_get_total_xp
    mov     edi, eax
    mov     esi, 1250
    lea     rdx, [rip + n_vx_x1250]
    call    t16j_chk
    mov     rdi, rbx
    mov     esi, 1001
    call    villager_xp_add
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_vx_ab]
    call    t16j_chk
    xor     edi, edi
    call    villager_xp_get_level
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_vx_gl]
    call    t16j_chk
    xor     edi, edi
    call    villager_xp_get_total_xp
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_vx_gn2]
    call    t16j_chk
    xor     edi, edi
    mov     esi, 5
    call    villager_xp_add
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_vx_an]
    call    t16j_chk
    xor     edi, edi
    call    villager_xp_xp_to_next
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_vx_nn]
    call    t16j_chk
    xor     edi, edi
    call    villager_xp_reset
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vx_rn]
    call    t16j_chk
    mov     rdi, rbx
    call    villager_xp_reset
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_vx_rst]
    call    t16j_chk
    mov     rdi, rbx
    call    villager_xp_get_level
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_vx_rl1]
    call    t16j_chk
    mov     rdi, rbx
    call    villager_xp_get_total_xp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vx_rx0]
    call    t16j_chk
    mov     rdi, rbx
    mov     esi, 75
    call    villager_xp_add
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_vx_a75]
    call    t16j_chk
    call    villager_xp_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    villager_xp_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vx_cpn]
    call    t16j_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    villager_xp_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_vx_cp]
    call    t16j_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    villager_xp_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_vx_eq]
    call    t16j_chk
    mov     rdi, r12
    mov     esi, 1
    call    villager_xp_add
    mov     rdi, r12
    mov     rsi, rbx
    call    villager_xp_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vx_eq0]
    call    t16j_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    villager_xp_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_vx_cp2]
    call    t16j_chk
    xor     edi, edi
    lea     rsi, [rip + s16j_buf]
    mov     edx, 16
    call    villager_xp_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vx_sern]
    call    t16j_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16j_buf]
    mov     edx, 15
    call    villager_xp_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vx_serc]
    call    t16j_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16j_buf]
    mov     edx, 16
    call    villager_xp_serialize
    mov     edi, eax
    mov     esi, 16
    lea     rdx, [rip + n_vx_ser]
    call    t16j_chk
    mov     edi, dword ptr [rip + s16j_buf]
    mov     esi, 0x31584C56
    lea     rdx, [rip + n_vx_serm]
    call    t16j_chk
    mov     edi, dword ptr [rip + s16j_buf + 4]
    mov     esi, 3
    lea     rdx, [rip + n_vx_serl]
    call    t16j_chk
    mov     edi, dword ptr [rip + s16j_buf + 8]
    mov     esi, 75
    lea     rdx, [rip + n_vx_serx]
    call    t16j_chk
    mov     edi, dword ptr [rip + s16j_buf + 12]
    xor     esi, esi
    lea     rdx, [rip + n_vx_serr]
    call    t16j_chk
    call    villager_xp_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    villager_xp_copy
    mov     dword ptr [r13 + 0], 1
    mov     rdi, r13
    lea     rsi, [rip + s16j_buf2]
    mov     edx, 16
    call    villager_xp_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vx_serb1]
    call    t16j_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    villager_xp_copy
    mov     dword ptr [r13 + 0], 4
    mov     rdi, r13
    lea     rsi, [rip + s16j_buf2]
    mov     edx, 16
    call    villager_xp_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vx_serb2]
    call    t16j_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    villager_xp_copy
    mov     dword ptr [r13 + 4], 32768
    mov     rdi, r13
    lea     rsi, [rip + s16j_buf2]
    mov     edx, 16
    call    villager_xp_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vx_serb3]
    call    t16j_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    villager_xp_copy
    mov     dword ptr [r13 + 0], 6
    mov     rdi, r13
    lea     rsi, [rip + s16j_buf2]
    mov     edx, 16
    call    villager_xp_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vx_serb4]
    call    t16j_chk
    lea     rdi, [rip + s16j_buf]
    mov     esi, 15
    call    villager_xp_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_vx_den]
    call    t16j_chk
    lea     rdi, [rip + s16j_buf2]
    lea     rsi, [rip + s16j_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16j_buf2], 0x31584C57
    lea     rdi, [rip + s16j_buf2]
    mov     esi, 16
    call    villager_xp_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_vx_dem]
    call    t16j_chk
    lea     rdi, [rip + s16j_buf]
    mov     esi, 16
    call    villager_xp_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_vx_de]
    call    t16j_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    villager_xp_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_vx_deeq]
    call    t16j_chk
    lea     rdi, [rip + s16j_buf2]
    lea     rsi, [rip + s16j_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16j_buf2 + 4], 1
    lea     rdi, [rip + s16j_buf2]
    mov     esi, 16
    call    villager_xp_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_vx_deb1]
    call    t16j_chk
    lea     rdi, [rip + s16j_buf2]
    lea     rsi, [rip + s16j_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16j_buf2 + 8], 32768
    lea     rdi, [rip + s16j_buf2]
    mov     esi, 16
    call    villager_xp_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_vx_deb2]
    call    t16j_chk
    lea     rdi, [rip + s16j_buf2]
    lea     rsi, [rip + s16j_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16j_buf2 + 4], 4
    lea     rdi, [rip + s16j_buf2]
    mov     esi, 16
    call    villager_xp_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_vx_deb3]
    call    t16j_chk
    mov     rdi, rbx
    call    villager_xp_clear
    mov     rdi, rbx
    call    villager_xp_get_level
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vx_clr]
    call    t16j_chk
    mov     rdi, rbx
    call    villager_xp_get_total_xp
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_vx_clr]
    call    t16j_chk

# =================================== raid ==================================
    call    raid_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_rd_cre]
    call    t16j_chk
    mov     rdi, rbx
    call    raid_get_status
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_rd_s0]
    call    t16j_chk
    mov     rdi, rbx
    call    raid_get_wave
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_rd_w0]
    call    t16j_chk
    mov     rdi, rbx
    call    raid_get_omen
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_rd_o0]
    call    t16j_chk
    mov     rdi, rbx
    call    raid_next_wave
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_rd_nw0]
    call    t16j_chk
    mov     rdi, rbx
    call    raid_win
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_rd_w0a]
    call    t16j_chk
    mov     rdi, rbx
    mov     esi, 6
    call    raid_start
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_rd_st6]
    call    t16j_chk
    mov     rdi, rbx
    mov     esi, 3
    call    raid_start
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_rd_st]
    call    t16j_chk
    mov     rdi, rbx
    call    raid_get_status
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_rd_s1]
    call    t16j_chk
    mov     rdi, rbx
    call    raid_get_wave
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_rd_w1]
    call    t16j_chk
    mov     rdi, rbx
    call    raid_get_omen
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_rd_o3]
    call    t16j_chk
    mov     rdi, rbx
    mov     esi, 1
    call    raid_start
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_rd_st2]
    call    t16j_chk
    mov     rdi, rbx
    call    raid_next_wave
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_rd_nw1]
    call    t16j_chk
    mov     rdi, rbx
    call    raid_get_wave
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_rd_w2]
    call    t16j_chk
    mov     r14d, 8
.Lrd_loop8:
    mov     rdi, rbx
    call    raid_next_wave
    dec     r14d
    jnz     .Lrd_loop8
    mov     rdi, rbx
    call    raid_get_wave
    mov     edi, eax
    mov     esi, 10
    lea     rdx, [rip + n_rd_w10]
    call    t16j_chk
    mov     rdi, rbx
    call    raid_next_wave
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_rd_nw0b]
    call    t16j_chk
    mov     rdi, rbx
    call    raid_get_wave
    mov     edi, eax
    mov     esi, 10
    lea     rdx, [rip + n_rd_w10b]
    call    t16j_chk
    mov     rdi, rbx
    call    raid_win
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_rd_win]
    call    t16j_chk
    mov     rdi, rbx
    call    raid_get_status
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_rd_s2]
    call    t16j_chk
    mov     rdi, rbx
    call    raid_win
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_rd_win0]
    call    t16j_chk
    mov     rdi, rbx
    call    raid_next_wave
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_rd_nw0c]
    call    t16j_chk
    mov     rdi, rbx
    call    raid_reset
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_rd_rst]
    call    t16j_chk
    mov     rdi, rbx
    call    raid_get_status
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_rd_s0b]
    call    t16j_chk
    mov     rdi, rbx
    call    raid_get_wave
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_rd_w0b]
    call    t16j_chk
    mov     rdi, rbx
    call    raid_get_omen
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_rd_o0b]
    call    t16j_chk
    xor     edi, edi
    call    raid_reset
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_rd_rn]
    call    t16j_chk
    xor     edi, edi
    call    raid_get_wave
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_rd_gn]
    call    t16j_chk
    xor     edi, edi
    call    raid_get_status
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_rd_gn]
    call    t16j_chk
    xor     edi, edi
    call    raid_get_omen
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_rd_gn2]
    call    t16j_chk
    xor     edi, edi
    mov     esi, 1
    call    raid_start
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_rd_stn]
    call    t16j_chk
    xor     edi, edi
    call    raid_next_wave
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_rd_nwn]
    call    t16j_chk
    xor     edi, edi
    call    raid_win
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_rd_wn]
    call    t16j_chk
    # canonical active: start(2) -> wave1 status1 omen2
    mov     rdi, rbx
    mov     esi, 2
    call    raid_start
    call    raid_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    raid_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_rd_cpn]
    call    t16j_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    raid_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_rd_cp]
    call    t16j_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    raid_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_rd_eq]
    call    t16j_chk
    mov     rdi, r12
    call    raid_next_wave
    mov     rdi, r12
    mov     rsi, rbx
    call    raid_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_rd_eq0]
    call    t16j_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    raid_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_rd_cp2]
    call    t16j_chk
    xor     edi, edi
    lea     rsi, [rip + s16j_buf]
    mov     edx, 24
    call    raid_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_rd_sern]
    call    t16j_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16j_buf]
    mov     edx, 23
    call    raid_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_rd_serc]
    call    t16j_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16j_buf]
    mov     edx, 24
    call    raid_serialize
    mov     edi, eax
    mov     esi, 24
    lea     rdx, [rip + n_rd_ser]
    call    t16j_chk
    mov     edi, dword ptr [rip + s16j_buf]
    mov     esi, 0x31494152
    lea     rdx, [rip + n_rd_serm]
    call    t16j_chk
    mov     edi, dword ptr [rip + s16j_buf + 4]
    mov     esi, 1
    lea     rdx, [rip + n_rd_serw]
    call    t16j_chk
    mov     edi, dword ptr [rip + s16j_buf + 8]
    mov     esi, 1
    lea     rdx, [rip + n_rd_sers]
    call    t16j_chk
    mov     edi, dword ptr [rip + s16j_buf + 12]
    mov     esi, 2
    lea     rdx, [rip + n_rd_sero]
    call    t16j_chk
    mov     edi, dword ptr [rip + s16j_buf + 16]
    xor     esi, esi
    lea     rdx, [rip + n_rd_serr]
    call    t16j_chk
    mov     edi, dword ptr [rip + s16j_buf + 20]
    xor     esi, esi
    lea     rdx, [rip + n_rd_serr]
    call    t16j_chk
    call    raid_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    raid_copy
    mov     dword ptr [r13 + 0], 11
    mov     rdi, r13
    lea     rsi, [rip + s16j_buf2]
    mov     edx, 24
    call    raid_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_rd_serb1]
    call    t16j_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    raid_copy
    mov     dword ptr [r13 + 4], 3
    mov     rdi, r13
    lea     rsi, [rip + s16j_buf2]
    mov     edx, 24
    call    raid_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_rd_serb2]
    call    t16j_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    raid_copy
    mov     dword ptr [r13 + 8], 6
    mov     rdi, r13
    lea     rsi, [rip + s16j_buf2]
    mov     edx, 24
    call    raid_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_rd_serb3]
    call    t16j_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    raid_copy
    mov     dword ptr [r13 + 4], 0
    mov     rdi, r13
    lea     rsi, [rip + s16j_buf2]
    mov     edx, 24
    call    raid_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_rd_serb4]
    call    t16j_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    raid_copy
    mov     dword ptr [r13 + 0], 0
    mov     dword ptr [r13 + 4], 0
    mov     rdi, r13
    lea     rsi, [rip + s16j_buf2]
    mov     edx, 24
    call    raid_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_rd_serb5]
    call    t16j_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    raid_copy
    mov     dword ptr [r13 + 0], 0
    mov     rdi, r13
    lea     rsi, [rip + s16j_buf2]
    mov     edx, 24
    call    raid_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_rd_serb6]
    call    t16j_chk
    lea     rdi, [rip + s16j_buf]
    mov     esi, 23
    call    raid_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_rd_den]
    call    t16j_chk
    lea     rdi, [rip + s16j_buf2]
    lea     rsi, [rip + s16j_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16j_buf2], 0x31494153
    lea     rdi, [rip + s16j_buf2]
    mov     esi, 24
    call    raid_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_rd_dem]
    call    t16j_chk
    lea     rdi, [rip + s16j_buf]
    mov     esi, 24
    call    raid_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_rd_de]
    call    t16j_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    raid_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_rd_deeq]
    call    t16j_chk
    lea     rdi, [rip + s16j_buf2]
    lea     rsi, [rip + s16j_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16j_buf2 + 4], 11
    lea     rdi, [rip + s16j_buf2]
    mov     esi, 24
    call    raid_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_rd_deb1]
    call    t16j_chk
    lea     rdi, [rip + s16j_buf2]
    lea     rsi, [rip + s16j_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16j_buf2 + 8], 3
    lea     rdi, [rip + s16j_buf2]
    mov     esi, 24
    call    raid_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_rd_deb2]
    call    t16j_chk
    lea     rdi, [rip + s16j_buf2]
    lea     rsi, [rip + s16j_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16j_buf2 + 12], 6
    lea     rdi, [rip + s16j_buf2]
    mov     esi, 24
    call    raid_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_rd_deb3]
    call    t16j_chk
    lea     rdi, [rip + s16j_buf2]
    lea     rsi, [rip + s16j_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16j_buf2 + 8], 0
    lea     rdi, [rip + s16j_buf2]
    mov     esi, 24
    call    raid_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_rd_deb4]
    call    t16j_chk
    lea     rdi, [rip + s16j_buf2]
    lea     rsi, [rip + s16j_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16j_buf2 + 4], 0
    mov     dword ptr [rip + s16j_buf2 + 8], 0
    lea     rdi, [rip + s16j_buf2]
    mov     esi, 24
    call    raid_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_rd_deb5]
    call    t16j_chk
    lea     rdi, [rip + s16j_buf2]
    lea     rsi, [rip + s16j_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16j_buf2 + 4], 0
    lea     rdi, [rip + s16j_buf2]
    mov     esi, 24
    call    raid_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_rd_deb6]
    call    t16j_chk
    mov     rdi, rbx
    call    raid_clear
    mov     rdi, rbx
    call    raid_get_status
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_rd_clr]
    call    t16j_chk
    mov     rdi, rbx
    call    raid_get_wave
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_rd_clr]
    call    t16j_chk
    mov     rdi, rbx
    call    raid_get_omen
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_rd_clr]
    call    t16j_chk

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
