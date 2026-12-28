.intel_syntax noprefix

.section .text
.global selftest26_main
.type selftest26_main, @function
selftest26_main:
    push rbx
    sub rsp, 8
    # ebs-1
    mov rdi, -1
    call ench_bookshelf_power
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l0]
    call rt_check_eq
    # ebs0
    mov rdi, 0
    call ench_bookshelf_power
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1]
    call rt_check_eq
    # ebs7
    mov rdi, 7
    call ench_bookshelf_power
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t26_l2]
    call rt_check_eq
    # ebs15
    mov rdi, 15
    call ench_bookshelf_power
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t26_l3]
    call rt_check_eq
    # ebs20
    mov rdi, 20
    call ench_bookshelf_power
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t26_l4]
    call rt_check_eq
    # elp-1
    mov rdi, -1
    call ench_lapis_cost
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l5]
    call rt_check_eq
    # elp0
    mov rdi, 0
    call ench_lapis_cost
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l6]
    call rt_check_eq
    # elp1
    mov rdi, 1
    call ench_lapis_cost
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l7]
    call rt_check_eq
    # elp2
    mov rdi, 2
    call ench_lapis_cost
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l8]
    call rt_check_eq
    # elp3
    mov rdi, 3
    call ench_lapis_cost
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l9]
    call rt_check_eq
    # ene-1
    mov rdi, -1
    call ench_xp_to_next
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l10]
    call rt_check_eq
    # ene0
    mov rdi, 0
    call ench_xp_to_next
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t26_l11]
    call rt_check_eq
    # ene15
    mov rdi, 15
    call ench_xp_to_next
    mov rdi, rax
    mov rsi, 37
    lea rdx, [rip + t26_l12]
    call rt_check_eq
    # ene16
    mov rdi, 16
    call ench_xp_to_next
    mov rdi, rax
    mov rsi, 42
    lea rdx, [rip + t26_l13]
    call rt_check_eq
    # ene30
    mov rdi, 30
    call ench_xp_to_next
    mov rdi, rax
    mov rsi, 112
    lea rdx, [rip + t26_l14]
    call rt_check_eq
    # ene31
    mov rdi, 31
    call ench_xp_to_next
    mov rdi, rax
    mov rsi, 121
    lea rdx, [rip + t26_l15]
    call rt_check_eq
    # exl0
    mov rdi, 0
    call ench_xp_to_level
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l16]
    call rt_check_eq
    # exl1
    mov rdi, 1
    call ench_xp_to_level
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t26_l17]
    call rt_check_eq
    # exl5
    mov rdi, 5
    call ench_xp_to_level
    mov rdi, rax
    mov rsi, 55
    lea rdx, [rip + t26_l18]
    call rt_check_eq
    # exl16
    mov rdi, 16
    call ench_xp_to_level
    mov rdi, rax
    mov rsi, 352
    lea rdx, [rip + t26_l19]
    call rt_check_eq
    # exl31
    mov rdi, 31
    call ench_xp_to_level
    mov rdi, rax
    mov rsi, 1507
    lea rdx, [rip + t26_l20]
    call rt_check_eq
    # exl32
    mov rdi, 32
    call ench_xp_to_level
    mov rdi, rax
    mov rsi, 1628
    lea rdx, [rip + t26_l21]
    call rt_check_eq
    # elf0
    mov rdi, 0
    call ench_level_from_xp
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l22]
    call rt_check_eq
    # elf6
    mov rdi, 6
    call ench_level_from_xp
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l23]
    call rt_check_eq
    # elf7
    mov rdi, 7
    call ench_level_from_xp
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l24]
    call rt_check_eq
    # elf55
    mov rdi, 55
    call ench_level_from_xp
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l25]
    call rt_check_eq
    # elf56
    mov rdi, 56
    call ench_level_from_xp
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l26]
    call rt_check_eq
    # elf352
    mov rdi, 352
    call ench_level_from_xp
    mov rdi, rax
    mov rsi, 16
    lea rdx, [rip + t26_l27]
    call rt_check_eq
    # elf1619
    mov rdi, 1619
    call ench_level_from_xp
    mov rdi, rax
    mov rsi, 31
    lea rdx, [rip + t26_l28]
    call rt_check_eq
    # elf1628
    mov rdi, 1628
    call ench_level_from_xp
    mov rdi, rax
    mov rsi, 32
    lea rdx, [rip + t26_l29]
    call rt_check_eq
    # etb0_0_0_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    mov rcx, 0
    call ench_table_level
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l30]
    call rt_check_eq
    # etb0_0_0_1
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    mov rcx, 1
    call ench_table_level
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l31]
    call rt_check_eq
    # etb0_0_0_2
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    mov rcx, 2
    call ench_table_level
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l32]
    call rt_check_eq
    # etb15_7_14_0
    mov rdi, 15
    mov rsi, 7
    mov rdx, 14
    mov rcx, 0
    call ench_table_level
    mov rdi, rax
    mov rsi, 9
    lea rdx, [rip + t26_l33]
    call rt_check_eq
    # etb15_7_14_1
    mov rdi, 15
    mov rsi, 7
    mov rdx, 14
    mov rcx, 1
    call ench_table_level
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t26_l34]
    call rt_check_eq
    # etb15_7_14_2
    mov rdi, 15
    mov rsi, 7
    mov rdx, 14
    mov rcx, 2
    call ench_table_level
    mov rdi, rax
    mov rsi, 30
    lea rdx, [rip + t26_l35]
    call rt_check_eq
    # etb8_5_3_2
    mov rdi, 8
    mov rsi, 5
    mov rdx, 3
    mov rcx, 2
    call ench_table_level
    mov rdi, rax
    mov rsi, 16
    lea rdx, [rip + t26_l36]
    call rt_check_eq
    # etb3_2_7_1
    mov rdi, 3
    mov rsi, 2
    mov rdx, 7
    mov rcx, 1
    call ench_table_level
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l37]
    call rt_check_eq
    # eie0
    mov rdi, 0
    call ench_item_enchantability
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t26_l38]
    call rt_check_eq
    # eie1
    mov rdi, 1
    call ench_item_enchantability
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l39]
    call rt_check_eq
    # eie2
    mov rdi, 2
    call ench_item_enchantability
    mov rdi, rax
    mov rsi, 14
    lea rdx, [rip + t26_l40]
    call rt_check_eq
    # eie3
    mov rdi, 3
    call ench_item_enchantability
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l41]
    call rt_check_eq
    # eie4
    mov rdi, 4
    call ench_item_enchantability
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t26_l42]
    call rt_check_eq
    # eie5
    mov rdi, 5
    call ench_item_enchantability
    mov rdi, rax
    mov rsi, 22
    lea rdx, [rip + t26_l43]
    call rt_check_eq
    # eie6
    mov rdi, 6
    call ench_item_enchantability
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t26_l44]
    call rt_check_eq
    # eie7
    mov rdi, 7
    call ench_item_enchantability
    mov rdi, rax
    mov rsi, 12
    lea rdx, [rip + t26_l45]
    call rt_check_eq
    # eie8
    mov rdi, 8
    call ench_item_enchantability
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t26_l46]
    call rt_check_eq
    # eie9
    mov rdi, 9
    call ench_item_enchantability
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l47]
    call rt_check_eq
    # eie10
    mov rdi, 10
    call ench_item_enchantability
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l48]
    call rt_check_eq
    # eml0_0_0_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    mov rcx, 0
    call ench_modified_level
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l49]
    call rt_check_eq
    # eml4_15_7_3
    mov rdi, 4
    mov rsi, 15
    mov rdx, 7
    mov rcx, 3
    call ench_modified_level
    mov rdi, rax
    mov rsi, 11
    lea rdx, [rip + t26_l50]
    call rt_check_eq
    # eml4_15_14_14
    mov rdi, 4
    mov rsi, 15
    mov rdx, 14
    mov rcx, 14
    call ench_modified_level
    mov rdi, rax
    mov rsi, 9
    lea rdx, [rip + t26_l51]
    call rt_check_eq
    # eml10_22_20_15
    mov rdi, 10
    mov rsi, 22
    mov rdx, 20
    mov rcx, 15
    call ench_modified_level
    mov rdi, rax
    mov rsi, 16
    lea rdx, [rip + t26_l52]
    call rt_check_eq
    # eml3_10_9_9
    mov rdi, 3
    mov rsi, 10
    mov rdx, 9
    mov rcx, 9
    call ench_modified_level
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l53]
    call rt_check_eq
    # emc10_1
    mov rdi, 10
    mov rsi, 1
    call ench_min_cost
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t26_l54]
    call rt_check_eq
    # emx10_1
    mov rdi, 10
    mov rsi, 1
    call ench_max_cost
    mov rdi, rax
    mov rsi, 150
    lea rdx, [rip + t26_l55]
    call rt_check_eq
    # emc10_2
    mov rdi, 10
    mov rsi, 2
    call ench_min_cost
    mov rdi, rax
    mov rsi, 120
    lea rdx, [rip + t26_l56]
    call rt_check_eq
    # emx10_2
    mov rdi, 10
    mov rsi, 2
    call ench_max_cost
    mov rdi, rax
    mov rsi, 170
    lea rdx, [rip + t26_l57]
    call rt_check_eq
    # emc5_3
    mov rdi, 5
    mov rsi, 3
    call ench_min_cost
    mov rdi, rax
    mov rsi, 90
    lea rdx, [rip + t26_l58]
    call rt_check_eq
    # emx5_3
    mov rdi, 5
    mov rsi, 3
    call ench_max_cost
    mov rdi, rax
    mov rsi, 140
    lea rdx, [rip + t26_l59]
    call rt_check_eq
    # emc0_1
    mov rdi, 0
    mov rsi, 1
    call ench_min_cost
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l60]
    call rt_check_eq
    # emx0_1
    mov rdi, 0
    mov rsi, 1
    call ench_max_cost
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l61]
    call rt_check_eq
    # emc10_0
    mov rdi, 10
    mov rsi, 0
    call ench_min_cost
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l62]
    call rt_check_eq
    # emx10_0
    mov rdi, 10
    mov rsi, 0
    call ench_max_cost
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l63]
    call rt_check_eq
    # eav10_10_1
    mov rdi, 10
    mov rsi, 10
    mov rdx, 1
    call ench_available
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l64]
    call rt_check_eq
    # eav0_10_1
    mov rdi, 0
    mov rsi, 10
    mov rdx, 1
    call ench_available
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l65]
    call rt_check_eq
    # eav60_10_1
    mov rdi, 60
    mov rsi, 10
    mov rdx, 1
    call ench_available
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l66]
    call rt_check_eq
    # eav61_10_1
    mov rdi, 61
    mov rsi, 10
    mov rdx, 1
    call ench_available
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l67]
    call rt_check_eq
    # eav65_5_2
    mov rdi, 65
    mov rsi, 5
    mov rdx, 2
    call ench_available
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l68]
    call rt_check_eq
    # eav66_5_2
    mov rdi, 66
    mov rsi, 5
    mov rdx, 2
    call ench_available
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l69]
    call rt_check_eq
    # epw10_9
    mov rdi, 10
    mov rsi, 9
    call ench_level_from_power
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l70]
    call rt_check_eq
    # epw10_10
    mov rdi, 10
    mov rsi, 10
    call ench_level_from_power
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l71]
    call rt_check_eq
    # epw10_55
    mov rdi, 10
    mov rsi, 55
    call ench_level_from_power
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l72]
    call rt_check_eq
    # epw10_60
    mov rdi, 10
    mov rsi, 60
    call ench_level_from_power
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l73]
    call rt_check_eq
    # epw5_100
    mov rdi, 5
    mov rsi, 100
    call ench_level_from_power
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l74]
    call rt_check_eq
    # epw0_100
    mov rdi, 0
    mov rsi, 100
    call ench_level_from_power
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l75]
    call rt_check_eq
    # emlvl0
    mov rdi, 0
    call ench_max_level
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l76]
    call rt_check_eq
    # emlvl1
    mov rdi, 1
    call ench_max_level
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l77]
    call rt_check_eq
    # emlvl2
    mov rdi, 2
    call ench_max_level
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l78]
    call rt_check_eq
    # emlvl3
    mov rdi, 3
    call ench_max_level
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l79]
    call rt_check_eq
    # emlvl4
    mov rdi, 4
    call ench_max_level
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l80]
    call rt_check_eq
    # emlvl5
    mov rdi, 5
    call ench_max_level
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l81]
    call rt_check_eq
    # emlvl6
    mov rdi, 6
    call ench_max_level
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l82]
    call rt_check_eq
    # emlvl7
    mov rdi, 7
    call ench_max_level
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l83]
    call rt_check_eq
    # emlvl8
    mov rdi, 8
    call ench_max_level
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l84]
    call rt_check_eq
    # emlvl9
    mov rdi, 9
    call ench_max_level
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l85]
    call rt_check_eq
    # emlvl10
    mov rdi, 10
    call ench_max_level
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l86]
    call rt_check_eq
    # emlvl11
    mov rdi, 11
    call ench_max_level
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l87]
    call rt_check_eq
    # emlvl12
    mov rdi, 12
    call ench_max_level
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l88]
    call rt_check_eq
    # emlvl13
    mov rdi, 13
    call ench_max_level
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l89]
    call rt_check_eq
    # emlvl14
    mov rdi, 14
    call ench_max_level
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l90]
    call rt_check_eq
    # emlvl15
    mov rdi, 15
    call ench_max_level
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l91]
    call rt_check_eq
    # emlvl16
    mov rdi, 16
    call ench_max_level
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l92]
    call rt_check_eq
    # emlvl17
    mov rdi, 17
    call ench_max_level
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l93]
    call rt_check_eq
    # emlvl18
    mov rdi, 18
    call ench_max_level
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l94]
    call rt_check_eq
    # emlvl19
    mov rdi, 19
    call ench_max_level
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l95]
    call rt_check_eq
    # emlvl20
    mov rdi, 20
    call ench_max_level
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l96]
    call rt_check_eq
    # emlvl21
    mov rdi, 21
    call ench_max_level
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l97]
    call rt_check_eq
    # emlvl22
    mov rdi, 22
    call ench_max_level
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l98]
    call rt_check_eq
    # emlvl23
    mov rdi, 23
    call ench_max_level
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l99]
    call rt_check_eq
    # emlvl24
    mov rdi, 24
    call ench_max_level
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l100]
    call rt_check_eq
    # emlvl25
    mov rdi, 25
    call ench_max_level
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l101]
    call rt_check_eq
    # emlvl26
    mov rdi, 26
    call ench_max_level
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l102]
    call rt_check_eq
    # emlvl27
    mov rdi, 27
    call ench_max_level
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l103]
    call rt_check_eq
    # emlvl28
    mov rdi, 28
    call ench_max_level
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l104]
    call rt_check_eq
    # emlvl29
    mov rdi, 29
    call ench_max_level
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l105]
    call rt_check_eq
    # emlvl30
    mov rdi, 30
    call ench_max_level
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l106]
    call rt_check_eq
    # emlvl31
    mov rdi, 31
    call ench_max_level
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l107]
    call rt_check_eq
    # emlvl32
    mov rdi, 32
    call ench_max_level
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l108]
    call rt_check_eq
    # emlvl33
    mov rdi, 33
    call ench_max_level
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l109]
    call rt_check_eq
    # emlvl34
    mov rdi, 34
    call ench_max_level
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l110]
    call rt_check_eq
    # emlvl35
    mov rdi, 35
    call ench_max_level
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l111]
    call rt_check_eq
    # emlvl36
    mov rdi, 36
    call ench_max_level
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l112]
    call rt_check_eq
    # emlvl37
    mov rdi, 37
    call ench_max_level
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l113]
    call rt_check_eq
    # emlvl38
    mov rdi, 38
    call ench_max_level
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l114]
    call rt_check_eq
    # emlvl39
    mov rdi, 39
    call ench_max_level
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l115]
    call rt_check_eq
    # emlvl40
    mov rdi, 40
    call ench_max_level
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l116]
    call rt_check_eq
    # emlvl41
    mov rdi, 41
    call ench_max_level
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l117]
    call rt_check_eq
    # emlvl42
    mov rdi, 42
    call ench_max_level
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l118]
    call rt_check_eq
    # emlvl43
    mov rdi, 43
    call ench_max_level
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l119]
    call rt_check_eq
    # erat0
    mov rdi, 0
    call ench_rarity
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l120]
    call rt_check_eq
    # erat1
    mov rdi, 1
    call ench_rarity
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l121]
    call rt_check_eq
    # erat2
    mov rdi, 2
    call ench_rarity
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l122]
    call rt_check_eq
    # erat3
    mov rdi, 3
    call ench_rarity
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l123]
    call rt_check_eq
    # erat4
    mov rdi, 4
    call ench_rarity
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l124]
    call rt_check_eq
    # erat5
    mov rdi, 5
    call ench_rarity
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l125]
    call rt_check_eq
    # erat6
    mov rdi, 6
    call ench_rarity
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l126]
    call rt_check_eq
    # erat7
    mov rdi, 7
    call ench_rarity
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l127]
    call rt_check_eq
    # erat8
    mov rdi, 8
    call ench_rarity
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l128]
    call rt_check_eq
    # erat9
    mov rdi, 9
    call ench_rarity
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l129]
    call rt_check_eq
    # erat10
    mov rdi, 10
    call ench_rarity
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l130]
    call rt_check_eq
    # erat11
    mov rdi, 11
    call ench_rarity
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l131]
    call rt_check_eq
    # erat12
    mov rdi, 12
    call ench_rarity
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l132]
    call rt_check_eq
    # erat13
    mov rdi, 13
    call ench_rarity
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l133]
    call rt_check_eq
    # erat14
    mov rdi, 14
    call ench_rarity
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l134]
    call rt_check_eq
    # erat15
    mov rdi, 15
    call ench_rarity
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l135]
    call rt_check_eq
    # erat16
    mov rdi, 16
    call ench_rarity
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l136]
    call rt_check_eq
    # erat17
    mov rdi, 17
    call ench_rarity
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l137]
    call rt_check_eq
    # erat18
    mov rdi, 18
    call ench_rarity
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l138]
    call rt_check_eq
    # erat19
    mov rdi, 19
    call ench_rarity
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l139]
    call rt_check_eq
    # erat20
    mov rdi, 20
    call ench_rarity
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l140]
    call rt_check_eq
    # erat21
    mov rdi, 21
    call ench_rarity
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l141]
    call rt_check_eq
    # erat22
    mov rdi, 22
    call ench_rarity
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l142]
    call rt_check_eq
    # erat23
    mov rdi, 23
    call ench_rarity
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l143]
    call rt_check_eq
    # erat24
    mov rdi, 24
    call ench_rarity
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l144]
    call rt_check_eq
    # erat25
    mov rdi, 25
    call ench_rarity
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l145]
    call rt_check_eq
    # erat26
    mov rdi, 26
    call ench_rarity
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l146]
    call rt_check_eq
    # erat27
    mov rdi, 27
    call ench_rarity
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l147]
    call rt_check_eq
    # erat28
    mov rdi, 28
    call ench_rarity
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l148]
    call rt_check_eq
    # erat29
    mov rdi, 29
    call ench_rarity
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l149]
    call rt_check_eq
    # erat30
    mov rdi, 30
    call ench_rarity
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l150]
    call rt_check_eq
    # erat31
    mov rdi, 31
    call ench_rarity
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l151]
    call rt_check_eq
    # erat32
    mov rdi, 32
    call ench_rarity
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l152]
    call rt_check_eq
    # erat33
    mov rdi, 33
    call ench_rarity
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l153]
    call rt_check_eq
    # erat34
    mov rdi, 34
    call ench_rarity
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l154]
    call rt_check_eq
    # erat35
    mov rdi, 35
    call ench_rarity
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l155]
    call rt_check_eq
    # erat36
    mov rdi, 36
    call ench_rarity
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l156]
    call rt_check_eq
    # erat37
    mov rdi, 37
    call ench_rarity
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l157]
    call rt_check_eq
    # erat38
    mov rdi, 38
    call ench_rarity
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l158]
    call rt_check_eq
    # erat39
    mov rdi, 39
    call ench_rarity
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l159]
    call rt_check_eq
    # erat40
    mov rdi, 40
    call ench_rarity
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l160]
    call rt_check_eq
    # erat41
    mov rdi, 41
    call ench_rarity
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l161]
    call rt_check_eq
    # erat42
    mov rdi, 42
    call ench_rarity
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l162]
    call rt_check_eq
    # erat43
    mov rdi, 43
    call ench_rarity
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l163]
    call rt_check_eq
    # etr0
    mov rdi, 0
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l164]
    call rt_check_eq
    # ecu0
    mov rdi, 0
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l165]
    call rt_check_eq
    # etr1
    mov rdi, 1
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l166]
    call rt_check_eq
    # ecu1
    mov rdi, 1
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l167]
    call rt_check_eq
    # etr2
    mov rdi, 2
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l168]
    call rt_check_eq
    # ecu2
    mov rdi, 2
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l169]
    call rt_check_eq
    # etr3
    mov rdi, 3
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l170]
    call rt_check_eq
    # ecu3
    mov rdi, 3
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l171]
    call rt_check_eq
    # etr4
    mov rdi, 4
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l172]
    call rt_check_eq
    # ecu4
    mov rdi, 4
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l173]
    call rt_check_eq
    # etr5
    mov rdi, 5
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l174]
    call rt_check_eq
    # ecu5
    mov rdi, 5
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l175]
    call rt_check_eq
    # etr6
    mov rdi, 6
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l176]
    call rt_check_eq
    # ecu6
    mov rdi, 6
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l177]
    call rt_check_eq
    # etr7
    mov rdi, 7
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l178]
    call rt_check_eq
    # ecu7
    mov rdi, 7
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l179]
    call rt_check_eq
    # etr8
    mov rdi, 8
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l180]
    call rt_check_eq
    # ecu8
    mov rdi, 8
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l181]
    call rt_check_eq
    # etr9
    mov rdi, 9
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l182]
    call rt_check_eq
    # ecu9
    mov rdi, 9
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l183]
    call rt_check_eq
    # etr10
    mov rdi, 10
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l184]
    call rt_check_eq
    # ecu10
    mov rdi, 10
    call ench_is_curse
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l185]
    call rt_check_eq
    # etr11
    mov rdi, 11
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l186]
    call rt_check_eq
    # ecu11
    mov rdi, 11
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l187]
    call rt_check_eq
    # etr12
    mov rdi, 12
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l188]
    call rt_check_eq
    # ecu12
    mov rdi, 12
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l189]
    call rt_check_eq
    # etr13
    mov rdi, 13
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l190]
    call rt_check_eq
    # ecu13
    mov rdi, 13
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l191]
    call rt_check_eq
    # etr14
    mov rdi, 14
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l192]
    call rt_check_eq
    # ecu14
    mov rdi, 14
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l193]
    call rt_check_eq
    # etr15
    mov rdi, 15
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l194]
    call rt_check_eq
    # ecu15
    mov rdi, 15
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l195]
    call rt_check_eq
    # etr16
    mov rdi, 16
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l196]
    call rt_check_eq
    # ecu16
    mov rdi, 16
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l197]
    call rt_check_eq
    # etr17
    mov rdi, 17
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l198]
    call rt_check_eq
    # ecu17
    mov rdi, 17
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l199]
    call rt_check_eq
    # etr18
    mov rdi, 18
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l200]
    call rt_check_eq
    # ecu18
    mov rdi, 18
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l201]
    call rt_check_eq
    # etr19
    mov rdi, 19
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l202]
    call rt_check_eq
    # ecu19
    mov rdi, 19
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l203]
    call rt_check_eq
    # etr20
    mov rdi, 20
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l204]
    call rt_check_eq
    # ecu20
    mov rdi, 20
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l205]
    call rt_check_eq
    # etr21
    mov rdi, 21
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l206]
    call rt_check_eq
    # ecu21
    mov rdi, 21
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l207]
    call rt_check_eq
    # etr22
    mov rdi, 22
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l208]
    call rt_check_eq
    # ecu22
    mov rdi, 22
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l209]
    call rt_check_eq
    # etr23
    mov rdi, 23
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l210]
    call rt_check_eq
    # ecu23
    mov rdi, 23
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l211]
    call rt_check_eq
    # etr24
    mov rdi, 24
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l212]
    call rt_check_eq
    # ecu24
    mov rdi, 24
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l213]
    call rt_check_eq
    # etr25
    mov rdi, 25
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l214]
    call rt_check_eq
    # ecu25
    mov rdi, 25
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l215]
    call rt_check_eq
    # etr26
    mov rdi, 26
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l216]
    call rt_check_eq
    # ecu26
    mov rdi, 26
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l217]
    call rt_check_eq
    # etr27
    mov rdi, 27
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l218]
    call rt_check_eq
    # ecu27
    mov rdi, 27
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l219]
    call rt_check_eq
    # etr28
    mov rdi, 28
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l220]
    call rt_check_eq
    # ecu28
    mov rdi, 28
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l221]
    call rt_check_eq
    # etr29
    mov rdi, 29
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l222]
    call rt_check_eq
    # ecu29
    mov rdi, 29
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l223]
    call rt_check_eq
    # etr30
    mov rdi, 30
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l224]
    call rt_check_eq
    # ecu30
    mov rdi, 30
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l225]
    call rt_check_eq
    # etr31
    mov rdi, 31
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l226]
    call rt_check_eq
    # ecu31
    mov rdi, 31
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l227]
    call rt_check_eq
    # etr32
    mov rdi, 32
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l228]
    call rt_check_eq
    # ecu32
    mov rdi, 32
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l229]
    call rt_check_eq
    # etr33
    mov rdi, 33
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l230]
    call rt_check_eq
    # ecu33
    mov rdi, 33
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l231]
    call rt_check_eq
    # etr34
    mov rdi, 34
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l232]
    call rt_check_eq
    # ecu34
    mov rdi, 34
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l233]
    call rt_check_eq
    # etr35
    mov rdi, 35
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l234]
    call rt_check_eq
    # ecu35
    mov rdi, 35
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l235]
    call rt_check_eq
    # etr36
    mov rdi, 36
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l236]
    call rt_check_eq
    # ecu36
    mov rdi, 36
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l237]
    call rt_check_eq
    # etr37
    mov rdi, 37
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l238]
    call rt_check_eq
    # ecu37
    mov rdi, 37
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l239]
    call rt_check_eq
    # etr38
    mov rdi, 38
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l240]
    call rt_check_eq
    # ecu38
    mov rdi, 38
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l241]
    call rt_check_eq
    # etr39
    mov rdi, 39
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l242]
    call rt_check_eq
    # ecu39
    mov rdi, 39
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l243]
    call rt_check_eq
    # etr40
    mov rdi, 40
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l244]
    call rt_check_eq
    # ecu40
    mov rdi, 40
    call ench_is_curse
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l245]
    call rt_check_eq
    # etr41
    mov rdi, 41
    call ench_is_treasure
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l246]
    call rt_check_eq
    # ecu41
    mov rdi, 41
    call ench_is_curse
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l247]
    call rt_check_eq
    # ecl2_2_1_5
    mov rdi, 2
    mov rsi, 2
    mov rdx, 1
    mov rcx, 5
    call ench_combine_level
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l248]
    call rt_check_eq
    # ecl2_3_1_5
    mov rdi, 2
    mov rsi, 3
    mov rdx, 1
    mov rcx, 5
    call ench_combine_level
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l249]
    call rt_check_eq
    # ecl2_3_0_5
    mov rdi, 2
    mov rsi, 3
    mov rdx, 0
    mov rcx, 5
    call ench_combine_level
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l250]
    call rt_check_eq
    # ecl5_5_1_5
    mov rdi, 5
    mov rsi, 5
    mov rdx, 1
    mov rcx, 5
    call ench_combine_level
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l251]
    call rt_check_eq
    # ecl4_4_1_3
    mov rdi, 4
    mov rsi, 4
    mov rdx, 1
    mov rcx, 3
    call ench_combine_level
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l252]
    call rt_check_eq
    # ecl0_3_0_5
    mov rdi, 0
    mov rsi, 3
    mov rdx, 0
    mov rcx, 5
    call ench_combine_level
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l253]
    call rt_check_eq
    # eac0_2
    mov rdi, 0
    mov rsi, 2
    call ench_anvil_cost
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l254]
    call rt_check_eq
    # eac3_1
    mov rdi, 3
    mov rsi, 1
    call ench_anvil_cost
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l255]
    call rt_check_eq
    # eac13_3
    mov rdi, 13
    mov rsi, 3
    call ench_anvil_cost
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l256]
    call rt_check_eq
    # eac6_1
    mov rdi, 6
    mov rsi, 1
    call ench_anvil_cost
    mov rdi, rax
    mov rsi, 8
    lea rdx, [rip + t26_l257]
    call rt_check_eq
    # eac40_1
    mov rdi, 40
    mov rsi, 1
    call ench_anvil_cost
    mov rdi, rax
    mov rsi, 8
    lea rdx, [rip + t26_l258]
    call rt_check_eq
    # eac0_0
    mov rdi, 0
    mov rsi, 0
    call ench_anvil_cost
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l259]
    call rt_check_eq
    # epp-1
    mov rdi, -1
    call ench_prior_work_penalty
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l260]
    call rt_check_eq
    # epp0
    mov rdi, 0
    call ench_prior_work_penalty
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l261]
    call rt_check_eq
    # epp1
    mov rdi, 1
    call ench_prior_work_penalty
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l262]
    call rt_check_eq
    # epp3
    mov rdi, 3
    call ench_prior_work_penalty
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t26_l263]
    call rt_check_eq
    # epp6
    mov rdi, 6
    call ench_prior_work_penalty
    mov rdi, rax
    mov rsi, 63
    lea rdx, [rip + t26_l264]
    call rt_check_eq
    # epp7
    mov rdi, 7
    call ench_prior_work_penalty
    mov rdi, rax
    mov rsi, 63
    lea rdx, [rip + t26_l265]
    call rt_check_eq
    # eat0_0_2_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 2
    mov rcx, 0
    call ench_total_anvil_cost
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l266]
    call rt_check_eq
    # eat3_13_3_1
    mov rdi, 3
    mov rsi, 13
    mov rdx, 3
    mov rcx, 1
    call ench_total_anvil_cost
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t26_l267]
    call rt_check_eq
    # eat10_6_2_3
    mov rdi, 10
    mov rsi, 6
    mov rdx, 2
    mov rcx, 3
    call ench_total_anvil_cost
    mov rdi, rax
    mov rsi, 33
    lea rdx, [rip + t26_l268]
    call rt_check_eq
    # eat30_13_5_2
    mov rdi, 30
    mov rsi, 13
    mov rdx, 5
    mov rcx, 2
    call ench_total_anvil_cost
    mov rdi, rax
    mov rsi, 38
    lea rdx, [rip + t26_l269]
    call rt_check_eq
    # eat25_13_5_2
    mov rdi, 25
    mov rsi, 13
    mov rdx, 5
    mov rcx, 2
    call ench_total_anvil_cost
    mov rdi, rax
    mov rsi, 33
    lea rdx, [rip + t26_l270]
    call rt_check_eq
    # ete39
    mov rdi, 39
    call ench_too_expensive
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l271]
    call rt_check_eq
    # ete40
    mov rdi, 40
    call ench_too_expensive
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l272]
    call rt_check_eq
    # ete50
    mov rdi, 50
    call ench_too_expensive
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l273]
    call rt_check_eq
    # erc1_2
    mov rdi, 1
    mov rsi, 2
    call ench_repair_cost
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l274]
    call rt_check_eq
    # erc3_2
    mov rdi, 3
    mov rsi, 2
    call ench_repair_cost
    mov rdi, rax
    mov rsi, 8
    lea rdx, [rip + t26_l275]
    call rt_check_eq
    # erc4_5
    mov rdi, 4
    mov rsi, 5
    call ench_repair_cost
    mov rdi, rax
    mov rsi, 22
    lea rdx, [rip + t26_l276]
    call rt_check_eq
    # erc0_3
    mov rdi, 0
    mov rsi, 3
    call ench_repair_cost
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l277]
    call rt_check_eq
    # erc2_0
    mov rdi, 2
    mov rsi, 0
    call ench_repair_cost
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l278]
    call rt_check_eq
    # erc9_1
    mov rdi, 9
    mov rsi, 1
    call ench_repair_cost
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t26_l279]
    call rt_check_eq
    # egx-1
    mov rdi, -1
    call ench_grindstone_xp
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l280]
    call rt_check_eq
    # egx0
    mov rdi, 0
    call ench_grindstone_xp
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l281]
    call rt_check_eq
    # egx3
    mov rdi, 3
    call ench_grindstone_xp
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l282]
    call rt_check_eq
    # epe2_0_0_0_0
    mov rdi, 2
    mov rsi, 0
    mov rdx, 0
    mov rcx, 0
    mov r8, 0
    call ench_protection_epf
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l283]
    call rt_check_eq
    # epe1_4_2_3_1
    mov rdi, 1
    mov rsi, 4
    mov rdx, 2
    mov rcx, 3
    mov r8, 1
    call ench_protection_epf
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l284]
    call rt_check_eq
    # epe1_4_2_3_2
    mov rdi, 1
    mov rsi, 4
    mov rdx, 2
    mov rcx, 3
    mov r8, 2
    call ench_protection_epf
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l285]
    call rt_check_eq
    # epe1_4_2_3_3
    mov rdi, 1
    mov rsi, 4
    mov rdx, 2
    mov rcx, 3
    mov r8, 3
    call ench_protection_epf
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l286]
    call rt_check_eq
    # epe0_0_0_0_5
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    mov rcx, 0
    mov r8, 5
    call ench_protection_epf
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l287]
    call rt_check_eq
    # epe-2_0_0_0_0
    mov rdi, -2
    mov rsi, 0
    mov rdx, 0
    mov rcx, 0
    mov r8, 0
    call ench_protection_epf
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l288]
    call rt_check_eq
    # epc-1
    mov rdi, -1
    call ench_protection_cap
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l289]
    call rt_check_eq
    # epc0
    mov rdi, 0
    call ench_protection_cap
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l290]
    call rt_check_eq
    # epc10
    mov rdi, 10
    call ench_protection_cap
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l291]
    call rt_check_eq
    # epc20
    mov rdi, 20
    call ench_protection_cap
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t26_l292]
    call rt_check_eq
    # epc25
    mov rdi, 25
    call ench_protection_cap
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t26_l293]
    call rt_check_eq
    # edp100_0
    mov rdi, 100
    mov rsi, 0
    call ench_damage_after_protection
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t26_l294]
    call rt_check_eq
    # edp100_5
    mov rdi, 100
    mov rsi, 5
    call ench_damage_after_protection
    mov rdi, rax
    mov rsi, 80
    lea rdx, [rip + t26_l295]
    call rt_check_eq
    # edp100_20
    mov rdi, 100
    mov rsi, 20
    call ench_damage_after_protection
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t26_l296]
    call rt_check_eq
    # edp100_30
    mov rdi, 100
    mov rsi, 30
    call ench_damage_after_protection
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t26_l297]
    call rt_check_eq
    # edp0_10
    mov rdi, 0
    mov rsi, 10
    call ench_damage_after_protection
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l298]
    call rt_check_eq
    # edp57_7
    mov rdi, 57
    mov rsi, 7
    call ench_damage_after_protection
    mov rdi, rax
    mov rsi, 41
    lea rdx, [rip + t26_l299]
    call rt_check_eq
    # ear20_8_10
    mov rdi, 20
    mov rsi, 8
    mov rdx, 10
    call ench_armor_damage_after
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l300]
    call rt_check_eq
    # ear20_0_10
    mov rdi, 20
    mov rsi, 0
    mov rdx, 10
    call ench_armor_damage_after
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l301]
    call rt_check_eq
    # ear10_4_6
    mov rdi, 10
    mov rsi, 4
    mov rdx, 6
    call ench_armor_damage_after
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l302]
    call rt_check_eq
    # ear30_20_50
    mov rdi, 30
    mov rsi, 20
    mov rdx, 50
    call ench_armor_damage_after
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l303]
    call rt_check_eq
    # ear0_5_7
    mov rdi, 0
    mov rsi, 5
    mov rdx, 7
    call ench_armor_damage_after
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t26_l304]
    call rt_check_eq
    # ear15_2_4
    mov rdi, 15
    mov rsi, 2
    mov rdx, 4
    call ench_armor_damage_after
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l305]
    call rt_check_eq
    # esh0
    mov rdi, 0
    call ench_sharpness_bonus10
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l306]
    call rt_check_eq
    # esh1
    mov rdi, 1
    call ench_sharpness_bonus10
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l307]
    call rt_check_eq
    # esh3
    mov rdi, 3
    call ench_sharpness_bonus10
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t26_l308]
    call rt_check_eq
    # esh5
    mov rdi, 5
    call ench_sharpness_bonus10
    mov rdi, rax
    mov rsi, 30
    lea rdx, [rip + t26_l309]
    call rt_check_eq
    # esm0
    mov rdi, 0
    call ench_smite_bonus10
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l310]
    call rt_check_eq
    # ebn0
    mov rdi, 0
    call ench_bane_bonus10
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l311]
    call rt_check_eq
    # esm1
    mov rdi, 1
    call ench_smite_bonus10
    mov rdi, rax
    mov rsi, 25
    lea rdx, [rip + t26_l312]
    call rt_check_eq
    # ebn1
    mov rdi, 1
    call ench_bane_bonus10
    mov rdi, rax
    mov rsi, 25
    lea rdx, [rip + t26_l313]
    call rt_check_eq
    # esm3
    mov rdi, 3
    call ench_smite_bonus10
    mov rdi, rax
    mov rsi, 75
    lea rdx, [rip + t26_l314]
    call rt_check_eq
    # ebn3
    mov rdi, 3
    call ench_bane_bonus10
    mov rdi, rax
    mov rsi, 75
    lea rdx, [rip + t26_l315]
    call rt_check_eq
    # esm5
    mov rdi, 5
    call ench_smite_bonus10
    mov rdi, rax
    mov rsi, 125
    lea rdx, [rip + t26_l316]
    call rt_check_eq
    # ebn5
    mov rdi, 5
    call ench_bane_bonus10
    mov rdi, rax
    mov rsi, 125
    lea rdx, [rip + t26_l317]
    call rt_check_eq
    # eeff0
    mov rdi, 0
    call ench_efficiency_bonus
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l318]
    call rt_check_eq
    # eeff1
    mov rdi, 1
    call ench_efficiency_bonus
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l319]
    call rt_check_eq
    # eeff5
    mov rdi, 5
    call ench_efficiency_bonus
    mov rdi, rax
    mov rsi, 26
    lea rdx, [rip + t26_l320]
    call rt_check_eq
    # eun3_0
    mov rdi, 3
    mov rsi, 0
    call ench_unbreaking_should_damage
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l321]
    call rt_check_eq
    # eun3_1
    mov rdi, 3
    mov rsi, 1
    call ench_unbreaking_should_damage
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l322]
    call rt_check_eq
    # eun0_1
    mov rdi, 0
    mov rsi, 1
    call ench_unbreaking_should_damage
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l323]
    call rt_check_eq
    # eun3_4
    mov rdi, 3
    mov rsi, 4
    call ench_unbreaking_should_damage
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l324]
    call rt_check_eq
    # eun3_7
    mov rdi, 3
    mov rsi, 7
    call ench_unbreaking_should_damage
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l325]
    call rt_check_eq
    # eun2_5
    mov rdi, 2
    mov rsi, 5
    call ench_unbreaking_should_damage
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l326]
    call rt_check_eq
    # ethc-1
    mov rdi, -1
    call ench_thorns_chance
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l327]
    call rt_check_eq
    # ethc0
    mov rdi, 0
    call ench_thorns_chance
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l328]
    call rt_check_eq
    # ethc1
    mov rdi, 1
    call ench_thorns_chance
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t26_l329]
    call rt_check_eq
    # ethc3
    mov rdi, 3
    call ench_thorns_chance
    mov rdi, rax
    mov rsi, 45
    lea rdx, [rip + t26_l330]
    call rt_check_eq
    # ethd1_0
    mov rdi, 1
    mov rsi, 0
    call ench_thorns_damage
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l331]
    call rt_check_eq
    # ethd1_14
    mov rdi, 1
    mov rsi, 14
    call ench_thorns_damage
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l332]
    call rt_check_eq
    # ethd2_0
    mov rdi, 2
    mov rsi, 0
    call ench_thorns_damage
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l333]
    call rt_check_eq
    # ethd2_1
    mov rdi, 2
    mov rsi, 1
    call ench_thorns_damage
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l334]
    call rt_check_eq
    # ethd2_29
    mov rdi, 2
    mov rsi, 29
    call ench_thorns_damage
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l335]
    call rt_check_eq
    # ethd2_30
    mov rdi, 2
    mov rsi, 30
    call ench_thorns_damage
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l336]
    call rt_check_eq
    # ethd0_0
    mov rdi, 0
    mov rsi, 0
    call ench_thorns_damage
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l337]
    call rt_check_eq
    # elo0_5
    mov rdi, 0
    mov rsi, 5
    call ench_looting_roll
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l338]
    call rt_check_eq
    # elo3_5
    mov rdi, 3
    mov rsi, 5
    call ench_looting_roll
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l339]
    call rt_check_eq
    # elo3_7
    mov rdi, 3
    mov rsi, 7
    call ench_looting_roll
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l340]
    call rt_check_eq
    # elo3_-1
    mov rdi, 3
    mov rsi, -1
    call ench_looting_roll
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l341]
    call rt_check_eq
    # elo2_100
    mov rdi, 2
    mov rsi, 100
    call ench_looting_roll
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l342]
    call rt_check_eq
    # efo3_0
    mov rdi, 3
    mov rsi, 0
    call ench_fortune_roll
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l343]
    call rt_check_eq
    # efo3_1
    mov rdi, 3
    mov rsi, 1
    call ench_fortune_roll
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l344]
    call rt_check_eq
    # efo3_2
    mov rdi, 3
    mov rsi, 2
    call ench_fortune_roll
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l345]
    call rt_check_eq
    # efo3_5
    mov rdi, 3
    mov rsi, 5
    call ench_fortune_roll
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l346]
    call rt_check_eq
    # efo3_6
    mov rdi, 3
    mov rsi, 6
    call ench_fortune_roll
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l347]
    call rt_check_eq
    # efo0_5
    mov rdi, 0
    mov rsi, 5
    call ench_fortune_roll
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l348]
    call rt_check_eq
    # ers2_0
    mov rdi, 2
    mov rsi, 0
    call ench_respiration_safe
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l349]
    call rt_check_eq
    # ers2_1
    mov rdi, 2
    mov rsi, 1
    call ench_respiration_safe
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l350]
    call rt_check_eq
    # ers2_2
    mov rdi, 2
    mov rsi, 2
    call ench_respiration_safe
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l351]
    call rt_check_eq
    # ers2_3
    mov rdi, 2
    mov rsi, 3
    call ench_respiration_safe
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l352]
    call rt_check_eq
    # ers0_1
    mov rdi, 0
    mov rsi, 1
    call ench_respiration_safe
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l353]
    call rt_check_eq
    # esw9_1
    mov rdi, 9
    mov rsi, 1
    call ench_swim_speed
    mov rdi, rax
    mov rsi, 12
    lea rdx, [rip + t26_l354]
    call rt_check_eq
    # esw9_2
    mov rdi, 9
    mov rsi, 2
    call ench_swim_speed
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t26_l355]
    call rt_check_eq
    # esw9_3
    mov rdi, 9
    mov rsi, 3
    call ench_swim_speed
    mov rdi, rax
    mov rsi, 18
    lea rdx, [rip + t26_l356]
    call rt_check_eq
    # esw0_2
    mov rdi, 0
    mov rsi, 2
    call ench_swim_speed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l357]
    call rt_check_eq
    # esw10_4
    mov rdi, 10
    mov rsi, 4
    call ench_swim_speed
    mov rdi, rax
    mov rsi, 23
    lea rdx, [rip + t26_l358]
    call rt_check_eq
    # ess-1
    mov rdi, -1
    call ench_swift_sneak_pct
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l359]
    call rt_check_eq
    # ess0
    mov rdi, 0
    call ench_swift_sneak_pct
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l360]
    call rt_check_eq
    # ess2
    mov rdi, 2
    call ench_swift_sneak_pct
    mov rdi, rax
    mov rsi, 30
    lea rdx, [rip + t26_l361]
    call rt_check_eq
    # efr-1
    mov rdi, -1
    call ench_frost_radius
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l362]
    call rt_check_eq
    # efr0
    mov rdi, 0
    call ench_frost_radius
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l363]
    call rt_check_eq
    # efr1
    mov rdi, 1
    call ench_frost_radius
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l364]
    call rt_check_eq
    # efr2
    mov rdi, 2
    call ench_frost_radius
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l365]
    call rt_check_eq
    # esob-1
    mov rdi, -1
    call ench_soul_speed_bonus
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l366]
    call rt_check_eq
    # esob0
    mov rdi, 0
    call ench_soul_speed_bonus
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l367]
    call rt_check_eq
    # esob2
    mov rdi, 2
    call ench_soul_speed_bonus
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l368]
    call rt_check_eq
    # efa-1
    mov rdi, -1
    call ench_fire_aspect_seconds
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l369]
    call rt_check_eq
    # efa0
    mov rdi, 0
    call ench_fire_aspect_seconds
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l370]
    call rt_check_eq
    # efa2
    mov rdi, 2
    call ench_fire_aspect_seconds
    mov rdi, rax
    mov rsi, 8
    lea rdx, [rip + t26_l371]
    call rt_check_eq
    # ekn-1
    mov rdi, -1
    call ench_knockback_bonus
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l372]
    call rt_check_eq
    # ekn0
    mov rdi, 0
    call ench_knockback_bonus
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l373]
    call rt_check_eq
    # ekn2
    mov rdi, 2
    call ench_knockback_bonus
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l374]
    call rt_check_eq
    # eswp0
    mov rdi, 0
    call ench_sweeping_pct
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l375]
    call rt_check_eq
    # eswp1
    mov rdi, 1
    call ench_sweeping_pct
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t26_l376]
    call rt_check_eq
    # eswp2
    mov rdi, 2
    call ench_sweeping_pct
    mov rdi, rax
    mov rsi, 66
    lea rdx, [rip + t26_l377]
    call rt_check_eq
    # eswp3
    mov rdi, 3
    call ench_sweeping_pct
    mov rdi, rax
    mov rsi, 75
    lea rdx, [rip + t26_l378]
    call rt_check_eq
    # epd10_0
    mov rdi, 10
    mov rsi, 0
    call ench_power_damage
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l379]
    call rt_check_eq
    # epd10_1
    mov rdi, 10
    mov rsi, 1
    call ench_power_damage
    mov rdi, rax
    mov rsi, 12
    lea rdx, [rip + t26_l380]
    call rt_check_eq
    # epd10_2
    mov rdi, 10
    mov rsi, 2
    call ench_power_damage
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t26_l381]
    call rt_check_eq
    # epd10_3
    mov rdi, 10
    mov rsi, 3
    call ench_power_damage
    mov rdi, rax
    mov rsi, 17
    lea rdx, [rip + t26_l382]
    call rt_check_eq
    # epd0_5
    mov rdi, 0
    mov rsi, 5
    call ench_power_damage
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l383]
    call rt_check_eq
    # epu-1
    mov rdi, -1
    call ench_punch_bonus
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l384]
    call rt_check_eq
    # epu0
    mov rdi, 0
    call ench_punch_bonus
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l385]
    call rt_check_eq
    # epu2
    mov rdi, 2
    call ench_punch_bonus
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l386]
    call rt_check_eq
    # els-1
    mov rdi, -1
    call ench_luck_of_sea_bonus
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l387]
    call rt_check_eq
    # els0
    mov rdi, 0
    call ench_luck_of_sea_bonus
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l388]
    call rt_check_eq
    # els3
    mov rdi, 3
    call ench_luck_of_sea_bonus
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t26_l389]
    call rt_check_eq
    # elur500_0
    mov rdi, 500
    mov rsi, 0
    call ench_lure_delay
    mov rdi, rax
    mov rsi, 500
    lea rdx, [rip + t26_l390]
    call rt_check_eq
    # elur500_2
    mov rdi, 500
    mov rsi, 2
    call ench_lure_delay
    mov rdi, rax
    mov rsi, 300
    lea rdx, [rip + t26_l391]
    call rt_check_eq
    # elur100_2
    mov rdi, 100
    mov rsi, 2
    call ench_lure_delay
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l392]
    call rt_check_eq
    # elur50_5
    mov rdi, 50
    mov rsi, 5
    call ench_lure_delay
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l393]
    call rt_check_eq
    # elur0_1
    mov rdi, 0
    mov rsi, 1
    call ench_lure_delay
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l394]
    call rt_check_eq
    # eim0_1
    mov rdi, 0
    mov rsi, 1
    call ench_impaling_damage10
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l395]
    call rt_check_eq
    # eim1_0
    mov rdi, 1
    mov rsi, 0
    call ench_impaling_damage10
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l396]
    call rt_check_eq
    # eim2_1
    mov rdi, 2
    mov rsi, 1
    call ench_impaling_damage10
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t26_l397]
    call rt_check_eq
    # eim3_0
    mov rdi, 3
    mov rsi, 0
    call ench_impaling_damage10
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l398]
    call rt_check_eq
    # eim5_1
    mov rdi, 5
    mov rsi, 1
    call ench_impaling_damage10
    mov rdi, rax
    mov rsi, 125
    lea rdx, [rip + t26_l399]
    call rt_check_eq
    # eqc-1
    mov rdi, -1
    call ench_quick_charge_ticks
    mov rdi, rax
    mov rsi, 25
    lea rdx, [rip + t26_l400]
    call rt_check_eq
    # eqc0
    mov rdi, 0
    call ench_quick_charge_ticks
    mov rdi, rax
    mov rsi, 25
    lea rdx, [rip + t26_l401]
    call rt_check_eq
    # eqc1
    mov rdi, 1
    call ench_quick_charge_ticks
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t26_l402]
    call rt_check_eq
    # eqc3
    mov rdi, 3
    call ench_quick_charge_ticks
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l403]
    call rt_check_eq
    # eqc5
    mov rdi, 5
    call ench_quick_charge_ticks
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l404]
    call rt_check_eq
    # epi-1
    mov rdi, -1
    call ench_piercing_cap
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l405]
    call rt_check_eq
    # epi0
    mov rdi, 0
    call ench_piercing_cap
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l406]
    call rt_check_eq
    # epi2
    mov rdi, 2
    call ench_piercing_cap
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l407]
    call rt_check_eq
    # epi4
    mov rdi, 4
    call ench_piercing_cap
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l408]
    call rt_check_eq
    # epi9
    mov rdi, 9
    call ench_piercing_cap
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l409]
    call rt_check_eq
    # eden-1
    mov rdi, -1
    call ench_density_bonus10
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l410]
    call rt_check_eq
    # eden0
    mov rdi, 0
    call ench_density_bonus10
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l411]
    call rt_check_eq
    # eden2
    mov rdi, 2
    call ench_density_bonus10
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l412]
    call rt_check_eq
    # ebr20_0
    mov rdi, 20
    mov rsi, 0
    call ench_breach_armor
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t26_l413]
    call rt_check_eq
    # ebr20_1
    mov rdi, 20
    mov rsi, 1
    call ench_breach_armor
    mov rdi, rax
    mov rsi, 17
    lea rdx, [rip + t26_l414]
    call rt_check_eq
    # ebr20_2
    mov rdi, 20
    mov rsi, 2
    call ench_breach_armor
    mov rdi, rax
    mov rsi, 14
    lea rdx, [rip + t26_l415]
    call rt_check_eq
    # ebr20_4
    mov rdi, 20
    mov rsi, 4
    call ench_breach_armor
    mov rdi, rax
    mov rsi, 8
    lea rdx, [rip + t26_l416]
    call rt_check_eq
    # ebr20_10
    mov rdi, 20
    mov rsi, 10
    call ench_breach_armor
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l417]
    call rt_check_eq
    # ebr0_1
    mov rdi, 0
    mov rsi, 1
    call ench_breach_armor
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l418]
    call rt_check_eq
    # ebr17_3
    mov rdi, 17
    mov rsi, 3
    call ench_breach_armor
    mov rdi, rax
    mov rsi, 9
    lea rdx, [rip + t26_l419]
    call rt_check_eq
    # erip10_0_1
    mov rdi, 10
    mov rsi, 0
    mov rdx, 1
    call ench_riptide_speed
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l420]
    call rt_check_eq
    # erip10_2_0
    mov rdi, 10
    mov rsi, 2
    mov rdx, 0
    call ench_riptide_speed
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l421]
    call rt_check_eq
    # erip10_2_1
    mov rdi, 10
    mov rsi, 2
    mov rdx, 1
    call ench_riptide_speed
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t26_l422]
    call rt_check_eq
    # erip10_3_1
    mov rdi, 10
    mov rsi, 3
    mov rdx, 1
    call ench_riptide_speed
    mov rdi, rax
    mov rsi, 25
    lea rdx, [rip + t26_l423]
    call rt_check_eq
    # erip0_2_1
    mov rdi, 0
    mov rsi, 2
    mov rdx, 1
    call ench_riptide_speed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l424]
    call rt_check_eq
    # ems0_5
    mov rdi, 0
    mov rsi, 5
    call ench_multishot_count
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l425]
    call rt_check_eq
    # ems1_5
    mov rdi, 1
    mov rsi, 5
    call ench_multishot_count
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t26_l426]
    call rt_check_eq
    # ems1_0
    mov rdi, 1
    mov rsi, 0
    call ench_multishot_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l427]
    call rt_check_eq
    # ems0_0
    mov rdi, 0
    mov rsi, 0
    call ench_multishot_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l428]
    call rt_check_eq
    # ems2_9
    mov rdi, 2
    mov rsi, 9
    call ench_multishot_count
    mov rdi, rax
    mov rsi, 11
    lea rdx, [rip + t26_l429]
    call rt_check_eq
    # epr-1
    mov rdi, -1
    call ench_protection_reduction
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l430]
    call rt_check_eq
    # epr0
    mov rdi, 0
    call ench_protection_reduction
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l431]
    call rt_check_eq
    # epr5
    mov rdi, 5
    call ench_protection_reduction
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t26_l432]
    call rt_check_eq
    # epr20
    mov rdi, 20
    call ench_protection_reduction
    mov rdi, rax
    mov rsi, 80
    lea rdx, [rip + t26_l433]
    call rt_check_eq
    # epr30
    mov rdi, 30
    call ench_protection_reduction
    mov rdi, rax
    mov rsi, 80
    lea rdx, [rip + t26_l434]
    call rt_check_eq
    # bv-1
    mov rdi, -1
    call brew_valid_potion
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l435]
    call rt_check_eq
    # bv0
    mov rdi, 0
    call brew_valid_potion
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l436]
    call rt_check_eq
    # bv21
    mov rdi, 21
    call brew_valid_potion
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l437]
    call rt_check_eq
    # bv22
    mov rdi, 22
    call brew_valid_potion
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l438]
    call rt_check_eq
    # bin2
    mov rdi, 2
    call brew_is_instant
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l439]
    call rt_check_eq
    # bin10
    mov rdi, 10
    call brew_is_instant
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l440]
    call rt_check_eq
    # bin11
    mov rdi, 11
    call brew_is_instant
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l441]
    call rt_check_eq
    # bin12
    mov rdi, 12
    call brew_is_instant
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l442]
    call rt_check_eq
    # bneg0
    mov rdi, 0
    call brew_is_negative
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l443]
    call rt_check_eq
    # bpos0
    mov rdi, 0
    call brew_is_positive
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l444]
    call rt_check_eq
    # bhas0
    mov rdi, 0
    call brew_has_effect
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l445]
    call rt_check_eq
    # bneg1
    mov rdi, 1
    call brew_is_negative
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l446]
    call rt_check_eq
    # bpos1
    mov rdi, 1
    call brew_is_positive
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l447]
    call rt_check_eq
    # bhas1
    mov rdi, 1
    call brew_has_effect
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l448]
    call rt_check_eq
    # bneg2
    mov rdi, 2
    call brew_is_negative
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l449]
    call rt_check_eq
    # bpos2
    mov rdi, 2
    call brew_is_positive
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l450]
    call rt_check_eq
    # bhas2
    mov rdi, 2
    call brew_has_effect
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l451]
    call rt_check_eq
    # bneg3
    mov rdi, 3
    call brew_is_negative
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l452]
    call rt_check_eq
    # bpos3
    mov rdi, 3
    call brew_is_positive
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l453]
    call rt_check_eq
    # bhas3
    mov rdi, 3
    call brew_has_effect
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l454]
    call rt_check_eq
    # bneg4
    mov rdi, 4
    call brew_is_negative
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l455]
    call rt_check_eq
    # bpos4
    mov rdi, 4
    call brew_is_positive
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l456]
    call rt_check_eq
    # bhas4
    mov rdi, 4
    call brew_has_effect
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l457]
    call rt_check_eq
    # bneg5
    mov rdi, 5
    call brew_is_negative
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l458]
    call rt_check_eq
    # bpos5
    mov rdi, 5
    call brew_is_positive
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l459]
    call rt_check_eq
    # bhas5
    mov rdi, 5
    call brew_has_effect
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l460]
    call rt_check_eq
    # bneg6
    mov rdi, 6
    call brew_is_negative
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l461]
    call rt_check_eq
    # bpos6
    mov rdi, 6
    call brew_is_positive
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l462]
    call rt_check_eq
    # bhas6
    mov rdi, 6
    call brew_has_effect
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l463]
    call rt_check_eq
    # bneg7
    mov rdi, 7
    call brew_is_negative
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l464]
    call rt_check_eq
    # bpos7
    mov rdi, 7
    call brew_is_positive
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l465]
    call rt_check_eq
    # bhas7
    mov rdi, 7
    call brew_has_effect
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l466]
    call rt_check_eq
    # bneg8
    mov rdi, 8
    call brew_is_negative
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l467]
    call rt_check_eq
    # bpos8
    mov rdi, 8
    call brew_is_positive
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l468]
    call rt_check_eq
    # bhas8
    mov rdi, 8
    call brew_has_effect
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l469]
    call rt_check_eq
    # bneg9
    mov rdi, 9
    call brew_is_negative
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l470]
    call rt_check_eq
    # bpos9
    mov rdi, 9
    call brew_is_positive
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l471]
    call rt_check_eq
    # bhas9
    mov rdi, 9
    call brew_has_effect
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l472]
    call rt_check_eq
    # bneg10
    mov rdi, 10
    call brew_is_negative
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l473]
    call rt_check_eq
    # bpos10
    mov rdi, 10
    call brew_is_positive
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l474]
    call rt_check_eq
    # bhas10
    mov rdi, 10
    call brew_has_effect
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l475]
    call rt_check_eq
    # bneg11
    mov rdi, 11
    call brew_is_negative
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l476]
    call rt_check_eq
    # bpos11
    mov rdi, 11
    call brew_is_positive
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l477]
    call rt_check_eq
    # bhas11
    mov rdi, 11
    call brew_has_effect
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l478]
    call rt_check_eq
    # bneg12
    mov rdi, 12
    call brew_is_negative
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l479]
    call rt_check_eq
    # bpos12
    mov rdi, 12
    call brew_is_positive
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l480]
    call rt_check_eq
    # bhas12
    mov rdi, 12
    call brew_has_effect
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l481]
    call rt_check_eq
    # bneg13
    mov rdi, 13
    call brew_is_negative
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l482]
    call rt_check_eq
    # bpos13
    mov rdi, 13
    call brew_is_positive
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l483]
    call rt_check_eq
    # bhas13
    mov rdi, 13
    call brew_has_effect
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l484]
    call rt_check_eq
    # bneg14
    mov rdi, 14
    call brew_is_negative
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l485]
    call rt_check_eq
    # bpos14
    mov rdi, 14
    call brew_is_positive
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l486]
    call rt_check_eq
    # bhas14
    mov rdi, 14
    call brew_has_effect
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l487]
    call rt_check_eq
    # bneg15
    mov rdi, 15
    call brew_is_negative
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l488]
    call rt_check_eq
    # bpos15
    mov rdi, 15
    call brew_is_positive
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l489]
    call rt_check_eq
    # bhas15
    mov rdi, 15
    call brew_has_effect
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l490]
    call rt_check_eq
    # bneg16
    mov rdi, 16
    call brew_is_negative
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l491]
    call rt_check_eq
    # bpos16
    mov rdi, 16
    call brew_is_positive
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l492]
    call rt_check_eq
    # bhas16
    mov rdi, 16
    call brew_has_effect
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l493]
    call rt_check_eq
    # bneg17
    mov rdi, 17
    call brew_is_negative
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l494]
    call rt_check_eq
    # bpos17
    mov rdi, 17
    call brew_is_positive
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l495]
    call rt_check_eq
    # bhas17
    mov rdi, 17
    call brew_has_effect
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l496]
    call rt_check_eq
    # bneg18
    mov rdi, 18
    call brew_is_negative
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l497]
    call rt_check_eq
    # bpos18
    mov rdi, 18
    call brew_is_positive
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l498]
    call rt_check_eq
    # bhas18
    mov rdi, 18
    call brew_has_effect
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l499]
    call rt_check_eq
    # bneg19
    mov rdi, 19
    call brew_is_negative
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l500]
    call rt_check_eq
    # bpos19
    mov rdi, 19
    call brew_is_positive
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l501]
    call rt_check_eq
    # bhas19
    mov rdi, 19
    call brew_has_effect
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l502]
    call rt_check_eq
    # bneg20
    mov rdi, 20
    call brew_is_negative
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l503]
    call rt_check_eq
    # bpos20
    mov rdi, 20
    call brew_is_positive
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l504]
    call rt_check_eq
    # bhas20
    mov rdi, 20
    call brew_has_effect
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l505]
    call rt_check_eq
    # bneg21
    mov rdi, 21
    call brew_is_negative
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l506]
    call rt_check_eq
    # bpos21
    mov rdi, 21
    call brew_is_positive
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l507]
    call rt_check_eq
    # bhas21
    mov rdi, 21
    call brew_has_effect
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l508]
    call rt_check_eq
    # bneg-1
    mov rdi, -1
    call brew_is_negative
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l509]
    call rt_check_eq
    # bpos-1
    mov rdi, -1
    call brew_is_positive
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l510]
    call rt_check_eq
    # bhas-1
    mov rdi, -1
    call brew_has_effect
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l511]
    call rt_check_eq
    # bdur0
    mov rdi, 0
    call brew_duration_ticks
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l512]
    call rt_check_eq
    # bdur1
    mov rdi, 1
    call brew_duration_ticks
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l513]
    call rt_check_eq
    # bdur2
    mov rdi, 2
    call brew_duration_ticks
    mov rdi, rax
    mov rsi, 3600
    lea rdx, [rip + t26_l514]
    call rt_check_eq
    # bdur3
    mov rdi, 3
    call brew_duration_ticks
    mov rdi, rax
    mov rsi, 3600
    lea rdx, [rip + t26_l515]
    call rt_check_eq
    # bdur4
    mov rdi, 4
    call brew_duration_ticks
    mov rdi, rax
    mov rsi, 3600
    lea rdx, [rip + t26_l516]
    call rt_check_eq
    # bdur5
    mov rdi, 5
    call brew_duration_ticks
    mov rdi, rax
    mov rsi, 3600
    lea rdx, [rip + t26_l517]
    call rt_check_eq
    # bdur6
    mov rdi, 6
    call brew_duration_ticks
    mov rdi, rax
    mov rsi, 3600
    lea rdx, [rip + t26_l518]
    call rt_check_eq
    # bdur7
    mov rdi, 7
    call brew_duration_ticks
    mov rdi, rax
    mov rsi, 1800
    lea rdx, [rip + t26_l519]
    call rt_check_eq
    # bdur8
    mov rdi, 8
    call brew_duration_ticks
    mov rdi, rax
    mov rsi, 400
    lea rdx, [rip + t26_l520]
    call rt_check_eq
    # bdur9
    mov rdi, 9
    call brew_duration_ticks
    mov rdi, rax
    mov rsi, 3600
    lea rdx, [rip + t26_l521]
    call rt_check_eq
    # bdur10
    mov rdi, 10
    call brew_duration_ticks
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l522]
    call rt_check_eq
    # bdur11
    mov rdi, 11
    call brew_duration_ticks
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l523]
    call rt_check_eq
    # bdur12
    mov rdi, 12
    call brew_duration_ticks
    mov rdi, rax
    mov rsi, 900
    lea rdx, [rip + t26_l524]
    call rt_check_eq
    # bdur13
    mov rdi, 13
    call brew_duration_ticks
    mov rdi, rax
    mov rsi, 900
    lea rdx, [rip + t26_l525]
    call rt_check_eq
    # bdur14
    mov rdi, 14
    call brew_duration_ticks
    mov rdi, rax
    mov rsi, 3600
    lea rdx, [rip + t26_l526]
    call rt_check_eq
    # bdur15
    mov rdi, 15
    call brew_duration_ticks
    mov rdi, rax
    mov rsi, 1800
    lea rdx, [rip + t26_l527]
    call rt_check_eq
    # bdur16
    mov rdi, 16
    call brew_duration_ticks
    mov rdi, rax
    mov rsi, 6000
    lea rdx, [rip + t26_l528]
    call rt_check_eq
    # bdur17
    mov rdi, 17
    call brew_duration_ticks
    mov rdi, rax
    mov rsi, 1800
    lea rdx, [rip + t26_l529]
    call rt_check_eq
    # bdur18
    mov rdi, 18
    call brew_duration_ticks
    mov rdi, rax
    mov rsi, 3600
    lea rdx, [rip + t26_l530]
    call rt_check_eq
    # bdur19
    mov rdi, 19
    call brew_duration_ticks
    mov rdi, rax
    mov rsi, 3600
    lea rdx, [rip + t26_l531]
    call rt_check_eq
    # bdur20
    mov rdi, 20
    call brew_duration_ticks
    mov rdi, rax
    mov rsi, 3600
    lea rdx, [rip + t26_l532]
    call rt_check_eq
    # bdur21
    mov rdi, 21
    call brew_duration_ticks
    mov rdi, rax
    mov rsi, 3600
    lea rdx, [rip + t26_l533]
    call rt_check_eq
    # bdur22
    mov rdi, 22
    call brew_duration_ticks
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l534]
    call rt_check_eq
    # bam0
    mov rdi, 0
    call brew_amplifier_max
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l535]
    call rt_check_eq
    # bam1
    mov rdi, 1
    call brew_amplifier_max
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l536]
    call rt_check_eq
    # bam2
    mov rdi, 2
    call brew_amplifier_max
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l537]
    call rt_check_eq
    # bam7
    mov rdi, 7
    call brew_amplifier_max
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l538]
    call rt_check_eq
    # bam10
    mov rdi, 10
    call brew_amplifier_max
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l539]
    call rt_check_eq
    # bam11
    mov rdi, 11
    call brew_amplifier_max
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l540]
    call rt_check_eq
    # bam22
    mov rdi, 22
    call brew_amplifier_max
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l541]
    call rt_check_eq
    # brd-1
    mov rdi, -1
    call brew_redstone_allowed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l542]
    call rt_check_eq
    # brd0
    mov rdi, 0
    call brew_redstone_allowed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l543]
    call rt_check_eq
    # brd1
    mov rdi, 1
    call brew_redstone_allowed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l544]
    call rt_check_eq
    # brd2
    mov rdi, 2
    call brew_redstone_allowed
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l545]
    call rt_check_eq
    # brd7
    mov rdi, 7
    call brew_redstone_allowed
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l546]
    call rt_check_eq
    # brd10
    mov rdi, 10
    call brew_redstone_allowed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l547]
    call rt_check_eq
    # brd11
    mov rdi, 11
    call brew_redstone_allowed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l548]
    call rt_check_eq
    # brd16
    mov rdi, 16
    call brew_redstone_allowed
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l549]
    call rt_check_eq
    # brd22
    mov rdi, 22
    call brew_redstone_allowed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l550]
    call rt_check_eq
    # bgl-1
    mov rdi, -1
    call brew_glowstone_allowed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l551]
    call rt_check_eq
    # bgl0
    mov rdi, 0
    call brew_glowstone_allowed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l552]
    call rt_check_eq
    # bgl1
    mov rdi, 1
    call brew_glowstone_allowed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l553]
    call rt_check_eq
    # bgl2
    mov rdi, 2
    call brew_glowstone_allowed
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l554]
    call rt_check_eq
    # bgl7
    mov rdi, 7
    call brew_glowstone_allowed
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l555]
    call rt_check_eq
    # bgl10
    mov rdi, 10
    call brew_glowstone_allowed
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l556]
    call rt_check_eq
    # bgl11
    mov rdi, 11
    call brew_glowstone_allowed
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l557]
    call rt_check_eq
    # bgl22
    mov rdi, 22
    call brew_glowstone_allowed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l558]
    call rt_check_eq
    # bar2_3600
    mov rdi, 2
    mov rsi, 3600
    call brew_apply_redstone
    mov rdi, rax
    mov rsi, 7200
    lea rdx, [rip + t26_l559]
    call rt_check_eq
    # bar10_1
    mov rdi, 10
    mov rsi, 1
    call brew_apply_redstone
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l560]
    call rt_check_eq
    # bar0_100
    mov rdi, 0
    mov rsi, 100
    call brew_apply_redstone
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t26_l561]
    call rt_check_eq
    # bar2_0
    mov rdi, 2
    mov rsi, 0
    call brew_apply_redstone
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l562]
    call rt_check_eq
    # bar7_1800
    mov rdi, 7
    mov rsi, 1800
    call brew_apply_redstone
    mov rdi, rax
    mov rsi, 3600
    lea rdx, [rip + t26_l563]
    call rt_check_eq
    # bar16_6000
    mov rdi, 16
    mov rsi, 6000
    call brew_apply_redstone
    mov rdi, rax
    mov rsi, 12000
    lea rdx, [rip + t26_l564]
    call rt_check_eq
    # bar-1_50
    mov rdi, -1
    mov rsi, 50
    call brew_apply_redstone
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t26_l565]
    call rt_check_eq
    # bag2_0
    mov rdi, 2
    mov rsi, 0
    call brew_apply_glowstone
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l566]
    call rt_check_eq
    # bag2_1
    mov rdi, 2
    mov rsi, 1
    call brew_apply_glowstone
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l567]
    call rt_check_eq
    # bag0_0
    mov rdi, 0
    mov rsi, 0
    call brew_apply_glowstone
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l568]
    call rt_check_eq
    # bag10_0
    mov rdi, 10
    mov rsi, 0
    call brew_apply_glowstone
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l569]
    call rt_check_eq
    # bag10_1
    mov rdi, 10
    mov rsi, 1
    call brew_apply_glowstone
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l570]
    call rt_check_eq
    # bag12_-1
    mov rdi, 12
    mov rsi, -1
    call brew_apply_glowstone
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l571]
    call rt_check_eq
    # bag2_-3
    mov rdi, 2
    mov rsi, -3
    call brew_apply_glowstone
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l572]
    call rt_check_eq
    # bag5_1
    mov rdi, 5
    mov rsi, 1
    call brew_apply_glowstone
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l573]
    call rt_check_eq
    # bdm2_1_0
    mov rdi, 2
    mov rsi, 1
    mov rdx, 0
    call brew_duration_mods
    mov rdi, rax
    mov rsi, 7200
    lea rdx, [rip + t26_l574]
    call rt_check_eq
    # bdm2_0_1
    mov rdi, 2
    mov rsi, 0
    mov rdx, 1
    call brew_duration_mods
    mov rdi, rax
    mov rsi, 1800
    lea rdx, [rip + t26_l575]
    call rt_check_eq
    # bdm8_0_1
    mov rdi, 8
    mov rsi, 0
    mov rdx, 1
    call brew_duration_mods
    mov rdi, rax
    mov rsi, 400
    lea rdx, [rip + t26_l576]
    call rt_check_eq
    # bdm10_1_0
    mov rdi, 10
    mov rsi, 1
    mov rdx, 0
    call brew_duration_mods
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l577]
    call rt_check_eq
    # bdm7_1_1
    mov rdi, 7
    mov rsi, 1
    mov rdx, 1
    call brew_duration_mods
    mov rdi, rax
    mov rsi, 1800
    lea rdx, [rip + t26_l578]
    call rt_check_eq
    # bdm0_1_0
    mov rdi, 0
    mov rsi, 1
    mov rdx, 0
    call brew_duration_mods
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l579]
    call rt_check_eq
    # bdm8_1_0
    mov rdi, 8
    mov rsi, 1
    mov rdx, 0
    call brew_duration_mods
    mov rdi, rax
    mov rsi, 800
    lea rdx, [rip + t26_l580]
    call rt_check_eq
    # bdm8_1_1
    mov rdi, 8
    mov rsi, 1
    mov rdx, 1
    call brew_duration_mods
    mov rdi, rax
    mov rsi, 400
    lea rdx, [rip + t26_l581]
    call rt_check_eq
    # bdm12_0_0
    mov rdi, 12
    mov rsi, 0
    mov rdx, 0
    call brew_duration_mods
    mov rdi, rax
    mov rsi, 900
    lea rdx, [rip + t26_l582]
    call rt_check_eq
    # bmd2_0_5
    mov rdi, 2
    mov rsi, 0
    mov rdx, 5
    call brew_amp_mods
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l583]
    call rt_check_eq
    # bmd2_0_-1
    mov rdi, 2
    mov rsi, 0
    mov rdx, -1
    call brew_amp_mods
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l584]
    call rt_check_eq
    # bmd2_1_0
    mov rdi, 2
    mov rsi, 1
    mov rdx, 0
    call brew_amp_mods
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l585]
    call rt_check_eq
    # bmd2_1_1
    mov rdi, 2
    mov rsi, 1
    mov rdx, 1
    call brew_amp_mods
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l586]
    call rt_check_eq
    # bmd10_1_0
    mov rdi, 10
    mov rsi, 1
    mov rdx, 0
    call brew_amp_mods
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l587]
    call rt_check_eq
    # bmd0_1_0
    mov rdi, 0
    mov rsi, 1
    mov rdx, 0
    call brew_amp_mods
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l588]
    call rt_check_eq
    # bmd16_0_0
    mov rdi, 16
    mov rsi, 0
    mov rdx, 0
    call brew_amp_mods
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l589]
    call rt_check_eq
    # bcor0
    mov rdi, 0
    call brew_corrupt
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l590]
    call rt_check_eq
    # bcor1
    mov rdi, 1
    call brew_corrupt
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l591]
    call rt_check_eq
    # bcor2
    mov rdi, 2
    call brew_corrupt
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l592]
    call rt_check_eq
    # bcor3
    mov rdi, 3
    call brew_corrupt
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l593]
    call rt_check_eq
    # bcor4
    mov rdi, 4
    call brew_corrupt
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t26_l594]
    call rt_check_eq
    # bcor5
    mov rdi, 5
    call brew_corrupt
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l595]
    call rt_check_eq
    # bcor6
    mov rdi, 6
    call brew_corrupt
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t26_l596]
    call rt_check_eq
    # bcor7
    mov rdi, 7
    call brew_corrupt
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t26_l597]
    call rt_check_eq
    # bcor8
    mov rdi, 8
    call brew_corrupt
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t26_l598]
    call rt_check_eq
    # bcor9
    mov rdi, 9
    call brew_corrupt
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l599]
    call rt_check_eq
    # bcor10
    mov rdi, 10
    call brew_corrupt
    mov rdi, rax
    mov rsi, 11
    lea rdx, [rip + t26_l600]
    call rt_check_eq
    # bcor11
    mov rdi, 11
    call brew_corrupt
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l601]
    call rt_check_eq
    # bcor12
    mov rdi, 12
    call brew_corrupt
    mov rdi, rax
    mov rsi, 11
    lea rdx, [rip + t26_l602]
    call rt_check_eq
    # bcor13
    mov rdi, 13
    call brew_corrupt
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l603]
    call rt_check_eq
    # bcor14
    mov rdi, 14
    call brew_corrupt
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t26_l604]
    call rt_check_eq
    # bcor15
    mov rdi, 15
    call brew_corrupt
    mov rdi, rax
    mov rsi, 14
    lea rdx, [rip + t26_l605]
    call rt_check_eq
    # bcor16
    mov rdi, 16
    call brew_corrupt
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l606]
    call rt_check_eq
    # bcor17
    mov rdi, 17
    call brew_corrupt
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l607]
    call rt_check_eq
    # bcb0
    mov rdi, 0
    call brew_is_corruptible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l608]
    call rt_check_eq
    # bcb2
    mov rdi, 2
    call brew_is_corruptible
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l609]
    call rt_check_eq
    # bcb5
    mov rdi, 5
    call brew_is_corruptible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l610]
    call rt_check_eq
    # bcb8
    mov rdi, 8
    call brew_is_corruptible
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l611]
    call rt_check_eq
    # bcb10
    mov rdi, 10
    call brew_is_corruptible
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l612]
    call rt_check_eq
    # bcb14
    mov rdi, 14
    call brew_is_corruptible
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l613]
    call rt_check_eq
    # bcb15
    mov rdi, 15
    call brew_is_corruptible
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l614]
    call rt_check_eq
    # brp0_0
    mov rdi, 0
    mov rsi, 0
    call brew_recipe_result
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l615]
    call rt_check_eq
    # brv0_0
    mov rdi, 0
    mov rsi, 0
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l616]
    call rt_check_eq
    # brc0_0
    mov rdi, 0
    mov rsi, 0
    call brew_result_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l617]
    call rt_check_eq
    # brp0_3
    mov rdi, 0
    mov rsi, 3
    call brew_recipe_result
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t26_l618]
    call rt_check_eq
    # brv0_3
    mov rdi, 0
    mov rsi, 3
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l619]
    call rt_check_eq
    # brc0_3
    mov rdi, 0
    mov rsi, 3
    call brew_result_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l620]
    call rt_check_eq
    # brp0_7
    mov rdi, 0
    mov rsi, 7
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l621]
    call rt_check_eq
    # brv0_7
    mov rdi, 0
    mov rsi, 7
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l622]
    call rt_check_eq
    # brc0_7
    mov rdi, 0
    mov rsi, 7
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l623]
    call rt_check_eq
    # brp0_16
    mov rdi, 0
    mov rsi, 16
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l624]
    call rt_check_eq
    # brv0_16
    mov rdi, 0
    mov rsi, 16
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l625]
    call rt_check_eq
    # brc0_16
    mov rdi, 0
    mov rsi, 16
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l626]
    call rt_check_eq
    # brp0_1
    mov rdi, 0
    mov rsi, 1
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l627]
    call rt_check_eq
    # brv0_1
    mov rdi, 0
    mov rsi, 1
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l628]
    call rt_check_eq
    # brc0_1
    mov rdi, 0
    mov rsi, 1
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l629]
    call rt_check_eq
    # brp1_0
    mov rdi, 1
    mov rsi, 0
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l630]
    call rt_check_eq
    # brv1_0
    mov rdi, 1
    mov rsi, 0
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l631]
    call rt_check_eq
    # brc1_0
    mov rdi, 1
    mov rsi, 0
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l632]
    call rt_check_eq
    # brp1_3
    mov rdi, 1
    mov rsi, 3
    call brew_recipe_result
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t26_l633]
    call rt_check_eq
    # brv1_3
    mov rdi, 1
    mov rsi, 3
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l634]
    call rt_check_eq
    # brc1_3
    mov rdi, 1
    mov rsi, 3
    call brew_result_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l635]
    call rt_check_eq
    # brp1_7
    mov rdi, 1
    mov rsi, 7
    call brew_recipe_result
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t26_l636]
    call rt_check_eq
    # brv1_7
    mov rdi, 1
    mov rsi, 7
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l637]
    call rt_check_eq
    # brc1_7
    mov rdi, 1
    mov rsi, 7
    call brew_result_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l638]
    call rt_check_eq
    # brp1_8
    mov rdi, 1
    mov rsi, 8
    call brew_recipe_result
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l639]
    call rt_check_eq
    # brv1_8
    mov rdi, 1
    mov rsi, 8
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l640]
    call rt_check_eq
    # brc1_8
    mov rdi, 1
    mov rsi, 8
    call brew_result_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l641]
    call rt_check_eq
    # brp1_9
    mov rdi, 1
    mov rsi, 9
    call brew_recipe_result
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l642]
    call rt_check_eq
    # brv1_9
    mov rdi, 1
    mov rsi, 9
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l643]
    call rt_check_eq
    # brc1_9
    mov rdi, 1
    mov rsi, 9
    call brew_result_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l644]
    call rt_check_eq
    # brp1_10
    mov rdi, 1
    mov rsi, 10
    call brew_recipe_result
    mov rdi, rax
    mov rsi, 12
    lea rdx, [rip + t26_l645]
    call rt_check_eq
    # brv1_10
    mov rdi, 1
    mov rsi, 10
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l646]
    call rt_check_eq
    # brc1_10
    mov rdi, 1
    mov rsi, 10
    call brew_result_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l647]
    call rt_check_eq
    # brp1_11
    mov rdi, 1
    mov rsi, 11
    call brew_recipe_result
    mov rdi, rax
    mov rsi, 13
    lea rdx, [rip + t26_l648]
    call rt_check_eq
    # brv1_11
    mov rdi, 1
    mov rsi, 11
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l649]
    call rt_check_eq
    # brc1_11
    mov rdi, 1
    mov rsi, 11
    call brew_result_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l650]
    call rt_check_eq
    # brp1_12
    mov rdi, 1
    mov rsi, 12
    call brew_recipe_result
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l651]
    call rt_check_eq
    # brv1_12
    mov rdi, 1
    mov rsi, 12
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l652]
    call rt_check_eq
    # brc1_12
    mov rdi, 1
    mov rsi, 12
    call brew_result_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l653]
    call rt_check_eq
    # brp1_13
    mov rdi, 1
    mov rsi, 13
    call brew_recipe_result
    mov rdi, rax
    mov rsi, 9
    lea rdx, [rip + t26_l654]
    call rt_check_eq
    # brv1_13
    mov rdi, 1
    mov rsi, 13
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l655]
    call rt_check_eq
    # brc1_13
    mov rdi, 1
    mov rsi, 13
    call brew_result_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l656]
    call rt_check_eq
    # brp1_14
    mov rdi, 1
    mov rsi, 14
    call brew_recipe_result
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l657]
    call rt_check_eq
    # brv1_14
    mov rdi, 1
    mov rsi, 14
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l658]
    call rt_check_eq
    # brc1_14
    mov rdi, 1
    mov rsi, 14
    call brew_result_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l659]
    call rt_check_eq
    # brp1_15
    mov rdi, 1
    mov rsi, 15
    call brew_recipe_result
    mov rdi, rax
    mov rsi, 8
    lea rdx, [rip + t26_l660]
    call rt_check_eq
    # brv1_15
    mov rdi, 1
    mov rsi, 15
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l661]
    call rt_check_eq
    # brc1_15
    mov rdi, 1
    mov rsi, 15
    call brew_result_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l662]
    call rt_check_eq
    # brp1_16
    mov rdi, 1
    mov rsi, 16
    call brew_recipe_result
    mov rdi, rax
    mov rsi, 17
    lea rdx, [rip + t26_l663]
    call rt_check_eq
    # brv1_16
    mov rdi, 1
    mov rsi, 16
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l664]
    call rt_check_eq
    # brc1_16
    mov rdi, 1
    mov rsi, 16
    call brew_result_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l665]
    call rt_check_eq
    # brp1_1
    mov rdi, 1
    mov rsi, 1
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l666]
    call rt_check_eq
    # brv1_1
    mov rdi, 1
    mov rsi, 1
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l667]
    call rt_check_eq
    # brc1_1
    mov rdi, 1
    mov rsi, 1
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l668]
    call rt_check_eq
    # brp2_0
    mov rdi, 2
    mov rsi, 0
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l669]
    call rt_check_eq
    # brv2_0
    mov rdi, 2
    mov rsi, 0
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l670]
    call rt_check_eq
    # brc2_0
    mov rdi, 2
    mov rsi, 0
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l671]
    call rt_check_eq
    # brp2_3
    mov rdi, 2
    mov rsi, 3
    call brew_recipe_result
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l672]
    call rt_check_eq
    # brv2_3
    mov rdi, 2
    mov rsi, 3
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l673]
    call rt_check_eq
    # brc2_3
    mov rdi, 2
    mov rsi, 3
    call brew_result_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l674]
    call rt_check_eq
    # brp2_7
    mov rdi, 2
    mov rsi, 7
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l675]
    call rt_check_eq
    # brv2_7
    mov rdi, 2
    mov rsi, 7
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l676]
    call rt_check_eq
    # brc2_7
    mov rdi, 2
    mov rsi, 7
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l677]
    call rt_check_eq
    # brp2_16
    mov rdi, 2
    mov rsi, 16
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l678]
    call rt_check_eq
    # brv2_16
    mov rdi, 2
    mov rsi, 16
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l679]
    call rt_check_eq
    # brc2_16
    mov rdi, 2
    mov rsi, 16
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l680]
    call rt_check_eq
    # brp2_1
    mov rdi, 2
    mov rsi, 1
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l681]
    call rt_check_eq
    # brv2_1
    mov rdi, 2
    mov rsi, 1
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l682]
    call rt_check_eq
    # brc2_1
    mov rdi, 2
    mov rsi, 1
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l683]
    call rt_check_eq
    # brp3_0
    mov rdi, 3
    mov rsi, 0
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l684]
    call rt_check_eq
    # brv3_0
    mov rdi, 3
    mov rsi, 0
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l685]
    call rt_check_eq
    # brc3_0
    mov rdi, 3
    mov rsi, 0
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l686]
    call rt_check_eq
    # brp3_3
    mov rdi, 3
    mov rsi, 3
    call brew_recipe_result
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l687]
    call rt_check_eq
    # brv3_3
    mov rdi, 3
    mov rsi, 3
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l688]
    call rt_check_eq
    # brc3_3
    mov rdi, 3
    mov rsi, 3
    call brew_result_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l689]
    call rt_check_eq
    # brp3_7
    mov rdi, 3
    mov rsi, 7
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l690]
    call rt_check_eq
    # brv3_7
    mov rdi, 3
    mov rsi, 7
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l691]
    call rt_check_eq
    # brc3_7
    mov rdi, 3
    mov rsi, 7
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l692]
    call rt_check_eq
    # brp3_16
    mov rdi, 3
    mov rsi, 16
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l693]
    call rt_check_eq
    # brv3_16
    mov rdi, 3
    mov rsi, 16
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l694]
    call rt_check_eq
    # brc3_16
    mov rdi, 3
    mov rsi, 16
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l695]
    call rt_check_eq
    # brp3_1
    mov rdi, 3
    mov rsi, 1
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l696]
    call rt_check_eq
    # brv3_1
    mov rdi, 3
    mov rsi, 1
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l697]
    call rt_check_eq
    # brc3_1
    mov rdi, 3
    mov rsi, 1
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l698]
    call rt_check_eq
    # brp4_0
    mov rdi, 4
    mov rsi, 0
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l699]
    call rt_check_eq
    # brv4_0
    mov rdi, 4
    mov rsi, 0
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l700]
    call rt_check_eq
    # brc4_0
    mov rdi, 4
    mov rsi, 0
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l701]
    call rt_check_eq
    # brp4_3
    mov rdi, 4
    mov rsi, 3
    call brew_recipe_result
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t26_l702]
    call rt_check_eq
    # brv4_3
    mov rdi, 4
    mov rsi, 3
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l703]
    call rt_check_eq
    # brc4_3
    mov rdi, 4
    mov rsi, 3
    call brew_result_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l704]
    call rt_check_eq
    # brp4_7
    mov rdi, 4
    mov rsi, 7
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l705]
    call rt_check_eq
    # brv4_7
    mov rdi, 4
    mov rsi, 7
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l706]
    call rt_check_eq
    # brc4_7
    mov rdi, 4
    mov rsi, 7
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l707]
    call rt_check_eq
    # brp4_16
    mov rdi, 4
    mov rsi, 16
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l708]
    call rt_check_eq
    # brv4_16
    mov rdi, 4
    mov rsi, 16
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l709]
    call rt_check_eq
    # brc4_16
    mov rdi, 4
    mov rsi, 16
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l710]
    call rt_check_eq
    # brp4_1
    mov rdi, 4
    mov rsi, 1
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l711]
    call rt_check_eq
    # brv4_1
    mov rdi, 4
    mov rsi, 1
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l712]
    call rt_check_eq
    # brc4_1
    mov rdi, 4
    mov rsi, 1
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l713]
    call rt_check_eq
    # brp5_0
    mov rdi, 5
    mov rsi, 0
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l714]
    call rt_check_eq
    # brv5_0
    mov rdi, 5
    mov rsi, 0
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l715]
    call rt_check_eq
    # brc5_0
    mov rdi, 5
    mov rsi, 0
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l716]
    call rt_check_eq
    # brp5_3
    mov rdi, 5
    mov rsi, 3
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l717]
    call rt_check_eq
    # brv5_3
    mov rdi, 5
    mov rsi, 3
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l718]
    call rt_check_eq
    # brc5_3
    mov rdi, 5
    mov rsi, 3
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l719]
    call rt_check_eq
    # brp5_7
    mov rdi, 5
    mov rsi, 7
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l720]
    call rt_check_eq
    # brv5_7
    mov rdi, 5
    mov rsi, 7
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l721]
    call rt_check_eq
    # brc5_7
    mov rdi, 5
    mov rsi, 7
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l722]
    call rt_check_eq
    # brp5_16
    mov rdi, 5
    mov rsi, 16
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l723]
    call rt_check_eq
    # brv5_16
    mov rdi, 5
    mov rsi, 16
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l724]
    call rt_check_eq
    # brc5_16
    mov rdi, 5
    mov rsi, 16
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l725]
    call rt_check_eq
    # brp5_1
    mov rdi, 5
    mov rsi, 1
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l726]
    call rt_check_eq
    # brv5_1
    mov rdi, 5
    mov rsi, 1
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l727]
    call rt_check_eq
    # brc5_1
    mov rdi, 5
    mov rsi, 1
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l728]
    call rt_check_eq
    # brp6_0
    mov rdi, 6
    mov rsi, 0
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l729]
    call rt_check_eq
    # brv6_0
    mov rdi, 6
    mov rsi, 0
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l730]
    call rt_check_eq
    # brc6_0
    mov rdi, 6
    mov rsi, 0
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l731]
    call rt_check_eq
    # brp6_3
    mov rdi, 6
    mov rsi, 3
    call brew_recipe_result
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t26_l732]
    call rt_check_eq
    # brv6_3
    mov rdi, 6
    mov rsi, 3
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l733]
    call rt_check_eq
    # brc6_3
    mov rdi, 6
    mov rsi, 3
    call brew_result_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l734]
    call rt_check_eq
    # brp6_7
    mov rdi, 6
    mov rsi, 7
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l735]
    call rt_check_eq
    # brv6_7
    mov rdi, 6
    mov rsi, 7
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l736]
    call rt_check_eq
    # brc6_7
    mov rdi, 6
    mov rsi, 7
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l737]
    call rt_check_eq
    # brp6_16
    mov rdi, 6
    mov rsi, 16
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l738]
    call rt_check_eq
    # brv6_16
    mov rdi, 6
    mov rsi, 16
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l739]
    call rt_check_eq
    # brc6_16
    mov rdi, 6
    mov rsi, 16
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l740]
    call rt_check_eq
    # brp6_1
    mov rdi, 6
    mov rsi, 1
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l741]
    call rt_check_eq
    # brv6_1
    mov rdi, 6
    mov rsi, 1
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l742]
    call rt_check_eq
    # brc6_1
    mov rdi, 6
    mov rsi, 1
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l743]
    call rt_check_eq
    # brp7_0
    mov rdi, 7
    mov rsi, 0
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l744]
    call rt_check_eq
    # brv7_0
    mov rdi, 7
    mov rsi, 0
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l745]
    call rt_check_eq
    # brc7_0
    mov rdi, 7
    mov rsi, 0
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l746]
    call rt_check_eq
    # brp7_3
    mov rdi, 7
    mov rsi, 3
    call brew_recipe_result
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t26_l747]
    call rt_check_eq
    # brv7_3
    mov rdi, 7
    mov rsi, 3
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l748]
    call rt_check_eq
    # brc7_3
    mov rdi, 7
    mov rsi, 3
    call brew_result_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l749]
    call rt_check_eq
    # brp7_7
    mov rdi, 7
    mov rsi, 7
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l750]
    call rt_check_eq
    # brv7_7
    mov rdi, 7
    mov rsi, 7
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l751]
    call rt_check_eq
    # brc7_7
    mov rdi, 7
    mov rsi, 7
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l752]
    call rt_check_eq
    # brp7_16
    mov rdi, 7
    mov rsi, 16
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l753]
    call rt_check_eq
    # brv7_16
    mov rdi, 7
    mov rsi, 16
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l754]
    call rt_check_eq
    # brc7_16
    mov rdi, 7
    mov rsi, 16
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l755]
    call rt_check_eq
    # brp7_1
    mov rdi, 7
    mov rsi, 1
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l756]
    call rt_check_eq
    # brv7_1
    mov rdi, 7
    mov rsi, 1
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l757]
    call rt_check_eq
    # brc7_1
    mov rdi, 7
    mov rsi, 1
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l758]
    call rt_check_eq
    # brp8_0
    mov rdi, 8
    mov rsi, 0
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l759]
    call rt_check_eq
    # brv8_0
    mov rdi, 8
    mov rsi, 0
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l760]
    call rt_check_eq
    # brc8_0
    mov rdi, 8
    mov rsi, 0
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l761]
    call rt_check_eq
    # brp8_3
    mov rdi, 8
    mov rsi, 3
    call brew_recipe_result
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t26_l762]
    call rt_check_eq
    # brv8_3
    mov rdi, 8
    mov rsi, 3
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l763]
    call rt_check_eq
    # brc8_3
    mov rdi, 8
    mov rsi, 3
    call brew_result_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l764]
    call rt_check_eq
    # brp8_7
    mov rdi, 8
    mov rsi, 7
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l765]
    call rt_check_eq
    # brv8_7
    mov rdi, 8
    mov rsi, 7
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l766]
    call rt_check_eq
    # brc8_7
    mov rdi, 8
    mov rsi, 7
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l767]
    call rt_check_eq
    # brp8_16
    mov rdi, 8
    mov rsi, 16
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l768]
    call rt_check_eq
    # brv8_16
    mov rdi, 8
    mov rsi, 16
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l769]
    call rt_check_eq
    # brc8_16
    mov rdi, 8
    mov rsi, 16
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l770]
    call rt_check_eq
    # brp8_1
    mov rdi, 8
    mov rsi, 1
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l771]
    call rt_check_eq
    # brv8_1
    mov rdi, 8
    mov rsi, 1
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l772]
    call rt_check_eq
    # brc8_1
    mov rdi, 8
    mov rsi, 1
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l773]
    call rt_check_eq
    # brp9_0
    mov rdi, 9
    mov rsi, 0
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l774]
    call rt_check_eq
    # brv9_0
    mov rdi, 9
    mov rsi, 0
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l775]
    call rt_check_eq
    # brc9_0
    mov rdi, 9
    mov rsi, 0
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l776]
    call rt_check_eq
    # brp9_3
    mov rdi, 9
    mov rsi, 3
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l777]
    call rt_check_eq
    # brv9_3
    mov rdi, 9
    mov rsi, 3
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l778]
    call rt_check_eq
    # brc9_3
    mov rdi, 9
    mov rsi, 3
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l779]
    call rt_check_eq
    # brp9_7
    mov rdi, 9
    mov rsi, 7
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l780]
    call rt_check_eq
    # brv9_7
    mov rdi, 9
    mov rsi, 7
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l781]
    call rt_check_eq
    # brc9_7
    mov rdi, 9
    mov rsi, 7
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l782]
    call rt_check_eq
    # brp9_16
    mov rdi, 9
    mov rsi, 16
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l783]
    call rt_check_eq
    # brv9_16
    mov rdi, 9
    mov rsi, 16
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l784]
    call rt_check_eq
    # brc9_16
    mov rdi, 9
    mov rsi, 16
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l785]
    call rt_check_eq
    # brp9_1
    mov rdi, 9
    mov rsi, 1
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l786]
    call rt_check_eq
    # brv9_1
    mov rdi, 9
    mov rsi, 1
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l787]
    call rt_check_eq
    # brc9_1
    mov rdi, 9
    mov rsi, 1
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l788]
    call rt_check_eq
    # brp10_0
    mov rdi, 10
    mov rsi, 0
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l789]
    call rt_check_eq
    # brv10_0
    mov rdi, 10
    mov rsi, 0
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l790]
    call rt_check_eq
    # brc10_0
    mov rdi, 10
    mov rsi, 0
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l791]
    call rt_check_eq
    # brp10_3
    mov rdi, 10
    mov rsi, 3
    call brew_recipe_result
    mov rdi, rax
    mov rsi, 11
    lea rdx, [rip + t26_l792]
    call rt_check_eq
    # brv10_3
    mov rdi, 10
    mov rsi, 3
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l793]
    call rt_check_eq
    # brc10_3
    mov rdi, 10
    mov rsi, 3
    call brew_result_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l794]
    call rt_check_eq
    # brp10_7
    mov rdi, 10
    mov rsi, 7
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l795]
    call rt_check_eq
    # brv10_7
    mov rdi, 10
    mov rsi, 7
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l796]
    call rt_check_eq
    # brc10_7
    mov rdi, 10
    mov rsi, 7
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l797]
    call rt_check_eq
    # brp10_16
    mov rdi, 10
    mov rsi, 16
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l798]
    call rt_check_eq
    # brv10_16
    mov rdi, 10
    mov rsi, 16
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l799]
    call rt_check_eq
    # brc10_16
    mov rdi, 10
    mov rsi, 16
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l800]
    call rt_check_eq
    # brp10_1
    mov rdi, 10
    mov rsi, 1
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l801]
    call rt_check_eq
    # brv10_1
    mov rdi, 10
    mov rsi, 1
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l802]
    call rt_check_eq
    # brc10_1
    mov rdi, 10
    mov rsi, 1
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l803]
    call rt_check_eq
    # brp11_0
    mov rdi, 11
    mov rsi, 0
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l804]
    call rt_check_eq
    # brv11_0
    mov rdi, 11
    mov rsi, 0
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l805]
    call rt_check_eq
    # brc11_0
    mov rdi, 11
    mov rsi, 0
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l806]
    call rt_check_eq
    # brp11_3
    mov rdi, 11
    mov rsi, 3
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l807]
    call rt_check_eq
    # brv11_3
    mov rdi, 11
    mov rsi, 3
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l808]
    call rt_check_eq
    # brc11_3
    mov rdi, 11
    mov rsi, 3
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l809]
    call rt_check_eq
    # brp11_7
    mov rdi, 11
    mov rsi, 7
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l810]
    call rt_check_eq
    # brv11_7
    mov rdi, 11
    mov rsi, 7
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l811]
    call rt_check_eq
    # brc11_7
    mov rdi, 11
    mov rsi, 7
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l812]
    call rt_check_eq
    # brp11_16
    mov rdi, 11
    mov rsi, 16
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l813]
    call rt_check_eq
    # brv11_16
    mov rdi, 11
    mov rsi, 16
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l814]
    call rt_check_eq
    # brc11_16
    mov rdi, 11
    mov rsi, 16
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l815]
    call rt_check_eq
    # brp11_1
    mov rdi, 11
    mov rsi, 1
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l816]
    call rt_check_eq
    # brv11_1
    mov rdi, 11
    mov rsi, 1
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l817]
    call rt_check_eq
    # brc11_1
    mov rdi, 11
    mov rsi, 1
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l818]
    call rt_check_eq
    # brp12_0
    mov rdi, 12
    mov rsi, 0
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l819]
    call rt_check_eq
    # brv12_0
    mov rdi, 12
    mov rsi, 0
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l820]
    call rt_check_eq
    # brc12_0
    mov rdi, 12
    mov rsi, 0
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l821]
    call rt_check_eq
    # brp12_3
    mov rdi, 12
    mov rsi, 3
    call brew_recipe_result
    mov rdi, rax
    mov rsi, 11
    lea rdx, [rip + t26_l822]
    call rt_check_eq
    # brv12_3
    mov rdi, 12
    mov rsi, 3
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l823]
    call rt_check_eq
    # brc12_3
    mov rdi, 12
    mov rsi, 3
    call brew_result_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l824]
    call rt_check_eq
    # brp12_7
    mov rdi, 12
    mov rsi, 7
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l825]
    call rt_check_eq
    # brv12_7
    mov rdi, 12
    mov rsi, 7
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l826]
    call rt_check_eq
    # brc12_7
    mov rdi, 12
    mov rsi, 7
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l827]
    call rt_check_eq
    # brp12_16
    mov rdi, 12
    mov rsi, 16
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l828]
    call rt_check_eq
    # brv12_16
    mov rdi, 12
    mov rsi, 16
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l829]
    call rt_check_eq
    # brc12_16
    mov rdi, 12
    mov rsi, 16
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l830]
    call rt_check_eq
    # brp12_1
    mov rdi, 12
    mov rsi, 1
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l831]
    call rt_check_eq
    # brv12_1
    mov rdi, 12
    mov rsi, 1
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l832]
    call rt_check_eq
    # brc12_1
    mov rdi, 12
    mov rsi, 1
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l833]
    call rt_check_eq
    # brp13_0
    mov rdi, 13
    mov rsi, 0
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l834]
    call rt_check_eq
    # brv13_0
    mov rdi, 13
    mov rsi, 0
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l835]
    call rt_check_eq
    # brc13_0
    mov rdi, 13
    mov rsi, 0
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l836]
    call rt_check_eq
    # brp13_3
    mov rdi, 13
    mov rsi, 3
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l837]
    call rt_check_eq
    # brv13_3
    mov rdi, 13
    mov rsi, 3
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l838]
    call rt_check_eq
    # brc13_3
    mov rdi, 13
    mov rsi, 3
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l839]
    call rt_check_eq
    # brp13_7
    mov rdi, 13
    mov rsi, 7
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l840]
    call rt_check_eq
    # brv13_7
    mov rdi, 13
    mov rsi, 7
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l841]
    call rt_check_eq
    # brc13_7
    mov rdi, 13
    mov rsi, 7
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l842]
    call rt_check_eq
    # brp13_16
    mov rdi, 13
    mov rsi, 16
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l843]
    call rt_check_eq
    # brv13_16
    mov rdi, 13
    mov rsi, 16
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l844]
    call rt_check_eq
    # brc13_16
    mov rdi, 13
    mov rsi, 16
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l845]
    call rt_check_eq
    # brp13_1
    mov rdi, 13
    mov rsi, 1
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l846]
    call rt_check_eq
    # brv13_1
    mov rdi, 13
    mov rsi, 1
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l847]
    call rt_check_eq
    # brc13_1
    mov rdi, 13
    mov rsi, 1
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l848]
    call rt_check_eq
    # brp14_0
    mov rdi, 14
    mov rsi, 0
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l849]
    call rt_check_eq
    # brv14_0
    mov rdi, 14
    mov rsi, 0
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l850]
    call rt_check_eq
    # brc14_0
    mov rdi, 14
    mov rsi, 0
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l851]
    call rt_check_eq
    # brp14_3
    mov rdi, 14
    mov rsi, 3
    call brew_recipe_result
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t26_l852]
    call rt_check_eq
    # brv14_3
    mov rdi, 14
    mov rsi, 3
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l853]
    call rt_check_eq
    # brc14_3
    mov rdi, 14
    mov rsi, 3
    call brew_result_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l854]
    call rt_check_eq
    # brp14_7
    mov rdi, 14
    mov rsi, 7
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l855]
    call rt_check_eq
    # brv14_7
    mov rdi, 14
    mov rsi, 7
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l856]
    call rt_check_eq
    # brc14_7
    mov rdi, 14
    mov rsi, 7
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l857]
    call rt_check_eq
    # brp14_16
    mov rdi, 14
    mov rsi, 16
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l858]
    call rt_check_eq
    # brv14_16
    mov rdi, 14
    mov rsi, 16
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l859]
    call rt_check_eq
    # brc14_16
    mov rdi, 14
    mov rsi, 16
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l860]
    call rt_check_eq
    # brp14_1
    mov rdi, 14
    mov rsi, 1
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l861]
    call rt_check_eq
    # brv14_1
    mov rdi, 14
    mov rsi, 1
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l862]
    call rt_check_eq
    # brc14_1
    mov rdi, 14
    mov rsi, 1
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l863]
    call rt_check_eq
    # brp15_0
    mov rdi, 15
    mov rsi, 0
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l864]
    call rt_check_eq
    # brv15_0
    mov rdi, 15
    mov rsi, 0
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l865]
    call rt_check_eq
    # brc15_0
    mov rdi, 15
    mov rsi, 0
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l866]
    call rt_check_eq
    # brp15_3
    mov rdi, 15
    mov rsi, 3
    call brew_recipe_result
    mov rdi, rax
    mov rsi, 14
    lea rdx, [rip + t26_l867]
    call rt_check_eq
    # brv15_3
    mov rdi, 15
    mov rsi, 3
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l868]
    call rt_check_eq
    # brc15_3
    mov rdi, 15
    mov rsi, 3
    call brew_result_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l869]
    call rt_check_eq
    # brp15_7
    mov rdi, 15
    mov rsi, 7
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l870]
    call rt_check_eq
    # brv15_7
    mov rdi, 15
    mov rsi, 7
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l871]
    call rt_check_eq
    # brc15_7
    mov rdi, 15
    mov rsi, 7
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l872]
    call rt_check_eq
    # brp15_16
    mov rdi, 15
    mov rsi, 16
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l873]
    call rt_check_eq
    # brv15_16
    mov rdi, 15
    mov rsi, 16
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l874]
    call rt_check_eq
    # brc15_16
    mov rdi, 15
    mov rsi, 16
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l875]
    call rt_check_eq
    # brp15_1
    mov rdi, 15
    mov rsi, 1
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l876]
    call rt_check_eq
    # brv15_1
    mov rdi, 15
    mov rsi, 1
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l877]
    call rt_check_eq
    # brc15_1
    mov rdi, 15
    mov rsi, 1
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l878]
    call rt_check_eq
    # brp16_0
    mov rdi, 16
    mov rsi, 0
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l879]
    call rt_check_eq
    # brv16_0
    mov rdi, 16
    mov rsi, 0
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l880]
    call rt_check_eq
    # brc16_0
    mov rdi, 16
    mov rsi, 0
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l881]
    call rt_check_eq
    # brp16_3
    mov rdi, 16
    mov rsi, 3
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l882]
    call rt_check_eq
    # brv16_3
    mov rdi, 16
    mov rsi, 3
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l883]
    call rt_check_eq
    # brc16_3
    mov rdi, 16
    mov rsi, 3
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l884]
    call rt_check_eq
    # brp16_7
    mov rdi, 16
    mov rsi, 7
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l885]
    call rt_check_eq
    # brv16_7
    mov rdi, 16
    mov rsi, 7
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l886]
    call rt_check_eq
    # brc16_7
    mov rdi, 16
    mov rsi, 7
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l887]
    call rt_check_eq
    # brp16_16
    mov rdi, 16
    mov rsi, 16
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l888]
    call rt_check_eq
    # brv16_16
    mov rdi, 16
    mov rsi, 16
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l889]
    call rt_check_eq
    # brc16_16
    mov rdi, 16
    mov rsi, 16
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l890]
    call rt_check_eq
    # brp16_1
    mov rdi, 16
    mov rsi, 1
    call brew_recipe_result
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l891]
    call rt_check_eq
    # brv16_1
    mov rdi, 16
    mov rsi, 1
    call brew_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l892]
    call rt_check_eq
    # brc16_1
    mov rdi, 16
    mov rsi, 1
    call brew_result_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l893]
    call rt_check_eq
    # bts-1
    mov rdi, -1
    call brew_to_splash
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l894]
    call rt_check_eq
    # bts0
    mov rdi, 0
    call brew_to_splash
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l895]
    call rt_check_eq
    # bts1
    mov rdi, 1
    call brew_to_splash
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l896]
    call rt_check_eq
    # bts2
    mov rdi, 2
    call brew_to_splash
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l897]
    call rt_check_eq
    # bts3
    mov rdi, 3
    call brew_to_splash
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l898]
    call rt_check_eq
    # btl1_1
    mov rdi, 1
    mov rsi, 1
    call brew_to_lingering
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l899]
    call rt_check_eq
    # btl1_0
    mov rdi, 1
    mov rsi, 0
    call brew_to_lingering
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l900]
    call rt_check_eq
    # btl2_1
    mov rdi, 2
    mov rsi, 1
    call brew_to_lingering
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l901]
    call rt_check_eq
    # btl0_1
    mov rdi, 0
    mov rsi, 1
    call brew_to_lingering
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l902]
    call rt_check_eq
    # btl1_5
    mov rdi, 1
    mov rsi, 5
    call brew_to_lingering
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l903]
    call rt_check_eq
    # bdf-1
    mov rdi, -1
    call brew_duration_factor
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l904]
    call rt_check_eq
    # bdf0
    mov rdi, 0
    call brew_duration_factor
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t26_l905]
    call rt_check_eq
    # bdf1
    mov rdi, 1
    call brew_duration_factor
    mov rdi, rax
    mov rsi, 75
    lea rdx, [rip + t26_l906]
    call rt_check_eq
    # bdf2
    mov rdi, 2
    call brew_duration_factor
    mov rdi, rax
    mov rsi, 25
    lea rdx, [rip + t26_l907]
    call rt_check_eq
    # bdf3
    mov rdi, 3
    call brew_duration_factor
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l908]
    call rt_check_eq
    # bsd3600_0
    mov rdi, 3600
    mov rsi, 0
    call brew_scaled_duration
    mov rdi, rax
    mov rsi, 3600
    lea rdx, [rip + t26_l909]
    call rt_check_eq
    # bsd3600_1
    mov rdi, 3600
    mov rsi, 1
    call brew_scaled_duration
    mov rdi, rax
    mov rsi, 2700
    lea rdx, [rip + t26_l910]
    call rt_check_eq
    # bsd3600_2
    mov rdi, 3600
    mov rsi, 2
    call brew_scaled_duration
    mov rdi, rax
    mov rsi, 900
    lea rdx, [rip + t26_l911]
    call rt_check_eq
    # bsd100_3
    mov rdi, 100
    mov rsi, 3
    call brew_scaled_duration
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l912]
    call rt_check_eq
    # bsd0_0
    mov rdi, 0
    mov rsi, 0
    call brew_scaled_duration
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l913]
    call rt_check_eq
    # bsd7_1
    mov rdi, 7
    mov rsi, 1
    call brew_scaled_duration
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l914]
    call rt_check_eq
    # btd-1
    mov rdi, -1
    call brew_tipped_duration
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l915]
    call rt_check_eq
    # btd0
    mov rdi, 0
    call brew_tipped_duration
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l916]
    call rt_check_eq
    # btd7
    mov rdi, 7
    call brew_tipped_duration
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l917]
    call rt_check_eq
    # btd8
    mov rdi, 8
    call brew_tipped_duration
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l918]
    call rt_check_eq
    # btd3600
    mov rdi, 3600
    call brew_tipped_duration
    mov rdi, rax
    mov rsi, 450
    lea rdx, [rip + t26_l919]
    call rt_check_eq
    # btf2_2_0_0
    mov rdi, 2
    mov rsi, 2
    mov rdx, 0
    mov rcx, 0
    call brew_tipped_duration_from
    mov rdi, rax
    mov rsi, 112
    lea rdx, [rip + t26_l920]
    call rt_check_eq
    # btf2_1_1_0
    mov rdi, 2
    mov rsi, 1
    mov rdx, 1
    mov rcx, 0
    call brew_tipped_duration_from
    mov rdi, rax
    mov rsi, 675
    lea rdx, [rip + t26_l921]
    call rt_check_eq
    # btf2_0_0_1
    mov rdi, 2
    mov rsi, 0
    mov rdx, 0
    mov rcx, 1
    call brew_tipped_duration_from
    mov rdi, rax
    mov rsi, 225
    lea rdx, [rip + t26_l922]
    call rt_check_eq
    # btf10_0_0_0
    mov rdi, 10
    mov rsi, 0
    mov rdx, 0
    mov rcx, 0
    call brew_tipped_duration_from
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l923]
    call rt_check_eq
    # btf8_2_0_1
    mov rdi, 8
    mov rsi, 2
    mov rdx, 0
    mov rcx, 1
    call brew_tipped_duration_from
    mov rdi, rax
    mov rsi, 12
    lea rdx, [rip + t26_l924]
    call rt_check_eq
    # btf7_1_0_0
    mov rdi, 7
    mov rsi, 1
    mov rdx, 0
    mov rcx, 0
    call brew_tipped_duration_from
    mov rdi, rax
    mov rsi, 168
    lea rdx, [rip + t26_l925]
    call rt_check_eq
    # ber-1
    mov rdi, -1
    call brew_effect_radius
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l926]
    call rt_check_eq
    # ber0
    mov rdi, 0
    call brew_effect_radius
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l927]
    call rt_check_eq
    # ber1
    mov rdi, 1
    call brew_effect_radius
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l928]
    call rt_check_eq
    # ber2
    mov rdi, 2
    call brew_effect_radius
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l929]
    call rt_check_eq
    # ber3
    mov rdi, 3
    call brew_effect_radius
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l930]
    call rt_check_eq
    # bct-1
    mov rdi, -1
    call brew_cloud_ticks
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l931]
    call rt_check_eq
    # bct0
    mov rdi, 0
    call brew_cloud_ticks
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l932]
    call rt_check_eq
    # bct3
    mov rdi, 3
    call brew_cloud_ticks
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l933]
    call rt_check_eq
    # bct100
    mov rdi, 100
    call brew_cloud_ticks
    mov rdi, rax
    mov rsi, 25
    lea rdx, [rip + t26_l934]
    call rt_check_eq
    # bcr2_-5
    mov rdi, 2
    mov rsi, -5
    call brew_cloud_radius
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l935]
    call rt_check_eq
    # bcr2_0
    mov rdi, 2
    mov rsi, 0
    call brew_cloud_radius
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l936]
    call rt_check_eq
    # bcr2_99
    mov rdi, 2
    mov rsi, 99
    call brew_cloud_radius
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l937]
    call rt_check_eq
    # bcr2_100
    mov rdi, 2
    mov rsi, 100
    call brew_cloud_radius
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l938]
    call rt_check_eq
    # bcr2_299
    mov rdi, 2
    mov rsi, 299
    call brew_cloud_radius
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l939]
    call rt_check_eq
    # bcr2_300
    mov rdi, 2
    mov rsi, 300
    call brew_cloud_radius
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l940]
    call rt_check_eq
    # bcr1_0
    mov rdi, 1
    mov rsi, 0
    call brew_cloud_radius
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l941]
    call rt_check_eq
    # bcr0_0
    mov rdi, 0
    mov rsi, 0
    call brew_cloud_radius
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l942]
    call rt_check_eq
    # baa0_5
    mov rdi, 0
    mov rsi, 5
    call brew_arrow_amp
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l943]
    call rt_check_eq
    # baa1_-1
    mov rdi, 1
    mov rsi, -1
    call brew_arrow_amp
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l944]
    call rt_check_eq
    # baa1_5
    mov rdi, 1
    mov rsi, 5
    call brew_arrow_amp
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l945]
    call rt_check_eq
    # baa2_1
    mov rdi, 2
    mov rsi, 1
    call brew_arrow_amp
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l946]
    call rt_check_eq
    # baa1_0
    mov rdi, 1
    mov rsi, 0
    call brew_arrow_amp
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l947]
    call rt_check_eq
    # bdk
    call brew_drink_ticks
    mov rdi, rax
    mov rsi, 32
    lea rdx, [rip + t26_l948]
    call rt_check_eq
    # bst
    call brew_stand_ticks
    mov rdi, rax
    mov rsi, 400
    lea rdx, [rip + t26_l949]
    call rt_check_eq
    # bfu
    call brew_fuel_uses
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t26_l950]
    call rt_check_eq
    # bbc
    call brew_bottle_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l951]
    call rt_check_eq
    # btp-1
    mov rdi, -1
    call brew_throw_power
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l952]
    call rt_check_eq
    # btp0
    mov rdi, 0
    call brew_throw_power
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l953]
    call rt_check_eq
    # btp1
    mov rdi, 1
    call brew_throw_power
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t26_l954]
    call rt_check_eq
    # btp2
    mov rdi, 2
    call brew_throw_power
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t26_l955]
    call rt_check_eq
    # btp3
    mov rdi, 3
    call brew_throw_power
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l956]
    call rt_check_eq
    # brm100_30
    mov rdi, 100
    mov rsi, 30
    call brew_remaining
    mov rdi, rax
    mov rsi, 70
    lea rdx, [rip + t26_l957]
    call rt_check_eq
    # brm100_100
    mov rdi, 100
    mov rsi, 100
    call brew_remaining
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l958]
    call rt_check_eq
    # brm100_150
    mov rdi, 100
    mov rsi, 150
    call brew_remaining
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l959]
    call rt_check_eq
    # brm0_5
    mov rdi, 0
    mov rsi, 5
    call brew_remaining
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l960]
    call rt_check_eq
    # brm-5_0
    mov rdi, -5
    mov rsi, 0
    call brew_remaining
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l961]
    call rt_check_eq
    # brm100_-5
    mov rdi, 100
    mov rsi, -5
    call brew_remaining
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t26_l962]
    call rt_check_eq
    # bse100_99
    mov rdi, 100
    mov rsi, 99
    call brew_should_expire
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l963]
    call rt_check_eq
    # bse100_100
    mov rdi, 100
    mov rsi, 100
    call brew_should_expire
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l964]
    call rt_check_eq
    # bse0_0
    mov rdi, 0
    mov rsi, 0
    call brew_should_expire
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l965]
    call rt_check_eq
    # bse-1_0
    mov rdi, -1
    mov rsi, 0
    call brew_should_expire
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l966]
    call rt_check_eq
    # bse5_4
    mov rdi, 5
    mov rsi, 4
    call brew_should_expire
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l967]
    call rt_check_eq
    # bds-1
    mov rdi, -1
    call brew_duration_seconds
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l968]
    call rt_check_eq
    # bds0
    mov rdi, 0
    call brew_duration_seconds
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l969]
    call rt_check_eq
    # bds19
    mov rdi, 19
    call brew_duration_seconds
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l970]
    call rt_check_eq
    # bds20
    mov rdi, 20
    call brew_duration_seconds
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l971]
    call rt_check_eq
    # bds3600
    mov rdi, 3600
    call brew_duration_seconds
    mov rdi, rax
    mov rsi, 180
    lea rdx, [rip + t26_l972]
    call rt_check_eq
    # bih-1
    mov rdi, -1
    call brew_instant_health
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l973]
    call rt_check_eq
    # bih0
    mov rdi, 0
    call brew_instant_health
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l974]
    call rt_check_eq
    # bih1
    mov rdi, 1
    call brew_instant_health
    mov rdi, rax
    mov rsi, 8
    lea rdx, [rip + t26_l975]
    call rt_check_eq
    # bih2
    mov rdi, 2
    call brew_instant_health
    mov rdi, rax
    mov rsi, 16
    lea rdx, [rip + t26_l976]
    call rt_check_eq
    # bih3
    mov rdi, 3
    call brew_instant_health
    mov rdi, rax
    mov rsi, 32
    lea rdx, [rip + t26_l977]
    call rt_check_eq
    # bih9
    mov rdi, 9
    call brew_instant_health
    mov rdi, rax
    mov rsi, 32
    lea rdx, [rip + t26_l978]
    call rt_check_eq
    # bid-1
    mov rdi, -1
    call brew_instant_damage
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t26_l979]
    call rt_check_eq
    # bid0
    mov rdi, 0
    call brew_instant_damage
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t26_l980]
    call rt_check_eq
    # bid1
    mov rdi, 1
    call brew_instant_damage
    mov rdi, rax
    mov rsi, 12
    lea rdx, [rip + t26_l981]
    call rt_check_eq
    # bid3
    mov rdi, 3
    call brew_instant_damage
    mov rdi, rax
    mov rsi, 48
    lea rdx, [rip + t26_l982]
    call rt_check_eq
    # bid5
    mov rdi, 5
    call brew_instant_damage
    mov rdi, rax
    mov rsi, 48
    lea rdx, [rip + t26_l983]
    call rt_check_eq
    # bti25_-1
    mov rdi, 25
    mov rsi, -1
    call brew_tick_interval
    mov rdi, rax
    mov rsi, 25
    lea rdx, [rip + t26_l984]
    call rt_check_eq
    # bti25_0
    mov rdi, 25
    mov rsi, 0
    call brew_tick_interval
    mov rdi, rax
    mov rsi, 25
    lea rdx, [rip + t26_l985]
    call rt_check_eq
    # bti25_1
    mov rdi, 25
    mov rsi, 1
    call brew_tick_interval
    mov rdi, rax
    mov rsi, 12
    lea rdx, [rip + t26_l986]
    call rt_check_eq
    # bti25_2
    mov rdi, 25
    mov rsi, 2
    call brew_tick_interval
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t26_l987]
    call rt_check_eq
    # bti25_3
    mov rdi, 25
    mov rsi, 3
    call brew_tick_interval
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l988]
    call rt_check_eq
    # bti25_4
    mov rdi, 25
    mov rsi, 4
    call brew_tick_interval
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l989]
    call rt_check_eq
    # bti25_9
    mov rdi, 25
    mov rsi, 9
    call brew_tick_interval
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l990]
    call rt_check_eq
    # bti40_2
    mov rdi, 40
    mov rsi, 2
    call brew_tick_interval
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l991]
    call rt_check_eq
    # bti1_4
    mov rdi, 1
    mov rsi, 4
    call brew_tick_interval
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l992]
    call rt_check_eq
    # bpd900_0
    mov rdi, 900
    mov rsi, 0
    call brew_poison_total_damage
    mov rdi, rax
    mov rsi, 36
    lea rdx, [rip + t26_l993]
    call rt_check_eq
    # bpd900_1
    mov rdi, 900
    mov rsi, 1
    call brew_poison_total_damage
    mov rdi, rax
    mov rsi, 75
    lea rdx, [rip + t26_l994]
    call rt_check_eq
    # bpd100_2
    mov rdi, 100
    mov rsi, 2
    call brew_poison_total_damage
    mov rdi, rax
    mov rsi, 17
    lea rdx, [rip + t26_l995]
    call rt_check_eq
    # bpd0_0
    mov rdi, 0
    mov rsi, 0
    call brew_poison_total_damage
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l996]
    call rt_check_eq
    # bpd1_0
    mov rdi, 1
    mov rsi, 0
    call brew_poison_total_damage
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l997]
    call rt_check_eq
    # bpd7200_1
    mov rdi, 7200
    mov rsi, 1
    call brew_poison_total_damage
    mov rdi, rax
    mov rsi, 600
    lea rdx, [rip + t26_l998]
    call rt_check_eq
    # bwd900_0
    mov rdi, 900
    mov rsi, 0
    call brew_wither_total_damage
    mov rdi, rax
    mov rsi, 23
    lea rdx, [rip + t26_l999]
    call rt_check_eq
    # bwd3600_1
    mov rdi, 3600
    mov rsi, 1
    call brew_wither_total_damage
    mov rdi, rax
    mov rsi, 180
    lea rdx, [rip + t26_l1000]
    call rt_check_eq
    # bwd1_0
    mov rdi, 1
    mov rsi, 0
    call brew_wither_total_damage
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1001]
    call rt_check_eq
    # bwd0_2
    mov rdi, 0
    mov rsi, 2
    call brew_wither_total_damage
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1002]
    call rt_check_eq
    # bwd7200_2
    mov rdi, 7200
    mov rsi, 2
    call brew_wither_total_damage
    mov rdi, rax
    mov rsi, 720
    lea rdx, [rip + t26_l1003]
    call rt_check_eq
    # brh900_0
    mov rdi, 900
    mov rsi, 0
    call brew_regen_heal_count
    mov rdi, rax
    mov rsi, 18
    lea rdx, [rip + t26_l1004]
    call rt_check_eq
    # brh900_2
    mov rdi, 900
    mov rsi, 2
    call brew_regen_heal_count
    mov rdi, rax
    mov rsi, 75
    lea rdx, [rip + t26_l1005]
    call rt_check_eq
    # brh0_0
    mov rdi, 0
    mov rsi, 0
    call brew_regen_heal_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1006]
    call rt_check_eq
    # brh3600_1
    mov rdi, 3600
    mov rsi, 1
    call brew_regen_heal_count
    mov rdi, rax
    mov rsi, 144
    lea rdx, [rip + t26_l1007]
    call rt_check_eq
    # brh100_3
    mov rdi, 100
    mov rsi, 3
    call brew_regen_heal_count
    mov rdi, rax
    mov rsi, 17
    lea rdx, [rip + t26_l1008]
    call rt_check_eq
    # bab-1
    mov rdi, -1
    call brew_absorption_amount
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l1009]
    call rt_check_eq
    # bab0
    mov rdi, 0
    call brew_absorption_amount
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l1010]
    call rt_check_eq
    # bab1
    mov rdi, 1
    call brew_absorption_amount
    mov rdi, rax
    mov rsi, 8
    lea rdx, [rip + t26_l1011]
    call rt_check_eq
    # bab2
    mov rdi, 2
    call brew_absorption_amount
    mov rdi, rax
    mov rsi, 12
    lea rdx, [rip + t26_l1012]
    call rt_check_eq
    # bab4
    mov rdi, 4
    call brew_absorption_amount
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t26_l1013]
    call rt_check_eq
    # bab5
    mov rdi, 5
    call brew_absorption_amount
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t26_l1014]
    call rt_check_eq
    # bab9
    mov rdi, 9
    call brew_absorption_amount
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t26_l1015]
    call rt_check_eq
    # brr-1
    mov rdi, -1
    call brew_resistance_reduction
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1016]
    call rt_check_eq
    # brr0
    mov rdi, 0
    call brew_resistance_reduction
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t26_l1017]
    call rt_check_eq
    # brr1
    mov rdi, 1
    call brew_resistance_reduction
    mov rdi, rax
    mov rsi, 40
    lea rdx, [rip + t26_l1018]
    call rt_check_eq
    # brr4
    mov rdi, 4
    call brew_resistance_reduction
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t26_l1019]
    call rt_check_eq
    # brr5
    mov rdi, 5
    call brew_resistance_reduction
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t26_l1020]
    call rt_check_eq
    # brr9
    mov rdi, 9
    call brew_resistance_reduction
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t26_l1021]
    call rt_check_eq
    # bsb-1
    mov rdi, -1
    call brew_strength_bonus10
    mov rdi, rax
    mov rsi, 30
    lea rdx, [rip + t26_l1022]
    call rt_check_eq
    # bsb0
    mov rdi, 0
    call brew_strength_bonus10
    mov rdi, rax
    mov rsi, 30
    lea rdx, [rip + t26_l1023]
    call rt_check_eq
    # bsb1
    mov rdi, 1
    call brew_strength_bonus10
    mov rdi, rax
    mov rsi, 60
    lea rdx, [rip + t26_l1024]
    call rt_check_eq
    # bwp-1
    mov rdi, -1
    call brew_weakness_penalty10
    mov rdi, rax
    mov rsi, 40
    lea rdx, [rip + t26_l1025]
    call rt_check_eq
    # bwp0
    mov rdi, 0
    call brew_weakness_penalty10
    mov rdi, rax
    mov rsi, 40
    lea rdx, [rip + t26_l1026]
    call rt_check_eq
    # bwp1
    mov rdi, 1
    call brew_weakness_penalty10
    mov rdi, rax
    mov rsi, 80
    lea rdx, [rip + t26_l1027]
    call rt_check_eq
    # bsf-1
    mov rdi, -1
    call brew_swiftness_pct
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t26_l1028]
    call rt_check_eq
    # bsf0
    mov rdi, 0
    call brew_swiftness_pct
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t26_l1029]
    call rt_check_eq
    # bsf1
    mov rdi, 1
    call brew_swiftness_pct
    mov rdi, rax
    mov rsi, 40
    lea rdx, [rip + t26_l1030]
    call rt_check_eq
    # bsl-1
    mov rdi, -1
    call brew_slowness_pct
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t26_l1031]
    call rt_check_eq
    # bsl0
    mov rdi, 0
    call brew_slowness_pct
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t26_l1032]
    call rt_check_eq
    # bsl1
    mov rdi, 1
    call brew_slowness_pct
    mov rdi, rax
    mov rsi, 30
    lea rdx, [rip + t26_l1033]
    call rt_check_eq
    # blb-1
    mov rdi, -1
    call brew_leaping_bonus10
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l1034]
    call rt_check_eq
    # blb0
    mov rdi, 0
    call brew_leaping_bonus10
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l1035]
    call rt_check_eq
    # blb2
    mov rdi, 2
    call brew_leaping_bonus10
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t26_l1036]
    call rt_check_eq
    # bnw0
    mov rdi, 0
    call brew_nether_wart_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1037]
    call rt_check_eq
    # bnw1
    mov rdi, 1
    call brew_nether_wart_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1038]
    call rt_check_eq
    # bcol0
    mov rdi, 0
    call brew_color
    mov rdi, rax
    mov rsi, 3694022
    lea rdx, [rip + t26_l1039]
    call rt_check_eq
    # bcol1
    mov rdi, 1
    call brew_color
    mov rdi, rax
    mov rsi, 3694022
    lea rdx, [rip + t26_l1040]
    call rt_check_eq
    # bcol2
    mov rdi, 2
    call brew_color
    mov rdi, rax
    mov rsi, 2039713
    lea rdx, [rip + t26_l1041]
    call rt_check_eq
    # bcol3
    mov rdi, 3
    call brew_color
    mov rdi, rax
    mov rsi, 8356754
    lea rdx, [rip + t26_l1042]
    call rt_check_eq
    # bcol4
    mov rdi, 4
    call brew_color
    mov rdi, rax
    mov rsi, 2293580
    lea rdx, [rip + t26_l1043]
    call rt_check_eq
    # bcol5
    mov rdi, 5
    call brew_color
    mov rdi, rax
    mov rsi, 14981690
    lea rdx, [rip + t26_l1044]
    call rt_check_eq
    # bcol6
    mov rdi, 6
    call brew_color
    mov rdi, rax
    mov rsi, 8171462
    lea rdx, [rip + t26_l1045]
    call rt_check_eq
    # bcol7
    mov rdi, 7
    call brew_color
    mov rdi, rax
    mov rsi, 5926017
    lea rdx, [rip + t26_l1046]
    call rt_check_eq
    # bcol8
    mov rdi, 8
    call brew_color
    mov rdi, rax
    mov rsi, 7773054
    lea rdx, [rip + t26_l1047]
    call rt_check_eq
    # bcol9
    mov rdi, 9
    call brew_color
    mov rdi, rax
    mov rsi, 3035801
    lea rdx, [rip + t26_l1048]
    call rt_check_eq
    # bcol10
    mov rdi, 10
    call brew_color
    mov rdi, rax
    mov rsi, 16262179
    lea rdx, [rip + t26_l1049]
    call rt_check_eq
    # bcol11
    mov rdi, 11
    call brew_color
    mov rdi, rax
    mov rsi, 11101546
    lea rdx, [rip + t26_l1050]
    call rt_check_eq
    # bcol12
    mov rdi, 12
    call brew_color
    mov rdi, rax
    mov rsi, 8889187
    lea rdx, [rip + t26_l1051]
    call rt_check_eq
    # bcol13
    mov rdi, 13
    call brew_color
    mov rdi, rax
    mov rsi, 13458603
    lea rdx, [rip + t26_l1052]
    call rt_check_eq
    # bcol14
    mov rdi, 14
    call brew_color
    mov rdi, rax
    mov rsi, 9643043
    lea rdx, [rip + t26_l1053]
    call rt_check_eq
    # bcol15
    mov rdi, 15
    call brew_color
    mov rdi, rax
    mov rsi, 4738376
    lea rdx, [rip + t26_l1054]
    call rt_check_eq
    # bcol16
    mov rdi, 16
    call brew_color
    mov rdi, rax
    mov rsi, 3381504
    lea rdx, [rip + t26_l1055]
    call rt_check_eq
    # bcol17
    mov rdi, 17
    call brew_color
    mov rdi, rax
    mov rsi, 13546928
    lea rdx, [rip + t26_l1056]
    call rt_check_eq
    # bcol18
    mov rdi, 18
    call brew_color
    mov rdi, rax
    mov rsi, 12438015
    lea rdx, [rip + t26_l1057]
    call rt_check_eq
    # bcol19
    mov rdi, 19
    call brew_color
    mov rdi, rax
    mov rsi, 7891290
    lea rdx, [rip + t26_l1058]
    call rt_check_eq
    # bcol20
    mov rdi, 20
    call brew_color
    mov rdi, rax
    mov rsi, 10092441
    lea rdx, [rip + t26_l1059]
    call rt_check_eq
    # bcol21
    mov rdi, 21
    call brew_color
    mov rdi, rax
    mov rsi, 9214860
    lea rdx, [rip + t26_l1060]
    call rt_check_eq
    # bcol22
    mov rdi, 22
    call brew_color
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1061]
    call rt_check_eq
    # bmx0_16777215_1_2
    mov rdi, 0
    mov rsi, 16777215
    mov rdx, 1
    mov rcx, 2
    call brew_color_mix
    mov rdi, rax
    mov rsi, 8355711
    lea rdx, [rip + t26_l1062]
    call rt_check_eq
    # bmx16711680_255_50_100
    mov rdi, 16711680
    mov rsi, 255
    mov rdx, 50
    mov rcx, 100
    call brew_color_mix
    mov rdi, rax
    mov rsi, 8323199
    lea rdx, [rip + t26_l1063]
    call rt_check_eq
    # bmx2039713_8356754_0_10
    mov rdi, 2039713
    mov rsi, 8356754
    mov rdx, 0
    mov rcx, 10
    call brew_color_mix
    mov rdi, rax
    mov rsi, 2039713
    lea rdx, [rip + t26_l1064]
    call rt_check_eq
    # bmx2039713_8356754_20_10
    mov rdi, 2039713
    mov rsi, 8356754
    mov rdx, 20
    mov rcx, 10
    call brew_color_mix
    mov rdi, rax
    mov rsi, 8356754
    lea rdx, [rip + t26_l1065]
    call rt_check_eq
    # bmx1193046_11259375_3_7
    mov rdi, 1193046
    mov rsi, 11259375
    mov rdx, 3
    mov rcx, 7
    call brew_color_mix
    mov rdi, rax
    mov rsi, 5469591
    lea rdx, [rip + t26_l1066]
    call rt_check_eq
    # bmx0_0_0_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    mov rcx, 0
    call brew_color_mix
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1067]
    call rt_check_eq
    # beo6_7
    mov rdi, 6
    mov rsi, 7
    call brew_effects_are_opposite
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1068]
    call rt_check_eq
    # beo7_6
    mov rdi, 7
    mov rsi, 6
    call brew_effects_are_opposite
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1069]
    call rt_check_eq
    # beo13_12
    mov rdi, 13
    mov rsi, 12
    call brew_effects_are_opposite
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1070]
    call rt_check_eq
    # beo12_13
    mov rdi, 12
    mov rsi, 13
    call brew_effects_are_opposite
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1071]
    call rt_check_eq
    # beo10_11
    mov rdi, 10
    mov rsi, 11
    call brew_effects_are_opposite
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1072]
    call rt_check_eq
    # beo11_10
    mov rdi, 11
    mov rsi, 10
    call brew_effects_are_opposite
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1073]
    call rt_check_eq
    # beo2_3
    mov rdi, 2
    mov rsi, 3
    call brew_effects_are_opposite
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1074]
    call rt_check_eq
    # beo6_6
    mov rdi, 6
    mov rsi, 6
    call brew_effects_are_opposite
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1075]
    call rt_check_eq
    # beo12_6
    mov rdi, 12
    mov rsi, 6
    call brew_effects_are_opposite
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1076]
    call rt_check_eq
    # bsdr2_0
    mov rdi, 2
    mov rsi, 0
    call brew_stronger_duration
    mov rdi, rax
    mov rsi, 3600
    lea rdx, [rip + t26_l1077]
    call rt_check_eq
    # bsdr2_1
    mov rdi, 2
    mov rsi, 1
    call brew_stronger_duration
    mov rdi, rax
    mov rsi, 1800
    lea rdx, [rip + t26_l1078]
    call rt_check_eq
    # bsdr8_1
    mov rdi, 8
    mov rsi, 1
    call brew_stronger_duration
    mov rdi, rax
    mov rsi, 400
    lea rdx, [rip + t26_l1079]
    call rt_check_eq
    # bsdr10_0
    mov rdi, 10
    mov rsi, 0
    call brew_stronger_duration
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1080]
    call rt_check_eq
    # bsdr10_1
    mov rdi, 10
    mov rsi, 1
    call brew_stronger_duration
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1081]
    call rt_check_eq
    # bsdr0_1
    mov rdi, 0
    mov rsi, 1
    call brew_stronger_duration
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1082]
    call rt_check_eq
    # bsdr7_1
    mov rdi, 7
    mov rsi, 1
    call brew_stronger_duration
    mov rdi, rax
    mov rsi, 900
    lea rdx, [rip + t26_l1083]
    call rt_check_eq
    # bsdr13_2
    mov rdi, 13
    mov rsi, 2
    call brew_stronger_duration
    mov rdi, rax
    mov rsi, 450
    lea rdx, [rip + t26_l1084]
    call rt_check_eq
    # bdra0
    mov rdi, 0
    call brew_duration_rank
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1085]
    call rt_check_eq
    # bdra1
    mov rdi, 1
    call brew_duration_rank
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1086]
    call rt_check_eq
    # bdra2
    mov rdi, 2
    call brew_duration_rank
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l1087]
    call rt_check_eq
    # bdra7
    mov rdi, 7
    call brew_duration_rank
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l1088]
    call rt_check_eq
    # bdra8
    mov rdi, 8
    call brew_duration_rank
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1089]
    call rt_check_eq
    # bdra10
    mov rdi, 10
    call brew_duration_rank
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1090]
    call rt_check_eq
    # bdra11
    mov rdi, 11
    call brew_duration_rank
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1091]
    call rt_check_eq
    # bdra12
    mov rdi, 12
    call brew_duration_rank
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1092]
    call rt_check_eq
    # bdra13
    mov rdi, 13
    call brew_duration_rank
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1093]
    call rt_check_eq
    # bdra15
    mov rdi, 15
    call brew_duration_rank
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1094]
    call rt_check_eq
    # bdra16
    mov rdi, 16
    call brew_duration_rank
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l1095]
    call rt_check_eq
    # rdv-1
    mov rdi, -1
    call raid_difficulty_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1096]
    call rt_check_eq
    # rdv0
    mov rdi, 0
    call raid_difficulty_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1097]
    call rt_check_eq
    # rdv3
    mov rdi, 3
    call raid_difficulty_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1098]
    call rt_check_eq
    # rdv4
    mov rdi, 4
    call raid_difficulty_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1099]
    call rt_check_eq
    # rtw0_0
    mov rdi, 0
    mov rsi, 0
    call raid_total_waves
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1100]
    call rt_check_eq
    # rtw0_1
    mov rdi, 0
    mov rsi, 1
    call raid_total_waves
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1101]
    call rt_check_eq
    # rtw1_0
    mov rdi, 1
    mov rsi, 0
    call raid_total_waves
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l1102]
    call rt_check_eq
    # rtw1_1
    mov rdi, 1
    mov rsi, 1
    call raid_total_waves
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l1103]
    call rt_check_eq
    # rtw2_0
    mov rdi, 2
    mov rsi, 0
    call raid_total_waves
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l1104]
    call rt_check_eq
    # rtw2_1
    mov rdi, 2
    mov rsi, 1
    call raid_total_waves
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t26_l1105]
    call rt_check_eq
    # rtw3_0
    mov rdi, 3
    mov rsi, 0
    call raid_total_waves
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t26_l1106]
    call rt_check_eq
    # rtw3_1
    mov rdi, 3
    mov rsi, 1
    call raid_total_waves
    mov rdi, rax
    mov rsi, 8
    lea rdx, [rip + t26_l1107]
    call rt_check_eq
    # rtw5_0
    mov rdi, 5
    mov rsi, 0
    call raid_total_waves
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t26_l1108]
    call rt_check_eq
    # rtw5_1
    mov rdi, 5
    mov rsi, 1
    call raid_total_waves
    mov rdi, rax
    mov rsi, 8
    lea rdx, [rip + t26_l1109]
    call rt_check_eq
    # rbw0
    mov rdi, 0
    call raid_bonus_wave
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1110]
    call rt_check_eq
    # rbw1
    mov rdi, 1
    call raid_bonus_wave
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1111]
    call rt_check_eq
    # rwiv-1_5
    mov rdi, -1
    mov rsi, 5
    call raid_wave_index_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1112]
    call rt_check_eq
    # rwif-1_5
    mov rdi, -1
    mov rsi, 5
    call raid_wave_is_final
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1113]
    call rt_check_eq
    # rwiv0_5
    mov rdi, 0
    mov rsi, 5
    call raid_wave_index_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1114]
    call rt_check_eq
    # rwif0_5
    mov rdi, 0
    mov rsi, 5
    call raid_wave_is_final
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1115]
    call rt_check_eq
    # rwiv4_5
    mov rdi, 4
    mov rsi, 5
    call raid_wave_index_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1116]
    call rt_check_eq
    # rwif4_5
    mov rdi, 4
    mov rsi, 5
    call raid_wave_is_final
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1117]
    call rt_check_eq
    # rwiv5_5
    mov rdi, 5
    mov rsi, 5
    call raid_wave_index_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1118]
    call rt_check_eq
    # rwif5_5
    mov rdi, 5
    mov rsi, 5
    call raid_wave_is_final
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1119]
    call rt_check_eq
    # rwiv0_0
    mov rdi, 0
    mov rsi, 0
    call raid_wave_index_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1120]
    call rt_check_eq
    # rwif0_0
    mov rdi, 0
    mov rsi, 0
    call raid_wave_is_final
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1121]
    call rt_check_eq
    # rha-1
    mov rdi, -1
    call raid_hero_amp
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1122]
    call rt_check_eq
    # rha0
    mov rdi, 0
    call raid_hero_amp
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1123]
    call rt_check_eq
    # rha3
    mov rdi, 3
    call raid_hero_amp
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l1124]
    call rt_check_eq
    # rha4
    mov rdi, 4
    call raid_hero_amp
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l1125]
    call rt_check_eq
    # rha9
    mov rdi, 9
    call raid_hero_amp
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l1126]
    call rt_check_eq
    # rbo0_-1
    mov rdi, 0
    mov rsi, -1
    call raid_bad_omen_from_captain
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1127]
    call rt_check_eq
    # rbo1_-1
    mov rdi, 1
    mov rsi, -1
    call raid_bad_omen_from_captain
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1128]
    call rt_check_eq
    # rbo3_-1
    mov rdi, 3
    mov rsi, -1
    call raid_bad_omen_from_captain
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l1129]
    call rt_check_eq
    # rbo1_2
    mov rdi, 1
    mov rsi, 2
    call raid_bad_omen_from_captain
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l1130]
    call rt_check_eq
    # rbo3_3
    mov rdi, 3
    mov rsi, 3
    call raid_bad_omen_from_captain
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l1131]
    call rt_check_eq
    # rbo2_10
    mov rdi, 2
    mov rsi, 10
    call raid_bad_omen_from_captain
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l1132]
    call rt_check_eq
    # rbl-1
    mov rdi, -1
    call raid_bad_omen_level
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1133]
    call rt_check_eq
    # rbl0
    mov rdi, 0
    call raid_bad_omen_level
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1134]
    call rt_check_eq
    # rbl2
    mov rdi, 2
    call raid_bad_omen_level
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l1135]
    call rt_check_eq
    # rbl4
    mov rdi, 4
    call raid_bad_omen_level
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l1136]
    call rt_check_eq
    # rbl9
    mov rdi, 9
    call raid_bad_omen_level
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l1137]
    call rt_check_eq
    # rvs
    call raid_village_search_radius
    mov rdi, rax
    mov rsi, 64
    lea rdx, [rip + t26_l1138]
    call rt_check_eq
    # rsr
    call raid_spawn_radius
    mov rdi, rax
    mov rsi, 64
    lea rdx, [rip + t26_l1139]
    call rt_check_eq
    # rct0_10
    mov rdi, 0
    mov rsi, 10
    call raid_center
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l1140]
    call rt_check_eq
    # rct10_20
    mov rdi, 10
    mov rsi, 20
    call raid_center
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t26_l1141]
    call rt_check_eq
    # rct20_10
    mov rdi, 20
    mov rsi, 10
    call raid_center
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t26_l1142]
    call rt_check_eq
    # rct-10_10
    mov rdi, -10
    mov rsi, 10
    call raid_center
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1143]
    call rt_check_eq
    # rct0_1
    mov rdi, 0
    mov rsi, 1
    call raid_center
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1144]
    call rt_check_eq
    # rct7_7
    mov rdi, 7
    mov rsi, 7
    call raid_center
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t26_l1145]
    call rt_check_eq
    # rsa-5
    mov rdi, -5
    call raid_spawn_attempts
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t26_l1146]
    call rt_check_eq
    # rsa0
    mov rdi, 0
    call raid_spawn_attempts
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t26_l1147]
    call rt_check_eq
    # rsa3
    mov rdi, 3
    call raid_spawn_attempts
    mov rdi, rax
    mov rsi, 32
    lea rdx, [rip + t26_l1148]
    call rt_check_eq
    # rsa10
    mov rdi, 10
    call raid_spawn_attempts
    mov rdi, rax
    mov rsi, 60
    lea rdx, [rip + t26_l1149]
    call rt_check_eq
    # rgc-1_2
    mov rdi, -1
    mov rsi, 2
    call raid_wave_group_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1150]
    call rt_check_eq
    # rgs-1_2
    mov rdi, -1
    mov rsi, 2
    call raid_group_size
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1151]
    call rt_check_eq
    # rgd-1_2
    mov rdi, -1
    mov rsi, 2
    call raid_wave_spawn_budget
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1152]
    call rt_check_eq
    # rgc0_0
    mov rdi, 0
    mov rsi, 0
    call raid_wave_group_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1153]
    call rt_check_eq
    # rgs0_0
    mov rdi, 0
    mov rsi, 0
    call raid_group_size
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1154]
    call rt_check_eq
    # rgd0_0
    mov rdi, 0
    mov rsi, 0
    call raid_wave_spawn_budget
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1155]
    call rt_check_eq
    # rgc0_1
    mov rdi, 0
    mov rsi, 1
    call raid_wave_group_count
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1156]
    call rt_check_eq
    # rgs0_1
    mov rdi, 0
    mov rsi, 1
    call raid_group_size
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l1157]
    call rt_check_eq
    # rgd0_1
    mov rdi, 0
    mov rsi, 1
    call raid_wave_spawn_budget
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l1158]
    call rt_check_eq
    # rgc0_2
    mov rdi, 0
    mov rsi, 2
    call raid_wave_group_count
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l1159]
    call rt_check_eq
    # rgs0_2
    mov rdi, 0
    mov rsi, 2
    call raid_group_size
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l1160]
    call rt_check_eq
    # rgd0_2
    mov rdi, 0
    mov rsi, 2
    call raid_wave_spawn_budget
    mov rdi, rax
    mov rsi, 8
    lea rdx, [rip + t26_l1161]
    call rt_check_eq
    # rgc2_2
    mov rdi, 2
    mov rsi, 2
    call raid_wave_group_count
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l1162]
    call rt_check_eq
    # rgs2_2
    mov rdi, 2
    mov rsi, 2
    call raid_group_size
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l1163]
    call rt_check_eq
    # rgd2_2
    mov rdi, 2
    mov rsi, 2
    call raid_wave_spawn_budget
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l1164]
    call rt_check_eq
    # rgc3_2
    mov rdi, 3
    mov rsi, 2
    call raid_wave_group_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l1165]
    call rt_check_eq
    # rgs3_2
    mov rdi, 3
    mov rsi, 2
    call raid_group_size
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l1166]
    call rt_check_eq
    # rgd3_2
    mov rdi, 3
    mov rsi, 2
    call raid_wave_spawn_budget
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t26_l1167]
    call rt_check_eq
    # rgc6_3
    mov rdi, 6
    mov rsi, 3
    call raid_wave_group_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l1168]
    call rt_check_eq
    # rgs6_3
    mov rdi, 6
    mov rsi, 3
    call raid_group_size
    mov rdi, rax
    mov rsi, 8
    lea rdx, [rip + t26_l1169]
    call rt_check_eq
    # rgd6_3
    mov rdi, 6
    mov rsi, 3
    call raid_wave_spawn_budget
    mov rdi, rax
    mov rsi, 24
    lea rdx, [rip + t26_l1170]
    call rt_check_eq
    # rhr2_3
    mov rdi, 2
    mov rsi, 3
    call raid_wave_has_ravager
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1171]
    call rt_check_eq
    # rhe2_3
    mov rdi, 2
    mov rsi, 3
    call raid_wave_has_evoker
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1172]
    call rt_check_eq
    # rhw2_3
    mov rdi, 2
    mov rsi, 3
    call raid_wave_has_witch
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1173]
    call rt_check_eq
    # rhr3_1
    mov rdi, 3
    mov rsi, 1
    call raid_wave_has_ravager
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1174]
    call rt_check_eq
    # rhe3_1
    mov rdi, 3
    mov rsi, 1
    call raid_wave_has_evoker
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1175]
    call rt_check_eq
    # rhw3_1
    mov rdi, 3
    mov rsi, 1
    call raid_wave_has_witch
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1176]
    call rt_check_eq
    # rhr3_2
    mov rdi, 3
    mov rsi, 2
    call raid_wave_has_ravager
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1177]
    call rt_check_eq
    # rhe3_2
    mov rdi, 3
    mov rsi, 2
    call raid_wave_has_evoker
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1178]
    call rt_check_eq
    # rhw3_2
    mov rdi, 3
    mov rsi, 2
    call raid_wave_has_witch
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1179]
    call rt_check_eq
    # rhr6_3
    mov rdi, 6
    mov rsi, 3
    call raid_wave_has_ravager
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1180]
    call rt_check_eq
    # rhe6_3
    mov rdi, 6
    mov rsi, 3
    call raid_wave_has_evoker
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1181]
    call rt_check_eq
    # rhw6_3
    mov rdi, 6
    mov rsi, 3
    call raid_wave_has_witch
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1182]
    call rt_check_eq
    # rhr1_3
    mov rdi, 1
    mov rsi, 3
    call raid_wave_has_ravager
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1183]
    call rt_check_eq
    # rhe1_3
    mov rdi, 1
    mov rsi, 3
    call raid_wave_has_evoker
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1184]
    call rt_check_eq
    # rhw1_3
    mov rdi, 1
    mov rsi, 3
    call raid_wave_has_witch
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1185]
    call rt_check_eq
    # rrc2_2
    mov rdi, 2
    mov rsi, 2
    call raid_ravager_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1186]
    call rt_check_eq
    # rec2_2
    mov rdi, 2
    mov rsi, 2
    call raid_evoker_count
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1187]
    call rt_check_eq
    # rwc2_2
    mov rdi, 2
    mov rsi, 2
    call raid_witch_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1188]
    call rt_check_eq
    # rvx2_2
    mov rdi, 2
    mov rsi, 2
    call raid_vex_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1189]
    call rt_check_eq
    # rvi2_2
    mov rdi, 2
    mov rsi, 2
    call raid_vindicator_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l1190]
    call rt_check_eq
    # rpi2_2
    mov rdi, 2
    mov rsi, 2
    call raid_pillager_count
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t26_l1191]
    call rt_check_eq
    # rtr2_2
    mov rdi, 2
    mov rsi, 2
    call raid_total_raiders
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l1192]
    call rt_check_eq
    # rrc3_2
    mov rdi, 3
    mov rsi, 2
    call raid_ravager_count
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1193]
    call rt_check_eq
    # rec3_2
    mov rdi, 3
    mov rsi, 2
    call raid_evoker_count
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1194]
    call rt_check_eq
    # rwc3_2
    mov rdi, 3
    mov rsi, 2
    call raid_witch_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1195]
    call rt_check_eq
    # rvx3_2
    mov rdi, 3
    mov rsi, 2
    call raid_vex_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1196]
    call rt_check_eq
    # rvi3_2
    mov rdi, 3
    mov rsi, 2
    call raid_vindicator_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l1197]
    call rt_check_eq
    # rpi3_2
    mov rdi, 3
    mov rsi, 2
    call raid_pillager_count
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t26_l1198]
    call rt_check_eq
    # rtr3_2
    mov rdi, 3
    mov rsi, 2
    call raid_total_raiders
    mov rdi, rax
    mov rsi, 12
    lea rdx, [rip + t26_l1199]
    call rt_check_eq
    # rrc6_2
    mov rdi, 6
    mov rsi, 2
    call raid_ravager_count
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l1200]
    call rt_check_eq
    # rec6_2
    mov rdi, 6
    mov rsi, 2
    call raid_evoker_count
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l1201]
    call rt_check_eq
    # rwc6_2
    mov rdi, 6
    mov rsi, 2
    call raid_witch_count
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l1202]
    call rt_check_eq
    # rvx6_2
    mov rdi, 6
    mov rsi, 2
    call raid_vex_count
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1203]
    call rt_check_eq
    # rvi6_2
    mov rdi, 6
    mov rsi, 2
    call raid_vindicator_count
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l1204]
    call rt_check_eq
    # rpi6_2
    mov rdi, 6
    mov rsi, 2
    call raid_pillager_count
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l1205]
    call rt_check_eq
    # rtr6_2
    mov rdi, 6
    mov rsi, 2
    call raid_total_raiders
    mov rdi, rax
    mov rsi, 22
    lea rdx, [rip + t26_l1206]
    call rt_check_eq
    # rrc3_3
    mov rdi, 3
    mov rsi, 3
    call raid_ravager_count
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l1207]
    call rt_check_eq
    # rec3_3
    mov rdi, 3
    mov rsi, 3
    call raid_evoker_count
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1208]
    call rt_check_eq
    # rwc3_3
    mov rdi, 3
    mov rsi, 3
    call raid_witch_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1209]
    call rt_check_eq
    # rvx3_3
    mov rdi, 3
    mov rsi, 3
    call raid_vex_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1210]
    call rt_check_eq
    # rvi3_3
    mov rdi, 3
    mov rsi, 3
    call raid_vindicator_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l1211]
    call rt_check_eq
    # rpi3_3
    mov rdi, 3
    mov rsi, 3
    call raid_pillager_count
    mov rdi, rax
    mov rsi, 8
    lea rdx, [rip + t26_l1212]
    call rt_check_eq
    # rtr3_3
    mov rdi, 3
    mov rsi, 3
    call raid_total_raiders
    mov rdi, rax
    mov rsi, 14
    lea rdx, [rip + t26_l1213]
    call rt_check_eq
    # rrc6_3
    mov rdi, 6
    mov rsi, 3
    call raid_ravager_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l1214]
    call rt_check_eq
    # rec6_3
    mov rdi, 6
    mov rsi, 3
    call raid_evoker_count
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l1215]
    call rt_check_eq
    # rwc6_3
    mov rdi, 6
    mov rsi, 3
    call raid_witch_count
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l1216]
    call rt_check_eq
    # rvx6_3
    mov rdi, 6
    mov rsi, 3
    call raid_vex_count
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1217]
    call rt_check_eq
    # rvi6_3
    mov rdi, 6
    mov rsi, 3
    call raid_vindicator_count
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l1218]
    call rt_check_eq
    # rpi6_3
    mov rdi, 6
    mov rsi, 3
    call raid_pillager_count
    mov rdi, rax
    mov rsi, 11
    lea rdx, [rip + t26_l1219]
    call rt_check_eq
    # rtr6_3
    mov rdi, 6
    mov rsi, 3
    call raid_total_raiders
    mov rdi, rax
    mov rsi, 24
    lea rdx, [rip + t26_l1220]
    call rt_check_eq
    # rrc7_1
    mov rdi, 7
    mov rsi, 1
    call raid_ravager_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1221]
    call rt_check_eq
    # rec7_1
    mov rdi, 7
    mov rsi, 1
    call raid_evoker_count
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l1222]
    call rt_check_eq
    # rwc7_1
    mov rdi, 7
    mov rsi, 1
    call raid_witch_count
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l1223]
    call rt_check_eq
    # rvx7_1
    mov rdi, 7
    mov rsi, 1
    call raid_vex_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1224]
    call rt_check_eq
    # rvi7_1
    mov rdi, 7
    mov rsi, 1
    call raid_vindicator_count
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l1225]
    call rt_check_eq
    # rpi7_1
    mov rdi, 7
    mov rsi, 1
    call raid_pillager_count
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l1226]
    call rt_check_eq
    # rtr7_1
    mov rdi, 7
    mov rsi, 1
    call raid_total_raiders
    mov rdi, rax
    mov rsi, 18
    lea rdx, [rip + t26_l1227]
    call rt_check_eq
    # rhl24_0
    mov rdi, 24
    mov rsi, 0
    call raid_raider_health
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1228]
    call rt_check_eq
    # rdm24_0
    mov rdi, 24
    mov rsi, 0
    call raid_raider_damage
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1229]
    call rt_check_eq
    # rhl24_1
    mov rdi, 24
    mov rsi, 1
    call raid_raider_health
    mov rdi, rax
    mov rsi, 24
    lea rdx, [rip + t26_l1230]
    call rt_check_eq
    # rdm24_1
    mov rdi, 24
    mov rsi, 1
    call raid_raider_damage
    mov rdi, rax
    mov rsi, 24
    lea rdx, [rip + t26_l1231]
    call rt_check_eq
    # rhl24_2
    mov rdi, 24
    mov rsi, 2
    call raid_raider_health
    mov rdi, rax
    mov rsi, 30
    lea rdx, [rip + t26_l1232]
    call rt_check_eq
    # rdm24_2
    mov rdi, 24
    mov rsi, 2
    call raid_raider_damage
    mov rdi, rax
    mov rsi, 32
    lea rdx, [rip + t26_l1233]
    call rt_check_eq
    # rhl24_3
    mov rdi, 24
    mov rsi, 3
    call raid_raider_health
    mov rdi, rax
    mov rsi, 36
    lea rdx, [rip + t26_l1234]
    call rt_check_eq
    # rdm24_3
    mov rdi, 24
    mov rsi, 3
    call raid_raider_damage
    mov rdi, rax
    mov rsi, 40
    lea rdx, [rip + t26_l1235]
    call rt_check_eq
    # rhl24_5
    mov rdi, 24
    mov rsi, 5
    call raid_raider_health
    mov rdi, rax
    mov rsi, 36
    lea rdx, [rip + t26_l1236]
    call rt_check_eq
    # rdm24_5
    mov rdi, 24
    mov rsi, 5
    call raid_raider_damage
    mov rdi, rax
    mov rsi, 40
    lea rdx, [rip + t26_l1237]
    call rt_check_eq
    # rhl0_2
    mov rdi, 0
    mov rsi, 2
    call raid_raider_health
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1238]
    call rt_check_eq
    # rdm0_2
    mov rdi, 0
    mov rsi, 2
    call raid_raider_damage
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1239]
    call rt_check_eq
    # rhl25_2
    mov rdi, 25
    mov rsi, 2
    call raid_raider_health
    mov rdi, rax
    mov rsi, 31
    lea rdx, [rip + t26_l1240]
    call rt_check_eq
    # rdm25_2
    mov rdi, 25
    mov rsi, 2
    call raid_raider_damage
    mov rdi, rax
    mov rsi, 33
    lea rdx, [rip + t26_l1241]
    call rt_check_eq
    # rxp-1_0
    mov rdi, -1
    mov rsi, 0
    call raid_raider_xp
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1242]
    call rt_check_eq
    # rxp0_0
    mov rdi, 0
    mov rsi, 0
    call raid_raider_xp
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l1243]
    call rt_check_eq
    # rxp2_0
    mov rdi, 2
    mov rsi, 0
    call raid_raider_xp
    mov rdi, rax
    mov rsi, 9
    lea rdx, [rip + t26_l1244]
    call rt_check_eq
    # rxp2_1
    mov rdi, 2
    mov rsi, 1
    call raid_raider_xp
    mov rdi, rax
    mov rsi, 19
    lea rdx, [rip + t26_l1245]
    call rt_check_eq
    # rxp7_1
    mov rdi, 7
    mov rsi, 1
    call raid_raider_xp
    mov rdi, rax
    mov rsi, 29
    lea rdx, [rip + t26_l1246]
    call rt_check_eq
    # rtx0_2
    mov rdi, 0
    mov rsi, 2
    call raid_total_xp
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1247]
    call rt_check_eq
    # rtx5_0
    mov rdi, 5
    mov rsi, 0
    call raid_total_xp
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1248]
    call rt_check_eq
    # rtx3_1
    mov rdi, 3
    mov rsi, 1
    call raid_total_xp
    mov rdi, rax
    mov rsi, 90
    lea rdx, [rip + t26_l1249]
    call rt_check_eq
    # rtx5_2
    mov rdi, 5
    mov rsi, 2
    call raid_total_xp
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t26_l1250]
    call rt_check_eq
    # rtx7_3
    mov rdi, 7
    mov rsi, 3
    call raid_total_xp
    mov rdi, rax
    mov rsi, 350
    lea rdx, [rip + t26_l1251]
    call rt_check_eq
    # rtx2_9
    mov rdi, 2
    mov rsi, 9
    call raid_total_xp
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t26_l1252]
    call rt_check_eq
    # rem0_0
    mov rdi, 0
    mov rsi, 0
    call raid_emerald_reward
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1253]
    call rt_check_eq
    # rem-1_1
    mov rdi, -1
    mov rsi, 1
    call raid_emerald_reward
    mov rdi, rax
    mov rsi, 8
    lea rdx, [rip + t26_l1254]
    call rt_check_eq
    # rem1_1
    mov rdi, 1
    mov rsi, 1
    call raid_emerald_reward
    mov rdi, rax
    mov rsi, 8
    lea rdx, [rip + t26_l1255]
    call rt_check_eq
    # rem3_2
    mov rdi, 3
    mov rsi, 2
    call raid_emerald_reward
    mov rdi, rax
    mov rsi, 21
    lea rdx, [rip + t26_l1256]
    call rt_check_eq
    # rem9_9
    mov rdi, 9
    mov rsi, 9
    call raid_emerald_reward
    mov rdi, rax
    mov rsi, 34
    lea rdx, [rip + t26_l1257]
    call rt_check_eq
    # rhd-1
    mov rdi, -1
    call raid_hero_duration
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1258]
    call rt_check_eq
    # rhd0
    mov rdi, 0
    call raid_hero_duration
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1259]
    call rt_check_eq
    # rhd1
    mov rdi, 1
    call raid_hero_duration
    mov rdi, rax
    mov rsi, 6000
    lea rdx, [rip + t26_l1260]
    call rt_check_eq
    # rhd3
    mov rdi, 3
    call raid_hero_duration
    mov rdi, rax
    mov rsi, 18000
    lea rdx, [rip + t26_l1261]
    call rt_check_eq
    # rhd9
    mov rdi, 9
    call raid_hero_duration
    mov rdi, rax
    mov rsi, 30000
    lea rdx, [rip + t26_l1262]
    call rt_check_eq
    # rhp-1
    mov rdi, -1
    call raid_hero_discount_pct
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1263]
    call rt_check_eq
    # rhp0
    mov rdi, 0
    call raid_hero_discount_pct
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1264]
    call rt_check_eq
    # rhp1
    mov rdi, 1
    call raid_hero_discount_pct
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t26_l1265]
    call rt_check_eq
    # rhp5
    mov rdi, 5
    call raid_hero_discount_pct
    mov rdi, rax
    mov rsi, 30
    lea rdx, [rip + t26_l1266]
    call rt_check_eq
    # rhp9
    mov rdi, 9
    call raid_hero_discount_pct
    mov rdi, rax
    mov rsi, 30
    lea rdx, [rip + t26_l1267]
    call rt_check_eq
    # rbd-1
    mov rdi, -1
    call raid_bad_omen_duration
    mov rdi, rax
    mov rsi, 6000
    lea rdx, [rip + t26_l1268]
    call rt_check_eq
    # rbd0
    mov rdi, 0
    call raid_bad_omen_duration
    mov rdi, rax
    mov rsi, 6000
    lea rdx, [rip + t26_l1269]
    call rt_check_eq
    # rbd4
    mov rdi, 4
    call raid_bad_omen_duration
    mov rdi, rax
    mov rsi, 30000
    lea rdx, [rip + t26_l1270]
    call rt_check_eq
    # rbd9
    mov rdi, 9
    call raid_bad_omen_duration
    mov rdi, rax
    mov rsi, 30000
    lea rdx, [rip + t26_l1271]
    call rt_check_eq
    # raid_warning_ticks
    call raid_warning_ticks
    mov rdi, rax
    mov rsi, 300
    lea rdx, [rip + t26_l1272]
    call rt_check_eq
    # raid_wave_delay
    call raid_wave_delay
    mov rdi, rax
    mov rsi, 600
    lea rdx, [rip + t26_l1273]
    call rt_check_eq
    # raid_group_spawn_delay
    call raid_group_spawn_delay
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t26_l1274]
    call rt_check_eq
    # raid_toast_ticks
    call raid_toast_ticks
    mov rdi, rax
    mov rsi, 5000
    lea rdx, [rip + t26_l1275]
    call rt_check_eq
    # raid_persist_ticks
    call raid_persist_ticks
    mov rdi, rax
    mov rsi, 48000
    lea rdx, [rip + t26_l1276]
    call rt_check_eq
    # raid_center_search_step
    call raid_center_search_step
    mov rdi, rax
    mov rsi, 16
    lea rdx, [rip + t26_l1277]
    call rt_check_eq
    # rcy64_60_70
    mov rdi, 64
    mov rsi, 60
    mov rdx, 70
    call raid_can_spawn_y
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1278]
    call rt_check_eq
    # rcy60_60_70
    mov rdi, 60
    mov rsi, 60
    mov rdx, 70
    call raid_can_spawn_y
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1279]
    call rt_check_eq
    # rcy70_60_70
    mov rdi, 70
    mov rsi, 60
    mov rdx, 70
    call raid_can_spawn_y
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1280]
    call rt_check_eq
    # rcy59_60_70
    mov rdi, 59
    mov rsi, 60
    mov rdx, 70
    call raid_can_spawn_y
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1281]
    call rt_check_eq
    # rcy71_60_70
    mov rdi, 71
    mov rsi, 60
    mov rdx, 70
    call raid_can_spawn_y
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1282]
    call rt_check_eq
    # rir-1
    mov rdi, -1
    call raid_is_raider
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1283]
    call rt_check_eq
    # rir0
    mov rdi, 0
    call raid_is_raider
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1284]
    call rt_check_eq
    # rir5
    mov rdi, 5
    call raid_is_raider
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1285]
    call rt_check_eq
    # rir6
    mov rdi, 6
    call raid_is_raider
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1286]
    call rt_check_eq
    # ris-1
    mov rdi, -1
    call raid_is_special
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1287]
    call rt_check_eq
    # ris0
    mov rdi, 0
    call raid_is_special
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1288]
    call rt_check_eq
    # ris1
    mov rdi, 1
    call raid_is_special
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1289]
    call rt_check_eq
    # ris2
    mov rdi, 2
    call raid_is_special
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1290]
    call rt_check_eq
    # ris3
    mov rdi, 3
    call raid_is_special
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1291]
    call rt_check_eq
    # ris4
    mov rdi, 4
    call raid_is_special
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1292]
    call rt_check_eq
    # ris5
    mov rdi, 5
    call raid_is_special
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1293]
    call rt_check_eq
    # ris6
    mov rdi, 6
    call raid_is_special
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1294]
    call rt_check_eq
    # rsd-1
    mov rdi, -1
    call raid_spawn_group_direction
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1295]
    call rt_check_eq
    # rsd0
    mov rdi, 0
    call raid_spawn_group_direction
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1296]
    call rt_check_eq
    # rsd3
    mov rdi, 3
    call raid_spawn_group_direction
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l1297]
    call rt_check_eq
    # rsd4
    mov rdi, 4
    call raid_spawn_group_direction
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1298]
    call rt_check_eq
    # rsd7
    mov rdi, 7
    call raid_spawn_group_direction
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l1299]
    call rt_check_eq
    # rsx0
    mov rdi, 0
    mov rsi, 10
    call raid_spawn_dx
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1300]
    call rt_check_eq
    # rsz0
    mov rdi, 0
    mov rsi, 10
    call raid_spawn_dz
    mov rdi, rax
    mov rsi, -10
    lea rdx, [rip + t26_l1301]
    call rt_check_eq
    # rsx1
    mov rdi, 1
    mov rsi, 10
    call raid_spawn_dx
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l1302]
    call rt_check_eq
    # rsz1
    mov rdi, 1
    mov rsi, 10
    call raid_spawn_dz
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1303]
    call rt_check_eq
    # rsx2
    mov rdi, 2
    mov rsi, 10
    call raid_spawn_dx
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1304]
    call rt_check_eq
    # rsz2
    mov rdi, 2
    mov rsi, 10
    call raid_spawn_dz
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l1305]
    call rt_check_eq
    # rsx3
    mov rdi, 3
    mov rsi, 10
    call raid_spawn_dx
    mov rdi, rax
    mov rsi, -10
    lea rdx, [rip + t26_l1306]
    call rt_check_eq
    # rsz3
    mov rdi, 3
    mov rsi, 10
    call raid_spawn_dz
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1307]
    call rt_check_eq
    # rsx5
    mov rdi, 5
    mov rsi, 10
    call raid_spawn_dx
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1308]
    call rt_check_eq
    # rsz5
    mov rdi, 5
    mov rsi, 10
    call raid_spawn_dz
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1309]
    call rt_check_eq
    # rgk3_4_5
    mov rdi, 3
    mov rsi, 4
    mov rdx, 5
    call raid_group_center_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1310]
    call rt_check_eq
    # rgk3_4_4
    mov rdi, 3
    mov rsi, 4
    mov rdx, 4
    call raid_group_center_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1311]
    call rt_check_eq
    # rgk0_0_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    call raid_group_center_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1312]
    call rt_check_eq
    # rgk-5_0_5
    mov rdi, -5
    mov rsi, 0
    mov rdx, 5
    call raid_group_center_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1313]
    call rt_check_eq
    # rgk5_0_5
    mov rdi, 5
    mov rsi, 0
    mov rdx, 5
    call raid_group_center_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1314]
    call rt_check_eq
    # rgk0_0_-1
    mov rdi, 0
    mov rsi, 0
    mov rdx, -1
    call raid_group_center_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1315]
    call rt_check_eq
    # rco0_4_5
    mov rdi, 0
    mov rsi, 4
    mov rdx, 5
    call raid_completed
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1316]
    call rt_check_eq
    # rco1_4_5
    mov rdi, 1
    mov rsi, 4
    mov rdx, 5
    call raid_completed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1317]
    call rt_check_eq
    # rco0_3_5
    mov rdi, 0
    mov rsi, 3
    mov rdx, 5
    call raid_completed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1318]
    call rt_check_eq
    # rco0_0_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    call raid_completed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1319]
    call rt_check_eq
    # rco0_6_5
    mov rdi, 0
    mov rsi, 6
    mov rdx, 5
    call raid_completed
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1320]
    call rt_check_eq
    # rfa3_3
    mov rdi, 3
    mov rsi, 3
    call raid_failed
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1321]
    call rt_check_eq
    # rfa2_3
    mov rdi, 2
    mov rsi, 3
    call raid_failed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1322]
    call rt_check_eq
    # rfa0_0
    mov rdi, 0
    mov rsi, 0
    call raid_failed
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1323]
    call rt_check_eq
    # rfa-1_3
    mov rdi, -1
    mov rsi, 3
    call raid_failed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1324]
    call rt_check_eq
    # rad0_0_2_5
    mov rdi, 0
    mov rsi, 0
    mov rdx, 2
    mov rcx, 5
    call raid_should_advance
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1325]
    call rt_check_eq
    # rad1_0_2_5
    mov rdi, 1
    mov rsi, 0
    mov rdx, 2
    mov rcx, 5
    call raid_should_advance
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1326]
    call rt_check_eq
    # rad0_10_2_5
    mov rdi, 0
    mov rsi, 10
    mov rdx, 2
    mov rcx, 5
    call raid_should_advance
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1327]
    call rt_check_eq
    # rad0_0_4_5
    mov rdi, 0
    mov rsi, 0
    mov rdx, 4
    mov rcx, 5
    call raid_should_advance
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1328]
    call rt_check_eq
    # rad0_0_0_5
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    mov rcx, 5
    call raid_should_advance
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1329]
    call rt_check_eq
    # rni-2_5
    mov rdi, -2
    mov rsi, 5
    call raid_next_wave_index
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1330]
    call rt_check_eq
    # rni0_5
    mov rdi, 0
    mov rsi, 5
    call raid_next_wave_index
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1331]
    call rt_check_eq
    # rni4_5
    mov rdi, 4
    mov rsi, 5
    call raid_next_wave_index
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l1332]
    call rt_check_eq
    # rni5_5
    mov rdi, 5
    mov rsi, 5
    call raid_next_wave_index
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l1333]
    call rt_check_eq
    # rni2_3
    mov rdi, 2
    mov rsi, 3
    call raid_next_wave_index
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l1334]
    call rt_check_eq
    # rrw0_5
    mov rdi, 0
    mov rsi, 5
    call raid_remaining_waves
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l1335]
    call rt_check_eq
    # rrw4_5
    mov rdi, 4
    mov rsi, 5
    call raid_remaining_waves
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1336]
    call rt_check_eq
    # rrw5_5
    mov rdi, 5
    mov rsi, 5
    call raid_remaining_waves
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1337]
    call rt_check_eq
    # rrw0_0
    mov rdi, 0
    mov rsi, 0
    call raid_remaining_waves
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1338]
    call rt_check_eq
    # rrw2_7
    mov rdi, 2
    mov rsi, 7
    call raid_remaining_waves
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l1339]
    call rt_check_eq
    # rrw-2_5
    mov rdi, -2
    mov rsi, 5
    call raid_remaining_waves
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t26_l1340]
    call rt_check_eq
    # rpp0_5
    mov rdi, 0
    mov rsi, 5
    call raid_progress_pct
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t26_l1341]
    call rt_check_eq
    # rpp4_5
    mov rdi, 4
    mov rsi, 5
    call raid_progress_pct
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t26_l1342]
    call rt_check_eq
    # rpp2_5
    mov rdi, 2
    mov rsi, 5
    call raid_progress_pct
    mov rdi, rax
    mov rsi, 60
    lea rdx, [rip + t26_l1343]
    call rt_check_eq
    # rpp0_0
    mov rdi, 0
    mov rsi, 0
    call raid_progress_pct
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1344]
    call rt_check_eq
    # rpp-5_5
    mov rdi, -5
    mov rsi, 5
    call raid_progress_pct
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1345]
    call rt_check_eq
    # rpp9_5
    mov rdi, 9
    mov rsi, 5
    call raid_progress_pct
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t26_l1346]
    call rt_check_eq
    # rpp-1_5
    mov rdi, -1
    mov rsi, 5
    call raid_progress_pct
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1347]
    call rt_check_eq
    # rop-1
    mov rdi, -1
    call raid_omen_particles
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1348]
    call rt_check_eq
    # rop0
    mov rdi, 0
    call raid_omen_particles
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1349]
    call rt_check_eq
    # rop1
    mov rdi, 1
    call raid_omen_particles
    mov rdi, rax
    mov rsi, 8
    lea rdx, [rip + t26_l1350]
    call rt_check_eq
    # rop5
    mov rdi, 5
    call raid_omen_particles
    mov rdi, rax
    mov rsi, 40
    lea rdx, [rip + t26_l1351]
    call rt_check_eq
    # rop9
    mov rdi, 9
    call raid_omen_particles
    mov rdi, rax
    mov rsi, 40
    lea rdx, [rip + t26_l1352]
    call rt_check_eq
    # rot-1
    mov rdi, -1
    call raid_omen_trigger_pct
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1353]
    call rt_check_eq
    # rot0
    mov rdi, 0
    call raid_omen_trigger_pct
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1354]
    call rt_check_eq
    # rot1
    mov rdi, 1
    call raid_omen_trigger_pct
    mov rdi, rax
    mov rsi, 40
    lea rdx, [rip + t26_l1355]
    call rt_check_eq
    # rot4
    mov rdi, 4
    call raid_omen_trigger_pct
    mov rdi, rax
    mov rsi, 70
    lea rdx, [rip + t26_l1356]
    call rt_check_eq
    # rot9
    mov rdi, 9
    call raid_omen_trigger_pct
    mov rdi, rax
    mov rsi, 80
    lea rdx, [rip + t26_l1357]
    call rt_check_eq
    # rvx-1
    mov rdi, -1
    call raid_villager_xp
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1358]
    call rt_check_eq
    # rvx0
    mov rdi, 0
    call raid_villager_xp
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1359]
    call rt_check_eq
    # rvx1
    mov rdi, 1
    call raid_villager_xp
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l1360]
    call rt_check_eq
    # rvx5
    mov rdi, 5
    call raid_villager_xp
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t26_l1361]
    call rt_check_eq
    # rvx9
    mov rdi, 9
    call raid_villager_xp
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t26_l1362]
    call rt_check_eq
    # rhpa-1
    mov rdi, -1
    call raid_hero_particles
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l1363]
    call rt_check_eq
    # rhpa0
    mov rdi, 0
    call raid_hero_particles
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l1364]
    call rt_check_eq
    # rhpa2
    mov rdi, 2
    call raid_hero_particles
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t26_l1365]
    call rt_check_eq
    # rhpa9
    mov rdi, 9
    call raid_hero_particles
    mov rdi, rax
    mov rsi, 25
    lea rdx, [rip + t26_l1366]
    call rt_check_eq
    # rcp0_1
    mov rdi, 0
    mov rsi, 1
    call raid_captain_promotion
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1367]
    call rt_check_eq
    # rcp2_1
    mov rdi, 2
    mov rsi, 1
    call raid_captain_promotion
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1368]
    call rt_check_eq
    # rcp1_1
    mov rdi, 1
    mov rsi, 1
    call raid_captain_promotion
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1369]
    call rt_check_eq
    # rcp4_1
    mov rdi, 4
    mov rsi, 1
    call raid_captain_promotion
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1370]
    call rt_check_eq
    # rcp0_0
    mov rdi, 0
    mov rsi, 0
    call raid_captain_promotion
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1371]
    call rt_check_eq
    # rcp2_0
    mov rdi, 2
    mov rsi, 0
    call raid_captain_promotion
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1372]
    call rt_check_eq
    # rcoo0_0_0_0_5
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    mov rcx, 0
    mov r8, 5
    call raid_center_offset_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1373]
    call rt_check_eq
    # rcoo3_4_0_0_5
    mov rdi, 3
    mov rsi, 4
    mov rdx, 0
    mov rcx, 0
    mov r8, 5
    call raid_center_offset_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1374]
    call rt_check_eq
    # rcoo4_4_0_0_5
    mov rdi, 4
    mov rsi, 4
    mov rdx, 0
    mov rcx, 0
    mov r8, 5
    call raid_center_offset_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1375]
    call rt_check_eq
    # rcoo10_10_5_5_8
    mov rdi, 10
    mov rsi, 10
    mov rdx, 5
    mov rcx, 5
    mov r8, 8
    call raid_center_offset_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1376]
    call rt_check_eq
    # rcoo0_0_0_0_-1
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    mov rcx, 0
    mov r8, -1
    call raid_center_offset_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1377]
    call rt_check_eq
    # rcl5_0_10
    mov rdi, 5
    mov rsi, 0
    mov rdx, 10
    call raid_clamp_y
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l1378]
    call rt_check_eq
    # rcl-5_0_10
    mov rdi, -5
    mov rsi, 0
    mov rdx, 10
    call raid_clamp_y
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1379]
    call rt_check_eq
    # rcl15_0_10
    mov rdi, 15
    mov rsi, 0
    mov rdx, 10
    call raid_clamp_y
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l1380]
    call rt_check_eq
    # rcl0_0_10
    mov rdi, 0
    mov rsi, 0
    mov rdx, 10
    call raid_clamp_y
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1381]
    call rt_check_eq
    # rga0_4
    mov rdi, 0
    mov rsi, 4
    call raid_group_angle
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1382]
    call rt_check_eq
    # rga1_4
    mov rdi, 1
    mov rsi, 4
    call raid_group_angle
    mov rdi, rax
    mov rsi, 90
    lea rdx, [rip + t26_l1383]
    call rt_check_eq
    # rga2_4
    mov rdi, 2
    mov rsi, 4
    call raid_group_angle
    mov rdi, rax
    mov rsi, 180
    lea rdx, [rip + t26_l1384]
    call rt_check_eq
    # rga4_4
    mov rdi, 4
    mov rsi, 4
    call raid_group_angle
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1385]
    call rt_check_eq
    # rga3_5
    mov rdi, 3
    mov rsi, 5
    call raid_group_angle
    mov rdi, rax
    mov rsi, 216
    lea rdx, [rip + t26_l1386]
    call rt_check_eq
    # rga0_0
    mov rdi, 0
    mov rsi, 0
    call raid_group_angle
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1387]
    call rt_check_eq
    # rga-2_3
    mov rdi, -2
    mov rsi, 3
    call raid_group_angle
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1388]
    call rt_check_eq
    # ral0
    mov rdi, 0
    call raid_angle_to_dir
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1389]
    call rt_check_eq
    # ral89
    mov rdi, 89
    call raid_angle_to_dir
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1390]
    call rt_check_eq
    # ral90
    mov rdi, 90
    call raid_angle_to_dir
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1391]
    call rt_check_eq
    # ral180
    mov rdi, 180
    call raid_angle_to_dir
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l1392]
    call rt_check_eq
    # ral270
    mov rdi, 270
    call raid_angle_to_dir
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l1393]
    call rt_check_eq
    # ral359
    mov rdi, 359
    call raid_angle_to_dir
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l1394]
    call rt_check_eq
    # ral-90
    mov rdi, -90
    call raid_angle_to_dir
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l1395]
    call rt_check_eq
    # ral360
    mov rdi, 360
    call raid_angle_to_dir
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1396]
    call rt_check_eq
    # ral725
    mov rdi, 725
    call raid_angle_to_dir
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1397]
    call rt_check_eq
    # rhgi
    call raid_hero_gift_interval
    mov rdi, rax
    mov rsi, 6000
    lea rdx, [rip + t26_l1398]
    call rt_check_eq
    # rgc2_0_1000
    mov rdi, 0
    mov rsi, 1000
    call raid_gift_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1399]
    call rt_check_eq
    # rgc2_1_6000
    mov rdi, 1
    mov rsi, 6000
    call raid_gift_count
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1400]
    call rt_check_eq
    # rgc2_2_6000
    mov rdi, 2
    mov rsi, 6000
    call raid_gift_count
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l1401]
    call rt_check_eq
    # rgc2_2_3000
    mov rdi, 2
    mov rsi, 3000
    call raid_gift_count
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1402]
    call rt_check_eq
    # rgc2_5_6000
    mov rdi, 5
    mov rsi, 6000
    call raid_gift_count
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l1403]
    call rt_check_eq
    # rgc2_9_6000
    mov rdi, 9
    mov rsi, 6000
    call raid_gift_count
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l1404]
    call rt_check_eq
    # rgc2_1_0
    mov rdi, 1
    mov rsi, 0
    call raid_gift_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1405]
    call rt_check_eq
    # rwtw-1
    mov rdi, -1
    call raid_wave_title_wave
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l1406]
    call rt_check_eq
    # rwtw0
    mov rdi, 0
    call raid_wave_title_wave
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1407]
    call rt_check_eq
    # rwtw4
    mov rdi, 4
    call raid_wave_title_wave
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l1408]
    call rt_check_eq
    # rrp-1
    mov rdi, -1
    call raid_raider_can_pickup
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1409]
    call rt_check_eq
    # rrp0
    mov rdi, 0
    call raid_raider_can_pickup
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1410]
    call rt_check_eq
    # rrp1
    mov rdi, 1
    call raid_raider_can_pickup
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1411]
    call rt_check_eq
    # rrp2
    mov rdi, 2
    call raid_raider_can_pickup
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1412]
    call rt_check_eq
    # rrp3
    mov rdi, 3
    call raid_raider_can_pickup
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1413]
    call rt_check_eq
    # rrp4
    mov rdi, 4
    call raid_raider_can_pickup
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1414]
    call rt_check_eq
    # rrp5
    mov rdi, 5
    call raid_raider_can_pickup
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1415]
    call rt_check_eq
    # rrp6
    mov rdi, 6
    call raid_raider_can_pickup
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1416]
    call rt_check_eq
    # ptc0
    mov rdi, 0
    call path_terrain_cost
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l1417]
    call rt_check_eq
    # ptc1
    mov rdi, 1
    call path_terrain_cost
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l1418]
    call rt_check_eq
    # ptc2
    mov rdi, 2
    call path_terrain_cost
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t26_l1419]
    call rt_check_eq
    # ptc3
    mov rdi, 3
    call path_terrain_cost
    mov rdi, rax
    mov rsi, 400
    lea rdx, [rip + t26_l1420]
    call rt_check_eq
    # ptc4
    mov rdi, 4
    call path_terrain_cost
    mov rdi, rax
    mov rsi, 160
    lea rdx, [rip + t26_l1421]
    call rt_check_eq
    # ptc5
    mov rdi, 5
    call path_terrain_cost
    mov rdi, rax
    mov rsi, 250
    lea rdx, [rip + t26_l1422]
    call rt_check_eq
    # ptc6
    mov rdi, 6
    call path_terrain_cost
    mov rdi, rax
    mov rsi, 80
    lea rdx, [rip + t26_l1423]
    call rt_check_eq
    # ptc7
    mov rdi, 7
    call path_terrain_cost
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t26_l1424]
    call rt_check_eq
    # ptc8
    mov rdi, 8
    call path_terrain_cost
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l1425]
    call rt_check_eq
    # ptc9
    mov rdi, 9
    call path_terrain_cost
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l1426]
    call rt_check_eq
    # ptc10
    mov rdi, 10
    call path_terrain_cost
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l1427]
    call rt_check_eq
    # ptc11
    mov rdi, 11
    call path_terrain_cost
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l1428]
    call rt_check_eq
    # ptc12
    mov rdi, 12
    call path_terrain_cost
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l1429]
    call rt_check_eq
    # ptc13
    mov rdi, 13
    call path_terrain_cost
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t26_l1430]
    call rt_check_eq
    # ptc14
    mov rdi, 14
    call path_terrain_cost
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l1431]
    call rt_check_eq
    # ptc15
    mov rdi, 15
    call path_terrain_cost
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l1432]
    call rt_check_eq
    # ptc16
    mov rdi, 16
    call path_terrain_cost
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l1433]
    call rt_check_eq
    # ptc17
    mov rdi, 17
    call path_terrain_cost
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1434]
    call rt_check_eq
    # ptc18
    mov rdi, 18
    call path_terrain_cost
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l1435]
    call rt_check_eq
    # ptc19
    mov rdi, 19
    call path_terrain_cost
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1436]
    call rt_check_eq
    # ptc20
    mov rdi, 20
    call path_terrain_cost
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l1437]
    call rt_check_eq
    # ptc21
    mov rdi, 21
    call path_terrain_cost
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1438]
    call rt_check_eq
    # ptc22
    mov rdi, 22
    call path_terrain_cost
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1439]
    call rt_check_eq
    # ptc-1
    mov rdi, -1
    call path_terrain_cost
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1440]
    call rt_check_eq
    # pnp-1
    mov rdi, -1
    call path_node_passable
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1441]
    call rt_check_eq
    # pnp0
    mov rdi, 0
    call path_node_passable
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1442]
    call rt_check_eq
    # pnp1
    mov rdi, 1
    call path_node_passable
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1443]
    call rt_check_eq
    # pnp2
    mov rdi, 2
    call path_node_passable
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1444]
    call rt_check_eq
    # pnp11
    mov rdi, 11
    call path_node_passable
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1445]
    call rt_check_eq
    # pnp17
    mov rdi, 17
    call path_node_passable
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1446]
    call rt_check_eq
    # pnp19
    mov rdi, 19
    call path_node_passable
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1447]
    call rt_check_eq
    # pnp20
    mov rdi, 20
    call path_node_passable
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1448]
    call rt_check_eq
    # pnp21
    mov rdi, 21
    call path_node_passable
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1449]
    call rt_check_eq
    # pnp22
    mov rdi, 22
    call path_node_passable
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1450]
    call rt_check_eq
    # pid15
    mov rdi, 15
    call path_is_door
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1451]
    call rt_check_eq
    # pic15
    mov rdi, 15
    call path_is_closed_door
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1452]
    call rt_check_eq
    # pid16
    mov rdi, 16
    call path_is_door
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1453]
    call rt_check_eq
    # pic16
    mov rdi, 16
    call path_is_closed_door
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1454]
    call rt_check_eq
    # pid17
    mov rdi, 17
    call path_is_door
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1455]
    call rt_check_eq
    # pic17
    mov rdi, 17
    call path_is_closed_door
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1456]
    call rt_check_eq
    # pid18
    mov rdi, 18
    call path_is_door
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1457]
    call rt_check_eq
    # pic18
    mov rdi, 18
    call path_is_closed_door
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1458]
    call rt_check_eq
    # pid19
    mov rdi, 19
    call path_is_door
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1459]
    call rt_check_eq
    # pic19
    mov rdi, 19
    call path_is_closed_door
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1460]
    call rt_check_eq
    # pid20
    mov rdi, 20
    call path_is_door
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1461]
    call rt_check_eq
    # pic20
    mov rdi, 20
    call path_is_closed_door
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1462]
    call rt_check_eq
    # pdt16_0
    mov rdi, 16
    mov rsi, 0
    call path_door_traversable
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1463]
    call rt_check_eq
    # pdt17_0
    mov rdi, 17
    mov rsi, 0
    call path_door_traversable
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1464]
    call rt_check_eq
    # pdt17_1
    mov rdi, 17
    mov rsi, 1
    call path_door_traversable
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1465]
    call rt_check_eq
    # pdt18_0
    mov rdi, 18
    mov rsi, 0
    call path_door_traversable
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1466]
    call rt_check_eq
    # pdt19_0
    mov rdi, 19
    mov rsi, 0
    call path_door_traversable
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1467]
    call rt_check_eq
    # pdt19_1
    mov rdi, 19
    mov rsi, 1
    call path_door_traversable
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1468]
    call rt_check_eq
    # pdt0_1
    mov rdi, 0
    mov rsi, 1
    call path_door_traversable
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1469]
    call rt_check_eq
    # pec2_0
    mov rdi, 2
    mov rsi, 0
    call path_effective_cost
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t26_l1470]
    call rt_check_eq
    # pec17_0
    mov rdi, 17
    mov rsi, 0
    call path_effective_cost
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1471]
    call rt_check_eq
    # pec17_1
    mov rdi, 17
    mov rsi, 1
    call path_effective_cost
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l1472]
    call rt_check_eq
    # pec19_1
    mov rdi, 19
    mov rsi, 1
    call path_effective_cost
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l1473]
    call rt_check_eq
    # pec18_0
    mov rdi, 18
    mov rsi, 0
    call path_effective_cost
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l1474]
    call rt_check_eq
    # pec21_1
    mov rdi, 21
    mov rsi, 1
    call path_effective_cost
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1475]
    call rt_check_eq
    # pec16_0
    mov rdi, 16
    mov rsi, 0
    call path_effective_cost
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l1476]
    call rt_check_eq
    # pclb0
    mov rdi, 0
    call path_is_climbable
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1477]
    call rt_check_eq
    # pclb8
    mov rdi, 8
    call path_is_climbable
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1478]
    call rt_check_eq
    # pclb9
    mov rdi, 9
    call path_is_climbable
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1479]
    call rt_check_eq
    # pclb10
    mov rdi, 10
    call path_is_climbable
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1480]
    call rt_check_eq
    # pclb11
    mov rdi, 11
    call path_is_climbable
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1481]
    call rt_check_eq
    # phz0
    mov rdi, 0
    call path_is_hazard
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1482]
    call rt_check_eq
    # phz2
    mov rdi, 2
    call path_is_hazard
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1483]
    call rt_check_eq
    # phz3
    mov rdi, 3
    call path_is_hazard
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1484]
    call rt_check_eq
    # phz4
    mov rdi, 4
    call path_is_hazard
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1485]
    call rt_check_eq
    # phz15
    mov rdi, 15
    call path_is_hazard
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1486]
    call rt_check_eq
    # phz16
    mov rdi, 16
    call path_is_hazard
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1487]
    call rt_check_eq
    # pbp-1
    mov rdi, -1
    call path_break_penalty
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1488]
    call rt_check_eq
    # pbp0
    mov rdi, 0
    call path_break_penalty
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t26_l1489]
    call rt_check_eq
    # pbp1
    mov rdi, 1
    call path_break_penalty
    mov rdi, rax
    mov rsi, 40
    lea rdx, [rip + t26_l1490]
    call rt_check_eq
    # pbp2
    mov rdi, 2
    call path_break_penalty
    mov rdi, rax
    mov rsi, 150
    lea rdx, [rip + t26_l1491]
    call rt_check_eq
    # pbp3
    mov rdi, 3
    call path_break_penalty
    mov rdi, rax
    mov rsi, 1000
    lea rdx, [rip + t26_l1492]
    call rt_check_eq
    # pbp4
    mov rdi, 4
    call path_break_penalty
    mov rdi, rax
    mov rsi, 80
    lea rdx, [rip + t26_l1493]
    call rt_check_eq
    # pbp5
    mov rdi, 5
    call path_break_penalty
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1494]
    call rt_check_eq
    # pwc0_1
    mov rdi, 0
    mov rsi, 1
    call path_water_cost
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1495]
    call rt_check_eq
    # psu0_1
    mov rdi, 0
    mov rsi, 1
    call path_swim_up_cost
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1496]
    call rt_check_eq
    # pwc-1_1
    mov rdi, -1
    mov rsi, 1
    call path_water_cost
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1497]
    call rt_check_eq
    # psu-1_1
    mov rdi, -1
    mov rsi, 1
    call path_swim_up_cost
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1498]
    call rt_check_eq
    # pwc1_0
    mov rdi, 1
    mov rsi, 0
    call path_water_cost
    mov rdi, rax
    mov rsi, 1000
    lea rdx, [rip + t26_l1499]
    call rt_check_eq
    # psu1_0
    mov rdi, 1
    mov rsi, 0
    call path_swim_up_cost
    mov rdi, rax
    mov rsi, 1000
    lea rdx, [rip + t26_l1500]
    call rt_check_eq
    # pwc1_1
    mov rdi, 1
    mov rsi, 1
    call path_water_cost
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t26_l1501]
    call rt_check_eq
    # psu1_1
    mov rdi, 1
    mov rsi, 1
    call path_swim_up_cost
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t26_l1502]
    call rt_check_eq
    # pwc3_1
    mov rdi, 3
    mov rsi, 1
    call path_water_cost
    mov rdi, rax
    mov rsi, 40
    lea rdx, [rip + t26_l1503]
    call rt_check_eq
    # psu3_1
    mov rdi, 3
    mov rsi, 1
    call path_swim_up_cost
    mov rdi, rax
    mov rsi, 40
    lea rdx, [rip + t26_l1504]
    call rt_check_eq
    # pwc4_1
    mov rdi, 4
    mov rsi, 1
    call path_water_cost
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t26_l1505]
    call rt_check_eq
    # psu4_1
    mov rdi, 4
    mov rsi, 1
    call path_swim_up_cost
    mov rdi, rax
    mov rsi, 90
    lea rdx, [rip + t26_l1506]
    call rt_check_eq
    # paw20_0
    mov rdi, 20
    mov rsi, 0
    call path_avoid_water_penalty
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t26_l1507]
    call rt_check_eq
    # paw20_1
    mov rdi, 20
    mov rsi, 1
    call path_avoid_water_penalty
    mov rdi, rax
    mov rsi, 120
    lea rdx, [rip + t26_l1508]
    call rt_check_eq
    # paw20_3
    mov rdi, 20
    mov rsi, 3
    call path_avoid_water_penalty
    mov rdi, rax
    mov rsi, 320
    lea rdx, [rip + t26_l1509]
    call rt_check_eq
    # paw0_3
    mov rdi, 0
    mov rsi, 3
    call path_avoid_water_penalty
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1510]
    call rt_check_eq
    # paw-5_1
    mov rdi, -5
    mov rsi, 1
    call path_avoid_water_penalty
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1511]
    call rt_check_eq
    # pap20_0
    mov rdi, 20
    mov rsi, 0
    call path_apply_penalty
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t26_l1512]
    call rt_check_eq
    # pap20_5
    mov rdi, 20
    mov rsi, 5
    call path_apply_penalty
    mov rdi, rax
    mov rsi, 25
    lea rdx, [rip + t26_l1513]
    call rt_check_eq
    # pap0_5
    mov rdi, 0
    mov rsi, 5
    call path_apply_penalty
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1514]
    call rt_check_eq
    # pap20_-1
    mov rdi, 20
    mov rsi, -1
    call path_apply_penalty
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t26_l1515]
    call rt_check_eq
    # pvp-10
    mov rdi, -10
    call path_vertical_penalty
    mov rdi, rax
    mov rsi, 1500
    lea rdx, [rip + t26_l1516]
    call rt_check_eq
    # pvp-5
    mov rdi, -5
    call path_vertical_penalty
    mov rdi, rax
    mov rsi, 1250
    lea rdx, [rip + t26_l1517]
    call rt_check_eq
    # pvp-4
    mov rdi, -4
    call path_vertical_penalty
    mov rdi, rax
    mov rsi, 1200
    lea rdx, [rip + t26_l1518]
    call rt_check_eq
    # pvp-3
    mov rdi, -3
    call path_vertical_penalty
    mov rdi, rax
    mov rsi, 30
    lea rdx, [rip + t26_l1519]
    call rt_check_eq
    # pvp-1
    mov rdi, -1
    call path_vertical_penalty
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l1520]
    call rt_check_eq
    # pvp0
    mov rdi, 0
    call path_vertical_penalty
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1521]
    call rt_check_eq
    # pvp1
    mov rdi, 1
    call path_vertical_penalty
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t26_l1522]
    call rt_check_eq
    # pvp3
    mov rdi, 3
    call path_vertical_penalty
    mov rdi, rax
    mov rsi, 600
    lea rdx, [rip + t26_l1523]
    call rt_check_eq
    # pmc1_0_0
    mov rdi, 1
    mov rsi, 0
    mov rdx, 0
    call path_move_cost
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l1524]
    call rt_check_eq
    # pmc2_1_0
    mov rdi, 2
    mov rsi, 1
    mov rdx, 0
    call path_move_cost
    mov rdi, rax
    mov rsi, 220
    lea rdx, [rip + t26_l1525]
    call rt_check_eq
    # pmc2_2_0
    mov rdi, 2
    mov rsi, 2
    mov rdx, 0
    call path_move_cost
    mov rdi, rax
    mov rsi, 420
    lea rdx, [rip + t26_l1526]
    call rt_check_eq
    # pmc16_0_0
    mov rdi, 16
    mov rsi, 0
    mov rdx, 0
    call path_move_cost
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l1527]
    call rt_check_eq
    # pmc17_0_0
    mov rdi, 17
    mov rsi, 0
    mov rdx, 0
    call path_move_cost
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1528]
    call rt_check_eq
    # pmc17_0_1
    mov rdi, 17
    mov rsi, 0
    mov rdx, 1
    call path_move_cost
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l1529]
    call rt_check_eq
    # pmc2_-2_0
    mov rdi, 2
    mov rsi, -2
    mov rdx, 0
    call path_move_cost
    mov rdi, rax
    mov rsi, 40
    lea rdx, [rip + t26_l1530]
    call rt_check_eq
    # pmc2_-5_0
    mov rdi, 2
    mov rsi, -5
    mov rdx, 0
    call path_move_cost
    mov rdi, rax
    mov rsi, 1270
    lea rdx, [rip + t26_l1531]
    call rt_check_eq
    # psc1_11_0_0
    mov rdi, 1
    mov rsi, 11
    mov rdx, 0
    mov rcx, 0
    call path_step_cost
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t26_l1532]
    call rt_check_eq
    # psc2_6_0_0
    mov rdi, 2
    mov rsi, 6
    mov rdx, 0
    mov rcx, 0
    call path_step_cost
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t26_l1533]
    call rt_check_eq
    # psc2_11_1_0
    mov rdi, 2
    mov rsi, 11
    mov rdx, 1
    mov rcx, 0
    call path_step_cost
    mov rdi, rax
    mov rsi, 212
    lea rdx, [rip + t26_l1534]
    call rt_check_eq
    # psc17_1_0_0
    mov rdi, 17
    mov rsi, 1
    mov rdx, 0
    mov rcx, 0
    call path_step_cost
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1535]
    call rt_check_eq
    # psc1_17_0_1
    mov rdi, 1
    mov rsi, 17
    mov rdx, 0
    mov rcx, 1
    call path_step_cost
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l1536]
    call rt_check_eq
    # psc2_6_-2_0
    mov rdi, 2
    mov rsi, 6
    mov rdx, -2
    mov rcx, 0
    call path_step_cost
    mov rdi, rax
    mov rsi, 70
    lea rdx, [rip + t26_l1537]
    call rt_check_eq
    # pab-5
    mov rdi, -5
    call path_abs
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l1538]
    call rt_check_eq
    # pab0
    mov rdi, 0
    call path_abs
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1539]
    call rt_check_eq
    # pab5
    mov rdi, 5
    call path_abs
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l1540]
    call rt_check_eq
    # phm3_4_0
    mov rdi, 3
    mov rsi, 4
    mov rdx, 0
    call path_heuristic_manhattan
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t26_l1541]
    call rt_check_eq
    # phc3_4_0
    mov rdi, 3
    mov rsi, 4
    mov rdx, 0
    call path_heuristic_chebyshev
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l1542]
    call rt_check_eq
    # pho3_4_0
    mov rdi, 3
    mov rsi, 4
    mov rdx, 0
    call path_heuristic_octile1000
    mov rdi, rax
    mov rsi, 5242
    lea rdx, [rip + t26_l1543]
    call rt_check_eq
    # phe3_4_0
    mov rdi, 3
    mov rsi, 4
    mov rdx, 0
    call path_heuristic_euclid_sq
    mov rdi, rax
    mov rsi, 25
    lea rdx, [rip + t26_l1544]
    call rt_check_eq
    # phm1_2_3
    mov rdi, 1
    mov rsi, 2
    mov rdx, 3
    call path_heuristic_manhattan
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t26_l1545]
    call rt_check_eq
    # phc1_2_3
    mov rdi, 1
    mov rsi, 2
    mov rdx, 3
    call path_heuristic_chebyshev
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l1546]
    call rt_check_eq
    # pho1_2_3
    mov rdi, 1
    mov rsi, 2
    mov rdx, 3
    call path_heuristic_octile1000
    mov rdi, rax
    mov rsi, 4146
    lea rdx, [rip + t26_l1547]
    call rt_check_eq
    # phe1_2_3
    mov rdi, 1
    mov rsi, 2
    mov rdx, 3
    call path_heuristic_euclid_sq
    mov rdi, rax
    mov rsi, 14
    lea rdx, [rip + t26_l1548]
    call rt_check_eq
    # phm-1_-2_-3
    mov rdi, -1
    mov rsi, -2
    mov rdx, -3
    call path_heuristic_manhattan
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t26_l1549]
    call rt_check_eq
    # phc-1_-2_-3
    mov rdi, -1
    mov rsi, -2
    mov rdx, -3
    call path_heuristic_chebyshev
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l1550]
    call rt_check_eq
    # pho-1_-2_-3
    mov rdi, -1
    mov rsi, -2
    mov rdx, -3
    call path_heuristic_octile1000
    mov rdi, rax
    mov rsi, 4146
    lea rdx, [rip + t26_l1551]
    call rt_check_eq
    # phe-1_-2_-3
    mov rdi, -1
    mov rsi, -2
    mov rdx, -3
    call path_heuristic_euclid_sq
    mov rdi, rax
    mov rsi, 14
    lea rdx, [rip + t26_l1552]
    call rt_check_eq
    # phm0_0_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    call path_heuristic_manhattan
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1553]
    call rt_check_eq
    # phc0_0_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    call path_heuristic_chebyshev
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1554]
    call rt_check_eq
    # pho0_0_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    call path_heuristic_octile1000
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1555]
    call rt_check_eq
    # phe0_0_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    call path_heuristic_euclid_sq
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1556]
    call rt_check_eq
    # phm-3_-4_-5
    mov rdi, -3
    mov rsi, -4
    mov rdx, -5
    call path_heuristic_manhattan
    mov rdi, rax
    mov rsi, 12
    lea rdx, [rip + t26_l1557]
    call rt_check_eq
    # phc-3_-4_-5
    mov rdi, -3
    mov rsi, -4
    mov rdx, -5
    call path_heuristic_chebyshev
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l1558]
    call rt_check_eq
    # pho-3_-4_-5
    mov rdi, -3
    mov rsi, -4
    mov rdx, -5
    call path_heuristic_octile1000
    mov rdi, rax
    mov rsi, 7610
    lea rdx, [rip + t26_l1559]
    call rt_check_eq
    # phe-3_-4_-5
    mov rdi, -3
    mov rsi, -4
    mov rdx, -5
    call path_heuristic_euclid_sq
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t26_l1560]
    call rt_check_eq
    # phm5_-1_2
    mov rdi, 5
    mov rsi, -1
    mov rdx, 2
    call path_heuristic_manhattan
    mov rdi, rax
    mov rsi, 8
    lea rdx, [rip + t26_l1561]
    call rt_check_eq
    # phc5_-1_2
    mov rdi, 5
    mov rsi, -1
    mov rdx, 2
    call path_heuristic_chebyshev
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l1562]
    call rt_check_eq
    # pho5_-1_2
    mov rdi, 5
    mov rsi, -1
    mov rdx, 2
    call path_heuristic_octile1000
    mov rdi, rax
    mov rsi, 6146
    lea rdx, [rip + t26_l1563]
    call rt_check_eq
    # phe5_-1_2
    mov rdi, 5
    mov rsi, -1
    mov rdx, 2
    call path_heuristic_euclid_sq
    mov rdi, rax
    mov rsi, 30
    lea rdx, [rip + t26_l1564]
    call rt_check_eq
    # phv3_4_0_0
    mov rdi, 3
    mov rsi, 4
    mov rdx, 0
    mov rcx, 0
    call path_heuristic
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t26_l1565]
    call rt_check_eq
    # phv3_4_0_1
    mov rdi, 3
    mov rsi, 4
    mov rdx, 0
    mov rcx, 1
    call path_heuristic
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l1566]
    call rt_check_eq
    # phv3_4_0_2
    mov rdi, 3
    mov rsi, 4
    mov rdx, 0
    mov rcx, 2
    call path_heuristic
    mov rdi, rax
    mov rsi, 5242
    lea rdx, [rip + t26_l1567]
    call rt_check_eq
    # phv3_4_0_3
    mov rdi, 3
    mov rsi, 4
    mov rdx, 0
    mov rcx, 3
    call path_heuristic
    mov rdi, rax
    mov rsi, 25
    lea rdx, [rip + t26_l1568]
    call rt_check_eq
    # phv3_4_0_4
    mov rdi, 3
    mov rsi, 4
    mov rdx, 0
    mov rcx, 4
    call path_heuristic
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1569]
    call rt_check_eq
    # phv-2_3_-4_0
    mov rdi, -2
    mov rsi, 3
    mov rdx, -4
    mov rcx, 0
    call path_heuristic
    mov rdi, rax
    mov rsi, 9
    lea rdx, [rip + t26_l1570]
    call rt_check_eq
    # phv-2_3_-4_1
    mov rdi, -2
    mov rsi, 3
    mov rdx, -4
    mov rcx, 1
    call path_heuristic
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l1571]
    call rt_check_eq
    # phv-2_3_-4_2
    mov rdi, -2
    mov rsi, 3
    mov rdx, -4
    mov rcx, 2
    call path_heuristic
    mov rdi, rax
    mov rsi, 5878
    lea rdx, [rip + t26_l1572]
    call rt_check_eq
    # phv-2_3_-4_3
    mov rdi, -2
    mov rsi, 3
    mov rdx, -4
    mov rcx, 3
    call path_heuristic
    mov rdi, rax
    mov rsi, 29
    lea rdx, [rip + t26_l1573]
    call rt_check_eq
    # pew3_4_0_5
    mov rdi, 3
    mov rsi, 4
    mov rdx, 0
    mov rcx, 5
    call path_euclid_within
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1574]
    call rt_check_eq
    # pew3_4_0_4
    mov rdi, 3
    mov rsi, 4
    mov rdx, 0
    mov rcx, 4
    call path_euclid_within
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1575]
    call rt_check_eq
    # pew0_0_0_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    mov rcx, 0
    call path_euclid_within
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1576]
    call rt_check_eq
    # pew1_1_1_1
    mov rdi, 1
    mov rsi, 1
    mov rdx, 1
    mov rcx, 1
    call path_euclid_within
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1577]
    call rt_check_eq
    # pew0_0_0_-1
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    mov rcx, -1
    call path_euclid_within
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1578]
    call rt_check_eq
    # pew2_2_2_3
    mov rdi, 2
    mov rsi, 2
    mov rdx, 2
    mov rcx, 3
    call path_euclid_within
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1579]
    call rt_check_eq
    # pdi1_1_0
    mov rdi, 1
    mov rsi, 1
    mov rdx, 0
    call path_is_diagonal
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1580]
    call rt_check_eq
    # pdi1_0_1
    mov rdi, 1
    mov rsi, 0
    mov rdx, 1
    call path_is_diagonal
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1581]
    call rt_check_eq
    # pdi0_1_1
    mov rdi, 0
    mov rsi, 1
    mov rdx, 1
    call path_is_diagonal
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1582]
    call rt_check_eq
    # pdi1_1_1
    mov rdi, 1
    mov rsi, 1
    mov rdx, 1
    call path_is_diagonal
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1583]
    call rt_check_eq
    # pdi1_0_0
    mov rdi, 1
    mov rsi, 0
    mov rdx, 0
    call path_is_diagonal
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1584]
    call rt_check_eq
    # pdi2_1_0
    mov rdi, 2
    mov rsi, 1
    mov rdx, 0
    call path_is_diagonal
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1585]
    call rt_check_eq
    # pdi0_0_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    call path_is_diagonal
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1586]
    call rt_check_eq
    # pdi-1_-1_0
    mov rdi, -1
    mov rsi, -1
    mov rdx, 0
    call path_is_diagonal
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1587]
    call rt_check_eq
    # pdi0_-1_1
    mov rdi, 0
    mov rsi, -1
    mov rdx, 1
    call path_is_diagonal
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1588]
    call rt_check_eq
    # pdi2_2_2
    mov rdi, 2
    mov rsi, 2
    mov rdx, 2
    call path_is_diagonal
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1589]
    call rt_check_eq
    # pco1_1
    mov rdi, 1
    mov rsi, 1
    call path_corner_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1590]
    call rt_check_eq
    # pco1_0
    mov rdi, 1
    mov rsi, 0
    call path_corner_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1591]
    call rt_check_eq
    # pco0_1
    mov rdi, 0
    mov rsi, 1
    call path_corner_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1592]
    call rt_check_eq
    # pco0_0
    mov rdi, 0
    mov rsi, 0
    call path_corner_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1593]
    call rt_check_eq
    # pco5_5
    mov rdi, 5
    mov rsi, 5
    call path_corner_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1594]
    call rt_check_eq
    # pdc10_1
    mov rdi, 10
    mov rsi, 1
    call path_diagonal_cost
    mov rdi, rax
    mov rsi, 14
    lea rdx, [rip + t26_l1595]
    call rt_check_eq
    # pdc100_1
    mov rdi, 100
    mov rsi, 1
    call path_diagonal_cost
    mov rdi, rax
    mov rsi, 141
    lea rdx, [rip + t26_l1596]
    call rt_check_eq
    # pdc10_0
    mov rdi, 10
    mov rsi, 0
    call path_diagonal_cost
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l1597]
    call rt_check_eq
    # pdc0_1
    mov rdi, 0
    mov rsi, 1
    call path_diagonal_cost
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l1598]
    call rt_check_eq
    # pdc-5_1
    mov rdi, -5
    mov rsi, 1
    call path_diagonal_cost
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l1599]
    call rt_check_eq
    # pfc10_20
    mov rdi, 10
    mov rsi, 20
    call path_f_cost
    mov rdi, rax
    mov rsi, 30
    lea rdx, [rip + t26_l1600]
    call rt_check_eq
    # pfc0_0
    mov rdi, 0
    mov rsi, 0
    call path_f_cost
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1601]
    call rt_check_eq
    # ptb10_10_12_8
    mov rdi, 10
    mov rsi, 10
    mov rdx, 12
    mov rcx, 8
    call path_tie_better
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1602]
    call rt_check_eq
    # ptb12_8_10_10
    mov rdi, 12
    mov rsi, 8
    mov rdx, 10
    mov rcx, 10
    call path_tie_better
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1603]
    call rt_check_eq
    # ptb5_5_6_6
    mov rdi, 5
    mov rsi, 5
    mov rdx, 6
    mov rcx, 6
    call path_tie_better
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1604]
    call rt_check_eq
    # ptb6_6_5_5
    mov rdi, 6
    mov rsi, 6
    mov rdx, 5
    mov rcx, 5
    call path_tie_better
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1605]
    call rt_check_eq
    # ptb5_5_5_5
    mov rdi, 5
    mov rsi, 5
    mov rdx, 5
    mov rcx, 5
    call path_tie_better
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1606]
    call rt_check_eq
    # ptb10_10_8_12
    mov rdi, 10
    mov rsi, 10
    mov rdx, 8
    mov rcx, 12
    call path_tie_better
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1607]
    call rt_check_eq
    # pfw10_20_100
    mov rdi, 10
    mov rsi, 20
    mov rdx, 100
    call path_f_weighted
    mov rdi, rax
    mov rsi, 12000
    lea rdx, [rip + t26_l1608]
    call rt_check_eq
    # pfw10_20_50
    mov rdi, 10
    mov rsi, 20
    mov rdx, 50
    call path_f_weighted
    mov rdi, rax
    mov rsi, 12000
    lea rdx, [rip + t26_l1609]
    call rt_check_eq
    # pfw10_20_3000
    mov rdi, 10
    mov rsi, 20
    mov rdx, 3000
    call path_f_weighted
    mov rdi, rax
    mov rsi, 70000
    lea rdx, [rip + t26_l1610]
    call rt_check_eq
    # pfw10_20_5000
    mov rdi, 10
    mov rsi, 20
    mov rdx, 5000
    call path_f_weighted
    mov rdi, rax
    mov rsi, 70000
    lea rdx, [rip + t26_l1611]
    call rt_check_eq
    # ppb10_20_1000_12_18
    mov rdi, 10
    mov rsi, 20
    mov rdx, 1000
    mov rcx, 12
    mov r8, 18
    call path_priority_better
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1612]
    call rt_check_eq
    # ppb12_18_1000_10_20
    mov rdi, 12
    mov rsi, 18
    mov rdx, 1000
    mov rcx, 10
    mov r8, 20
    call path_priority_better
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1613]
    call rt_check_eq
    # ppb10_20_1000_10_21
    mov rdi, 10
    mov rsi, 20
    mov rdx, 1000
    mov rcx, 10
    mov r8, 21
    call path_priority_better
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1614]
    call rt_check_eq
    # ppb10_21_1000_10_20
    mov rdi, 10
    mov rsi, 21
    mov rdx, 1000
    mov rcx, 10
    mov r8, 20
    call path_priority_better
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1615]
    call rt_check_eq
    # ppb20_10_1000_15_16
    mov rdi, 20
    mov rsi, 10
    mov rdx, 1000
    mov rcx, 15
    mov r8, 16
    call path_priority_better
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1616]
    call rt_check_eq
    # pmi-1_0
    mov rdi, -1
    mov rsi, 0
    call path_max_iterations
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t26_l1617]
    call rt_check_eq
    # pmi0_0
    mov rdi, 0
    mov rsi, 0
    call path_max_iterations
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t26_l1618]
    call rt_check_eq
    # pmi10_0
    mov rdi, 10
    mov rsi, 0
    call path_max_iterations
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t26_l1619]
    call rt_check_eq
    # pmi50_10
    mov rdi, 50
    mov rsi, 10
    call path_max_iterations
    mov rdi, rax
    mov rsi, 220
    lea rdx, [rip + t26_l1620]
    call rt_check_eq
    # pmi100000_0
    mov rdi, 100000
    mov rsi, 0
    call path_max_iterations
    mov rdi, rax
    mov rsi, 20000
    lea rdx, [rip + t26_l1621]
    call rt_check_eq
    # pmi10_-5
    mov rdi, 10
    mov rsi, -5
    call path_max_iterations
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t26_l1622]
    call rt_check_eq
    # pmi30_5
    mov rdi, 30
    mov rsi, 5
    call path_max_iterations
    mov rdi, rax
    mov rsi, 130
    lea rdx, [rip + t26_l1623]
    call rt_check_eq
    # pst1_100_10
    mov rdi, 1
    mov rsi, 100
    mov rdx, 10
    call path_stuck
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1624]
    call rt_check_eq
    # pst0_9_10
    mov rdi, 0
    mov rsi, 9
    mov rdx, 10
    call path_stuck
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1625]
    call rt_check_eq
    # pst0_10_10
    mov rdi, 0
    mov rsi, 10
    mov rdx, 10
    call path_stuck
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1626]
    call rt_check_eq
    # pst0_100_0
    mov rdi, 0
    mov rsi, 100
    mov rdx, 0
    call path_stuck
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1627]
    call rt_check_eq
    # pst0_0_10
    mov rdi, 0
    mov rsi, 0
    mov rdx, 10
    call path_stuck
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1628]
    call rt_check_eq
    # pst0_5_10
    mov rdi, 0
    mov rsi, 5
    mov rdx, 10
    call path_stuck
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1629]
    call rt_check_eq
    # psr10_20_0
    mov rdi, 10
    mov rsi, 20
    mov rdx, 0
    call path_should_recalc
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1630]
    call rt_check_eq
    # psr10_20_1
    mov rdi, 10
    mov rsi, 20
    mov rdx, 1
    call path_should_recalc
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1631]
    call rt_check_eq
    # psr10_21_0
    mov rdi, 10
    mov rsi, 21
    mov rdx, 0
    call path_should_recalc
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1632]
    call rt_check_eq
    # psr0_20_0
    mov rdi, 0
    mov rsi, 20
    mov rdx, 0
    call path_should_recalc
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1633]
    call rt_check_eq
    # psr5_0_0
    mov rdi, 5
    mov rsi, 0
    mov rdx, 0
    call path_should_recalc
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1634]
    call rt_check_eq
    # psr5_10_0
    mov rdi, 5
    mov rsi, 10
    mov rdx, 0
    call path_should_recalc
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1635]
    call rt_check_eq
    # pcs0_1
    mov rdi, 0
    mov rsi, 1
    call path_can_step_up
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1636]
    call rt_check_eq
    # pcs1_1
    mov rdi, 1
    mov rsi, 1
    call path_can_step_up
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1637]
    call rt_check_eq
    # pcs2_1
    mov rdi, 2
    mov rsi, 1
    call path_can_step_up
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1638]
    call rt_check_eq
    # pcs-5_1
    mov rdi, -5
    mov rsi, 1
    call path_can_step_up
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1639]
    call rt_check_eq
    # pcs0_-1
    mov rdi, 0
    mov rsi, -1
    call path_can_step_up
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1640]
    call rt_check_eq
    # pcs0_0
    mov rdi, 0
    mov rsi, 0
    call path_can_step_up
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1641]
    call rt_check_eq
    # pcs1_0
    mov rdi, 1
    mov rsi, 0
    call path_can_step_up
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1642]
    call rt_check_eq
    # pcd0_3
    mov rdi, 0
    mov rsi, 3
    call path_can_drop
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1643]
    call rt_check_eq
    # pcd3_3
    mov rdi, 3
    mov rsi, 3
    call path_can_drop
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1644]
    call rt_check_eq
    # pcd4_3
    mov rdi, 4
    mov rsi, 3
    call path_can_drop
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1645]
    call rt_check_eq
    # pcd-1_3
    mov rdi, -1
    mov rsi, 3
    call path_can_drop
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1646]
    call rt_check_eq
    # pcd0_-1
    mov rdi, 0
    mov rsi, -1
    call path_can_drop
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1647]
    call rt_check_eq
    # pcd2_0
    mov rdi, 2
    mov rsi, 0
    call path_can_drop
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1648]
    call rt_check_eq
    # ppk0_0_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    call path_pack
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1649]
    call rt_check_eq
    # pux0_0_0
    mov rdi, 0
    call path_unpack_x
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1650]
    call rt_check_eq
    # puy0_0_0
    mov rdi, 0
    call path_unpack_y
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1651]
    call rt_check_eq
    # puz0_0_0
    mov rdi, 0
    call path_unpack_z
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1652]
    call rt_check_eq
    # ppk1_2_3
    mov rdi, 1
    mov rsi, 2
    mov rdx, 3
    call path_pack
    mov rdi, rax
    mov rsi, 4400193994755
    lea rdx, [rip + t26_l1653]
    call rt_check_eq
    # pux1_2_3
    mov rdi, 4400193994755
    call path_unpack_x
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1654]
    call rt_check_eq
    # puy1_2_3
    mov rdi, 4400193994755
    call path_unpack_y
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l1655]
    call rt_check_eq
    # puz1_2_3
    mov rdi, 4400193994755
    call path_unpack_z
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l1656]
    call rt_check_eq
    # ppk123456_64_789012
    mov rdi, 123456
    mov rsi, 64
    mov rdx, 789012
    call path_pack
    mov rdi, rax
    mov rsi, 542965298795121172
    lea rdx, [rip + t26_l1657]
    call rt_check_eq
    # pux123456_64_789012
    mov rdi, 542965298795121172
    call path_unpack_x
    mov rdi, rax
    mov rsi, 123456
    lea rdx, [rip + t26_l1658]
    call rt_check_eq
    # puy123456_64_789012
    mov rdi, 542965298795121172
    call path_unpack_y
    mov rdi, rax
    mov rsi, 64
    lea rdx, [rip + t26_l1659]
    call rt_check_eq
    # puz123456_64_789012
    mov rdi, 542965298795121172
    call path_unpack_z
    mov rdi, rax
    mov rsi, 789012
    lea rdx, [rip + t26_l1660]
    call rt_check_eq
    # ppk2097151_4095_1073741823
    mov rdi, 2097151
    mov rsi, 4095
    mov rdx, 1073741823
    call path_pack
    mov rdi, rax
    mov rsi, 9223372036854775807
    lea rdx, [rip + t26_l1661]
    call rt_check_eq
    # pux2097151_4095_1073741823
    mov rdi, 9223372036854775807
    call path_unpack_x
    mov rdi, rax
    mov rsi, 2097151
    lea rdx, [rip + t26_l1662]
    call rt_check_eq
    # puy2097151_4095_1073741823
    mov rdi, 9223372036854775807
    call path_unpack_y
    mov rdi, rax
    mov rsi, 4095
    lea rdx, [rip + t26_l1663]
    call rt_check_eq
    # puz2097151_4095_1073741823
    mov rdi, 9223372036854775807
    call path_unpack_z
    mov rdi, rax
    mov rsi, 1073741823
    lea rdx, [rip + t26_l1664]
    call rt_check_eq
    # ppk100_-5_200000
    mov rdi, 100
    mov rsi, -5
    mov rdx, 200000
    call path_pack
    mov rdi, rax
    mov rsi, 444197329112384
    lea rdx, [rip + t26_l1665]
    call rt_check_eq
    # pux100_-5_200000
    mov rdi, 444197329112384
    call path_unpack_x
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t26_l1666]
    call rt_check_eq
    # puy100_-5_200000
    mov rdi, 444197329112384
    call path_unpack_y
    mov rdi, rax
    mov rsi, 4091
    lea rdx, [rip + t26_l1667]
    call rt_check_eq
    # puz100_-5_200000
    mov rdi, 444197329112384
    call path_unpack_z
    mov rdi, rax
    mov rsi, 200000
    lea rdx, [rip + t26_l1668]
    call rt_check_eq
    # pd80_0
    mov rdi, 0
    mov rsi, 0
    call path_dir8
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l1669]
    call rt_check_eq
    # pd80_-5
    mov rdi, 0
    mov rsi, -5
    call path_dir8
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1670]
    call rt_check_eq
    # pd81_-1
    mov rdi, 1
    mov rsi, -1
    call path_dir8
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1671]
    call rt_check_eq
    # pd85_0
    mov rdi, 5
    mov rsi, 0
    call path_dir8
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l1672]
    call rt_check_eq
    # pd81_1
    mov rdi, 1
    mov rsi, 1
    call path_dir8
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l1673]
    call rt_check_eq
    # pd80_5
    mov rdi, 0
    mov rsi, 5
    call path_dir8
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l1674]
    call rt_check_eq
    # pd8-1_1
    mov rdi, -1
    mov rsi, 1
    call path_dir8
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l1675]
    call rt_check_eq
    # pd8-5_0
    mov rdi, -5
    mov rsi, 0
    call path_dir8
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t26_l1676]
    call rt_check_eq
    # pd8-1_-1
    mov rdi, -1
    mov rsi, -1
    call path_dir8
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t26_l1677]
    call rt_check_eq
    # pd83_-2
    mov rdi, 3
    mov rsi, -2
    call path_dir8
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1678]
    call rt_check_eq
    # pd83_2
    mov rdi, 3
    mov rsi, 2
    call path_dir8
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l1679]
    call rt_check_eq
    # pdx0
    mov rdi, 0
    call path_dir_dx
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1680]
    call rt_check_eq
    # pdz0
    mov rdi, 0
    call path_dir_dz
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l1681]
    call rt_check_eq
    # pdx1
    mov rdi, 1
    call path_dir_dx
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1682]
    call rt_check_eq
    # pdz1
    mov rdi, 1
    call path_dir_dz
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l1683]
    call rt_check_eq
    # pdx2
    mov rdi, 2
    call path_dir_dx
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1684]
    call rt_check_eq
    # pdz2
    mov rdi, 2
    call path_dir_dz
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1685]
    call rt_check_eq
    # pdx3
    mov rdi, 3
    call path_dir_dx
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1686]
    call rt_check_eq
    # pdz3
    mov rdi, 3
    call path_dir_dz
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1687]
    call rt_check_eq
    # pdx4
    mov rdi, 4
    call path_dir_dx
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1688]
    call rt_check_eq
    # pdz4
    mov rdi, 4
    call path_dir_dz
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1689]
    call rt_check_eq
    # pdx5
    mov rdi, 5
    call path_dir_dx
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l1690]
    call rt_check_eq
    # pdz5
    mov rdi, 5
    call path_dir_dz
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1691]
    call rt_check_eq
    # pdx6
    mov rdi, 6
    call path_dir_dx
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l1692]
    call rt_check_eq
    # pdz6
    mov rdi, 6
    call path_dir_dz
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1693]
    call rt_check_eq
    # pdx7
    mov rdi, 7
    call path_dir_dx
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l1694]
    call rt_check_eq
    # pdz7
    mov rdi, 7
    call path_dir_dz
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l1695]
    call rt_check_eq
    # pdx-1
    mov rdi, -1
    call path_dir_dx
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1696]
    call rt_check_eq
    # pdz-1
    mov rdi, -1
    call path_dir_dz
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1697]
    call rt_check_eq
    # pdx8
    mov rdi, 8
    call path_dir_dx
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1698]
    call rt_check_eq
    # pdz8
    mov rdi, 8
    call path_dir_dz
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1699]
    call rt_check_eq
    # prd0_1
    mov rdi, 0
    mov rsi, 1
    call path_rotate_dir
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1700]
    call rt_check_eq
    # prd7_1
    mov rdi, 7
    mov rsi, 1
    call path_rotate_dir
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1701]
    call rt_check_eq
    # prd2_3
    mov rdi, 2
    mov rsi, 3
    call path_rotate_dir
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l1702]
    call rt_check_eq
    # prd3_-1
    mov rdi, 3
    mov rsi, -1
    call path_rotate_dir
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l1703]
    call rt_check_eq
    # prd1_9
    mov rdi, 1
    mov rsi, 9
    call path_rotate_dir
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l1704]
    call rt_check_eq
    # prd0_-1
    mov rdi, 0
    mov rsi, -1
    call path_rotate_dir
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t26_l1705]
    call rt_check_eq
    # prd-1_1
    mov rdi, -1
    mov rsi, 1
    call path_rotate_dir
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l1706]
    call rt_check_eq
    # prd8_1
    mov rdi, 8
    mov rsi, 1
    call path_rotate_dir
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l1707]
    call rt_check_eq
    # prd3_8
    mov rdi, 3
    mov rsi, 8
    call path_rotate_dir
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l1708]
    call rt_check_eq
    # pop-1
    mov rdi, -1
    call path_opposite_dir
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l1709]
    call rt_check_eq
    # pop0
    mov rdi, 0
    call path_opposite_dir
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l1710]
    call rt_check_eq
    # pop1
    mov rdi, 1
    call path_opposite_dir
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t26_l1711]
    call rt_check_eq
    # pop2
    mov rdi, 2
    call path_opposite_dir
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t26_l1712]
    call rt_check_eq
    # pop3
    mov rdi, 3
    call path_opposite_dir
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t26_l1713]
    call rt_check_eq
    # pop4
    mov rdi, 4
    call path_opposite_dir
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1714]
    call rt_check_eq
    # pop5
    mov rdi, 5
    call path_opposite_dir
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1715]
    call rt_check_eq
    # pop6
    mov rdi, 6
    call path_opposite_dir
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l1716]
    call rt_check_eq
    # pop7
    mov rdi, 7
    call path_opposite_dir
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t26_l1717]
    call rt_check_eq
    # pop8
    mov rdi, 8
    call path_opposite_dir
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l1718]
    call rt_check_eq
    # pch0
    mov rdi, 0
    call path_chunk_of
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1719]
    call rt_check_eq
    # pch15
    mov rdi, 15
    call path_chunk_of
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1720]
    call rt_check_eq
    # pch16
    mov rdi, 16
    call path_chunk_of
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1721]
    call rt_check_eq
    # pch31
    mov rdi, 31
    call path_chunk_of
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1722]
    call rt_check_eq
    # pch-1
    mov rdi, -1
    call path_chunk_of
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l1723]
    call rt_check_eq
    # pch-16
    mov rdi, -16
    call path_chunk_of
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l1724]
    call rt_check_eq
    # pch-17
    mov rdi, -17
    call path_chunk_of
    mov rdi, rax
    mov rsi, -2
    lea rdx, [rip + t26_l1725]
    call rt_check_eq
    # pch100
    mov rdi, 100
    call path_chunk_of
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t26_l1726]
    call rt_check_eq
    # pch-100
    mov rdi, -100
    call path_chunk_of
    mov rdi, rax
    mov rsi, -7
    lea rdx, [rip + t26_l1727]
    call rt_check_eq
    # plo0
    mov rdi, 0
    call path_local_of
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1728]
    call rt_check_eq
    # plo15
    mov rdi, 15
    call path_local_of
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t26_l1729]
    call rt_check_eq
    # plo16
    mov rdi, 16
    call path_local_of
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1730]
    call rt_check_eq
    # plo31
    mov rdi, 31
    call path_local_of
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t26_l1731]
    call rt_check_eq
    # plo-1
    mov rdi, -1
    call path_local_of
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t26_l1732]
    call rt_check_eq
    # plo-16
    mov rdi, -16
    call path_local_of
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1733]
    call rt_check_eq
    # plo-17
    mov rdi, -17
    call path_local_of
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t26_l1734]
    call rt_check_eq
    # pre0
    mov rdi, 0
    call path_region_of
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1735]
    call rt_check_eq
    # pre511
    mov rdi, 511
    call path_region_of
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1736]
    call rt_check_eq
    # pre512
    mov rdi, 512
    call path_region_of
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1737]
    call rt_check_eq
    # pre-1
    mov rdi, -1
    call path_region_of
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l1738]
    call rt_check_eq
    # pre-512
    mov rdi, -512
    call path_region_of
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t26_l1739]
    call rt_check_eq
    # pre-513
    mov rdi, -513
    call path_region_of
    mov rdi, rax
    mov rsi, -2
    lea rdx, [rip + t26_l1740]
    call rt_check_eq
    # pre1000
    mov rdi, 1000
    call path_region_of
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1741]
    call rt_check_eq
    # prl0
    mov rdi, 0
    call path_region_local
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1742]
    call rt_check_eq
    # prl511
    mov rdi, 511
    call path_region_local
    mov rdi, rax
    mov rsi, 511
    lea rdx, [rip + t26_l1743]
    call rt_check_eq
    # prl512
    mov rdi, 512
    call path_region_local
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1744]
    call rt_check_eq
    # prl-1
    mov rdi, -1
    call path_region_local
    mov rdi, rax
    mov rsi, 511
    lea rdx, [rip + t26_l1745]
    call rt_check_eq
    # prl-512
    mov rdi, -512
    call path_region_local
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1746]
    call rt_check_eq
    # prl1000
    mov rdi, 1000
    call path_region_local
    mov rdi, rax
    mov rsi, 488
    lea rdx, [rip + t26_l1747]
    call rt_check_eq
    # prk1_2
    mov rdi, 1
    mov rsi, 2
    call path_region_key
    mov rdi, rax
    mov rsi, 4294967298
    lea rdx, [rip + t26_l1748]
    call rt_check_eq
    # prkx1_2
    mov rdi, 4294967298
    call path_region_key_x
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1749]
    call rt_check_eq
    # prkz1_2
    mov rdi, 4294967298
    call path_region_key_z
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l1750]
    call rt_check_eq
    # prk0_0
    mov rdi, 0
    mov rsi, 0
    call path_region_key
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1751]
    call rt_check_eq
    # prkx0_0
    mov rdi, 0
    call path_region_key_x
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1752]
    call rt_check_eq
    # prkz0_0
    mov rdi, 0
    call path_region_key_z
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1753]
    call rt_check_eq
    # prk74565_424090
    mov rdi, 74565
    mov rsi, 424090
    call path_region_key
    mov rdi, rax
    mov rsi, 320254236850330
    lea rdx, [rip + t26_l1754]
    call rt_check_eq
    # prkx74565_424090
    mov rdi, 320254236850330
    call path_region_key_x
    mov rdi, rax
    mov rsi, 74565
    lea rdx, [rip + t26_l1755]
    call rt_check_eq
    # prkz74565_424090
    mov rdi, 320254236850330
    call path_region_key_z
    mov rdi, rax
    mov rsi, 424090
    lea rdx, [rip + t26_l1756]
    call rt_check_eq
    # prk4294967295_1
    mov rdi, 4294967295
    mov rsi, 1
    call path_region_key
    mov rdi, rax
    mov rsi, 18446744069414584321
    lea rdx, [rip + t26_l1757]
    call rt_check_eq
    # prkx4294967295_1
    mov rdi, 18446744069414584321
    call path_region_key_x
    mov rdi, rax
    mov rsi, 4294967295
    lea rdx, [rip + t26_l1758]
    call rt_check_eq
    # prkz4294967295_1
    mov rdi, 18446744069414584321
    call path_region_key_z
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1759]
    call rt_check_eq
    # ppm0_0_0_3_4_12
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    mov rcx, 3
    mov r8, 4
    mov r9, 12
    call path_pos_manhattan
    mov rdi, rax
    mov rsi, 19
    lea rdx, [rip + t26_l1760]
    call rt_check_eq
    # ppm1_2_3_1_2_3
    mov rdi, 1
    mov rsi, 2
    mov rdx, 3
    mov rcx, 1
    mov r8, 2
    mov r9, 3
    call path_pos_manhattan
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1761]
    call rt_check_eq
    # ppm-1_-2_-3_1_2_3
    mov rdi, -1
    mov rsi, -2
    mov rdx, -3
    mov rcx, 1
    mov r8, 2
    mov r9, 3
    call path_pos_manhattan
    mov rdi, rax
    mov rsi, 12
    lea rdx, [rip + t26_l1762]
    call rt_check_eq
    # ppm5_5_5_2_1_0
    mov rdi, 5
    mov rsi, 5
    mov rdx, 5
    mov rcx, 2
    mov r8, 1
    mov r9, 0
    call path_pos_manhattan
    mov rdi, rax
    mov rsi, 12
    lea rdx, [rip + t26_l1763]
    call rt_check_eq
    # pwr3_4_0_5
    mov rdi, 3
    mov rsi, 4
    mov rdx, 0
    mov rcx, 5
    call path_waypoint_reached
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1764]
    call rt_check_eq
    # pwr3_4_0_4
    mov rdi, 3
    mov rsi, 4
    mov rdx, 0
    mov rcx, 4
    call path_waypoint_reached
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1765]
    call rt_check_eq
    # pwr0_0_0_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    mov rcx, 0
    call path_waypoint_reached
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1766]
    call rt_check_eq
    # prn3_4_25
    mov rdi, 3
    mov rsi, 4
    mov rdx, 25
    call path_repath_needed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1767]
    call rt_check_eq
    # prn3_4_24
    mov rdi, 3
    mov rsi, 4
    mov rdx, 24
    call path_repath_needed
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1768]
    call rt_check_eq
    # prn0_0_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    call path_repath_needed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1769]
    call rt_check_eq
    # prn10_0_-1
    mov rdi, 10
    mov rsi, 0
    mov rdx, -1
    call path_repath_needed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1770]
    call rt_check_eq
    # prn2_2_8
    mov rdi, 2
    mov rsi, 2
    mov rdx, 8
    call path_repath_needed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1771]
    call rt_check_eq
    # pdd-1
    mov rdi, -1
    call path_max_drop_by_diff
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1772]
    call rt_check_eq
    # pdd0
    mov rdi, 0
    call path_max_drop_by_diff
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1773]
    call rt_check_eq
    # pdd1
    mov rdi, 1
    call path_max_drop_by_diff
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t26_l1774]
    call rt_check_eq
    # pdd3
    mov rdi, 3
    call path_max_drop_by_diff
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l1775]
    call rt_check_eq
    # pdd5
    mov rdi, 5
    call path_max_drop_by_diff
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t26_l1776]
    call rt_check_eq
    # pno1_0
    mov rdi, 1
    mov rsi, 0
    call path_node_open
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1777]
    call rt_check_eq
    # pdo1_0
    mov rdi, 1
    mov rsi, 0
    call path_door_open_ticks
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1778]
    call rt_check_eq
    # pno17_0
    mov rdi, 17
    mov rsi, 0
    call path_node_open
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1779]
    call rt_check_eq
    # pdo17_0
    mov rdi, 17
    mov rsi, 0
    call path_door_open_ticks
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1780]
    call rt_check_eq
    # pno17_1
    mov rdi, 17
    mov rsi, 1
    call path_node_open
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1781]
    call rt_check_eq
    # pdo17_1
    mov rdi, 17
    mov rsi, 1
    call path_door_open_ticks
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t26_l1782]
    call rt_check_eq
    # pno0_0
    mov rdi, 0
    mov rsi, 0
    call path_node_open
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1783]
    call rt_check_eq
    # pdo0_0
    mov rdi, 0
    mov rsi, 0
    call path_door_open_ticks
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1784]
    call rt_check_eq
    # pno22_1
    mov rdi, 22
    mov rsi, 1
    call path_node_open
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1785]
    call rt_check_eq
    # pdo22_1
    mov rdi, 22
    mov rsi, 1
    call path_door_open_ticks
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1786]
    call rt_check_eq
    # pbo50_50
    mov rdi, 50
    mov rsi, 50
    call path_budget_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1787]
    call rt_check_eq
    # pbo50_49
    mov rdi, 50
    mov rsi, 49
    call path_budget_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1788]
    call rt_check_eq
    # pbo0_0
    mov rdi, 0
    mov rsi, 0
    call path_budget_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1789]
    call rt_check_eq
    # pbo-1_10
    mov rdi, -1
    mov rsi, 10
    call path_budget_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1790]
    call rt_check_eq
    # pbo10_-1
    mov rdi, 10
    mov rsi, -1
    call path_budget_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t26_l1791]
    call rt_check_eq
    # pbo50_100
    mov rdi, 50
    mov rsi, 100
    call path_budget_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t26_l1792]
    call rt_check_eq
    add rsp, 8
    pop rbx
    ret

.section .rodata
t26_l0: .asciz "ebsm1"
t26_l1: .asciz "ebs0"
t26_l2: .asciz "ebs7"
t26_l3: .asciz "ebs15"
t26_l4: .asciz "ebs20"
t26_l5: .asciz "elpm1"
t26_l6: .asciz "elp0"
t26_l7: .asciz "elp1"
t26_l8: .asciz "elp2"
t26_l9: .asciz "elp3"
t26_l10: .asciz "enem1"
t26_l11: .asciz "ene0"
t26_l12: .asciz "ene15"
t26_l13: .asciz "ene16"
t26_l14: .asciz "ene30"
t26_l15: .asciz "ene31"
t26_l16: .asciz "exl0"
t26_l17: .asciz "exl1"
t26_l18: .asciz "exl5"
t26_l19: .asciz "exl16"
t26_l20: .asciz "exl31"
t26_l21: .asciz "exl32"
t26_l22: .asciz "elf0"
t26_l23: .asciz "elf6"
t26_l24: .asciz "elf7"
t26_l25: .asciz "elf55"
t26_l26: .asciz "elf56"
t26_l27: .asciz "elf352"
t26_l28: .asciz "elf1619"
t26_l29: .asciz "elf1628"
t26_l30: .asciz "etb0_0_0_0"
t26_l31: .asciz "etb0_0_0_1"
t26_l32: .asciz "etb0_0_0_2"
t26_l33: .asciz "etb15_7_14_0"
t26_l34: .asciz "etb15_7_14_1"
t26_l35: .asciz "etb15_7_14_2"
t26_l36: .asciz "etb8_5_3_2"
t26_l37: .asciz "etb3_2_7_1"
t26_l38: .asciz "eie0"
t26_l39: .asciz "eie1"
t26_l40: .asciz "eie2"
t26_l41: .asciz "eie3"
t26_l42: .asciz "eie4"
t26_l43: .asciz "eie5"
t26_l44: .asciz "eie6"
t26_l45: .asciz "eie7"
t26_l46: .asciz "eie8"
t26_l47: .asciz "eie9"
t26_l48: .asciz "eie10"
t26_l49: .asciz "eml0_0_0_0"
t26_l50: .asciz "eml4_15_7_3"
t26_l51: .asciz "eml4_15_14_14"
t26_l52: .asciz "eml10_22_20_15"
t26_l53: .asciz "eml3_10_9_9"
t26_l54: .asciz "emc10_1"
t26_l55: .asciz "emx10_1"
t26_l56: .asciz "emc10_2"
t26_l57: .asciz "emx10_2"
t26_l58: .asciz "emc5_3"
t26_l59: .asciz "emx5_3"
t26_l60: .asciz "emc0_1"
t26_l61: .asciz "emx0_1"
t26_l62: .asciz "emc10_0"
t26_l63: .asciz "emx10_0"
t26_l64: .asciz "eav10_10_1"
t26_l65: .asciz "eav0_10_1"
t26_l66: .asciz "eav60_10_1"
t26_l67: .asciz "eav61_10_1"
t26_l68: .asciz "eav65_5_2"
t26_l69: .asciz "eav66_5_2"
t26_l70: .asciz "epw10_9"
t26_l71: .asciz "epw10_10"
t26_l72: .asciz "epw10_55"
t26_l73: .asciz "epw10_60"
t26_l74: .asciz "epw5_100"
t26_l75: .asciz "epw0_100"
t26_l76: .asciz "emlvl0"
t26_l77: .asciz "emlvl1"
t26_l78: .asciz "emlvl2"
t26_l79: .asciz "emlvl3"
t26_l80: .asciz "emlvl4"
t26_l81: .asciz "emlvl5"
t26_l82: .asciz "emlvl6"
t26_l83: .asciz "emlvl7"
t26_l84: .asciz "emlvl8"
t26_l85: .asciz "emlvl9"
t26_l86: .asciz "emlvl10"
t26_l87: .asciz "emlvl11"
t26_l88: .asciz "emlvl12"
t26_l89: .asciz "emlvl13"
t26_l90: .asciz "emlvl14"
t26_l91: .asciz "emlvl15"
t26_l92: .asciz "emlvl16"
t26_l93: .asciz "emlvl17"
t26_l94: .asciz "emlvl18"
t26_l95: .asciz "emlvl19"
t26_l96: .asciz "emlvl20"
t26_l97: .asciz "emlvl21"
t26_l98: .asciz "emlvl22"
t26_l99: .asciz "emlvl23"
t26_l100: .asciz "emlvl24"
t26_l101: .asciz "emlvl25"
t26_l102: .asciz "emlvl26"
t26_l103: .asciz "emlvl27"
t26_l104: .asciz "emlvl28"
t26_l105: .asciz "emlvl29"
t26_l106: .asciz "emlvl30"
t26_l107: .asciz "emlvl31"
t26_l108: .asciz "emlvl32"
t26_l109: .asciz "emlvl33"
t26_l110: .asciz "emlvl34"
t26_l111: .asciz "emlvl35"
t26_l112: .asciz "emlvl36"
t26_l113: .asciz "emlvl37"
t26_l114: .asciz "emlvl38"
t26_l115: .asciz "emlvl39"
t26_l116: .asciz "emlvl40"
t26_l117: .asciz "emlvl41"
t26_l118: .asciz "emlvl42"
t26_l119: .asciz "emlvl43"
t26_l120: .asciz "erat0"
t26_l121: .asciz "erat1"
t26_l122: .asciz "erat2"
t26_l123: .asciz "erat3"
t26_l124: .asciz "erat4"
t26_l125: .asciz "erat5"
t26_l126: .asciz "erat6"
t26_l127: .asciz "erat7"
t26_l128: .asciz "erat8"
t26_l129: .asciz "erat9"
t26_l130: .asciz "erat10"
t26_l131: .asciz "erat11"
t26_l132: .asciz "erat12"
t26_l133: .asciz "erat13"
t26_l134: .asciz "erat14"
t26_l135: .asciz "erat15"
t26_l136: .asciz "erat16"
t26_l137: .asciz "erat17"
t26_l138: .asciz "erat18"
t26_l139: .asciz "erat19"
t26_l140: .asciz "erat20"
t26_l141: .asciz "erat21"
t26_l142: .asciz "erat22"
t26_l143: .asciz "erat23"
t26_l144: .asciz "erat24"
t26_l145: .asciz "erat25"
t26_l146: .asciz "erat26"
t26_l147: .asciz "erat27"
t26_l148: .asciz "erat28"
t26_l149: .asciz "erat29"
t26_l150: .asciz "erat30"
t26_l151: .asciz "erat31"
t26_l152: .asciz "erat32"
t26_l153: .asciz "erat33"
t26_l154: .asciz "erat34"
t26_l155: .asciz "erat35"
t26_l156: .asciz "erat36"
t26_l157: .asciz "erat37"
t26_l158: .asciz "erat38"
t26_l159: .asciz "erat39"
t26_l160: .asciz "erat40"
t26_l161: .asciz "erat41"
t26_l162: .asciz "erat42"
t26_l163: .asciz "erat43"
t26_l164: .asciz "etr0"
t26_l165: .asciz "ecu0"
t26_l166: .asciz "etr1"
t26_l167: .asciz "ecu1"
t26_l168: .asciz "etr2"
t26_l169: .asciz "ecu2"
t26_l170: .asciz "etr3"
t26_l171: .asciz "ecu3"
t26_l172: .asciz "etr4"
t26_l173: .asciz "ecu4"
t26_l174: .asciz "etr5"
t26_l175: .asciz "ecu5"
t26_l176: .asciz "etr6"
t26_l177: .asciz "ecu6"
t26_l178: .asciz "etr7"
t26_l179: .asciz "ecu7"
t26_l180: .asciz "etr8"
t26_l181: .asciz "ecu8"
t26_l182: .asciz "etr9"
t26_l183: .asciz "ecu9"
t26_l184: .asciz "etr10"
t26_l185: .asciz "ecu10"
t26_l186: .asciz "etr11"
t26_l187: .asciz "ecu11"
t26_l188: .asciz "etr12"
t26_l189: .asciz "ecu12"
t26_l190: .asciz "etr13"
t26_l191: .asciz "ecu13"
t26_l192: .asciz "etr14"
t26_l193: .asciz "ecu14"
t26_l194: .asciz "etr15"
t26_l195: .asciz "ecu15"
t26_l196: .asciz "etr16"
t26_l197: .asciz "ecu16"
t26_l198: .asciz "etr17"
t26_l199: .asciz "ecu17"
t26_l200: .asciz "etr18"
t26_l201: .asciz "ecu18"
t26_l202: .asciz "etr19"
t26_l203: .asciz "ecu19"
t26_l204: .asciz "etr20"
t26_l205: .asciz "ecu20"
t26_l206: .asciz "etr21"
t26_l207: .asciz "ecu21"
t26_l208: .asciz "etr22"
t26_l209: .asciz "ecu22"
t26_l210: .asciz "etr23"
t26_l211: .asciz "ecu23"
t26_l212: .asciz "etr24"
t26_l213: .asciz "ecu24"
t26_l214: .asciz "etr25"
t26_l215: .asciz "ecu25"
t26_l216: .asciz "etr26"
t26_l217: .asciz "ecu26"
t26_l218: .asciz "etr27"
t26_l219: .asciz "ecu27"
t26_l220: .asciz "etr28"
t26_l221: .asciz "ecu28"
t26_l222: .asciz "etr29"
t26_l223: .asciz "ecu29"
t26_l224: .asciz "etr30"
t26_l225: .asciz "ecu30"
t26_l226: .asciz "etr31"
t26_l227: .asciz "ecu31"
t26_l228: .asciz "etr32"
t26_l229: .asciz "ecu32"
t26_l230: .asciz "etr33"
t26_l231: .asciz "ecu33"
t26_l232: .asciz "etr34"
t26_l233: .asciz "ecu34"
t26_l234: .asciz "etr35"
t26_l235: .asciz "ecu35"
t26_l236: .asciz "etr36"
t26_l237: .asciz "ecu36"
t26_l238: .asciz "etr37"
t26_l239: .asciz "ecu37"
t26_l240: .asciz "etr38"
t26_l241: .asciz "ecu38"
t26_l242: .asciz "etr39"
t26_l243: .asciz "ecu39"
t26_l244: .asciz "etr40"
t26_l245: .asciz "ecu40"
t26_l246: .asciz "etr41"
t26_l247: .asciz "ecu41"
t26_l248: .asciz "ecl2_2_1_5"
t26_l249: .asciz "ecl2_3_1_5"
t26_l250: .asciz "ecl2_3_0_5"
t26_l251: .asciz "ecl5_5_1_5"
t26_l252: .asciz "ecl4_4_1_3"
t26_l253: .asciz "ecl0_3_0_5"
t26_l254: .asciz "eac0_2"
t26_l255: .asciz "eac3_1"
t26_l256: .asciz "eac13_3"
t26_l257: .asciz "eac6_1"
t26_l258: .asciz "eac40_1"
t26_l259: .asciz "eac0_0"
t26_l260: .asciz "eppm1"
t26_l261: .asciz "epp0"
t26_l262: .asciz "epp1"
t26_l263: .asciz "epp3"
t26_l264: .asciz "epp6"
t26_l265: .asciz "epp7"
t26_l266: .asciz "eat0_0_2_0"
t26_l267: .asciz "eat3_13_3_1"
t26_l268: .asciz "eat10_6_2_3"
t26_l269: .asciz "eat30_13_5_2"
t26_l270: .asciz "eat25_13_5_2"
t26_l271: .asciz "ete39"
t26_l272: .asciz "ete40"
t26_l273: .asciz "ete50"
t26_l274: .asciz "erc1_2"
t26_l275: .asciz "erc3_2"
t26_l276: .asciz "erc4_5"
t26_l277: .asciz "erc0_3"
t26_l278: .asciz "erc2_0"
t26_l279: .asciz "erc9_1"
t26_l280: .asciz "egxm1"
t26_l281: .asciz "egx0"
t26_l282: .asciz "egx3"
t26_l283: .asciz "epe2_0_0_0_0"
t26_l284: .asciz "epe1_4_2_3_1"
t26_l285: .asciz "epe1_4_2_3_2"
t26_l286: .asciz "epe1_4_2_3_3"
t26_l287: .asciz "epe0_0_0_0_5"
t26_l288: .asciz "epem2_0_0_0_0"
t26_l289: .asciz "epcm1"
t26_l290: .asciz "epc0"
t26_l291: .asciz "epc10"
t26_l292: .asciz "epc20"
t26_l293: .asciz "epc25"
t26_l294: .asciz "edp100_0"
t26_l295: .asciz "edp100_5"
t26_l296: .asciz "edp100_20"
t26_l297: .asciz "edp100_30"
t26_l298: .asciz "edp0_10"
t26_l299: .asciz "edp57_7"
t26_l300: .asciz "ear20_8_10"
t26_l301: .asciz "ear20_0_10"
t26_l302: .asciz "ear10_4_6"
t26_l303: .asciz "ear30_20_50"
t26_l304: .asciz "ear0_5_7"
t26_l305: .asciz "ear15_2_4"
t26_l306: .asciz "esh0"
t26_l307: .asciz "esh1"
t26_l308: .asciz "esh3"
t26_l309: .asciz "esh5"
t26_l310: .asciz "esm0"
t26_l311: .asciz "ebn0"
t26_l312: .asciz "esm1"
t26_l313: .asciz "ebn1"
t26_l314: .asciz "esm3"
t26_l315: .asciz "ebn3"
t26_l316: .asciz "esm5"
t26_l317: .asciz "ebn5"
t26_l318: .asciz "eeff0"
t26_l319: .asciz "eeff1"
t26_l320: .asciz "eeff5"
t26_l321: .asciz "eun3_0"
t26_l322: .asciz "eun3_1"
t26_l323: .asciz "eun0_1"
t26_l324: .asciz "eun3_4"
t26_l325: .asciz "eun3_7"
t26_l326: .asciz "eun2_5"
t26_l327: .asciz "ethcm1"
t26_l328: .asciz "ethc0"
t26_l329: .asciz "ethc1"
t26_l330: .asciz "ethc3"
t26_l331: .asciz "ethd1_0"
t26_l332: .asciz "ethd1_14"
t26_l333: .asciz "ethd2_0"
t26_l334: .asciz "ethd2_1"
t26_l335: .asciz "ethd2_29"
t26_l336: .asciz "ethd2_30"
t26_l337: .asciz "ethd0_0"
t26_l338: .asciz "elo0_5"
t26_l339: .asciz "elo3_5"
t26_l340: .asciz "elo3_7"
t26_l341: .asciz "elo3_m1"
t26_l342: .asciz "elo2_100"
t26_l343: .asciz "efo3_0"
t26_l344: .asciz "efo3_1"
t26_l345: .asciz "efo3_2"
t26_l346: .asciz "efo3_5"
t26_l347: .asciz "efo3_6"
t26_l348: .asciz "efo0_5"
t26_l349: .asciz "ers2_0"
t26_l350: .asciz "ers2_1"
t26_l351: .asciz "ers2_2"
t26_l352: .asciz "ers2_3"
t26_l353: .asciz "ers0_1"
t26_l354: .asciz "esw9_1"
t26_l355: .asciz "esw9_2"
t26_l356: .asciz "esw9_3"
t26_l357: .asciz "esw0_2"
t26_l358: .asciz "esw10_4"
t26_l359: .asciz "essm1"
t26_l360: .asciz "ess0"
t26_l361: .asciz "ess2"
t26_l362: .asciz "efrm1"
t26_l363: .asciz "efr0"
t26_l364: .asciz "efr1"
t26_l365: .asciz "efr2"
t26_l366: .asciz "esobm1"
t26_l367: .asciz "esob0"
t26_l368: .asciz "esob2"
t26_l369: .asciz "efam1"
t26_l370: .asciz "efa0"
t26_l371: .asciz "efa2"
t26_l372: .asciz "eknm1"
t26_l373: .asciz "ekn0"
t26_l374: .asciz "ekn2"
t26_l375: .asciz "eswp0"
t26_l376: .asciz "eswp1"
t26_l377: .asciz "eswp2"
t26_l378: .asciz "eswp3"
t26_l379: .asciz "epd10_0"
t26_l380: .asciz "epd10_1"
t26_l381: .asciz "epd10_2"
t26_l382: .asciz "epd10_3"
t26_l383: .asciz "epd0_5"
t26_l384: .asciz "epum1"
t26_l385: .asciz "epu0"
t26_l386: .asciz "epu2"
t26_l387: .asciz "elsm1"
t26_l388: .asciz "els0"
t26_l389: .asciz "els3"
t26_l390: .asciz "elur500_0"
t26_l391: .asciz "elur500_2"
t26_l392: .asciz "elur100_2"
t26_l393: .asciz "elur50_5"
t26_l394: .asciz "elur0_1"
t26_l395: .asciz "eim0_1"
t26_l396: .asciz "eim1_0"
t26_l397: .asciz "eim2_1"
t26_l398: .asciz "eim3_0"
t26_l399: .asciz "eim5_1"
t26_l400: .asciz "eqcm1"
t26_l401: .asciz "eqc0"
t26_l402: .asciz "eqc1"
t26_l403: .asciz "eqc3"
t26_l404: .asciz "eqc5"
t26_l405: .asciz "epim1"
t26_l406: .asciz "epi0"
t26_l407: .asciz "epi2"
t26_l408: .asciz "epi4"
t26_l409: .asciz "epi9"
t26_l410: .asciz "edenm1"
t26_l411: .asciz "eden0"
t26_l412: .asciz "eden2"
t26_l413: .asciz "ebr20_0"
t26_l414: .asciz "ebr20_1"
t26_l415: .asciz "ebr20_2"
t26_l416: .asciz "ebr20_4"
t26_l417: .asciz "ebr20_10"
t26_l418: .asciz "ebr0_1"
t26_l419: .asciz "ebr17_3"
t26_l420: .asciz "erip10_0_1"
t26_l421: .asciz "erip10_2_0"
t26_l422: .asciz "erip10_2_1"
t26_l423: .asciz "erip10_3_1"
t26_l424: .asciz "erip0_2_1"
t26_l425: .asciz "ems0_5"
t26_l426: .asciz "ems1_5"
t26_l427: .asciz "ems1_0"
t26_l428: .asciz "ems0_0"
t26_l429: .asciz "ems2_9"
t26_l430: .asciz "eprm1"
t26_l431: .asciz "epr0"
t26_l432: .asciz "epr5"
t26_l433: .asciz "epr20"
t26_l434: .asciz "epr30"
t26_l435: .asciz "bvm1"
t26_l436: .asciz "bv0"
t26_l437: .asciz "bv21"
t26_l438: .asciz "bv22"
t26_l439: .asciz "bin2"
t26_l440: .asciz "bin10"
t26_l441: .asciz "bin11"
t26_l442: .asciz "bin12"
t26_l443: .asciz "bneg0"
t26_l444: .asciz "bpos0"
t26_l445: .asciz "bhas0"
t26_l446: .asciz "bneg1"
t26_l447: .asciz "bpos1"
t26_l448: .asciz "bhas1"
t26_l449: .asciz "bneg2"
t26_l450: .asciz "bpos2"
t26_l451: .asciz "bhas2"
t26_l452: .asciz "bneg3"
t26_l453: .asciz "bpos3"
t26_l454: .asciz "bhas3"
t26_l455: .asciz "bneg4"
t26_l456: .asciz "bpos4"
t26_l457: .asciz "bhas4"
t26_l458: .asciz "bneg5"
t26_l459: .asciz "bpos5"
t26_l460: .asciz "bhas5"
t26_l461: .asciz "bneg6"
t26_l462: .asciz "bpos6"
t26_l463: .asciz "bhas6"
t26_l464: .asciz "bneg7"
t26_l465: .asciz "bpos7"
t26_l466: .asciz "bhas7"
t26_l467: .asciz "bneg8"
t26_l468: .asciz "bpos8"
t26_l469: .asciz "bhas8"
t26_l470: .asciz "bneg9"
t26_l471: .asciz "bpos9"
t26_l472: .asciz "bhas9"
t26_l473: .asciz "bneg10"
t26_l474: .asciz "bpos10"
t26_l475: .asciz "bhas10"
t26_l476: .asciz "bneg11"
t26_l477: .asciz "bpos11"
t26_l478: .asciz "bhas11"
t26_l479: .asciz "bneg12"
t26_l480: .asciz "bpos12"
t26_l481: .asciz "bhas12"
t26_l482: .asciz "bneg13"
t26_l483: .asciz "bpos13"
t26_l484: .asciz "bhas13"
t26_l485: .asciz "bneg14"
t26_l486: .asciz "bpos14"
t26_l487: .asciz "bhas14"
t26_l488: .asciz "bneg15"
t26_l489: .asciz "bpos15"
t26_l490: .asciz "bhas15"
t26_l491: .asciz "bneg16"
t26_l492: .asciz "bpos16"
t26_l493: .asciz "bhas16"
t26_l494: .asciz "bneg17"
t26_l495: .asciz "bpos17"
t26_l496: .asciz "bhas17"
t26_l497: .asciz "bneg18"
t26_l498: .asciz "bpos18"
t26_l499: .asciz "bhas18"
t26_l500: .asciz "bneg19"
t26_l501: .asciz "bpos19"
t26_l502: .asciz "bhas19"
t26_l503: .asciz "bneg20"
t26_l504: .asciz "bpos20"
t26_l505: .asciz "bhas20"
t26_l506: .asciz "bneg21"
t26_l507: .asciz "bpos21"
t26_l508: .asciz "bhas21"
t26_l509: .asciz "bnegm1"
t26_l510: .asciz "bposm1"
t26_l511: .asciz "bhasm1"
t26_l512: .asciz "bdur0"
t26_l513: .asciz "bdur1"
t26_l514: .asciz "bdur2"
t26_l515: .asciz "bdur3"
t26_l516: .asciz "bdur4"
t26_l517: .asciz "bdur5"
t26_l518: .asciz "bdur6"
t26_l519: .asciz "bdur7"
t26_l520: .asciz "bdur8"
t26_l521: .asciz "bdur9"
t26_l522: .asciz "bdur10"
t26_l523: .asciz "bdur11"
t26_l524: .asciz "bdur12"
t26_l525: .asciz "bdur13"
t26_l526: .asciz "bdur14"
t26_l527: .asciz "bdur15"
t26_l528: .asciz "bdur16"
t26_l529: .asciz "bdur17"
t26_l530: .asciz "bdur18"
t26_l531: .asciz "bdur19"
t26_l532: .asciz "bdur20"
t26_l533: .asciz "bdur21"
t26_l534: .asciz "bdur22"
t26_l535: .asciz "bam0"
t26_l536: .asciz "bam1"
t26_l537: .asciz "bam2"
t26_l538: .asciz "bam7"
t26_l539: .asciz "bam10"
t26_l540: .asciz "bam11"
t26_l541: .asciz "bam22"
t26_l542: .asciz "brdm1"
t26_l543: .asciz "brd0"
t26_l544: .asciz "brd1"
t26_l545: .asciz "brd2"
t26_l546: .asciz "brd7"
t26_l547: .asciz "brd10"
t26_l548: .asciz "brd11"
t26_l549: .asciz "brd16"
t26_l550: .asciz "brd22"
t26_l551: .asciz "bglm1"
t26_l552: .asciz "bgl0"
t26_l553: .asciz "bgl1"
t26_l554: .asciz "bgl2"
t26_l555: .asciz "bgl7"
t26_l556: .asciz "bgl10"
t26_l557: .asciz "bgl11"
t26_l558: .asciz "bgl22"
t26_l559: .asciz "bar2_3600"
t26_l560: .asciz "bar10_1"
t26_l561: .asciz "bar0_100"
t26_l562: .asciz "bar2_0"
t26_l563: .asciz "bar7_1800"
t26_l564: .asciz "bar16_6000"
t26_l565: .asciz "barm1_50"
t26_l566: .asciz "bag2_0"
t26_l567: .asciz "bag2_1"
t26_l568: .asciz "bag0_0"
t26_l569: .asciz "bag10_0"
t26_l570: .asciz "bag10_1"
t26_l571: .asciz "bag12_m1"
t26_l572: .asciz "bag2_m3"
t26_l573: .asciz "bag5_1"
t26_l574: .asciz "bdm2_1_0"
t26_l575: .asciz "bdm2_0_1"
t26_l576: .asciz "bdm8_0_1"
t26_l577: .asciz "bdm10_1_0"
t26_l578: .asciz "bdm7_1_1"
t26_l579: .asciz "bdm0_1_0"
t26_l580: .asciz "bdm8_1_0"
t26_l581: .asciz "bdm8_1_1"
t26_l582: .asciz "bdm12_0_0"
t26_l583: .asciz "bmd2_0_5"
t26_l584: .asciz "bmd2_0_m1"
t26_l585: .asciz "bmd2_1_0"
t26_l586: .asciz "bmd2_1_1"
t26_l587: .asciz "bmd10_1_0"
t26_l588: .asciz "bmd0_1_0"
t26_l589: .asciz "bmd16_0_0"
t26_l590: .asciz "bcor0"
t26_l591: .asciz "bcor1"
t26_l592: .asciz "bcor2"
t26_l593: .asciz "bcor3"
t26_l594: .asciz "bcor4"
t26_l595: .asciz "bcor5"
t26_l596: .asciz "bcor6"
t26_l597: .asciz "bcor7"
t26_l598: .asciz "bcor8"
t26_l599: .asciz "bcor9"
t26_l600: .asciz "bcor10"
t26_l601: .asciz "bcor11"
t26_l602: .asciz "bcor12"
t26_l603: .asciz "bcor13"
t26_l604: .asciz "bcor14"
t26_l605: .asciz "bcor15"
t26_l606: .asciz "bcor16"
t26_l607: .asciz "bcor17"
t26_l608: .asciz "bcb0"
t26_l609: .asciz "bcb2"
t26_l610: .asciz "bcb5"
t26_l611: .asciz "bcb8"
t26_l612: .asciz "bcb10"
t26_l613: .asciz "bcb14"
t26_l614: .asciz "bcb15"
t26_l615: .asciz "brp0_0"
t26_l616: .asciz "brv0_0"
t26_l617: .asciz "brc0_0"
t26_l618: .asciz "brp0_3"
t26_l619: .asciz "brv0_3"
t26_l620: .asciz "brc0_3"
t26_l621: .asciz "brp0_7"
t26_l622: .asciz "brv0_7"
t26_l623: .asciz "brc0_7"
t26_l624: .asciz "brp0_16"
t26_l625: .asciz "brv0_16"
t26_l626: .asciz "brc0_16"
t26_l627: .asciz "brp0_1"
t26_l628: .asciz "brv0_1"
t26_l629: .asciz "brc0_1"
t26_l630: .asciz "brp1_0"
t26_l631: .asciz "brv1_0"
t26_l632: .asciz "brc1_0"
t26_l633: .asciz "brp1_3"
t26_l634: .asciz "brv1_3"
t26_l635: .asciz "brc1_3"
t26_l636: .asciz "brp1_7"
t26_l637: .asciz "brv1_7"
t26_l638: .asciz "brc1_7"
t26_l639: .asciz "brp1_8"
t26_l640: .asciz "brv1_8"
t26_l641: .asciz "brc1_8"
t26_l642: .asciz "brp1_9"
t26_l643: .asciz "brv1_9"
t26_l644: .asciz "brc1_9"
t26_l645: .asciz "brp1_10"
t26_l646: .asciz "brv1_10"
t26_l647: .asciz "brc1_10"
t26_l648: .asciz "brp1_11"
t26_l649: .asciz "brv1_11"
t26_l650: .asciz "brc1_11"
t26_l651: .asciz "brp1_12"
t26_l652: .asciz "brv1_12"
t26_l653: .asciz "brc1_12"
t26_l654: .asciz "brp1_13"
t26_l655: .asciz "brv1_13"
t26_l656: .asciz "brc1_13"
t26_l657: .asciz "brp1_14"
t26_l658: .asciz "brv1_14"
t26_l659: .asciz "brc1_14"
t26_l660: .asciz "brp1_15"
t26_l661: .asciz "brv1_15"
t26_l662: .asciz "brc1_15"
t26_l663: .asciz "brp1_16"
t26_l664: .asciz "brv1_16"
t26_l665: .asciz "brc1_16"
t26_l666: .asciz "brp1_1"
t26_l667: .asciz "brv1_1"
t26_l668: .asciz "brc1_1"
t26_l669: .asciz "brp2_0"
t26_l670: .asciz "brv2_0"
t26_l671: .asciz "brc2_0"
t26_l672: .asciz "brp2_3"
t26_l673: .asciz "brv2_3"
t26_l674: .asciz "brc2_3"
t26_l675: .asciz "brp2_7"
t26_l676: .asciz "brv2_7"
t26_l677: .asciz "brc2_7"
t26_l678: .asciz "brp2_16"
t26_l679: .asciz "brv2_16"
t26_l680: .asciz "brc2_16"
t26_l681: .asciz "brp2_1"
t26_l682: .asciz "brv2_1"
t26_l683: .asciz "brc2_1"
t26_l684: .asciz "brp3_0"
t26_l685: .asciz "brv3_0"
t26_l686: .asciz "brc3_0"
t26_l687: .asciz "brp3_3"
t26_l688: .asciz "brv3_3"
t26_l689: .asciz "brc3_3"
t26_l690: .asciz "brp3_7"
t26_l691: .asciz "brv3_7"
t26_l692: .asciz "brc3_7"
t26_l693: .asciz "brp3_16"
t26_l694: .asciz "brv3_16"
t26_l695: .asciz "brc3_16"
t26_l696: .asciz "brp3_1"
t26_l697: .asciz "brv3_1"
t26_l698: .asciz "brc3_1"
t26_l699: .asciz "brp4_0"
t26_l700: .asciz "brv4_0"
t26_l701: .asciz "brc4_0"
t26_l702: .asciz "brp4_3"
t26_l703: .asciz "brv4_3"
t26_l704: .asciz "brc4_3"
t26_l705: .asciz "brp4_7"
t26_l706: .asciz "brv4_7"
t26_l707: .asciz "brc4_7"
t26_l708: .asciz "brp4_16"
t26_l709: .asciz "brv4_16"
t26_l710: .asciz "brc4_16"
t26_l711: .asciz "brp4_1"
t26_l712: .asciz "brv4_1"
t26_l713: .asciz "brc4_1"
t26_l714: .asciz "brp5_0"
t26_l715: .asciz "brv5_0"
t26_l716: .asciz "brc5_0"
t26_l717: .asciz "brp5_3"
t26_l718: .asciz "brv5_3"
t26_l719: .asciz "brc5_3"
t26_l720: .asciz "brp5_7"
t26_l721: .asciz "brv5_7"
t26_l722: .asciz "brc5_7"
t26_l723: .asciz "brp5_16"
t26_l724: .asciz "brv5_16"
t26_l725: .asciz "brc5_16"
t26_l726: .asciz "brp5_1"
t26_l727: .asciz "brv5_1"
t26_l728: .asciz "brc5_1"
t26_l729: .asciz "brp6_0"
t26_l730: .asciz "brv6_0"
t26_l731: .asciz "brc6_0"
t26_l732: .asciz "brp6_3"
t26_l733: .asciz "brv6_3"
t26_l734: .asciz "brc6_3"
t26_l735: .asciz "brp6_7"
t26_l736: .asciz "brv6_7"
t26_l737: .asciz "brc6_7"
t26_l738: .asciz "brp6_16"
t26_l739: .asciz "brv6_16"
t26_l740: .asciz "brc6_16"
t26_l741: .asciz "brp6_1"
t26_l742: .asciz "brv6_1"
t26_l743: .asciz "brc6_1"
t26_l744: .asciz "brp7_0"
t26_l745: .asciz "brv7_0"
t26_l746: .asciz "brc7_0"
t26_l747: .asciz "brp7_3"
t26_l748: .asciz "brv7_3"
t26_l749: .asciz "brc7_3"
t26_l750: .asciz "brp7_7"
t26_l751: .asciz "brv7_7"
t26_l752: .asciz "brc7_7"
t26_l753: .asciz "brp7_16"
t26_l754: .asciz "brv7_16"
t26_l755: .asciz "brc7_16"
t26_l756: .asciz "brp7_1"
t26_l757: .asciz "brv7_1"
t26_l758: .asciz "brc7_1"
t26_l759: .asciz "brp8_0"
t26_l760: .asciz "brv8_0"
t26_l761: .asciz "brc8_0"
t26_l762: .asciz "brp8_3"
t26_l763: .asciz "brv8_3"
t26_l764: .asciz "brc8_3"
t26_l765: .asciz "brp8_7"
t26_l766: .asciz "brv8_7"
t26_l767: .asciz "brc8_7"
t26_l768: .asciz "brp8_16"
t26_l769: .asciz "brv8_16"
t26_l770: .asciz "brc8_16"
t26_l771: .asciz "brp8_1"
t26_l772: .asciz "brv8_1"
t26_l773: .asciz "brc8_1"
t26_l774: .asciz "brp9_0"
t26_l775: .asciz "brv9_0"
t26_l776: .asciz "brc9_0"
t26_l777: .asciz "brp9_3"
t26_l778: .asciz "brv9_3"
t26_l779: .asciz "brc9_3"
t26_l780: .asciz "brp9_7"
t26_l781: .asciz "brv9_7"
t26_l782: .asciz "brc9_7"
t26_l783: .asciz "brp9_16"
t26_l784: .asciz "brv9_16"
t26_l785: .asciz "brc9_16"
t26_l786: .asciz "brp9_1"
t26_l787: .asciz "brv9_1"
t26_l788: .asciz "brc9_1"
t26_l789: .asciz "brp10_0"
t26_l790: .asciz "brv10_0"
t26_l791: .asciz "brc10_0"
t26_l792: .asciz "brp10_3"
t26_l793: .asciz "brv10_3"
t26_l794: .asciz "brc10_3"
t26_l795: .asciz "brp10_7"
t26_l796: .asciz "brv10_7"
t26_l797: .asciz "brc10_7"
t26_l798: .asciz "brp10_16"
t26_l799: .asciz "brv10_16"
t26_l800: .asciz "brc10_16"
t26_l801: .asciz "brp10_1"
t26_l802: .asciz "brv10_1"
t26_l803: .asciz "brc10_1"
t26_l804: .asciz "brp11_0"
t26_l805: .asciz "brv11_0"
t26_l806: .asciz "brc11_0"
t26_l807: .asciz "brp11_3"
t26_l808: .asciz "brv11_3"
t26_l809: .asciz "brc11_3"
t26_l810: .asciz "brp11_7"
t26_l811: .asciz "brv11_7"
t26_l812: .asciz "brc11_7"
t26_l813: .asciz "brp11_16"
t26_l814: .asciz "brv11_16"
t26_l815: .asciz "brc11_16"
t26_l816: .asciz "brp11_1"
t26_l817: .asciz "brv11_1"
t26_l818: .asciz "brc11_1"
t26_l819: .asciz "brp12_0"
t26_l820: .asciz "brv12_0"
t26_l821: .asciz "brc12_0"
t26_l822: .asciz "brp12_3"
t26_l823: .asciz "brv12_3"
t26_l824: .asciz "brc12_3"
t26_l825: .asciz "brp12_7"
t26_l826: .asciz "brv12_7"
t26_l827: .asciz "brc12_7"
t26_l828: .asciz "brp12_16"
t26_l829: .asciz "brv12_16"
t26_l830: .asciz "brc12_16"
t26_l831: .asciz "brp12_1"
t26_l832: .asciz "brv12_1"
t26_l833: .asciz "brc12_1"
t26_l834: .asciz "brp13_0"
t26_l835: .asciz "brv13_0"
t26_l836: .asciz "brc13_0"
t26_l837: .asciz "brp13_3"
t26_l838: .asciz "brv13_3"
t26_l839: .asciz "brc13_3"
t26_l840: .asciz "brp13_7"
t26_l841: .asciz "brv13_7"
t26_l842: .asciz "brc13_7"
t26_l843: .asciz "brp13_16"
t26_l844: .asciz "brv13_16"
t26_l845: .asciz "brc13_16"
t26_l846: .asciz "brp13_1"
t26_l847: .asciz "brv13_1"
t26_l848: .asciz "brc13_1"
t26_l849: .asciz "brp14_0"
t26_l850: .asciz "brv14_0"
t26_l851: .asciz "brc14_0"
t26_l852: .asciz "brp14_3"
t26_l853: .asciz "brv14_3"
t26_l854: .asciz "brc14_3"
t26_l855: .asciz "brp14_7"
t26_l856: .asciz "brv14_7"
t26_l857: .asciz "brc14_7"
t26_l858: .asciz "brp14_16"
t26_l859: .asciz "brv14_16"
t26_l860: .asciz "brc14_16"
t26_l861: .asciz "brp14_1"
t26_l862: .asciz "brv14_1"
t26_l863: .asciz "brc14_1"
t26_l864: .asciz "brp15_0"
t26_l865: .asciz "brv15_0"
t26_l866: .asciz "brc15_0"
t26_l867: .asciz "brp15_3"
t26_l868: .asciz "brv15_3"
t26_l869: .asciz "brc15_3"
t26_l870: .asciz "brp15_7"
t26_l871: .asciz "brv15_7"
t26_l872: .asciz "brc15_7"
t26_l873: .asciz "brp15_16"
t26_l874: .asciz "brv15_16"
t26_l875: .asciz "brc15_16"
t26_l876: .asciz "brp15_1"
t26_l877: .asciz "brv15_1"
t26_l878: .asciz "brc15_1"
t26_l879: .asciz "brp16_0"
t26_l880: .asciz "brv16_0"
t26_l881: .asciz "brc16_0"
t26_l882: .asciz "brp16_3"
t26_l883: .asciz "brv16_3"
t26_l884: .asciz "brc16_3"
t26_l885: .asciz "brp16_7"
t26_l886: .asciz "brv16_7"
t26_l887: .asciz "brc16_7"
t26_l888: .asciz "brp16_16"
t26_l889: .asciz "brv16_16"
t26_l890: .asciz "brc16_16"
t26_l891: .asciz "brp16_1"
t26_l892: .asciz "brv16_1"
t26_l893: .asciz "brc16_1"
t26_l894: .asciz "btsm1"
t26_l895: .asciz "bts0"
t26_l896: .asciz "bts1"
t26_l897: .asciz "bts2"
t26_l898: .asciz "bts3"
t26_l899: .asciz "btl1_1"
t26_l900: .asciz "btl1_0"
t26_l901: .asciz "btl2_1"
t26_l902: .asciz "btl0_1"
t26_l903: .asciz "btl1_5"
t26_l904: .asciz "bdfm1"
t26_l905: .asciz "bdf0"
t26_l906: .asciz "bdf1"
t26_l907: .asciz "bdf2"
t26_l908: .asciz "bdf3"
t26_l909: .asciz "bsd3600_0"
t26_l910: .asciz "bsd3600_1"
t26_l911: .asciz "bsd3600_2"
t26_l912: .asciz "bsd100_3"
t26_l913: .asciz "bsd0_0"
t26_l914: .asciz "bsd7_1"
t26_l915: .asciz "btdm1"
t26_l916: .asciz "btd0"
t26_l917: .asciz "btd7"
t26_l918: .asciz "btd8"
t26_l919: .asciz "btd3600"
t26_l920: .asciz "btf2_2_0_0"
t26_l921: .asciz "btf2_1_1_0"
t26_l922: .asciz "btf2_0_0_1"
t26_l923: .asciz "btf10_0_0_0"
t26_l924: .asciz "btf8_2_0_1"
t26_l925: .asciz "btf7_1_0_0"
t26_l926: .asciz "berm1"
t26_l927: .asciz "ber0"
t26_l928: .asciz "ber1"
t26_l929: .asciz "ber2"
t26_l930: .asciz "ber3"
t26_l931: .asciz "bctm1"
t26_l932: .asciz "bct0"
t26_l933: .asciz "bct3"
t26_l934: .asciz "bct100"
t26_l935: .asciz "bcr2_m5"
t26_l936: .asciz "bcr2_0"
t26_l937: .asciz "bcr2_99"
t26_l938: .asciz "bcr2_100"
t26_l939: .asciz "bcr2_299"
t26_l940: .asciz "bcr2_300"
t26_l941: .asciz "bcr1_0"
t26_l942: .asciz "bcr0_0"
t26_l943: .asciz "baa0_5"
t26_l944: .asciz "baa1_m1"
t26_l945: .asciz "baa1_5"
t26_l946: .asciz "baa2_1"
t26_l947: .asciz "baa1_0"
t26_l948: .asciz "bdk"
t26_l949: .asciz "bst"
t26_l950: .asciz "bfu"
t26_l951: .asciz "bbc"
t26_l952: .asciz "btpm1"
t26_l953: .asciz "btp0"
t26_l954: .asciz "btp1"
t26_l955: .asciz "btp2"
t26_l956: .asciz "btp3"
t26_l957: .asciz "brm100_30"
t26_l958: .asciz "brm100_100"
t26_l959: .asciz "brm100_150"
t26_l960: .asciz "brm0_5"
t26_l961: .asciz "brmm5_0"
t26_l962: .asciz "brm100_m5"
t26_l963: .asciz "bse100_99"
t26_l964: .asciz "bse100_100"
t26_l965: .asciz "bse0_0"
t26_l966: .asciz "bsem1_0"
t26_l967: .asciz "bse5_4"
t26_l968: .asciz "bdsm1"
t26_l969: .asciz "bds0"
t26_l970: .asciz "bds19"
t26_l971: .asciz "bds20"
t26_l972: .asciz "bds3600"
t26_l973: .asciz "bihm1"
t26_l974: .asciz "bih0"
t26_l975: .asciz "bih1"
t26_l976: .asciz "bih2"
t26_l977: .asciz "bih3"
t26_l978: .asciz "bih9"
t26_l979: .asciz "bidm1"
t26_l980: .asciz "bid0"
t26_l981: .asciz "bid1"
t26_l982: .asciz "bid3"
t26_l983: .asciz "bid5"
t26_l984: .asciz "bti25_m1"
t26_l985: .asciz "bti25_0"
t26_l986: .asciz "bti25_1"
t26_l987: .asciz "bti25_2"
t26_l988: .asciz "bti25_3"
t26_l989: .asciz "bti25_4"
t26_l990: .asciz "bti25_9"
t26_l991: .asciz "bti40_2"
t26_l992: .asciz "bti1_4"
t26_l993: .asciz "bpd900_0"
t26_l994: .asciz "bpd900_1"
t26_l995: .asciz "bpd100_2"
t26_l996: .asciz "bpd0_0"
t26_l997: .asciz "bpd1_0"
t26_l998: .asciz "bpd7200_1"
t26_l999: .asciz "bwd900_0"
t26_l1000: .asciz "bwd3600_1"
t26_l1001: .asciz "bwd1_0"
t26_l1002: .asciz "bwd0_2"
t26_l1003: .asciz "bwd7200_2"
t26_l1004: .asciz "brh900_0"
t26_l1005: .asciz "brh900_2"
t26_l1006: .asciz "brh0_0"
t26_l1007: .asciz "brh3600_1"
t26_l1008: .asciz "brh100_3"
t26_l1009: .asciz "babm1"
t26_l1010: .asciz "bab0"
t26_l1011: .asciz "bab1"
t26_l1012: .asciz "bab2"
t26_l1013: .asciz "bab4"
t26_l1014: .asciz "bab5"
t26_l1015: .asciz "bab9"
t26_l1016: .asciz "brrm1"
t26_l1017: .asciz "brr0"
t26_l1018: .asciz "brr1"
t26_l1019: .asciz "brr4"
t26_l1020: .asciz "brr5"
t26_l1021: .asciz "brr9"
t26_l1022: .asciz "bsbm1"
t26_l1023: .asciz "bsb0"
t26_l1024: .asciz "bsb1"
t26_l1025: .asciz "bwpm1"
t26_l1026: .asciz "bwp0"
t26_l1027: .asciz "bwp1"
t26_l1028: .asciz "bsfm1"
t26_l1029: .asciz "bsf0"
t26_l1030: .asciz "bsf1"
t26_l1031: .asciz "bslm1"
t26_l1032: .asciz "bsl0"
t26_l1033: .asciz "bsl1"
t26_l1034: .asciz "blbm1"
t26_l1035: .asciz "blb0"
t26_l1036: .asciz "blb2"
t26_l1037: .asciz "bnw0"
t26_l1038: .asciz "bnw1"
t26_l1039: .asciz "bcol0"
t26_l1040: .asciz "bcol1"
t26_l1041: .asciz "bcol2"
t26_l1042: .asciz "bcol3"
t26_l1043: .asciz "bcol4"
t26_l1044: .asciz "bcol5"
t26_l1045: .asciz "bcol6"
t26_l1046: .asciz "bcol7"
t26_l1047: .asciz "bcol8"
t26_l1048: .asciz "bcol9"
t26_l1049: .asciz "bcol10"
t26_l1050: .asciz "bcol11"
t26_l1051: .asciz "bcol12"
t26_l1052: .asciz "bcol13"
t26_l1053: .asciz "bcol14"
t26_l1054: .asciz "bcol15"
t26_l1055: .asciz "bcol16"
t26_l1056: .asciz "bcol17"
t26_l1057: .asciz "bcol18"
t26_l1058: .asciz "bcol19"
t26_l1059: .asciz "bcol20"
t26_l1060: .asciz "bcol21"
t26_l1061: .asciz "bcol22"
t26_l1062: .asciz "bmx0_16777215_1_2"
t26_l1063: .asciz "bmx16711680_255_50_100"
t26_l1064: .asciz "bmx2039713_8356754_0_10"
t26_l1065: .asciz "bmx2039713_8356754_20_10"
t26_l1066: .asciz "bmx1193046_11259375_3_7"
t26_l1067: .asciz "bmx0_0_0_0"
t26_l1068: .asciz "beo6_7"
t26_l1069: .asciz "beo7_6"
t26_l1070: .asciz "beo13_12"
t26_l1071: .asciz "beo12_13"
t26_l1072: .asciz "beo10_11"
t26_l1073: .asciz "beo11_10"
t26_l1074: .asciz "beo2_3"
t26_l1075: .asciz "beo6_6"
t26_l1076: .asciz "beo12_6"
t26_l1077: .asciz "bsdr2_0"
t26_l1078: .asciz "bsdr2_1"
t26_l1079: .asciz "bsdr8_1"
t26_l1080: .asciz "bsdr10_0"
t26_l1081: .asciz "bsdr10_1"
t26_l1082: .asciz "bsdr0_1"
t26_l1083: .asciz "bsdr7_1"
t26_l1084: .asciz "bsdr13_2"
t26_l1085: .asciz "bdra0"
t26_l1086: .asciz "bdra1"
t26_l1087: .asciz "bdra2"
t26_l1088: .asciz "bdra7"
t26_l1089: .asciz "bdra8"
t26_l1090: .asciz "bdra10"
t26_l1091: .asciz "bdra11"
t26_l1092: .asciz "bdra12"
t26_l1093: .asciz "bdra13"
t26_l1094: .asciz "bdra15"
t26_l1095: .asciz "bdra16"
t26_l1096: .asciz "rdvm1"
t26_l1097: .asciz "rdv0"
t26_l1098: .asciz "rdv3"
t26_l1099: .asciz "rdv4"
t26_l1100: .asciz "rtw0_0"
t26_l1101: .asciz "rtw0_1"
t26_l1102: .asciz "rtw1_0"
t26_l1103: .asciz "rtw1_1"
t26_l1104: .asciz "rtw2_0"
t26_l1105: .asciz "rtw2_1"
t26_l1106: .asciz "rtw3_0"
t26_l1107: .asciz "rtw3_1"
t26_l1108: .asciz "rtw5_0"
t26_l1109: .asciz "rtw5_1"
t26_l1110: .asciz "rbw0"
t26_l1111: .asciz "rbw1"
t26_l1112: .asciz "rwivm1_5"
t26_l1113: .asciz "rwifm1_5"
t26_l1114: .asciz "rwiv0_5"
t26_l1115: .asciz "rwif0_5"
t26_l1116: .asciz "rwiv4_5"
t26_l1117: .asciz "rwif4_5"
t26_l1118: .asciz "rwiv5_5"
t26_l1119: .asciz "rwif5_5"
t26_l1120: .asciz "rwiv0_0"
t26_l1121: .asciz "rwif0_0"
t26_l1122: .asciz "rham1"
t26_l1123: .asciz "rha0"
t26_l1124: .asciz "rha3"
t26_l1125: .asciz "rha4"
t26_l1126: .asciz "rha9"
t26_l1127: .asciz "rbo0_m1"
t26_l1128: .asciz "rbo1_m1"
t26_l1129: .asciz "rbo3_m1"
t26_l1130: .asciz "rbo1_2"
t26_l1131: .asciz "rbo3_3"
t26_l1132: .asciz "rbo2_10"
t26_l1133: .asciz "rblm1"
t26_l1134: .asciz "rbl0"
t26_l1135: .asciz "rbl2"
t26_l1136: .asciz "rbl4"
t26_l1137: .asciz "rbl9"
t26_l1138: .asciz "rvs"
t26_l1139: .asciz "rsr"
t26_l1140: .asciz "rct0_10"
t26_l1141: .asciz "rct10_20"
t26_l1142: .asciz "rct20_10"
t26_l1143: .asciz "rctm10_10"
t26_l1144: .asciz "rct0_1"
t26_l1145: .asciz "rct7_7"
t26_l1146: .asciz "rsam5"
t26_l1147: .asciz "rsa0"
t26_l1148: .asciz "rsa3"
t26_l1149: .asciz "rsa10"
t26_l1150: .asciz "rgcm1_2"
t26_l1151: .asciz "rgsm1_2"
t26_l1152: .asciz "rgdm1_2"
t26_l1153: .asciz "rgc0_0"
t26_l1154: .asciz "rgs0_0"
t26_l1155: .asciz "rgd0_0"
t26_l1156: .asciz "rgc0_1"
t26_l1157: .asciz "rgs0_1"
t26_l1158: .asciz "rgd0_1"
t26_l1159: .asciz "rgc0_2"
t26_l1160: .asciz "rgs0_2"
t26_l1161: .asciz "rgd0_2"
t26_l1162: .asciz "rgc2_2"
t26_l1163: .asciz "rgs2_2"
t26_l1164: .asciz "rgd2_2"
t26_l1165: .asciz "rgc3_2"
t26_l1166: .asciz "rgs3_2"
t26_l1167: .asciz "rgd3_2"
t26_l1168: .asciz "rgc6_3"
t26_l1169: .asciz "rgs6_3"
t26_l1170: .asciz "rgd6_3"
t26_l1171: .asciz "rhr2_3"
t26_l1172: .asciz "rhe2_3"
t26_l1173: .asciz "rhw2_3"
t26_l1174: .asciz "rhr3_1"
t26_l1175: .asciz "rhe3_1"
t26_l1176: .asciz "rhw3_1"
t26_l1177: .asciz "rhr3_2"
t26_l1178: .asciz "rhe3_2"
t26_l1179: .asciz "rhw3_2"
t26_l1180: .asciz "rhr6_3"
t26_l1181: .asciz "rhe6_3"
t26_l1182: .asciz "rhw6_3"
t26_l1183: .asciz "rhr1_3"
t26_l1184: .asciz "rhe1_3"
t26_l1185: .asciz "rhw1_3"
t26_l1186: .asciz "rrc2_2"
t26_l1187: .asciz "rec2_2"
t26_l1188: .asciz "rwc2_2"
t26_l1189: .asciz "rvx2_2"
t26_l1190: .asciz "rvi2_2"
t26_l1191: .asciz "rpi2_2"
t26_l1192: .asciz "rtr2_2"
t26_l1193: .asciz "rrc3_2"
t26_l1194: .asciz "rec3_2"
t26_l1195: .asciz "rwc3_2"
t26_l1196: .asciz "rvx3_2"
t26_l1197: .asciz "rvi3_2"
t26_l1198: .asciz "rpi3_2"
t26_l1199: .asciz "rtr3_2"
t26_l1200: .asciz "rrc6_2"
t26_l1201: .asciz "rec6_2"
t26_l1202: .asciz "rwc6_2"
t26_l1203: .asciz "rvx6_2"
t26_l1204: .asciz "rvi6_2"
t26_l1205: .asciz "rpi6_2"
t26_l1206: .asciz "rtr6_2"
t26_l1207: .asciz "rrc3_3"
t26_l1208: .asciz "rec3_3"
t26_l1209: .asciz "rwc3_3"
t26_l1210: .asciz "rvx3_3"
t26_l1211: .asciz "rvi3_3"
t26_l1212: .asciz "rpi3_3"
t26_l1213: .asciz "rtr3_3"
t26_l1214: .asciz "rrc6_3"
t26_l1215: .asciz "rec6_3"
t26_l1216: .asciz "rwc6_3"
t26_l1217: .asciz "rvx6_3"
t26_l1218: .asciz "rvi6_3"
t26_l1219: .asciz "rpi6_3"
t26_l1220: .asciz "rtr6_3"
t26_l1221: .asciz "rrc7_1"
t26_l1222: .asciz "rec7_1"
t26_l1223: .asciz "rwc7_1"
t26_l1224: .asciz "rvx7_1"
t26_l1225: .asciz "rvi7_1"
t26_l1226: .asciz "rpi7_1"
t26_l1227: .asciz "rtr7_1"
t26_l1228: .asciz "rhl24_0"
t26_l1229: .asciz "rdm24_0"
t26_l1230: .asciz "rhl24_1"
t26_l1231: .asciz "rdm24_1"
t26_l1232: .asciz "rhl24_2"
t26_l1233: .asciz "rdm24_2"
t26_l1234: .asciz "rhl24_3"
t26_l1235: .asciz "rdm24_3"
t26_l1236: .asciz "rhl24_5"
t26_l1237: .asciz "rdm24_5"
t26_l1238: .asciz "rhl0_2"
t26_l1239: .asciz "rdm0_2"
t26_l1240: .asciz "rhl25_2"
t26_l1241: .asciz "rdm25_2"
t26_l1242: .asciz "rxpm1_0"
t26_l1243: .asciz "rxp0_0"
t26_l1244: .asciz "rxp2_0"
t26_l1245: .asciz "rxp2_1"
t26_l1246: .asciz "rxp7_1"
t26_l1247: .asciz "rtx0_2"
t26_l1248: .asciz "rtx5_0"
t26_l1249: .asciz "rtx3_1"
t26_l1250: .asciz "rtx5_2"
t26_l1251: .asciz "rtx7_3"
t26_l1252: .asciz "rtx2_9"
t26_l1253: .asciz "rem0_0"
t26_l1254: .asciz "remm1_1"
t26_l1255: .asciz "rem1_1"
t26_l1256: .asciz "rem3_2"
t26_l1257: .asciz "rem9_9"
t26_l1258: .asciz "rhdm1"
t26_l1259: .asciz "rhd0"
t26_l1260: .asciz "rhd1"
t26_l1261: .asciz "rhd3"
t26_l1262: .asciz "rhd9"
t26_l1263: .asciz "rhpm1"
t26_l1264: .asciz "rhp0"
t26_l1265: .asciz "rhp1"
t26_l1266: .asciz "rhp5"
t26_l1267: .asciz "rhp9"
t26_l1268: .asciz "rbdm1"
t26_l1269: .asciz "rbd0"
t26_l1270: .asciz "rbd4"
t26_l1271: .asciz "rbd9"
t26_l1272: .asciz "raid_warning_ticks"
t26_l1273: .asciz "raid_wave_delay"
t26_l1274: .asciz "raid_group_spawn_delay"
t26_l1275: .asciz "raid_toast_ticks"
t26_l1276: .asciz "raid_persist_ticks"
t26_l1277: .asciz "raid_center_search_step"
t26_l1278: .asciz "rcy64_60_70"
t26_l1279: .asciz "rcy60_60_70"
t26_l1280: .asciz "rcy70_60_70"
t26_l1281: .asciz "rcy59_60_70"
t26_l1282: .asciz "rcy71_60_70"
t26_l1283: .asciz "rirm1"
t26_l1284: .asciz "rir0"
t26_l1285: .asciz "rir5"
t26_l1286: .asciz "rir6"
t26_l1287: .asciz "rism1"
t26_l1288: .asciz "ris0"
t26_l1289: .asciz "ris1"
t26_l1290: .asciz "ris2"
t26_l1291: .asciz "ris3"
t26_l1292: .asciz "ris4"
t26_l1293: .asciz "ris5"
t26_l1294: .asciz "ris6"
t26_l1295: .asciz "rsdm1"
t26_l1296: .asciz "rsd0"
t26_l1297: .asciz "rsd3"
t26_l1298: .asciz "rsd4"
t26_l1299: .asciz "rsd7"
t26_l1300: .asciz "rsx0"
t26_l1301: .asciz "rsz0"
t26_l1302: .asciz "rsx1"
t26_l1303: .asciz "rsz1"
t26_l1304: .asciz "rsx2"
t26_l1305: .asciz "rsz2"
t26_l1306: .asciz "rsx3"
t26_l1307: .asciz "rsz3"
t26_l1308: .asciz "rsx5"
t26_l1309: .asciz "rsz5"
t26_l1310: .asciz "rgk3_4_5"
t26_l1311: .asciz "rgk3_4_4"
t26_l1312: .asciz "rgk0_0_0"
t26_l1313: .asciz "rgkm5_0_5"
t26_l1314: .asciz "rgk5_0_5"
t26_l1315: .asciz "rgk0_0_m1"
t26_l1316: .asciz "rco0_4_5"
t26_l1317: .asciz "rco1_4_5"
t26_l1318: .asciz "rco0_3_5"
t26_l1319: .asciz "rco0_0_0"
t26_l1320: .asciz "rco0_6_5"
t26_l1321: .asciz "rfa3_3"
t26_l1322: .asciz "rfa2_3"
t26_l1323: .asciz "rfa0_0"
t26_l1324: .asciz "rfam1_3"
t26_l1325: .asciz "rad0_0_2_5"
t26_l1326: .asciz "rad1_0_2_5"
t26_l1327: .asciz "rad0_10_2_5"
t26_l1328: .asciz "rad0_0_4_5"
t26_l1329: .asciz "rad0_0_0_5"
t26_l1330: .asciz "rnim2_5"
t26_l1331: .asciz "rni0_5"
t26_l1332: .asciz "rni4_5"
t26_l1333: .asciz "rni5_5"
t26_l1334: .asciz "rni2_3"
t26_l1335: .asciz "rrw0_5"
t26_l1336: .asciz "rrw4_5"
t26_l1337: .asciz "rrw5_5"
t26_l1338: .asciz "rrw0_0"
t26_l1339: .asciz "rrw2_7"
t26_l1340: .asciz "rrwm2_5"
t26_l1341: .asciz "rpp0_5"
t26_l1342: .asciz "rpp4_5"
t26_l1343: .asciz "rpp2_5"
t26_l1344: .asciz "rpp0_0"
t26_l1345: .asciz "rppm5_5"
t26_l1346: .asciz "rpp9_5"
t26_l1347: .asciz "rppm1_5"
t26_l1348: .asciz "ropm1"
t26_l1349: .asciz "rop0"
t26_l1350: .asciz "rop1"
t26_l1351: .asciz "rop5"
t26_l1352: .asciz "rop9"
t26_l1353: .asciz "rotm1"
t26_l1354: .asciz "rot0"
t26_l1355: .asciz "rot1"
t26_l1356: .asciz "rot4"
t26_l1357: .asciz "rot9"
t26_l1358: .asciz "rvxm1"
t26_l1359: .asciz "rvx0"
t26_l1360: .asciz "rvx1"
t26_l1361: .asciz "rvx5"
t26_l1362: .asciz "rvx9"
t26_l1363: .asciz "rhpam1"
t26_l1364: .asciz "rhpa0"
t26_l1365: .asciz "rhpa2"
t26_l1366: .asciz "rhpa9"
t26_l1367: .asciz "rcp0_1"
t26_l1368: .asciz "rcp2_1"
t26_l1369: .asciz "rcp1_1"
t26_l1370: .asciz "rcp4_1"
t26_l1371: .asciz "rcp0_0"
t26_l1372: .asciz "rcp2_0"
t26_l1373: .asciz "rcoo0_0_0_0_5"
t26_l1374: .asciz "rcoo3_4_0_0_5"
t26_l1375: .asciz "rcoo4_4_0_0_5"
t26_l1376: .asciz "rcoo10_10_5_5_8"
t26_l1377: .asciz "rcoo0_0_0_0_m1"
t26_l1378: .asciz "rcl5_0_10"
t26_l1379: .asciz "rclm5_0_10"
t26_l1380: .asciz "rcl15_0_10"
t26_l1381: .asciz "rcl0_0_10"
t26_l1382: .asciz "rga0_4"
t26_l1383: .asciz "rga1_4"
t26_l1384: .asciz "rga2_4"
t26_l1385: .asciz "rga4_4"
t26_l1386: .asciz "rga3_5"
t26_l1387: .asciz "rga0_0"
t26_l1388: .asciz "rgam2_3"
t26_l1389: .asciz "ral0"
t26_l1390: .asciz "ral89"
t26_l1391: .asciz "ral90"
t26_l1392: .asciz "ral180"
t26_l1393: .asciz "ral270"
t26_l1394: .asciz "ral359"
t26_l1395: .asciz "ralm90"
t26_l1396: .asciz "ral360"
t26_l1397: .asciz "ral725"
t26_l1398: .asciz "rhgi"
t26_l1399: .asciz "rgc2_0_1000"
t26_l1400: .asciz "rgc2_1_6000"
t26_l1401: .asciz "rgc2_2_6000"
t26_l1402: .asciz "rgc2_2_3000"
t26_l1403: .asciz "rgc2_5_6000"
t26_l1404: .asciz "rgc2_9_6000"
t26_l1405: .asciz "rgc2_1_0"
t26_l1406: .asciz "rwtwm1"
t26_l1407: .asciz "rwtw0"
t26_l1408: .asciz "rwtw4"
t26_l1409: .asciz "rrpm1"
t26_l1410: .asciz "rrp0"
t26_l1411: .asciz "rrp1"
t26_l1412: .asciz "rrp2"
t26_l1413: .asciz "rrp3"
t26_l1414: .asciz "rrp4"
t26_l1415: .asciz "rrp5"
t26_l1416: .asciz "rrp6"
t26_l1417: .asciz "ptc0"
t26_l1418: .asciz "ptc1"
t26_l1419: .asciz "ptc2"
t26_l1420: .asciz "ptc3"
t26_l1421: .asciz "ptc4"
t26_l1422: .asciz "ptc5"
t26_l1423: .asciz "ptc6"
t26_l1424: .asciz "ptc7"
t26_l1425: .asciz "ptc8"
t26_l1426: .asciz "ptc9"
t26_l1427: .asciz "ptc10"
t26_l1428: .asciz "ptc11"
t26_l1429: .asciz "ptc12"
t26_l1430: .asciz "ptc13"
t26_l1431: .asciz "ptc14"
t26_l1432: .asciz "ptc15"
t26_l1433: .asciz "ptc16"
t26_l1434: .asciz "ptc17"
t26_l1435: .asciz "ptc18"
t26_l1436: .asciz "ptc19"
t26_l1437: .asciz "ptc20"
t26_l1438: .asciz "ptc21"
t26_l1439: .asciz "ptc22"
t26_l1440: .asciz "ptcm1"
t26_l1441: .asciz "pnpm1"
t26_l1442: .asciz "pnp0"
t26_l1443: .asciz "pnp1"
t26_l1444: .asciz "pnp2"
t26_l1445: .asciz "pnp11"
t26_l1446: .asciz "pnp17"
t26_l1447: .asciz "pnp19"
t26_l1448: .asciz "pnp20"
t26_l1449: .asciz "pnp21"
t26_l1450: .asciz "pnp22"
t26_l1451: .asciz "pid15"
t26_l1452: .asciz "pic15"
t26_l1453: .asciz "pid16"
t26_l1454: .asciz "pic16"
t26_l1455: .asciz "pid17"
t26_l1456: .asciz "pic17"
t26_l1457: .asciz "pid18"
t26_l1458: .asciz "pic18"
t26_l1459: .asciz "pid19"
t26_l1460: .asciz "pic19"
t26_l1461: .asciz "pid20"
t26_l1462: .asciz "pic20"
t26_l1463: .asciz "pdt16_0"
t26_l1464: .asciz "pdt17_0"
t26_l1465: .asciz "pdt17_1"
t26_l1466: .asciz "pdt18_0"
t26_l1467: .asciz "pdt19_0"
t26_l1468: .asciz "pdt19_1"
t26_l1469: .asciz "pdt0_1"
t26_l1470: .asciz "pec2_0"
t26_l1471: .asciz "pec17_0"
t26_l1472: .asciz "pec17_1"
t26_l1473: .asciz "pec19_1"
t26_l1474: .asciz "pec18_0"
t26_l1475: .asciz "pec21_1"
t26_l1476: .asciz "pec16_0"
t26_l1477: .asciz "pclb0"
t26_l1478: .asciz "pclb8"
t26_l1479: .asciz "pclb9"
t26_l1480: .asciz "pclb10"
t26_l1481: .asciz "pclb11"
t26_l1482: .asciz "phz0"
t26_l1483: .asciz "phz2"
t26_l1484: .asciz "phz3"
t26_l1485: .asciz "phz4"
t26_l1486: .asciz "phz15"
t26_l1487: .asciz "phz16"
t26_l1488: .asciz "pbpm1"
t26_l1489: .asciz "pbp0"
t26_l1490: .asciz "pbp1"
t26_l1491: .asciz "pbp2"
t26_l1492: .asciz "pbp3"
t26_l1493: .asciz "pbp4"
t26_l1494: .asciz "pbp5"
t26_l1495: .asciz "pwc0_1"
t26_l1496: .asciz "psu0_1"
t26_l1497: .asciz "pwcm1_1"
t26_l1498: .asciz "psum1_1"
t26_l1499: .asciz "pwc1_0"
t26_l1500: .asciz "psu1_0"
t26_l1501: .asciz "pwc1_1"
t26_l1502: .asciz "psu1_1"
t26_l1503: .asciz "pwc3_1"
t26_l1504: .asciz "psu3_1"
t26_l1505: .asciz "pwc4_1"
t26_l1506: .asciz "psu4_1"
t26_l1507: .asciz "paw20_0"
t26_l1508: .asciz "paw20_1"
t26_l1509: .asciz "paw20_3"
t26_l1510: .asciz "paw0_3"
t26_l1511: .asciz "pawm5_1"
t26_l1512: .asciz "pap20_0"
t26_l1513: .asciz "pap20_5"
t26_l1514: .asciz "pap0_5"
t26_l1515: .asciz "pap20_m1"
t26_l1516: .asciz "pvpm10"
t26_l1517: .asciz "pvpm5"
t26_l1518: .asciz "pvpm4"
t26_l1519: .asciz "pvpm3"
t26_l1520: .asciz "pvpm1"
t26_l1521: .asciz "pvp0"
t26_l1522: .asciz "pvp1"
t26_l1523: .asciz "pvp3"
t26_l1524: .asciz "pmc1_0_0"
t26_l1525: .asciz "pmc2_1_0"
t26_l1526: .asciz "pmc2_2_0"
t26_l1527: .asciz "pmc16_0_0"
t26_l1528: .asciz "pmc17_0_0"
t26_l1529: .asciz "pmc17_0_1"
t26_l1530: .asciz "pmc2_m2_0"
t26_l1531: .asciz "pmc2_m5_0"
t26_l1532: .asciz "psc1_11_0_0"
t26_l1533: .asciz "psc2_6_0_0"
t26_l1534: .asciz "psc2_11_1_0"
t26_l1535: .asciz "psc17_1_0_0"
t26_l1536: .asciz "psc1_17_0_1"
t26_l1537: .asciz "psc2_6_m2_0"
t26_l1538: .asciz "pabm5"
t26_l1539: .asciz "pab0"
t26_l1540: .asciz "pab5"
t26_l1541: .asciz "phm3_4_0"
t26_l1542: .asciz "phc3_4_0"
t26_l1543: .asciz "pho3_4_0"
t26_l1544: .asciz "phe3_4_0"
t26_l1545: .asciz "phm1_2_3"
t26_l1546: .asciz "phc1_2_3"
t26_l1547: .asciz "pho1_2_3"
t26_l1548: .asciz "phe1_2_3"
t26_l1549: .asciz "phmm1_m2_m3"
t26_l1550: .asciz "phcm1_m2_m3"
t26_l1551: .asciz "phom1_m2_m3"
t26_l1552: .asciz "phem1_m2_m3"
t26_l1553: .asciz "phm0_0_0"
t26_l1554: .asciz "phc0_0_0"
t26_l1555: .asciz "pho0_0_0"
t26_l1556: .asciz "phe0_0_0"
t26_l1557: .asciz "phmm3_m4_m5"
t26_l1558: .asciz "phcm3_m4_m5"
t26_l1559: .asciz "phom3_m4_m5"
t26_l1560: .asciz "phem3_m4_m5"
t26_l1561: .asciz "phm5_m1_2"
t26_l1562: .asciz "phc5_m1_2"
t26_l1563: .asciz "pho5_m1_2"
t26_l1564: .asciz "phe5_m1_2"
t26_l1565: .asciz "phv3_4_0_0"
t26_l1566: .asciz "phv3_4_0_1"
t26_l1567: .asciz "phv3_4_0_2"
t26_l1568: .asciz "phv3_4_0_3"
t26_l1569: .asciz "phv3_4_0_4"
t26_l1570: .asciz "phvm2_3_m4_0"
t26_l1571: .asciz "phvm2_3_m4_1"
t26_l1572: .asciz "phvm2_3_m4_2"
t26_l1573: .asciz "phvm2_3_m4_3"
t26_l1574: .asciz "pew3_4_0_5"
t26_l1575: .asciz "pew3_4_0_4"
t26_l1576: .asciz "pew0_0_0_0"
t26_l1577: .asciz "pew1_1_1_1"
t26_l1578: .asciz "pew0_0_0_m1"
t26_l1579: .asciz "pew2_2_2_3"
t26_l1580: .asciz "pdi1_1_0"
t26_l1581: .asciz "pdi1_0_1"
t26_l1582: .asciz "pdi0_1_1"
t26_l1583: .asciz "pdi1_1_1"
t26_l1584: .asciz "pdi1_0_0"
t26_l1585: .asciz "pdi2_1_0"
t26_l1586: .asciz "pdi0_0_0"
t26_l1587: .asciz "pdim1_m1_0"
t26_l1588: .asciz "pdi0_m1_1"
t26_l1589: .asciz "pdi2_2_2"
t26_l1590: .asciz "pco1_1"
t26_l1591: .asciz "pco1_0"
t26_l1592: .asciz "pco0_1"
t26_l1593: .asciz "pco0_0"
t26_l1594: .asciz "pco5_5"
t26_l1595: .asciz "pdc10_1"
t26_l1596: .asciz "pdc100_1"
t26_l1597: .asciz "pdc10_0"
t26_l1598: .asciz "pdc0_1"
t26_l1599: .asciz "pdcm5_1"
t26_l1600: .asciz "pfc10_20"
t26_l1601: .asciz "pfc0_0"
t26_l1602: .asciz "ptb10_10_12_8"
t26_l1603: .asciz "ptb12_8_10_10"
t26_l1604: .asciz "ptb5_5_6_6"
t26_l1605: .asciz "ptb6_6_5_5"
t26_l1606: .asciz "ptb5_5_5_5"
t26_l1607: .asciz "ptb10_10_8_12"
t26_l1608: .asciz "pfw10_20_100"
t26_l1609: .asciz "pfw10_20_50"
t26_l1610: .asciz "pfw10_20_3000"
t26_l1611: .asciz "pfw10_20_5000"
t26_l1612: .asciz "ppb10_20_1000_12_18"
t26_l1613: .asciz "ppb12_18_1000_10_20"
t26_l1614: .asciz "ppb10_20_1000_10_21"
t26_l1615: .asciz "ppb10_21_1000_10_20"
t26_l1616: .asciz "ppb20_10_1000_15_16"
t26_l1617: .asciz "pmim1_0"
t26_l1618: .asciz "pmi0_0"
t26_l1619: .asciz "pmi10_0"
t26_l1620: .asciz "pmi50_10"
t26_l1621: .asciz "pmi100000_0"
t26_l1622: .asciz "pmi10_m5"
t26_l1623: .asciz "pmi30_5"
t26_l1624: .asciz "pst1_100_10"
t26_l1625: .asciz "pst0_9_10"
t26_l1626: .asciz "pst0_10_10"
t26_l1627: .asciz "pst0_100_0"
t26_l1628: .asciz "pst0_0_10"
t26_l1629: .asciz "pst0_5_10"
t26_l1630: .asciz "psr10_20_0"
t26_l1631: .asciz "psr10_20_1"
t26_l1632: .asciz "psr10_21_0"
t26_l1633: .asciz "psr0_20_0"
t26_l1634: .asciz "psr5_0_0"
t26_l1635: .asciz "psr5_10_0"
t26_l1636: .asciz "pcs0_1"
t26_l1637: .asciz "pcs1_1"
t26_l1638: .asciz "pcs2_1"
t26_l1639: .asciz "pcsm5_1"
t26_l1640: .asciz "pcs0_m1"
t26_l1641: .asciz "pcs0_0"
t26_l1642: .asciz "pcs1_0"
t26_l1643: .asciz "pcd0_3"
t26_l1644: .asciz "pcd3_3"
t26_l1645: .asciz "pcd4_3"
t26_l1646: .asciz "pcdm1_3"
t26_l1647: .asciz "pcd0_m1"
t26_l1648: .asciz "pcd2_0"
t26_l1649: .asciz "ppk0_0_0"
t26_l1650: .asciz "pux0_0_0"
t26_l1651: .asciz "puy0_0_0"
t26_l1652: .asciz "puz0_0_0"
t26_l1653: .asciz "ppk1_2_3"
t26_l1654: .asciz "pux1_2_3"
t26_l1655: .asciz "puy1_2_3"
t26_l1656: .asciz "puz1_2_3"
t26_l1657: .asciz "ppk123456_64_789012"
t26_l1658: .asciz "pux123456_64_789012"
t26_l1659: .asciz "puy123456_64_789012"
t26_l1660: .asciz "puz123456_64_789012"
t26_l1661: .asciz "ppk2097151_4095_1073741823"
t26_l1662: .asciz "pux2097151_4095_1073741823"
t26_l1663: .asciz "puy2097151_4095_1073741823"
t26_l1664: .asciz "puz2097151_4095_1073741823"
t26_l1665: .asciz "ppk100_m5_200000"
t26_l1666: .asciz "pux100_m5_200000"
t26_l1667: .asciz "puy100_m5_200000"
t26_l1668: .asciz "puz100_m5_200000"
t26_l1669: .asciz "pd80_0"
t26_l1670: .asciz "pd80_m5"
t26_l1671: .asciz "pd81_m1"
t26_l1672: .asciz "pd85_0"
t26_l1673: .asciz "pd81_1"
t26_l1674: .asciz "pd80_5"
t26_l1675: .asciz "pd8m1_1"
t26_l1676: .asciz "pd8m5_0"
t26_l1677: .asciz "pd8m1_m1"
t26_l1678: .asciz "pd83_m2"
t26_l1679: .asciz "pd83_2"
t26_l1680: .asciz "pdx0"
t26_l1681: .asciz "pdz0"
t26_l1682: .asciz "pdx1"
t26_l1683: .asciz "pdz1"
t26_l1684: .asciz "pdx2"
t26_l1685: .asciz "pdz2"
t26_l1686: .asciz "pdx3"
t26_l1687: .asciz "pdz3"
t26_l1688: .asciz "pdx4"
t26_l1689: .asciz "pdz4"
t26_l1690: .asciz "pdx5"
t26_l1691: .asciz "pdz5"
t26_l1692: .asciz "pdx6"
t26_l1693: .asciz "pdz6"
t26_l1694: .asciz "pdx7"
t26_l1695: .asciz "pdz7"
t26_l1696: .asciz "pdxm1"
t26_l1697: .asciz "pdzm1"
t26_l1698: .asciz "pdx8"
t26_l1699: .asciz "pdz8"
t26_l1700: .asciz "prd0_1"
t26_l1701: .asciz "prd7_1"
t26_l1702: .asciz "prd2_3"
t26_l1703: .asciz "prd3_m1"
t26_l1704: .asciz "prd1_9"
t26_l1705: .asciz "prd0_m1"
t26_l1706: .asciz "prdm1_1"
t26_l1707: .asciz "prd8_1"
t26_l1708: .asciz "prd3_8"
t26_l1709: .asciz "popm1"
t26_l1710: .asciz "pop0"
t26_l1711: .asciz "pop1"
t26_l1712: .asciz "pop2"
t26_l1713: .asciz "pop3"
t26_l1714: .asciz "pop4"
t26_l1715: .asciz "pop5"
t26_l1716: .asciz "pop6"
t26_l1717: .asciz "pop7"
t26_l1718: .asciz "pop8"
t26_l1719: .asciz "pch0"
t26_l1720: .asciz "pch15"
t26_l1721: .asciz "pch16"
t26_l1722: .asciz "pch31"
t26_l1723: .asciz "pchm1"
t26_l1724: .asciz "pchm16"
t26_l1725: .asciz "pchm17"
t26_l1726: .asciz "pch100"
t26_l1727: .asciz "pchm100"
t26_l1728: .asciz "plo0"
t26_l1729: .asciz "plo15"
t26_l1730: .asciz "plo16"
t26_l1731: .asciz "plo31"
t26_l1732: .asciz "plom1"
t26_l1733: .asciz "plom16"
t26_l1734: .asciz "plom17"
t26_l1735: .asciz "pre0"
t26_l1736: .asciz "pre511"
t26_l1737: .asciz "pre512"
t26_l1738: .asciz "prem1"
t26_l1739: .asciz "prem512"
t26_l1740: .asciz "prem513"
t26_l1741: .asciz "pre1000"
t26_l1742: .asciz "prl0"
t26_l1743: .asciz "prl511"
t26_l1744: .asciz "prl512"
t26_l1745: .asciz "prlm1"
t26_l1746: .asciz "prlm512"
t26_l1747: .asciz "prl1000"
t26_l1748: .asciz "prk1_2"
t26_l1749: .asciz "prkx1_2"
t26_l1750: .asciz "prkz1_2"
t26_l1751: .asciz "prk0_0"
t26_l1752: .asciz "prkx0_0"
t26_l1753: .asciz "prkz0_0"
t26_l1754: .asciz "prk74565_424090"
t26_l1755: .asciz "prkx74565_424090"
t26_l1756: .asciz "prkz74565_424090"
t26_l1757: .asciz "prk4294967295_1"
t26_l1758: .asciz "prkx4294967295_1"
t26_l1759: .asciz "prkz4294967295_1"
t26_l1760: .asciz "ppm0_0_0_3_4_12"
t26_l1761: .asciz "ppm1_2_3_1_2_3"
t26_l1762: .asciz "ppmm1_m2_m3_1_2_3"
t26_l1763: .asciz "ppm5_5_5_2_1_0"
t26_l1764: .asciz "pwr3_4_0_5"
t26_l1765: .asciz "pwr3_4_0_4"
t26_l1766: .asciz "pwr0_0_0_0"
t26_l1767: .asciz "prn3_4_25"
t26_l1768: .asciz "prn3_4_24"
t26_l1769: .asciz "prn0_0_0"
t26_l1770: .asciz "prn10_0_m1"
t26_l1771: .asciz "prn2_2_8"
t26_l1772: .asciz "pddm1"
t26_l1773: .asciz "pdd0"
t26_l1774: .asciz "pdd1"
t26_l1775: .asciz "pdd3"
t26_l1776: .asciz "pdd5"
t26_l1777: .asciz "pno1_0"
t26_l1778: .asciz "pdo1_0"
t26_l1779: .asciz "pno17_0"
t26_l1780: .asciz "pdo17_0"
t26_l1781: .asciz "pno17_1"
t26_l1782: .asciz "pdo17_1"
t26_l1783: .asciz "pno0_0"
t26_l1784: .asciz "pdo0_0"
t26_l1785: .asciz "pno22_1"
t26_l1786: .asciz "pdo22_1"
t26_l1787: .asciz "pbo50_50"
t26_l1788: .asciz "pbo50_49"
t26_l1789: .asciz "pbo0_0"
t26_l1790: .asciz "pbom1_10"
t26_l1791: .asciz "pbo10_m1"
t26_l1792: .asciz "pbo50_100"

.section .note.GNU-stack,"",@progbits
