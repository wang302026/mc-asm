.intel_syntax noprefix

# Optimized by tools/mcgen.py — pure GNU as source

.section .text

    .globl st_spacing
    .type st_spacing, @function
st_spacing:
    cmp rdi, 14
    jae .Lout_st_spacing
    lea rdx, [rip + .Ltbl_st_spacing]
    movzx eax, byte ptr [rdx + rdi]
    ret
.Lout_st_spacing:
    mov rax, 32
    ret

    .globl st_separation
    .type st_separation, @function
st_separation:
    cmp rdi, 14
    jae .Lout_st_separation
    lea rdx, [rip + .Ltbl_st_separation]
    movzx eax, byte ptr [rdx + rdi]
    ret
.Lout_st_separation:
    mov rax, 8
    ret

    .globl st_salt
    .type st_salt, @function
st_salt:
    cmp rdi, 14
    jae .Lout_st_salt
    lea rdx, [rip + .Ltbl_st_salt]
    mov eax, dword ptr [rdx + rdi*4]
    ret
.Lout_st_salt:
    xor eax, eax
    ret

    .globl st_ring_center
    .type st_ring_center, @function
st_ring_center:
    push rbx
    push r12
    push r13
    mov r8, rdx
    mov r9, rcx
    cmp rsi, 0
    jge .Lelse_st_ring_center_5
    xor eax, eax
    jmp .Lret_st_ring_center_4
.Lelse_st_ring_center_5:
    xor r12d, r12d
    mov r11, rax
    mov r13, rsi
    imul r13, r13, 37
    mov rax, r13
    mov r10, 360
    cqo
    idiv r10
    mov r13, rdx
    mov rax, r11
    mov r11, rax
    mov rbx, rdi
    add rbx, r9
    mov r10, rsi
    imul r10, r8
    imul r10, r10, 32
    add rbx, r10
    mov rax, rbx
    mov r10, 360000
    cqo
    idiv r10
    mov rbx, rdx
    mov rax, r11
    cmp rbx, 0
    jge .Lelse_st_ring_center_6
    neg rbx
.Lelse_st_ring_center_6:
    mov r12, rsi
    imul r12, r8
    imul r12, r12, 4
    add r12, 128
    mov rax, r12
    mov rcx, rax
    mov r10, rbx
    mov rax, r10
    mov r11, 1000
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    add rax, r10
.Lret_st_ring_center_4:
    pop r13
    pop r12
    pop rbx
    ret

    .globl st_region_offset
    .type st_region_offset, @function
st_region_offset:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 8
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov qword ptr [rbp - 48], rcx
    mov rax, r13
    push rax
    xor edi, edi
    sub rsp, 8
    call st_separation
    add rsp, 8
    mov rcx, rax
    pop rax
    sub rax, rcx
    mov r15, rax
    cmp r15, 0
    jg .Lelse_st_region_offset_8
    xor eax, eax
    jmp .Lret_st_region_offset_7
.Lelse_st_region_offset_8:
    mov r14, rbx
    mov r10, 341873128712
    imul r14, r10
    mov r10, r12
    mov r11, 132897987541
    imul r10, r11
    add r14, r10
    add r14, qword ptr [rbp - 48]
    mov rax, r14
    mov r10, r14
    sar r10, 29
    xor rax, r10
    mov r14, rax
    mov rax, r14
    imul rax, rax, 42317861
    mov r14, rax
    mov rax, r14
    mov r10, r14
    sar r10, 31
    xor rax, r10
    mov r14, rax
    mov rax, r14
    mov r10, r15
    cqo
    idiv r10
    mov rax, rdx
.Lret_st_region_offset_7:
    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl st_region_center
    .type st_region_center, @function
st_region_center:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 24
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov r14, rcx
    mov r15, r8
    mov rax, r15
    push rax
    mov rax, r14
    push rax
    mov rax, r12
    imul rax, rax, 31
    add rax, r13
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    pop rcx
    call st_region_offset
    mov qword ptr [rbp - 48], rax
    mov rax, r15
    push rax
    mov rax, r14
    push rax
    mov rax, r13
    imul rax, rax, 31
    add rax, r12
    add rax, 7
    push rax
    mov rdi, rbx
    pop rsi
    pop rdx
    pop rcx
    call st_region_offset
    mov qword ptr [rbp - 56], rax
    mov rax, r12
    imul rax, r14
    add rax, qword ptr [rbp - 48]
    imul rax, rax, 100000
    mov r10, r13
    imul r10, r14
    add r10, qword ptr [rbp - 56]
    add rax, r10
.Lret_st_region_center_9:
    add rsp, 24
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

    .globl st_stronghold_ring
    .type st_stronghold_ring, @function
st_stronghold_ring:
    cmp rdi, 0
    jg .Lelse_st_stronghold_ring_11
    xor eax, eax
    jmp .Lret_st_stronghold_ring_10
.Lelse_st_stronghold_ring_11:
    cmp rdi, 2
    jg .Lelse_st_stronghold_ring_12
    mov rax, 1
    jmp .Lret_st_stronghold_ring_10
.Lelse_st_stronghold_ring_12:
    cmp rdi, 5
    jg .Lelse_st_stronghold_ring_13
    mov rax, 2
    jmp .Lret_st_stronghold_ring_10
.Lelse_st_stronghold_ring_13:
    cmp rdi, 10
    jg .Lelse_st_stronghold_ring_14
    mov rax, 3
    jmp .Lret_st_stronghold_ring_10
.Lelse_st_stronghold_ring_14:
    cmp rdi, 20
    jg .Lelse_st_stronghold_ring_15
    mov rax, 4
    jmp .Lret_st_stronghold_ring_10
.Lelse_st_stronghold_ring_15:
    cmp rdi, 40
    jg .Lelse_st_stronghold_ring_16
    mov rax, 5
    jmp .Lret_st_stronghold_ring_10
.Lelse_st_stronghold_ring_16:
    mov rax, 6
.Lret_st_stronghold_ring_10:
    ret

    .globl st_stronghold_radius
    .type st_stronghold_radius, @function
st_stronghold_radius:
    cmp rdi, 0
    jg .Lelse_st_stronghold_radius_18
    xor eax, eax
    jmp .Lret_st_stronghold_radius_17
.Lelse_st_stronghold_radius_18:
    lea rax, [rdi - 1]
    cmp rax, 5
    jae .Lswout_st_stronghold_radius_19
    lea rdx, [rip + .Ltbl_st_stronghold_radius_3]
    movzx eax, word ptr [rdx + rax*2]
    jmp .Lret_st_stronghold_radius_17
.Lswout_st_stronghold_radius_19:
    mov rax, 8960
    jmp .Lret_st_stronghold_radius_17
.Lret_st_stronghold_radius_17:
    ret

    .globl st_stronghold_count
    .type st_stronghold_count, @function
st_stronghold_count:
    cmp rdi, 0
    jg .Lelse_st_stronghold_count_21
    mov rax, 1
    jmp .Lret_st_stronghold_count_20
.Lelse_st_stronghold_count_21:
    lea rax, [rdi - 1]
    cmp rax, 5
    jae .Lswout_st_stronghold_count_22
    lea rdx, [rip + .Ltbl_st_stronghold_count_4]
    movzx eax, byte ptr [rdx + rax]
    jmp .Lret_st_stronghold_count_20
.Lswout_st_stronghold_count_22:
    mov rax, 40
    jmp .Lret_st_stronghold_count_20
.Lret_st_stronghold_count_20:
    ret

    .globl st_piece_weight
    .type st_piece_weight, @function
st_piece_weight:
    cmp rdi, 0
    jne .Lelse_st_piece_weight_24
    cmp rsi, 4
    jae .Lswout_st_piece_weight_25
    lea rdx, [rip + .Ltbl_st_piece_weight_5]
    movzx eax, byte ptr [rdx + rsi]
    jmp .Lret_st_piece_weight_23
.Lswout_st_piece_weight_25:
    mov rax, 5
    jmp .Lret_st_piece_weight_23
.Lelse_st_piece_weight_24:
    cmp rdi, 1
    jne .Lelse_st_piece_weight_26
    cmp rsi, 0
    je .Lswcase_st_piece_weight_27
    cmp rsi, 1
    je .Lswcase_st_piece_weight_28
    cmp rsi, 2
    je .Lswcase_st_piece_weight_29
    mov rax, 15
    jmp .Lret_st_piece_weight_23
.Lswcase_st_piece_weight_27:
    mov rax, 40
    jmp .Lret_st_piece_weight_23
.Lswcase_st_piece_weight_28:
    mov rax, 25
    jmp .Lret_st_piece_weight_23
.Lswcase_st_piece_weight_29:
    mov rax, 20
    jmp .Lret_st_piece_weight_23
.Lelse_st_piece_weight_26:
    cmp rdi, 2
    jne .Lelse_st_piece_weight_30
    cmp rsi, 0
    je .Lswcase_st_piece_weight_31
    cmp rsi, 1
    je .Lswcase_st_piece_weight_32
    cmp rsi, 2
    je .Lswcase_st_piece_weight_33
    mov rax, 30
    jmp .Lret_st_piece_weight_23
.Lswcase_st_piece_weight_31:
    mov rax, 15
    jmp .Lret_st_piece_weight_23
.Lswcase_st_piece_weight_32:
    mov rax, 25
    jmp .Lret_st_piece_weight_23
.Lswcase_st_piece_weight_33:
    mov rax, 30
    jmp .Lret_st_piece_weight_23
.Lelse_st_piece_weight_30:
    cmp rdi, 3
    jne .Lelse_st_piece_weight_34
    cmp rsi, 0
    je .Lswcase_st_piece_weight_35
    cmp rsi, 1
    je .Lswcase_st_piece_weight_36
    mov rax, 20
    jmp .Lret_st_piece_weight_23
.Lswcase_st_piece_weight_35:
    mov rax, 50
    jmp .Lret_st_piece_weight_23
.Lswcase_st_piece_weight_36:
    mov rax, 30
    jmp .Lret_st_piece_weight_23
.Lelse_st_piece_weight_34:
    mov rax, 10
.Lret_st_piece_weight_23:
    ret

    .globl st_piece_limit
    .type st_piece_limit, @function
st_piece_limit:
    cmp rdi, 4
    jae .Lout_st_piece_limit
    lea rdx, [rip + .Ltbl_st_piece_limit]
    movzx eax, byte ptr [rdx + rdi]
    ret
.Lout_st_piece_limit:
    mov rax, 1
    ret

    .globl st_rotation_steps
    .type st_rotation_steps, @function
st_rotation_steps:
    mov rsi, rdi
    and rsi, 3
    mov rax, rsi
.Lret_st_rotation_steps_38:
    ret

    .globl st_rotation_quarter_turns
    .type st_rotation_quarter_turns, @function
st_rotation_quarter_turns:
    cmp rdi, 4
    jae .Lout_st_rotation_quarter_turns
    lea rdx, [rip + .Ltbl_st_rotation_quarter_turns]
    movzx eax, word ptr [rdx + rdi*2]
    ret
.Lout_st_rotation_quarter_turns:
    xor eax, eax
    ret

    .globl st_mirror
    .type st_mirror, @function
st_mirror:
    cmp rdi, 0
    jge .Lelse_st_mirror_41
    xor eax, eax
    jmp .Lret_st_mirror_40
.Lelse_st_mirror_41:
    cmp rsi, 0
    jge .Lelse_st_mirror_42
    xor eax, eax
    jmp .Lret_st_mirror_40
.Lelse_st_mirror_42:
    cmp rsi, 3
    jle .Lelse_st_mirror_43
    mov rax, rsi
    and rax, 3
    mov rsi, rax
.Lelse_st_mirror_43:
    mov rax, rdi
    add rax, rsi
    and rax, 3
.Lret_st_mirror_40:
    ret

    .globl st_chest_count
    .type st_chest_count, @function
st_chest_count:
    cmp rdi, 8
    jae .Lout_st_chest_count
    lea rdx, [rip + .Ltbl_st_chest_count]
    movzx eax, byte ptr [rdx + rdi]
    ret
.Lout_st_chest_count:
    xor eax, eax
    ret

    .globl st_loot_tier
    .type st_loot_tier, @function
st_loot_tier:
    cmp rdi, 0
    jne .Lelse_st_loot_tier_46
    mov rax, rsi
    add rax, 1
    jmp .Lret_st_loot_tier_45
.Lelse_st_loot_tier_46:
    cmp rdi, 1
    jne .Lelse_st_loot_tier_47
    mov rax, 2
    jmp .Lret_st_loot_tier_45
.Lelse_st_loot_tier_47:
    cmp rdi, 2
    jne .Lelse_st_loot_tier_48
    mov rax, 3
    jmp .Lret_st_loot_tier_45
.Lelse_st_loot_tier_48:
    cmp rdi, 3
    jne .Lelse_st_loot_tier_49
    mov rax, 2
    jmp .Lret_st_loot_tier_45
.Lelse_st_loot_tier_49:
    cmp rdi, 4
    jne .Lelse_st_loot_tier_50
    mov rax, 3
    jmp .Lret_st_loot_tier_45
.Lelse_st_loot_tier_50:
    cmp rdi, 5
    jne .Lelse_st_loot_tier_51
    mov rax, 1
    jmp .Lret_st_loot_tier_45
.Lelse_st_loot_tier_51:
    cmp rdi, 6
    jne .Lelse_st_loot_tier_52
    mov rax, 3
    jmp .Lret_st_loot_tier_45
.Lelse_st_loot_tier_52:
    cmp rdi, 7
    jne .Lelse_st_loot_tier_53
    mov rax, 2
    jmp .Lret_st_loot_tier_45
.Lelse_st_loot_tier_53:
    mov r8, 1
    cmp rsi, 2
    jle .Lelse_st_loot_tier_54
    mov r8, 2
.Lelse_st_loot_tier_54:
    mov rax, r8
.Lret_st_loot_tier_45:
    ret

    .globl st_spawner_count
    .type st_spawner_count, @function
st_spawner_count:
    lea rax, [rdi - 1]
    cmp rax, 10
    jae .Lout_st_spawner_count
    lea rdx, [rip + .Ltbl_st_spawner_count]
    movzx eax, byte ptr [rdx + rax]
    ret
.Lout_st_spawner_count:
    xor eax, eax
    ret

    .globl st_mob_spawns
    .type st_mob_spawns, @function
st_mob_spawns:
    lea rax, [rdi - 1]
    cmp rax, 10
    jae .Lout_st_mob_spawns
    lea rdx, [rip + .Ltbl_st_mob_spawns]
    movzx eax, byte ptr [rdx + rax]
    ret
.Lout_st_mob_spawns:
    xor eax, eax
    ret

    .globl st_village_tier
    .type st_village_tier, @function
st_village_tier:
    cmp rdi, 0
    jge .Lelse_st_village_tier_58
    xor edi, edi
.Lelse_st_village_tier_58:
    cmp rsi, 0
    jge .Lelse_st_village_tier_59
    xor esi, esi
.Lelse_st_village_tier_59:
    mov r8, rdi
    mov r10, rsi
    imul r10, r10, 2
    add r8, r10
    cmp r8, 4
    jge .Lelse_st_village_tier_60
    xor eax, eax
    jmp .Lret_st_village_tier_57
.Lelse_st_village_tier_60:
    cmp r8, 10
    jge .Lelse_st_village_tier_61
    mov rax, 1
    jmp .Lret_st_village_tier_57
.Lelse_st_village_tier_61:
    cmp r8, 20
    jge .Lelse_st_village_tier_62
    mov rax, 2
    jmp .Lret_st_village_tier_57
.Lelse_st_village_tier_62:
    cmp r8, 35
    jge .Lelse_st_village_tier_63
    mov rax, 3
    jmp .Lret_st_village_tier_57
.Lelse_st_village_tier_63:
    mov rax, 4
.Lret_st_village_tier_57:
    ret

    .globl st_village_building_weight
    .type st_village_building_weight, @function
st_village_building_weight:
    cmp rdi, 0
    jge .Lelse_st_village_building_weight_65
    xor edi, edi
.Lelse_st_village_building_weight_65:
    cmp rdi, 4
    jle .Lelse_st_village_building_weight_66
    mov rdi, 4
.Lelse_st_village_building_weight_66:
    mov r8, 10
    mov r10, rdi
    imul r10, r10, 5
    add r8, r10
    cmp rsi, 0
    jne .Lelse_st_village_building_weight_67
    add r8, 20
.Lelse_st_village_building_weight_67:
    cmp rsi, 1
    jne .Lelse_st_village_building_weight_68
    add r8, 10
.Lelse_st_village_building_weight_68:
    cmp rsi, 2
    jne .Lelse_st_village_building_weight_69
    sub r8, 5
.Lelse_st_village_building_weight_69:
    cmp rsi, 3
    jne .Lelse_st_village_building_weight_70
    add r8, 15
.Lelse_st_village_building_weight_70:
    cmp r8, 1
    jge .Lelse_st_village_building_weight_71
    mov r8, 1
.Lelse_st_village_building_weight_71:
    mov rax, r8
.Lret_st_village_building_weight_64:
    ret

    .globl st_building_max_count
    .type st_building_max_count, @function
st_building_max_count:
    cmp rdi, 0
    jne .Lelse_st_building_max_count_73
    mov rax, 1
    jmp .Lret_st_building_max_count_72
.Lelse_st_building_max_count_73:
    cmp rdi, 1
    jne .Lelse_st_building_max_count_74
    mov rax, 2
    mov rcx, rax
    mov r10, rsi
    mov rax, r10
    mov r11, 2
    cqo
    idiv r11
    mov r10, rax
    mov rax, rcx
    add rax, r10
    jmp .Lret_st_building_max_count_72
.Lelse_st_building_max_count_74:
    cmp rdi, 2
    je .Lswcase_st_building_max_count_75
    cmp rdi, 3
    je .Lswcase_st_building_max_count_76
    mov rax, 1
    jmp .Lret_st_building_max_count_72
.Lswcase_st_building_max_count_75:
    mov rax, 1
    jmp .Lret_st_building_max_count_72
.Lswcase_st_building_max_count_76:
    mov rax, 2
    jmp .Lret_st_building_max_count_72
.Lret_st_building_max_count_72:
    ret

    .globl st_structure_block_count
    .type st_structure_block_count, @function
st_structure_block_count:
    cmp rdi, 8
    jae .Lout_st_structure_block_count
    lea rdx, [rip + .Ltbl_st_structure_block_count]
    movzx eax, word ptr [rdx + rdi*2]
    ret
.Lout_st_structure_block_count:
    mov rax, 80
    ret

    .globl st_palette_rotation
    .type st_palette_rotation, @function
st_palette_rotation:
    mov r8, rsi
    and r8, 7
    cmp r8, 0
    jne .Lelse_st_palette_rotation_79
    mov rax, rdi
    and rax, 3
    jmp .Lret_st_palette_rotation_78
.Lelse_st_palette_rotation_79:
    cmp r8, 1
    jne .Lelse_st_palette_rotation_80
    mov rax, rdi
    add rax, 1
    and rax, 3
    jmp .Lret_st_palette_rotation_78
.Lelse_st_palette_rotation_80:
    cmp r8, 2
    jne .Lelse_st_palette_rotation_81
    mov rax, rdi
    add rax, 2
    and rax, 3
    jmp .Lret_st_palette_rotation_78
.Lelse_st_palette_rotation_81:
    mov rax, rdi
    add rax, 3
    and rax, 3
.Lret_st_palette_rotation_78:
    ret

    .globl st_jigsaw_depth_limit
    .type st_jigsaw_depth_limit, @function
st_jigsaw_depth_limit:
    cmp rdi, 4
    jae .Lout_st_jigsaw_depth_limit
    lea rdx, [rip + .Ltbl_st_jigsaw_depth_limit]
    movzx eax, byte ptr [rdx + rdi]
    ret
.Lout_st_jigsaw_depth_limit:
    mov rax, 5
    ret

    .globl st_feature_spacing
    .type st_feature_spacing, @function
st_feature_spacing:
    cmp rdi, 4
    jae .Lout_st_feature_spacing
    lea rdx, [rip + .Ltbl_st_feature_spacing]
    movzx eax, byte ptr [rdx + rdi]
    ret
.Lout_st_feature_spacing:
    mov rax, 32
    ret

    .globl st_ocean_monument_depth
    .type st_ocean_monument_depth, @function
st_ocean_monument_depth:
    mov r8, rsi
    sub r8, rdi
    cmp r8, 15
    jge .Lelse_st_ocean_monument_depth_85
    xor eax, eax
    jmp .Lret_st_ocean_monument_depth_84
.Lelse_st_ocean_monument_depth_85:
    cmp r8, 45
    jle .Lelse_st_ocean_monument_depth_86
    mov rax, 2
    jmp .Lret_st_ocean_monument_depth_84
.Lelse_st_ocean_monument_depth_86:
    mov rax, 1
.Lret_st_ocean_monument_depth_84:
    ret

.section .rodata

.Ltbl_st_spacing:
    .byte 32, 80, 20, 32, 24, 32, 16, 34, 27, 64, 60, -128, 40, 48
.Ltbl_st_separation:
    .byte 8, 20, 4, 8, 4, 8, 4, 8, 4, 16, 20, 32, 12, 16
    .p2align 2
.Ltbl_st_salt:
    .long 10387312, 10387313, 10387319, 10387320, 10387321, 10387322, 10387323, 10387324, 10387325, 10387326, 10387327, 10387328, 10387329, 10387330
.Ltbl_st_stronghold_radius_3:
    .word 1408, 3040, 4480, 5760, 7168
.Ltbl_st_stronghold_count_4:
    .byte 2, 3, 5, 10, 20
.Ltbl_st_piece_weight_5:
    .byte 30, 20, 15, 10
.Ltbl_st_piece_limit:
    .byte 3, 5, 4, 2
.Ltbl_st_rotation_quarter_turns:
    .word 0, 90, 180, 270
.Ltbl_st_chest_count:
    .byte 2, 1, 3, 1, 2, 3, 1, 2
.Ltbl_st_spawner_count:
    .byte 1, 0, 2, 0, 0, 0, 0, 0, 3, 4
.Ltbl_st_mob_spawns:
    .byte 100, 0, 80, 0, 0, 0, 0, 0, 10, 4
.Ltbl_st_structure_block_count:
    .word 120, 400, 60, 150, 220, 90, 40, 180
.Ltbl_st_jigsaw_depth_limit:
    .byte 6, 4, 7, 3
.Ltbl_st_feature_spacing:
    .byte 2, 4, 8, 16

.section .note.GNU-stack,"",@progbits
