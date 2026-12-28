.intel_syntax noprefix

.section .text
.global selftest27_main
.type selftest27_main, @function
selftest27_main:
    push rbx
    sub rsp, 8
    # avf-1
    mov rdi, -1
    call advr_valid_frame
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l0]
    call rt_check_eq
    # aft-1
    mov rdi, -1
    call advr_frame_is_task
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1]
    call rt_check_eq
    # afg-1
    mov rdi, -1
    call advr_frame_is_goal
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l2]
    call rt_check_eq
    # afc-1
    mov rdi, -1
    call advr_frame_is_challenge
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l3]
    call rt_check_eq
    # ast-1
    mov rdi, -1
    call advr_frame_show_toast
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l4]
    call rt_check_eq
    # aan-1
    mov rdi, -1
    call advr_frame_announce_to_chat
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l5]
    call rt_check_eq
    # abt-1
    mov rdi, -1
    call advr_frame_border_thickness
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l6]
    call rt_check_eq
    # acl-1
    mov rdi, -1
    call advr_frame_color
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l7]
    call rt_check_eq
    # ads-1
    mov rdi, -1
    call advr_frame_display_scale
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l8]
    call rt_check_eq
    # avf0
    mov rdi, 0
    call advr_valid_frame
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l9]
    call rt_check_eq
    # aft0
    mov rdi, 0
    call advr_frame_is_task
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l10]
    call rt_check_eq
    # afg0
    mov rdi, 0
    call advr_frame_is_goal
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l11]
    call rt_check_eq
    # afc0
    mov rdi, 0
    call advr_frame_is_challenge
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l12]
    call rt_check_eq
    # ast0
    mov rdi, 0
    call advr_frame_show_toast
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l13]
    call rt_check_eq
    # aan0
    mov rdi, 0
    call advr_frame_announce_to_chat
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l14]
    call rt_check_eq
    # abt0
    mov rdi, 0
    call advr_frame_border_thickness
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l15]
    call rt_check_eq
    # acl0
    mov rdi, 0
    call advr_frame_color
    mov rdi, rax
    mov rsi, 16777215
    lea rdx, [rip + t27_l16]
    call rt_check_eq
    # ads0
    mov rdi, 0
    call advr_frame_display_scale
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l17]
    call rt_check_eq
    # avf1
    mov rdi, 1
    call advr_valid_frame
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l18]
    call rt_check_eq
    # aft1
    mov rdi, 1
    call advr_frame_is_task
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l19]
    call rt_check_eq
    # afg1
    mov rdi, 1
    call advr_frame_is_goal
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l20]
    call rt_check_eq
    # afc1
    mov rdi, 1
    call advr_frame_is_challenge
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l21]
    call rt_check_eq
    # ast1
    mov rdi, 1
    call advr_frame_show_toast
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l22]
    call rt_check_eq
    # aan1
    mov rdi, 1
    call advr_frame_announce_to_chat
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l23]
    call rt_check_eq
    # abt1
    mov rdi, 1
    call advr_frame_border_thickness
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l24]
    call rt_check_eq
    # acl1
    mov rdi, 1
    call advr_frame_color
    mov rdi, rax
    mov rsi, 16777045
    lea rdx, [rip + t27_l25]
    call rt_check_eq
    # ads1
    mov rdi, 1
    call advr_frame_display_scale
    mov rdi, rax
    mov rsi, 110
    lea rdx, [rip + t27_l26]
    call rt_check_eq
    # avf2
    mov rdi, 2
    call advr_valid_frame
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l27]
    call rt_check_eq
    # aft2
    mov rdi, 2
    call advr_frame_is_task
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l28]
    call rt_check_eq
    # afg2
    mov rdi, 2
    call advr_frame_is_goal
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l29]
    call rt_check_eq
    # afc2
    mov rdi, 2
    call advr_frame_is_challenge
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l30]
    call rt_check_eq
    # ast2
    mov rdi, 2
    call advr_frame_show_toast
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l31]
    call rt_check_eq
    # aan2
    mov rdi, 2
    call advr_frame_announce_to_chat
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l32]
    call rt_check_eq
    # abt2
    mov rdi, 2
    call advr_frame_border_thickness
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t27_l33]
    call rt_check_eq
    # acl2
    mov rdi, 2
    call advr_frame_color
    mov rdi, rax
    mov rsi, 16755200
    lea rdx, [rip + t27_l34]
    call rt_check_eq
    # ads2
    mov rdi, 2
    call advr_frame_display_scale
    mov rdi, rax
    mov rsi, 125
    lea rdx, [rip + t27_l35]
    call rt_check_eq
    # avf3
    mov rdi, 3
    call advr_valid_frame
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l36]
    call rt_check_eq
    # aft3
    mov rdi, 3
    call advr_frame_is_task
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l37]
    call rt_check_eq
    # afg3
    mov rdi, 3
    call advr_frame_is_goal
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l38]
    call rt_check_eq
    # afc3
    mov rdi, 3
    call advr_frame_is_challenge
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l39]
    call rt_check_eq
    # ast3
    mov rdi, 3
    call advr_frame_show_toast
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l40]
    call rt_check_eq
    # aan3
    mov rdi, 3
    call advr_frame_announce_to_chat
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l41]
    call rt_check_eq
    # abt3
    mov rdi, 3
    call advr_frame_border_thickness
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l42]
    call rt_check_eq
    # acl3
    mov rdi, 3
    call advr_frame_color
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l43]
    call rt_check_eq
    # ads3
    mov rdi, 3
    call advr_frame_display_scale
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l44]
    call rt_check_eq
    # acx0_0
    mov rdi, 0
    mov rsi, 0
    call advr_frame_completion_xp
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l45]
    call rt_check_eq
    # acx0_10
    mov rdi, 0
    mov rsi, 10
    call advr_frame_completion_xp
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l46]
    call rt_check_eq
    # acx1_10
    mov rdi, 1
    mov rsi, 10
    call advr_frame_completion_xp
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t27_l47]
    call rt_check_eq
    # acx2_10
    mov rdi, 2
    mov rsi, 10
    call advr_frame_completion_xp
    mov rdi, rax
    mov rsi, 30
    lea rdx, [rip + t27_l48]
    call rt_check_eq
    # acx2_-5
    mov rdi, 2
    mov rsi, -5
    call advr_frame_completion_xp
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l49]
    call rt_check_eq
    # acx3_10
    mov rdi, 3
    mov rsi, 10
    call advr_frame_completion_xp
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l50]
    call rt_check_eq
    # acx1_0
    mov rdi, 1
    mov rsi, 0
    call advr_frame_completion_xp
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t27_l51]
    call rt_check_eq
    # arf0
    mov rdi, 0
    call advr_root_frame
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l52]
    call rt_check_eq
    # arf1
    mov rdi, 1
    call advr_root_frame
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l53]
    call rt_check_eq
    # arf-1
    mov rdi, -1
    call advr_root_frame
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l54]
    call rt_check_eq
    # atd0_0
    mov rdi, 0
    mov rsi, 0
    call advr_tree_depth
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l55]
    call rt_check_eq
    # atd3_0
    mov rdi, 3
    mov rsi, 0
    call advr_tree_depth
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l56]
    call rt_check_eq
    # atd0_1
    mov rdi, 0
    mov rsi, 1
    call advr_tree_depth
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l57]
    call rt_check_eq
    # atd3_1
    mov rdi, 3
    mov rsi, 1
    call advr_tree_depth
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t27_l58]
    call rt_check_eq
    # atd-2_1
    mov rdi, -2
    mov rsi, 1
    call advr_tree_depth
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l59]
    call rt_check_eq
    # atd5_1
    mov rdi, 5
    mov rsi, 1
    call advr_tree_depth
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t27_l60]
    call rt_check_eq
    # apv0_0
    mov rdi, 0
    mov rsi, 0
    call advr_parent_visible
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l61]
    call rt_check_eq
    # apv0_1
    mov rdi, 0
    mov rsi, 1
    call advr_parent_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l62]
    call rt_check_eq
    # apv1_1
    mov rdi, 1
    mov rsi, 1
    call advr_parent_visible
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l63]
    call rt_check_eq
    # apv-1_0
    mov rdi, -1
    mov rsi, 0
    call advr_parent_visible
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l64]
    call rt_check_eq
    # apv5_0
    mov rdi, 5
    mov rsi, 0
    call advr_parent_visible
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l65]
    call rt_check_eq
    # apc0
    mov rdi, 0
    call advr_popcount64
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l66]
    call rt_check_eq
    # apc1
    mov rdi, 1
    call advr_popcount64
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l67]
    call rt_check_eq
    # apc7
    mov rdi, 7
    call advr_popcount64
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t27_l68]
    call rt_check_eq
    # apc255
    mov rdi, 255
    call advr_popcount64
    mov rdi, rax
    mov rsi, 8
    lea rdx, [rip + t27_l69]
    call rt_check_eq
    # apc-1
    mov rdi, -1
    call advr_popcount64
    mov rdi, rax
    mov rsi, 64
    lea rdx, [rip + t27_l70]
    call rt_check_eq
    # apc1099511627781
    mov rdi, 1099511627781
    call advr_popcount64
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t27_l71]
    call rt_check_eq
    # apc9223372036854775808
    mov rdi, 9223372036854775808
    call advr_popcount64
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l72]
    call rt_check_eq
    # apc123456789
    mov rdi, 123456789
    call advr_popcount64
    mov rdi, rax
    mov rsi, 16
    lea rdx, [rip + t27_l73]
    call rt_check_eq
    # acs0_0
    mov rdi, 0
    mov rsi, 0
    call advr_criteria_set
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l74]
    call rt_check_eq
    # acc0_0
    mov rdi, 0
    mov rsi, 0
    call advr_criteria_clear
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l75]
    call rt_check_eq
    # ach0_0
    mov rdi, 0
    mov rsi, 0
    call advr_criteria_has
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l76]
    call rt_check_eq
    # acs0_3
    mov rdi, 0
    mov rsi, 3
    call advr_criteria_set
    mov rdi, rax
    mov rsi, 8
    lea rdx, [rip + t27_l77]
    call rt_check_eq
    # acc0_3
    mov rdi, 0
    mov rsi, 3
    call advr_criteria_clear
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l78]
    call rt_check_eq
    # ach0_3
    mov rdi, 0
    mov rsi, 3
    call advr_criteria_has
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l79]
    call rt_check_eq
    # acs5_1
    mov rdi, 5
    mov rsi, 1
    call advr_criteria_set
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t27_l80]
    call rt_check_eq
    # acc5_1
    mov rdi, 5
    mov rsi, 1
    call advr_criteria_clear
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t27_l81]
    call rt_check_eq
    # ach5_1
    mov rdi, 5
    mov rsi, 1
    call advr_criteria_has
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l82]
    call rt_check_eq
    # acs0_-1
    mov rdi, 0
    mov rsi, -1
    call advr_criteria_set
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l83]
    call rt_check_eq
    # acc0_-1
    mov rdi, 0
    mov rsi, -1
    call advr_criteria_clear
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l84]
    call rt_check_eq
    # ach0_-1
    mov rdi, 0
    mov rsi, -1
    call advr_criteria_has
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l85]
    call rt_check_eq
    # acs0_64
    mov rdi, 0
    mov rsi, 64
    call advr_criteria_set
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l86]
    call rt_check_eq
    # acc0_64
    mov rdi, 0
    mov rsi, 64
    call advr_criteria_clear
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l87]
    call rt_check_eq
    # ach0_64
    mov rdi, 0
    mov rsi, 64
    call advr_criteria_has
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l88]
    call rt_check_eq
    # acs7_63
    mov rdi, 7
    mov rsi, 63
    call advr_criteria_set
    mov rdi, rax
    mov rsi, 9223372036854775815
    lea rdx, [rip + t27_l89]
    call rt_check_eq
    # acc7_63
    mov rdi, 7
    mov rsi, 63
    call advr_criteria_clear
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t27_l90]
    call rt_check_eq
    # ach7_63
    mov rdi, 7
    mov rsi, 63
    call advr_criteria_has
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l91]
    call rt_check_eq
    # act0
    mov rdi, 0
    call advr_criteria_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l92]
    call rt_check_eq
    # act5
    mov rdi, 5
    call advr_criteria_count
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l93]
    call rt_check_eq
    # act255
    mov rdi, 255
    call advr_criteria_count
    mov rdi, rax
    mov rsi, 8
    lea rdx, [rip + t27_l94]
    call rt_check_eq
    # act9223372036854775808
    mov rdi, 9223372036854775808
    call advr_criteria_count
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l95]
    call rt_check_eq
    # act12
    mov rdi, 12
    call advr_criteria_count
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l96]
    call rt_check_eq
    # alb0
    mov rdi, 0
    call advr_criteria_lowest
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t27_l97]
    call rt_check_eq
    # alb1
    mov rdi, 1
    call advr_criteria_lowest
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l98]
    call rt_check_eq
    # alb4
    mov rdi, 4
    call advr_criteria_lowest
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l99]
    call rt_check_eq
    # alb12
    mov rdi, 12
    call advr_criteria_lowest
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l100]
    call rt_check_eq
    # alb9223372036854775808
    mov rdi, 9223372036854775808
    call advr_criteria_lowest
    mov rdi, rax
    mov rsi, 63
    lea rdx, [rip + t27_l101]
    call rt_check_eq
    # alb7
    mov rdi, 7
    call advr_criteria_lowest
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l102]
    call rt_check_eq
    # alb10
    mov rdi, 10
    call advr_criteria_lowest
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l103]
    call rt_check_eq
    # acb0
    mov rdi, 0
    call advr_criteria_clear_lowest
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l104]
    call rt_check_eq
    # acb1
    mov rdi, 1
    call advr_criteria_clear_lowest
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l105]
    call rt_check_eq
    # acb12
    mov rdi, 12
    call advr_criteria_clear_lowest
    mov rdi, rax
    mov rsi, 8
    lea rdx, [rip + t27_l106]
    call rt_check_eq
    # acb7
    mov rdi, 7
    call advr_criteria_clear_lowest
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t27_l107]
    call rt_check_eq
    # acb255
    mov rdi, 255
    call advr_criteria_clear_lowest
    mov rdi, rax
    mov rsi, 254
    lea rdx, [rip + t27_l108]
    call rt_check_eq
    # acm5_10
    mov rdi, 5
    mov rsi, 10
    call advr_criteria_merge
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t27_l109]
    call rt_check_eq
    # acx5_10
    mov rdi, 5
    mov rsi, 10
    call advr_criteria_xor
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t27_l110]
    call rt_check_eq
    # acm0_0
    mov rdi, 0
    mov rsi, 0
    call advr_criteria_merge
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l111]
    call rt_check_eq
    # acx0_0
    mov rdi, 0
    mov rsi, 0
    call advr_criteria_xor
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l112]
    call rt_check_eq
    # acm7_0
    mov rdi, 7
    mov rsi, 0
    call advr_criteria_merge
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t27_l113]
    call rt_check_eq
    # acx7_0
    mov rdi, 7
    mov rsi, 0
    call advr_criteria_xor
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t27_l114]
    call rt_check_eq
    # arm5_5
    mov rdi, 5
    mov rsi, 5
    call advr_requirements_met
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l115]
    call rt_check_eq
    # aad5_5
    mov rdi, 5
    mov rsi, 5
    call advr_any_criteria_done
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l116]
    call rt_check_eq
    # acp5_5
    mov rdi, 5
    mov rsi, 5
    call advr_criteria_progress
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l117]
    call rt_check_eq
    # app5_5
    mov rdi, 5
    mov rsi, 5
    call advr_criteria_progress_pct
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l118]
    call rt_check_eq
    # arm4_5
    mov rdi, 4
    mov rsi, 5
    call advr_requirements_met
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l119]
    call rt_check_eq
    # aad4_5
    mov rdi, 4
    mov rsi, 5
    call advr_any_criteria_done
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l120]
    call rt_check_eq
    # acp4_5
    mov rdi, 4
    mov rsi, 5
    call advr_criteria_progress
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l121]
    call rt_check_eq
    # app4_5
    mov rdi, 4
    mov rsi, 5
    call advr_criteria_progress_pct
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t27_l122]
    call rt_check_eq
    # arm0_0
    mov rdi, 0
    mov rsi, 0
    call advr_requirements_met
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l123]
    call rt_check_eq
    # aad0_0
    mov rdi, 0
    mov rsi, 0
    call advr_any_criteria_done
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l124]
    call rt_check_eq
    # acp0_0
    mov rdi, 0
    mov rsi, 0
    call advr_criteria_progress
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l125]
    call rt_check_eq
    # app0_0
    mov rdi, 0
    mov rsi, 0
    call advr_criteria_progress_pct
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l126]
    call rt_check_eq
    # arm0_1
    mov rdi, 0
    mov rsi, 1
    call advr_requirements_met
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l127]
    call rt_check_eq
    # aad0_1
    mov rdi, 0
    mov rsi, 1
    call advr_any_criteria_done
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l128]
    call rt_check_eq
    # acp0_1
    mov rdi, 0
    mov rsi, 1
    call advr_criteria_progress
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l129]
    call rt_check_eq
    # app0_1
    mov rdi, 0
    mov rsi, 1
    call advr_criteria_progress_pct
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l130]
    call rt_check_eq
    # arm7_5
    mov rdi, 7
    mov rsi, 5
    call advr_requirements_met
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l131]
    call rt_check_eq
    # aad7_5
    mov rdi, 7
    mov rsi, 5
    call advr_any_criteria_done
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l132]
    call rt_check_eq
    # acp7_5
    mov rdi, 7
    mov rsi, 5
    call advr_criteria_progress
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l133]
    call rt_check_eq
    # app7_5
    mov rdi, 7
    mov rsi, 5
    call advr_criteria_progress_pct
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l134]
    call rt_check_eq
    # arm2_5
    mov rdi, 2
    mov rsi, 5
    call advr_requirements_met
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l135]
    call rt_check_eq
    # aad2_5
    mov rdi, 2
    mov rsi, 5
    call advr_any_criteria_done
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l136]
    call rt_check_eq
    # acp2_5
    mov rdi, 2
    mov rsi, 5
    call advr_criteria_progress
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l137]
    call rt_check_eq
    # app2_5
    mov rdi, 2
    mov rsi, 5
    call advr_criteria_progress_pct
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l138]
    call rt_check_eq
    # acn0
    mov rdi, 0
    call advr_criteria_total
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l139]
    call rt_check_eq
    # acn1
    mov rdi, 1
    call advr_criteria_total
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l140]
    call rt_check_eq
    # acn2
    mov rdi, 2
    call advr_criteria_total
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l141]
    call rt_check_eq
    # acn5
    mov rdi, 5
    call advr_criteria_total
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l142]
    call rt_check_eq
    # acn7
    mov rdi, 7
    call advr_criteria_total
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t27_l143]
    call rt_check_eq
    # acn255
    mov rdi, 255
    call advr_criteria_total
    mov rdi, rax
    mov rsi, 8
    lea rdx, [rip + t27_l144]
    call rt_check_eq
    # ads21_0_1
    mov rdi, 1
    mov rsi, 0
    mov rdx, 1
    call advr_criteria_display_state
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l145]
    call rt_check_eq
    # ads20_0_1
    mov rdi, 0
    mov rsi, 0
    mov rdx, 1
    call advr_criteria_display_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l146]
    call rt_check_eq
    # ads21_1_1
    mov rdi, 1
    mov rsi, 1
    mov rdx, 1
    call advr_criteria_display_state
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t27_l147]
    call rt_check_eq
    # ads20_0_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    call advr_criteria_display_state
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t27_l148]
    call rt_check_eq
    # ads22_1_2
    mov rdi, 2
    mov rsi, 1
    mov rdx, 2
    call advr_criteria_display_state
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l149]
    call rt_check_eq
    # ads22_0_2
    mov rdi, 2
    mov rsi, 0
    mov rdx, 2
    call advr_criteria_display_state
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t27_l150]
    call rt_check_eq
    # acd1_5_5
    mov rdi, 1
    mov rsi, 5
    mov rdx, 5
    call advr_criteria_delta
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l151]
    call rt_check_eq
    # acd0_7_5
    mov rdi, 0
    mov rsi, 7
    mov rdx, 5
    call advr_criteria_delta
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l152]
    call rt_check_eq
    # acd7_0_5
    mov rdi, 7
    mov rsi, 0
    mov rdx, 5
    call advr_criteria_delta
    mov rdi, rax
    mov rsi, -2
    lea rdx, [rip + t27_l153]
    call rt_check_eq
    # acd0_0_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    call advr_criteria_delta
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l154]
    call rt_check_eq
    # anu1_7
    mov rdi, 1
    mov rsi, 7
    call advr_new_criteria_unlocked
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l155]
    call rt_check_eq
    # anu7_7
    mov rdi, 7
    mov rsi, 7
    call advr_new_criteria_unlocked
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l156]
    call rt_check_eq
    # anu0_5
    mov rdi, 0
    mov rsi, 5
    call advr_new_criteria_unlocked
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l157]
    call rt_check_eq
    # anu0_0
    mov rdi, 0
    mov rsi, 0
    call advr_new_criteria_unlocked
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l158]
    call rt_check_eq
    # aclp5_10
    mov rdi, 5
    mov rsi, 10
    call advr_clamp_progress
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t27_l159]
    call rt_check_eq
    # aclp-1_10
    mov rdi, -1
    mov rsi, 10
    call advr_clamp_progress
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l160]
    call rt_check_eq
    # aclp15_10
    mov rdi, 15
    mov rsi, 10
    call advr_clamp_progress
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l161]
    call rt_check_eq
    # aclp5_0
    mov rdi, 5
    mov rsi, 0
    call advr_clamp_progress
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l162]
    call rt_check_eq
    # aclp5_-3
    mov rdi, 5
    mov rsi, -3
    call advr_clamp_progress
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l163]
    call rt_check_eq
    # asp5_10_3
    mov rdi, 5
    mov rsi, 10
    mov rdx, 3
    call advr_step_progress
    mov rdi, rax
    mov rsi, 8
    lea rdx, [rip + t27_l164]
    call rt_check_eq
    # asp5_10_-9
    mov rdi, 5
    mov rsi, 10
    mov rdx, -9
    call advr_step_progress
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l165]
    call rt_check_eq
    # asp8_10_5
    mov rdi, 8
    mov rsi, 10
    mov rdx, 5
    call advr_step_progress
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l166]
    call rt_check_eq
    # asp5_0_1
    mov rdi, 5
    mov rsi, 0
    mov rdx, 1
    call advr_step_progress
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l167]
    call rt_check_eq
    # asp0_10_0
    mov rdi, 0
    mov rsi, 10
    mov rdx, 0
    call advr_step_progress
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l168]
    call rt_check_eq
    # asp12_10_2
    mov rdi, 12
    mov rsi, 10
    mov rdx, 2
    call advr_step_progress
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l169]
    call rt_check_eq
    # asr0_10_3
    mov rdi, 0
    mov rsi, 10
    mov rdx, 3
    call advr_steps_remaining
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t27_l170]
    call rt_check_eq
    # asr10_10_3
    mov rdi, 10
    mov rsi, 10
    mov rdx, 3
    call advr_steps_remaining
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l171]
    call rt_check_eq
    # asr9_10_3
    mov rdi, 9
    mov rsi, 10
    mov rdx, 3
    call advr_steps_remaining
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l172]
    call rt_check_eq
    # asr0_10_0
    mov rdi, 0
    mov rsi, 10
    mov rdx, 0
    call advr_steps_remaining
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l173]
    call rt_check_eq
    # asr0_10_-2
    mov rdi, 0
    mov rsi, 10
    mov rdx, -2
    call advr_steps_remaining
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l174]
    call rt_check_eq
    # asr0_11_4
    mov rdi, 0
    mov rsi, 11
    mov rdx, 4
    call advr_steps_remaining
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t27_l175]
    call rt_check_eq
    # aim10_10
    mov rdi, 10
    mov rsi, 10
    call advr_is_maxed
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l176]
    call rt_check_eq
    # aim9_10
    mov rdi, 9
    mov rsi, 10
    call advr_is_maxed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l177]
    call rt_check_eq
    # aim5_0
    mov rdi, 5
    mov rsi, 0
    call advr_is_maxed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l178]
    call rt_check_eq
    # aim11_10
    mov rdi, 11
    mov rsi, 10
    call advr_is_maxed
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l179]
    call rt_check_eq
    # apc25_10
    mov rdi, 5
    mov rsi, 10
    call advr_progress_percent
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t27_l180]
    call rt_check_eq
    # apc215_10
    mov rdi, 15
    mov rsi, 10
    call advr_progress_percent
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l181]
    call rt_check_eq
    # apc2-1_10
    mov rdi, -1
    mov rsi, 10
    call advr_progress_percent
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l182]
    call rt_check_eq
    # apc25_0
    mov rdi, 5
    mov rsi, 0
    call advr_progress_percent
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l183]
    call rt_check_eq
    # apc21_3
    mov rdi, 1
    mov rsi, 3
    call advr_progress_percent
    mov rdi, rax
    mov rsi, 33
    lea rdx, [rip + t27_l184]
    call rt_check_eq
    # apc20_10
    mov rdi, 0
    mov rsi, 10
    call advr_progress_percent
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l185]
    call rt_check_eq
    # apb5_10
    mov rdi, 5
    mov rsi, 10
    call advr_progress_basis_points
    mov rdi, rax
    mov rsi, 5000
    lea rdx, [rip + t27_l186]
    call rt_check_eq
    # apb1_3
    mov rdi, 1
    mov rsi, 3
    call advr_progress_basis_points
    mov rdi, rax
    mov rsi, 3333
    lea rdx, [rip + t27_l187]
    call rt_check_eq
    # apb15_10
    mov rdi, 15
    mov rsi, 10
    call advr_progress_basis_points
    mov rdi, rax
    mov rsi, 10000
    lea rdx, [rip + t27_l188]
    call rt_check_eq
    # apb5_0
    mov rdi, 5
    mov rsi, 0
    call advr_progress_basis_points
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l189]
    call rt_check_eq
    # apb2_3
    mov rdi, 2
    mov rsi, 3
    call advr_progress_basis_points
    mov rdi, rax
    mov rsi, 6666
    lea rdx, [rip + t27_l190]
    call rt_check_eq
    # apb7_8
    mov rdi, 7
    mov rsi, 8
    call advr_progress_basis_points
    mov rdi, rax
    mov rsi, 8750
    lea rdx, [rip + t27_l191]
    call rt_check_eq
    # acr0_5_10
    mov rdi, 0
    mov rsi, 5
    mov rdx, 10
    call advr_completion_ratio
    mov rdi, rax
    mov rsi, 500
    lea rdx, [rip + t27_l192]
    call rt_check_eq
    # acr1_5_10
    mov rdi, 1
    mov rsi, 5
    mov rdx, 10
    call advr_completion_ratio
    mov rdi, rax
    mov rsi, 500
    lea rdx, [rip + t27_l193]
    call rt_check_eq
    # acr2_9_10
    mov rdi, 2
    mov rsi, 9
    mov rdx, 10
    call advr_completion_ratio
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l194]
    call rt_check_eq
    # acr2_10_10
    mov rdi, 2
    mov rsi, 10
    mov rdx, 10
    call advr_completion_ratio
    mov rdi, rax
    mov rsi, 1000
    lea rdx, [rip + t27_l195]
    call rt_check_eq
    # acr2_15_10
    mov rdi, 2
    mov rsi, 15
    mov rdx, 10
    call advr_completion_ratio
    mov rdi, rax
    mov rsi, 1000
    lea rdx, [rip + t27_l196]
    call rt_check_eq
    # acr0_5_0
    mov rdi, 0
    mov rsi, 5
    mov rdx, 0
    call advr_completion_ratio
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l197]
    call rt_check_eq
    # acr2_0_10
    mov rdi, 2
    mov rsi, 0
    mov rdx, 10
    call advr_completion_ratio
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l198]
    call rt_check_eq
    # abw50_10
    mov rdi, 50
    mov rsi, 10
    call advr_progress_bar_width
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t27_l199]
    call rt_check_eq
    # abw100_10
    mov rdi, 100
    mov rsi, 10
    call advr_progress_bar_width
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l200]
    call rt_check_eq
    # abw150_10
    mov rdi, 150
    mov rsi, 10
    call advr_progress_bar_width
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l201]
    call rt_check_eq
    # abw-1_10
    mov rdi, -1
    mov rsi, 10
    call advr_progress_bar_width
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l202]
    call rt_check_eq
    # abw50_0
    mov rdi, 50
    mov rsi, 0
    call advr_progress_bar_width
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l203]
    call rt_check_eq
    # abw33_7
    mov rdi, 33
    mov rsi, 7
    call advr_progress_bar_width
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l204]
    call rt_check_eq
    # abw1_100
    mov rdi, 1
    mov rsi, 100
    call advr_progress_bar_width
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l205]
    call rt_check_eq
    # avs0_0_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    call advr_visibility_state
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l206]
    call rt_check_eq
    # avs0_0_1
    mov rdi, 0
    mov rsi, 0
    mov rdx, 1
    call advr_visibility_state
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l207]
    call rt_check_eq
    # avs0_1_0
    mov rdi, 0
    mov rsi, 1
    mov rdx, 0
    call advr_visibility_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l208]
    call rt_check_eq
    # avs0_1_1
    mov rdi, 0
    mov rsi, 1
    mov rdx, 1
    call advr_visibility_state
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l209]
    call rt_check_eq
    # avs2_0_0
    mov rdi, 2
    mov rsi, 0
    mov rdx, 0
    call advr_visibility_state
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l210]
    call rt_check_eq
    # avs2_0_1
    mov rdi, 2
    mov rsi, 0
    mov rdx, 1
    call advr_visibility_state
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l211]
    call rt_check_eq
    # avs2_1_0
    mov rdi, 2
    mov rsi, 1
    mov rdx, 0
    call advr_visibility_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l212]
    call rt_check_eq
    # avs1_0_1
    mov rdi, 1
    mov rsi, 0
    mov rdx, 1
    call advr_visibility_state
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l213]
    call rt_check_eq
    # avs3_0_0
    mov rdi, 3
    mov rsi, 0
    mov rdx, 0
    call advr_visibility_state
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l214]
    call rt_check_eq
    # avs-1_0_0
    mov rdi, -1
    mov rsi, 0
    mov rdx, 0
    call advr_visibility_state
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l215]
    call rt_check_eq
    # ahc1_0
    mov rdi, 1
    mov rsi, 0
    call advr_hidden_until_complete
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l216]
    call rt_check_eq
    # ahc1_1
    mov rdi, 1
    mov rsi, 1
    call advr_hidden_until_complete
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l217]
    call rt_check_eq
    # ahc0_0
    mov rdi, 0
    mov rsi, 0
    call advr_hidden_until_complete
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l218]
    call rt_check_eq
    # ahc0_1
    mov rdi, 0
    mov rsi, 1
    call advr_hidden_until_complete
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l219]
    call rt_check_eq
    # asa1_0_0
    mov rdi, 1
    mov rsi, 0
    mov rdx, 0
    call advr_should_announce
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l220]
    call rt_check_eq
    # asa1_1_0
    mov rdi, 1
    mov rsi, 1
    mov rdx, 0
    call advr_should_announce
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l221]
    call rt_check_eq
    # asa1_0_1
    mov rdi, 1
    mov rsi, 0
    mov rdx, 1
    call advr_should_announce
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l222]
    call rt_check_eq
    # asa0_0_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    call advr_should_announce
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l223]
    call rt_check_eq
    # ash0_0_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    call advr_should_toast
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l224]
    call rt_check_eq
    # ash2_0_0
    mov rdi, 2
    mov rsi, 0
    mov rdx, 0
    call advr_should_toast
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l225]
    call rt_check_eq
    # ash2_0_1
    mov rdi, 2
    mov rsi, 0
    mov rdx, 1
    call advr_should_toast
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l226]
    call rt_check_eq
    # ash2_1_0
    mov rdi, 2
    mov rsi, 1
    mov rdx, 0
    call advr_should_toast
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l227]
    call rt_check_eq
    # ash1_1_0
    mov rdi, 1
    mov rsi, 1
    mov rdx, 0
    call advr_should_toast
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l228]
    call rt_check_eq
    # ash1_1_1
    mov rdi, 1
    mov rsi, 1
    mov rdx, 1
    call advr_should_toast
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l229]
    call rt_check_eq
    # ash1_0_0
    mov rdi, 1
    mov rsi, 0
    mov rdx, 0
    call advr_should_toast
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l230]
    call rt_check_eq
    # ash-1_0_0
    mov rdi, -1
    mov rsi, 0
    mov rdx, 0
    call advr_should_toast
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l231]
    call rt_check_eq
    # arc1_0
    mov rdi, 1
    mov rsi, 0
    call advr_reward_claimable
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l232]
    call rt_check_eq
    # arc1_1
    mov rdi, 1
    mov rsi, 1
    call advr_reward_claimable
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l233]
    call rt_check_eq
    # arc0_0
    mov rdi, 0
    mov rsi, 0
    call advr_reward_claimable
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l234]
    call rt_check_eq
    # acw1_0_10_2
    mov rdi, 1
    mov rsi, 0
    mov rdx, 10
    mov rcx, 2
    call advr_claim_rewards
    mov rdi, rax
    mov rsi, 12
    lea rdx, [rip + t27_l235]
    call rt_check_eq
    # acw1_1_10_2
    mov rdi, 1
    mov rsi, 1
    mov rdx, 10
    mov rcx, 2
    call advr_claim_rewards
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l236]
    call rt_check_eq
    # acw0_0_10_2
    mov rdi, 0
    mov rsi, 0
    mov rdx, 10
    mov rcx, 2
    call advr_claim_rewards
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l237]
    call rt_check_eq
    # acw1_0_-5_3
    mov rdi, 1
    mov rsi, 0
    mov rdx, -5
    mov rcx, 3
    call advr_claim_rewards
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t27_l238]
    call rt_check_eq
    # acw1_0_0_0
    mov rdi, 1
    mov rsi, 0
    mov rdx, 0
    mov rcx, 0
    call advr_claim_rewards
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l239]
    call rt_check_eq
    # acw1_0_5_-2
    mov rdi, 1
    mov rsi, 0
    mov rdx, 5
    mov rcx, -2
    call advr_claim_rewards
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t27_l240]
    call rt_check_eq
    # aru5_1
    mov rdi, 5
    mov rsi, 1
    call advr_recipe_unlocks
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t27_l241]
    call rt_check_eq
    # aru5_0
    mov rdi, 5
    mov rsi, 0
    call advr_recipe_unlocks
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l242]
    call rt_check_eq
    # aru-3_1
    mov rdi, -3
    mov rsi, 1
    call advr_recipe_unlocks
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l243]
    call rt_check_eq
    # aru0_1
    mov rdi, 0
    mov rsi, 1
    call advr_recipe_unlocks
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l244]
    call rt_check_eq
    # aer1_10
    mov rdi, 1
    mov rsi, 10
    call advr_experience_reward
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l245]
    call rt_check_eq
    # aer0_10
    mov rdi, 0
    mov rsi, 10
    call advr_experience_reward
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l246]
    call rt_check_eq
    # aer1_-1
    mov rdi, 1
    mov rsi, -1
    call advr_experience_reward
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l247]
    call rt_check_eq
    # aer1_0
    mov rdi, 1
    mov rsi, 0
    call advr_experience_reward
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l248]
    call rt_check_eq
    # aer1_5
    mov rdi, 1
    mov rsi, 5
    call advr_experience_reward
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t27_l249]
    call rt_check_eq
    # asp20_1
    mov rdi, 0
    mov rsi, 1
    call advr_sort_priority
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l250]
    call rt_check_eq
    # asp20_0
    mov rdi, 0
    mov rsi, 0
    call advr_sort_priority
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t27_l251]
    call rt_check_eq
    # asp21_1
    mov rdi, 1
    mov rsi, 1
    call advr_sort_priority
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l252]
    call rt_check_eq
    # asp22_0
    mov rdi, 2
    mov rsi, 0
    call advr_sort_priority
    mov rdi, rax
    mov rsi, 25
    lea rdx, [rip + t27_l253]
    call rt_check_eq
    # asp2-1_1
    mov rdi, -1
    mov rsi, 1
    call advr_sort_priority
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l254]
    call rt_check_eq
    # asp29_1
    mov rdi, 9
    mov rsi, 1
    call advr_sort_priority
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t27_l255]
    call rt_check_eq
    # asp22_9
    mov rdi, 2
    mov rsi, 9
    call advr_sort_priority
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t27_l256]
    call rt_check_eq
    # aff-1
    mov rdi, -1
    call advr_frame_from_name
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t27_l257]
    call rt_check_eq
    # aff0
    mov rdi, 0
    call advr_frame_from_name
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l258]
    call rt_check_eq
    # aff1
    mov rdi, 1
    call advr_frame_from_name
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l259]
    call rt_check_eq
    # aff2
    mov rdi, 2
    call advr_frame_from_name
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l260]
    call rt_check_eq
    # aff3
    mov rdi, 3
    call advr_frame_from_name
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t27_l261]
    call rt_check_eq
    # aal7_3
    mov rdi, 7
    mov rsi, 3
    call advr_complete_all
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l262]
    call rt_check_eq
    # aal3_3
    mov rdi, 3
    mov rsi, 3
    call advr_complete_all
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l263]
    call rt_check_eq
    # aal0_0
    mov rdi, 0
    mov rsi, 0
    call advr_complete_all
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l264]
    call rt_check_eq
    # aal7_4
    mov rdi, 7
    mov rsi, 4
    call advr_complete_all
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l265]
    call rt_check_eq
    # aal15_4
    mov rdi, 15
    mov rsi, 4
    call advr_complete_all
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l266]
    call rt_check_eq
    # aal-1_62
    mov rdi, -1
    mov rsi, 62
    call advr_complete_all
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l267]
    call rt_check_eq
    # aal-1_63
    mov rdi, -1
    mov rsi, 63
    call advr_complete_all
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l268]
    call rt_check_eq
    # aal5_3
    mov rdi, 5
    mov rsi, 3
    call advr_complete_all
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l269]
    call rt_check_eq
    # afi7_3
    mov rdi, 7
    mov rsi, 3
    call advr_first_incomplete
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l270]
    call rt_check_eq
    # afi7_7
    mov rdi, 7
    mov rsi, 7
    call advr_first_incomplete
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t27_l271]
    call rt_check_eq
    # afi5_0
    mov rdi, 5
    mov rsi, 0
    call advr_first_incomplete
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l272]
    call rt_check_eq
    # afi0_0
    mov rdi, 0
    mov rsi, 0
    call advr_first_incomplete
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t27_l273]
    call rt_check_eq
    # afi7_6
    mov rdi, 7
    mov rsi, 6
    call advr_first_incomplete
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l274]
    call rt_check_eq
    # afi31_21
    mov rdi, 31
    mov rsi, 21
    call advr_first_incomplete
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l275]
    call rt_check_eq
    # afm0
    mov rdi, 0
    call advr_full_mask
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l276]
    call rt_check_eq
    # afm1
    mov rdi, 1
    call advr_full_mask
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l277]
    call rt_check_eq
    # afm5
    mov rdi, 5
    call advr_full_mask
    mov rdi, rax
    mov rsi, 31
    lea rdx, [rip + t27_l278]
    call rt_check_eq
    # afm62
    mov rdi, 62
    call advr_full_mask
    mov rdi, rax
    mov rsi, 4611686018427387903
    lea rdx, [rip + t27_l279]
    call rt_check_eq
    # afm63
    mov rdi, 63
    call advr_full_mask
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l280]
    call rt_check_eq
    # afm-1
    mov rdi, -1
    call advr_full_mask
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l281]
    call rt_check_eq
    # amc3_7
    mov rdi, 3
    mov rsi, 7
    call advr_missing_count
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l282]
    call rt_check_eq
    # amc7_7
    mov rdi, 7
    mov rsi, 7
    call advr_missing_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l283]
    call rt_check_eq
    # amc0_5
    mov rdi, 0
    mov rsi, 5
    call advr_missing_count
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l284]
    call rt_check_eq
    # amc0_0
    mov rdi, 0
    mov rsi, 0
    call advr_missing_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l285]
    call rt_check_eq
    # amc12_10
    mov rdi, 12
    mov rsi, 10
    call advr_missing_count
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l286]
    call rt_check_eq
    # ada0_0
    mov rdi, 0
    mov rsi, 0
    call advr_done_all_criteria
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l287]
    call rt_check_eq
    # ada0_1
    mov rdi, 0
    mov rsi, 1
    call advr_done_all_criteria
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l288]
    call rt_check_eq
    # ada1_1
    mov rdi, 1
    mov rsi, 1
    call advr_done_all_criteria
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l289]
    call rt_check_eq
    # ada5_4
    mov rdi, 5
    mov rsi, 4
    call advr_done_all_criteria
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l290]
    call rt_check_eq
    # ada3_0
    mov rdi, 3
    mov rsi, 0
    call advr_done_all_criteria
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l291]
    call rt_check_eq
    # ahp0_5_10_0
    mov rdi, 0
    mov rsi, 5
    mov rdx, 10
    mov rcx, 0
    call advr_hidden_progress_pct
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t27_l292]
    call rt_check_eq
    # ahp0_5_10_1
    mov rdi, 0
    mov rsi, 5
    mov rdx, 10
    mov rcx, 1
    call advr_hidden_progress_pct
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l293]
    call rt_check_eq
    # ahp2_10_10_1
    mov rdi, 2
    mov rsi, 10
    mov rdx, 10
    mov rcx, 1
    call advr_hidden_progress_pct
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l294]
    call rt_check_eq
    # ahp0_10_10_1
    mov rdi, 0
    mov rsi, 10
    mov rdx, 10
    mov rcx, 1
    call advr_hidden_progress_pct
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l295]
    call rt_check_eq
    # ahp0_5_10_5
    mov rdi, 0
    mov rsi, 5
    mov rdx, 10
    mov rcx, 5
    call advr_hidden_progress_pct
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l296]
    call rt_check_eq
    # ahp0_15_10_1
    mov rdi, 0
    mov rsi, 15
    mov rdx, 10
    mov rcx, 1
    call advr_hidden_progress_pct
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l297]
    call rt_check_eq
    # aol2_5_3
    mov rdi, 2
    mov rsi, 5
    mov rdx, 3
    call advr_objective_line_width
    mov rdi, rax
    mov rsi, 60
    lea rdx, [rip + t27_l298]
    call rt_check_eq
    # aol-1_5_-2
    mov rdi, -1
    mov rsi, 5
    mov rdx, -2
    call advr_objective_line_width
    mov rdi, rax
    mov rsi, 30
    lea rdx, [rip + t27_l299]
    call rt_check_eq
    # aol0_0_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    call advr_objective_line_width
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l300]
    call rt_check_eq
    # aol1_1_1
    mov rdi, 1
    mov rsi, 1
    mov rdx, 1
    call advr_objective_line_width
    mov rdi, rax
    mov rsi, 18
    lea rdx, [rip + t27_l301]
    call rt_check_eq
    # acb21_2
    mov rdi, 1
    mov rsi, 2
    call advr_challenge_bonus
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l302]
    call rt_check_eq
    # acb21_1
    mov rdi, 1
    mov rsi, 1
    call advr_challenge_bonus
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l303]
    call rt_check_eq
    # acb20_2
    mov rdi, 0
    mov rsi, 2
    call advr_challenge_bonus
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l304]
    call rt_check_eq
    # acb21_0
    mov rdi, 1
    mov rsi, 0
    call advr_challenge_bonus
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l305]
    call rt_check_eq
    # ard1_1
    mov rdi, 1
    mov rsi, 1
    call advr_criteria_required_for_display
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l306]
    call rt_check_eq
    # ard0_1
    mov rdi, 0
    mov rsi, 1
    call advr_criteria_required_for_display
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l307]
    call rt_check_eq
    # ard5_0
    mov rdi, 5
    mov rsi, 0
    call advr_criteria_required_for_display
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l308]
    call rt_check_eq
    # ard3_3
    mov rdi, 3
    mov rsi, 3
    call advr_criteria_required_for_display
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l309]
    call rt_check_eq
    # aaf0_1_2
    mov rdi, 0
    mov rsi, 1
    mov rdx, 2
    call advr_all_frames_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l310]
    call rt_check_eq
    # aaf0_1_3
    mov rdi, 0
    mov rsi, 1
    mov rdx, 3
    call advr_all_frames_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l311]
    call rt_check_eq
    # aaf-1_0_0
    mov rdi, -1
    mov rsi, 0
    mov rdx, 0
    call advr_all_frames_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l312]
    call rt_check_eq
    # aaf2_2_2
    mov rdi, 2
    mov rsi, 2
    mov rdx, 2
    call advr_all_frames_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l313]
    call rt_check_eq
    # sft-1
    mov rdi, -1
    call smelt_fuel_ticks
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l314]
    call rt_check_eq
    # sft0
    mov rdi, 0
    call smelt_fuel_ticks
    mov rdi, rax
    mov rsi, 20000
    lea rdx, [rip + t27_l315]
    call rt_check_eq
    # sft1
    mov rdi, 1
    call smelt_fuel_ticks
    mov rdi, rax
    mov rsi, 16000
    lea rdx, [rip + t27_l316]
    call rt_check_eq
    # sft2
    mov rdi, 2
    call smelt_fuel_ticks
    mov rdi, rax
    mov rsi, 4000
    lea rdx, [rip + t27_l317]
    call rt_check_eq
    # sft3
    mov rdi, 3
    call smelt_fuel_ticks
    mov rdi, rax
    mov rsi, 2400
    lea rdx, [rip + t27_l318]
    call rt_check_eq
    # sft4
    mov rdi, 4
    call smelt_fuel_ticks
    mov rdi, rax
    mov rsi, 1600
    lea rdx, [rip + t27_l319]
    call rt_check_eq
    # sft5
    mov rdi, 5
    call smelt_fuel_ticks
    mov rdi, rax
    mov rsi, 1600
    lea rdx, [rip + t27_l320]
    call rt_check_eq
    # sft6
    mov rdi, 6
    call smelt_fuel_ticks
    mov rdi, rax
    mov rsi, 1200
    lea rdx, [rip + t27_l321]
    call rt_check_eq
    # sft7
    mov rdi, 7
    call smelt_fuel_ticks
    mov rdi, rax
    mov rsi, 300
    lea rdx, [rip + t27_l322]
    call rt_check_eq
    # sft8
    mov rdi, 8
    call smelt_fuel_ticks
    mov rdi, rax
    mov rsi, 300
    lea rdx, [rip + t27_l323]
    call rt_check_eq
    # sft9
    mov rdi, 9
    call smelt_fuel_ticks
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l324]
    call rt_check_eq
    # sft10
    mov rdi, 10
    call smelt_fuel_ticks
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l325]
    call rt_check_eq
    # sft11
    mov rdi, 11
    call smelt_fuel_ticks
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l326]
    call rt_check_eq
    # sft12
    mov rdi, 12
    call smelt_fuel_ticks
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l327]
    call rt_check_eq
    # sft13
    mov rdi, 13
    call smelt_fuel_ticks
    mov rdi, rax
    mov rsi, 67
    lea rdx, [rip + t27_l328]
    call rt_check_eq
    # sft14
    mov rdi, 14
    call smelt_fuel_ticks
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l329]
    call rt_check_eq
    # sft15
    mov rdi, 15
    call smelt_fuel_ticks
    mov rdi, rax
    mov rsi, 300
    lea rdx, [rip + t27_l330]
    call rt_check_eq
    # sft16
    mov rdi, 16
    call smelt_fuel_ticks
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t27_l331]
    call rt_check_eq
    # sft17
    mov rdi, 17
    call smelt_fuel_ticks
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t27_l332]
    call rt_check_eq
    # sft18
    mov rdi, 18
    call smelt_fuel_ticks
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l333]
    call rt_check_eq
    # sif-1
    mov rdi, -1
    call smelt_is_fuel
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l334]
    call rt_check_eq
    # sif0
    mov rdi, 0
    call smelt_is_fuel
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l335]
    call rt_check_eq
    # sif4
    mov rdi, 4
    call smelt_is_fuel
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l336]
    call rt_check_eq
    # sif13
    mov rdi, 13
    call smelt_is_fuel
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l337]
    call rt_check_eq
    # sif16
    mov rdi, 16
    call smelt_is_fuel
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l338]
    call rt_check_eq
    # sif17
    mov rdi, 17
    call smelt_is_fuel
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l339]
    call rt_check_eq
    # sif18
    mov rdi, 18
    call smelt_is_fuel
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l340]
    call rt_check_eq
    # sif99
    mov rdi, 99
    call smelt_is_fuel
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l341]
    call rt_check_eq
    # stt-1
    mov rdi, -1
    call smelt_fuel_tier
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l342]
    call rt_check_eq
    # stt0
    mov rdi, 0
    call smelt_fuel_tier
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t27_l343]
    call rt_check_eq
    # stt1
    mov rdi, 1
    call smelt_fuel_tier
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t27_l344]
    call rt_check_eq
    # stt2
    mov rdi, 2
    call smelt_fuel_tier
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t27_l345]
    call rt_check_eq
    # stt3
    mov rdi, 3
    call smelt_fuel_tier
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t27_l346]
    call rt_check_eq
    # stt4
    mov rdi, 4
    call smelt_fuel_tier
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l347]
    call rt_check_eq
    # stt7
    mov rdi, 7
    call smelt_fuel_tier
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l348]
    call rt_check_eq
    # stt10
    mov rdi, 10
    call smelt_fuel_tier
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l349]
    call rt_check_eq
    # stt13
    mov rdi, 13
    call smelt_fuel_tier
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l350]
    call rt_check_eq
    # stt14
    mov rdi, 14
    call smelt_fuel_tier
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l351]
    call rt_check_eq
    # stt16
    mov rdi, 16
    call smelt_fuel_tier
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l352]
    call rt_check_eq
    # stt17
    mov rdi, 17
    call smelt_fuel_tier
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l353]
    call rt_check_eq
    # stt99
    mov rdi, 99
    call smelt_fuel_tier
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l354]
    call rt_check_eq
    # sfs-1
    mov rdi, -1
    call smelt_fuel_score
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l355]
    call rt_check_eq
    # sfs0
    mov rdi, 0
    call smelt_fuel_score
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l356]
    call rt_check_eq
    # sfs4
    mov rdi, 4
    call smelt_fuel_score
    mov rdi, rax
    mov rsi, 16
    lea rdx, [rip + t27_l357]
    call rt_check_eq
    # sfs13
    mov rdi, 13
    call smelt_fuel_score
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l358]
    call rt_check_eq
    # sfs16
    mov rdi, 16
    call smelt_fuel_score
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l359]
    call rt_check_eq
    # sfs17
    mov rdi, 17
    call smelt_fuel_score
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l360]
    call rt_check_eq
    # sfs99
    mov rdi, 99
    call smelt_fuel_score
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l361]
    call rt_check_eq
    # sck-1
    mov rdi, -1
    call smelt_cook_ticks
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l362]
    call rt_check_eq
    # sck0
    mov rdi, 0
    call smelt_cook_ticks
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l363]
    call rt_check_eq
    # sck13
    mov rdi, 13
    call smelt_cook_ticks
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l364]
    call rt_check_eq
    # sck27
    mov rdi, 27
    call smelt_cook_ticks
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l365]
    call rt_check_eq
    # sck28
    mov rdi, 28
    call smelt_cook_ticks
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l366]
    call rt_check_eq
    # sck99
    mov rdi, 99
    call smelt_cook_ticks
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l367]
    call rt_check_eq
    # sio-1
    mov rdi, -1
    call smelt_is_ore
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l368]
    call rt_check_eq
    # sbo-1
    mov rdi, -1
    call smelt_blast_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l369]
    call rt_check_eq
    # sfd-1
    mov rdi, -1
    call smelt_is_food
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l370]
    call rt_check_eq
    # ssm-1
    mov rdi, -1
    call smelt_smoker_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l371]
    call rt_check_eq
    # spr-1
    mov rdi, -1
    call smelt_preferred_station
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t27_l372]
    call rt_check_eq
    # sio0
    mov rdi, 0
    call smelt_is_ore
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l373]
    call rt_check_eq
    # sbo0
    mov rdi, 0
    call smelt_blast_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l374]
    call rt_check_eq
    # sfd0
    mov rdi, 0
    call smelt_is_food
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l375]
    call rt_check_eq
    # ssm0
    mov rdi, 0
    call smelt_smoker_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l376]
    call rt_check_eq
    # spr0
    mov rdi, 0
    call smelt_preferred_station
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l377]
    call rt_check_eq
    # sio1
    mov rdi, 1
    call smelt_is_ore
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l378]
    call rt_check_eq
    # sbo1
    mov rdi, 1
    call smelt_blast_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l379]
    call rt_check_eq
    # sfd1
    mov rdi, 1
    call smelt_is_food
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l380]
    call rt_check_eq
    # ssm1
    mov rdi, 1
    call smelt_smoker_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l381]
    call rt_check_eq
    # spr1
    mov rdi, 1
    call smelt_preferred_station
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l382]
    call rt_check_eq
    # sio2
    mov rdi, 2
    call smelt_is_ore
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l383]
    call rt_check_eq
    # sbo2
    mov rdi, 2
    call smelt_blast_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l384]
    call rt_check_eq
    # sfd2
    mov rdi, 2
    call smelt_is_food
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l385]
    call rt_check_eq
    # ssm2
    mov rdi, 2
    call smelt_smoker_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l386]
    call rt_check_eq
    # spr2
    mov rdi, 2
    call smelt_preferred_station
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l387]
    call rt_check_eq
    # sio3
    mov rdi, 3
    call smelt_is_ore
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l388]
    call rt_check_eq
    # sbo3
    mov rdi, 3
    call smelt_blast_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l389]
    call rt_check_eq
    # sfd3
    mov rdi, 3
    call smelt_is_food
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l390]
    call rt_check_eq
    # ssm3
    mov rdi, 3
    call smelt_smoker_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l391]
    call rt_check_eq
    # spr3
    mov rdi, 3
    call smelt_preferred_station
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l392]
    call rt_check_eq
    # sio4
    mov rdi, 4
    call smelt_is_ore
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l393]
    call rt_check_eq
    # sbo4
    mov rdi, 4
    call smelt_blast_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l394]
    call rt_check_eq
    # sfd4
    mov rdi, 4
    call smelt_is_food
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l395]
    call rt_check_eq
    # ssm4
    mov rdi, 4
    call smelt_smoker_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l396]
    call rt_check_eq
    # spr4
    mov rdi, 4
    call smelt_preferred_station
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l397]
    call rt_check_eq
    # sio5
    mov rdi, 5
    call smelt_is_ore
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l398]
    call rt_check_eq
    # sbo5
    mov rdi, 5
    call smelt_blast_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l399]
    call rt_check_eq
    # sfd5
    mov rdi, 5
    call smelt_is_food
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l400]
    call rt_check_eq
    # ssm5
    mov rdi, 5
    call smelt_smoker_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l401]
    call rt_check_eq
    # spr5
    mov rdi, 5
    call smelt_preferred_station
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l402]
    call rt_check_eq
    # sio6
    mov rdi, 6
    call smelt_is_ore
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l403]
    call rt_check_eq
    # sbo6
    mov rdi, 6
    call smelt_blast_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l404]
    call rt_check_eq
    # sfd6
    mov rdi, 6
    call smelt_is_food
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l405]
    call rt_check_eq
    # ssm6
    mov rdi, 6
    call smelt_smoker_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l406]
    call rt_check_eq
    # spr6
    mov rdi, 6
    call smelt_preferred_station
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l407]
    call rt_check_eq
    # sio7
    mov rdi, 7
    call smelt_is_ore
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l408]
    call rt_check_eq
    # sbo7
    mov rdi, 7
    call smelt_blast_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l409]
    call rt_check_eq
    # sfd7
    mov rdi, 7
    call smelt_is_food
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l410]
    call rt_check_eq
    # ssm7
    mov rdi, 7
    call smelt_smoker_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l411]
    call rt_check_eq
    # spr7
    mov rdi, 7
    call smelt_preferred_station
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l412]
    call rt_check_eq
    # sio8
    mov rdi, 8
    call smelt_is_ore
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l413]
    call rt_check_eq
    # sbo8
    mov rdi, 8
    call smelt_blast_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l414]
    call rt_check_eq
    # sfd8
    mov rdi, 8
    call smelt_is_food
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l415]
    call rt_check_eq
    # ssm8
    mov rdi, 8
    call smelt_smoker_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l416]
    call rt_check_eq
    # spr8
    mov rdi, 8
    call smelt_preferred_station
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l417]
    call rt_check_eq
    # sio9
    mov rdi, 9
    call smelt_is_ore
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l418]
    call rt_check_eq
    # sbo9
    mov rdi, 9
    call smelt_blast_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l419]
    call rt_check_eq
    # sfd9
    mov rdi, 9
    call smelt_is_food
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l420]
    call rt_check_eq
    # ssm9
    mov rdi, 9
    call smelt_smoker_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l421]
    call rt_check_eq
    # spr9
    mov rdi, 9
    call smelt_preferred_station
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l422]
    call rt_check_eq
    # sio10
    mov rdi, 10
    call smelt_is_ore
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l423]
    call rt_check_eq
    # sbo10
    mov rdi, 10
    call smelt_blast_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l424]
    call rt_check_eq
    # sfd10
    mov rdi, 10
    call smelt_is_food
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l425]
    call rt_check_eq
    # ssm10
    mov rdi, 10
    call smelt_smoker_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l426]
    call rt_check_eq
    # spr10
    mov rdi, 10
    call smelt_preferred_station
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l427]
    call rt_check_eq
    # sio11
    mov rdi, 11
    call smelt_is_ore
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l428]
    call rt_check_eq
    # sbo11
    mov rdi, 11
    call smelt_blast_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l429]
    call rt_check_eq
    # sfd11
    mov rdi, 11
    call smelt_is_food
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l430]
    call rt_check_eq
    # ssm11
    mov rdi, 11
    call smelt_smoker_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l431]
    call rt_check_eq
    # spr11
    mov rdi, 11
    call smelt_preferred_station
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l432]
    call rt_check_eq
    # sio12
    mov rdi, 12
    call smelt_is_ore
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l433]
    call rt_check_eq
    # sbo12
    mov rdi, 12
    call smelt_blast_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l434]
    call rt_check_eq
    # sfd12
    mov rdi, 12
    call smelt_is_food
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l435]
    call rt_check_eq
    # ssm12
    mov rdi, 12
    call smelt_smoker_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l436]
    call rt_check_eq
    # spr12
    mov rdi, 12
    call smelt_preferred_station
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l437]
    call rt_check_eq
    # sio13
    mov rdi, 13
    call smelt_is_ore
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l438]
    call rt_check_eq
    # sbo13
    mov rdi, 13
    call smelt_blast_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l439]
    call rt_check_eq
    # sfd13
    mov rdi, 13
    call smelt_is_food
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l440]
    call rt_check_eq
    # ssm13
    mov rdi, 13
    call smelt_smoker_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l441]
    call rt_check_eq
    # spr13
    mov rdi, 13
    call smelt_preferred_station
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l442]
    call rt_check_eq
    # sio14
    mov rdi, 14
    call smelt_is_ore
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l443]
    call rt_check_eq
    # sbo14
    mov rdi, 14
    call smelt_blast_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l444]
    call rt_check_eq
    # sfd14
    mov rdi, 14
    call smelt_is_food
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l445]
    call rt_check_eq
    # ssm14
    mov rdi, 14
    call smelt_smoker_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l446]
    call rt_check_eq
    # spr14
    mov rdi, 14
    call smelt_preferred_station
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l447]
    call rt_check_eq
    # sio15
    mov rdi, 15
    call smelt_is_ore
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l448]
    call rt_check_eq
    # sbo15
    mov rdi, 15
    call smelt_blast_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l449]
    call rt_check_eq
    # sfd15
    mov rdi, 15
    call smelt_is_food
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l450]
    call rt_check_eq
    # ssm15
    mov rdi, 15
    call smelt_smoker_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l451]
    call rt_check_eq
    # spr15
    mov rdi, 15
    call smelt_preferred_station
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l452]
    call rt_check_eq
    # sio16
    mov rdi, 16
    call smelt_is_ore
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l453]
    call rt_check_eq
    # sbo16
    mov rdi, 16
    call smelt_blast_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l454]
    call rt_check_eq
    # sfd16
    mov rdi, 16
    call smelt_is_food
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l455]
    call rt_check_eq
    # ssm16
    mov rdi, 16
    call smelt_smoker_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l456]
    call rt_check_eq
    # spr16
    mov rdi, 16
    call smelt_preferred_station
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l457]
    call rt_check_eq
    # sio17
    mov rdi, 17
    call smelt_is_ore
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l458]
    call rt_check_eq
    # sbo17
    mov rdi, 17
    call smelt_blast_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l459]
    call rt_check_eq
    # sfd17
    mov rdi, 17
    call smelt_is_food
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l460]
    call rt_check_eq
    # ssm17
    mov rdi, 17
    call smelt_smoker_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l461]
    call rt_check_eq
    # spr17
    mov rdi, 17
    call smelt_preferred_station
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l462]
    call rt_check_eq
    # sio18
    mov rdi, 18
    call smelt_is_ore
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l463]
    call rt_check_eq
    # sbo18
    mov rdi, 18
    call smelt_blast_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l464]
    call rt_check_eq
    # sfd18
    mov rdi, 18
    call smelt_is_food
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l465]
    call rt_check_eq
    # ssm18
    mov rdi, 18
    call smelt_smoker_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l466]
    call rt_check_eq
    # spr18
    mov rdi, 18
    call smelt_preferred_station
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l467]
    call rt_check_eq
    # sio19
    mov rdi, 19
    call smelt_is_ore
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l468]
    call rt_check_eq
    # sbo19
    mov rdi, 19
    call smelt_blast_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l469]
    call rt_check_eq
    # sfd19
    mov rdi, 19
    call smelt_is_food
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l470]
    call rt_check_eq
    # ssm19
    mov rdi, 19
    call smelt_smoker_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l471]
    call rt_check_eq
    # spr19
    mov rdi, 19
    call smelt_preferred_station
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l472]
    call rt_check_eq
    # sio20
    mov rdi, 20
    call smelt_is_ore
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l473]
    call rt_check_eq
    # sbo20
    mov rdi, 20
    call smelt_blast_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l474]
    call rt_check_eq
    # sfd20
    mov rdi, 20
    call smelt_is_food
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l475]
    call rt_check_eq
    # ssm20
    mov rdi, 20
    call smelt_smoker_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l476]
    call rt_check_eq
    # spr20
    mov rdi, 20
    call smelt_preferred_station
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l477]
    call rt_check_eq
    # sio21
    mov rdi, 21
    call smelt_is_ore
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l478]
    call rt_check_eq
    # sbo21
    mov rdi, 21
    call smelt_blast_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l479]
    call rt_check_eq
    # sfd21
    mov rdi, 21
    call smelt_is_food
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l480]
    call rt_check_eq
    # ssm21
    mov rdi, 21
    call smelt_smoker_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l481]
    call rt_check_eq
    # spr21
    mov rdi, 21
    call smelt_preferred_station
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l482]
    call rt_check_eq
    # sio22
    mov rdi, 22
    call smelt_is_ore
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l483]
    call rt_check_eq
    # sbo22
    mov rdi, 22
    call smelt_blast_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l484]
    call rt_check_eq
    # sfd22
    mov rdi, 22
    call smelt_is_food
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l485]
    call rt_check_eq
    # ssm22
    mov rdi, 22
    call smelt_smoker_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l486]
    call rt_check_eq
    # spr22
    mov rdi, 22
    call smelt_preferred_station
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l487]
    call rt_check_eq
    # sio23
    mov rdi, 23
    call smelt_is_ore
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l488]
    call rt_check_eq
    # sbo23
    mov rdi, 23
    call smelt_blast_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l489]
    call rt_check_eq
    # sfd23
    mov rdi, 23
    call smelt_is_food
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l490]
    call rt_check_eq
    # ssm23
    mov rdi, 23
    call smelt_smoker_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l491]
    call rt_check_eq
    # spr23
    mov rdi, 23
    call smelt_preferred_station
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l492]
    call rt_check_eq
    # sio24
    mov rdi, 24
    call smelt_is_ore
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l493]
    call rt_check_eq
    # sbo24
    mov rdi, 24
    call smelt_blast_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l494]
    call rt_check_eq
    # sfd24
    mov rdi, 24
    call smelt_is_food
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l495]
    call rt_check_eq
    # ssm24
    mov rdi, 24
    call smelt_smoker_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l496]
    call rt_check_eq
    # spr24
    mov rdi, 24
    call smelt_preferred_station
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l497]
    call rt_check_eq
    # sio25
    mov rdi, 25
    call smelt_is_ore
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l498]
    call rt_check_eq
    # sbo25
    mov rdi, 25
    call smelt_blast_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l499]
    call rt_check_eq
    # sfd25
    mov rdi, 25
    call smelt_is_food
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l500]
    call rt_check_eq
    # ssm25
    mov rdi, 25
    call smelt_smoker_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l501]
    call rt_check_eq
    # spr25
    mov rdi, 25
    call smelt_preferred_station
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l502]
    call rt_check_eq
    # sio26
    mov rdi, 26
    call smelt_is_ore
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l503]
    call rt_check_eq
    # sbo26
    mov rdi, 26
    call smelt_blast_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l504]
    call rt_check_eq
    # sfd26
    mov rdi, 26
    call smelt_is_food
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l505]
    call rt_check_eq
    # ssm26
    mov rdi, 26
    call smelt_smoker_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l506]
    call rt_check_eq
    # spr26
    mov rdi, 26
    call smelt_preferred_station
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l507]
    call rt_check_eq
    # sio27
    mov rdi, 27
    call smelt_is_ore
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l508]
    call rt_check_eq
    # sbo27
    mov rdi, 27
    call smelt_blast_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l509]
    call rt_check_eq
    # sfd27
    mov rdi, 27
    call smelt_is_food
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l510]
    call rt_check_eq
    # ssm27
    mov rdi, 27
    call smelt_smoker_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l511]
    call rt_check_eq
    # spr27
    mov rdi, 27
    call smelt_preferred_station
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l512]
    call rt_check_eq
    # sio28
    mov rdi, 28
    call smelt_is_ore
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l513]
    call rt_check_eq
    # sbo28
    mov rdi, 28
    call smelt_blast_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l514]
    call rt_check_eq
    # sfd28
    mov rdi, 28
    call smelt_is_food
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l515]
    call rt_check_eq
    # ssm28
    mov rdi, 28
    call smelt_smoker_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l516]
    call rt_check_eq
    # spr28
    mov rdi, 28
    call smelt_preferred_station
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t27_l517]
    call rt_check_eq
    # ska0_0
    mov rdi, 0
    mov rsi, 0
    call smelt_kind_allowed
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l518]
    call rt_check_eq
    # ssp0_0
    mov rdi, 0
    mov rsi, 0
    call smelt_speed_pct
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l519]
    call rt_check_eq
    # skf0_0
    mov rdi, 0
    mov rsi, 0
    call smelt_kind_speed_factor
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l520]
    call rt_check_eq
    # sct0_0
    mov rdi, 0
    mov rsi, 0
    call smelt_cook_time
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l521]
    call rt_check_eq
    # srs0_0
    mov rdi, 0
    mov rsi, 0
    call smelt_recipe_station_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l522]
    call rt_check_eq
    # sto0_0
    mov rdi, 0
    mov rsi, 0
    call smelt_ticks_for_one
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l523]
    call rt_check_eq
    # ska1_0
    mov rdi, 1
    mov rsi, 0
    call smelt_kind_allowed
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l524]
    call rt_check_eq
    # ssp1_0
    mov rdi, 1
    mov rsi, 0
    call smelt_speed_pct
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t27_l525]
    call rt_check_eq
    # skf1_0
    mov rdi, 1
    mov rsi, 0
    call smelt_kind_speed_factor
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l526]
    call rt_check_eq
    # sct1_0
    mov rdi, 0
    mov rsi, 1
    call smelt_cook_time
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l527]
    call rt_check_eq
    # srs1_0
    mov rdi, 1
    mov rsi, 0
    call smelt_recipe_station_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l528]
    call rt_check_eq
    # sto1_0
    mov rdi, 0
    mov rsi, 1
    call smelt_ticks_for_one
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l529]
    call rt_check_eq
    # ska2_0
    mov rdi, 2
    mov rsi, 0
    call smelt_kind_allowed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l530]
    call rt_check_eq
    # ssp2_0
    mov rdi, 2
    mov rsi, 0
    call smelt_speed_pct
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l531]
    call rt_check_eq
    # skf2_0
    mov rdi, 2
    mov rsi, 0
    call smelt_kind_speed_factor
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l532]
    call rt_check_eq
    # sct2_0
    mov rdi, 0
    mov rsi, 2
    call smelt_cook_time
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l533]
    call rt_check_eq
    # srs2_0
    mov rdi, 2
    mov rsi, 0
    call smelt_recipe_station_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l534]
    call rt_check_eq
    # sto2_0
    mov rdi, 0
    mov rsi, 2
    call smelt_ticks_for_one
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l535]
    call rt_check_eq
    # ska3_0
    mov rdi, 3
    mov rsi, 0
    call smelt_kind_allowed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l536]
    call rt_check_eq
    # ssp3_0
    mov rdi, 3
    mov rsi, 0
    call smelt_speed_pct
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l537]
    call rt_check_eq
    # skf3_0
    mov rdi, 3
    mov rsi, 0
    call smelt_kind_speed_factor
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l538]
    call rt_check_eq
    # sct3_0
    mov rdi, 0
    mov rsi, 3
    call smelt_cook_time
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l539]
    call rt_check_eq
    # srs3_0
    mov rdi, 3
    mov rsi, 0
    call smelt_recipe_station_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l540]
    call rt_check_eq
    # sto3_0
    mov rdi, 0
    mov rsi, 3
    call smelt_ticks_for_one
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l541]
    call rt_check_eq
    # ska0_7
    mov rdi, 0
    mov rsi, 7
    call smelt_kind_allowed
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l542]
    call rt_check_eq
    # ssp0_7
    mov rdi, 0
    mov rsi, 7
    call smelt_speed_pct
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l543]
    call rt_check_eq
    # skf0_7
    mov rdi, 0
    mov rsi, 7
    call smelt_kind_speed_factor
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l544]
    call rt_check_eq
    # sct0_7
    mov rdi, 7
    mov rsi, 0
    call smelt_cook_time
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l545]
    call rt_check_eq
    # srs0_7
    mov rdi, 0
    mov rsi, 7
    call smelt_recipe_station_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l546]
    call rt_check_eq
    # sto0_7
    mov rdi, 7
    mov rsi, 0
    call smelt_ticks_for_one
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l547]
    call rt_check_eq
    # ska1_7
    mov rdi, 1
    mov rsi, 7
    call smelt_kind_allowed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l548]
    call rt_check_eq
    # ssp1_7
    mov rdi, 1
    mov rsi, 7
    call smelt_speed_pct
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l549]
    call rt_check_eq
    # skf1_7
    mov rdi, 1
    mov rsi, 7
    call smelt_kind_speed_factor
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l550]
    call rt_check_eq
    # sct1_7
    mov rdi, 7
    mov rsi, 1
    call smelt_cook_time
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l551]
    call rt_check_eq
    # srs1_7
    mov rdi, 1
    mov rsi, 7
    call smelt_recipe_station_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l552]
    call rt_check_eq
    # sto1_7
    mov rdi, 7
    mov rsi, 1
    call smelt_ticks_for_one
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l553]
    call rt_check_eq
    # ska2_7
    mov rdi, 2
    mov rsi, 7
    call smelt_kind_allowed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l554]
    call rt_check_eq
    # ssp2_7
    mov rdi, 2
    mov rsi, 7
    call smelt_speed_pct
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l555]
    call rt_check_eq
    # skf2_7
    mov rdi, 2
    mov rsi, 7
    call smelt_kind_speed_factor
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l556]
    call rt_check_eq
    # sct2_7
    mov rdi, 7
    mov rsi, 2
    call smelt_cook_time
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l557]
    call rt_check_eq
    # srs2_7
    mov rdi, 2
    mov rsi, 7
    call smelt_recipe_station_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l558]
    call rt_check_eq
    # sto2_7
    mov rdi, 7
    mov rsi, 2
    call smelt_ticks_for_one
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l559]
    call rt_check_eq
    # ska3_7
    mov rdi, 3
    mov rsi, 7
    call smelt_kind_allowed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l560]
    call rt_check_eq
    # ssp3_7
    mov rdi, 3
    mov rsi, 7
    call smelt_speed_pct
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l561]
    call rt_check_eq
    # skf3_7
    mov rdi, 3
    mov rsi, 7
    call smelt_kind_speed_factor
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l562]
    call rt_check_eq
    # sct3_7
    mov rdi, 7
    mov rsi, 3
    call smelt_cook_time
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l563]
    call rt_check_eq
    # srs3_7
    mov rdi, 3
    mov rsi, 7
    call smelt_recipe_station_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l564]
    call rt_check_eq
    # sto3_7
    mov rdi, 7
    mov rsi, 3
    call smelt_ticks_for_one
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l565]
    call rt_check_eq
    # ska0_13
    mov rdi, 0
    mov rsi, 13
    call smelt_kind_allowed
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l566]
    call rt_check_eq
    # ssp0_13
    mov rdi, 0
    mov rsi, 13
    call smelt_speed_pct
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l567]
    call rt_check_eq
    # skf0_13
    mov rdi, 0
    mov rsi, 13
    call smelt_kind_speed_factor
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l568]
    call rt_check_eq
    # sct0_13
    mov rdi, 13
    mov rsi, 0
    call smelt_cook_time
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l569]
    call rt_check_eq
    # srs0_13
    mov rdi, 0
    mov rsi, 13
    call smelt_recipe_station_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l570]
    call rt_check_eq
    # sto0_13
    mov rdi, 13
    mov rsi, 0
    call smelt_ticks_for_one
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l571]
    call rt_check_eq
    # ska1_13
    mov rdi, 1
    mov rsi, 13
    call smelt_kind_allowed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l572]
    call rt_check_eq
    # ssp1_13
    mov rdi, 1
    mov rsi, 13
    call smelt_speed_pct
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l573]
    call rt_check_eq
    # skf1_13
    mov rdi, 1
    mov rsi, 13
    call smelt_kind_speed_factor
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l574]
    call rt_check_eq
    # sct1_13
    mov rdi, 13
    mov rsi, 1
    call smelt_cook_time
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l575]
    call rt_check_eq
    # srs1_13
    mov rdi, 1
    mov rsi, 13
    call smelt_recipe_station_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l576]
    call rt_check_eq
    # sto1_13
    mov rdi, 13
    mov rsi, 1
    call smelt_ticks_for_one
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l577]
    call rt_check_eq
    # ska2_13
    mov rdi, 2
    mov rsi, 13
    call smelt_kind_allowed
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l578]
    call rt_check_eq
    # ssp2_13
    mov rdi, 2
    mov rsi, 13
    call smelt_speed_pct
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t27_l579]
    call rt_check_eq
    # skf2_13
    mov rdi, 2
    mov rsi, 13
    call smelt_kind_speed_factor
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l580]
    call rt_check_eq
    # sct2_13
    mov rdi, 13
    mov rsi, 2
    call smelt_cook_time
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l581]
    call rt_check_eq
    # srs2_13
    mov rdi, 2
    mov rsi, 13
    call smelt_recipe_station_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l582]
    call rt_check_eq
    # sto2_13
    mov rdi, 13
    mov rsi, 2
    call smelt_ticks_for_one
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l583]
    call rt_check_eq
    # ska3_13
    mov rdi, 3
    mov rsi, 13
    call smelt_kind_allowed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l584]
    call rt_check_eq
    # ssp3_13
    mov rdi, 3
    mov rsi, 13
    call smelt_speed_pct
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l585]
    call rt_check_eq
    # skf3_13
    mov rdi, 3
    mov rsi, 13
    call smelt_kind_speed_factor
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l586]
    call rt_check_eq
    # sct3_13
    mov rdi, 13
    mov rsi, 3
    call smelt_cook_time
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l587]
    call rt_check_eq
    # srs3_13
    mov rdi, 3
    mov rsi, 13
    call smelt_recipe_station_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l588]
    call rt_check_eq
    # sto3_13
    mov rdi, 13
    mov rsi, 3
    call smelt_ticks_for_one
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l589]
    call rt_check_eq
    # ska0_19
    mov rdi, 0
    mov rsi, 19
    call smelt_kind_allowed
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l590]
    call rt_check_eq
    # ssp0_19
    mov rdi, 0
    mov rsi, 19
    call smelt_speed_pct
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l591]
    call rt_check_eq
    # skf0_19
    mov rdi, 0
    mov rsi, 19
    call smelt_kind_speed_factor
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l592]
    call rt_check_eq
    # sct0_19
    mov rdi, 19
    mov rsi, 0
    call smelt_cook_time
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l593]
    call rt_check_eq
    # srs0_19
    mov rdi, 0
    mov rsi, 19
    call smelt_recipe_station_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l594]
    call rt_check_eq
    # sto0_19
    mov rdi, 19
    mov rsi, 0
    call smelt_ticks_for_one
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l595]
    call rt_check_eq
    # ska1_19
    mov rdi, 1
    mov rsi, 19
    call smelt_kind_allowed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l596]
    call rt_check_eq
    # ssp1_19
    mov rdi, 1
    mov rsi, 19
    call smelt_speed_pct
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l597]
    call rt_check_eq
    # skf1_19
    mov rdi, 1
    mov rsi, 19
    call smelt_kind_speed_factor
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l598]
    call rt_check_eq
    # sct1_19
    mov rdi, 19
    mov rsi, 1
    call smelt_cook_time
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l599]
    call rt_check_eq
    # srs1_19
    mov rdi, 1
    mov rsi, 19
    call smelt_recipe_station_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l600]
    call rt_check_eq
    # sto1_19
    mov rdi, 19
    mov rsi, 1
    call smelt_ticks_for_one
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l601]
    call rt_check_eq
    # ska2_19
    mov rdi, 2
    mov rsi, 19
    call smelt_kind_allowed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l602]
    call rt_check_eq
    # ssp2_19
    mov rdi, 2
    mov rsi, 19
    call smelt_speed_pct
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l603]
    call rt_check_eq
    # skf2_19
    mov rdi, 2
    mov rsi, 19
    call smelt_kind_speed_factor
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l604]
    call rt_check_eq
    # sct2_19
    mov rdi, 19
    mov rsi, 2
    call smelt_cook_time
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l605]
    call rt_check_eq
    # srs2_19
    mov rdi, 2
    mov rsi, 19
    call smelt_recipe_station_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l606]
    call rt_check_eq
    # sto2_19
    mov rdi, 19
    mov rsi, 2
    call smelt_ticks_for_one
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l607]
    call rt_check_eq
    # ska3_19
    mov rdi, 3
    mov rsi, 19
    call smelt_kind_allowed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l608]
    call rt_check_eq
    # ssp3_19
    mov rdi, 3
    mov rsi, 19
    call smelt_speed_pct
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l609]
    call rt_check_eq
    # skf3_19
    mov rdi, 3
    mov rsi, 19
    call smelt_kind_speed_factor
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l610]
    call rt_check_eq
    # sct3_19
    mov rdi, 19
    mov rsi, 3
    call smelt_cook_time
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l611]
    call rt_check_eq
    # srs3_19
    mov rdi, 3
    mov rsi, 19
    call smelt_recipe_station_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l612]
    call rt_check_eq
    # sto3_19
    mov rdi, 19
    mov rsi, 3
    call smelt_ticks_for_one
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l613]
    call rt_check_eq
    # ska0_28
    mov rdi, 0
    mov rsi, 28
    call smelt_kind_allowed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l614]
    call rt_check_eq
    # ssp0_28
    mov rdi, 0
    mov rsi, 28
    call smelt_speed_pct
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l615]
    call rt_check_eq
    # skf0_28
    mov rdi, 0
    mov rsi, 28
    call smelt_kind_speed_factor
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l616]
    call rt_check_eq
    # sct0_28
    mov rdi, 28
    mov rsi, 0
    call smelt_cook_time
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l617]
    call rt_check_eq
    # srs0_28
    mov rdi, 0
    mov rsi, 28
    call smelt_recipe_station_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l618]
    call rt_check_eq
    # sto0_28
    mov rdi, 28
    mov rsi, 0
    call smelt_ticks_for_one
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l619]
    call rt_check_eq
    # ska1_28
    mov rdi, 1
    mov rsi, 28
    call smelt_kind_allowed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l620]
    call rt_check_eq
    # ssp1_28
    mov rdi, 1
    mov rsi, 28
    call smelt_speed_pct
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l621]
    call rt_check_eq
    # skf1_28
    mov rdi, 1
    mov rsi, 28
    call smelt_kind_speed_factor
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l622]
    call rt_check_eq
    # sct1_28
    mov rdi, 28
    mov rsi, 1
    call smelt_cook_time
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l623]
    call rt_check_eq
    # srs1_28
    mov rdi, 1
    mov rsi, 28
    call smelt_recipe_station_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l624]
    call rt_check_eq
    # sto1_28
    mov rdi, 28
    mov rsi, 1
    call smelt_ticks_for_one
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l625]
    call rt_check_eq
    # ska2_28
    mov rdi, 2
    mov rsi, 28
    call smelt_kind_allowed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l626]
    call rt_check_eq
    # ssp2_28
    mov rdi, 2
    mov rsi, 28
    call smelt_speed_pct
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l627]
    call rt_check_eq
    # skf2_28
    mov rdi, 2
    mov rsi, 28
    call smelt_kind_speed_factor
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l628]
    call rt_check_eq
    # sct2_28
    mov rdi, 28
    mov rsi, 2
    call smelt_cook_time
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l629]
    call rt_check_eq
    # srs2_28
    mov rdi, 2
    mov rsi, 28
    call smelt_recipe_station_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l630]
    call rt_check_eq
    # sto2_28
    mov rdi, 28
    mov rsi, 2
    call smelt_ticks_for_one
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l631]
    call rt_check_eq
    # ska3_28
    mov rdi, 3
    mov rsi, 28
    call smelt_kind_allowed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l632]
    call rt_check_eq
    # ssp3_28
    mov rdi, 3
    mov rsi, 28
    call smelt_speed_pct
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l633]
    call rt_check_eq
    # skf3_28
    mov rdi, 3
    mov rsi, 28
    call smelt_kind_speed_factor
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l634]
    call rt_check_eq
    # sct3_28
    mov rdi, 28
    mov rsi, 3
    call smelt_cook_time
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l635]
    call rt_check_eq
    # srs3_28
    mov rdi, 3
    mov rsi, 28
    call smelt_recipe_station_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l636]
    call rt_check_eq
    # sto3_28
    mov rdi, 28
    mov rsi, 3
    call smelt_ticks_for_one
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l637]
    call rt_check_eq
    # soi-1
    mov rdi, -1
    call smelt_output_id
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t27_l638]
    call rt_check_eq
    # srv-1
    mov rdi, -1
    call smelt_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l639]
    call rt_check_eq
    # sxp-1
    mov rdi, -1
    call smelt_xp_tenths
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l640]
    call rt_check_eq
    # sit-1
    mov rdi, -1
    call smelt_is_tool
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l641]
    call rt_check_eq
    # soi0
    mov rdi, 0
    call smelt_output_id
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l642]
    call rt_check_eq
    # srv0
    mov rdi, 0
    call smelt_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l643]
    call rt_check_eq
    # sxp0
    mov rdi, 0
    call smelt_xp_tenths
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t27_l644]
    call rt_check_eq
    # sit0
    mov rdi, 0
    call smelt_is_tool
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l645]
    call rt_check_eq
    # soi1
    mov rdi, 1
    call smelt_output_id
    mov rdi, rax
    mov rsi, 101
    lea rdx, [rip + t27_l646]
    call rt_check_eq
    # srv1
    mov rdi, 1
    call smelt_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l647]
    call rt_check_eq
    # sxp1
    mov rdi, 1
    call smelt_xp_tenths
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l648]
    call rt_check_eq
    # sit1
    mov rdi, 1
    call smelt_is_tool
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l649]
    call rt_check_eq
    # soi2
    mov rdi, 2
    call smelt_output_id
    mov rdi, rax
    mov rsi, 102
    lea rdx, [rip + t27_l650]
    call rt_check_eq
    # srv2
    mov rdi, 2
    call smelt_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l651]
    call rt_check_eq
    # sxp2
    mov rdi, 2
    call smelt_xp_tenths
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t27_l652]
    call rt_check_eq
    # sit2
    mov rdi, 2
    call smelt_is_tool
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l653]
    call rt_check_eq
    # soi3
    mov rdi, 3
    call smelt_output_id
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l654]
    call rt_check_eq
    # srv3
    mov rdi, 3
    call smelt_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l655]
    call rt_check_eq
    # sxp3
    mov rdi, 3
    call smelt_xp_tenths
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t27_l656]
    call rt_check_eq
    # sit3
    mov rdi, 3
    call smelt_is_tool
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l657]
    call rt_check_eq
    # soi4
    mov rdi, 4
    call smelt_output_id
    mov rdi, rax
    mov rsi, 101
    lea rdx, [rip + t27_l658]
    call rt_check_eq
    # srv4
    mov rdi, 4
    call smelt_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l659]
    call rt_check_eq
    # sxp4
    mov rdi, 4
    call smelt_xp_tenths
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l660]
    call rt_check_eq
    # sit4
    mov rdi, 4
    call smelt_is_tool
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l661]
    call rt_check_eq
    # soi5
    mov rdi, 5
    call smelt_output_id
    mov rdi, rax
    mov rsi, 102
    lea rdx, [rip + t27_l662]
    call rt_check_eq
    # srv5
    mov rdi, 5
    call smelt_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l663]
    call rt_check_eq
    # sxp5
    mov rdi, 5
    call smelt_xp_tenths
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t27_l664]
    call rt_check_eq
    # sit5
    mov rdi, 5
    call smelt_is_tool
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l665]
    call rt_check_eq
    # soi6
    mov rdi, 6
    call smelt_output_id
    mov rdi, rax
    mov rsi, 117
    lea rdx, [rip + t27_l666]
    call rt_check_eq
    # srv6
    mov rdi, 6
    call smelt_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l667]
    call rt_check_eq
    # sxp6
    mov rdi, 6
    call smelt_xp_tenths
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t27_l668]
    call rt_check_eq
    # sit6
    mov rdi, 6
    call smelt_is_tool
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l669]
    call rt_check_eq
    # soi7
    mov rdi, 7
    call smelt_output_id
    mov rdi, rax
    mov rsi, 103
    lea rdx, [rip + t27_l670]
    call rt_check_eq
    # srv7
    mov rdi, 7
    call smelt_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l671]
    call rt_check_eq
    # sxp7
    mov rdi, 7
    call smelt_xp_tenths
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l672]
    call rt_check_eq
    # sit7
    mov rdi, 7
    call smelt_is_tool
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l673]
    call rt_check_eq
    # soi8
    mov rdi, 8
    call smelt_output_id
    mov rdi, rax
    mov rsi, 104
    lea rdx, [rip + t27_l674]
    call rt_check_eq
    # srv8
    mov rdi, 8
    call smelt_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l675]
    call rt_check_eq
    # sxp8
    mov rdi, 8
    call smelt_xp_tenths
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l676]
    call rt_check_eq
    # sit8
    mov rdi, 8
    call smelt_is_tool
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l677]
    call rt_check_eq
    # soi9
    mov rdi, 9
    call smelt_output_id
    mov rdi, rax
    mov rsi, 105
    lea rdx, [rip + t27_l678]
    call rt_check_eq
    # srv9
    mov rdi, 9
    call smelt_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l679]
    call rt_check_eq
    # sxp9
    mov rdi, 9
    call smelt_xp_tenths
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l680]
    call rt_check_eq
    # sit9
    mov rdi, 9
    call smelt_is_tool
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l681]
    call rt_check_eq
    # soi10
    mov rdi, 10
    call smelt_output_id
    mov rdi, rax
    mov rsi, 106
    lea rdx, [rip + t27_l682]
    call rt_check_eq
    # srv10
    mov rdi, 10
    call smelt_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l683]
    call rt_check_eq
    # sxp10
    mov rdi, 10
    call smelt_xp_tenths
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t27_l684]
    call rt_check_eq
    # sit10
    mov rdi, 10
    call smelt_is_tool
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l685]
    call rt_check_eq
    # soi11
    mov rdi, 11
    call smelt_output_id
    mov rdi, rax
    mov rsi, 107
    lea rdx, [rip + t27_l686]
    call rt_check_eq
    # srv11
    mov rdi, 11
    call smelt_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l687]
    call rt_check_eq
    # sxp11
    mov rdi, 11
    call smelt_xp_tenths
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l688]
    call rt_check_eq
    # sit11
    mov rdi, 11
    call smelt_is_tool
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l689]
    call rt_check_eq
    # soi12
    mov rdi, 12
    call smelt_output_id
    mov rdi, rax
    mov rsi, 108
    lea rdx, [rip + t27_l690]
    call rt_check_eq
    # srv12
    mov rdi, 12
    call smelt_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l691]
    call rt_check_eq
    # sxp12
    mov rdi, 12
    call smelt_xp_tenths
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l692]
    call rt_check_eq
    # sit12
    mov rdi, 12
    call smelt_is_tool
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l693]
    call rt_check_eq
    # soi13
    mov rdi, 13
    call smelt_output_id
    mov rdi, rax
    mov rsi, 109
    lea rdx, [rip + t27_l694]
    call rt_check_eq
    # srv13
    mov rdi, 13
    call smelt_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l695]
    call rt_check_eq
    # sxp13
    mov rdi, 13
    call smelt_xp_tenths
    mov rdi, rax
    mov rsi, 35
    lea rdx, [rip + t27_l696]
    call rt_check_eq
    # sit13
    mov rdi, 13
    call smelt_is_tool
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l697]
    call rt_check_eq
    # soi14
    mov rdi, 14
    call smelt_output_id
    mov rdi, rax
    mov rsi, 110
    lea rdx, [rip + t27_l698]
    call rt_check_eq
    # srv14
    mov rdi, 14
    call smelt_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l699]
    call rt_check_eq
    # sxp14
    mov rdi, 14
    call smelt_xp_tenths
    mov rdi, rax
    mov rsi, 35
    lea rdx, [rip + t27_l700]
    call rt_check_eq
    # sit14
    mov rdi, 14
    call smelt_is_tool
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l701]
    call rt_check_eq
    # soi15
    mov rdi, 15
    call smelt_output_id
    mov rdi, rax
    mov rsi, 111
    lea rdx, [rip + t27_l702]
    call rt_check_eq
    # srv15
    mov rdi, 15
    call smelt_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l703]
    call rt_check_eq
    # sxp15
    mov rdi, 15
    call smelt_xp_tenths
    mov rdi, rax
    mov rsi, 35
    lea rdx, [rip + t27_l704]
    call rt_check_eq
    # sit15
    mov rdi, 15
    call smelt_is_tool
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l705]
    call rt_check_eq
    # soi16
    mov rdi, 16
    call smelt_output_id
    mov rdi, rax
    mov rsi, 112
    lea rdx, [rip + t27_l706]
    call rt_check_eq
    # srv16
    mov rdi, 16
    call smelt_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l707]
    call rt_check_eq
    # sxp16
    mov rdi, 16
    call smelt_xp_tenths
    mov rdi, rax
    mov rsi, 35
    lea rdx, [rip + t27_l708]
    call rt_check_eq
    # sit16
    mov rdi, 16
    call smelt_is_tool
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l709]
    call rt_check_eq
    # soi17
    mov rdi, 17
    call smelt_output_id
    mov rdi, rax
    mov rsi, 113
    lea rdx, [rip + t27_l710]
    call rt_check_eq
    # srv17
    mov rdi, 17
    call smelt_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l711]
    call rt_check_eq
    # sxp17
    mov rdi, 17
    call smelt_xp_tenths
    mov rdi, rax
    mov rsi, 35
    lea rdx, [rip + t27_l712]
    call rt_check_eq
    # sit17
    mov rdi, 17
    call smelt_is_tool
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l713]
    call rt_check_eq
    # soi18
    mov rdi, 18
    call smelt_output_id
    mov rdi, rax
    mov rsi, 114
    lea rdx, [rip + t27_l714]
    call rt_check_eq
    # srv18
    mov rdi, 18
    call smelt_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l715]
    call rt_check_eq
    # sxp18
    mov rdi, 18
    call smelt_xp_tenths
    mov rdi, rax
    mov rsi, 35
    lea rdx, [rip + t27_l716]
    call rt_check_eq
    # sit18
    mov rdi, 18
    call smelt_is_tool
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l717]
    call rt_check_eq
    # soi19
    mov rdi, 19
    call smelt_output_id
    mov rdi, rax
    mov rsi, 115
    lea rdx, [rip + t27_l718]
    call rt_check_eq
    # srv19
    mov rdi, 19
    call smelt_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l719]
    call rt_check_eq
    # sxp19
    mov rdi, 19
    call smelt_xp_tenths
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l720]
    call rt_check_eq
    # sit19
    mov rdi, 19
    call smelt_is_tool
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l721]
    call rt_check_eq
    # soi20
    mov rdi, 20
    call smelt_output_id
    mov rdi, rax
    mov rsi, 116
    lea rdx, [rip + t27_l722]
    call rt_check_eq
    # srv20
    mov rdi, 20
    call smelt_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l723]
    call rt_check_eq
    # sxp20
    mov rdi, 20
    call smelt_xp_tenths
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l724]
    call rt_check_eq
    # sit20
    mov rdi, 20
    call smelt_is_tool
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l725]
    call rt_check_eq
    # soi21
    mov rdi, 21
    call smelt_output_id
    mov rdi, rax
    mov rsi, 118
    lea rdx, [rip + t27_l726]
    call rt_check_eq
    # srv21
    mov rdi, 21
    call smelt_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l727]
    call rt_check_eq
    # sxp21
    mov rdi, 21
    call smelt_xp_tenths
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l728]
    call rt_check_eq
    # sit21
    mov rdi, 21
    call smelt_is_tool
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l729]
    call rt_check_eq
    # soi22
    mov rdi, 22
    call smelt_output_id
    mov rdi, rax
    mov rsi, 119
    lea rdx, [rip + t27_l730]
    call rt_check_eq
    # srv22
    mov rdi, 22
    call smelt_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l731]
    call rt_check_eq
    # sxp22
    mov rdi, 22
    call smelt_xp_tenths
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l732]
    call rt_check_eq
    # sit22
    mov rdi, 22
    call smelt_is_tool
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l733]
    call rt_check_eq
    # soi23
    mov rdi, 23
    call smelt_output_id
    mov rdi, rax
    mov rsi, 120
    lea rdx, [rip + t27_l734]
    call rt_check_eq
    # srv23
    mov rdi, 23
    call smelt_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l735]
    call rt_check_eq
    # sxp23
    mov rdi, 23
    call smelt_xp_tenths
    mov rdi, rax
    mov rsi, 35
    lea rdx, [rip + t27_l736]
    call rt_check_eq
    # sit23
    mov rdi, 23
    call smelt_is_tool
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l737]
    call rt_check_eq
    # soi24
    mov rdi, 24
    call smelt_output_id
    mov rdi, rax
    mov rsi, 121
    lea rdx, [rip + t27_l738]
    call rt_check_eq
    # srv24
    mov rdi, 24
    call smelt_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l739]
    call rt_check_eq
    # sxp24
    mov rdi, 24
    call smelt_xp_tenths
    mov rdi, rax
    mov rsi, 35
    lea rdx, [rip + t27_l740]
    call rt_check_eq
    # sit24
    mov rdi, 24
    call smelt_is_tool
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l741]
    call rt_check_eq
    # soi25
    mov rdi, 25
    call smelt_output_id
    mov rdi, rax
    mov rsi, 122
    lea rdx, [rip + t27_l742]
    call rt_check_eq
    # srv25
    mov rdi, 25
    call smelt_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l743]
    call rt_check_eq
    # sxp25
    mov rdi, 25
    call smelt_xp_tenths
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l744]
    call rt_check_eq
    # sit25
    mov rdi, 25
    call smelt_is_tool
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l745]
    call rt_check_eq
    # soi26
    mov rdi, 26
    call smelt_output_id
    mov rdi, rax
    mov rsi, 122
    lea rdx, [rip + t27_l746]
    call rt_check_eq
    # srv26
    mov rdi, 26
    call smelt_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l747]
    call rt_check_eq
    # sxp26
    mov rdi, 26
    call smelt_xp_tenths
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l748]
    call rt_check_eq
    # sit26
    mov rdi, 26
    call smelt_is_tool
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l749]
    call rt_check_eq
    # soi27
    mov rdi, 27
    call smelt_output_id
    mov rdi, rax
    mov rsi, 123
    lea rdx, [rip + t27_l750]
    call rt_check_eq
    # srv27
    mov rdi, 27
    call smelt_recipe_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l751]
    call rt_check_eq
    # sxp27
    mov rdi, 27
    call smelt_xp_tenths
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l752]
    call rt_check_eq
    # sit27
    mov rdi, 27
    call smelt_is_tool
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l753]
    call rt_check_eq
    # soi28
    mov rdi, 28
    call smelt_output_id
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t27_l754]
    call rt_check_eq
    # srv28
    mov rdi, 28
    call smelt_recipe_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l755]
    call rt_check_eq
    # sxp28
    mov rdi, 28
    call smelt_xp_tenths
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l756]
    call rt_check_eq
    # sit28
    mov rdi, 28
    call smelt_is_tool
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l757]
    call rt_check_eq
    # soc0_5
    mov rdi, 0
    mov rsi, 5
    call smelt_output_count
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t27_l758]
    call rt_check_eq
    # soc0_0
    mov rdi, 0
    mov rsi, 0
    call smelt_output_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l759]
    call rt_check_eq
    # soc28_5
    mov rdi, 28
    mov rsi, 5
    call smelt_output_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l760]
    call rt_check_eq
    # soc-1_5
    mov rdi, -1
    mov rsi, 5
    call smelt_output_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l761]
    call rt_check_eq
    # soc13_3
    mov rdi, 13
    mov rsi, 3
    call smelt_output_count
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t27_l762]
    call rt_check_eq
    # sxf0_3
    mov rdi, 0
    mov rsi, 3
    call smelt_xp_for_count
    mov rdi, rax
    mov rsi, 21
    lea rdx, [rip + t27_l763]
    call rt_check_eq
    # sxf13_2
    mov rdi, 13
    mov rsi, 2
    call smelt_xp_for_count
    mov rdi, rax
    mov rsi, 70
    lea rdx, [rip + t27_l764]
    call rt_check_eq
    # sxf0_0
    mov rdi, 0
    mov rsi, 0
    call smelt_xp_for_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l765]
    call rt_check_eq
    # sxf28_3
    mov rdi, 28
    mov rsi, 3
    call smelt_xp_for_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l766]
    call rt_check_eq
    # sxf28_0
    mov rdi, 28
    mov rsi, 0
    call smelt_xp_for_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l767]
    call rt_check_eq
    # sxo-1
    mov rdi, -1
    call smelt_xp_orbs
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l768]
    call rt_check_eq
    # sxo0
    mov rdi, 0
    call smelt_xp_orbs
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l769]
    call rt_check_eq
    # sxo1
    mov rdi, 1
    call smelt_xp_orbs
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l770]
    call rt_check_eq
    # sxo9
    mov rdi, 9
    call smelt_xp_orbs
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l771]
    call rt_check_eq
    # sxo10
    mov rdi, 10
    call smelt_xp_orbs
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l772]
    call rt_check_eq
    # sxo11
    mov rdi, 11
    call smelt_xp_orbs
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l773]
    call rt_check_eq
    # sxo21
    mov rdi, 21
    call smelt_xp_orbs
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t27_l774]
    call rt_check_eq
    # sxo100
    mov rdi, 100
    call smelt_xp_orbs
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l775]
    call rt_check_eq
    # scs1_0_64_1
    mov rdi, 1
    mov rsi, 0
    mov rdx, 64
    mov rcx, 1
    call smelt_can_start
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l776]
    call rt_check_eq
    # scs0_0_64_1
    mov rdi, 0
    mov rsi, 0
    mov rdx, 64
    mov rcx, 1
    call smelt_can_start
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l777]
    call rt_check_eq
    # scs1_64_64_1
    mov rdi, 1
    mov rsi, 64
    mov rdx, 64
    mov rcx, 1
    call smelt_can_start
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l778]
    call rt_check_eq
    # scs1_0_64_0
    mov rdi, 1
    mov rsi, 0
    mov rdx, 64
    mov rcx, 0
    call smelt_can_start
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l779]
    call rt_check_eq
    # scs1_63_64_100
    mov rdi, 1
    mov rsi, 63
    mov rdx, 64
    mov rcx, 100
    call smelt_can_start
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l780]
    call rt_check_eq
    # sfc1600_200
    mov rdi, 1600
    mov rsi, 200
    call smelt_fuel_crafts
    mov rdi, rax
    mov rsi, 8
    lea rdx, [rip + t27_l781]
    call rt_check_eq
    # sfl1600_200
    mov rdi, 1600
    mov rsi, 200
    call smelt_fuel_leftover
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l782]
    call rt_check_eq
    # sfc300_200
    mov rdi, 300
    mov rsi, 200
    call smelt_fuel_crafts
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l783]
    call rt_check_eq
    # sfl300_200
    mov rdi, 300
    mov rsi, 200
    call smelt_fuel_leftover
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l784]
    call rt_check_eq
    # sfc100_200
    mov rdi, 100
    mov rsi, 200
    call smelt_fuel_crafts
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l785]
    call rt_check_eq
    # sfl100_200
    mov rdi, 100
    mov rsi, 200
    call smelt_fuel_leftover
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l786]
    call rt_check_eq
    # sfc0_200
    mov rdi, 0
    mov rsi, 200
    call smelt_fuel_crafts
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l787]
    call rt_check_eq
    # sfl0_200
    mov rdi, 0
    mov rsi, 200
    call smelt_fuel_leftover
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l788]
    call rt_check_eq
    # sfc1600_0
    mov rdi, 1600
    mov rsi, 0
    call smelt_fuel_crafts
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l789]
    call rt_check_eq
    # sfl1600_0
    mov rdi, 1600
    mov rsi, 0
    call smelt_fuel_leftover
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l790]
    call rt_check_eq
    # sfc67_200
    mov rdi, 67
    mov rsi, 200
    call smelt_fuel_crafts
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l791]
    call rt_check_eq
    # sfl67_200
    mov rdi, 67
    mov rsi, 200
    call smelt_fuel_leftover
    mov rdi, rax
    mov rsi, 67
    lea rdx, [rip + t27_l792]
    call rt_check_eq
    # sfn800_200
    mov rdi, 800
    mov rsi, 200
    call smelt_fuel_needed
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t27_l793]
    call rt_check_eq
    # sfn801_200
    mov rdi, 801
    mov rsi, 200
    call smelt_fuel_needed
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t27_l794]
    call rt_check_eq
    # sfn0_200
    mov rdi, 0
    mov rsi, 200
    call smelt_fuel_needed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l795]
    call rt_check_eq
    # sfn100_0
    mov rdi, 100
    mov rsi, 0
    call smelt_fuel_needed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l796]
    call rt_check_eq
    # sfn67_67
    mov rdi, 67
    mov rsi, 67
    call smelt_fuel_needed
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l797]
    call rt_check_eq
    # sfn1601_1600
    mov rdi, 1601
    mov rsi, 1600
    call smelt_fuel_needed
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l798]
    call rt_check_eq
    # sfb200_8_1600
    mov rdi, 200
    mov rsi, 8
    mov rdx, 1600
    call smelt_fuel_blocks
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l799]
    call rt_check_eq
    # sfb200_9_1600
    mov rdi, 200
    mov rsi, 9
    mov rdx, 1600
    call smelt_fuel_blocks
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l800]
    call rt_check_eq
    # sfb100_10_1600
    mov rdi, 100
    mov rsi, 10
    mov rdx, 1600
    call smelt_fuel_blocks
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l801]
    call rt_check_eq
    # sfb0_1_100
    mov rdi, 0
    mov rsi, 1
    mov rdx, 100
    call smelt_fuel_blocks
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l802]
    call rt_check_eq
    # sfb200_0_100
    mov rdi, 200
    mov rsi, 0
    mov rdx, 100
    call smelt_fuel_blocks
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l803]
    call rt_check_eq
    # sfb200_1_0
    mov rdi, 200
    mov rsi, 1
    mov rdx, 0
    call smelt_fuel_blocks
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l804]
    call rt_check_eq
    # sfe1600_200
    mov rdi, 1600
    mov rsi, 200
    call smelt_fuel_efficiency
    mov rdi, rax
    mov rsi, 800
    lea rdx, [rip + t27_l805]
    call rt_check_eq
    # sfe67_200
    mov rdi, 67
    mov rsi, 200
    call smelt_fuel_efficiency
    mov rdi, rax
    mov rsi, 33
    lea rdx, [rip + t27_l806]
    call rt_check_eq
    # sfe100_100
    mov rdi, 100
    mov rsi, 100
    call smelt_fuel_efficiency
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l807]
    call rt_check_eq
    # sfe0_200
    mov rdi, 0
    mov rsi, 200
    call smelt_fuel_efficiency
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l808]
    call rt_check_eq
    # sfe1600_0
    mov rdi, 1600
    mov rsi, 0
    call smelt_fuel_efficiency
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l809]
    call rt_check_eq
    # sfe300_200
    mov rdi, 300
    mov rsi, 200
    call smelt_fuel_efficiency
    mov rdi, rax
    mov rsi, 150
    lea rdx, [rip + t27_l810]
    call rt_check_eq
    # stn0_3_0
    mov rdi, 0
    mov rsi, 3
    mov rdx, 0
    call smelt_ticks_needed
    mov rdi, rax
    mov rsi, 600
    lea rdx, [rip + t27_l811]
    call rt_check_eq
    # stn0_3_1
    mov rdi, 0
    mov rsi, 3
    mov rdx, 1
    call smelt_ticks_needed
    mov rdi, rax
    mov rsi, 300
    lea rdx, [rip + t27_l812]
    call rt_check_eq
    # stn13_2_2
    mov rdi, 13
    mov rsi, 2
    mov rdx, 2
    call smelt_ticks_needed
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l813]
    call rt_check_eq
    # stn13_2_1
    mov rdi, 13
    mov rsi, 2
    mov rdx, 1
    call smelt_ticks_needed
    mov rdi, rax
    mov rsi, 400
    lea rdx, [rip + t27_l814]
    call rt_check_eq
    # stn28_3_0
    mov rdi, 28
    mov rsi, 3
    mov rdx, 0
    call smelt_ticks_needed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l815]
    call rt_check_eq
    # stn0_0_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    call smelt_ticks_needed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l816]
    call rt_check_eq
    # stn0_-1_0
    mov rdi, 0
    mov rsi, -1
    mov rdx, 0
    call smelt_ticks_needed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l817]
    call rt_check_eq
    # stn13_4_2
    mov rdi, 13
    mov rsi, 4
    mov rdx, 2
    call smelt_ticks_needed
    mov rdi, rax
    mov rsi, 400
    lea rdx, [rip + t27_l818]
    call rt_check_eq
    # srt50_0_0
    mov rdi, 50
    mov rsi, 0
    mov rdx, 0
    call smelt_remaining_ticks
    mov rdi, rax
    mov rsi, 150
    lea rdx, [rip + t27_l819]
    call rt_check_eq
    # srt0_0_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    call smelt_remaining_ticks
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l820]
    call rt_check_eq
    # srt200_0_0
    mov rdi, 200
    mov rsi, 0
    mov rdx, 0
    call smelt_remaining_ticks
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l821]
    call rt_check_eq
    # srt250_0_0
    mov rdi, 250
    mov rsi, 0
    mov rdx, 0
    call smelt_remaining_ticks
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l822]
    call rt_check_eq
    # srt-5_0_0
    mov rdi, -5
    mov rsi, 0
    mov rdx, 0
    call smelt_remaining_ticks
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l823]
    call rt_check_eq
    # srt0_28_0
    mov rdi, 0
    mov rsi, 28
    mov rdx, 0
    call smelt_remaining_ticks
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l824]
    call rt_check_eq
    # srt50_0_1
    mov rdi, 50
    mov rsi, 0
    mov rdx, 1
    call smelt_remaining_ticks
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t27_l825]
    call rt_check_eq
    # slp50_200
    mov rdi, 50
    mov rsi, 200
    call smelt_lit_percent
    mov rdi, rax
    mov rsi, 25
    lea rdx, [rip + t27_l826]
    call rt_check_eq
    # slp0_200
    mov rdi, 0
    mov rsi, 200
    call smelt_lit_percent
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l827]
    call rt_check_eq
    # slp200_200
    mov rdi, 200
    mov rsi, 200
    call smelt_lit_percent
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l828]
    call rt_check_eq
    # slp250_200
    mov rdi, 250
    mov rsi, 200
    call smelt_lit_percent
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l829]
    call rt_check_eq
    # slp-1_200
    mov rdi, -1
    mov rsi, 200
    call smelt_lit_percent
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l830]
    call rt_check_eq
    # slp50_0
    mov rdi, 50
    mov rsi, 0
    call smelt_lit_percent
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l831]
    call rt_check_eq
    # scp100_200
    mov rdi, 100
    mov rsi, 200
    call smelt_cook_progress_pct
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t27_l832]
    call rt_check_eq
    # scp0_200
    mov rdi, 0
    mov rsi, 200
    call smelt_cook_progress_pct
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l833]
    call rt_check_eq
    # scp250_200
    mov rdi, 250
    mov rsi, 200
    call smelt_cook_progress_pct
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l834]
    call rt_check_eq
    # scp100_0
    mov rdi, 100
    mov rsi, 0
    call smelt_cook_progress_pct
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l835]
    call rt_check_eq
    # scp-5_200
    mov rdi, -5
    mov rsi, 200
    call smelt_cook_progress_pct
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l836]
    call rt_check_eq
    # scp1_3
    mov rdi, 1
    mov rsi, 3
    call smelt_cook_progress_pct
    mov rdi, rax
    mov rsi, 33
    lea rdx, [rip + t27_l837]
    call rt_check_eq
    # scst0_0
    mov rdi, 0
    mov rsi, 0
    call smelt_cook_step
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l838]
    call rt_check_eq
    # scst1_0
    mov rdi, 1
    mov rsi, 0
    call smelt_cook_step
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t27_l839]
    call rt_check_eq
    # scst2_13
    mov rdi, 2
    mov rsi, 13
    call smelt_cook_step
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t27_l840]
    call rt_check_eq
    # scst1_13
    mov rdi, 1
    mov rsi, 13
    call smelt_cook_step
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l841]
    call rt_check_eq
    # scst0_28
    mov rdi, 0
    mov rsi, 28
    call smelt_cook_step
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l842]
    call rt_check_eq
    # scst2_28
    mov rdi, 2
    mov rsi, 28
    call smelt_cook_step
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l843]
    call rt_check_eq
    # scst3_0
    mov rdi, 3
    mov rsi, 0
    call smelt_cook_step
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l844]
    call rt_check_eq
    # sca10_200_2
    mov rdi, 10
    mov rsi, 200
    mov rdx, 2
    call smelt_cook_after_tick
    mov rdi, rax
    mov rsi, 12
    lea rdx, [rip + t27_l845]
    call rt_check_eq
    # sca199_200_4
    mov rdi, 199
    mov rsi, 200
    mov rdx, 4
    call smelt_cook_after_tick
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l846]
    call rt_check_eq
    # sca0_200_0
    mov rdi, 0
    mov rsi, 200
    mov rdx, 0
    call smelt_cook_after_tick
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l847]
    call rt_check_eq
    # sca10_0_2
    mov rdi, 10
    mov rsi, 0
    mov rdx, 2
    call smelt_cook_after_tick
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l848]
    call rt_check_eq
    # sca-5_200_2
    mov rdi, -5
    mov rsi, 200
    mov rdx, 2
    call smelt_cook_after_tick
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l849]
    call rt_check_eq
    # sca50_100_60
    mov rdi, 50
    mov rsi, 100
    mov rdx, 60
    call smelt_cook_after_tick
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l850]
    call rt_check_eq
    # smelt_hopper_cooldown
    call smelt_hopper_cooldown
    mov rdi, rax
    mov rsi, 8
    lea rdx, [rip + t27_l851]
    call rt_check_eq
    # smelt_furnace_slots
    call smelt_furnace_slots
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t27_l852]
    call rt_check_eq
    # smelt_max_stack
    call smelt_max_stack
    mov rdi, rax
    mov rsi, 64
    lea rdx, [rip + t27_l853]
    call rt_check_eq
    # smelt_lit_total_ticks
    call smelt_lit_total_ticks
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l854]
    call rt_check_eq
    # ssl0_100
    mov rdi, 0
    mov rsi, 100
    call smelt_should_light
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l855]
    call rt_check_eq
    # ssl100_0
    mov rdi, 100
    mov rsi, 0
    call smelt_should_light
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l856]
    call rt_check_eq
    # ssl100_100
    mov rdi, 100
    mov rsi, 100
    call smelt_should_light
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l857]
    call rt_check_eq
    # ssl0_0
    mov rdi, 0
    mov rsi, 0
    call smelt_should_light
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l858]
    call rt_check_eq
    # ssl-1_5
    mov rdi, -1
    mov rsi, 5
    call smelt_should_light
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l859]
    call rt_check_eq
    # sen0_0_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    call smelt_extinguish_now
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l860]
    call rt_check_eq
    # sen0_100_0
    mov rdi, 0
    mov rsi, 100
    mov rdx, 0
    call smelt_extinguish_now
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l861]
    call rt_check_eq
    # sen0_100_1
    mov rdi, 0
    mov rsi, 100
    mov rdx, 1
    call smelt_extinguish_now
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l862]
    call rt_check_eq
    # sen100_0_0
    mov rdi, 100
    mov rsi, 0
    mov rdx, 0
    call smelt_extinguish_now
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l863]
    call rt_check_eq
    # sen0_0_1
    mov rdi, 0
    mov rsi, 0
    mov rdx, 1
    call smelt_extinguish_now
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l864]
    call rt_check_eq
    # snl100_0
    mov rdi, 100
    mov rsi, 0
    call smelt_next_lit
    mov rdi, rax
    mov rsi, 99
    lea rdx, [rip + t27_l865]
    call rt_check_eq
    # snl0_100
    mov rdi, 0
    mov rsi, 100
    call smelt_next_lit
    mov rdi, rax
    mov rsi, 99
    lea rdx, [rip + t27_l866]
    call rt_check_eq
    # snl1_100
    mov rdi, 1
    mov rsi, 100
    call smelt_next_lit
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l867]
    call rt_check_eq
    # snl0_0
    mov rdi, 0
    mov rsi, 0
    call smelt_next_lit
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l868]
    call rt_check_eq
    # snl50_0
    mov rdi, 50
    mov rsi, 0
    call smelt_next_lit
    mov rdi, rax
    mov rsi, 49
    lea rdx, [rip + t27_l869]
    call rt_check_eq
    # sla100_0
    mov rdi, 100
    mov rsi, 0
    call smelt_lit_after_consume
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l870]
    call rt_check_eq
    # sla0_100
    mov rdi, 0
    mov rsi, 100
    call smelt_lit_after_consume
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l871]
    call rt_check_eq
    # sla50_100
    mov rdi, 50
    mov rsi, 100
    call smelt_lit_after_consume
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t27_l872]
    call rt_check_eq
    # sla0_0
    mov rdi, 0
    mov rsi, 0
    call smelt_lit_after_consume
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l873]
    call rt_check_eq
    # sid0_0
    mov rdi, 0
    mov rsi, 0
    call smelt_is_idle
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l874]
    call rt_check_eq
    # sid1_0
    mov rdi, 1
    mov rsi, 0
    call smelt_is_idle
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l875]
    call rt_check_eq
    # sid0_1
    mov rdi, 0
    mov rsi, 1
    call smelt_is_idle
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l876]
    call rt_check_eq
    # sid1_1
    mov rdi, 1
    mov rsi, 1
    call smelt_is_idle
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l877]
    call rt_check_eq
    # sos10_5_64
    mov rdi, 10
    mov rsi, 5
    mov rdx, 64
    call smelt_output_stack
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t27_l878]
    call rt_check_eq
    # sos60_10_64
    mov rdi, 60
    mov rsi, 10
    mov rdx, 64
    call smelt_output_stack
    mov rdi, rax
    mov rsi, 64
    lea rdx, [rip + t27_l879]
    call rt_check_eq
    # sos64_0_64
    mov rdi, 64
    mov rsi, 0
    mov rdx, 64
    call smelt_output_stack
    mov rdi, rax
    mov rsi, 64
    lea rdx, [rip + t27_l880]
    call rt_check_eq
    # sos-5_3_64
    mov rdi, -5
    mov rsi, 3
    mov rdx, 64
    call smelt_output_stack
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l881]
    call rt_check_eq
    # sos10_5_0
    mov rdi, 10
    mov rsi, 5
    mov rdx, 0
    call smelt_output_stack
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l882]
    call rt_check_eq
    # sos10_-20_64
    mov rdi, 10
    mov rsi, -20
    mov rdx, 64
    call smelt_output_stack
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l883]
    call rt_check_eq
    # sic10_3
    mov rdi, 10
    mov rsi, 3
    call smelt_input_consume
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t27_l884]
    call rt_check_eq
    # sic3_3
    mov rdi, 3
    mov rsi, 3
    call smelt_input_consume
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l885]
    call rt_check_eq
    # sic2_5
    mov rdi, 2
    mov rsi, 5
    call smelt_input_consume
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l886]
    call rt_check_eq
    # sic10_0
    mov rdi, 10
    mov rsi, 0
    call smelt_input_consume
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l887]
    call rt_check_eq
    # sic10_-1
    mov rdi, 10
    mov rsi, -1
    call smelt_input_consume
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l888]
    call rt_check_eq
    # sic0_3
    mov rdi, 0
    mov rsi, 3
    call smelt_input_consume
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l889]
    call rt_check_eq
    # sbp10_0_64
    mov rdi, 10
    mov rsi, 0
    mov rdx, 64
    call smelt_batch_plan
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l890]
    call rt_check_eq
    # sbp70_60_64
    mov rdi, 70
    mov rsi, 60
    mov rdx, 64
    call smelt_batch_plan
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t27_l891]
    call rt_check_eq
    # sbp10_64_64
    mov rdi, 10
    mov rsi, 64
    mov rdx, 64
    call smelt_batch_plan
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l892]
    call rt_check_eq
    # sbp0_0_64
    mov rdi, 0
    mov rsi, 0
    mov rdx, 64
    call smelt_batch_plan
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l893]
    call rt_check_eq
    # sbp10_0_0
    mov rdi, 10
    mov rsi, 0
    mov rdx, 0
    call smelt_batch_plan
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l894]
    call rt_check_eq
    # sbp-5_0_64
    mov rdi, -5
    mov rsi, 0
    mov rdx, 64
    call smelt_batch_plan
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l895]
    call rt_check_eq
    # sfq8_0_0_4
    mov rdi, 8
    mov rsi, 0
    mov rdx, 0
    mov rcx, 4
    call smelt_fuels_for_batch
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l896]
    call rt_check_eq
    # sfq9_0_0_4
    mov rdi, 9
    mov rsi, 0
    mov rdx, 0
    mov rcx, 4
    call smelt_fuels_for_batch
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l897]
    call rt_check_eq
    # sfq3_0_1_4
    mov rdi, 3
    mov rsi, 0
    mov rdx, 1
    mov rcx, 4
    call smelt_fuels_for_batch
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l898]
    call rt_check_eq
    # sfq100_0_0_10
    mov rdi, 100
    mov rsi, 0
    mov rdx, 0
    mov rcx, 10
    call smelt_fuels_for_batch
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l899]
    call rt_check_eq
    # sfq0_0_0_4
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    mov rcx, 4
    call smelt_fuels_for_batch
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l900]
    call rt_check_eq
    # sfq8_0_0_99
    mov rdi, 8
    mov rsi, 0
    mov rdx, 0
    mov rcx, 99
    call smelt_fuels_for_batch
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l901]
    call rt_check_eq
    # sfq1_13_2_4
    mov rdi, 1
    mov rsi, 13
    mov rdx, 2
    mov rcx, 4
    call smelt_fuels_for_batch
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l902]
    call rt_check_eq
    # sxb3_0
    mov rdi, 3
    mov rsi, 0
    call smelt_xp_for_batch
    mov rdi, rax
    mov rsi, 21
    lea rdx, [rip + t27_l903]
    call rt_check_eq
    # sxb2_13
    mov rdi, 2
    mov rsi, 13
    call smelt_xp_for_batch
    mov rdi, rax
    mov rsi, 70
    lea rdx, [rip + t27_l904]
    call rt_check_eq
    # sxb0_0
    mov rdi, 0
    mov rsi, 0
    call smelt_xp_for_batch
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l905]
    call rt_check_eq
    # sxb28_3
    mov rdi, 28
    mov rsi, 3
    call smelt_xp_for_batch
    mov rdi, rax
    mov rsi, 196
    lea rdx, [rip + t27_l906]
    call rt_check_eq
    # sxb-1_0
    mov rdi, -1
    mov rsi, 0
    call smelt_xp_for_batch
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l907]
    call rt_check_eq
    # sf14_0_0
    mov rdi, 4
    mov rsi, 0
    mov rdx, 0
    call smelt_fuel_ticks_for_one
    mov rdi, rax
    mov rsi, 8
    lea rdx, [rip + t27_l908]
    call rt_check_eq
    # sf10_0_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    call smelt_fuel_ticks_for_one
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l909]
    call rt_check_eq
    # sf10_0_1
    mov rdi, 0
    mov rsi, 0
    mov rdx, 1
    call smelt_fuel_ticks_for_one
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l910]
    call rt_check_eq
    # sf10_0_2
    mov rdi, 0
    mov rsi, 0
    mov rdx, 2
    call smelt_fuel_ticks_for_one
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l911]
    call rt_check_eq
    # sf113_2_0
    mov rdi, 13
    mov rsi, 2
    mov rdx, 0
    call smelt_fuel_ticks_for_one
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l912]
    call rt_check_eq
    # sf128_0_0
    mov rdi, 28
    mov rsi, 0
    mov rdx, 0
    call smelt_fuel_ticks_for_one
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l913]
    call rt_check_eq
    # sf199_0_0
    mov rdi, 99
    mov rsi, 0
    mov rdx, 0
    call smelt_fuel_ticks_for_one
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l914]
    call rt_check_eq
    # wvs-1
    mov rdi, -1
    call wthr_valid_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l915]
    call rt_check_eq
    # wvs0
    mov rdi, 0
    call wthr_valid_state
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l916]
    call rt_check_eq
    # wvs1
    mov rdi, 1
    call wthr_valid_state
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l917]
    call rt_check_eq
    # wvs2
    mov rdi, 2
    call wthr_valid_state
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l918]
    call rt_check_eq
    # wvs3
    mov rdi, 3
    call wthr_valid_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l919]
    call rt_check_eq
    # wcl0_30_20
    mov rdi, 0
    mov rsi, 30
    mov rdx, 20
    call wthr_classify
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l920]
    call rt_check_eq
    # wcl29_30_20
    mov rdi, 29
    mov rsi, 30
    mov rdx, 20
    call wthr_classify
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l921]
    call rt_check_eq
    # wcl30_30_20
    mov rdi, 30
    mov rsi, 30
    mov rdx, 20
    call wthr_classify
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l922]
    call rt_check_eq
    # wcl49_30_20
    mov rdi, 49
    mov rsi, 30
    mov rdx, 20
    call wthr_classify
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l923]
    call rt_check_eq
    # wcl50_30_20
    mov rdi, 50
    mov rsi, 30
    mov rdx, 20
    call wthr_classify
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l924]
    call rt_check_eq
    # wcl99_30_20
    mov rdi, 99
    mov rsi, 30
    mov rdx, 20
    call wthr_classify
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l925]
    call rt_check_eq
    # wcl-5_30_20
    mov rdi, -5
    mov rsi, 30
    mov rdx, 20
    call wthr_classify
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l926]
    call rt_check_eq
    # wcl99_120_20
    mov rdi, 99
    mov rsi, 120
    mov rdx, 20
    call wthr_classify
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l927]
    call rt_check_eq
    # wcl50_30_150
    mov rdi, 50
    mov rsi, 30
    mov rdx, 150
    call wthr_classify
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l928]
    call rt_check_eq
    # wcl100_30_150
    mov rdi, 100
    mov rsi, 30
    mov rdx, 150
    call wthr_classify
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l929]
    call rt_check_eq
    # wcl30_30_20
    mov rdi, 30
    mov rsi, 30
    mov rdx, 20
    call wthr_classify
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l930]
    call rt_check_eq
    # wcl0_0_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    call wthr_classify
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l931]
    call rt_check_eq
    # wns-1_-1
    mov rdi, -1
    mov rsi, -1
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l932]
    call rt_check_eq
    # wns-1_0
    mov rdi, -1
    mov rsi, 0
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l933]
    call rt_check_eq
    # wns-1_19
    mov rdi, -1
    mov rsi, 19
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l934]
    call rt_check_eq
    # wns-1_20
    mov rdi, -1
    mov rsi, 20
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l935]
    call rt_check_eq
    # wns-1_29
    mov rdi, -1
    mov rsi, 29
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l936]
    call rt_check_eq
    # wns-1_30
    mov rdi, -1
    mov rsi, 30
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l937]
    call rt_check_eq
    # wns-1_39
    mov rdi, -1
    mov rsi, 39
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l938]
    call rt_check_eq
    # wns-1_40
    mov rdi, -1
    mov rsi, 40
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l939]
    call rt_check_eq
    # wns-1_49
    mov rdi, -1
    mov rsi, 49
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l940]
    call rt_check_eq
    # wns-1_50
    mov rdi, -1
    mov rsi, 50
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l941]
    call rt_check_eq
    # wns-1_99
    mov rdi, -1
    mov rsi, 99
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l942]
    call rt_check_eq
    # wns-1_150
    mov rdi, -1
    mov rsi, 150
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l943]
    call rt_check_eq
    # wns0_-1
    mov rdi, 0
    mov rsi, -1
    call wthr_next_state
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l944]
    call rt_check_eq
    # wns0_0
    mov rdi, 0
    mov rsi, 0
    call wthr_next_state
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l945]
    call rt_check_eq
    # wns0_19
    mov rdi, 0
    mov rsi, 19
    call wthr_next_state
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l946]
    call rt_check_eq
    # wns0_20
    mov rdi, 0
    mov rsi, 20
    call wthr_next_state
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l947]
    call rt_check_eq
    # wns0_29
    mov rdi, 0
    mov rsi, 29
    call wthr_next_state
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l948]
    call rt_check_eq
    # wns0_30
    mov rdi, 0
    mov rsi, 30
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l949]
    call rt_check_eq
    # wns0_39
    mov rdi, 0
    mov rsi, 39
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l950]
    call rt_check_eq
    # wns0_40
    mov rdi, 0
    mov rsi, 40
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l951]
    call rt_check_eq
    # wns0_49
    mov rdi, 0
    mov rsi, 49
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l952]
    call rt_check_eq
    # wns0_50
    mov rdi, 0
    mov rsi, 50
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l953]
    call rt_check_eq
    # wns0_99
    mov rdi, 0
    mov rsi, 99
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l954]
    call rt_check_eq
    # wns0_150
    mov rdi, 0
    mov rsi, 150
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l955]
    call rt_check_eq
    # wns1_-1
    mov rdi, 1
    mov rsi, -1
    call wthr_next_state
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l956]
    call rt_check_eq
    # wns1_0
    mov rdi, 1
    mov rsi, 0
    call wthr_next_state
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l957]
    call rt_check_eq
    # wns1_19
    mov rdi, 1
    mov rsi, 19
    call wthr_next_state
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l958]
    call rt_check_eq
    # wns1_20
    mov rdi, 1
    mov rsi, 20
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l959]
    call rt_check_eq
    # wns1_29
    mov rdi, 1
    mov rsi, 29
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l960]
    call rt_check_eq
    # wns1_30
    mov rdi, 1
    mov rsi, 30
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l961]
    call rt_check_eq
    # wns1_39
    mov rdi, 1
    mov rsi, 39
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l962]
    call rt_check_eq
    # wns1_40
    mov rdi, 1
    mov rsi, 40
    call wthr_next_state
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l963]
    call rt_check_eq
    # wns1_49
    mov rdi, 1
    mov rsi, 49
    call wthr_next_state
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l964]
    call rt_check_eq
    # wns1_50
    mov rdi, 1
    mov rsi, 50
    call wthr_next_state
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l965]
    call rt_check_eq
    # wns1_99
    mov rdi, 1
    mov rsi, 99
    call wthr_next_state
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l966]
    call rt_check_eq
    # wns1_150
    mov rdi, 1
    mov rsi, 150
    call wthr_next_state
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l967]
    call rt_check_eq
    # wns2_-1
    mov rdi, 2
    mov rsi, -1
    call wthr_next_state
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l968]
    call rt_check_eq
    # wns2_0
    mov rdi, 2
    mov rsi, 0
    call wthr_next_state
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l969]
    call rt_check_eq
    # wns2_19
    mov rdi, 2
    mov rsi, 19
    call wthr_next_state
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l970]
    call rt_check_eq
    # wns2_20
    mov rdi, 2
    mov rsi, 20
    call wthr_next_state
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l971]
    call rt_check_eq
    # wns2_29
    mov rdi, 2
    mov rsi, 29
    call wthr_next_state
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l972]
    call rt_check_eq
    # wns2_30
    mov rdi, 2
    mov rsi, 30
    call wthr_next_state
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l973]
    call rt_check_eq
    # wns2_39
    mov rdi, 2
    mov rsi, 39
    call wthr_next_state
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l974]
    call rt_check_eq
    # wns2_40
    mov rdi, 2
    mov rsi, 40
    call wthr_next_state
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l975]
    call rt_check_eq
    # wns2_49
    mov rdi, 2
    mov rsi, 49
    call wthr_next_state
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l976]
    call rt_check_eq
    # wns2_50
    mov rdi, 2
    mov rsi, 50
    call wthr_next_state
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l977]
    call rt_check_eq
    # wns2_99
    mov rdi, 2
    mov rsi, 99
    call wthr_next_state
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l978]
    call rt_check_eq
    # wns2_150
    mov rdi, 2
    mov rsi, 150
    call wthr_next_state
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l979]
    call rt_check_eq
    # wns3_-1
    mov rdi, 3
    mov rsi, -1
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l980]
    call rt_check_eq
    # wns3_0
    mov rdi, 3
    mov rsi, 0
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l981]
    call rt_check_eq
    # wns3_19
    mov rdi, 3
    mov rsi, 19
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l982]
    call rt_check_eq
    # wns3_20
    mov rdi, 3
    mov rsi, 20
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l983]
    call rt_check_eq
    # wns3_29
    mov rdi, 3
    mov rsi, 29
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l984]
    call rt_check_eq
    # wns3_30
    mov rdi, 3
    mov rsi, 30
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l985]
    call rt_check_eq
    # wns3_39
    mov rdi, 3
    mov rsi, 39
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l986]
    call rt_check_eq
    # wns3_40
    mov rdi, 3
    mov rsi, 40
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l987]
    call rt_check_eq
    # wns3_49
    mov rdi, 3
    mov rsi, 49
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l988]
    call rt_check_eq
    # wns3_50
    mov rdi, 3
    mov rsi, 50
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l989]
    call rt_check_eq
    # wns3_99
    mov rdi, 3
    mov rsi, 99
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l990]
    call rt_check_eq
    # wns3_150
    mov rdi, 3
    mov rsi, 150
    call wthr_next_state
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l991]
    call rt_check_eq
    # wrv0_10_3
    mov rdi, 0
    mov rsi, 10
    mov rdx, 3
    call wthr_ramp_value
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t27_l992]
    call rt_check_eq
    # wrv9_10_3
    mov rdi, 9
    mov rsi, 10
    mov rdx, 3
    call wthr_ramp_value
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l993]
    call rt_check_eq
    # wrv20_10_3
    mov rdi, 20
    mov rsi, 10
    mov rdx, 3
    call wthr_ramp_value
    mov rdi, rax
    mov rsi, 17
    lea rdx, [rip + t27_l994]
    call rt_check_eq
    # wrv11_10_3
    mov rdi, 11
    mov rsi, 10
    mov rdx, 3
    call wthr_ramp_value
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l995]
    call rt_check_eq
    # wrv5_5_3
    mov rdi, 5
    mov rsi, 5
    mov rdx, 3
    call wthr_ramp_value
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t27_l996]
    call rt_check_eq
    # wrv0_10_-3
    mov rdi, 0
    mov rsi, 10
    mov rdx, -3
    call wthr_ramp_value
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t27_l997]
    call rt_check_eq
    # wrv10_0_4
    mov rdi, 10
    mov rsi, 0
    mov rdx, 4
    call wthr_ramp_value
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t27_l998]
    call rt_check_eq
    # wrv2_0_4
    mov rdi, 2
    mov rsi, 0
    mov rdx, 4
    call wthr_ramp_value
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l999]
    call rt_check_eq
    # wrv0_10_0
    mov rdi, 0
    mov rsi, 10
    mov rdx, 0
    call wthr_ramp_value
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1000]
    call rt_check_eq
    # wrl0_50
    mov rdi, 0
    mov rsi, 50
    call wthr_rain_level
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1001]
    call rt_check_eq
    # wrl1_50
    mov rdi, 1
    mov rsi, 50
    call wthr_rain_level
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t27_l1002]
    call rt_check_eq
    # wrl2_150
    mov rdi, 2
    mov rsi, 150
    call wthr_rain_level
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l1003]
    call rt_check_eq
    # wrl1_-5
    mov rdi, 1
    mov rsi, -5
    call wthr_rain_level
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1004]
    call rt_check_eq
    # wrl9_50
    mov rdi, 9
    mov rsi, 50
    call wthr_rain_level
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t27_l1005]
    call rt_check_eq
    # wrl2_100
    mov rdi, 2
    mov rsi, 100
    call wthr_rain_level
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l1006]
    call rt_check_eq
    # wts2_70
    mov rdi, 2
    mov rsi, 70
    call wthr_thunder_severity
    mov rdi, rax
    mov rsi, 70
    lea rdx, [rip + t27_l1007]
    call rt_check_eq
    # wts1_70
    mov rdi, 1
    mov rsi, 70
    call wthr_thunder_severity
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1008]
    call rt_check_eq
    # wts2_150
    mov rdi, 2
    mov rsi, 150
    call wthr_thunder_severity
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l1009]
    call rt_check_eq
    # wts2_-5
    mov rdi, 2
    mov rsi, -5
    call wthr_thunder_severity
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1010]
    call rt_check_eq
    # wts0_50
    mov rdi, 0
    mov rsi, 50
    call wthr_thunder_severity
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1011]
    call rt_check_eq
    # wsd0_100
    mov rdi, 0
    mov rsi, 100
    call wthr_sky_darken
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1012]
    call rt_check_eq
    # wsd1_100
    mov rdi, 1
    mov rsi, 100
    call wthr_sky_darken
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t27_l1013]
    call rt_check_eq
    # wsd1_75
    mov rdi, 1
    mov rsi, 75
    call wthr_sky_darken
    mov rdi, rax
    mov rsi, 37
    lea rdx, [rip + t27_l1014]
    call rt_check_eq
    # wsd2_100
    mov rdi, 2
    mov rsi, 100
    call wthr_sky_darken
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l1015]
    call rt_check_eq
    # wsd2_33
    mov rdi, 2
    mov rsi, 33
    call wthr_sky_darken
    mov rdi, rax
    mov rsi, 33
    lea rdx, [rip + t27_l1016]
    call rt_check_eq
    # wsd1_150
    mov rdi, 1
    mov rsi, 150
    call wthr_sky_darken
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t27_l1017]
    call rt_check_eq
    # wsd2_-1
    mov rdi, 2
    mov rsi, -1
    call wthr_sky_darken
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1018]
    call rt_check_eq
    # wpk1000_1
    mov rdi, 1000
    mov rsi, 1
    call wthr_precip_kind
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l1019]
    call rt_check_eq
    # wpk1499_1
    mov rdi, 1499
    mov rsi, 1
    call wthr_precip_kind
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l1020]
    call rt_check_eq
    # wpk1500_1
    mov rdi, 1500
    mov rsi, 1
    call wthr_precip_kind
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1021]
    call rt_check_eq
    # wpk3000_1
    mov rdi, 3000
    mov rsi, 1
    call wthr_precip_kind
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1022]
    call rt_check_eq
    # wpk1000_0
    mov rdi, 1000
    mov rsi, 0
    call wthr_precip_kind
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1023]
    call rt_check_eq
    # wpk-500_1
    mov rdi, -500
    mov rsi, 1
    call wthr_precip_kind
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l1024]
    call rt_check_eq
    # wis1000_1
    mov rdi, 1000
    mov rsi, 1
    call wthr_is_snowing
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1025]
    call rt_check_eq
    # wis1500_1
    mov rdi, 1500
    mov rsi, 1
    call wthr_is_snowing
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1026]
    call rt_check_eq
    # wis1000_0
    mov rdi, 1000
    mov rsi, 0
    call wthr_is_snowing
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1027]
    call rt_check_eq
    # wis1499_1
    mov rdi, 1499
    mov rsi, 1
    call wthr_is_snowing
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1028]
    call rt_check_eq
    # wbp1000_0
    mov rdi, 1000
    mov rsi, 0
    call wthr_biome_precip
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1029]
    call rt_check_eq
    # wbp1000_1
    mov rdi, 1000
    mov rsi, 1
    call wthr_biome_precip
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l1030]
    call rt_check_eq
    # wbp1500_1
    mov rdi, 1500
    mov rsi, 1
    call wthr_biome_precip
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1031]
    call rt_check_eq
    # wbp3000_1
    mov rdi, 3000
    mov rsi, 1
    call wthr_biome_precip
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1032]
    call rt_check_eq
    # wbp1499_1
    mov rdi, 1499
    mov rsi, 1
    call wthr_biome_precip
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l1033]
    call rt_check_eq
    # wfw1000_1_10
    mov rdi, 1000
    mov rsi, 1
    mov rdx, 10
    call wthr_should_freeze_water
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1034]
    call rt_check_eq
    # wfw1499_1_0
    mov rdi, 1499
    mov rsi, 1
    mov rdx, 0
    call wthr_should_freeze_water
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1035]
    call rt_check_eq
    # wfw1500_1_10
    mov rdi, 1500
    mov rsi, 1
    mov rdx, 10
    call wthr_should_freeze_water
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1036]
    call rt_check_eq
    # wfw1000_0_10
    mov rdi, 1000
    mov rsi, 0
    mov rdx, 10
    call wthr_should_freeze_water
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1037]
    call rt_check_eq
    # wfw1000_1_11
    mov rdi, 1000
    mov rsi, 1
    mov rdx, 11
    call wthr_should_freeze_water
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1038]
    call rt_check_eq
    # wfw1500_0_11
    mov rdi, 1500
    mov rsi, 0
    mov rdx, 11
    call wthr_should_freeze_water
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1039]
    call rt_check_eq
    # wmi1500_0
    mov rdi, 1500
    mov rsi, 0
    call wthr_should_melt_ice
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1040]
    call rt_check_eq
    # wmi2000_15
    mov rdi, 2000
    mov rsi, 15
    call wthr_should_melt_ice
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1041]
    call rt_check_eq
    # wmi1000_10
    mov rdi, 1000
    mov rsi, 10
    call wthr_should_melt_ice
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1042]
    call rt_check_eq
    # wmi1499_5
    mov rdi, 1499
    mov rsi, 5
    call wthr_should_melt_ice
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1043]
    call rt_check_eq
    # wmi1000_11
    mov rdi, 1000
    mov rsi, 11
    call wthr_should_melt_ice
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1044]
    call rt_check_eq
    # wmi1000_10
    mov rdi, 1000
    mov rsi, 10
    call wthr_should_melt_ice
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1045]
    call rt_check_eq
    # wmi1500_20
    mov rdi, 1500
    mov rsi, 20
    call wthr_should_melt_ice
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1046]
    call rt_check_eq
    # wre1_1
    mov rdi, 1
    mov rsi, 1
    call wthr_rain_extinguishes_fire
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1047]
    call rt_check_eq
    # wre1_0
    mov rdi, 1
    mov rsi, 0
    call wthr_rain_extinguishes_fire
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1048]
    call rt_check_eq
    # wre0_1
    mov rdi, 0
    mov rsi, 1
    call wthr_rain_extinguishes_fire
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1049]
    call rt_check_eq
    # wre0_0
    mov rdi, 0
    mov rsi, 0
    call wthr_rain_extinguishes_fire
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1050]
    call rt_check_eq
    # wch0_3
    mov rdi, 0
    mov rsi, 3
    call wthr_lightning_chance_x10000
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1051]
    call rt_check_eq
    # wch100_0
    mov rdi, 100
    mov rsi, 0
    call wthr_lightning_chance_x10000
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1052]
    call rt_check_eq
    # wch100_1
    mov rdi, 100
    mov rsi, 1
    call wthr_lightning_chance_x10000
    mov rdi, rax
    mov rsi, 3333
    lea rdx, [rip + t27_l1053]
    call rt_check_eq
    # wch100_2
    mov rdi, 100
    mov rsi, 2
    call wthr_lightning_chance_x10000
    mov rdi, rax
    mov rsi, 6666
    lea rdx, [rip + t27_l1054]
    call rt_check_eq
    # wch100_3
    mov rdi, 100
    mov rsi, 3
    call wthr_lightning_chance_x10000
    mov rdi, rax
    mov rsi, 10000
    lea rdx, [rip + t27_l1055]
    call rt_check_eq
    # wch150_3
    mov rdi, 150
    mov rsi, 3
    call wthr_lightning_chance_x10000
    mov rdi, rax
    mov rsi, 10000
    lea rdx, [rip + t27_l1056]
    call rt_check_eq
    # wch50_3
    mov rdi, 50
    mov rsi, 3
    call wthr_lightning_chance_x10000
    mov rdi, rax
    mov rsi, 5000
    lea rdx, [rip + t27_l1057]
    call rt_check_eq
    # wch1_3
    mov rdi, 1
    mov rsi, 3
    call wthr_lightning_chance_x10000
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l1058]
    call rt_check_eq
    # wch2_3
    mov rdi, 2
    mov rsi, 3
    call wthr_lightning_chance_x10000
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l1059]
    call rt_check_eq
    # wch100_9
    mov rdi, 100
    mov rsi, 9
    call wthr_lightning_chance_x10000
    mov rdi, rax
    mov rsi, 10000
    lea rdx, [rip + t27_l1060]
    call rt_check_eq
    # wch7_2
    mov rdi, 7
    mov rsi, 2
    call wthr_lightning_chance_x10000
    mov rdi, rax
    mov rsi, 466
    lea rdx, [rip + t27_l1061]
    call rt_check_eq
    # wch33_1
    mov rdi, 33
    mov rsi, 1
    call wthr_lightning_chance_x10000
    mov rdi, rax
    mov rsi, 1100
    lea rdx, [rip + t27_l1062]
    call rt_check_eq
    # wls0_1
    mov rdi, 0
    mov rsi, 1
    call wthr_lightning_strike
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1063]
    call rt_check_eq
    # wls0_0
    mov rdi, 0
    mov rsi, 0
    call wthr_lightning_strike
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1064]
    call rt_check_eq
    # wls5_10
    mov rdi, 5
    mov rsi, 10
    call wthr_lightning_strike
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1065]
    call rt_check_eq
    # wls9_10
    mov rdi, 9
    mov rsi, 10
    call wthr_lightning_strike
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1066]
    call rt_check_eq
    # wls10_10
    mov rdi, 10
    mov rsi, 10
    call wthr_lightning_strike
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1067]
    call rt_check_eq
    # wls5000_5000
    mov rdi, 5000
    mov rsi, 5000
    call wthr_lightning_strike
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1068]
    call rt_check_eq
    # wls-1_0
    mov rdi, -1
    mov rsi, 0
    call wthr_lightning_strike
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1069]
    call rt_check_eq
    # wls10000_10000
    mov rdi, 10000
    mov rsi, 10000
    call wthr_lightning_strike
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1070]
    call rt_check_eq
    # wls20000_10000
    mov rdi, 20000
    mov rsi, 10000
    call wthr_lightning_strike
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1071]
    call rt_check_eq
    # wls4999_5000
    mov rdi, 4999
    mov rsi, 5000
    call wthr_lightning_strike
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1072]
    call rt_check_eq
    # wlf-1
    mov rdi, -1
    call wthr_lightning_fire_seconds
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1073]
    call rt_check_eq
    # wlf0
    mov rdi, 0
    call wthr_lightning_fire_seconds
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1074]
    call rt_check_eq
    # wlf1
    mov rdi, 1
    call wthr_lightning_fire_seconds
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t27_l1075]
    call rt_check_eq
    # wlf2
    mov rdi, 2
    call wthr_lightning_fire_seconds
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t27_l1076]
    call rt_check_eq
    # wlf3
    mov rdi, 3
    call wthr_lightning_fire_seconds
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t27_l1077]
    call rt_check_eq
    # wlf9
    mov rdi, 9
    call wthr_lightning_fire_seconds
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t27_l1078]
    call rt_check_eq
    # wld-1
    mov rdi, -1
    call wthr_lightning_damage
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1079]
    call rt_check_eq
    # wld0
    mov rdi, 0
    call wthr_lightning_damage
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1080]
    call rt_check_eq
    # wld1
    mov rdi, 1
    call wthr_lightning_damage
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t27_l1081]
    call rt_check_eq
    # wld2
    mov rdi, 2
    call wthr_lightning_damage
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t27_l1082]
    call rt_check_eq
    # wld3
    mov rdi, 3
    call wthr_lightning_damage
    mov rdi, rax
    mov rsi, 8
    lea rdx, [rip + t27_l1083]
    call rt_check_eq
    # wld9
    mov rdi, 9
    call wthr_lightning_damage
    mov rdi, rax
    mov rsi, 8
    lea rdx, [rip + t27_l1084]
    call rt_check_eq
    # wthr_lightning_search_radius
    call wthr_lightning_search_radius
    mov rdi, rax
    mov rsi, 64
    lea rdx, [rip + t27_l1085]
    call rt_check_eq
    # wthr_lightning_radius
    call wthr_lightning_radius
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t27_l1086]
    call rt_check_eq
    # wthr_thunder_interval_ticks
    call wthr_thunder_interval_ticks
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l1087]
    call rt_check_eq
    # wthr_rain_default_ticks
    call wthr_rain_default_ticks
    mov rdi, rax
    mov rsi, 6000
    lea rdx, [rip + t27_l1088]
    call rt_check_eq
    # wthr_rain_span_ticks
    call wthr_rain_span_ticks
    mov rdi, rax
    mov rsi, 6000
    lea rdx, [rip + t27_l1089]
    call rt_check_eq
    # wthr_thunder_span_ticks
    call wthr_thunder_span_ticks
    mov rdi, rax
    mov rsi, 12000
    lea rdx, [rip + t27_l1090]
    call rt_check_eq
    # wthr_clear_default_ticks
    call wthr_clear_default_ticks
    mov rdi, rax
    mov rsi, 6000
    lea rdx, [rip + t27_l1091]
    call rt_check_eq
    # wthr_clear_span_ticks
    call wthr_clear_span_ticks
    mov rdi, rax
    mov rsi, 12000
    lea rdx, [rip + t27_l1092]
    call rt_check_eq
    # wdr6000_6000_0
    mov rdi, 6000
    mov rsi, 6000
    mov rdx, 0
    call wthr_duration
    mov rdi, rax
    mov rsi, 6000
    lea rdx, [rip + t27_l1093]
    call rt_check_eq
    # wdr6000_6000_5999
    mov rdi, 6000
    mov rsi, 6000
    mov rdx, 5999
    call wthr_duration
    mov rdi, rax
    mov rsi, 11999
    lea rdx, [rip + t27_l1094]
    call rt_check_eq
    # wdr6000_6000_6000
    mov rdi, 6000
    mov rsi, 6000
    mov rdx, 6000
    call wthr_duration
    mov rdi, rax
    mov rsi, 6000
    lea rdx, [rip + t27_l1095]
    call rt_check_eq
    # wdr6000_6000_-1
    mov rdi, 6000
    mov rsi, 6000
    mov rdx, -1
    call wthr_duration
    mov rdi, rax
    mov rsi, 6001
    lea rdx, [rip + t27_l1096]
    call rt_check_eq
    # wdr100_0_7
    mov rdi, 100
    mov rsi, 0
    mov rdx, 7
    call wthr_duration
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l1097]
    call rt_check_eq
    # wdr0_10_-1
    mov rdi, 0
    mov rsi, 10
    mov rdx, -1
    call wthr_duration
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1098]
    call rt_check_eq
    # wdr100_10_-21
    mov rdi, 100
    mov rsi, 10
    mov rdx, -21
    call wthr_duration
    mov rdi, rax
    mov rsi, 101
    lea rdx, [rip + t27_l1099]
    call rt_check_eq
    # wrm100_30
    mov rdi, 100
    mov rsi, 30
    call wthr_remaining
    mov rdi, rax
    mov rsi, 70
    lea rdx, [rip + t27_l1100]
    call rt_check_eq
    # wrm100_100
    mov rdi, 100
    mov rsi, 100
    call wthr_remaining
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1101]
    call rt_check_eq
    # wrm100_150
    mov rdi, 100
    mov rsi, 150
    call wthr_remaining
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1102]
    call rt_check_eq
    # wrm0_5
    mov rdi, 0
    mov rsi, 5
    call wthr_remaining
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1103]
    call rt_check_eq
    # wrm100_-5
    mov rdi, 100
    mov rsi, -5
    call wthr_remaining
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l1104]
    call rt_check_eq
    # wrm100_0
    mov rdi, 100
    mov rsi, 0
    call wthr_remaining
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l1105]
    call rt_check_eq
    # wsc0_0
    mov rdi, 0
    mov rsi, 0
    call wthr_should_change
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1106]
    call rt_check_eq
    # wsc-1_0
    mov rdi, -1
    mov rsi, 0
    call wthr_should_change
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1107]
    call rt_check_eq
    # wsc100_100
    mov rdi, 100
    mov rsi, 100
    call wthr_should_change
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1108]
    call rt_check_eq
    # wsc100_99
    mov rdi, 100
    mov rsi, 99
    call wthr_should_change
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1109]
    call rt_check_eq
    # wsc5_4
    mov rdi, 5
    mov rsi, 4
    call wthr_should_change
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1110]
    call rt_check_eq
    # wcc-1
    mov rdi, -1
    call wthr_cloud_color
    mov rdi, rax
    mov rsi, 16777215
    lea rdx, [rip + t27_l1111]
    call rt_check_eq
    # wfc-1
    mov rdi, -1
    call wthr_fog_color
    mov rdi, rax
    mov rsi, 12638463
    lea rdx, [rip + t27_l1112]
    call rt_check_eq
    # wchh-1
    mov rdi, -1
    call wthr_cloud_height
    mov rdi, rax
    mov rsi, 192
    lea rdx, [rip + t27_l1113]
    call rt_check_eq
    # wcs-1
    mov rdi, -1
    call wthr_cloud_speed
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1114]
    call rt_check_eq
    # wwp-1
    mov rdi, -1
    call wthr_weather_priority
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t27_l1115]
    call rt_check_eq
    # wcc0
    mov rdi, 0
    call wthr_cloud_color
    mov rdi, rax
    mov rsi, 16777215
    lea rdx, [rip + t27_l1116]
    call rt_check_eq
    # wfc0
    mov rdi, 0
    call wthr_fog_color
    mov rdi, rax
    mov rsi, 12638463
    lea rdx, [rip + t27_l1117]
    call rt_check_eq
    # wchh0
    mov rdi, 0
    call wthr_cloud_height
    mov rdi, rax
    mov rsi, 192
    lea rdx, [rip + t27_l1118]
    call rt_check_eq
    # wcs0
    mov rdi, 0
    call wthr_cloud_speed
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1119]
    call rt_check_eq
    # wwp0
    mov rdi, 0
    call wthr_weather_priority
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1120]
    call rt_check_eq
    # wcc1
    mov rdi, 1
    call wthr_cloud_color
    mov rdi, rax
    mov rsi, 12566463
    lea rdx, [rip + t27_l1121]
    call rt_check_eq
    # wfc1
    mov rdi, 1
    call wthr_fog_color
    mov rdi, rax
    mov rsi, 10531008
    lea rdx, [rip + t27_l1122]
    call rt_check_eq
    # wchh1
    mov rdi, 1
    call wthr_cloud_height
    mov rdi, rax
    mov rsi, 160
    lea rdx, [rip + t27_l1123]
    call rt_check_eq
    # wcs1
    mov rdi, 1
    call wthr_cloud_speed
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l1124]
    call rt_check_eq
    # wwp1
    mov rdi, 1
    call wthr_weather_priority
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1125]
    call rt_check_eq
    # wcc2
    mov rdi, 2
    call wthr_cloud_color
    mov rdi, rax
    mov rsi, 5263456
    lea rdx, [rip + t27_l1126]
    call rt_check_eq
    # wfc2
    mov rdi, 2
    call wthr_fog_color
    mov rdi, rax
    mov rsi, 5267568
    lea rdx, [rip + t27_l1127]
    call rt_check_eq
    # wchh2
    mov rdi, 2
    call wthr_cloud_height
    mov rdi, rax
    mov rsi, 128
    lea rdx, [rip + t27_l1128]
    call rt_check_eq
    # wcs2
    mov rdi, 2
    call wthr_cloud_speed
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t27_l1129]
    call rt_check_eq
    # wwp2
    mov rdi, 2
    call wthr_weather_priority
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l1130]
    call rt_check_eq
    # wcc3
    mov rdi, 3
    call wthr_cloud_color
    mov rdi, rax
    mov rsi, 16777215
    lea rdx, [rip + t27_l1131]
    call rt_check_eq
    # wfc3
    mov rdi, 3
    call wthr_fog_color
    mov rdi, rax
    mov rsi, 12638463
    lea rdx, [rip + t27_l1132]
    call rt_check_eq
    # wchh3
    mov rdi, 3
    call wthr_cloud_height
    mov rdi, rax
    mov rsi, 192
    lea rdx, [rip + t27_l1133]
    call rt_check_eq
    # wcs3
    mov rdi, 3
    call wthr_cloud_speed
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1134]
    call rt_check_eq
    # wwp3
    mov rdi, 3
    call wthr_weather_priority
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t27_l1135]
    call rt_check_eq
    # wtc255_80
    mov rdi, 255
    mov rsi, 80
    call wthr_tint_channel
    mov rdi, rax
    mov rsi, 204
    lea rdx, [rip + t27_l1136]
    call rt_check_eq
    # wtc255_60
    mov rdi, 255
    mov rsi, 60
    call wthr_tint_channel
    mov rdi, rax
    mov rsi, 153
    lea rdx, [rip + t27_l1137]
    call rt_check_eq
    # wtc255_150
    mov rdi, 255
    mov rsi, 150
    call wthr_tint_channel
    mov rdi, rax
    mov rsi, 255
    lea rdx, [rip + t27_l1138]
    call rt_check_eq
    # wtc255_-5
    mov rdi, 255
    mov rsi, -5
    call wthr_tint_channel
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1139]
    call rt_check_eq
    # wtc-5_100
    mov rdi, -5
    mov rsi, 100
    call wthr_tint_channel
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1140]
    call rt_check_eq
    # wtc300_100
    mov rdi, 300
    mov rsi, 100
    call wthr_tint_channel
    mov rdi, rax
    mov rsi, 255
    lea rdx, [rip + t27_l1141]
    call rt_check_eq
    # wtc100_0
    mov rdi, 100
    mov rsi, 0
    call wthr_tint_channel
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1142]
    call rt_check_eq
    # wtc128_60
    mov rdi, 128
    mov rsi, 60
    call wthr_tint_channel
    mov rdi, rax
    mov rsi, 76
    lea rdx, [rip + t27_l1143]
    call rt_check_eq
    # wtc200_80
    mov rdi, 200
    mov rsi, 80
    call wthr_tint_channel
    mov rdi, rax
    mov rsi, 160
    lea rdx, [rip + t27_l1144]
    call rt_check_eq
    # wst8453952_0
    mov rdi, 8453952
    mov rsi, 0
    call wthr_sky_tint
    mov rdi, rax
    mov rsi, 8453952
    lea rdx, [rip + t27_l1145]
    call rt_check_eq
    # wst8453952_1
    mov rdi, 8453952
    mov rsi, 1
    call wthr_sky_tint
    mov rdi, rax
    mov rsi, 6736947
    lea rdx, [rip + t27_l1146]
    call rt_check_eq
    # wst8453952_2
    mov rdi, 8453952
    mov rsi, 2
    call wthr_sky_tint
    mov rdi, rax
    mov rsi, 5019942
    lea rdx, [rip + t27_l1147]
    call rt_check_eq
    # wst1193046_1
    mov rdi, 1193046
    mov rsi, 1
    call wthr_sky_tint
    mov rdi, rax
    mov rsi, 928068
    lea rdx, [rip + t27_l1148]
    call rt_check_eq
    # wst16777215_2
    mov rdi, 16777215
    mov rsi, 2
    call wthr_sky_tint
    mov rdi, rax
    mov rsi, 10066329
    lea rdx, [rip + t27_l1149]
    call rt_check_eq
    # wst0_1
    mov rdi, 0
    mov rsi, 1
    call wthr_sky_tint
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1150]
    call rt_check_eq
    # wrp50_100_100
    mov rdi, 50
    mov rsi, 100
    mov rdx, 100
    call wthr_rain_particles
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t27_l1151]
    call rt_check_eq
    # wrp100_200_300
    mov rdi, 100
    mov rsi, 200
    mov rdx, 300
    call wthr_rain_particles
    mov rdi, rax
    mov rsi, 600
    lea rdx, [rip + t27_l1152]
    call rt_check_eq
    # wrp0_100_100
    mov rdi, 0
    mov rsi, 100
    mov rdx, 100
    call wthr_rain_particles
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1153]
    call rt_check_eq
    # wrp150_100_100
    mov rdi, 150
    mov rsi, 100
    mov rdx, 100
    call wthr_rain_particles
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l1154]
    call rt_check_eq
    # wrp50_0_100
    mov rdi, 50
    mov rsi, 0
    mov rdx, 100
    call wthr_rain_particles
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1155]
    call rt_check_eq
    # wrp50_100_-1
    mov rdi, 50
    mov rsi, 100
    mov rdx, -1
    call wthr_rain_particles
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1156]
    call rt_check_eq
    # wrp100_1_1
    mov rdi, 100
    mov rsi, 1
    mov rdx, 1
    call wthr_rain_particles
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1157]
    call rt_check_eq
    # wrp100_10_10
    mov rdi, 100
    mov rsi, 10
    mov rdx, 10
    call wthr_rain_particles
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1158]
    call rt_check_eq
    # wrvl-1
    mov rdi, -1
    call wthr_rain_volume_pct
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1159]
    call rt_check_eq
    # wrvl0
    mov rdi, 0
    call wthr_rain_volume_pct
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1160]
    call rt_check_eq
    # wrvl50
    mov rdi, 50
    call wthr_rain_volume_pct
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t27_l1161]
    call rt_check_eq
    # wrvl100
    mov rdi, 100
    call wthr_rain_volume_pct
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l1162]
    call rt_check_eq
    # wrvl150
    mov rdi, 150
    call wthr_rain_volume_pct
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l1163]
    call rt_check_eq
    # wtd-1
    mov rdi, -1
    call wthr_thunder_sound_delay
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1164]
    call rt_check_eq
    # wtd0
    mov rdi, 0
    call wthr_thunder_sound_delay
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1165]
    call rt_check_eq
    # wtd16
    mov rdi, 16
    call wthr_thunder_sound_delay
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1166]
    call rt_check_eq
    # wtd17
    mov rdi, 17
    call wthr_thunder_sound_delay
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1167]
    call rt_check_eq
    # wtd34
    mov rdi, 34
    call wthr_thunder_sound_delay
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l1168]
    call rt_check_eq
    # wtd100
    mov rdi, 100
    call wthr_thunder_sound_delay
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t27_l1169]
    call rt_check_eq
    # wtm2000_64
    mov rdi, 2000
    mov rsi, 64
    call wthr_temperature_at_height
    mov rdi, rax
    mov rsi, 2000
    lea rdx, [rip + t27_l1170]
    call rt_check_eq
    # wtm2000_0
    mov rdi, 2000
    mov rsi, 0
    call wthr_temperature_at_height
    mov rdi, rax
    mov rsi, 2000
    lea rdx, [rip + t27_l1171]
    call rt_check_eq
    # wtm2000_65
    mov rdi, 2000
    mov rsi, 65
    call wthr_temperature_at_height
    mov rdi, rax
    mov rsi, 1997
    lea rdx, [rip + t27_l1172]
    call rt_check_eq
    # wtm2000_100
    mov rdi, 2000
    mov rsi, 100
    call wthr_temperature_at_height
    mov rdi, rax
    mov rsi, 1892
    lea rdx, [rip + t27_l1173]
    call rt_check_eq
    # wtm0_100
    mov rdi, 0
    mov rsi, 100
    call wthr_temperature_at_height
    mov rdi, rax
    mov rsi, -108
    lea rdx, [rip + t27_l1174]
    call rt_check_eq
    # wtm1500_164
    mov rdi, 1500
    mov rsi, 164
    call wthr_temperature_at_height
    mov rdi, rax
    mov rsi, 1200
    lea rdx, [rip + t27_l1175]
    call rt_check_eq
    # wws0_100
    mov rdi, 0
    mov rsi, 100
    call wthr_wind_strength
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1176]
    call rt_check_eq
    # wws1_100
    mov rdi, 1
    mov rsi, 100
    call wthr_wind_strength
    mov rdi, rax
    mov rsi, 25
    lea rdx, [rip + t27_l1177]
    call rt_check_eq
    # wws2_100
    mov rdi, 2
    mov rsi, 100
    call wthr_wind_strength
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t27_l1178]
    call rt_check_eq
    # wws1_3
    mov rdi, 1
    mov rsi, 3
    call wthr_wind_strength
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1179]
    call rt_check_eq
    # wws2_0
    mov rdi, 2
    mov rsi, 0
    call wthr_wind_strength
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1180]
    call rt_check_eq
    # wws9_100
    mov rdi, 9
    mov rsi, 100
    call wthr_wind_strength
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t27_l1181]
    call rt_check_eq
    # wws2_1
    mov rdi, 2
    mov rsi, 1
    call wthr_wind_strength
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1182]
    call rt_check_eq
    # wsn1000_1_10_1
    mov rdi, 1000
    mov rsi, 1
    mov rdx, 10
    mov rcx, 1
    call wthr_snow_accumulate
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1183]
    call rt_check_eq
    # wsn1499_1_0_1
    mov rdi, 1499
    mov rsi, 1
    mov rdx, 0
    mov rcx, 1
    call wthr_snow_accumulate
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1184]
    call rt_check_eq
    # wsn1500_1_10_1
    mov rdi, 1500
    mov rsi, 1
    mov rdx, 10
    mov rcx, 1
    call wthr_snow_accumulate
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1185]
    call rt_check_eq
    # wsn1000_0_10_1
    mov rdi, 1000
    mov rsi, 0
    mov rdx, 10
    mov rcx, 1
    call wthr_snow_accumulate
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1186]
    call rt_check_eq
    # wsn1000_1_10_0
    mov rdi, 1000
    mov rsi, 1
    mov rdx, 10
    mov rcx, 0
    call wthr_snow_accumulate
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1187]
    call rt_check_eq
    # wsn1000_1_11_1
    mov rdi, 1000
    mov rsi, 1
    mov rdx, 11
    mov rcx, 1
    call wthr_snow_accumulate
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1188]
    call rt_check_eq
    # wsn1000_1_5_0
    mov rdi, 1000
    mov rsi, 1
    mov rdx, 5
    mov rcx, 0
    call wthr_snow_accumulate
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1189]
    call rt_check_eq
    # wdn0
    mov rdi, 0
    call wthr_desert_no_rain
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1190]
    call rt_check_eq
    # wdn1
    mov rdi, 1
    call wthr_desert_no_rain
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1191]
    call rt_check_eq
    # wdn5
    mov rdi, 5
    call wthr_desert_no_rain
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1192]
    call rt_check_eq
    # wlfs-1
    mov rdi, -1
    call wthr_lightning_fire_survives
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1193]
    call rt_check_eq
    # wlfs0
    mov rdi, 0
    call wthr_lightning_fire_survives
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1194]
    call rt_check_eq
    # wlfs1
    mov rdi, 1
    call wthr_lightning_fire_survives
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1195]
    call rt_check_eq
    # wlfs2
    mov rdi, 2
    call wthr_lightning_fire_survives
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1196]
    call rt_check_eq
    # wlfs9
    mov rdi, 9
    call wthr_lightning_fire_survives
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1197]
    call rt_check_eq
    # wla2_50
    mov rdi, 2
    mov rsi, 50
    call wthr_lightning_applicable
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1198]
    call rt_check_eq
    # wla2_0
    mov rdi, 2
    mov rsi, 0
    call wthr_lightning_applicable
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1199]
    call rt_check_eq
    # wla1_50
    mov rdi, 1
    mov rsi, 50
    call wthr_lightning_applicable
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1200]
    call rt_check_eq
    # wla2_-1
    mov rdi, 2
    mov rsi, -1
    call wthr_lightning_applicable
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1201]
    call rt_check_eq
    # wla0_50
    mov rdi, 0
    mov rsi, 50
    call wthr_lightning_applicable
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1202]
    call rt_check_eq
    # wcp0_0
    mov rdi, 0
    mov rsi, 0
    call wthr_clear_progress
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l1203]
    call rt_check_eq
    # wcp0_-5
    mov rdi, 0
    mov rsi, -5
    call wthr_clear_progress
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l1204]
    call rt_check_eq
    # wcp1_50
    mov rdi, 1
    mov rsi, 50
    call wthr_clear_progress
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1205]
    call rt_check_eq
    # wcp0_50
    mov rdi, 0
    mov rsi, 50
    call wthr_clear_progress
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1206]
    call rt_check_eq
    # wcp0_0
    mov rdi, 0
    mov rsi, 0
    call wthr_clear_progress
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l1207]
    call rt_check_eq
    # wsn2-1
    mov rdi, -1
    call wthr_state_name_code
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t27_l1208]
    call rt_check_eq
    # wsn20
    mov rdi, 0
    call wthr_state_name_code
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1209]
    call rt_check_eq
    # wsn22
    mov rdi, 2
    call wthr_state_name_code
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l1210]
    call rt_check_eq
    # wsn23
    mov rdi, 3
    call wthr_state_name_code
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t27_l1211]
    call rt_check_eq
    # wis2-1
    mov rdi, -1
    call wthr_intensity_step
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1212]
    call rt_check_eq
    # wis20
    mov rdi, 0
    call wthr_intensity_step
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1213]
    call rt_check_eq
    # wis21
    mov rdi, 1
    call wthr_intensity_step
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l1214]
    call rt_check_eq
    # wis22
    mov rdi, 2
    call wthr_intensity_step
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t27_l1215]
    call rt_check_eq
    # wis23
    mov rdi, 3
    call wthr_intensity_step
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1216]
    call rt_check_eq
    # wal100_50
    mov rdi, 100
    mov rsi, 50
    call wthr_lightning_area_count
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t27_l1217]
    call rt_check_eq
    # wal50_50
    mov rdi, 50
    mov rsi, 50
    call wthr_lightning_area_count
    mov rdi, rax
    mov rsi, 25
    lea rdx, [rip + t27_l1218]
    call rt_check_eq
    # wal1_5
    mov rdi, 1
    mov rsi, 5
    call wthr_lightning_area_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1219]
    call rt_check_eq
    # wal0_50
    mov rdi, 0
    mov rsi, 50
    call wthr_lightning_area_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1220]
    call rt_check_eq
    # wal50_0
    mov rdi, 50
    mov rsi, 0
    call wthr_lightning_area_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1221]
    call rt_check_eq
    # wal150_10
    mov rdi, 150
    mov rsi, 10
    call wthr_lightning_area_count
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l1222]
    call rt_check_eq
    # wal33_3
    mov rdi, 33
    mov rsi, 3
    call wthr_lightning_area_count
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1223]
    call rt_check_eq
    # wcl215_0
    mov rdi, 15
    mov rsi, 0
    call wthr_combined_light_level
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t27_l1224]
    call rt_check_eq
    # wcl20_10
    mov rdi, 0
    mov rsi, 10
    call wthr_combined_light_level
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l1225]
    call rt_check_eq
    # wcl220_20
    mov rdi, 20
    mov rsi, 20
    call wthr_combined_light_level
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t27_l1226]
    call rt_check_eq
    # wcl2-5_-5
    mov rdi, -5
    mov rsi, -5
    call wthr_combined_light_level
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1227]
    call rt_check_eq
    # wcl210_7
    mov rdi, 10
    mov rsi, 7
    call wthr_combined_light_level
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l1228]
    call rt_check_eq
    # wcl27_10
    mov rdi, 7
    mov rsi, 10
    call wthr_combined_light_level
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l1229]
    call rt_check_eq
    # wcl216_-1
    mov rdi, 16
    mov rsi, -1
    call wthr_combined_light_level
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t27_l1230]
    call rt_check_eq
    # wfc1000_1_10_0
    mov rdi, 1000
    mov rsi, 1
    mov rdx, 10
    mov rcx, 0
    call wthr_freeze_check
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1231]
    call rt_check_eq
    # wfc1000_1_11_10
    mov rdi, 1000
    mov rsi, 1
    mov rdx, 11
    mov rcx, 10
    call wthr_freeze_check
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1232]
    call rt_check_eq
    # wfc1000_1_20_5
    mov rdi, 1000
    mov rsi, 1
    mov rdx, 20
    mov rcx, 5
    call wthr_freeze_check
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1233]
    call rt_check_eq
    # wfc1000_1_8_20
    mov rdi, 1000
    mov rsi, 1
    mov rdx, 8
    mov rcx, 20
    call wthr_freeze_check
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1234]
    call rt_check_eq
    # wfc1500_1_5_5
    mov rdi, 1500
    mov rsi, 1
    mov rdx, 5
    mov rcx, 5
    call wthr_freeze_check
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1235]
    call rt_check_eq
    # wfc1000_0_5_5
    mov rdi, 1000
    mov rsi, 0
    mov rdx, 5
    mov rcx, 5
    call wthr_freeze_check
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1236]
    call rt_check_eq
    # wfc1499_1_5_2
    mov rdi, 1499
    mov rsi, 1
    mov rdx, 5
    mov rcx, 2
    call wthr_freeze_check
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1237]
    call rt_check_eq
    # wpa1000_1_1
    mov rdi, 1000
    mov rsi, 1
    mov rdx, 1
    call wthr_precip_accumulates
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1238]
    call rt_check_eq
    # wpa1000_0_1
    mov rdi, 1000
    mov rsi, 0
    mov rdx, 1
    call wthr_precip_accumulates
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1239]
    call rt_check_eq
    # wpa1000_1_0
    mov rdi, 1000
    mov rsi, 1
    mov rdx, 0
    call wthr_precip_accumulates
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1240]
    call rt_check_eq
    # wpa2000_1_1
    mov rdi, 2000
    mov rsi, 1
    mov rdx, 1
    call wthr_precip_accumulates
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1241]
    call rt_check_eq
    # wpa1000_1_-1
    mov rdi, 1000
    mov rsi, 1
    mov rdx, -1
    call wthr_precip_accumulates
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1242]
    call rt_check_eq
    # wsl2000_64_1000
    mov rdi, 2000
    mov rsi, 64
    mov rdx, 1000
    call wthr_snow_line_blocks
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1243]
    call rt_check_eq
    # wsl2000_100_1000
    mov rdi, 2000
    mov rsi, 100
    mov rdx, 1000
    call wthr_snow_line_blocks
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1244]
    call rt_check_eq
    # wsl500_64_1000
    mov rdi, 500
    mov rsi, 64
    mov rdx, 1000
    call wthr_snow_line_blocks
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1245]
    call rt_check_eq
    # wsl3000_1000_1000
    mov rdi, 3000
    mov rsi, 1000
    mov rdx, 1000
    call wthr_snow_line_blocks
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1246]
    call rt_check_eq
    # wsl1500_64_1500
    mov rdi, 1500
    mov rsi, 64
    mov rdx, 1500
    call wthr_snow_line_blocks
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1247]
    call rt_check_eq
    # wsl1500_65_1500
    mov rdi, 1500
    mov rsi, 65
    mov rdx, 1500
    call wthr_snow_line_blocks
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1248]
    call rt_check_eq
    # wtt0_10_0_0_2
    mov rdi, 0
    mov rsi, 10
    mov rdx, 0
    mov rcx, 0
    mov r8, 2
    call wthr_tick_toward
    mov rdi, rax
    mov rsi, 8
    lea rdx, [rip + t27_l1249]
    call rt_check_eq
    # wtt0_10_1_50_5
    mov rdi, 0
    mov rsi, 10
    mov rdx, 1
    mov rcx, 50
    mov r8, 5
    call wthr_tick_toward
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t27_l1250]
    call rt_check_eq
    # wtt2_100_0_0_10
    mov rdi, 2
    mov rsi, 100
    mov rdx, 0
    mov rcx, 0
    mov r8, 10
    call wthr_tick_toward
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l1251]
    call rt_check_eq
    # wtt2_100_2_50_10
    mov rdi, 2
    mov rsi, 100
    mov rdx, 2
    mov rcx, 50
    mov r8, 10
    call wthr_tick_toward
    mov rdi, rax
    mov rsi, 90
    lea rdx, [rip + t27_l1252]
    call rt_check_eq
    # wtt0_5_1_5_0
    mov rdi, 0
    mov rsi, 5
    mov rdx, 1
    mov rcx, 5
    mov r8, 0
    call wthr_tick_toward
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1253]
    call rt_check_eq
    # wtt1_20_1_20_3
    mov rdi, 1
    mov rsi, 20
    mov rdx, 1
    mov rcx, 20
    mov r8, 3
    call wthr_tick_toward
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t27_l1254]
    call rt_check_eq
    # wtt1_20_1_20_-3
    mov rdi, 1
    mov rsi, 20
    mov rdx, 1
    mov rcx, 20
    mov r8, -3
    call wthr_tick_toward
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t27_l1255]
    call rt_check_eq
    # wicl0_50
    mov rdi, 0
    mov rsi, 50
    call wthr_is_clear
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1256]
    call rt_check_eq
    # wicl1_0
    mov rdi, 1
    mov rsi, 0
    call wthr_is_clear
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1257]
    call rt_check_eq
    # wicl1_50
    mov rdi, 1
    mov rsi, 50
    call wthr_is_clear
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1258]
    call rt_check_eq
    # wicl2_0
    mov rdi, 2
    mov rsi, 0
    call wthr_is_clear
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1259]
    call rt_check_eq
    # wicl2_1
    mov rdi, 2
    mov rsi, 1
    call wthr_is_clear
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1260]
    call rt_check_eq
    # wicl0_0
    mov rdi, 0
    mov rsi, 0
    call wthr_is_clear
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1261]
    call rt_check_eq
    # wth2_50
    mov rdi, 2
    mov rsi, 50
    call wthr_thunder_high
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1262]
    call rt_check_eq
    # wth2_49
    mov rdi, 2
    mov rsi, 49
    call wthr_thunder_high
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1263]
    call rt_check_eq
    # wth1_100
    mov rdi, 1
    mov rsi, 100
    call wthr_thunder_high
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1264]
    call rt_check_eq
    # wth2_51
    mov rdi, 2
    mov rsi, 51
    call wthr_thunder_high
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1265]
    call rt_check_eq
    # svc-1
    mov rdi, -1
    call sbrd_valid_color
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1266]
    call rt_check_eq
    # scr-1
    mov rdi, -1
    call sbrd_color_rgb
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1267]
    call rt_check_eq
    # slu-1
    mov rdi, -1
    call sbrd_color_luma
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1268]
    call rt_check_eq
    # sbb-1
    mov rdi, -1
    call sbrd_color_brightness_bucket
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1269]
    call rt_check_eq
    # scc-1
    mov rdi, -1
    call sbrd_color_code
    mov rdi, rax
    mov rsi, 48
    lea rdx, [rip + t27_l1270]
    call rt_check_eq
    # scd-1
    mov rdi, -1
    call sbrd_color_is_dark
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1271]
    call rt_check_eq
    # svc0
    mov rdi, 0
    call sbrd_valid_color
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1272]
    call rt_check_eq
    # scr0
    mov rdi, 0
    call sbrd_color_rgb
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1273]
    call rt_check_eq
    # slu0
    mov rdi, 0
    call sbrd_color_luma
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1274]
    call rt_check_eq
    # sbb0
    mov rdi, 0
    call sbrd_color_brightness_bucket
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1275]
    call rt_check_eq
    # scc0
    mov rdi, 0
    call sbrd_color_code
    mov rdi, rax
    mov rsi, 48
    lea rdx, [rip + t27_l1276]
    call rt_check_eq
    # scd0
    mov rdi, 0
    call sbrd_color_is_dark
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1277]
    call rt_check_eq
    # svc1
    mov rdi, 1
    call sbrd_valid_color
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1278]
    call rt_check_eq
    # scr1
    mov rdi, 1
    call sbrd_color_rgb
    mov rdi, rax
    mov rsi, 170
    lea rdx, [rip + t27_l1279]
    call rt_check_eq
    # slu1
    mov rdi, 1
    call sbrd_color_luma
    mov rdi, rax
    mov rsi, 19
    lea rdx, [rip + t27_l1280]
    call rt_check_eq
    # sbb1
    mov rdi, 1
    call sbrd_color_brightness_bucket
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1281]
    call rt_check_eq
    # scc1
    mov rdi, 1
    call sbrd_color_code
    mov rdi, rax
    mov rsi, 49
    lea rdx, [rip + t27_l1282]
    call rt_check_eq
    # scd1
    mov rdi, 1
    call sbrd_color_is_dark
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1283]
    call rt_check_eq
    # svc2
    mov rdi, 2
    call sbrd_valid_color
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1284]
    call rt_check_eq
    # scr2
    mov rdi, 2
    call sbrd_color_rgb
    mov rdi, rax
    mov rsi, 43520
    lea rdx, [rip + t27_l1285]
    call rt_check_eq
    # slu2
    mov rdi, 2
    call sbrd_color_luma
    mov rdi, rax
    mov rsi, 99
    lea rdx, [rip + t27_l1286]
    call rt_check_eq
    # sbb2
    mov rdi, 2
    call sbrd_color_brightness_bucket
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1287]
    call rt_check_eq
    # scc2
    mov rdi, 2
    call sbrd_color_code
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t27_l1288]
    call rt_check_eq
    # scd2
    mov rdi, 2
    call sbrd_color_is_dark
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1289]
    call rt_check_eq
    # svc3
    mov rdi, 3
    call sbrd_valid_color
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1290]
    call rt_check_eq
    # scr3
    mov rdi, 3
    call sbrd_color_rgb
    mov rdi, rax
    mov rsi, 43690
    lea rdx, [rip + t27_l1291]
    call rt_check_eq
    # slu3
    mov rdi, 3
    call sbrd_color_luma
    mov rdi, rax
    mov rsi, 119
    lea rdx, [rip + t27_l1292]
    call rt_check_eq
    # sbb3
    mov rdi, 3
    call sbrd_color_brightness_bucket
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1293]
    call rt_check_eq
    # scc3
    mov rdi, 3
    call sbrd_color_code
    mov rdi, rax
    mov rsi, 51
    lea rdx, [rip + t27_l1294]
    call rt_check_eq
    # scd3
    mov rdi, 3
    call sbrd_color_is_dark
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1295]
    call rt_check_eq
    # svc4
    mov rdi, 4
    call sbrd_valid_color
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1296]
    call rt_check_eq
    # scr4
    mov rdi, 4
    call sbrd_color_rgb
    mov rdi, rax
    mov rsi, 11141120
    lea rdx, [rip + t27_l1297]
    call rt_check_eq
    # slu4
    mov rdi, 4
    call sbrd_color_luma
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t27_l1298]
    call rt_check_eq
    # sbb4
    mov rdi, 4
    call sbrd_color_brightness_bucket
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1299]
    call rt_check_eq
    # scc4
    mov rdi, 4
    call sbrd_color_code
    mov rdi, rax
    mov rsi, 52
    lea rdx, [rip + t27_l1300]
    call rt_check_eq
    # scd4
    mov rdi, 4
    call sbrd_color_is_dark
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1301]
    call rt_check_eq
    # svc5
    mov rdi, 5
    call sbrd_valid_color
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1302]
    call rt_check_eq
    # scr5
    mov rdi, 5
    call sbrd_color_rgb
    mov rdi, rax
    mov rsi, 11141290
    lea rdx, [rip + t27_l1303]
    call rt_check_eq
    # slu5
    mov rdi, 5
    call sbrd_color_luma
    mov rdi, rax
    mov rsi, 70
    lea rdx, [rip + t27_l1304]
    call rt_check_eq
    # sbb5
    mov rdi, 5
    call sbrd_color_brightness_bucket
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1305]
    call rt_check_eq
    # scc5
    mov rdi, 5
    call sbrd_color_code
    mov rdi, rax
    mov rsi, 53
    lea rdx, [rip + t27_l1306]
    call rt_check_eq
    # scd5
    mov rdi, 5
    call sbrd_color_is_dark
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1307]
    call rt_check_eq
    # svc6
    mov rdi, 6
    call sbrd_valid_color
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1308]
    call rt_check_eq
    # scr6
    mov rdi, 6
    call sbrd_color_rgb
    mov rdi, rax
    mov rsi, 16755200
    lea rdx, [rip + t27_l1309]
    call rt_check_eq
    # slu6
    mov rdi, 6
    call sbrd_color_luma
    mov rdi, rax
    mov rsi, 176
    lea rdx, [rip + t27_l1310]
    call rt_check_eq
    # sbb6
    mov rdi, 6
    call sbrd_color_brightness_bucket
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l1311]
    call rt_check_eq
    # scc6
    mov rdi, 6
    call sbrd_color_code
    mov rdi, rax
    mov rsi, 54
    lea rdx, [rip + t27_l1312]
    call rt_check_eq
    # scd6
    mov rdi, 6
    call sbrd_color_is_dark
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1313]
    call rt_check_eq
    # svc7
    mov rdi, 7
    call sbrd_valid_color
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1314]
    call rt_check_eq
    # scr7
    mov rdi, 7
    call sbrd_color_rgb
    mov rdi, rax
    mov rsi, 11184810
    lea rdx, [rip + t27_l1315]
    call rt_check_eq
    # slu7
    mov rdi, 7
    call sbrd_color_luma
    mov rdi, rax
    mov rsi, 170
    lea rdx, [rip + t27_l1316]
    call rt_check_eq
    # sbb7
    mov rdi, 7
    call sbrd_color_brightness_bucket
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l1317]
    call rt_check_eq
    # scc7
    mov rdi, 7
    call sbrd_color_code
    mov rdi, rax
    mov rsi, 55
    lea rdx, [rip + t27_l1318]
    call rt_check_eq
    # scd7
    mov rdi, 7
    call sbrd_color_is_dark
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1319]
    call rt_check_eq
    # svc8
    mov rdi, 8
    call sbrd_valid_color
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1320]
    call rt_check_eq
    # scr8
    mov rdi, 8
    call sbrd_color_rgb
    mov rdi, rax
    mov rsi, 5592405
    lea rdx, [rip + t27_l1321]
    call rt_check_eq
    # slu8
    mov rdi, 8
    call sbrd_color_luma
    mov rdi, rax
    mov rsi, 85
    lea rdx, [rip + t27_l1322]
    call rt_check_eq
    # sbb8
    mov rdi, 8
    call sbrd_color_brightness_bucket
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1323]
    call rt_check_eq
    # scc8
    mov rdi, 8
    call sbrd_color_code
    mov rdi, rax
    mov rsi, 56
    lea rdx, [rip + t27_l1324]
    call rt_check_eq
    # scd8
    mov rdi, 8
    call sbrd_color_is_dark
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1325]
    call rt_check_eq
    # svc9
    mov rdi, 9
    call sbrd_valid_color
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1326]
    call rt_check_eq
    # scr9
    mov rdi, 9
    call sbrd_color_rgb
    mov rdi, rax
    mov rsi, 5592575
    lea rdx, [rip + t27_l1327]
    call rt_check_eq
    # slu9
    mov rdi, 9
    call sbrd_color_luma
    mov rdi, rax
    mov rsi, 104
    lea rdx, [rip + t27_l1328]
    call rt_check_eq
    # sbb9
    mov rdi, 9
    call sbrd_color_brightness_bucket
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1329]
    call rt_check_eq
    # scc9
    mov rdi, 9
    call sbrd_color_code
    mov rdi, rax
    mov rsi, 57
    lea rdx, [rip + t27_l1330]
    call rt_check_eq
    # scd9
    mov rdi, 9
    call sbrd_color_is_dark
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1331]
    call rt_check_eq
    # svc10
    mov rdi, 10
    call sbrd_valid_color
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1332]
    call rt_check_eq
    # scr10
    mov rdi, 10
    call sbrd_color_rgb
    mov rdi, rax
    mov rsi, 5635925
    lea rdx, [rip + t27_l1333]
    call rt_check_eq
    # slu10
    mov rdi, 10
    call sbrd_color_luma
    mov rdi, rax
    mov rsi, 184
    lea rdx, [rip + t27_l1334]
    call rt_check_eq
    # sbb10
    mov rdi, 10
    call sbrd_color_brightness_bucket
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l1335]
    call rt_check_eq
    # scc10
    mov rdi, 10
    call sbrd_color_code
    mov rdi, rax
    mov rsi, 97
    lea rdx, [rip + t27_l1336]
    call rt_check_eq
    # scd10
    mov rdi, 10
    call sbrd_color_is_dark
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1337]
    call rt_check_eq
    # svc11
    mov rdi, 11
    call sbrd_valid_color
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1338]
    call rt_check_eq
    # scr11
    mov rdi, 11
    call sbrd_color_rgb
    mov rdi, rax
    mov rsi, 5636095
    lea rdx, [rip + t27_l1339]
    call rt_check_eq
    # slu11
    mov rdi, 11
    call sbrd_color_luma
    mov rdi, rax
    mov rsi, 204
    lea rdx, [rip + t27_l1340]
    call rt_check_eq
    # sbb11
    mov rdi, 11
    call sbrd_color_brightness_bucket
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t27_l1341]
    call rt_check_eq
    # scc11
    mov rdi, 11
    call sbrd_color_code
    mov rdi, rax
    mov rsi, 98
    lea rdx, [rip + t27_l1342]
    call rt_check_eq
    # scd11
    mov rdi, 11
    call sbrd_color_is_dark
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1343]
    call rt_check_eq
    # svc12
    mov rdi, 12
    call sbrd_valid_color
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1344]
    call rt_check_eq
    # scr12
    mov rdi, 12
    call sbrd_color_rgb
    mov rdi, rax
    mov rsi, 16733525
    lea rdx, [rip + t27_l1345]
    call rt_check_eq
    # slu12
    mov rdi, 12
    call sbrd_color_luma
    mov rdi, rax
    mov rsi, 135
    lea rdx, [rip + t27_l1346]
    call rt_check_eq
    # sbb12
    mov rdi, 12
    call sbrd_color_brightness_bucket
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l1347]
    call rt_check_eq
    # scc12
    mov rdi, 12
    call sbrd_color_code
    mov rdi, rax
    mov rsi, 99
    lea rdx, [rip + t27_l1348]
    call rt_check_eq
    # scd12
    mov rdi, 12
    call sbrd_color_is_dark
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1349]
    call rt_check_eq
    # svc13
    mov rdi, 13
    call sbrd_valid_color
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1350]
    call rt_check_eq
    # scr13
    mov rdi, 13
    call sbrd_color_rgb
    mov rdi, rax
    mov rsi, 16733695
    lea rdx, [rip + t27_l1351]
    call rt_check_eq
    # slu13
    mov rdi, 13
    call sbrd_color_luma
    mov rdi, rax
    mov rsi, 155
    lea rdx, [rip + t27_l1352]
    call rt_check_eq
    # sbb13
    mov rdi, 13
    call sbrd_color_brightness_bucket
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l1353]
    call rt_check_eq
    # scc13
    mov rdi, 13
    call sbrd_color_code
    mov rdi, rax
    mov rsi, 100
    lea rdx, [rip + t27_l1354]
    call rt_check_eq
    # scd13
    mov rdi, 13
    call sbrd_color_is_dark
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1355]
    call rt_check_eq
    # svc14
    mov rdi, 14
    call sbrd_valid_color
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1356]
    call rt_check_eq
    # scr14
    mov rdi, 14
    call sbrd_color_rgb
    mov rdi, rax
    mov rsi, 16777045
    lea rdx, [rip + t27_l1357]
    call rt_check_eq
    # slu14
    mov rdi, 14
    call sbrd_color_luma
    mov rdi, rax
    mov rsi, 235
    lea rdx, [rip + t27_l1358]
    call rt_check_eq
    # sbb14
    mov rdi, 14
    call sbrd_color_brightness_bucket
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t27_l1359]
    call rt_check_eq
    # scc14
    mov rdi, 14
    call sbrd_color_code
    mov rdi, rax
    mov rsi, 101
    lea rdx, [rip + t27_l1360]
    call rt_check_eq
    # scd14
    mov rdi, 14
    call sbrd_color_is_dark
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1361]
    call rt_check_eq
    # svc15
    mov rdi, 15
    call sbrd_valid_color
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1362]
    call rt_check_eq
    # scr15
    mov rdi, 15
    call sbrd_color_rgb
    mov rdi, rax
    mov rsi, 16777215
    lea rdx, [rip + t27_l1363]
    call rt_check_eq
    # slu15
    mov rdi, 15
    call sbrd_color_luma
    mov rdi, rax
    mov rsi, 255
    lea rdx, [rip + t27_l1364]
    call rt_check_eq
    # sbb15
    mov rdi, 15
    call sbrd_color_brightness_bucket
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t27_l1365]
    call rt_check_eq
    # scc15
    mov rdi, 15
    call sbrd_color_code
    mov rdi, rax
    mov rsi, 102
    lea rdx, [rip + t27_l1366]
    call rt_check_eq
    # scd15
    mov rdi, 15
    call sbrd_color_is_dark
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1367]
    call rt_check_eq
    # svc16
    mov rdi, 16
    call sbrd_valid_color
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1368]
    call rt_check_eq
    # scr16
    mov rdi, 16
    call sbrd_color_rgb
    mov rdi, rax
    mov rsi, 16777215
    lea rdx, [rip + t27_l1369]
    call rt_check_eq
    # slu16
    mov rdi, 16
    call sbrd_color_luma
    mov rdi, rax
    mov rsi, 255
    lea rdx, [rip + t27_l1370]
    call rt_check_eq
    # sbb16
    mov rdi, 16
    call sbrd_color_brightness_bucket
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t27_l1371]
    call rt_check_eq
    # scc16
    mov rdi, 16
    call sbrd_color_code
    mov rdi, rax
    mov rsi, 102
    lea rdx, [rip + t27_l1372]
    call rt_check_eq
    # scd16
    mov rdi, 16
    call sbrd_color_is_dark
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1373]
    call rt_check_eq
    # svc99
    mov rdi, 99
    call sbrd_valid_color
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1374]
    call rt_check_eq
    # scr99
    mov rdi, 99
    call sbrd_color_rgb
    mov rdi, rax
    mov rsi, 16777215
    lea rdx, [rip + t27_l1375]
    call rt_check_eq
    # slu99
    mov rdi, 99
    call sbrd_color_luma
    mov rdi, rax
    mov rsi, 255
    lea rdx, [rip + t27_l1376]
    call rt_check_eq
    # sbb99
    mov rdi, 99
    call sbrd_color_brightness_bucket
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t27_l1377]
    call rt_check_eq
    # scc99
    mov rdi, 99
    call sbrd_color_code
    mov rdi, rax
    mov rsi, 102
    lea rdx, [rip + t27_l1378]
    call rt_check_eq
    # scd99
    mov rdi, 99
    call sbrd_color_is_dark
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1379]
    call rt_check_eq
    # sdsv-1
    mov rdi, -1
    call sbrd_display_slot_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1380]
    call rt_check_eq
    # ssl-1
    mov rdi, -1
    call sbrd_slot_is_list
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1381]
    call rt_check_eq
    # sss-1
    mov rdi, -1
    call sbrd_slot_is_sidebar
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1382]
    call rt_check_eq
    # ssb-1
    mov rdi, -1
    call sbrd_slot_is_below_name
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1383]
    call rt_check_eq
    # sdi-1
    mov rdi, -1
    call sbrd_display_slot_index
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t27_l1384]
    call rt_check_eq
    # srsi-1_0
    mov rdi, -1
    mov rsi, 0
    call sbrd_should_render_sidebar
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1385]
    call rt_check_eq
    # srli-1_0
    mov rdi, -1
    mov rsi, 0
    call sbrd_should_render_list
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1386]
    call rt_check_eq
    # srbi-1_0
    mov rdi, -1
    mov rsi, 0
    call sbrd_should_render_below_name
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1387]
    call rt_check_eq
    # srsi-1_1
    mov rdi, -1
    mov rsi, 1
    call sbrd_should_render_sidebar
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1388]
    call rt_check_eq
    # srli-1_1
    mov rdi, -1
    mov rsi, 1
    call sbrd_should_render_list
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1389]
    call rt_check_eq
    # srbi-1_1
    mov rdi, -1
    mov rsi, 1
    call sbrd_should_render_below_name
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1390]
    call rt_check_eq
    # sdsv0
    mov rdi, 0
    call sbrd_display_slot_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1391]
    call rt_check_eq
    # ssl0
    mov rdi, 0
    call sbrd_slot_is_list
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1392]
    call rt_check_eq
    # sss0
    mov rdi, 0
    call sbrd_slot_is_sidebar
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1393]
    call rt_check_eq
    # ssb0
    mov rdi, 0
    call sbrd_slot_is_below_name
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1394]
    call rt_check_eq
    # sdi0
    mov rdi, 0
    call sbrd_display_slot_index
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1395]
    call rt_check_eq
    # srsi0_0
    mov rdi, 0
    mov rsi, 0
    call sbrd_should_render_sidebar
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1396]
    call rt_check_eq
    # srli0_0
    mov rdi, 0
    mov rsi, 0
    call sbrd_should_render_list
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1397]
    call rt_check_eq
    # srbi0_0
    mov rdi, 0
    mov rsi, 0
    call sbrd_should_render_below_name
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1398]
    call rt_check_eq
    # srsi0_1
    mov rdi, 0
    mov rsi, 1
    call sbrd_should_render_sidebar
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1399]
    call rt_check_eq
    # srli0_1
    mov rdi, 0
    mov rsi, 1
    call sbrd_should_render_list
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1400]
    call rt_check_eq
    # srbi0_1
    mov rdi, 0
    mov rsi, 1
    call sbrd_should_render_below_name
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1401]
    call rt_check_eq
    # sdsv1
    mov rdi, 1
    call sbrd_display_slot_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1402]
    call rt_check_eq
    # ssl1
    mov rdi, 1
    call sbrd_slot_is_list
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1403]
    call rt_check_eq
    # sss1
    mov rdi, 1
    call sbrd_slot_is_sidebar
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1404]
    call rt_check_eq
    # ssb1
    mov rdi, 1
    call sbrd_slot_is_below_name
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1405]
    call rt_check_eq
    # sdi1
    mov rdi, 1
    call sbrd_display_slot_index
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1406]
    call rt_check_eq
    # srsi1_0
    mov rdi, 1
    mov rsi, 0
    call sbrd_should_render_sidebar
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1407]
    call rt_check_eq
    # srli1_0
    mov rdi, 1
    mov rsi, 0
    call sbrd_should_render_list
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1408]
    call rt_check_eq
    # srbi1_0
    mov rdi, 1
    mov rsi, 0
    call sbrd_should_render_below_name
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1409]
    call rt_check_eq
    # srsi1_1
    mov rdi, 1
    mov rsi, 1
    call sbrd_should_render_sidebar
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1410]
    call rt_check_eq
    # srli1_1
    mov rdi, 1
    mov rsi, 1
    call sbrd_should_render_list
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1411]
    call rt_check_eq
    # srbi1_1
    mov rdi, 1
    mov rsi, 1
    call sbrd_should_render_below_name
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1412]
    call rt_check_eq
    # sdsv2
    mov rdi, 2
    call sbrd_display_slot_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1413]
    call rt_check_eq
    # ssl2
    mov rdi, 2
    call sbrd_slot_is_list
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1414]
    call rt_check_eq
    # sss2
    mov rdi, 2
    call sbrd_slot_is_sidebar
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1415]
    call rt_check_eq
    # ssb2
    mov rdi, 2
    call sbrd_slot_is_below_name
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1416]
    call rt_check_eq
    # sdi2
    mov rdi, 2
    call sbrd_display_slot_index
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l1417]
    call rt_check_eq
    # srsi2_0
    mov rdi, 2
    mov rsi, 0
    call sbrd_should_render_sidebar
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1418]
    call rt_check_eq
    # srli2_0
    mov rdi, 2
    mov rsi, 0
    call sbrd_should_render_list
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1419]
    call rt_check_eq
    # srbi2_0
    mov rdi, 2
    mov rsi, 0
    call sbrd_should_render_below_name
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1420]
    call rt_check_eq
    # srsi2_1
    mov rdi, 2
    mov rsi, 1
    call sbrd_should_render_sidebar
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1421]
    call rt_check_eq
    # srli2_1
    mov rdi, 2
    mov rsi, 1
    call sbrd_should_render_list
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1422]
    call rt_check_eq
    # srbi2_1
    mov rdi, 2
    mov rsi, 1
    call sbrd_should_render_below_name
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1423]
    call rt_check_eq
    # sdsv3
    mov rdi, 3
    call sbrd_display_slot_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1424]
    call rt_check_eq
    # ssl3
    mov rdi, 3
    call sbrd_slot_is_list
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1425]
    call rt_check_eq
    # sss3
    mov rdi, 3
    call sbrd_slot_is_sidebar
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1426]
    call rt_check_eq
    # ssb3
    mov rdi, 3
    call sbrd_slot_is_below_name
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1427]
    call rt_check_eq
    # sdi3
    mov rdi, 3
    call sbrd_display_slot_index
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t27_l1428]
    call rt_check_eq
    # srsi3_0
    mov rdi, 3
    mov rsi, 0
    call sbrd_should_render_sidebar
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1429]
    call rt_check_eq
    # srli3_0
    mov rdi, 3
    mov rsi, 0
    call sbrd_should_render_list
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1430]
    call rt_check_eq
    # srbi3_0
    mov rdi, 3
    mov rsi, 0
    call sbrd_should_render_below_name
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1431]
    call rt_check_eq
    # srsi3_1
    mov rdi, 3
    mov rsi, 1
    call sbrd_should_render_sidebar
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1432]
    call rt_check_eq
    # srli3_1
    mov rdi, 3
    mov rsi, 1
    call sbrd_should_render_list
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1433]
    call rt_check_eq
    # srbi3_1
    mov rdi, 3
    mov rsi, 1
    call sbrd_should_render_below_name
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1434]
    call rt_check_eq
    # socv-1
    mov rdi, -1
    call sbrd_objective_criteria_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1435]
    call rt_check_eq
    # scid-1
    mov rdi, -1
    call sbrd_criteria_is_dummy
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1436]
    call rt_check_eq
    # scit-1
    mov rdi, -1
    call sbrd_criteria_is_trigger
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1437]
    call rt_check_eq
    # scau-1
    mov rdi, -1
    call sbrd_criteria_auto_updated
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1438]
    call rt_check_eq
    # scdv-1
    mov rdi, -1
    call sbrd_criteria_default_value
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1439]
    call rt_check_eq
    # sop-1
    mov rdi, -1
    call sbrd_objective_priority
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t27_l1440]
    call rt_check_eq
    # socv0
    mov rdi, 0
    call sbrd_objective_criteria_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1441]
    call rt_check_eq
    # scid0
    mov rdi, 0
    call sbrd_criteria_is_dummy
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1442]
    call rt_check_eq
    # scit0
    mov rdi, 0
    call sbrd_criteria_is_trigger
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1443]
    call rt_check_eq
    # scau0
    mov rdi, 0
    call sbrd_criteria_auto_updated
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1444]
    call rt_check_eq
    # scdv0
    mov rdi, 0
    call sbrd_criteria_default_value
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1445]
    call rt_check_eq
    # sop0
    mov rdi, 0
    call sbrd_objective_priority
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1446]
    call rt_check_eq
    # socv1
    mov rdi, 1
    call sbrd_objective_criteria_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1447]
    call rt_check_eq
    # scid1
    mov rdi, 1
    call sbrd_criteria_is_dummy
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1448]
    call rt_check_eq
    # scit1
    mov rdi, 1
    call sbrd_criteria_is_trigger
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1449]
    call rt_check_eq
    # scau1
    mov rdi, 1
    call sbrd_criteria_auto_updated
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1450]
    call rt_check_eq
    # scdv1
    mov rdi, 1
    call sbrd_criteria_default_value
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1451]
    call rt_check_eq
    # sop1
    mov rdi, 1
    call sbrd_objective_priority
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1452]
    call rt_check_eq
    # socv2
    mov rdi, 2
    call sbrd_objective_criteria_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1453]
    call rt_check_eq
    # scid2
    mov rdi, 2
    call sbrd_criteria_is_dummy
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1454]
    call rt_check_eq
    # scit2
    mov rdi, 2
    call sbrd_criteria_is_trigger
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1455]
    call rt_check_eq
    # scau2
    mov rdi, 2
    call sbrd_criteria_auto_updated
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1456]
    call rt_check_eq
    # scdv2
    mov rdi, 2
    call sbrd_criteria_default_value
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1457]
    call rt_check_eq
    # sop2
    mov rdi, 2
    call sbrd_objective_priority
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1458]
    call rt_check_eq
    # socv3
    mov rdi, 3
    call sbrd_objective_criteria_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1459]
    call rt_check_eq
    # scid3
    mov rdi, 3
    call sbrd_criteria_is_dummy
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1460]
    call rt_check_eq
    # scit3
    mov rdi, 3
    call sbrd_criteria_is_trigger
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1461]
    call rt_check_eq
    # scau3
    mov rdi, 3
    call sbrd_criteria_auto_updated
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1462]
    call rt_check_eq
    # scdv3
    mov rdi, 3
    call sbrd_criteria_default_value
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1463]
    call rt_check_eq
    # sop3
    mov rdi, 3
    call sbrd_objective_priority
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1464]
    call rt_check_eq
    # socv4
    mov rdi, 4
    call sbrd_objective_criteria_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1465]
    call rt_check_eq
    # scid4
    mov rdi, 4
    call sbrd_criteria_is_dummy
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1466]
    call rt_check_eq
    # scit4
    mov rdi, 4
    call sbrd_criteria_is_trigger
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1467]
    call rt_check_eq
    # scau4
    mov rdi, 4
    call sbrd_criteria_auto_updated
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1468]
    call rt_check_eq
    # scdv4
    mov rdi, 4
    call sbrd_criteria_default_value
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t27_l1469]
    call rt_check_eq
    # sop4
    mov rdi, 4
    call sbrd_objective_priority
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l1470]
    call rt_check_eq
    # socv5
    mov rdi, 5
    call sbrd_objective_criteria_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1471]
    call rt_check_eq
    # scid5
    mov rdi, 5
    call sbrd_criteria_is_dummy
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1472]
    call rt_check_eq
    # scit5
    mov rdi, 5
    call sbrd_criteria_is_trigger
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1473]
    call rt_check_eq
    # scau5
    mov rdi, 5
    call sbrd_criteria_auto_updated
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1474]
    call rt_check_eq
    # scdv5
    mov rdi, 5
    call sbrd_criteria_default_value
    mov rdi, rax
    mov rsi, 20
    lea rdx, [rip + t27_l1475]
    call rt_check_eq
    # sop5
    mov rdi, 5
    call sbrd_objective_priority
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l1476]
    call rt_check_eq
    # socv6
    mov rdi, 6
    call sbrd_objective_criteria_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1477]
    call rt_check_eq
    # scid6
    mov rdi, 6
    call sbrd_criteria_is_dummy
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1478]
    call rt_check_eq
    # scit6
    mov rdi, 6
    call sbrd_criteria_is_trigger
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1479]
    call rt_check_eq
    # scau6
    mov rdi, 6
    call sbrd_criteria_auto_updated
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1480]
    call rt_check_eq
    # scdv6
    mov rdi, 6
    call sbrd_criteria_default_value
    mov rdi, rax
    mov rsi, 300
    lea rdx, [rip + t27_l1481]
    call rt_check_eq
    # sop6
    mov rdi, 6
    call sbrd_objective_priority
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l1482]
    call rt_check_eq
    # socv7
    mov rdi, 7
    call sbrd_objective_criteria_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1483]
    call rt_check_eq
    # scid7
    mov rdi, 7
    call sbrd_criteria_is_dummy
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1484]
    call rt_check_eq
    # scit7
    mov rdi, 7
    call sbrd_criteria_is_trigger
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1485]
    call rt_check_eq
    # scau7
    mov rdi, 7
    call sbrd_criteria_auto_updated
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1486]
    call rt_check_eq
    # scdv7
    mov rdi, 7
    call sbrd_criteria_default_value
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1487]
    call rt_check_eq
    # sop7
    mov rdi, 7
    call sbrd_objective_priority
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l1488]
    call rt_check_eq
    # socv8
    mov rdi, 8
    call sbrd_objective_criteria_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1489]
    call rt_check_eq
    # scid8
    mov rdi, 8
    call sbrd_criteria_is_dummy
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1490]
    call rt_check_eq
    # scit8
    mov rdi, 8
    call sbrd_criteria_is_trigger
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1491]
    call rt_check_eq
    # scau8
    mov rdi, 8
    call sbrd_criteria_auto_updated
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1492]
    call rt_check_eq
    # scdv8
    mov rdi, 8
    call sbrd_criteria_default_value
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1493]
    call rt_check_eq
    # sop8
    mov rdi, 8
    call sbrd_objective_priority
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l1494]
    call rt_check_eq
    # socv9
    mov rdi, 9
    call sbrd_objective_criteria_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1495]
    call rt_check_eq
    # scid9
    mov rdi, 9
    call sbrd_criteria_is_dummy
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1496]
    call rt_check_eq
    # scit9
    mov rdi, 9
    call sbrd_criteria_is_trigger
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1497]
    call rt_check_eq
    # scau9
    mov rdi, 9
    call sbrd_criteria_auto_updated
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1498]
    call rt_check_eq
    # scdv9
    mov rdi, 9
    call sbrd_criteria_default_value
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1499]
    call rt_check_eq
    # sop9
    mov rdi, 9
    call sbrd_objective_priority
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l1500]
    call rt_check_eq
    # socv10
    mov rdi, 10
    call sbrd_objective_criteria_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1501]
    call rt_check_eq
    # scid10
    mov rdi, 10
    call sbrd_criteria_is_dummy
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1502]
    call rt_check_eq
    # scit10
    mov rdi, 10
    call sbrd_criteria_is_trigger
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1503]
    call rt_check_eq
    # scau10
    mov rdi, 10
    call sbrd_criteria_auto_updated
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1504]
    call rt_check_eq
    # scdv10
    mov rdi, 10
    call sbrd_criteria_default_value
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1505]
    call rt_check_eq
    # sop10
    mov rdi, 10
    call sbrd_objective_priority
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1506]
    call rt_check_eq
    # socv11
    mov rdi, 11
    call sbrd_objective_criteria_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1507]
    call rt_check_eq
    # scid11
    mov rdi, 11
    call sbrd_criteria_is_dummy
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1508]
    call rt_check_eq
    # scit11
    mov rdi, 11
    call sbrd_criteria_is_trigger
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1509]
    call rt_check_eq
    # scau11
    mov rdi, 11
    call sbrd_criteria_auto_updated
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1510]
    call rt_check_eq
    # scdv11
    mov rdi, 11
    call sbrd_criteria_default_value
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1511]
    call rt_check_eq
    # sop11
    mov rdi, 11
    call sbrd_objective_priority
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t27_l1512]
    call rt_check_eq
    # strv-1
    mov rdi, -1
    call sbrd_render_type_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1513]
    call rt_check_eq
    # strv0
    mov rdi, 0
    call sbrd_render_type_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1514]
    call rt_check_eq
    # strv1
    mov rdi, 1
    call sbrd_render_type_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1515]
    call rt_check_eq
    # strv2
    mov rdi, 2
    call sbrd_render_type_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1516]
    call rt_check_eq
    # strv3
    mov rdi, 3
    call sbrd_render_type_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1517]
    call rt_check_eq
    # shf5_10
    mov rdi, 5
    mov rsi, 10
    call sbrd_hearts_from_score
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t27_l1518]
    call rt_check_eq
    # shf0_10
    mov rdi, 0
    mov rsi, 10
    call sbrd_hearts_from_score
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1519]
    call rt_check_eq
    # shf-1_10
    mov rdi, -1
    mov rsi, 10
    call sbrd_hearts_from_score
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1520]
    call rt_check_eq
    # shf15_10
    mov rdi, 15
    mov rsi, 10
    call sbrd_hearts_from_score
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l1521]
    call rt_check_eq
    # shf5_0
    mov rdi, 5
    mov rsi, 0
    call sbrd_hearts_from_score
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1522]
    call rt_check_eq
    # shf10_10
    mov rdi, 10
    mov rsi, 10
    call sbrd_hearts_from_score
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l1523]
    call rt_check_eq
    # shf3_4
    mov rdi, 3
    mov rsi, 4
    call sbrd_hearts_from_score
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t27_l1524]
    call rt_check_eq
    # shc0_10
    mov rdi, 0
    mov rsi, 10
    call sbrd_heart_color
    mov rdi, rax
    mov rsi, 5592405
    lea rdx, [rip + t27_l1525]
    call rt_check_eq
    # shc-5_10
    mov rdi, -5
    mov rsi, 10
    call sbrd_heart_color
    mov rdi, rax
    mov rsi, 5592405
    lea rdx, [rip + t27_l1526]
    call rt_check_eq
    # shc10_10
    mov rdi, 10
    mov rsi, 10
    call sbrd_heart_color
    mov rdi, rax
    mov rsi, 5635925
    lea rdx, [rip + t27_l1527]
    call rt_check_eq
    # shc6_10
    mov rdi, 6
    mov rsi, 10
    call sbrd_heart_color
    mov rdi, rax
    mov rsi, 5635925
    lea rdx, [rip + t27_l1528]
    call rt_check_eq
    # shc5_10
    mov rdi, 5
    mov rsi, 10
    call sbrd_heart_color
    mov rdi, rax
    mov rsi, 16777045
    lea rdx, [rip + t27_l1529]
    call rt_check_eq
    # shc3_10
    mov rdi, 3
    mov rsi, 10
    call sbrd_heart_color
    mov rdi, rax
    mov rsi, 16777045
    lea rdx, [rip + t27_l1530]
    call rt_check_eq
    # shc2_10
    mov rdi, 2
    mov rsi, 10
    call sbrd_heart_color
    mov rdi, rax
    mov rsi, 16733525
    lea rdx, [rip + t27_l1531]
    call rt_check_eq
    # shc8_0
    mov rdi, 8
    mov rsi, 0
    call sbrd_heart_color
    mov rdi, rax
    mov rsi, 16777215
    lea rdx, [rip + t27_l1532]
    call rt_check_eq
    # shc1_3
    mov rdi, 1
    mov rsi, 3
    call sbrd_heart_color
    mov rdi, rax
    mov rsi, 16777045
    lea rdx, [rip + t27_l1533]
    call rt_check_eq
    # shc1_4
    mov rdi, 1
    mov rsi, 4
    call sbrd_heart_color
    mov rdi, rax
    mov rsi, 16733525
    lea rdx, [rip + t27_l1534]
    call rt_check_eq
    # sc320
    mov rdi, 0
    call sbrd_clamp32
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1535]
    call rt_check_eq
    # sc322147483647
    mov rdi, 2147483647
    call sbrd_clamp32
    mov rdi, rax
    mov rsi, 2147483647
    lea rdx, [rip + t27_l1536]
    call rt_check_eq
    # sc322147483648
    mov rdi, 2147483648
    call sbrd_clamp32
    mov rdi, rax
    mov rsi, 2147483647
    lea rdx, [rip + t27_l1537]
    call rt_check_eq
    # sc32-2147483648
    mov rdi, -2147483648
    call sbrd_clamp32
    mov rdi, rax
    mov rsi, -2147483648
    lea rdx, [rip + t27_l1538]
    call rt_check_eq
    # sc32-2147483649
    mov rdi, -2147483649
    call sbrd_clamp32
    mov rdi, rax
    mov rsi, -2147483648
    lea rdx, [rip + t27_l1539]
    call rt_check_eq
    # sc324611686018427387904
    mov rdi, 4611686018427387904
    call sbrd_clamp32
    mov rdi, rax
    mov rsi, 2147483647
    lea rdx, [rip + t27_l1540]
    call rt_check_eq
    # sc32-4611686018427387904
    mov rdi, -4611686018427387904
    call sbrd_clamp32
    mov rdi, rax
    mov rsi, -2147483648
    lea rdx, [rip + t27_l1541]
    call rt_check_eq
    # sc32-5
    mov rdi, -5
    call sbrd_clamp32
    mov rdi, rax
    mov rsi, -5
    lea rdx, [rip + t27_l1542]
    call rt_check_eq
    # sc325
    mov rdi, 5
    call sbrd_clamp32
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t27_l1543]
    call rt_check_eq
    # sas10_20
    mov rdi, 10
    mov rsi, 20
    call sbrd_score_add_sat
    mov rdi, rax
    mov rsi, 30
    lea rdx, [rip + t27_l1544]
    call rt_check_eq
    # sas2147483640_10
    mov rdi, 2147483640
    mov rsi, 10
    call sbrd_score_add_sat
    mov rdi, rax
    mov rsi, 2147483647
    lea rdx, [rip + t27_l1545]
    call rt_check_eq
    # sas-2147483640_-20
    mov rdi, -2147483640
    mov rsi, -20
    call sbrd_score_add_sat
    mov rdi, rax
    mov rsi, -2147483648
    lea rdx, [rip + t27_l1546]
    call rt_check_eq
    # sas0_0
    mov rdi, 0
    mov rsi, 0
    call sbrd_score_add_sat
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1547]
    call rt_check_eq
    # sas-10_5
    mov rdi, -10
    mov rsi, 5
    call sbrd_score_add_sat
    mov rdi, rax
    mov rsi, -5
    lea rdx, [rip + t27_l1548]
    call rt_check_eq
    # sas2147483647_0
    mov rdi, 2147483647
    mov rsi, 0
    call sbrd_score_add_sat
    mov rdi, rax
    mov rsi, 2147483647
    lea rdx, [rip + t27_l1549]
    call rt_check_eq
    # sas-2147483648_-1
    mov rdi, -2147483648
    mov rsi, -1
    call sbrd_score_add_sat
    mov rdi, rax
    mov rsi, -2147483648
    lea rdx, [rip + t27_l1550]
    call rt_check_eq
    # sas2147483647_1
    mov rdi, 2147483647
    mov rsi, 1
    call sbrd_score_add_sat
    mov rdi, rax
    mov rsi, 2147483647
    lea rdx, [rip + t27_l1551]
    call rt_check_eq
    # sss10_3
    mov rdi, 10
    mov rsi, 3
    call sbrd_score_sub_sat
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t27_l1552]
    call rt_check_eq
    # sss-2147483640_20
    mov rdi, -2147483640
    mov rsi, 20
    call sbrd_score_sub_sat
    mov rdi, rax
    mov rsi, -2147483648
    lea rdx, [rip + t27_l1553]
    call rt_check_eq
    # sss2147483640_-20
    mov rdi, 2147483640
    mov rsi, -20
    call sbrd_score_sub_sat
    mov rdi, rax
    mov rsi, 2147483647
    lea rdx, [rip + t27_l1554]
    call rt_check_eq
    # sss0_0
    mov rdi, 0
    mov rsi, 0
    call sbrd_score_sub_sat
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1555]
    call rt_check_eq
    # sss-2147483648_0
    mov rdi, -2147483648
    mov rsi, 0
    call sbrd_score_sub_sat
    mov rdi, rax
    mov rsi, -2147483648
    lea rdx, [rip + t27_l1556]
    call rt_check_eq
    # sss2147483647_-1
    mov rdi, 2147483647
    mov rsi, -1
    call sbrd_score_sub_sat
    mov rdi, rax
    mov rsi, 2147483647
    lea rdx, [rip + t27_l1557]
    call rt_check_eq
    # sss-10_20
    mov rdi, -10
    mov rsi, 20
    call sbrd_score_sub_sat
    mov rdi, rax
    mov rsi, -30
    lea rdx, [rip + t27_l1558]
    call rt_check_eq
    # ssov-1
    mov rdi, -1
    call sbrd_sort_order_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1559]
    call rt_check_eq
    # ssov0
    mov rdi, 0
    call sbrd_sort_order_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1560]
    call rt_check_eq
    # ssov1
    mov rdi, 1
    call sbrd_sort_order_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1561]
    call rt_check_eq
    # ssov2
    mov rdi, 2
    call sbrd_sort_order_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1562]
    call rt_check_eq
    # sso
    call sbrd_default_sort_order
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1563]
    call rt_check_eq
    # scmp0_1_2
    mov rdi, 0
    mov rsi, 1
    mov rdx, 2
    call sbrd_sort_compare
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t27_l1564]
    call rt_check_eq
    # scmp0_2_1
    mov rdi, 0
    mov rsi, 2
    mov rdx, 1
    call sbrd_sort_compare
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1565]
    call rt_check_eq
    # scmp0_5_5
    mov rdi, 0
    mov rsi, 5
    mov rdx, 5
    call sbrd_sort_compare
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1566]
    call rt_check_eq
    # scmp1_1_2
    mov rdi, 1
    mov rsi, 1
    mov rdx, 2
    call sbrd_sort_compare
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1567]
    call rt_check_eq
    # scmp1_2_1
    mov rdi, 1
    mov rsi, 2
    mov rdx, 1
    call sbrd_sort_compare
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t27_l1568]
    call rt_check_eq
    # scmp1_5_5
    mov rdi, 1
    mov rsi, 5
    mov rdx, 5
    call sbrd_sort_compare
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1569]
    call rt_check_eq
    # scmp0_-5_-2
    mov rdi, 0
    mov rsi, -5
    mov rdx, -2
    call sbrd_sort_compare
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t27_l1570]
    call rt_check_eq
    # scmp1_-5_-2
    mov rdi, 1
    mov rsi, -5
    mov rdx, -2
    call sbrd_sort_compare
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1571]
    call rt_check_eq
    # scmp5_1_2
    mov rdi, 5
    mov rsi, 1
    mov rdx, 2
    call sbrd_sort_compare
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1572]
    call rt_check_eq
    # scmp0_-2_-5
    mov rdi, 0
    mov rsi, -2
    mov rdx, -5
    call sbrd_sort_compare
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1573]
    call rt_check_eq
    # scmp1_7_3
    mov rdi, 1
    mov rsi, 7
    mov rdx, 3
    call sbrd_sort_compare
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t27_l1574]
    call rt_check_eq
    # ssid-1
    mov rdi, -1
    call sbrd_sort_is_descending
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1575]
    call rt_check_eq
    # ssid0
    mov rdi, 0
    call sbrd_sort_is_descending
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1576]
    call rt_check_eq
    # ssid1
    mov rdi, 1
    call sbrd_sort_is_descending
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1577]
    call rt_check_eq
    # ssid2
    mov rdi, 2
    call sbrd_sort_is_descending
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1578]
    call rt_check_eq
    # sia1_10_5
    mov rdi, 1
    mov rsi, 10
    mov rdx, 5
    call sbrd_insert_after
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1579]
    call rt_check_eq
    # sia1_5_10
    mov rdi, 1
    mov rsi, 5
    mov rdx, 10
    call sbrd_insert_after
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1580]
    call rt_check_eq
    # sia1_5_5
    mov rdi, 1
    mov rsi, 5
    mov rdx, 5
    call sbrd_insert_after
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1581]
    call rt_check_eq
    # sia0_5_10
    mov rdi, 0
    mov rsi, 5
    mov rdx, 10
    call sbrd_insert_after
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1582]
    call rt_check_eq
    # sia0_10_5
    mov rdi, 0
    mov rsi, 10
    mov rdx, 5
    call sbrd_insert_after
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1583]
    call rt_check_eq
    # sia0_5_5
    mov rdi, 0
    mov rsi, 5
    mov rdx, 5
    call sbrd_insert_after
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1584]
    call rt_check_eq
    # sia-1_1_2
    mov rdi, -1
    mov rsi, 1
    mov rdx, 2
    call sbrd_insert_after
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1585]
    call rt_check_eq
    # sscap-1
    mov rdi, -1
    call sbrd_sidebar_capacity
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1586]
    call rt_check_eq
    # sscap0
    mov rdi, 0
    call sbrd_sidebar_capacity
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1587]
    call rt_check_eq
    # sscap10
    mov rdi, 10
    call sbrd_sidebar_capacity
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l1588]
    call rt_check_eq
    # sscap15
    mov rdi, 15
    call sbrd_sidebar_capacity
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t27_l1589]
    call rt_check_eq
    # sscap16
    mov rdi, 16
    call sbrd_sidebar_capacity
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t27_l1590]
    call rt_check_eq
    # sscap99
    mov rdi, 99
    call sbrd_sidebar_capacity
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t27_l1591]
    call rt_check_eq
    # ssln-1
    mov rdi, -1
    call sbrd_sidebar_line_number
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1592]
    call rt_check_eq
    # ssln0
    mov rdi, 0
    call sbrd_sidebar_line_number
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1593]
    call rt_check_eq
    # ssln14
    mov rdi, 14
    call sbrd_sidebar_line_number
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t27_l1594]
    call rt_check_eq
    # ssln15
    mov rdi, 15
    call sbrd_sidebar_line_number
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t27_l1595]
    call rt_check_eq
    # ssln99
    mov rdi, 99
    call sbrd_sidebar_line_number
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t27_l1596]
    call rt_check_eq
    # ssrn0_10
    mov rdi, 0
    mov rsi, 10
    call sbrd_sidebar_red_number
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l1597]
    call rt_check_eq
    # ssrn9_10
    mov rdi, 9
    mov rsi, 10
    call sbrd_sidebar_red_number
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1598]
    call rt_check_eq
    # ssrn10_10
    mov rdi, 10
    mov rsi, 10
    call sbrd_sidebar_red_number
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1599]
    call rt_check_eq
    # ssrn-1_10
    mov rdi, -1
    mov rsi, 10
    call sbrd_sidebar_red_number
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l1600]
    call rt_check_eq
    # ssrn0_0
    mov rdi, 0
    mov rsi, 0
    call sbrd_sidebar_red_number
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1601]
    call rt_check_eq
    # ssrn3_15
    mov rdi, 3
    mov rsi, 15
    call sbrd_sidebar_red_number
    mov rdi, rax
    mov rsi, 12
    lea rdx, [rip + t27_l1602]
    call rt_check_eq
    # ssrn15_15
    mov rdi, 15
    mov rsi, 15
    call sbrd_sidebar_red_number
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1603]
    call rt_check_eq
    # ssrn-2_5
    mov rdi, -2
    mov rsi, 5
    call sbrd_sidebar_red_number
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t27_l1604]
    call rt_check_eq
    # sdg0
    mov rdi, 0
    call sbrd_number_digits
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1605]
    call rt_check_eq
    # sdg5
    mov rdi, 5
    call sbrd_number_digits
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1606]
    call rt_check_eq
    # sdg9
    mov rdi, 9
    call sbrd_number_digits
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1607]
    call rt_check_eq
    # sdg10
    mov rdi, 10
    call sbrd_number_digits
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l1608]
    call rt_check_eq
    # sdg99
    mov rdi, 99
    call sbrd_number_digits
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l1609]
    call rt_check_eq
    # sdg100
    mov rdi, 100
    call sbrd_number_digits
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t27_l1610]
    call rt_check_eq
    # sdg-5
    mov rdi, -5
    call sbrd_number_digits
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l1611]
    call rt_check_eq
    # sdg-100
    mov rdi, -100
    call sbrd_number_digits
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t27_l1612]
    call rt_check_eq
    # sdg12345
    mov rdi, 12345
    call sbrd_number_digits
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t27_l1613]
    call rt_check_eq
    # sdg-1
    mov rdi, -1
    call sbrd_number_digits
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l1614]
    call rt_check_eq
    # sdg-10
    mov rdi, -10
    call sbrd_number_digits
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t27_l1615]
    call rt_check_eq
    # sdg2147483647
    mov rdi, 2147483647
    call sbrd_number_digits
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l1616]
    call rt_check_eq
    # ssw2_5_3_7
    mov rdi, 2
    mov rsi, 5
    mov rdx, 3
    mov rcx, 7
    call sbrd_sidebar_line_width
    mov rdi, rax
    mov rsi, 66
    lea rdx, [rip + t27_l1617]
    call rt_check_eq
    # ssw0_0_0_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    mov rcx, 0
    call sbrd_sidebar_line_width
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t27_l1618]
    call rt_check_eq
    # ssw2_5_3_100
    mov rdi, 2
    mov rsi, 5
    mov rdx, 3
    mov rcx, 100
    call sbrd_sidebar_line_width
    mov rdi, rax
    mov rsi, 78
    lea rdx, [rip + t27_l1619]
    call rt_check_eq
    # ssw-1_-2_-3_-5
    mov rdi, -1
    mov rsi, -2
    mov rdx, -3
    mov rcx, -5
    call sbrd_sidebar_line_width
    mov rdi, rax
    mov rsi, 12
    lea rdx, [rip + t27_l1620]
    call rt_check_eq
    # ssw1_1_1_-100
    mov rdi, 1
    mov rsi, 1
    mov rdx, 1
    mov rcx, -100
    call sbrd_sidebar_line_width
    mov rdi, rax
    mov rsi, 42
    lea rdx, [rip + t27_l1621]
    call rt_check_eq
    # snlo5_10
    mov rdi, 5
    mov rsi, 10
    call sbrd_name_length_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1622]
    call rt_check_eq
    # snlo10_10
    mov rdi, 10
    mov rsi, 10
    call sbrd_name_length_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1623]
    call rt_check_eq
    # snlo11_10
    mov rdi, 11
    mov rsi, 10
    call sbrd_name_length_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1624]
    call rt_check_eq
    # snlo-1_10
    mov rdi, -1
    mov rsi, 10
    call sbrd_name_length_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1625]
    call rt_check_eq
    # snlo5_-1
    mov rdi, 5
    mov rsi, -1
    call sbrd_name_length_ok
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1626]
    call rt_check_eq
    # snlo0_0
    mov rdi, 0
    mov rsi, 0
    call sbrd_name_length_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1627]
    call rt_check_eq
    # snlo5_5
    mov rdi, 5
    mov rsi, 5
    call sbrd_name_length_ok
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1628]
    call rt_check_eq
    # scln5_10
    mov rdi, 5
    mov rsi, 10
    call sbrd_clamp_name_length
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t27_l1629]
    call rt_check_eq
    # scln15_10
    mov rdi, 15
    mov rsi, 10
    call sbrd_clamp_name_length
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l1630]
    call rt_check_eq
    # scln-1_10
    mov rdi, -1
    mov rsi, 10
    call sbrd_clamp_name_length
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1631]
    call rt_check_eq
    # scln5_-1
    mov rdi, 5
    mov rsi, -1
    call sbrd_clamp_name_length
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1632]
    call rt_check_eq
    # scln10_10
    mov rdi, 10
    mov rsi, 10
    call sbrd_clamp_name_length
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l1633]
    call rt_check_eq
    # scln0_0
    mov rdi, 0
    mov rsi, 0
    call sbrd_clamp_name_length
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1634]
    call rt_check_eq
    # scrv-1
    mov rdi, -1
    call sbrd_collision_rule_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1635]
    call rt_check_eq
    # scrv0
    mov rdi, 0
    call sbrd_collision_rule_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1636]
    call rt_check_eq
    # scrv1
    mov rdi, 1
    call sbrd_collision_rule_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1637]
    call rt_check_eq
    # scrv2
    mov rdi, 2
    call sbrd_collision_rule_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1638]
    call rt_check_eq
    # scrv3
    mov rdi, 3
    call sbrd_collision_rule_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1639]
    call rt_check_eq
    # scrv4
    mov rdi, 4
    call sbrd_collision_rule_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1640]
    call rt_check_eq
    # scp0_0_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    call sbrd_collision_push
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1641]
    call rt_check_eq
    # scfs0_0
    mov rdi, 0
    mov rsi, 0
    call sbrd_can_see_friendly_invisibles
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1642]
    call rt_check_eq
    # sntv0_0
    mov rdi, 0
    mov rsi, 0
    call sbrd_name_tag_visible
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1643]
    call rt_check_eq
    # sdmv0_0
    mov rdi, 0
    mov rsi, 0
    call sbrd_death_message_visible
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1644]
    call rt_check_eq
    # spv0_0
    mov rdi, 0
    mov rsi, 0
    call sbrd_prefix_visible
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1645]
    call rt_check_eq
    # scp0_0_1
    mov rdi, 0
    mov rsi, 0
    mov rdx, 1
    call sbrd_collision_push
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1646]
    call rt_check_eq
    # scfs0_0
    mov rdi, 0
    mov rsi, 0
    call sbrd_can_see_friendly_invisibles
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1647]
    call rt_check_eq
    # sntv0_0
    mov rdi, 0
    mov rsi, 0
    call sbrd_name_tag_visible
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1648]
    call rt_check_eq
    # sdmv0_0
    mov rdi, 0
    mov rsi, 0
    call sbrd_death_message_visible
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1649]
    call rt_check_eq
    # spv0_0
    mov rdi, 0
    mov rsi, 0
    call sbrd_prefix_visible
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1650]
    call rt_check_eq
    # scp0_1_0
    mov rdi, 0
    mov rsi, 1
    mov rdx, 0
    call sbrd_collision_push
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1651]
    call rt_check_eq
    # scfs0_1
    mov rdi, 0
    mov rsi, 1
    call sbrd_can_see_friendly_invisibles
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1652]
    call rt_check_eq
    # sntv0_1
    mov rdi, 0
    mov rsi, 1
    call sbrd_name_tag_visible
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1653]
    call rt_check_eq
    # sdmv0_1
    mov rdi, 0
    mov rsi, 1
    call sbrd_death_message_visible
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1654]
    call rt_check_eq
    # spv0_1
    mov rdi, 0
    mov rsi, 1
    call sbrd_prefix_visible
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1655]
    call rt_check_eq
    # scp0_1_1
    mov rdi, 0
    mov rsi, 1
    mov rdx, 1
    call sbrd_collision_push
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1656]
    call rt_check_eq
    # scfs0_1
    mov rdi, 0
    mov rsi, 1
    call sbrd_can_see_friendly_invisibles
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1657]
    call rt_check_eq
    # sntv0_1
    mov rdi, 0
    mov rsi, 1
    call sbrd_name_tag_visible
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1658]
    call rt_check_eq
    # sdmv0_1
    mov rdi, 0
    mov rsi, 1
    call sbrd_death_message_visible
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1659]
    call rt_check_eq
    # spv0_1
    mov rdi, 0
    mov rsi, 1
    call sbrd_prefix_visible
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1660]
    call rt_check_eq
    # scp1_0_0
    mov rdi, 1
    mov rsi, 0
    mov rdx, 0
    call sbrd_collision_push
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1661]
    call rt_check_eq
    # scfs1_0
    mov rdi, 1
    mov rsi, 0
    call sbrd_can_see_friendly_invisibles
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1662]
    call rt_check_eq
    # sntv1_0
    mov rdi, 1
    mov rsi, 0
    call sbrd_name_tag_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1663]
    call rt_check_eq
    # sdmv1_0
    mov rdi, 1
    mov rsi, 0
    call sbrd_death_message_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1664]
    call rt_check_eq
    # spv1_0
    mov rdi, 1
    mov rsi, 0
    call sbrd_prefix_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1665]
    call rt_check_eq
    # scp1_0_1
    mov rdi, 1
    mov rsi, 0
    mov rdx, 1
    call sbrd_collision_push
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1666]
    call rt_check_eq
    # scfs1_0
    mov rdi, 1
    mov rsi, 0
    call sbrd_can_see_friendly_invisibles
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1667]
    call rt_check_eq
    # sntv1_0
    mov rdi, 1
    mov rsi, 0
    call sbrd_name_tag_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1668]
    call rt_check_eq
    # sdmv1_0
    mov rdi, 1
    mov rsi, 0
    call sbrd_death_message_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1669]
    call rt_check_eq
    # spv1_0
    mov rdi, 1
    mov rsi, 0
    call sbrd_prefix_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1670]
    call rt_check_eq
    # scp1_1_0
    mov rdi, 1
    mov rsi, 1
    mov rdx, 0
    call sbrd_collision_push
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1671]
    call rt_check_eq
    # scfs1_1
    mov rdi, 1
    mov rsi, 1
    call sbrd_can_see_friendly_invisibles
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1672]
    call rt_check_eq
    # sntv1_1
    mov rdi, 1
    mov rsi, 1
    call sbrd_name_tag_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1673]
    call rt_check_eq
    # sdmv1_1
    mov rdi, 1
    mov rsi, 1
    call sbrd_death_message_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1674]
    call rt_check_eq
    # spv1_1
    mov rdi, 1
    mov rsi, 1
    call sbrd_prefix_visible
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1675]
    call rt_check_eq
    # scp1_1_1
    mov rdi, 1
    mov rsi, 1
    mov rdx, 1
    call sbrd_collision_push
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1676]
    call rt_check_eq
    # scfs1_1
    mov rdi, 1
    mov rsi, 1
    call sbrd_can_see_friendly_invisibles
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1677]
    call rt_check_eq
    # sntv1_1
    mov rdi, 1
    mov rsi, 1
    call sbrd_name_tag_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1678]
    call rt_check_eq
    # sdmv1_1
    mov rdi, 1
    mov rsi, 1
    call sbrd_death_message_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1679]
    call rt_check_eq
    # spv1_1
    mov rdi, 1
    mov rsi, 1
    call sbrd_prefix_visible
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1680]
    call rt_check_eq
    # scp2_0_0
    mov rdi, 2
    mov rsi, 0
    mov rdx, 0
    call sbrd_collision_push
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1681]
    call rt_check_eq
    # scfs2_0
    mov rdi, 2
    mov rsi, 0
    call sbrd_can_see_friendly_invisibles
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1682]
    call rt_check_eq
    # sntv2_0
    mov rdi, 2
    mov rsi, 0
    call sbrd_name_tag_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1683]
    call rt_check_eq
    # sdmv2_0
    mov rdi, 2
    mov rsi, 0
    call sbrd_death_message_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1684]
    call rt_check_eq
    # spv2_0
    mov rdi, 2
    mov rsi, 0
    call sbrd_prefix_visible
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1685]
    call rt_check_eq
    # scp2_0_1
    mov rdi, 2
    mov rsi, 0
    mov rdx, 1
    call sbrd_collision_push
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1686]
    call rt_check_eq
    # scfs2_0
    mov rdi, 2
    mov rsi, 0
    call sbrd_can_see_friendly_invisibles
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1687]
    call rt_check_eq
    # sntv2_0
    mov rdi, 2
    mov rsi, 0
    call sbrd_name_tag_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1688]
    call rt_check_eq
    # sdmv2_0
    mov rdi, 2
    mov rsi, 0
    call sbrd_death_message_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1689]
    call rt_check_eq
    # spv2_0
    mov rdi, 2
    mov rsi, 0
    call sbrd_prefix_visible
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1690]
    call rt_check_eq
    # scp2_1_0
    mov rdi, 2
    mov rsi, 1
    mov rdx, 0
    call sbrd_collision_push
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1691]
    call rt_check_eq
    # scfs2_1
    mov rdi, 2
    mov rsi, 1
    call sbrd_can_see_friendly_invisibles
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1692]
    call rt_check_eq
    # sntv2_1
    mov rdi, 2
    mov rsi, 1
    call sbrd_name_tag_visible
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1693]
    call rt_check_eq
    # sdmv2_1
    mov rdi, 2
    mov rsi, 1
    call sbrd_death_message_visible
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1694]
    call rt_check_eq
    # spv2_1
    mov rdi, 2
    mov rsi, 1
    call sbrd_prefix_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1695]
    call rt_check_eq
    # scp2_1_1
    mov rdi, 2
    mov rsi, 1
    mov rdx, 1
    call sbrd_collision_push
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1696]
    call rt_check_eq
    # scfs2_1
    mov rdi, 2
    mov rsi, 1
    call sbrd_can_see_friendly_invisibles
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1697]
    call rt_check_eq
    # sntv2_1
    mov rdi, 2
    mov rsi, 1
    call sbrd_name_tag_visible
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1698]
    call rt_check_eq
    # sdmv2_1
    mov rdi, 2
    mov rsi, 1
    call sbrd_death_message_visible
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1699]
    call rt_check_eq
    # spv2_1
    mov rdi, 2
    mov rsi, 1
    call sbrd_prefix_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1700]
    call rt_check_eq
    # scp3_0_0
    mov rdi, 3
    mov rsi, 0
    mov rdx, 0
    call sbrd_collision_push
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1701]
    call rt_check_eq
    # scfs3_0
    mov rdi, 3
    mov rsi, 0
    call sbrd_can_see_friendly_invisibles
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1702]
    call rt_check_eq
    # sntv3_0
    mov rdi, 3
    mov rsi, 0
    call sbrd_name_tag_visible
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1703]
    call rt_check_eq
    # sdmv3_0
    mov rdi, 3
    mov rsi, 0
    call sbrd_death_message_visible
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1704]
    call rt_check_eq
    # spv3_0
    mov rdi, 3
    mov rsi, 0
    call sbrd_prefix_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1705]
    call rt_check_eq
    # scp3_0_1
    mov rdi, 3
    mov rsi, 0
    mov rdx, 1
    call sbrd_collision_push
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1706]
    call rt_check_eq
    # scfs3_0
    mov rdi, 3
    mov rsi, 0
    call sbrd_can_see_friendly_invisibles
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1707]
    call rt_check_eq
    # sntv3_0
    mov rdi, 3
    mov rsi, 0
    call sbrd_name_tag_visible
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1708]
    call rt_check_eq
    # sdmv3_0
    mov rdi, 3
    mov rsi, 0
    call sbrd_death_message_visible
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1709]
    call rt_check_eq
    # spv3_0
    mov rdi, 3
    mov rsi, 0
    call sbrd_prefix_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1710]
    call rt_check_eq
    # scp3_1_0
    mov rdi, 3
    mov rsi, 1
    mov rdx, 0
    call sbrd_collision_push
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1711]
    call rt_check_eq
    # scfs3_1
    mov rdi, 3
    mov rsi, 1
    call sbrd_can_see_friendly_invisibles
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1712]
    call rt_check_eq
    # sntv3_1
    mov rdi, 3
    mov rsi, 1
    call sbrd_name_tag_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1713]
    call rt_check_eq
    # sdmv3_1
    mov rdi, 3
    mov rsi, 1
    call sbrd_death_message_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1714]
    call rt_check_eq
    # spv3_1
    mov rdi, 3
    mov rsi, 1
    call sbrd_prefix_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1715]
    call rt_check_eq
    # scp3_1_1
    mov rdi, 3
    mov rsi, 1
    mov rdx, 1
    call sbrd_collision_push
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1716]
    call rt_check_eq
    # scfs3_1
    mov rdi, 3
    mov rsi, 1
    call sbrd_can_see_friendly_invisibles
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1717]
    call rt_check_eq
    # sntv3_1
    mov rdi, 3
    mov rsi, 1
    call sbrd_name_tag_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1718]
    call rt_check_eq
    # sdmv3_1
    mov rdi, 3
    mov rsi, 1
    call sbrd_death_message_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1719]
    call rt_check_eq
    # spv3_1
    mov rdi, 3
    mov rsi, 1
    call sbrd_prefix_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1720]
    call rt_check_eq
    # scp9_0_0
    mov rdi, 9
    mov rsi, 0
    mov rdx, 0
    call sbrd_collision_push
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1721]
    call rt_check_eq
    # scfs9_0
    mov rdi, 9
    mov rsi, 0
    call sbrd_can_see_friendly_invisibles
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1722]
    call rt_check_eq
    # sntv9_0
    mov rdi, 9
    mov rsi, 0
    call sbrd_name_tag_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1723]
    call rt_check_eq
    # sdmv9_0
    mov rdi, 9
    mov rsi, 0
    call sbrd_death_message_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1724]
    call rt_check_eq
    # spv9_0
    mov rdi, 9
    mov rsi, 0
    call sbrd_prefix_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1725]
    call rt_check_eq
    # scp9_0_1
    mov rdi, 9
    mov rsi, 0
    mov rdx, 1
    call sbrd_collision_push
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1726]
    call rt_check_eq
    # scfs9_0
    mov rdi, 9
    mov rsi, 0
    call sbrd_can_see_friendly_invisibles
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1727]
    call rt_check_eq
    # sntv9_0
    mov rdi, 9
    mov rsi, 0
    call sbrd_name_tag_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1728]
    call rt_check_eq
    # sdmv9_0
    mov rdi, 9
    mov rsi, 0
    call sbrd_death_message_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1729]
    call rt_check_eq
    # spv9_0
    mov rdi, 9
    mov rsi, 0
    call sbrd_prefix_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1730]
    call rt_check_eq
    # scp9_1_0
    mov rdi, 9
    mov rsi, 1
    mov rdx, 0
    call sbrd_collision_push
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1731]
    call rt_check_eq
    # scfs9_1
    mov rdi, 9
    mov rsi, 1
    call sbrd_can_see_friendly_invisibles
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1732]
    call rt_check_eq
    # sntv9_1
    mov rdi, 9
    mov rsi, 1
    call sbrd_name_tag_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1733]
    call rt_check_eq
    # sdmv9_1
    mov rdi, 9
    mov rsi, 1
    call sbrd_death_message_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1734]
    call rt_check_eq
    # spv9_1
    mov rdi, 9
    mov rsi, 1
    call sbrd_prefix_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1735]
    call rt_check_eq
    # scp9_1_1
    mov rdi, 9
    mov rsi, 1
    mov rdx, 1
    call sbrd_collision_push
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1736]
    call rt_check_eq
    # scfs9_1
    mov rdi, 9
    mov rsi, 1
    call sbrd_can_see_friendly_invisibles
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1737]
    call rt_check_eq
    # sntv9_1
    mov rdi, 9
    mov rsi, 1
    call sbrd_name_tag_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1738]
    call rt_check_eq
    # sdmv9_1
    mov rdi, 9
    mov rsi, 1
    call sbrd_death_message_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1739]
    call rt_check_eq
    # spv9_1
    mov rdi, 9
    mov rsi, 1
    call sbrd_prefix_visible
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1740]
    call rt_check_eq
    # svrv-1
    mov rdi, -1
    call sbrd_visibility_rule_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1741]
    call rt_check_eq
    # svrv0
    mov rdi, 0
    call sbrd_visibility_rule_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1742]
    call rt_check_eq
    # svrv3
    mov rdi, 3
    call sbrd_visibility_rule_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1743]
    call rt_check_eq
    # svrv4
    mov rdi, 4
    call sbrd_visibility_rule_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1744]
    call rt_check_eq
    # sffa-1
    mov rdi, -1
    call sbrd_friendly_fire_allowed
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1745]
    call rt_check_eq
    # sffa0
    mov rdi, 0
    call sbrd_friendly_fire_allowed
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1746]
    call rt_check_eq
    # sffa1
    mov rdi, 1
    call sbrd_friendly_fire_allowed
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1747]
    call rt_check_eq
    # sffa5
    mov rdi, 5
    call sbrd_friendly_fire_allowed
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1748]
    call rt_check_eq
    # stlp2_5_3
    mov rdi, 2
    mov rsi, 5
    mov rdx, 3
    call sbrd_team_line_parts
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l1749]
    call rt_check_eq
    # sttw2_5_3
    mov rdi, 2
    mov rsi, 5
    mov rdx, 3
    call sbrd_team_text_width
    mov rdi, rax
    mov rsi, 60
    lea rdx, [rip + t27_l1750]
    call rt_check_eq
    # stnm2_5_3
    mov rdi, 2
    mov rsi, 5
    mov rdx, 3
    call sbrd_team_name_merge
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l1751]
    call rt_check_eq
    # stlp-1_5_-2
    mov rdi, -1
    mov rsi, 5
    mov rdx, -2
    call sbrd_team_line_parts
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t27_l1752]
    call rt_check_eq
    # sttw-1_5_-2
    mov rdi, -1
    mov rsi, 5
    mov rdx, -2
    call sbrd_team_text_width
    mov rdi, rax
    mov rsi, 30
    lea rdx, [rip + t27_l1753]
    call rt_check_eq
    # stnm-1_5_-2
    mov rdi, -1
    mov rsi, 5
    mov rdx, -2
    call sbrd_team_name_merge
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t27_l1754]
    call rt_check_eq
    # stlp0_0_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    call sbrd_team_line_parts
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1755]
    call rt_check_eq
    # sttw0_0_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    call sbrd_team_text_width
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1756]
    call rt_check_eq
    # stnm0_0_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    call sbrd_team_name_merge
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1757]
    call rt_check_eq
    # stlp10_1_1
    mov rdi, 10
    mov rsi, 1
    mov rdx, 1
    call sbrd_team_line_parts
    mov rdi, rax
    mov rsi, 12
    lea rdx, [rip + t27_l1758]
    call rt_check_eq
    # sttw10_1_1
    mov rdi, 10
    mov rsi, 1
    mov rdx, 1
    call sbrd_team_text_width
    mov rdi, rax
    mov rsi, 72
    lea rdx, [rip + t27_l1759]
    call rt_check_eq
    # stnm10_1_1
    mov rdi, 10
    mov rsi, 1
    mov rdx, 1
    call sbrd_team_name_merge
    mov rdi, rax
    mov rsi, 12
    lea rdx, [rip + t27_l1760]
    call rt_check_eq
    # ssvl0_0
    mov rdi, 0
    mov rsi, 0
    call sbrd_score_visible_in_list
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1761]
    call rt_check_eq
    # ssva0_0
    mov rdi, 0
    mov rsi, 0
    call sbrd_score_visible_always
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1762]
    call rt_check_eq
    # ssvl0_5
    mov rdi, 0
    mov rsi, 5
    call sbrd_score_visible_in_list
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1763]
    call rt_check_eq
    # ssva0_5
    mov rdi, 0
    mov rsi, 5
    call sbrd_score_visible_always
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1764]
    call rt_check_eq
    # ssvl9_5
    mov rdi, 9
    mov rsi, 5
    call sbrd_score_visible_in_list
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1765]
    call rt_check_eq
    # ssva9_5
    mov rdi, 9
    mov rsi, 5
    call sbrd_score_visible_always
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1766]
    call rt_check_eq
    # ssvl11_5
    mov rdi, 11
    mov rsi, 5
    call sbrd_score_visible_in_list
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1767]
    call rt_check_eq
    # ssva11_5
    mov rdi, 11
    mov rsi, 5
    call sbrd_score_visible_always
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1768]
    call rt_check_eq
    # ssvl9_0
    mov rdi, 9
    mov rsi, 0
    call sbrd_score_visible_in_list
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1769]
    call rt_check_eq
    # ssva9_0
    mov rdi, 9
    mov rsi, 0
    call sbrd_score_visible_always
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1770]
    call rt_check_eq
    # ssvl-1_5
    mov rdi, -1
    mov rsi, 5
    call sbrd_score_visible_in_list
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1771]
    call rt_check_eq
    # ssva-1_5
    mov rdi, -1
    mov rsi, 5
    call sbrd_score_visible_always
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1772]
    call rt_check_eq
    # ssvl10_1
    mov rdi, 10
    mov rsi, 1
    call sbrd_score_visible_in_list
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1773]
    call rt_check_eq
    # ssva10_1
    mov rdi, 10
    mov rsi, 1
    call sbrd_score_visible_always
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1774]
    call rt_check_eq
    # sohc0_1
    mov rdi, 0
    mov rsi, 1
    call sbrd_objective_has_criteria
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1775]
    call rt_check_eq
    # sohc10_1
    mov rdi, 10
    mov rsi, 1
    call sbrd_objective_has_criteria
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1776]
    call rt_check_eq
    # sohc11_1
    mov rdi, 11
    mov rsi, 1
    call sbrd_objective_has_criteria
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1777]
    call rt_check_eq
    # sohc0_0
    mov rdi, 0
    mov rsi, 0
    call sbrd_objective_has_criteria
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1778]
    call rt_check_eq
    # sohc-1_1
    mov rdi, -1
    mov rsi, 1
    call sbrd_objective_has_criteria
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1779]
    call rt_check_eq
    # sohc5_3
    mov rdi, 5
    mov rsi, 3
    call sbrd_objective_has_criteria
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1780]
    call rt_check_eq
    # stch0
    mov rdi, 0
    call sbrd_team_color_from_hex
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1781]
    call rt_check_eq
    # stch1
    mov rdi, 170
    call sbrd_team_color_from_hex
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1782]
    call rt_check_eq
    # stch2
    mov rdi, 43520
    call sbrd_team_color_from_hex
    mov rdi, rax
    mov rsi, 2
    lea rdx, [rip + t27_l1783]
    call rt_check_eq
    # stch3
    mov rdi, 43690
    call sbrd_team_color_from_hex
    mov rdi, rax
    mov rsi, 3
    lea rdx, [rip + t27_l1784]
    call rt_check_eq
    # stch4
    mov rdi, 11141120
    call sbrd_team_color_from_hex
    mov rdi, rax
    mov rsi, 4
    lea rdx, [rip + t27_l1785]
    call rt_check_eq
    # stch5
    mov rdi, 11141290
    call sbrd_team_color_from_hex
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t27_l1786]
    call rt_check_eq
    # stch6
    mov rdi, 16755200
    call sbrd_team_color_from_hex
    mov rdi, rax
    mov rsi, 6
    lea rdx, [rip + t27_l1787]
    call rt_check_eq
    # stch7
    mov rdi, 11184810
    call sbrd_team_color_from_hex
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t27_l1788]
    call rt_check_eq
    # stch8
    mov rdi, 5592405
    call sbrd_team_color_from_hex
    mov rdi, rax
    mov rsi, 8
    lea rdx, [rip + t27_l1789]
    call rt_check_eq
    # stch9
    mov rdi, 5592575
    call sbrd_team_color_from_hex
    mov rdi, rax
    mov rsi, 9
    lea rdx, [rip + t27_l1790]
    call rt_check_eq
    # stch10
    mov rdi, 5635925
    call sbrd_team_color_from_hex
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l1791]
    call rt_check_eq
    # stch11
    mov rdi, 5636095
    call sbrd_team_color_from_hex
    mov rdi, rax
    mov rsi, 11
    lea rdx, [rip + t27_l1792]
    call rt_check_eq
    # stch12
    mov rdi, 16733525
    call sbrd_team_color_from_hex
    mov rdi, rax
    mov rsi, 12
    lea rdx, [rip + t27_l1793]
    call rt_check_eq
    # stch13
    mov rdi, 16733695
    call sbrd_team_color_from_hex
    mov rdi, rax
    mov rsi, 13
    lea rdx, [rip + t27_l1794]
    call rt_check_eq
    # stch14
    mov rdi, 16777045
    call sbrd_team_color_from_hex
    mov rdi, rax
    mov rsi, 14
    lea rdx, [rip + t27_l1795]
    call rt_check_eq
    # stch15
    mov rdi, 16777215
    call sbrd_team_color_from_hex
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t27_l1796]
    call rt_check_eq
    # stcx1193046
    mov rdi, 1193046
    call sbrd_team_color_from_hex
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t27_l1797]
    call rt_check_eq
    # stcx16777215
    mov rdi, 16777215
    call sbrd_team_color_from_hex
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t27_l1798]
    call rt_check_eq
    # stcx0
    mov rdi, 0
    call sbrd_team_color_from_hex
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1799]
    call rt_check_eq
    # stcx11184895
    mov rdi, 11184895
    call sbrd_team_color_from_hex
    mov rdi, rax
    mov rsi, -1
    lea rdx, [rip + t27_l1800]
    call rt_check_eq
    # shdt-1
    mov rdi, -1
    call sbrd_health_display_ticks
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1801]
    call rt_check_eq
    # shdt0
    mov rdi, 0
    call sbrd_health_display_ticks
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1802]
    call rt_check_eq
    # shdt1
    mov rdi, 1
    call sbrd_health_display_ticks
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l1803]
    call rt_check_eq
    # shdt5
    mov rdi, 5
    call sbrd_health_display_ticks
    mov rdi, rax
    mov rsi, 50
    lea rdx, [rip + t27_l1804]
    call rt_check_eq
    # shdt20
    mov rdi, 20
    call sbrd_health_display_ticks
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l1805]
    call rt_check_eq
    # shdt30
    mov rdi, 30
    call sbrd_health_display_ticks
    mov rdi, rax
    mov rsi, 200
    lea rdx, [rip + t27_l1806]
    call rt_check_eq
    # sshr-1
    mov rdi, -1
    call sbrd_sidebar_has_room
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1807]
    call rt_check_eq
    # sshr0
    mov rdi, 0
    call sbrd_sidebar_has_room
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1808]
    call rt_check_eq
    # sshr14
    mov rdi, 14
    call sbrd_sidebar_has_room
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1809]
    call rt_check_eq
    # sshr15
    mov rdi, 15
    call sbrd_sidebar_has_room
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1810]
    call rt_check_eq
    # sshr16
    mov rdi, 16
    call sbrd_sidebar_has_room
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1811]
    call rt_check_eq
    # ssdv0_7_10
    mov rdi, 0
    mov rsi, 7
    mov rdx, 10
    call sbrd_score_display_value
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t27_l1812]
    call rt_check_eq
    # ssdv1_15_10
    mov rdi, 1
    mov rsi, 15
    mov rdx, 10
    call sbrd_score_display_value
    mov rdi, rax
    mov rsi, 10
    lea rdx, [rip + t27_l1813]
    call rt_check_eq
    # ssdv1_5_10
    mov rdi, 1
    mov rsi, 5
    mov rdx, 10
    call sbrd_score_display_value
    mov rdi, rax
    mov rsi, 5
    lea rdx, [rip + t27_l1814]
    call rt_check_eq
    # ssdv2_7_10
    mov rdi, 2
    mov rsi, 7
    mov rdx, 10
    call sbrd_score_display_value
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t27_l1815]
    call rt_check_eq
    # ssdv9_7_10
    mov rdi, 9
    mov rsi, 7
    mov rdx, 10
    call sbrd_score_display_value
    mov rdi, rax
    mov rsi, 7
    lea rdx, [rip + t27_l1816]
    call rt_check_eq
    # ssdv1_0_10
    mov rdi, 1
    mov rsi, 0
    mov rdx, 10
    call sbrd_score_display_value
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1817]
    call rt_check_eq
    # ssdv1_-2_10
    mov rdi, 1
    mov rsi, -2
    mov rdx, 10
    call sbrd_score_display_value
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1818]
    call rt_check_eq
    # strr-1
    mov rdi, -1
    call sbrd_team_rule_is_restrictive
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1819]
    call rt_check_eq
    # strr0
    mov rdi, 0
    call sbrd_team_rule_is_restrictive
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1820]
    call rt_check_eq
    # strr1
    mov rdi, 1
    call sbrd_team_rule_is_restrictive
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1821]
    call rt_check_eq
    # strr2
    mov rdi, 2
    call sbrd_team_rule_is_restrictive
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1822]
    call rt_check_eq
    # strr3
    mov rdi, 3
    call sbrd_team_rule_is_restrictive
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1823]
    call rt_check_eq
    # strr4
    mov rdi, 4
    call sbrd_team_rule_is_restrictive
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1824]
    call rt_check_eq
    # ssrne-1
    mov rdi, -1
    call sbrd_sidebar_red_number_enabled
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1825]
    call rt_check_eq
    # ssrne0
    mov rdi, 0
    call sbrd_sidebar_red_number_enabled
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1826]
    call rt_check_eq
    # ssrne1
    mov rdi, 1
    call sbrd_sidebar_red_number_enabled
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1827]
    call rt_check_eq
    # ssrne5
    mov rdi, 5
    call sbrd_sidebar_red_number_enabled
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1828]
    call rt_check_eq
    # ssrv0_10
    mov rdi, 0
    mov rsi, 10
    call sbrd_score_range_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1829]
    call rt_check_eq
    # ssrv10_10
    mov rdi, 10
    mov rsi, 10
    call sbrd_score_range_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1830]
    call rt_check_eq
    # ssrv11_10
    mov rdi, 11
    mov rsi, 10
    call sbrd_score_range_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1831]
    call rt_check_eq
    # ssrv-5_5
    mov rdi, -5
    mov rsi, 5
    call sbrd_score_range_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1832]
    call rt_check_eq
    # ssrv5_5
    mov rdi, 5
    mov rsi, 5
    call sbrd_score_range_valid
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1833]
    call rt_check_eq
    # ssrv0_-1
    mov rdi, 0
    mov rsi, -1
    call sbrd_score_range_valid
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1834]
    call rt_check_eq
    # ssir5_0_10
    mov rdi, 5
    mov rsi, 0
    mov rdx, 10
    call sbrd_score_in_range
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1835]
    call rt_check_eq
    # ssir0_0_10
    mov rdi, 0
    mov rsi, 0
    mov rdx, 10
    call sbrd_score_in_range
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1836]
    call rt_check_eq
    # ssir10_0_10
    mov rdi, 10
    mov rsi, 0
    mov rdx, 10
    call sbrd_score_in_range
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1837]
    call rt_check_eq
    # ssir-1_0_10
    mov rdi, -1
    mov rsi, 0
    mov rdx, 10
    call sbrd_score_in_range
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1838]
    call rt_check_eq
    # ssir11_0_10
    mov rdi, 11
    mov rsi, 0
    mov rdx, 10
    call sbrd_score_in_range
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1839]
    call rt_check_eq
    # ssir5_6_4
    mov rdi, 5
    mov rsi, 6
    mov rdx, 4
    call sbrd_score_in_range
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1840]
    call rt_check_eq
    # ssir0_0_0
    mov rdi, 0
    mov rsi, 0
    mov rdx, 0
    call sbrd_score_in_range
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1841]
    call rt_check_eq
    # stmh-1
    mov rdi, -1
    call sbrd_team_members_hidden
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1842]
    call rt_check_eq
    # stmh0
    mov rdi, 0
    call sbrd_team_members_hidden
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1843]
    call rt_check_eq
    # stmh1
    mov rdi, 1
    call sbrd_team_members_hidden
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1844]
    call rt_check_eq
    # stmh2
    mov rdi, 2
    call sbrd_team_members_hidden
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1845]
    call rt_check_eq
    # stmh3
    mov rdi, 3
    call sbrd_team_members_hidden
    mov rdi, rax
    mov rsi, 1
    lea rdx, [rip + t27_l1846]
    call rt_check_eq
    # stmh4
    mov rdi, 4
    call sbrd_team_members_hidden
    mov rdi, rax
    mov rsi, 0
    lea rdx, [rip + t27_l1847]
    call rt_check_eq
    # sccnt
    call sbrd_color_count
    mov rdi, rax
    mov rsi, 16
    lea rdx, [rip + t27_l1848]
    call rt_check_eq
    # smsl
    call sbrd_max_sidebar_lines
    mov rdi, rax
    mov rsi, 15
    lea rdx, [rip + t27_l1849]
    call rt_check_eq
    add rsp, 8
    pop rbx
    ret

.section .rodata
t27_l0: .asciz "avfm1"
t27_l1: .asciz "aftm1"
t27_l2: .asciz "afgm1"
t27_l3: .asciz "afcm1"
t27_l4: .asciz "astm1"
t27_l5: .asciz "aanm1"
t27_l6: .asciz "abtm1"
t27_l7: .asciz "aclm1"
t27_l8: .asciz "adsm1"
t27_l9: .asciz "avf0"
t27_l10: .asciz "aft0"
t27_l11: .asciz "afg0"
t27_l12: .asciz "afc0"
t27_l13: .asciz "ast0"
t27_l14: .asciz "aan0"
t27_l15: .asciz "abt0"
t27_l16: .asciz "acl0"
t27_l17: .asciz "ads0"
t27_l18: .asciz "avf1"
t27_l19: .asciz "aft1"
t27_l20: .asciz "afg1"
t27_l21: .asciz "afc1"
t27_l22: .asciz "ast1"
t27_l23: .asciz "aan1"
t27_l24: .asciz "abt1"
t27_l25: .asciz "acl1"
t27_l26: .asciz "ads1"
t27_l27: .asciz "avf2"
t27_l28: .asciz "aft2"
t27_l29: .asciz "afg2"
t27_l30: .asciz "afc2"
t27_l31: .asciz "ast2"
t27_l32: .asciz "aan2"
t27_l33: .asciz "abt2"
t27_l34: .asciz "acl2"
t27_l35: .asciz "ads2"
t27_l36: .asciz "avf3"
t27_l37: .asciz "aft3"
t27_l38: .asciz "afg3"
t27_l39: .asciz "afc3"
t27_l40: .asciz "ast3"
t27_l41: .asciz "aan3"
t27_l42: .asciz "abt3"
t27_l43: .asciz "acl3"
t27_l44: .asciz "ads3"
t27_l45: .asciz "acx0_0"
t27_l46: .asciz "acx0_10"
t27_l47: .asciz "acx1_10"
t27_l48: .asciz "acx2_10"
t27_l49: .asciz "acx2_m5"
t27_l50: .asciz "acx3_10"
t27_l51: .asciz "acx1_0"
t27_l52: .asciz "arf0"
t27_l53: .asciz "arf1"
t27_l54: .asciz "arfm1"
t27_l55: .asciz "atd0_0"
t27_l56: .asciz "atd3_0"
t27_l57: .asciz "atd0_1"
t27_l58: .asciz "atd3_1"
t27_l59: .asciz "atdm2_1"
t27_l60: .asciz "atd5_1"
t27_l61: .asciz "apv0_0"
t27_l62: .asciz "apv0_1"
t27_l63: .asciz "apv1_1"
t27_l64: .asciz "apvm1_0"
t27_l65: .asciz "apv5_0"
t27_l66: .asciz "apc0"
t27_l67: .asciz "apc1"
t27_l68: .asciz "apc7"
t27_l69: .asciz "apc255"
t27_l70: .asciz "apcm1"
t27_l71: .asciz "apc1099511627781"
t27_l72: .asciz "apc9223372036854775808"
t27_l73: .asciz "apc123456789"
t27_l74: .asciz "acs0_0"
t27_l75: .asciz "acc0_0"
t27_l76: .asciz "ach0_0"
t27_l77: .asciz "acs0_3"
t27_l78: .asciz "acc0_3"
t27_l79: .asciz "ach0_3"
t27_l80: .asciz "acs5_1"
t27_l81: .asciz "acc5_1"
t27_l82: .asciz "ach5_1"
t27_l83: .asciz "acs0_m1"
t27_l84: .asciz "acc0_m1"
t27_l85: .asciz "ach0_m1"
t27_l86: .asciz "acs0_64"
t27_l87: .asciz "acc0_64"
t27_l88: .asciz "ach0_64"
t27_l89: .asciz "acs7_63"
t27_l90: .asciz "acc7_63"
t27_l91: .asciz "ach7_63"
t27_l92: .asciz "act0"
t27_l93: .asciz "act5"
t27_l94: .asciz "act255"
t27_l95: .asciz "act9223372036854775808"
t27_l96: .asciz "act12"
t27_l97: .asciz "alb0"
t27_l98: .asciz "alb1"
t27_l99: .asciz "alb4"
t27_l100: .asciz "alb12"
t27_l101: .asciz "alb9223372036854775808"
t27_l102: .asciz "alb7"
t27_l103: .asciz "alb10"
t27_l104: .asciz "acb0"
t27_l105: .asciz "acb1"
t27_l106: .asciz "acb12"
t27_l107: .asciz "acb7"
t27_l108: .asciz "acb255"
t27_l109: .asciz "acm5_10"
t27_l110: .asciz "acx5_10"
t27_l111: .asciz "acm0_0"
t27_l112: .asciz "acx0_0"
t27_l113: .asciz "acm7_0"
t27_l114: .asciz "acx7_0"
t27_l115: .asciz "arm5_5"
t27_l116: .asciz "aad5_5"
t27_l117: .asciz "acp5_5"
t27_l118: .asciz "app5_5"
t27_l119: .asciz "arm4_5"
t27_l120: .asciz "aad4_5"
t27_l121: .asciz "acp4_5"
t27_l122: .asciz "app4_5"
t27_l123: .asciz "arm0_0"
t27_l124: .asciz "aad0_0"
t27_l125: .asciz "acp0_0"
t27_l126: .asciz "app0_0"
t27_l127: .asciz "arm0_1"
t27_l128: .asciz "aad0_1"
t27_l129: .asciz "acp0_1"
t27_l130: .asciz "app0_1"
t27_l131: .asciz "arm7_5"
t27_l132: .asciz "aad7_5"
t27_l133: .asciz "acp7_5"
t27_l134: .asciz "app7_5"
t27_l135: .asciz "arm2_5"
t27_l136: .asciz "aad2_5"
t27_l137: .asciz "acp2_5"
t27_l138: .asciz "app2_5"
t27_l139: .asciz "acn0"
t27_l140: .asciz "acn1"
t27_l141: .asciz "acn2"
t27_l142: .asciz "acn5"
t27_l143: .asciz "acn7"
t27_l144: .asciz "acn255"
t27_l145: .asciz "ads21_0_1"
t27_l146: .asciz "ads20_0_1"
t27_l147: .asciz "ads21_1_1"
t27_l148: .asciz "ads20_0_0"
t27_l149: .asciz "ads22_1_2"
t27_l150: .asciz "ads22_0_2"
t27_l151: .asciz "acd1_5_5"
t27_l152: .asciz "acd0_7_5"
t27_l153: .asciz "acd7_0_5"
t27_l154: .asciz "acd0_0_0"
t27_l155: .asciz "anu1_7"
t27_l156: .asciz "anu7_7"
t27_l157: .asciz "anu0_5"
t27_l158: .asciz "anu0_0"
t27_l159: .asciz "aclp5_10"
t27_l160: .asciz "aclpm1_10"
t27_l161: .asciz "aclp15_10"
t27_l162: .asciz "aclp5_0"
t27_l163: .asciz "aclp5_m3"
t27_l164: .asciz "asp5_10_3"
t27_l165: .asciz "asp5_10_m9"
t27_l166: .asciz "asp8_10_5"
t27_l167: .asciz "asp5_0_1"
t27_l168: .asciz "asp0_10_0"
t27_l169: .asciz "asp12_10_2"
t27_l170: .asciz "asr0_10_3"
t27_l171: .asciz "asr10_10_3"
t27_l172: .asciz "asr9_10_3"
t27_l173: .asciz "asr0_10_0"
t27_l174: .asciz "asr0_10_m2"
t27_l175: .asciz "asr0_11_4"
t27_l176: .asciz "aim10_10"
t27_l177: .asciz "aim9_10"
t27_l178: .asciz "aim5_0"
t27_l179: .asciz "aim11_10"
t27_l180: .asciz "apc25_10"
t27_l181: .asciz "apc215_10"
t27_l182: .asciz "apc2m1_10"
t27_l183: .asciz "apc25_0"
t27_l184: .asciz "apc21_3"
t27_l185: .asciz "apc20_10"
t27_l186: .asciz "apb5_10"
t27_l187: .asciz "apb1_3"
t27_l188: .asciz "apb15_10"
t27_l189: .asciz "apb5_0"
t27_l190: .asciz "apb2_3"
t27_l191: .asciz "apb7_8"
t27_l192: .asciz "acr0_5_10"
t27_l193: .asciz "acr1_5_10"
t27_l194: .asciz "acr2_9_10"
t27_l195: .asciz "acr2_10_10"
t27_l196: .asciz "acr2_15_10"
t27_l197: .asciz "acr0_5_0"
t27_l198: .asciz "acr2_0_10"
t27_l199: .asciz "abw50_10"
t27_l200: .asciz "abw100_10"
t27_l201: .asciz "abw150_10"
t27_l202: .asciz "abwm1_10"
t27_l203: .asciz "abw50_0"
t27_l204: .asciz "abw33_7"
t27_l205: .asciz "abw1_100"
t27_l206: .asciz "avs0_0_0"
t27_l207: .asciz "avs0_0_1"
t27_l208: .asciz "avs0_1_0"
t27_l209: .asciz "avs0_1_1"
t27_l210: .asciz "avs2_0_0"
t27_l211: .asciz "avs2_0_1"
t27_l212: .asciz "avs2_1_0"
t27_l213: .asciz "avs1_0_1"
t27_l214: .asciz "avs3_0_0"
t27_l215: .asciz "avsm1_0_0"
t27_l216: .asciz "ahc1_0"
t27_l217: .asciz "ahc1_1"
t27_l218: .asciz "ahc0_0"
t27_l219: .asciz "ahc0_1"
t27_l220: .asciz "asa1_0_0"
t27_l221: .asciz "asa1_1_0"
t27_l222: .asciz "asa1_0_1"
t27_l223: .asciz "asa0_0_0"
t27_l224: .asciz "ash0_0_0"
t27_l225: .asciz "ash2_0_0"
t27_l226: .asciz "ash2_0_1"
t27_l227: .asciz "ash2_1_0"
t27_l228: .asciz "ash1_1_0"
t27_l229: .asciz "ash1_1_1"
t27_l230: .asciz "ash1_0_0"
t27_l231: .asciz "ashm1_0_0"
t27_l232: .asciz "arc1_0"
t27_l233: .asciz "arc1_1"
t27_l234: .asciz "arc0_0"
t27_l235: .asciz "acw1_0_10_2"
t27_l236: .asciz "acw1_1_10_2"
t27_l237: .asciz "acw0_0_10_2"
t27_l238: .asciz "acw1_0_m5_3"
t27_l239: .asciz "acw1_0_0_0"
t27_l240: .asciz "acw1_0_5_m2"
t27_l241: .asciz "aru5_1"
t27_l242: .asciz "aru5_0"
t27_l243: .asciz "arum3_1"
t27_l244: .asciz "aru0_1"
t27_l245: .asciz "aer1_10"
t27_l246: .asciz "aer0_10"
t27_l247: .asciz "aer1_m1"
t27_l248: .asciz "aer1_0"
t27_l249: .asciz "aer1_5"
t27_l250: .asciz "asp20_1"
t27_l251: .asciz "asp20_0"
t27_l252: .asciz "asp21_1"
t27_l253: .asciz "asp22_0"
t27_l254: .asciz "asp2m1_1"
t27_l255: .asciz "asp29_1"
t27_l256: .asciz "asp22_9"
t27_l257: .asciz "affm1"
t27_l258: .asciz "aff0"
t27_l259: .asciz "aff1"
t27_l260: .asciz "aff2"
t27_l261: .asciz "aff3"
t27_l262: .asciz "aal7_3"
t27_l263: .asciz "aal3_3"
t27_l264: .asciz "aal0_0"
t27_l265: .asciz "aal7_4"
t27_l266: .asciz "aal15_4"
t27_l267: .asciz "aalm1_62"
t27_l268: .asciz "aalm1_63"
t27_l269: .asciz "aal5_3"
t27_l270: .asciz "afi7_3"
t27_l271: .asciz "afi7_7"
t27_l272: .asciz "afi5_0"
t27_l273: .asciz "afi0_0"
t27_l274: .asciz "afi7_6"
t27_l275: .asciz "afi31_21"
t27_l276: .asciz "afm0"
t27_l277: .asciz "afm1"
t27_l278: .asciz "afm5"
t27_l279: .asciz "afm62"
t27_l280: .asciz "afm63"
t27_l281: .asciz "afmm1"
t27_l282: .asciz "amc3_7"
t27_l283: .asciz "amc7_7"
t27_l284: .asciz "amc0_5"
t27_l285: .asciz "amc0_0"
t27_l286: .asciz "amc12_10"
t27_l287: .asciz "ada0_0"
t27_l288: .asciz "ada0_1"
t27_l289: .asciz "ada1_1"
t27_l290: .asciz "ada5_4"
t27_l291: .asciz "ada3_0"
t27_l292: .asciz "ahp0_5_10_0"
t27_l293: .asciz "ahp0_5_10_1"
t27_l294: .asciz "ahp2_10_10_1"
t27_l295: .asciz "ahp0_10_10_1"
t27_l296: .asciz "ahp0_5_10_5"
t27_l297: .asciz "ahp0_15_10_1"
t27_l298: .asciz "aol2_5_3"
t27_l299: .asciz "aolm1_5_m2"
t27_l300: .asciz "aol0_0_0"
t27_l301: .asciz "aol1_1_1"
t27_l302: .asciz "acb21_2"
t27_l303: .asciz "acb21_1"
t27_l304: .asciz "acb20_2"
t27_l305: .asciz "acb21_0"
t27_l306: .asciz "ard1_1"
t27_l307: .asciz "ard0_1"
t27_l308: .asciz "ard5_0"
t27_l309: .asciz "ard3_3"
t27_l310: .asciz "aaf0_1_2"
t27_l311: .asciz "aaf0_1_3"
t27_l312: .asciz "aafm1_0_0"
t27_l313: .asciz "aaf2_2_2"
t27_l314: .asciz "sftm1"
t27_l315: .asciz "sft0"
t27_l316: .asciz "sft1"
t27_l317: .asciz "sft2"
t27_l318: .asciz "sft3"
t27_l319: .asciz "sft4"
t27_l320: .asciz "sft5"
t27_l321: .asciz "sft6"
t27_l322: .asciz "sft7"
t27_l323: .asciz "sft8"
t27_l324: .asciz "sft9"
t27_l325: .asciz "sft10"
t27_l326: .asciz "sft11"
t27_l327: .asciz "sft12"
t27_l328: .asciz "sft13"
t27_l329: .asciz "sft14"
t27_l330: .asciz "sft15"
t27_l331: .asciz "sft16"
t27_l332: .asciz "sft17"
t27_l333: .asciz "sft18"
t27_l334: .asciz "sifm1"
t27_l335: .asciz "sif0"
t27_l336: .asciz "sif4"
t27_l337: .asciz "sif13"
t27_l338: .asciz "sif16"
t27_l339: .asciz "sif17"
t27_l340: .asciz "sif18"
t27_l341: .asciz "sif99"
t27_l342: .asciz "sttm1"
t27_l343: .asciz "stt0"
t27_l344: .asciz "stt1"
t27_l345: .asciz "stt2"
t27_l346: .asciz "stt3"
t27_l347: .asciz "stt4"
t27_l348: .asciz "stt7"
t27_l349: .asciz "stt10"
t27_l350: .asciz "stt13"
t27_l351: .asciz "stt14"
t27_l352: .asciz "stt16"
t27_l353: .asciz "stt17"
t27_l354: .asciz "stt99"
t27_l355: .asciz "sfsm1"
t27_l356: .asciz "sfs0"
t27_l357: .asciz "sfs4"
t27_l358: .asciz "sfs13"
t27_l359: .asciz "sfs16"
t27_l360: .asciz "sfs17"
t27_l361: .asciz "sfs99"
t27_l362: .asciz "sckm1"
t27_l363: .asciz "sck0"
t27_l364: .asciz "sck13"
t27_l365: .asciz "sck27"
t27_l366: .asciz "sck28"
t27_l367: .asciz "sck99"
t27_l368: .asciz "siom1"
t27_l369: .asciz "sbom1"
t27_l370: .asciz "sfdm1"
t27_l371: .asciz "ssmm1"
t27_l372: .asciz "sprm1"
t27_l373: .asciz "sio0"
t27_l374: .asciz "sbo0"
t27_l375: .asciz "sfd0"
t27_l376: .asciz "ssm0"
t27_l377: .asciz "spr0"
t27_l378: .asciz "sio1"
t27_l379: .asciz "sbo1"
t27_l380: .asciz "sfd1"
t27_l381: .asciz "ssm1"
t27_l382: .asciz "spr1"
t27_l383: .asciz "sio2"
t27_l384: .asciz "sbo2"
t27_l385: .asciz "sfd2"
t27_l386: .asciz "ssm2"
t27_l387: .asciz "spr2"
t27_l388: .asciz "sio3"
t27_l389: .asciz "sbo3"
t27_l390: .asciz "sfd3"
t27_l391: .asciz "ssm3"
t27_l392: .asciz "spr3"
t27_l393: .asciz "sio4"
t27_l394: .asciz "sbo4"
t27_l395: .asciz "sfd4"
t27_l396: .asciz "ssm4"
t27_l397: .asciz "spr4"
t27_l398: .asciz "sio5"
t27_l399: .asciz "sbo5"
t27_l400: .asciz "sfd5"
t27_l401: .asciz "ssm5"
t27_l402: .asciz "spr5"
t27_l403: .asciz "sio6"
t27_l404: .asciz "sbo6"
t27_l405: .asciz "sfd6"
t27_l406: .asciz "ssm6"
t27_l407: .asciz "spr6"
t27_l408: .asciz "sio7"
t27_l409: .asciz "sbo7"
t27_l410: .asciz "sfd7"
t27_l411: .asciz "ssm7"
t27_l412: .asciz "spr7"
t27_l413: .asciz "sio8"
t27_l414: .asciz "sbo8"
t27_l415: .asciz "sfd8"
t27_l416: .asciz "ssm8"
t27_l417: .asciz "spr8"
t27_l418: .asciz "sio9"
t27_l419: .asciz "sbo9"
t27_l420: .asciz "sfd9"
t27_l421: .asciz "ssm9"
t27_l422: .asciz "spr9"
t27_l423: .asciz "sio10"
t27_l424: .asciz "sbo10"
t27_l425: .asciz "sfd10"
t27_l426: .asciz "ssm10"
t27_l427: .asciz "spr10"
t27_l428: .asciz "sio11"
t27_l429: .asciz "sbo11"
t27_l430: .asciz "sfd11"
t27_l431: .asciz "ssm11"
t27_l432: .asciz "spr11"
t27_l433: .asciz "sio12"
t27_l434: .asciz "sbo12"
t27_l435: .asciz "sfd12"
t27_l436: .asciz "ssm12"
t27_l437: .asciz "spr12"
t27_l438: .asciz "sio13"
t27_l439: .asciz "sbo13"
t27_l440: .asciz "sfd13"
t27_l441: .asciz "ssm13"
t27_l442: .asciz "spr13"
t27_l443: .asciz "sio14"
t27_l444: .asciz "sbo14"
t27_l445: .asciz "sfd14"
t27_l446: .asciz "ssm14"
t27_l447: .asciz "spr14"
t27_l448: .asciz "sio15"
t27_l449: .asciz "sbo15"
t27_l450: .asciz "sfd15"
t27_l451: .asciz "ssm15"
t27_l452: .asciz "spr15"
t27_l453: .asciz "sio16"
t27_l454: .asciz "sbo16"
t27_l455: .asciz "sfd16"
t27_l456: .asciz "ssm16"
t27_l457: .asciz "spr16"
t27_l458: .asciz "sio17"
t27_l459: .asciz "sbo17"
t27_l460: .asciz "sfd17"
t27_l461: .asciz "ssm17"
t27_l462: .asciz "spr17"
t27_l463: .asciz "sio18"
t27_l464: .asciz "sbo18"
t27_l465: .asciz "sfd18"
t27_l466: .asciz "ssm18"
t27_l467: .asciz "spr18"
t27_l468: .asciz "sio19"
t27_l469: .asciz "sbo19"
t27_l470: .asciz "sfd19"
t27_l471: .asciz "ssm19"
t27_l472: .asciz "spr19"
t27_l473: .asciz "sio20"
t27_l474: .asciz "sbo20"
t27_l475: .asciz "sfd20"
t27_l476: .asciz "ssm20"
t27_l477: .asciz "spr20"
t27_l478: .asciz "sio21"
t27_l479: .asciz "sbo21"
t27_l480: .asciz "sfd21"
t27_l481: .asciz "ssm21"
t27_l482: .asciz "spr21"
t27_l483: .asciz "sio22"
t27_l484: .asciz "sbo22"
t27_l485: .asciz "sfd22"
t27_l486: .asciz "ssm22"
t27_l487: .asciz "spr22"
t27_l488: .asciz "sio23"
t27_l489: .asciz "sbo23"
t27_l490: .asciz "sfd23"
t27_l491: .asciz "ssm23"
t27_l492: .asciz "spr23"
t27_l493: .asciz "sio24"
t27_l494: .asciz "sbo24"
t27_l495: .asciz "sfd24"
t27_l496: .asciz "ssm24"
t27_l497: .asciz "spr24"
t27_l498: .asciz "sio25"
t27_l499: .asciz "sbo25"
t27_l500: .asciz "sfd25"
t27_l501: .asciz "ssm25"
t27_l502: .asciz "spr25"
t27_l503: .asciz "sio26"
t27_l504: .asciz "sbo26"
t27_l505: .asciz "sfd26"
t27_l506: .asciz "ssm26"
t27_l507: .asciz "spr26"
t27_l508: .asciz "sio27"
t27_l509: .asciz "sbo27"
t27_l510: .asciz "sfd27"
t27_l511: .asciz "ssm27"
t27_l512: .asciz "spr27"
t27_l513: .asciz "sio28"
t27_l514: .asciz "sbo28"
t27_l515: .asciz "sfd28"
t27_l516: .asciz "ssm28"
t27_l517: .asciz "spr28"
t27_l518: .asciz "ska0_0"
t27_l519: .asciz "ssp0_0"
t27_l520: .asciz "skf0_0"
t27_l521: .asciz "sct0_0"
t27_l522: .asciz "srs0_0"
t27_l523: .asciz "sto0_0"
t27_l524: .asciz "ska1_0"
t27_l525: .asciz "ssp1_0"
t27_l526: .asciz "skf1_0"
t27_l527: .asciz "sct1_0"
t27_l528: .asciz "srs1_0"
t27_l529: .asciz "sto1_0"
t27_l530: .asciz "ska2_0"
t27_l531: .asciz "ssp2_0"
t27_l532: .asciz "skf2_0"
t27_l533: .asciz "sct2_0"
t27_l534: .asciz "srs2_0"
t27_l535: .asciz "sto2_0"
t27_l536: .asciz "ska3_0"
t27_l537: .asciz "ssp3_0"
t27_l538: .asciz "skf3_0"
t27_l539: .asciz "sct3_0"
t27_l540: .asciz "srs3_0"
t27_l541: .asciz "sto3_0"
t27_l542: .asciz "ska0_7"
t27_l543: .asciz "ssp0_7"
t27_l544: .asciz "skf0_7"
t27_l545: .asciz "sct0_7"
t27_l546: .asciz "srs0_7"
t27_l547: .asciz "sto0_7"
t27_l548: .asciz "ska1_7"
t27_l549: .asciz "ssp1_7"
t27_l550: .asciz "skf1_7"
t27_l551: .asciz "sct1_7"
t27_l552: .asciz "srs1_7"
t27_l553: .asciz "sto1_7"
t27_l554: .asciz "ska2_7"
t27_l555: .asciz "ssp2_7"
t27_l556: .asciz "skf2_7"
t27_l557: .asciz "sct2_7"
t27_l558: .asciz "srs2_7"
t27_l559: .asciz "sto2_7"
t27_l560: .asciz "ska3_7"
t27_l561: .asciz "ssp3_7"
t27_l562: .asciz "skf3_7"
t27_l563: .asciz "sct3_7"
t27_l564: .asciz "srs3_7"
t27_l565: .asciz "sto3_7"
t27_l566: .asciz "ska0_13"
t27_l567: .asciz "ssp0_13"
t27_l568: .asciz "skf0_13"
t27_l569: .asciz "sct0_13"
t27_l570: .asciz "srs0_13"
t27_l571: .asciz "sto0_13"
t27_l572: .asciz "ska1_13"
t27_l573: .asciz "ssp1_13"
t27_l574: .asciz "skf1_13"
t27_l575: .asciz "sct1_13"
t27_l576: .asciz "srs1_13"
t27_l577: .asciz "sto1_13"
t27_l578: .asciz "ska2_13"
t27_l579: .asciz "ssp2_13"
t27_l580: .asciz "skf2_13"
t27_l581: .asciz "sct2_13"
t27_l582: .asciz "srs2_13"
t27_l583: .asciz "sto2_13"
t27_l584: .asciz "ska3_13"
t27_l585: .asciz "ssp3_13"
t27_l586: .asciz "skf3_13"
t27_l587: .asciz "sct3_13"
t27_l588: .asciz "srs3_13"
t27_l589: .asciz "sto3_13"
t27_l590: .asciz "ska0_19"
t27_l591: .asciz "ssp0_19"
t27_l592: .asciz "skf0_19"
t27_l593: .asciz "sct0_19"
t27_l594: .asciz "srs0_19"
t27_l595: .asciz "sto0_19"
t27_l596: .asciz "ska1_19"
t27_l597: .asciz "ssp1_19"
t27_l598: .asciz "skf1_19"
t27_l599: .asciz "sct1_19"
t27_l600: .asciz "srs1_19"
t27_l601: .asciz "sto1_19"
t27_l602: .asciz "ska2_19"
t27_l603: .asciz "ssp2_19"
t27_l604: .asciz "skf2_19"
t27_l605: .asciz "sct2_19"
t27_l606: .asciz "srs2_19"
t27_l607: .asciz "sto2_19"
t27_l608: .asciz "ska3_19"
t27_l609: .asciz "ssp3_19"
t27_l610: .asciz "skf3_19"
t27_l611: .asciz "sct3_19"
t27_l612: .asciz "srs3_19"
t27_l613: .asciz "sto3_19"
t27_l614: .asciz "ska0_28"
t27_l615: .asciz "ssp0_28"
t27_l616: .asciz "skf0_28"
t27_l617: .asciz "sct0_28"
t27_l618: .asciz "srs0_28"
t27_l619: .asciz "sto0_28"
t27_l620: .asciz "ska1_28"
t27_l621: .asciz "ssp1_28"
t27_l622: .asciz "skf1_28"
t27_l623: .asciz "sct1_28"
t27_l624: .asciz "srs1_28"
t27_l625: .asciz "sto1_28"
t27_l626: .asciz "ska2_28"
t27_l627: .asciz "ssp2_28"
t27_l628: .asciz "skf2_28"
t27_l629: .asciz "sct2_28"
t27_l630: .asciz "srs2_28"
t27_l631: .asciz "sto2_28"
t27_l632: .asciz "ska3_28"
t27_l633: .asciz "ssp3_28"
t27_l634: .asciz "skf3_28"
t27_l635: .asciz "sct3_28"
t27_l636: .asciz "srs3_28"
t27_l637: .asciz "sto3_28"
t27_l638: .asciz "soim1"
t27_l639: .asciz "srvm1"
t27_l640: .asciz "sxpm1"
t27_l641: .asciz "sitm1"
t27_l642: .asciz "soi0"
t27_l643: .asciz "srv0"
t27_l644: .asciz "sxp0"
t27_l645: .asciz "sit0"
t27_l646: .asciz "soi1"
t27_l647: .asciz "srv1"
t27_l648: .asciz "sxp1"
t27_l649: .asciz "sit1"
t27_l650: .asciz "soi2"
t27_l651: .asciz "srv2"
t27_l652: .asciz "sxp2"
t27_l653: .asciz "sit2"
t27_l654: .asciz "soi3"
t27_l655: .asciz "srv3"
t27_l656: .asciz "sxp3"
t27_l657: .asciz "sit3"
t27_l658: .asciz "soi4"
t27_l659: .asciz "srv4"
t27_l660: .asciz "sxp4"
t27_l661: .asciz "sit4"
t27_l662: .asciz "soi5"
t27_l663: .asciz "srv5"
t27_l664: .asciz "sxp5"
t27_l665: .asciz "sit5"
t27_l666: .asciz "soi6"
t27_l667: .asciz "srv6"
t27_l668: .asciz "sxp6"
t27_l669: .asciz "sit6"
t27_l670: .asciz "soi7"
t27_l671: .asciz "srv7"
t27_l672: .asciz "sxp7"
t27_l673: .asciz "sit7"
t27_l674: .asciz "soi8"
t27_l675: .asciz "srv8"
t27_l676: .asciz "sxp8"
t27_l677: .asciz "sit8"
t27_l678: .asciz "soi9"
t27_l679: .asciz "srv9"
t27_l680: .asciz "sxp9"
t27_l681: .asciz "sit9"
t27_l682: .asciz "soi10"
t27_l683: .asciz "srv10"
t27_l684: .asciz "sxp10"
t27_l685: .asciz "sit10"
t27_l686: .asciz "soi11"
t27_l687: .asciz "srv11"
t27_l688: .asciz "sxp11"
t27_l689: .asciz "sit11"
t27_l690: .asciz "soi12"
t27_l691: .asciz "srv12"
t27_l692: .asciz "sxp12"
t27_l693: .asciz "sit12"
t27_l694: .asciz "soi13"
t27_l695: .asciz "srv13"
t27_l696: .asciz "sxp13"
t27_l697: .asciz "sit13"
t27_l698: .asciz "soi14"
t27_l699: .asciz "srv14"
t27_l700: .asciz "sxp14"
t27_l701: .asciz "sit14"
t27_l702: .asciz "soi15"
t27_l703: .asciz "srv15"
t27_l704: .asciz "sxp15"
t27_l705: .asciz "sit15"
t27_l706: .asciz "soi16"
t27_l707: .asciz "srv16"
t27_l708: .asciz "sxp16"
t27_l709: .asciz "sit16"
t27_l710: .asciz "soi17"
t27_l711: .asciz "srv17"
t27_l712: .asciz "sxp17"
t27_l713: .asciz "sit17"
t27_l714: .asciz "soi18"
t27_l715: .asciz "srv18"
t27_l716: .asciz "sxp18"
t27_l717: .asciz "sit18"
t27_l718: .asciz "soi19"
t27_l719: .asciz "srv19"
t27_l720: .asciz "sxp19"
t27_l721: .asciz "sit19"
t27_l722: .asciz "soi20"
t27_l723: .asciz "srv20"
t27_l724: .asciz "sxp20"
t27_l725: .asciz "sit20"
t27_l726: .asciz "soi21"
t27_l727: .asciz "srv21"
t27_l728: .asciz "sxp21"
t27_l729: .asciz "sit21"
t27_l730: .asciz "soi22"
t27_l731: .asciz "srv22"
t27_l732: .asciz "sxp22"
t27_l733: .asciz "sit22"
t27_l734: .asciz "soi23"
t27_l735: .asciz "srv23"
t27_l736: .asciz "sxp23"
t27_l737: .asciz "sit23"
t27_l738: .asciz "soi24"
t27_l739: .asciz "srv24"
t27_l740: .asciz "sxp24"
t27_l741: .asciz "sit24"
t27_l742: .asciz "soi25"
t27_l743: .asciz "srv25"
t27_l744: .asciz "sxp25"
t27_l745: .asciz "sit25"
t27_l746: .asciz "soi26"
t27_l747: .asciz "srv26"
t27_l748: .asciz "sxp26"
t27_l749: .asciz "sit26"
t27_l750: .asciz "soi27"
t27_l751: .asciz "srv27"
t27_l752: .asciz "sxp27"
t27_l753: .asciz "sit27"
t27_l754: .asciz "soi28"
t27_l755: .asciz "srv28"
t27_l756: .asciz "sxp28"
t27_l757: .asciz "sit28"
t27_l758: .asciz "soc0_5"
t27_l759: .asciz "soc0_0"
t27_l760: .asciz "soc28_5"
t27_l761: .asciz "socm1_5"
t27_l762: .asciz "soc13_3"
t27_l763: .asciz "sxf0_3"
t27_l764: .asciz "sxf13_2"
t27_l765: .asciz "sxf0_0"
t27_l766: .asciz "sxf28_3"
t27_l767: .asciz "sxf28_0"
t27_l768: .asciz "sxom1"
t27_l769: .asciz "sxo0"
t27_l770: .asciz "sxo1"
t27_l771: .asciz "sxo9"
t27_l772: .asciz "sxo10"
t27_l773: .asciz "sxo11"
t27_l774: .asciz "sxo21"
t27_l775: .asciz "sxo100"
t27_l776: .asciz "scs1_0_64_1"
t27_l777: .asciz "scs0_0_64_1"
t27_l778: .asciz "scs1_64_64_1"
t27_l779: .asciz "scs1_0_64_0"
t27_l780: .asciz "scs1_63_64_100"
t27_l781: .asciz "sfc1600_200"
t27_l782: .asciz "sfl1600_200"
t27_l783: .asciz "sfc300_200"
t27_l784: .asciz "sfl300_200"
t27_l785: .asciz "sfc100_200"
t27_l786: .asciz "sfl100_200"
t27_l787: .asciz "sfc0_200"
t27_l788: .asciz "sfl0_200"
t27_l789: .asciz "sfc1600_0"
t27_l790: .asciz "sfl1600_0"
t27_l791: .asciz "sfc67_200"
t27_l792: .asciz "sfl67_200"
t27_l793: .asciz "sfn800_200"
t27_l794: .asciz "sfn801_200"
t27_l795: .asciz "sfn0_200"
t27_l796: .asciz "sfn100_0"
t27_l797: .asciz "sfn67_67"
t27_l798: .asciz "sfn1601_1600"
t27_l799: .asciz "sfb200_8_1600"
t27_l800: .asciz "sfb200_9_1600"
t27_l801: .asciz "sfb100_10_1600"
t27_l802: .asciz "sfb0_1_100"
t27_l803: .asciz "sfb200_0_100"
t27_l804: .asciz "sfb200_1_0"
t27_l805: .asciz "sfe1600_200"
t27_l806: .asciz "sfe67_200"
t27_l807: .asciz "sfe100_100"
t27_l808: .asciz "sfe0_200"
t27_l809: .asciz "sfe1600_0"
t27_l810: .asciz "sfe300_200"
t27_l811: .asciz "stn0_3_0"
t27_l812: .asciz "stn0_3_1"
t27_l813: .asciz "stn13_2_2"
t27_l814: .asciz "stn13_2_1"
t27_l815: .asciz "stn28_3_0"
t27_l816: .asciz "stn0_0_0"
t27_l817: .asciz "stn0_m1_0"
t27_l818: .asciz "stn13_4_2"
t27_l819: .asciz "srt50_0_0"
t27_l820: .asciz "srt0_0_0"
t27_l821: .asciz "srt200_0_0"
t27_l822: .asciz "srt250_0_0"
t27_l823: .asciz "srtm5_0_0"
t27_l824: .asciz "srt0_28_0"
t27_l825: .asciz "srt50_0_1"
t27_l826: .asciz "slp50_200"
t27_l827: .asciz "slp0_200"
t27_l828: .asciz "slp200_200"
t27_l829: .asciz "slp250_200"
t27_l830: .asciz "slpm1_200"
t27_l831: .asciz "slp50_0"
t27_l832: .asciz "scp100_200"
t27_l833: .asciz "scp0_200"
t27_l834: .asciz "scp250_200"
t27_l835: .asciz "scp100_0"
t27_l836: .asciz "scpm5_200"
t27_l837: .asciz "scp1_3"
t27_l838: .asciz "scst0_0"
t27_l839: .asciz "scst1_0"
t27_l840: .asciz "scst2_13"
t27_l841: .asciz "scst1_13"
t27_l842: .asciz "scst0_28"
t27_l843: .asciz "scst2_28"
t27_l844: .asciz "scst3_0"
t27_l845: .asciz "sca10_200_2"
t27_l846: .asciz "sca199_200_4"
t27_l847: .asciz "sca0_200_0"
t27_l848: .asciz "sca10_0_2"
t27_l849: .asciz "scam5_200_2"
t27_l850: .asciz "sca50_100_60"
t27_l851: .asciz "smelt_hopper_cooldown"
t27_l852: .asciz "smelt_furnace_slots"
t27_l853: .asciz "smelt_max_stack"
t27_l854: .asciz "smelt_lit_total_ticks"
t27_l855: .asciz "ssl0_100"
t27_l856: .asciz "ssl100_0"
t27_l857: .asciz "ssl100_100"
t27_l858: .asciz "ssl0_0"
t27_l859: .asciz "sslm1_5"
t27_l860: .asciz "sen0_0_0"
t27_l861: .asciz "sen0_100_0"
t27_l862: .asciz "sen0_100_1"
t27_l863: .asciz "sen100_0_0"
t27_l864: .asciz "sen0_0_1"
t27_l865: .asciz "snl100_0"
t27_l866: .asciz "snl0_100"
t27_l867: .asciz "snl1_100"
t27_l868: .asciz "snl0_0"
t27_l869: .asciz "snl50_0"
t27_l870: .asciz "sla100_0"
t27_l871: .asciz "sla0_100"
t27_l872: .asciz "sla50_100"
t27_l873: .asciz "sla0_0"
t27_l874: .asciz "sid0_0"
t27_l875: .asciz "sid1_0"
t27_l876: .asciz "sid0_1"
t27_l877: .asciz "sid1_1"
t27_l878: .asciz "sos10_5_64"
t27_l879: .asciz "sos60_10_64"
t27_l880: .asciz "sos64_0_64"
t27_l881: .asciz "sosm5_3_64"
t27_l882: .asciz "sos10_5_0"
t27_l883: .asciz "sos10_m20_64"
t27_l884: .asciz "sic10_3"
t27_l885: .asciz "sic3_3"
t27_l886: .asciz "sic2_5"
t27_l887: .asciz "sic10_0"
t27_l888: .asciz "sic10_m1"
t27_l889: .asciz "sic0_3"
t27_l890: .asciz "sbp10_0_64"
t27_l891: .asciz "sbp70_60_64"
t27_l892: .asciz "sbp10_64_64"
t27_l893: .asciz "sbp0_0_64"
t27_l894: .asciz "sbp10_0_0"
t27_l895: .asciz "sbpm5_0_64"
t27_l896: .asciz "sfq8_0_0_4"
t27_l897: .asciz "sfq9_0_0_4"
t27_l898: .asciz "sfq3_0_1_4"
t27_l899: .asciz "sfq100_0_0_10"
t27_l900: .asciz "sfq0_0_0_4"
t27_l901: .asciz "sfq8_0_0_99"
t27_l902: .asciz "sfq1_13_2_4"
t27_l903: .asciz "sxb3_0"
t27_l904: .asciz "sxb2_13"
t27_l905: .asciz "sxb0_0"
t27_l906: .asciz "sxb28_3"
t27_l907: .asciz "sxbm1_0"
t27_l908: .asciz "sf14_0_0"
t27_l909: .asciz "sf10_0_0"
t27_l910: .asciz "sf10_0_1"
t27_l911: .asciz "sf10_0_2"
t27_l912: .asciz "sf113_2_0"
t27_l913: .asciz "sf128_0_0"
t27_l914: .asciz "sf199_0_0"
t27_l915: .asciz "wvsm1"
t27_l916: .asciz "wvs0"
t27_l917: .asciz "wvs1"
t27_l918: .asciz "wvs2"
t27_l919: .asciz "wvs3"
t27_l920: .asciz "wcl0_30_20"
t27_l921: .asciz "wcl29_30_20"
t27_l922: .asciz "wcl30_30_20"
t27_l923: .asciz "wcl49_30_20"
t27_l924: .asciz "wcl50_30_20"
t27_l925: .asciz "wcl99_30_20"
t27_l926: .asciz "wclm5_30_20"
t27_l927: .asciz "wcl99_120_20"
t27_l928: .asciz "wcl50_30_150"
t27_l929: .asciz "wcl100_30_150"
t27_l930: .asciz "wcl30_30_20"
t27_l931: .asciz "wcl0_0_0"
t27_l932: .asciz "wnsm1_m1"
t27_l933: .asciz "wnsm1_0"
t27_l934: .asciz "wnsm1_19"
t27_l935: .asciz "wnsm1_20"
t27_l936: .asciz "wnsm1_29"
t27_l937: .asciz "wnsm1_30"
t27_l938: .asciz "wnsm1_39"
t27_l939: .asciz "wnsm1_40"
t27_l940: .asciz "wnsm1_49"
t27_l941: .asciz "wnsm1_50"
t27_l942: .asciz "wnsm1_99"
t27_l943: .asciz "wnsm1_150"
t27_l944: .asciz "wns0_m1"
t27_l945: .asciz "wns0_0"
t27_l946: .asciz "wns0_19"
t27_l947: .asciz "wns0_20"
t27_l948: .asciz "wns0_29"
t27_l949: .asciz "wns0_30"
t27_l950: .asciz "wns0_39"
t27_l951: .asciz "wns0_40"
t27_l952: .asciz "wns0_49"
t27_l953: .asciz "wns0_50"
t27_l954: .asciz "wns0_99"
t27_l955: .asciz "wns0_150"
t27_l956: .asciz "wns1_m1"
t27_l957: .asciz "wns1_0"
t27_l958: .asciz "wns1_19"
t27_l959: .asciz "wns1_20"
t27_l960: .asciz "wns1_29"
t27_l961: .asciz "wns1_30"
t27_l962: .asciz "wns1_39"
t27_l963: .asciz "wns1_40"
t27_l964: .asciz "wns1_49"
t27_l965: .asciz "wns1_50"
t27_l966: .asciz "wns1_99"
t27_l967: .asciz "wns1_150"
t27_l968: .asciz "wns2_m1"
t27_l969: .asciz "wns2_0"
t27_l970: .asciz "wns2_19"
t27_l971: .asciz "wns2_20"
t27_l972: .asciz "wns2_29"
t27_l973: .asciz "wns2_30"
t27_l974: .asciz "wns2_39"
t27_l975: .asciz "wns2_40"
t27_l976: .asciz "wns2_49"
t27_l977: .asciz "wns2_50"
t27_l978: .asciz "wns2_99"
t27_l979: .asciz "wns2_150"
t27_l980: .asciz "wns3_m1"
t27_l981: .asciz "wns3_0"
t27_l982: .asciz "wns3_19"
t27_l983: .asciz "wns3_20"
t27_l984: .asciz "wns3_29"
t27_l985: .asciz "wns3_30"
t27_l986: .asciz "wns3_39"
t27_l987: .asciz "wns3_40"
t27_l988: .asciz "wns3_49"
t27_l989: .asciz "wns3_50"
t27_l990: .asciz "wns3_99"
t27_l991: .asciz "wns3_150"
t27_l992: .asciz "wrv0_10_3"
t27_l993: .asciz "wrv9_10_3"
t27_l994: .asciz "wrv20_10_3"
t27_l995: .asciz "wrv11_10_3"
t27_l996: .asciz "wrv5_5_3"
t27_l997: .asciz "wrv0_10_m3"
t27_l998: .asciz "wrv10_0_4"
t27_l999: .asciz "wrv2_0_4"
t27_l1000: .asciz "wrv0_10_0"
t27_l1001: .asciz "wrl0_50"
t27_l1002: .asciz "wrl1_50"
t27_l1003: .asciz "wrl2_150"
t27_l1004: .asciz "wrl1_m5"
t27_l1005: .asciz "wrl9_50"
t27_l1006: .asciz "wrl2_100"
t27_l1007: .asciz "wts2_70"
t27_l1008: .asciz "wts1_70"
t27_l1009: .asciz "wts2_150"
t27_l1010: .asciz "wts2_m5"
t27_l1011: .asciz "wts0_50"
t27_l1012: .asciz "wsd0_100"
t27_l1013: .asciz "wsd1_100"
t27_l1014: .asciz "wsd1_75"
t27_l1015: .asciz "wsd2_100"
t27_l1016: .asciz "wsd2_33"
t27_l1017: .asciz "wsd1_150"
t27_l1018: .asciz "wsd2_m1"
t27_l1019: .asciz "wpk1000_1"
t27_l1020: .asciz "wpk1499_1"
t27_l1021: .asciz "wpk1500_1"
t27_l1022: .asciz "wpk3000_1"
t27_l1023: .asciz "wpk1000_0"
t27_l1024: .asciz "wpkm500_1"
t27_l1025: .asciz "wis1000_1"
t27_l1026: .asciz "wis1500_1"
t27_l1027: .asciz "wis1000_0"
t27_l1028: .asciz "wis1499_1"
t27_l1029: .asciz "wbp1000_0"
t27_l1030: .asciz "wbp1000_1"
t27_l1031: .asciz "wbp1500_1"
t27_l1032: .asciz "wbp3000_1"
t27_l1033: .asciz "wbp1499_1"
t27_l1034: .asciz "wfw1000_1_10"
t27_l1035: .asciz "wfw1499_1_0"
t27_l1036: .asciz "wfw1500_1_10"
t27_l1037: .asciz "wfw1000_0_10"
t27_l1038: .asciz "wfw1000_1_11"
t27_l1039: .asciz "wfw1500_0_11"
t27_l1040: .asciz "wmi1500_0"
t27_l1041: .asciz "wmi2000_15"
t27_l1042: .asciz "wmi1000_10"
t27_l1043: .asciz "wmi1499_5"
t27_l1044: .asciz "wmi1000_11"
t27_l1045: .asciz "wmi1000_10"
t27_l1046: .asciz "wmi1500_20"
t27_l1047: .asciz "wre1_1"
t27_l1048: .asciz "wre1_0"
t27_l1049: .asciz "wre0_1"
t27_l1050: .asciz "wre0_0"
t27_l1051: .asciz "wch0_3"
t27_l1052: .asciz "wch100_0"
t27_l1053: .asciz "wch100_1"
t27_l1054: .asciz "wch100_2"
t27_l1055: .asciz "wch100_3"
t27_l1056: .asciz "wch150_3"
t27_l1057: .asciz "wch50_3"
t27_l1058: .asciz "wch1_3"
t27_l1059: .asciz "wch2_3"
t27_l1060: .asciz "wch100_9"
t27_l1061: .asciz "wch7_2"
t27_l1062: .asciz "wch33_1"
t27_l1063: .asciz "wls0_1"
t27_l1064: .asciz "wls0_0"
t27_l1065: .asciz "wls5_10"
t27_l1066: .asciz "wls9_10"
t27_l1067: .asciz "wls10_10"
t27_l1068: .asciz "wls5000_5000"
t27_l1069: .asciz "wlsm1_0"
t27_l1070: .asciz "wls10000_10000"
t27_l1071: .asciz "wls20000_10000"
t27_l1072: .asciz "wls4999_5000"
t27_l1073: .asciz "wlfm1"
t27_l1074: .asciz "wlf0"
t27_l1075: .asciz "wlf1"
t27_l1076: .asciz "wlf2"
t27_l1077: .asciz "wlf3"
t27_l1078: .asciz "wlf9"
t27_l1079: .asciz "wldm1"
t27_l1080: .asciz "wld0"
t27_l1081: .asciz "wld1"
t27_l1082: .asciz "wld2"
t27_l1083: .asciz "wld3"
t27_l1084: .asciz "wld9"
t27_l1085: .asciz "wthr_lightning_search_radius"
t27_l1086: .asciz "wthr_lightning_radius"
t27_l1087: .asciz "wthr_thunder_interval_ticks"
t27_l1088: .asciz "wthr_rain_default_ticks"
t27_l1089: .asciz "wthr_rain_span_ticks"
t27_l1090: .asciz "wthr_thunder_span_ticks"
t27_l1091: .asciz "wthr_clear_default_ticks"
t27_l1092: .asciz "wthr_clear_span_ticks"
t27_l1093: .asciz "wdr6000_6000_0"
t27_l1094: .asciz "wdr6000_6000_5999"
t27_l1095: .asciz "wdr6000_6000_6000"
t27_l1096: .asciz "wdr6000_6000_m1"
t27_l1097: .asciz "wdr100_0_7"
t27_l1098: .asciz "wdr0_10_m1"
t27_l1099: .asciz "wdr100_10_m21"
t27_l1100: .asciz "wrm100_30"
t27_l1101: .asciz "wrm100_100"
t27_l1102: .asciz "wrm100_150"
t27_l1103: .asciz "wrm0_5"
t27_l1104: .asciz "wrm100_m5"
t27_l1105: .asciz "wrm100_0"
t27_l1106: .asciz "wsc0_0"
t27_l1107: .asciz "wscm1_0"
t27_l1108: .asciz "wsc100_100"
t27_l1109: .asciz "wsc100_99"
t27_l1110: .asciz "wsc5_4"
t27_l1111: .asciz "wccm1"
t27_l1112: .asciz "wfcm1"
t27_l1113: .asciz "wchhm1"
t27_l1114: .asciz "wcsm1"
t27_l1115: .asciz "wwpm1"
t27_l1116: .asciz "wcc0"
t27_l1117: .asciz "wfc0"
t27_l1118: .asciz "wchh0"
t27_l1119: .asciz "wcs0"
t27_l1120: .asciz "wwp0"
t27_l1121: .asciz "wcc1"
t27_l1122: .asciz "wfc1"
t27_l1123: .asciz "wchh1"
t27_l1124: .asciz "wcs1"
t27_l1125: .asciz "wwp1"
t27_l1126: .asciz "wcc2"
t27_l1127: .asciz "wfc2"
t27_l1128: .asciz "wchh2"
t27_l1129: .asciz "wcs2"
t27_l1130: .asciz "wwp2"
t27_l1131: .asciz "wcc3"
t27_l1132: .asciz "wfc3"
t27_l1133: .asciz "wchh3"
t27_l1134: .asciz "wcs3"
t27_l1135: .asciz "wwp3"
t27_l1136: .asciz "wtc255_80"
t27_l1137: .asciz "wtc255_60"
t27_l1138: .asciz "wtc255_150"
t27_l1139: .asciz "wtc255_m5"
t27_l1140: .asciz "wtcm5_100"
t27_l1141: .asciz "wtc300_100"
t27_l1142: .asciz "wtc100_0"
t27_l1143: .asciz "wtc128_60"
t27_l1144: .asciz "wtc200_80"
t27_l1145: .asciz "wst8453952_0"
t27_l1146: .asciz "wst8453952_1"
t27_l1147: .asciz "wst8453952_2"
t27_l1148: .asciz "wst1193046_1"
t27_l1149: .asciz "wst16777215_2"
t27_l1150: .asciz "wst0_1"
t27_l1151: .asciz "wrp50_100_100"
t27_l1152: .asciz "wrp100_200_300"
t27_l1153: .asciz "wrp0_100_100"
t27_l1154: .asciz "wrp150_100_100"
t27_l1155: .asciz "wrp50_0_100"
t27_l1156: .asciz "wrp50_100_m1"
t27_l1157: .asciz "wrp100_1_1"
t27_l1158: .asciz "wrp100_10_10"
t27_l1159: .asciz "wrvlm1"
t27_l1160: .asciz "wrvl0"
t27_l1161: .asciz "wrvl50"
t27_l1162: .asciz "wrvl100"
t27_l1163: .asciz "wrvl150"
t27_l1164: .asciz "wtdm1"
t27_l1165: .asciz "wtd0"
t27_l1166: .asciz "wtd16"
t27_l1167: .asciz "wtd17"
t27_l1168: .asciz "wtd34"
t27_l1169: .asciz "wtd100"
t27_l1170: .asciz "wtm2000_64"
t27_l1171: .asciz "wtm2000_0"
t27_l1172: .asciz "wtm2000_65"
t27_l1173: .asciz "wtm2000_100"
t27_l1174: .asciz "wtm0_100"
t27_l1175: .asciz "wtm1500_164"
t27_l1176: .asciz "wws0_100"
t27_l1177: .asciz "wws1_100"
t27_l1178: .asciz "wws2_100"
t27_l1179: .asciz "wws1_3"
t27_l1180: .asciz "wws2_0"
t27_l1181: .asciz "wws9_100"
t27_l1182: .asciz "wws2_1"
t27_l1183: .asciz "wsn1000_1_10_1"
t27_l1184: .asciz "wsn1499_1_0_1"
t27_l1185: .asciz "wsn1500_1_10_1"
t27_l1186: .asciz "wsn1000_0_10_1"
t27_l1187: .asciz "wsn1000_1_10_0"
t27_l1188: .asciz "wsn1000_1_11_1"
t27_l1189: .asciz "wsn1000_1_5_0"
t27_l1190: .asciz "wdn0"
t27_l1191: .asciz "wdn1"
t27_l1192: .asciz "wdn5"
t27_l1193: .asciz "wlfsm1"
t27_l1194: .asciz "wlfs0"
t27_l1195: .asciz "wlfs1"
t27_l1196: .asciz "wlfs2"
t27_l1197: .asciz "wlfs9"
t27_l1198: .asciz "wla2_50"
t27_l1199: .asciz "wla2_0"
t27_l1200: .asciz "wla1_50"
t27_l1201: .asciz "wla2_m1"
t27_l1202: .asciz "wla0_50"
t27_l1203: .asciz "wcp0_0"
t27_l1204: .asciz "wcp0_m5"
t27_l1205: .asciz "wcp1_50"
t27_l1206: .asciz "wcp0_50"
t27_l1207: .asciz "wcp0_0"
t27_l1208: .asciz "wsn2m1"
t27_l1209: .asciz "wsn20"
t27_l1210: .asciz "wsn22"
t27_l1211: .asciz "wsn23"
t27_l1212: .asciz "wis2m1"
t27_l1213: .asciz "wis20"
t27_l1214: .asciz "wis21"
t27_l1215: .asciz "wis22"
t27_l1216: .asciz "wis23"
t27_l1217: .asciz "wal100_50"
t27_l1218: .asciz "wal50_50"
t27_l1219: .asciz "wal1_5"
t27_l1220: .asciz "wal0_50"
t27_l1221: .asciz "wal50_0"
t27_l1222: .asciz "wal150_10"
t27_l1223: .asciz "wal33_3"
t27_l1224: .asciz "wcl215_0"
t27_l1225: .asciz "wcl20_10"
t27_l1226: .asciz "wcl220_20"
t27_l1227: .asciz "wcl2m5_m5"
t27_l1228: .asciz "wcl210_7"
t27_l1229: .asciz "wcl27_10"
t27_l1230: .asciz "wcl216_m1"
t27_l1231: .asciz "wfc1000_1_10_0"
t27_l1232: .asciz "wfc1000_1_11_10"
t27_l1233: .asciz "wfc1000_1_20_5"
t27_l1234: .asciz "wfc1000_1_8_20"
t27_l1235: .asciz "wfc1500_1_5_5"
t27_l1236: .asciz "wfc1000_0_5_5"
t27_l1237: .asciz "wfc1499_1_5_2"
t27_l1238: .asciz "wpa1000_1_1"
t27_l1239: .asciz "wpa1000_0_1"
t27_l1240: .asciz "wpa1000_1_0"
t27_l1241: .asciz "wpa2000_1_1"
t27_l1242: .asciz "wpa1000_1_m1"
t27_l1243: .asciz "wsl2000_64_1000"
t27_l1244: .asciz "wsl2000_100_1000"
t27_l1245: .asciz "wsl500_64_1000"
t27_l1246: .asciz "wsl3000_1000_1000"
t27_l1247: .asciz "wsl1500_64_1500"
t27_l1248: .asciz "wsl1500_65_1500"
t27_l1249: .asciz "wtt0_10_0_0_2"
t27_l1250: .asciz "wtt0_10_1_50_5"
t27_l1251: .asciz "wtt2_100_0_0_10"
t27_l1252: .asciz "wtt2_100_2_50_10"
t27_l1253: .asciz "wtt0_5_1_5_0"
t27_l1254: .asciz "wtt1_20_1_20_3"
t27_l1255: .asciz "wtt1_20_1_20_m3"
t27_l1256: .asciz "wicl0_50"
t27_l1257: .asciz "wicl1_0"
t27_l1258: .asciz "wicl1_50"
t27_l1259: .asciz "wicl2_0"
t27_l1260: .asciz "wicl2_1"
t27_l1261: .asciz "wicl0_0"
t27_l1262: .asciz "wth2_50"
t27_l1263: .asciz "wth2_49"
t27_l1264: .asciz "wth1_100"
t27_l1265: .asciz "wth2_51"
t27_l1266: .asciz "svcm1"
t27_l1267: .asciz "scrm1"
t27_l1268: .asciz "slum1"
t27_l1269: .asciz "sbbm1"
t27_l1270: .asciz "sccm1"
t27_l1271: .asciz "scdm1"
t27_l1272: .asciz "svc0"
t27_l1273: .asciz "scr0"
t27_l1274: .asciz "slu0"
t27_l1275: .asciz "sbb0"
t27_l1276: .asciz "scc0"
t27_l1277: .asciz "scd0"
t27_l1278: .asciz "svc1"
t27_l1279: .asciz "scr1"
t27_l1280: .asciz "slu1"
t27_l1281: .asciz "sbb1"
t27_l1282: .asciz "scc1"
t27_l1283: .asciz "scd1"
t27_l1284: .asciz "svc2"
t27_l1285: .asciz "scr2"
t27_l1286: .asciz "slu2"
t27_l1287: .asciz "sbb2"
t27_l1288: .asciz "scc2"
t27_l1289: .asciz "scd2"
t27_l1290: .asciz "svc3"
t27_l1291: .asciz "scr3"
t27_l1292: .asciz "slu3"
t27_l1293: .asciz "sbb3"
t27_l1294: .asciz "scc3"
t27_l1295: .asciz "scd3"
t27_l1296: .asciz "svc4"
t27_l1297: .asciz "scr4"
t27_l1298: .asciz "slu4"
t27_l1299: .asciz "sbb4"
t27_l1300: .asciz "scc4"
t27_l1301: .asciz "scd4"
t27_l1302: .asciz "svc5"
t27_l1303: .asciz "scr5"
t27_l1304: .asciz "slu5"
t27_l1305: .asciz "sbb5"
t27_l1306: .asciz "scc5"
t27_l1307: .asciz "scd5"
t27_l1308: .asciz "svc6"
t27_l1309: .asciz "scr6"
t27_l1310: .asciz "slu6"
t27_l1311: .asciz "sbb6"
t27_l1312: .asciz "scc6"
t27_l1313: .asciz "scd6"
t27_l1314: .asciz "svc7"
t27_l1315: .asciz "scr7"
t27_l1316: .asciz "slu7"
t27_l1317: .asciz "sbb7"
t27_l1318: .asciz "scc7"
t27_l1319: .asciz "scd7"
t27_l1320: .asciz "svc8"
t27_l1321: .asciz "scr8"
t27_l1322: .asciz "slu8"
t27_l1323: .asciz "sbb8"
t27_l1324: .asciz "scc8"
t27_l1325: .asciz "scd8"
t27_l1326: .asciz "svc9"
t27_l1327: .asciz "scr9"
t27_l1328: .asciz "slu9"
t27_l1329: .asciz "sbb9"
t27_l1330: .asciz "scc9"
t27_l1331: .asciz "scd9"
t27_l1332: .asciz "svc10"
t27_l1333: .asciz "scr10"
t27_l1334: .asciz "slu10"
t27_l1335: .asciz "sbb10"
t27_l1336: .asciz "scc10"
t27_l1337: .asciz "scd10"
t27_l1338: .asciz "svc11"
t27_l1339: .asciz "scr11"
t27_l1340: .asciz "slu11"
t27_l1341: .asciz "sbb11"
t27_l1342: .asciz "scc11"
t27_l1343: .asciz "scd11"
t27_l1344: .asciz "svc12"
t27_l1345: .asciz "scr12"
t27_l1346: .asciz "slu12"
t27_l1347: .asciz "sbb12"
t27_l1348: .asciz "scc12"
t27_l1349: .asciz "scd12"
t27_l1350: .asciz "svc13"
t27_l1351: .asciz "scr13"
t27_l1352: .asciz "slu13"
t27_l1353: .asciz "sbb13"
t27_l1354: .asciz "scc13"
t27_l1355: .asciz "scd13"
t27_l1356: .asciz "svc14"
t27_l1357: .asciz "scr14"
t27_l1358: .asciz "slu14"
t27_l1359: .asciz "sbb14"
t27_l1360: .asciz "scc14"
t27_l1361: .asciz "scd14"
t27_l1362: .asciz "svc15"
t27_l1363: .asciz "scr15"
t27_l1364: .asciz "slu15"
t27_l1365: .asciz "sbb15"
t27_l1366: .asciz "scc15"
t27_l1367: .asciz "scd15"
t27_l1368: .asciz "svc16"
t27_l1369: .asciz "scr16"
t27_l1370: .asciz "slu16"
t27_l1371: .asciz "sbb16"
t27_l1372: .asciz "scc16"
t27_l1373: .asciz "scd16"
t27_l1374: .asciz "svc99"
t27_l1375: .asciz "scr99"
t27_l1376: .asciz "slu99"
t27_l1377: .asciz "sbb99"
t27_l1378: .asciz "scc99"
t27_l1379: .asciz "scd99"
t27_l1380: .asciz "sdsvm1"
t27_l1381: .asciz "sslm1"
t27_l1382: .asciz "sssm1"
t27_l1383: .asciz "ssbm1"
t27_l1384: .asciz "sdim1"
t27_l1385: .asciz "srsim1_0"
t27_l1386: .asciz "srlim1_0"
t27_l1387: .asciz "srbim1_0"
t27_l1388: .asciz "srsim1_1"
t27_l1389: .asciz "srlim1_1"
t27_l1390: .asciz "srbim1_1"
t27_l1391: .asciz "sdsv0"
t27_l1392: .asciz "ssl0"
t27_l1393: .asciz "sss0"
t27_l1394: .asciz "ssb0"
t27_l1395: .asciz "sdi0"
t27_l1396: .asciz "srsi0_0"
t27_l1397: .asciz "srli0_0"
t27_l1398: .asciz "srbi0_0"
t27_l1399: .asciz "srsi0_1"
t27_l1400: .asciz "srli0_1"
t27_l1401: .asciz "srbi0_1"
t27_l1402: .asciz "sdsv1"
t27_l1403: .asciz "ssl1"
t27_l1404: .asciz "sss1"
t27_l1405: .asciz "ssb1"
t27_l1406: .asciz "sdi1"
t27_l1407: .asciz "srsi1_0"
t27_l1408: .asciz "srli1_0"
t27_l1409: .asciz "srbi1_0"
t27_l1410: .asciz "srsi1_1"
t27_l1411: .asciz "srli1_1"
t27_l1412: .asciz "srbi1_1"
t27_l1413: .asciz "sdsv2"
t27_l1414: .asciz "ssl2"
t27_l1415: .asciz "sss2"
t27_l1416: .asciz "ssb2"
t27_l1417: .asciz "sdi2"
t27_l1418: .asciz "srsi2_0"
t27_l1419: .asciz "srli2_0"
t27_l1420: .asciz "srbi2_0"
t27_l1421: .asciz "srsi2_1"
t27_l1422: .asciz "srli2_1"
t27_l1423: .asciz "srbi2_1"
t27_l1424: .asciz "sdsv3"
t27_l1425: .asciz "ssl3"
t27_l1426: .asciz "sss3"
t27_l1427: .asciz "ssb3"
t27_l1428: .asciz "sdi3"
t27_l1429: .asciz "srsi3_0"
t27_l1430: .asciz "srli3_0"
t27_l1431: .asciz "srbi3_0"
t27_l1432: .asciz "srsi3_1"
t27_l1433: .asciz "srli3_1"
t27_l1434: .asciz "srbi3_1"
t27_l1435: .asciz "socvm1"
t27_l1436: .asciz "scidm1"
t27_l1437: .asciz "scitm1"
t27_l1438: .asciz "scaum1"
t27_l1439: .asciz "scdvm1"
t27_l1440: .asciz "sopm1"
t27_l1441: .asciz "socv0"
t27_l1442: .asciz "scid0"
t27_l1443: .asciz "scit0"
t27_l1444: .asciz "scau0"
t27_l1445: .asciz "scdv0"
t27_l1446: .asciz "sop0"
t27_l1447: .asciz "socv1"
t27_l1448: .asciz "scid1"
t27_l1449: .asciz "scit1"
t27_l1450: .asciz "scau1"
t27_l1451: .asciz "scdv1"
t27_l1452: .asciz "sop1"
t27_l1453: .asciz "socv2"
t27_l1454: .asciz "scid2"
t27_l1455: .asciz "scit2"
t27_l1456: .asciz "scau2"
t27_l1457: .asciz "scdv2"
t27_l1458: .asciz "sop2"
t27_l1459: .asciz "socv3"
t27_l1460: .asciz "scid3"
t27_l1461: .asciz "scit3"
t27_l1462: .asciz "scau3"
t27_l1463: .asciz "scdv3"
t27_l1464: .asciz "sop3"
t27_l1465: .asciz "socv4"
t27_l1466: .asciz "scid4"
t27_l1467: .asciz "scit4"
t27_l1468: .asciz "scau4"
t27_l1469: .asciz "scdv4"
t27_l1470: .asciz "sop4"
t27_l1471: .asciz "socv5"
t27_l1472: .asciz "scid5"
t27_l1473: .asciz "scit5"
t27_l1474: .asciz "scau5"
t27_l1475: .asciz "scdv5"
t27_l1476: .asciz "sop5"
t27_l1477: .asciz "socv6"
t27_l1478: .asciz "scid6"
t27_l1479: .asciz "scit6"
t27_l1480: .asciz "scau6"
t27_l1481: .asciz "scdv6"
t27_l1482: .asciz "sop6"
t27_l1483: .asciz "socv7"
t27_l1484: .asciz "scid7"
t27_l1485: .asciz "scit7"
t27_l1486: .asciz "scau7"
t27_l1487: .asciz "scdv7"
t27_l1488: .asciz "sop7"
t27_l1489: .asciz "socv8"
t27_l1490: .asciz "scid8"
t27_l1491: .asciz "scit8"
t27_l1492: .asciz "scau8"
t27_l1493: .asciz "scdv8"
t27_l1494: .asciz "sop8"
t27_l1495: .asciz "socv9"
t27_l1496: .asciz "scid9"
t27_l1497: .asciz "scit9"
t27_l1498: .asciz "scau9"
t27_l1499: .asciz "scdv9"
t27_l1500: .asciz "sop9"
t27_l1501: .asciz "socv10"
t27_l1502: .asciz "scid10"
t27_l1503: .asciz "scit10"
t27_l1504: .asciz "scau10"
t27_l1505: .asciz "scdv10"
t27_l1506: .asciz "sop10"
t27_l1507: .asciz "socv11"
t27_l1508: .asciz "scid11"
t27_l1509: .asciz "scit11"
t27_l1510: .asciz "scau11"
t27_l1511: .asciz "scdv11"
t27_l1512: .asciz "sop11"
t27_l1513: .asciz "strvm1"
t27_l1514: .asciz "strv0"
t27_l1515: .asciz "strv1"
t27_l1516: .asciz "strv2"
t27_l1517: .asciz "strv3"
t27_l1518: .asciz "shf5_10"
t27_l1519: .asciz "shf0_10"
t27_l1520: .asciz "shfm1_10"
t27_l1521: .asciz "shf15_10"
t27_l1522: .asciz "shf5_0"
t27_l1523: .asciz "shf10_10"
t27_l1524: .asciz "shf3_4"
t27_l1525: .asciz "shc0_10"
t27_l1526: .asciz "shcm5_10"
t27_l1527: .asciz "shc10_10"
t27_l1528: .asciz "shc6_10"
t27_l1529: .asciz "shc5_10"
t27_l1530: .asciz "shc3_10"
t27_l1531: .asciz "shc2_10"
t27_l1532: .asciz "shc8_0"
t27_l1533: .asciz "shc1_3"
t27_l1534: .asciz "shc1_4"
t27_l1535: .asciz "sc320"
t27_l1536: .asciz "sc322147483647"
t27_l1537: .asciz "sc322147483648"
t27_l1538: .asciz "sc32m2147483648"
t27_l1539: .asciz "sc32m2147483649"
t27_l1540: .asciz "sc324611686018427387904"
t27_l1541: .asciz "sc32m4611686018427387904"
t27_l1542: .asciz "sc32m5"
t27_l1543: .asciz "sc325"
t27_l1544: .asciz "sas10_20"
t27_l1545: .asciz "sas2147483640_10"
t27_l1546: .asciz "sasm2147483640_m20"
t27_l1547: .asciz "sas0_0"
t27_l1548: .asciz "sasm10_5"
t27_l1549: .asciz "sas2147483647_0"
t27_l1550: .asciz "sasm2147483648_m1"
t27_l1551: .asciz "sas2147483647_1"
t27_l1552: .asciz "sss10_3"
t27_l1553: .asciz "sssm2147483640_20"
t27_l1554: .asciz "sss2147483640_m20"
t27_l1555: .asciz "sss0_0"
t27_l1556: .asciz "sssm2147483648_0"
t27_l1557: .asciz "sss2147483647_m1"
t27_l1558: .asciz "sssm10_20"
t27_l1559: .asciz "ssovm1"
t27_l1560: .asciz "ssov0"
t27_l1561: .asciz "ssov1"
t27_l1562: .asciz "ssov2"
t27_l1563: .asciz "sso"
t27_l1564: .asciz "scmp0_1_2"
t27_l1565: .asciz "scmp0_2_1"
t27_l1566: .asciz "scmp0_5_5"
t27_l1567: .asciz "scmp1_1_2"
t27_l1568: .asciz "scmp1_2_1"
t27_l1569: .asciz "scmp1_5_5"
t27_l1570: .asciz "scmp0_m5_m2"
t27_l1571: .asciz "scmp1_m5_m2"
t27_l1572: .asciz "scmp5_1_2"
t27_l1573: .asciz "scmp0_m2_m5"
t27_l1574: .asciz "scmp1_7_3"
t27_l1575: .asciz "ssidm1"
t27_l1576: .asciz "ssid0"
t27_l1577: .asciz "ssid1"
t27_l1578: .asciz "ssid2"
t27_l1579: .asciz "sia1_10_5"
t27_l1580: .asciz "sia1_5_10"
t27_l1581: .asciz "sia1_5_5"
t27_l1582: .asciz "sia0_5_10"
t27_l1583: .asciz "sia0_10_5"
t27_l1584: .asciz "sia0_5_5"
t27_l1585: .asciz "siam1_1_2"
t27_l1586: .asciz "sscapm1"
t27_l1587: .asciz "sscap0"
t27_l1588: .asciz "sscap10"
t27_l1589: .asciz "sscap15"
t27_l1590: .asciz "sscap16"
t27_l1591: .asciz "sscap99"
t27_l1592: .asciz "sslnm1"
t27_l1593: .asciz "ssln0"
t27_l1594: .asciz "ssln14"
t27_l1595: .asciz "ssln15"
t27_l1596: .asciz "ssln99"
t27_l1597: .asciz "ssrn0_10"
t27_l1598: .asciz "ssrn9_10"
t27_l1599: .asciz "ssrn10_10"
t27_l1600: .asciz "ssrnm1_10"
t27_l1601: .asciz "ssrn0_0"
t27_l1602: .asciz "ssrn3_15"
t27_l1603: .asciz "ssrn15_15"
t27_l1604: .asciz "ssrnm2_5"
t27_l1605: .asciz "sdg0"
t27_l1606: .asciz "sdg5"
t27_l1607: .asciz "sdg9"
t27_l1608: .asciz "sdg10"
t27_l1609: .asciz "sdg99"
t27_l1610: .asciz "sdg100"
t27_l1611: .asciz "sdgm5"
t27_l1612: .asciz "sdgm100"
t27_l1613: .asciz "sdg12345"
t27_l1614: .asciz "sdgm1"
t27_l1615: .asciz "sdgm10"
t27_l1616: .asciz "sdg2147483647"
t27_l1617: .asciz "ssw2_5_3_7"
t27_l1618: .asciz "ssw0_0_0_0"
t27_l1619: .asciz "ssw2_5_3_100"
t27_l1620: .asciz "sswm1_m2_m3_m5"
t27_l1621: .asciz "ssw1_1_1_m100"
t27_l1622: .asciz "snlo5_10"
t27_l1623: .asciz "snlo10_10"
t27_l1624: .asciz "snlo11_10"
t27_l1625: .asciz "snlom1_10"
t27_l1626: .asciz "snlo5_m1"
t27_l1627: .asciz "snlo0_0"
t27_l1628: .asciz "snlo5_5"
t27_l1629: .asciz "scln5_10"
t27_l1630: .asciz "scln15_10"
t27_l1631: .asciz "sclnm1_10"
t27_l1632: .asciz "scln5_m1"
t27_l1633: .asciz "scln10_10"
t27_l1634: .asciz "scln0_0"
t27_l1635: .asciz "scrvm1"
t27_l1636: .asciz "scrv0"
t27_l1637: .asciz "scrv1"
t27_l1638: .asciz "scrv2"
t27_l1639: .asciz "scrv3"
t27_l1640: .asciz "scrv4"
t27_l1641: .asciz "scp0_0_0"
t27_l1642: .asciz "scfs0_0"
t27_l1643: .asciz "sntv0_0"
t27_l1644: .asciz "sdmv0_0"
t27_l1645: .asciz "spv0_0"
t27_l1646: .asciz "scp0_0_1"
t27_l1647: .asciz "scfs0_0"
t27_l1648: .asciz "sntv0_0"
t27_l1649: .asciz "sdmv0_0"
t27_l1650: .asciz "spv0_0"
t27_l1651: .asciz "scp0_1_0"
t27_l1652: .asciz "scfs0_1"
t27_l1653: .asciz "sntv0_1"
t27_l1654: .asciz "sdmv0_1"
t27_l1655: .asciz "spv0_1"
t27_l1656: .asciz "scp0_1_1"
t27_l1657: .asciz "scfs0_1"
t27_l1658: .asciz "sntv0_1"
t27_l1659: .asciz "sdmv0_1"
t27_l1660: .asciz "spv0_1"
t27_l1661: .asciz "scp1_0_0"
t27_l1662: .asciz "scfs1_0"
t27_l1663: .asciz "sntv1_0"
t27_l1664: .asciz "sdmv1_0"
t27_l1665: .asciz "spv1_0"
t27_l1666: .asciz "scp1_0_1"
t27_l1667: .asciz "scfs1_0"
t27_l1668: .asciz "sntv1_0"
t27_l1669: .asciz "sdmv1_0"
t27_l1670: .asciz "spv1_0"
t27_l1671: .asciz "scp1_1_0"
t27_l1672: .asciz "scfs1_1"
t27_l1673: .asciz "sntv1_1"
t27_l1674: .asciz "sdmv1_1"
t27_l1675: .asciz "spv1_1"
t27_l1676: .asciz "scp1_1_1"
t27_l1677: .asciz "scfs1_1"
t27_l1678: .asciz "sntv1_1"
t27_l1679: .asciz "sdmv1_1"
t27_l1680: .asciz "spv1_1"
t27_l1681: .asciz "scp2_0_0"
t27_l1682: .asciz "scfs2_0"
t27_l1683: .asciz "sntv2_0"
t27_l1684: .asciz "sdmv2_0"
t27_l1685: .asciz "spv2_0"
t27_l1686: .asciz "scp2_0_1"
t27_l1687: .asciz "scfs2_0"
t27_l1688: .asciz "sntv2_0"
t27_l1689: .asciz "sdmv2_0"
t27_l1690: .asciz "spv2_0"
t27_l1691: .asciz "scp2_1_0"
t27_l1692: .asciz "scfs2_1"
t27_l1693: .asciz "sntv2_1"
t27_l1694: .asciz "sdmv2_1"
t27_l1695: .asciz "spv2_1"
t27_l1696: .asciz "scp2_1_1"
t27_l1697: .asciz "scfs2_1"
t27_l1698: .asciz "sntv2_1"
t27_l1699: .asciz "sdmv2_1"
t27_l1700: .asciz "spv2_1"
t27_l1701: .asciz "scp3_0_0"
t27_l1702: .asciz "scfs3_0"
t27_l1703: .asciz "sntv3_0"
t27_l1704: .asciz "sdmv3_0"
t27_l1705: .asciz "spv3_0"
t27_l1706: .asciz "scp3_0_1"
t27_l1707: .asciz "scfs3_0"
t27_l1708: .asciz "sntv3_0"
t27_l1709: .asciz "sdmv3_0"
t27_l1710: .asciz "spv3_0"
t27_l1711: .asciz "scp3_1_0"
t27_l1712: .asciz "scfs3_1"
t27_l1713: .asciz "sntv3_1"
t27_l1714: .asciz "sdmv3_1"
t27_l1715: .asciz "spv3_1"
t27_l1716: .asciz "scp3_1_1"
t27_l1717: .asciz "scfs3_1"
t27_l1718: .asciz "sntv3_1"
t27_l1719: .asciz "sdmv3_1"
t27_l1720: .asciz "spv3_1"
t27_l1721: .asciz "scp9_0_0"
t27_l1722: .asciz "scfs9_0"
t27_l1723: .asciz "sntv9_0"
t27_l1724: .asciz "sdmv9_0"
t27_l1725: .asciz "spv9_0"
t27_l1726: .asciz "scp9_0_1"
t27_l1727: .asciz "scfs9_0"
t27_l1728: .asciz "sntv9_0"
t27_l1729: .asciz "sdmv9_0"
t27_l1730: .asciz "spv9_0"
t27_l1731: .asciz "scp9_1_0"
t27_l1732: .asciz "scfs9_1"
t27_l1733: .asciz "sntv9_1"
t27_l1734: .asciz "sdmv9_1"
t27_l1735: .asciz "spv9_1"
t27_l1736: .asciz "scp9_1_1"
t27_l1737: .asciz "scfs9_1"
t27_l1738: .asciz "sntv9_1"
t27_l1739: .asciz "sdmv9_1"
t27_l1740: .asciz "spv9_1"
t27_l1741: .asciz "svrvm1"
t27_l1742: .asciz "svrv0"
t27_l1743: .asciz "svrv3"
t27_l1744: .asciz "svrv4"
t27_l1745: .asciz "sffam1"
t27_l1746: .asciz "sffa0"
t27_l1747: .asciz "sffa1"
t27_l1748: .asciz "sffa5"
t27_l1749: .asciz "stlp2_5_3"
t27_l1750: .asciz "sttw2_5_3"
t27_l1751: .asciz "stnm2_5_3"
t27_l1752: .asciz "stlpm1_5_m2"
t27_l1753: .asciz "sttwm1_5_m2"
t27_l1754: .asciz "stnmm1_5_m2"
t27_l1755: .asciz "stlp0_0_0"
t27_l1756: .asciz "sttw0_0_0"
t27_l1757: .asciz "stnm0_0_0"
t27_l1758: .asciz "stlp10_1_1"
t27_l1759: .asciz "sttw10_1_1"
t27_l1760: .asciz "stnm10_1_1"
t27_l1761: .asciz "ssvl0_0"
t27_l1762: .asciz "ssva0_0"
t27_l1763: .asciz "ssvl0_5"
t27_l1764: .asciz "ssva0_5"
t27_l1765: .asciz "ssvl9_5"
t27_l1766: .asciz "ssva9_5"
t27_l1767: .asciz "ssvl11_5"
t27_l1768: .asciz "ssva11_5"
t27_l1769: .asciz "ssvl9_0"
t27_l1770: .asciz "ssva9_0"
t27_l1771: .asciz "ssvlm1_5"
t27_l1772: .asciz "ssvam1_5"
t27_l1773: .asciz "ssvl10_1"
t27_l1774: .asciz "ssva10_1"
t27_l1775: .asciz "sohc0_1"
t27_l1776: .asciz "sohc10_1"
t27_l1777: .asciz "sohc11_1"
t27_l1778: .asciz "sohc0_0"
t27_l1779: .asciz "sohcm1_1"
t27_l1780: .asciz "sohc5_3"
t27_l1781: .asciz "stch0"
t27_l1782: .asciz "stch1"
t27_l1783: .asciz "stch2"
t27_l1784: .asciz "stch3"
t27_l1785: .asciz "stch4"
t27_l1786: .asciz "stch5"
t27_l1787: .asciz "stch6"
t27_l1788: .asciz "stch7"
t27_l1789: .asciz "stch8"
t27_l1790: .asciz "stch9"
t27_l1791: .asciz "stch10"
t27_l1792: .asciz "stch11"
t27_l1793: .asciz "stch12"
t27_l1794: .asciz "stch13"
t27_l1795: .asciz "stch14"
t27_l1796: .asciz "stch15"
t27_l1797: .asciz "stcx1193046"
t27_l1798: .asciz "stcx16777215"
t27_l1799: .asciz "stcx0"
t27_l1800: .asciz "stcx11184895"
t27_l1801: .asciz "shdtm1"
t27_l1802: .asciz "shdt0"
t27_l1803: .asciz "shdt1"
t27_l1804: .asciz "shdt5"
t27_l1805: .asciz "shdt20"
t27_l1806: .asciz "shdt30"
t27_l1807: .asciz "sshrm1"
t27_l1808: .asciz "sshr0"
t27_l1809: .asciz "sshr14"
t27_l1810: .asciz "sshr15"
t27_l1811: .asciz "sshr16"
t27_l1812: .asciz "ssdv0_7_10"
t27_l1813: .asciz "ssdv1_15_10"
t27_l1814: .asciz "ssdv1_5_10"
t27_l1815: .asciz "ssdv2_7_10"
t27_l1816: .asciz "ssdv9_7_10"
t27_l1817: .asciz "ssdv1_0_10"
t27_l1818: .asciz "ssdv1_m2_10"
t27_l1819: .asciz "strrm1"
t27_l1820: .asciz "strr0"
t27_l1821: .asciz "strr1"
t27_l1822: .asciz "strr2"
t27_l1823: .asciz "strr3"
t27_l1824: .asciz "strr4"
t27_l1825: .asciz "ssrnem1"
t27_l1826: .asciz "ssrne0"
t27_l1827: .asciz "ssrne1"
t27_l1828: .asciz "ssrne5"
t27_l1829: .asciz "ssrv0_10"
t27_l1830: .asciz "ssrv10_10"
t27_l1831: .asciz "ssrv11_10"
t27_l1832: .asciz "ssrvm5_5"
t27_l1833: .asciz "ssrv5_5"
t27_l1834: .asciz "ssrv0_m1"
t27_l1835: .asciz "ssir5_0_10"
t27_l1836: .asciz "ssir0_0_10"
t27_l1837: .asciz "ssir10_0_10"
t27_l1838: .asciz "ssirm1_0_10"
t27_l1839: .asciz "ssir11_0_10"
t27_l1840: .asciz "ssir5_6_4"
t27_l1841: .asciz "ssir0_0_0"
t27_l1842: .asciz "stmhm1"
t27_l1843: .asciz "stmh0"
t27_l1844: .asciz "stmh1"
t27_l1845: .asciz "stmh2"
t27_l1846: .asciz "stmh3"
t27_l1847: .asciz "stmh4"
t27_l1848: .asciz "sccnt"
t27_l1849: .asciz "smsl"

.section .note.GNU-stack,"",@progbits
