.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 16 batch I selftests: durability, fall_damage, fire_tick, lightning_bolt
# ---------------------------------------------------------------------------

.section .bss
.align 16
s16i_buf:  .skip 64
s16i_buf2: .skip 64

.section .rodata
# durability
n_du_cre: .asciz "durability.create.nonnull"
n_du_max: .asciz "durability.create.max100"
n_du_dmg0:.asciz "durability.create.damage0"
n_du_rem0:.asciz "durability.create.remaining100"
n_du_brk0:.asciz "durability.create.broken0"
n_du_cr0: .asciz "durability.create.max0_null"
n_du_crm: .asciz "durability.create.max100001_null"
n_du_d30: .asciz "durability.damage.30_rem70"
n_du_dmg30:.asciz "durability.damage.damage30"
n_du_d70: .asciz "durability.damage.70_to_zero"
n_du_brk1:.asciz "durability.broken1"
n_du_d1:  .asciz "durability.damage.at_zero_rem0"
n_du_rp20:.asciz "durability.repair.20_rem20"
n_du_dmg80:.asciz "durability.repair.damage80"
n_du_d0:  .asciz "durability.damage.0_rem20"
n_du_rp99:.asciz "durability.repair.999_rem100"
n_du_brk0b:.asciz "durability.repair.broken0"
n_du_rst: .asciz "durability.reset.1"
n_du_rem1:.asciz "durability.reset.remaining100"
n_du_rn:  .asciz "durability.reset.null0"
n_du_gn:  .asciz "durability.gets.null_m1"
n_du_gn2: .asciz "durability.gets.null_m1_b"
n_du_dn:  .asciz "durability.damage.null_m1"
n_du_pn:  .asciz "durability.repair.null_m1"
n_du_bn:  .asciz "durability.broken.null0"
n_du_cpn: .asciz "durability.copy.null0"
n_du_cp:  .asciz "durability.copy.1"
n_du_eq:  .asciz "durability.copy.equals1"
n_du_eq0: .asciz "durability.mutated.equals0"
n_du_cp2: .asciz "durability.copy.restore1"
n_du_sern:.asciz "durability.ser.null0"
n_du_serc:.asciz "durability.ser.cap23_0"
n_du_ser: .asciz "durability.ser.len24"
n_du_serm:.asciz "durability.ser.magic"
n_du_sermax:.asciz "durability.ser.max100"
n_du_serdmg:.asciz "durability.ser.damage30"
n_du_serr:.asciz "durability.ser.reserved0"
n_du_serb1:.asciz "durability.ser.max0_0"
n_du_serb2:.asciz "durability.ser.max100001_0"
n_du_serb3:.asciz "durability.ser.damage101_0"
n_du_den: .asciz "durability.deser.len23_0"
n_du_dem: .asciz "durability.deser.bad_magic0"
n_du_de:  .asciz "durability.deser.ok"
n_du_deeq:.asciz "durability.deser.equals1"
n_du_deb1:.asciz "durability.deser.max0_0"
n_du_deb2:.asciz "durability.deser.max100001_0"
n_du_deb3:.asciz "durability.deser.damage101_0"
n_du_clr: .asciz "durability.clear.resets"

# fall_damage
n_fd_cre: .asciz "fall_damage.create.nonnull"
n_fd_d0:  .asciz "fall_damage.create.dist0"
n_fd_pr0: .asciz "fall_damage.preview.0"
n_fd_a2:  .asciz "fall_damage.add.2_2"
n_fd_pr0b:.asciz "fall_damage.preview.safe0"
n_fd_a4:  .asciz "fall_damage.add.2_4"
n_fd_pr1: .asciz "fall_damage.preview.1"
n_fd_land:.asciz "fall_damage.land.1"
n_fd_d0b: .asciz "fall_damage.land.dist0"
n_fd_a1000:.asciz "fall_damage.add.1000"
n_fd_pr997:.asciz "fall_damage.preview.997"
n_fd_clamp:.asciz "fall_damage.add.clamp1000"
n_fd_land997:.asciz "fall_damage.land.997"
n_fd_aneg:.asciz "fall_damage.add.neg_m1"
n_fd_a1001:.asciz "fall_damage.add.1001_m1"
n_fd_gn:  .asciz "fall_damage.get.null_m1"
n_fd_pn:  .asciz "fall_damage.preview.null_m1"
n_fd_ln:  .asciz "fall_damage.land.null_m1"
n_fd_rn:  .asciz "fall_damage.reset.null0"
n_fd_adn: .asciz "fall_damage.add.null_m1"
n_fd_cpn: .asciz "fall_damage.copy.null0"
n_fd_cp:  .asciz "fall_damage.copy.1"
n_fd_eq:  .asciz "fall_damage.copy.equals1"
n_fd_eq0: .asciz "fall_damage.mutated.equals0"
n_fd_cp2: .asciz "fall_damage.copy.restore1"
n_fd_sern:.asciz "fall_damage.ser.null0"
n_fd_serc:.asciz "fall_damage.ser.cap15_0"
n_fd_ser: .asciz "fall_damage.ser.len16"
n_fd_serm:.asciz "fall_damage.ser.magic"
n_fd_serd:.asciz "fall_damage.ser.dist7"
n_fd_serr:.asciz "fall_damage.ser.reserved0"
n_fd_serb:.asciz "fall_damage.ser.dist1001_0"
n_fd_den: .asciz "fall_damage.deser.len15_0"
n_fd_dem: .asciz "fall_damage.deser.bad_magic0"
n_fd_de:  .asciz "fall_damage.deser.ok"
n_fd_deeq:.asciz "fall_damage.deser.equals1"
n_fd_deb: .asciz "fall_damage.deser.dist1001_0"
n_fd_clr: .asciz "fall_damage.clear.resets"

# fire_tick
n_ft_cre: .asciz "fire_tick.create.nonnull"
n_ft_b0:  .asciz "fire_tick.create.burn0"
n_ft_ib0: .asciz "fire_tick.create.burning0"
n_ft_tk0: .asciz "fire_tick.tick.idle0"
n_ft_ig0: .asciz "fire_tick.ignite.0_0"
n_ft_ig1201:.asciz "fire_tick.ignite.1201_0"
n_ft_ig20:.asciz "fire_tick.ignite.20_1"
n_ft_b20: .asciz "fire_tick.get.20"
n_ft_ig20b:.asciz "fire_tick.ignite.20_again0"
n_ft_ig10:.asciz "fire_tick.ignite.10_shorter0"
n_ft_ig30:.asciz "fire_tick.ignite.30_1"
n_ft_b30: .asciz "fire_tick.get.30"
n_ft_tk29:.asciz "fire_tick.tick.29"
n_ft_ex:  .asciz "fire_tick.extinguish.1"
n_ft_b0b: .asciz "fire_tick.extinguish.burn0"
n_ft_ex0: .asciz "fire_tick.extinguish.again0"
n_ft_ib0b:.asciz "fire_tick.extinguish.burning0"
n_ft_gn:  .asciz "fire_tick.get.null_m1"
n_ft_ign: .asciz "fire_tick.ignite.null0"
n_ft_exn: .asciz "fire_tick.extinguish.null0"
n_ft_tkn: .asciz "fire_tick.tick.null_m1"
n_ft_ibn: .asciz "fire_tick.burning.null0"
n_ft_cpn: .asciz "fire_tick.copy.null0"
n_ft_cp:  .asciz "fire_tick.copy.1"
n_ft_eq:  .asciz "fire_tick.copy.equals1"
n_ft_eq0: .asciz "fire_tick.mutated.equals0"
n_ft_cp2: .asciz "fire_tick.copy.restore1"
n_ft_sern:.asciz "fire_tick.ser.null0"
n_ft_serc:.asciz "fire_tick.ser.cap15_0"
n_ft_ser: .asciz "fire_tick.ser.len16"
n_ft_serm:.asciz "fire_tick.ser.magic"
n_ft_serb:.asciz "fire_tick.ser.burn15"
n_ft_serr:.asciz "fire_tick.ser.reserved0"
n_ft_serx:.asciz "fire_tick.ser.burn1201_0"
n_ft_den: .asciz "fire_tick.deser.len15_0"
n_ft_dem: .asciz "fire_tick.deser.bad_magic0"
n_ft_de:  .asciz "fire_tick.deser.ok"
n_ft_deeq:.asciz "fire_tick.deser.equals1"
n_ft_deb: .asciz "fire_tick.deser.burn1201_0"
n_ft_clr: .asciz "fire_tick.clear.resets"

# lightning_bolt
n_lb_cre: .asciz "lightning_bolt.create.nonnull"
n_lb_cr2: .asciz "lightning_bolt.create.visual2_null"
n_lb_x:   .asciz "lightning_bolt.get_x.-10"
n_lb_y:   .asciz "lightning_bolt.get_y.70"
n_lb_z:   .asciz "lightning_bolt.get_z.20"
n_lb_l2:  .asciz "lightning_bolt.create.life2"
n_lb_v1:  .asciz "lightning_bolt.create.visual1"
n_lb_al1: .asciz "lightning_bolt.create.alive1"
n_lb_tk1: .asciz "lightning_bolt.tick.1"
n_lb_tk0: .asciz "lightning_bolt.tick.0"
n_lb_al0: .asciz "lightning_bolt.tick.alive0"
n_lb_tk0b:.asciz "lightning_bolt.tick.again0"
n_lb_gn:  .asciz "lightning_bolt.gets.null_m1"
n_lb_vn:  .asciz "lightning_bolt.visual.null0"
n_lb_tn:  .asciz "lightning_bolt.tick.null_m1"
n_lb_an:  .asciz "lightning_bolt.alive.null0"
n_lb_cpn: .asciz "lightning_bolt.copy.null0"
n_lb_cp:  .asciz "lightning_bolt.copy.1"
n_lb_eq:  .asciz "lightning_bolt.copy.equals1"
n_lb_eq0: .asciz "lightning_bolt.mutated.equals0"
n_lb_cp2: .asciz "lightning_bolt.copy.restore1"
n_lb_sern:.asciz "lightning_bolt.ser.null0"
n_lb_serc:.asciz "lightning_bolt.ser.cap31_0"
n_lb_ser: .asciz "lightning_bolt.ser.len32"
n_lb_serm:.asciz "lightning_bolt.ser.magic"
n_lb_serx:.asciz "lightning_bolt.ser.x-10"
n_lb_sery:.asciz "lightning_bolt.ser.y70"
n_lb_serz:.asciz "lightning_bolt.ser.z20"
n_lb_serl:.asciz "lightning_bolt.ser.life1"
n_lb_serv:.asciz "lightning_bolt.ser.visual1"
n_lb_serr:.asciz "lightning_bolt.ser.reserved0"
n_lb_serb1:.asciz "lightning_bolt.ser.life3_0"
n_lb_serb2:.asciz "lightning_bolt.ser.visual2_0"
n_lb_den: .asciz "lightning_bolt.deser.len31_0"
n_lb_dem: .asciz "lightning_bolt.deser.bad_magic0"
n_lb_de:  .asciz "lightning_bolt.deser.ok"
n_lb_deeq:.asciz "lightning_bolt.deser.equals1"
n_lb_deb1:.asciz "lightning_bolt.deser.life3_0"
n_lb_deb2:.asciz "lightning_bolt.deser.visual2_0"
n_lb_clr: .asciz "lightning_bolt.clear.resets"

.section .text

.type t16i_chk, @function
t16i_chk:
    jmp     rt_check_eq

.global selftest16i_main
.type selftest16i_main, @function
selftest16i_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

# ================================ durability ================================
    mov     edi, 100
    call    durability_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_du_cre]
    call    t16i_chk
    mov     rdi, rbx
    call    durability_get_max
    mov     edi, eax
    mov     esi, 100
    lea     rdx, [rip + n_du_max]
    call    t16i_chk
    mov     rdi, rbx
    call    durability_get_damage
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_du_dmg0]
    call    t16i_chk
    mov     rdi, rbx
    call    durability_get_remaining
    mov     edi, eax
    mov     esi, 100
    lea     rdx, [rip + n_du_rem0]
    call    t16i_chk
    mov     rdi, rbx
    call    durability_is_broken
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_du_brk0]
    call    t16i_chk
    xor     edi, edi
    call    durability_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_du_cr0]
    call    t16i_chk
    mov     edi, 100001
    call    durability_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_du_crm]
    call    t16i_chk
    mov     rdi, rbx
    mov     esi, 30
    call    durability_damage
    mov     edi, eax
    mov     esi, 70
    lea     rdx, [rip + n_du_d30]
    call    t16i_chk
    mov     rdi, rbx
    call    durability_get_damage
    mov     edi, eax
    mov     esi, 30
    lea     rdx, [rip + n_du_dmg30]
    call    t16i_chk
    mov     rdi, rbx
    mov     esi, 70
    call    durability_damage
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_du_d70]
    call    t16i_chk
    mov     rdi, rbx
    call    durability_is_broken
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_du_brk1]
    call    t16i_chk
    mov     rdi, rbx
    mov     esi, 1
    call    durability_damage
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_du_d1]
    call    t16i_chk
    mov     rdi, rbx
    mov     esi, 20
    call    durability_repair
    mov     edi, eax
    mov     esi, 20
    lea     rdx, [rip + n_du_rp20]
    call    t16i_chk
    mov     rdi, rbx
    call    durability_get_damage
    mov     edi, eax
    mov     esi, 80
    lea     rdx, [rip + n_du_dmg80]
    call    t16i_chk
    mov     rdi, rbx
    xor     esi, esi
    call    durability_damage
    mov     edi, eax
    mov     esi, 20
    lea     rdx, [rip + n_du_d0]
    call    t16i_chk
    mov     rdi, rbx
    mov     esi, 999
    call    durability_repair
    mov     edi, eax
    mov     esi, 100
    lea     rdx, [rip + n_du_rp99]
    call    t16i_chk
    mov     rdi, rbx
    call    durability_is_broken
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_du_brk0b]
    call    t16i_chk
    mov     rdi, rbx
    mov     esi, 50
    call    durability_damage
    mov     rdi, rbx
    call    durability_reset
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_du_rst]
    call    t16i_chk
    mov     rdi, rbx
    call    durability_get_remaining
    mov     edi, eax
    mov     esi, 100
    lea     rdx, [rip + n_du_rem1]
    call    t16i_chk
    xor     edi, edi
    call    durability_reset
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_du_rn]
    call    t16i_chk
    xor     edi, edi
    call    durability_get_max
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_du_gn]
    call    t16i_chk
    xor     edi, edi
    call    durability_get_damage
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_du_gn]
    call    t16i_chk
    xor     edi, edi
    call    durability_get_remaining
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_du_gn2]
    call    t16i_chk
    xor     edi, edi
    mov     esi, 5
    call    durability_damage
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_du_dn]
    call    t16i_chk
    xor     edi, edi
    mov     esi, 5
    call    durability_repair
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_du_pn]
    call    t16i_chk
    xor     edi, edi
    call    durability_is_broken
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_du_bn]
    call    t16i_chk
    mov     rdi, rbx
    mov     esi, 30
    call    durability_damage
    mov     edi, 100
    call    durability_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    durability_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_du_cpn]
    call    t16i_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    durability_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_du_cp]
    call    t16i_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    durability_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_du_eq]
    call    t16i_chk
    mov     rdi, r12
    mov     esi, 10
    call    durability_damage
    mov     rdi, r12
    mov     rsi, rbx
    call    durability_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_du_eq0]
    call    t16i_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    durability_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_du_cp2]
    call    t16i_chk
    xor     edi, edi
    lea     rsi, [rip + s16i_buf]
    mov     edx, 24
    call    durability_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_du_sern]
    call    t16i_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16i_buf]
    mov     edx, 23
    call    durability_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_du_serc]
    call    t16i_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16i_buf]
    mov     edx, 24
    call    durability_serialize
    mov     edi, eax
    mov     esi, 24
    lea     rdx, [rip + n_du_ser]
    call    t16i_chk
    mov     edi, dword ptr [rip + s16i_buf]
    mov     esi, 0x31525544
    lea     rdx, [rip + n_du_serm]
    call    t16i_chk
    mov     edi, dword ptr [rip + s16i_buf + 4]
    mov     esi, 100
    lea     rdx, [rip + n_du_sermax]
    call    t16i_chk
    mov     edi, dword ptr [rip + s16i_buf + 8]
    mov     esi, 30
    lea     rdx, [rip + n_du_serdmg]
    call    t16i_chk
    mov     edi, dword ptr [rip + s16i_buf + 12]
    xor     esi, esi
    lea     rdx, [rip + n_du_serr]
    call    t16i_chk
    mov     edi, dword ptr [rip + s16i_buf + 16]
    xor     esi, esi
    lea     rdx, [rip + n_du_serr]
    call    t16i_chk
    mov     edi, dword ptr [rip + s16i_buf + 20]
    xor     esi, esi
    lea     rdx, [rip + n_du_serr]
    call    t16i_chk
    mov     edi, 100
    call    durability_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    durability_copy
    mov     dword ptr [r13 + 0], 0
    mov     rdi, r13
    lea     rsi, [rip + s16i_buf2]
    mov     edx, 24
    call    durability_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_du_serb1]
    call    t16i_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    durability_copy
    mov     dword ptr [r13 + 0], 100001
    mov     rdi, r13
    lea     rsi, [rip + s16i_buf2]
    mov     edx, 24
    call    durability_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_du_serb2]
    call    t16i_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    durability_copy
    mov     dword ptr [r13 + 4], 101
    mov     rdi, r13
    lea     rsi, [rip + s16i_buf2]
    mov     edx, 24
    call    durability_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_du_serb3]
    call    t16i_chk
    lea     rdi, [rip + s16i_buf]
    mov     esi, 23
    call    durability_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_du_den]
    call    t16i_chk
    lea     rdi, [rip + s16i_buf2]
    lea     rsi, [rip + s16i_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16i_buf2], 0x31525545
    lea     rdi, [rip + s16i_buf2]
    mov     esi, 24
    call    durability_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_du_dem]
    call    t16i_chk
    lea     rdi, [rip + s16i_buf]
    mov     esi, 24
    call    durability_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_du_de]
    call    t16i_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    durability_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_du_deeq]
    call    t16i_chk
    lea     rdi, [rip + s16i_buf2]
    lea     rsi, [rip + s16i_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16i_buf2 + 4], 0
    lea     rdi, [rip + s16i_buf2]
    mov     esi, 24
    call    durability_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_du_deb1]
    call    t16i_chk
    lea     rdi, [rip + s16i_buf2]
    lea     rsi, [rip + s16i_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16i_buf2 + 4], 100001
    lea     rdi, [rip + s16i_buf2]
    mov     esi, 24
    call    durability_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_du_deb2]
    call    t16i_chk
    lea     rdi, [rip + s16i_buf2]
    lea     rsi, [rip + s16i_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s16i_buf2 + 8], 101
    lea     rdi, [rip + s16i_buf2]
    mov     esi, 24
    call    durability_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_du_deb3]
    call    t16i_chk
    mov     rdi, rbx
    call    durability_clear
    mov     rdi, rbx
    call    durability_get_max
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_du_clr]
    call    t16i_chk
    mov     rdi, rbx
    call    durability_get_damage
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_du_clr]
    call    t16i_chk
    mov     rdi, rbx
    call    durability_get_remaining
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_du_clr]
    call    t16i_chk

# =============================== fall_damage ===============================
    call    fall_damage_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_fd_cre]
    call    t16i_chk
    mov     rdi, rbx
    call    fall_damage_get
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_d0]
    call    t16i_chk
    mov     rdi, rbx
    call    fall_damage_preview
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_pr0]
    call    t16i_chk
    mov     rdi, rbx
    mov     esi, 2
    call    fall_damage_add
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_fd_a2]
    call    t16i_chk
    mov     rdi, rbx
    call    fall_damage_preview
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_pr0b]
    call    t16i_chk
    mov     rdi, rbx
    mov     esi, 2
    call    fall_damage_add
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_fd_a4]
    call    t16i_chk
    mov     rdi, rbx
    call    fall_damage_preview
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_fd_pr1]
    call    t16i_chk
    mov     rdi, rbx
    call    fall_damage_land
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_fd_land]
    call    t16i_chk
    mov     rdi, rbx
    call    fall_damage_get
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_d0b]
    call    t16i_chk
    mov     rdi, rbx
    mov     esi, 1000
    call    fall_damage_add
    mov     edi, eax
    mov     esi, 1000
    lea     rdx, [rip + n_fd_a1000]
    call    t16i_chk
    mov     rdi, rbx
    call    fall_damage_preview
    mov     edi, eax
    mov     esi, 997
    lea     rdx, [rip + n_fd_pr997]
    call    t16i_chk
    mov     rdi, rbx
    mov     esi, 5
    call    fall_damage_add
    mov     edi, eax
    mov     esi, 1000
    lea     rdx, [rip + n_fd_clamp]
    call    t16i_chk
    mov     rdi, rbx
    call    fall_damage_land
    mov     edi, eax
    mov     esi, 997
    lea     rdx, [rip + n_fd_land997]
    call    t16i_chk
    mov     rdi, rbx
    mov     esi, -1
    call    fall_damage_add
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_fd_aneg]
    call    t16i_chk
    mov     rdi, rbx
    mov     esi, 1001
    call    fall_damage_add
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_fd_a1001]
    call    t16i_chk
    xor     edi, edi
    call    fall_damage_get
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_fd_gn]
    call    t16i_chk
    xor     edi, edi
    call    fall_damage_preview
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_fd_pn]
    call    t16i_chk
    xor     edi, edi
    call    fall_damage_land
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_fd_ln]
    call    t16i_chk
    xor     edi, edi
    call    fall_damage_reset
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_rn]
    call    t16i_chk
    xor     edi, edi
    mov     esi, 5
    call    fall_damage_add
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_fd_adn]
    call    t16i_chk
    mov     rdi, rbx
    mov     esi, 7
    call    fall_damage_add
    call    fall_damage_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    fall_damage_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_cpn]
    call    t16i_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    fall_damage_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_fd_cp]
    call    t16i_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    fall_damage_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_fd_eq]
    call    t16i_chk
    mov     rdi, r12
    mov     esi, 1
    call    fall_damage_add
    mov     rdi, r12
    mov     rsi, rbx
    call    fall_damage_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_eq0]
    call    t16i_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    fall_damage_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_fd_cp2]
    call    t16i_chk
    xor     edi, edi
    lea     rsi, [rip + s16i_buf]
    mov     edx, 16
    call    fall_damage_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_sern]
    call    t16i_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16i_buf]
    mov     edx, 15
    call    fall_damage_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_serc]
    call    t16i_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16i_buf]
    mov     edx, 16
    call    fall_damage_serialize
    mov     edi, eax
    mov     esi, 16
    lea     rdx, [rip + n_fd_ser]
    call    t16i_chk
    mov     edi, dword ptr [rip + s16i_buf]
    mov     esi, 0x314C4146
    lea     rdx, [rip + n_fd_serm]
    call    t16i_chk
    mov     edi, dword ptr [rip + s16i_buf + 4]
    mov     esi, 7
    lea     rdx, [rip + n_fd_serd]
    call    t16i_chk
    mov     edi, dword ptr [rip + s16i_buf + 8]
    xor     esi, esi
    lea     rdx, [rip + n_fd_serr]
    call    t16i_chk
    mov     edi, dword ptr [rip + s16i_buf + 12]
    xor     esi, esi
    lea     rdx, [rip + n_fd_serr]
    call    t16i_chk
    mov     dword ptr [rbx + 0], 1001
    mov     rdi, rbx
    lea     rsi, [rip + s16i_buf2]
    mov     edx, 16
    call    fall_damage_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_serb]
    call    t16i_chk
    mov     dword ptr [rbx + 0], 7
    lea     rdi, [rip + s16i_buf]
    mov     esi, 15
    call    fall_damage_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_fd_den]
    call    t16i_chk
    lea     rdi, [rip + s16i_buf2]
    lea     rsi, [rip + s16i_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16i_buf2], 0x314C4147
    lea     rdi, [rip + s16i_buf2]
    mov     esi, 16
    call    fall_damage_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_fd_dem]
    call    t16i_chk
    lea     rdi, [rip + s16i_buf]
    mov     esi, 16
    call    fall_damage_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_fd_de]
    call    t16i_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    fall_damage_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_fd_deeq]
    call    t16i_chk
    lea     rdi, [rip + s16i_buf2]
    lea     rsi, [rip + s16i_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16i_buf2 + 4], 1001
    lea     rdi, [rip + s16i_buf2]
    mov     esi, 16
    call    fall_damage_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_fd_deb]
    call    t16i_chk
    mov     rdi, rbx
    call    fall_damage_clear
    mov     rdi, rbx
    call    fall_damage_get
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_fd_clr]
    call    t16i_chk

# ================================ fire_tick ================================
    call    fire_tick_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ft_cre]
    call    t16i_chk
    mov     rdi, rbx
    call    fire_tick_get_burn_ticks
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ft_b0]
    call    t16i_chk
    mov     rdi, rbx
    call    fire_tick_is_burning
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ft_ib0]
    call    t16i_chk
    mov     rdi, rbx
    call    fire_tick_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ft_tk0]
    call    t16i_chk
    mov     rdi, rbx
    xor     esi, esi
    call    fire_tick_ignite
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ft_ig0]
    call    t16i_chk
    mov     rdi, rbx
    mov     esi, 1201
    call    fire_tick_ignite
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ft_ig1201]
    call    t16i_chk
    mov     rdi, rbx
    mov     esi, 20
    call    fire_tick_ignite
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ft_ig20]
    call    t16i_chk
    mov     rdi, rbx
    call    fire_tick_get_burn_ticks
    mov     edi, eax
    mov     esi, 20
    lea     rdx, [rip + n_ft_b20]
    call    t16i_chk
    mov     rdi, rbx
    mov     esi, 20
    call    fire_tick_ignite
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ft_ig20b]
    call    t16i_chk
    mov     rdi, rbx
    mov     esi, 10
    call    fire_tick_ignite
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ft_ig10]
    call    t16i_chk
    mov     rdi, rbx
    mov     esi, 30
    call    fire_tick_ignite
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ft_ig30]
    call    t16i_chk
    mov     rdi, rbx
    call    fire_tick_get_burn_ticks
    mov     edi, eax
    mov     esi, 30
    lea     rdx, [rip + n_ft_b30]
    call    t16i_chk
    mov     rdi, rbx
    call    fire_tick_tick
    mov     edi, eax
    mov     esi, 29
    lea     rdx, [rip + n_ft_tk29]
    call    t16i_chk
    mov     rdi, rbx
    call    fire_tick_extinguish
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ft_ex]
    call    t16i_chk
    mov     rdi, rbx
    call    fire_tick_get_burn_ticks
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ft_b0b]
    call    t16i_chk
    mov     rdi, rbx
    call    fire_tick_extinguish
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ft_ex0]
    call    t16i_chk
    mov     rdi, rbx
    call    fire_tick_is_burning
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ft_ib0b]
    call    t16i_chk
    xor     edi, edi
    call    fire_tick_get_burn_ticks
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_ft_gn]
    call    t16i_chk
    xor     edi, edi
    mov     esi, 5
    call    fire_tick_ignite
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ft_ign]
    call    t16i_chk
    xor     edi, edi
    call    fire_tick_extinguish
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ft_exn]
    call    t16i_chk
    xor     edi, edi
    call    fire_tick_tick
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_ft_tkn]
    call    t16i_chk
    xor     edi, edi
    call    fire_tick_is_burning
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ft_ibn]
    call    t16i_chk
    mov     rdi, rbx
    mov     esi, 15
    call    fire_tick_ignite
    call    fire_tick_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    fire_tick_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ft_cpn]
    call    t16i_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    fire_tick_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ft_cp]
    call    t16i_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    fire_tick_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ft_eq]
    call    t16i_chk
    mov     rdi, r12
    call    fire_tick_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    fire_tick_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ft_eq0]
    call    t16i_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    fire_tick_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ft_cp2]
    call    t16i_chk
    xor     edi, edi
    lea     rsi, [rip + s16i_buf]
    mov     edx, 16
    call    fire_tick_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ft_sern]
    call    t16i_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16i_buf]
    mov     edx, 15
    call    fire_tick_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ft_serc]
    call    t16i_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16i_buf]
    mov     edx, 16
    call    fire_tick_serialize
    mov     edi, eax
    mov     esi, 16
    lea     rdx, [rip + n_ft_ser]
    call    t16i_chk
    mov     edi, dword ptr [rip + s16i_buf]
    mov     esi, 0x31524946
    lea     rdx, [rip + n_ft_serm]
    call    t16i_chk
    mov     edi, dword ptr [rip + s16i_buf + 4]
    mov     esi, 15
    lea     rdx, [rip + n_ft_serb]
    call    t16i_chk
    mov     edi, dword ptr [rip + s16i_buf + 8]
    xor     esi, esi
    lea     rdx, [rip + n_ft_serr]
    call    t16i_chk
    mov     edi, dword ptr [rip + s16i_buf + 12]
    xor     esi, esi
    lea     rdx, [rip + n_ft_serr]
    call    t16i_chk
    mov     dword ptr [rbx + 0], 1201
    mov     rdi, rbx
    lea     rsi, [rip + s16i_buf2]
    mov     edx, 16
    call    fire_tick_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ft_serx]
    call    t16i_chk
    mov     dword ptr [rbx + 0], 15
    lea     rdi, [rip + s16i_buf]
    mov     esi, 15
    call    fire_tick_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ft_den]
    call    t16i_chk
    lea     rdi, [rip + s16i_buf2]
    lea     rsi, [rip + s16i_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16i_buf2], 0x31524947
    lea     rdi, [rip + s16i_buf2]
    mov     esi, 16
    call    fire_tick_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ft_dem]
    call    t16i_chk
    lea     rdi, [rip + s16i_buf]
    mov     esi, 16
    call    fire_tick_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ft_de]
    call    t16i_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    fire_tick_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_ft_deeq]
    call    t16i_chk
    lea     rdi, [rip + s16i_buf2]
    lea     rsi, [rip + s16i_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s16i_buf2 + 4], 1201
    lea     rdi, [rip + s16i_buf2]
    mov     esi, 16
    call    fire_tick_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_ft_deb]
    call    t16i_chk
    mov     rdi, rbx
    call    fire_tick_clear
    mov     rdi, rbx
    call    fire_tick_get_burn_ticks
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_ft_clr]
    call    t16i_chk

# ============================== lightning_bolt =============================
    mov     edi, -10
    mov     esi, 70
    mov     edx, 20
    mov     ecx, 1
    call    lightning_bolt_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_lb_cre]
    call    t16i_chk
    mov     edi, 0
    mov     esi, 0
    mov     edx, 0
    mov     ecx, 2
    call    lightning_bolt_create
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_lb_cr2]
    call    t16i_chk
    mov     rdi, rbx
    call    lightning_bolt_get_x
    mov     edi, eax
    mov     esi, -10
    lea     rdx, [rip + n_lb_x]
    call    t16i_chk
    mov     rdi, rbx
    call    lightning_bolt_get_y
    mov     edi, eax
    mov     esi, 70
    lea     rdx, [rip + n_lb_y]
    call    t16i_chk
    mov     rdi, rbx
    call    lightning_bolt_get_z
    mov     edi, eax
    mov     esi, 20
    lea     rdx, [rip + n_lb_z]
    call    t16i_chk
    mov     rdi, rbx
    call    lightning_bolt_get_life_ticks
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_lb_l2]
    call    t16i_chk
    mov     rdi, rbx
    call    lightning_bolt_is_visual_only
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_lb_v1]
    call    t16i_chk
    mov     rdi, rbx
    call    lightning_bolt_is_alive
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_lb_al1]
    call    t16i_chk
    mov     rdi, rbx
    call    lightning_bolt_tick
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_lb_tk1]
    call    t16i_chk
    mov     rdi, rbx
    call    lightning_bolt_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lb_tk0]
    call    t16i_chk
    mov     rdi, rbx
    call    lightning_bolt_is_alive
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lb_al0]
    call    t16i_chk
    mov     rdi, rbx
    call    lightning_bolt_tick
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lb_tk0b]
    call    t16i_chk
    xor     edi, edi
    call    lightning_bolt_get_x
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_lb_gn]
    call    t16i_chk
    xor     edi, edi
    call    lightning_bolt_get_y
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_lb_gn]
    call    t16i_chk
    xor     edi, edi
    call    lightning_bolt_get_z
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_lb_gn]
    call    t16i_chk
    xor     edi, edi
    call    lightning_bolt_get_life_ticks
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_lb_gn]
    call    t16i_chk
    xor     edi, edi
    call    lightning_bolt_is_visual_only
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lb_vn]
    call    t16i_chk
    xor     edi, edi
    call    lightning_bolt_tick
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_lb_tn]
    call    t16i_chk
    xor     edi, edi
    call    lightning_bolt_is_alive
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lb_an]
    call    t16i_chk
    mov     dword ptr [rbx + 12], 1
    mov     edi, -10
    mov     esi, 70
    mov     edx, 20
    mov     ecx, 1
    call    lightning_bolt_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    lightning_bolt_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lb_cpn]
    call    t16i_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    lightning_bolt_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_lb_cp]
    call    t16i_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    lightning_bolt_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_lb_eq]
    call    t16i_chk
    mov     rdi, r12
    call    lightning_bolt_tick
    mov     rdi, r12
    mov     rsi, rbx
    call    lightning_bolt_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lb_eq0]
    call    t16i_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    lightning_bolt_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_lb_cp2]
    call    t16i_chk
    xor     edi, edi
    lea     rsi, [rip + s16i_buf]
    mov     edx, 32
    call    lightning_bolt_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lb_sern]
    call    t16i_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16i_buf]
    mov     edx, 31
    call    lightning_bolt_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lb_serc]
    call    t16i_chk
    mov     rdi, rbx
    lea     rsi, [rip + s16i_buf]
    mov     edx, 32
    call    lightning_bolt_serialize
    mov     edi, eax
    mov     esi, 32
    lea     rdx, [rip + n_lb_ser]
    call    t16i_chk
    mov     edi, dword ptr [rip + s16i_buf]
    mov     esi, 0x3142544C
    lea     rdx, [rip + n_lb_serm]
    call    t16i_chk
    mov     edi, dword ptr [rip + s16i_buf + 4]
    mov     esi, -10
    lea     rdx, [rip + n_lb_serx]
    call    t16i_chk
    mov     edi, dword ptr [rip + s16i_buf + 8]
    mov     esi, 70
    lea     rdx, [rip + n_lb_sery]
    call    t16i_chk
    mov     edi, dword ptr [rip + s16i_buf + 12]
    mov     esi, 20
    lea     rdx, [rip + n_lb_serz]
    call    t16i_chk
    mov     edi, dword ptr [rip + s16i_buf + 16]
    mov     esi, 1
    lea     rdx, [rip + n_lb_serl]
    call    t16i_chk
    mov     edi, dword ptr [rip + s16i_buf + 20]
    mov     esi, 1
    lea     rdx, [rip + n_lb_serv]
    call    t16i_chk
    mov     edi, dword ptr [rip + s16i_buf + 24]
    xor     esi, esi
    lea     rdx, [rip + n_lb_serr]
    call    t16i_chk
    mov     edi, dword ptr [rip + s16i_buf + 28]
    xor     esi, esi
    lea     rdx, [rip + n_lb_serr]
    call    t16i_chk
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    call    lightning_bolt_create
    mov     r13, rax
    mov     rdi, r13
    mov     rsi, rbx
    call    lightning_bolt_copy
    mov     dword ptr [r13 + 12], 3
    mov     rdi, r13
    lea     rsi, [rip + s16i_buf2]
    mov     edx, 32
    call    lightning_bolt_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lb_serb1]
    call    t16i_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    lightning_bolt_copy
    mov     dword ptr [r13 + 16], 2
    mov     rdi, r13
    lea     rsi, [rip + s16i_buf2]
    mov     edx, 32
    call    lightning_bolt_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lb_serb2]
    call    t16i_chk
    lea     rdi, [rip + s16i_buf]
    mov     esi, 31
    call    lightning_bolt_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_lb_den]
    call    t16i_chk
    lea     rdi, [rip + s16i_buf2]
    lea     rsi, [rip + s16i_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16i_buf2], 0x3142544D
    lea     rdi, [rip + s16i_buf2]
    mov     esi, 32
    call    lightning_bolt_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_lb_dem]
    call    t16i_chk
    lea     rdi, [rip + s16i_buf]
    mov     esi, 32
    call    lightning_bolt_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_lb_de]
    call    t16i_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    lightning_bolt_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_lb_deeq]
    call    t16i_chk
    lea     rdi, [rip + s16i_buf2]
    lea     rsi, [rip + s16i_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16i_buf2 + 16], 3
    lea     rdi, [rip + s16i_buf2]
    mov     esi, 32
    call    lightning_bolt_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_lb_deb1]
    call    t16i_chk
    lea     rdi, [rip + s16i_buf2]
    lea     rsi, [rip + s16i_buf]
    mov     edx, 32
    call    rt_memcpy
    mov     dword ptr [rip + s16i_buf2 + 20], 2
    lea     rdi, [rip + s16i_buf2]
    mov     esi, 32
    call    lightning_bolt_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_lb_deb2]
    call    t16i_chk
    mov     rdi, rbx
    call    lightning_bolt_clear
    mov     rdi, rbx
    call    lightning_bolt_get_x
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lb_clr]
    call    t16i_chk
    mov     rdi, rbx
    call    lightning_bolt_get_life_ticks
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_lb_clr]
    call    t16i_chk

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
