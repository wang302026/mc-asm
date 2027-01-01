.intel_syntax noprefix

# selftest59.asm - Slice 59: piston moveBlocks/triggerEvent exact 26.3 behavior.
# Java sources of truth:
#   net/minecraft/world/level/block/piston/PistonBaseBlock.java
#     moveBlocks / triggerEvent
#   net/minecraft/world/level/block/piston/PistonMovingBlockEntity.java
#     finalTick
# Flags asserted: 18 (destroy AIR), 324 (B36), 82 (delete AIR), 276 (head/source clear),
# 67 (extended base), 2 (update shapes), 3 (setBlockAndUpdate).
# Mock world is a 16x16x16 state grid with callback BE/log capture.

.set S59_I_WORLD, 0
.set S59_I_BB, 8
.set S59_I_OPS, 16
.set S59_I_BORDER, 24
.set S59_I_PX, 32
.set S59_I_PY, 36
.set S59_I_PZ, 40
.set S59_I_DIR, 44
.set S59_I_EXT, 48
.set S59_I_STICKY, 52
.set S59_I_MINY, 56
.set S59_I_MAXY, 60
.set S59_I_CLIENT, 64
.set S59_I_PSTATE, 68
.set S59_I_SIGNAL, 72
.set S59_I_B0, 76
.set S59_I_B1, 80
.set S59_I_SIZE, 88

.section .bss
.align 64
s59_world:      .space 8
s59_be:         .space 512         # 16 entries x 32B
s59_log:        .space 16384       # 512 entries x 32B
s59_log_count:  .space 4
s59_bb_table:   .space 8

.section .data
.align 8
s59_ops:
    .quad s59_get_state
    .quad s59_set_state
    .quad s59_add_moving
    .quad s59_drop
    .quad s59_game_event
    .quad s59_level_event
    .quad s59_update_neighbors
    .quad s59_update_indirect
    .quad s59_update_neighbor_shapes
    .quad s59_affect_removal
    .quad s59_get_moving
    .quad s59_remove_moving
    .quad s59_remove_block
    .quad s59_neighbor_changed
    .quad s59_sound

.section .rodata
s59_table_nn: .asciz "s59 pe_table_create non-null"
# Test A
s59_a_ret:    .asciz "s59A moveBlocks extend returns 1"
s59_a_cnt:    .asciz "s59A log count 15 (drop/set18/event/3xB36+BE/7 updates)"
s59_a_g0:     .asciz "s59A source piston base unchanged at (0,0,0)"
s59_a_g1:     .asciz "s59A arm is B36(78) at (1,0,0)"
s59_a_g2:     .asciz "s59A moved stone is B36(78) at (2,0,0)"
s59_a_g3:     .asciz "s59A moved stone is B36(78) at (3,0,0)"
s59_a_g4:     .asciz "s59A popped poppy gone at (4,0,0)"
s59_a_l0:     .asciz "s59A log0 drop poppy state5 at (3,0,0)"
s59_a_l1:     .asciz "s59A log1 destroy set AIR flags18 at (3,0,0)"
s59_a_l1b:    .asciz "s59A log1 flags == 18"
s59_a_l2:     .asciz "s59A log2 gameEvent BLOCK_DESTROY(5) at (3,0,0)"
s59_a_l3:     .asciz "s59A log3 B36 flags324 at (3,0,0)"
s59_a_l3b:    .asciz "s59A log3 flags == 324"
s59_a_l4:     .asciz "s59A log4 BE(3,0,0) moved stone dir5 ext1 source0"
s59_a_l4d:    .asciz "s59A log4 BE source flag == 0"
s59_a_l6:     .asciz "s59A log6 BE(2,0,0) moved stone dir5 ext1"
s59_a_l8:     .asciz "s59A log8 BE(1,0,0) moved head64 dir5 ext1 source1"
s59_a_l8c:    .asciz "s59A log8 head movedState == 64"
s59_a_l8d:    .asciz "s59A log8 source piston BE flag == 1"
s59_a_l9:     .asciz "s59A log9 destroy affect_removal state5 at (3,0,0)"
s59_a_l10:    .asciz "s59A log10 destroy indirect shapes state5 flags2"
s59_a_l11:    .asciz "s59A log11 updateNeighbors destroy state5 dir5"
s59_a_l12:    .asciz "s59A log12 updateNeighbors moved pos2 stone dir5"
s59_a_l13:    .asciz "s59A log13 updateNeighbors moved pos1 stone dir5"
s59_a_l14:    .asciz "s59A log14 updateNeighbors arm with PISTON_HEAD state64 dir5"
s59_a_be1:    .asciz "s59A BE(1,0,0) movedState == piston head 64"
s59_a_be1d:   .asciz "s59A BE(1,0,0) direction == 5"
s59_a_be1e:   .asciz "s59A BE(1,0,0) extending == 1"
s59_a_be1s:   .asciz "s59A BE(1,0,0) source == 1"
s59_a_be2m:   .asciz "s59A BE(2,0,0) movedState == stone 1"
s59_a_be2d:   .asciz "s59A BE(2,0,0) direction == 5"
s59_a_be2s:   .asciz "s59A BE(2,0,0) source == 0"
s59_a_be3m:   .asciz "s59A BE(3,0,0) movedState == stone 1"
# Test B
s59_b_ret:    .asciz "s59B branch push returns 1"
s59_b_g:      .asciz "s59B branch original pos (1,1,0) set AIR"
s59_b_find82: .asciz "s59B found SET AIR flags82 at branch original pos (1,1,0)"
s59_b_flag82: .asciz "s59B branch delete flags == 82"
s59_b_src:    .asciz "s59B source arm B36 at (1,0,0)"
s59_b_line2:  .asciz "s59B B36 at (2,0,0)"
s59_b_line3:  .asciz "s59B B36 at (3,0,0)"
s59_b_dest:   .asciz "s59B branch moved B36 at (2,1,0)"
s59_b_bem:    .asciz "s59B BE(2,1,0) movedState == stone 1"
s59_b_bes:    .asciz "s59B BE(2,0,0) movedState == slime 2"
s59_b_head:   .asciz "s59B BE(1,0,0) movedState == head 64"
# Test C
s59_c_ret:    .asciz "s59C retract moveBlocks returns 1"
s59_c_cnt:    .asciz "s59C log count 8"
s59_c_g0:     .asciz "s59C source piston base unchanged at (0,0,0)"
s59_c_g1:     .asciz "s59C arm is B36(78) at (1,0,0)"
s59_c_g2:     .asciz "s59C pulled stone original pos (2,0,0) cleared"
s59_c_l0:     .asciz "s59C log0 head cleared AIR flags276 at arm"
s59_c_l0b:    .asciz "s59C log0 flags == 276"
s59_c_l1:     .asciz "s59C log1 B36 flags324 at arm"
s59_c_l2:     .asciz "s59C log2 BE arm moved stone dir5 ext0 source0"
s59_c_l3:     .asciz "s59C log3 delete map AIR flags82 at (2,0,0)"
s59_c_l3b:    .asciz "s59C log3 flags == 82"
s59_c_l4:     .asciz "s59C log4 delete indirect old stone flags2"
s59_c_l5:     .asciz "s59C log5 delete neighbor shapes AIR flags2"
s59_c_l6:     .asciz "s59C log6 delete indirect AIR flags2"
s59_c_l7:     .asciz "s59C log7 updateNeighbors pulled pos state1 dir4(opposite)"
s59_c_be1m:   .asciz "s59C BE(1,0,0) movedState == stone 1"
s59_c_be1e:   .asciz "s59C BE(1,0,0) extending == 0"
s59_c_be1s:   .asciz "s59C BE(1,0,0) source == 0"
# Test D
s59_d_ret:    .asciz "s59D finalTick returns 1"
s59_d_g:      .asciz "s59D finalTick restored stone 1"
s59_d_cnt:    .asciz "s59D finalTick log count 3"
s59_d_l0:     .asciz "s59D log0 remove_moving_be at (1,0,0)"
s59_d_l1:     .asciz "s59D log1 set stone flags3"
s59_d_l1b:    .asciz "s59D log1 flags == 3"
s59_d_l2:     .asciz "s59D log2 neighbor_changed state1 dir5(extending pushDir)"
s59_d_be:     .asciz "s59D BE removed"
s59_d2_ret:   .asciz "s59D2 source finalTick returns 1"
s59_d2_g:     .asciz "s59D2 source B36 becomes AIR"
s59_d2_l1:    .asciz "s59D2 source set AIR flags3"
s59_d2_l2:    .asciz "s59D2 source neighbor_changed dir4(retract pushDir)"
# Test E
s59_e_ret:    .asciz "s59E sticky retract trigger returns 1"
s59_e_cnt:    .asciz "s59E log count 14"
s59_e_g0:     .asciz "s59E source piston pos is B36 sticky east 79"
s59_e_g1:     .asciz "s59E arm is B36 78 (moving piston base type default)"
s59_e_g2:     .asciz "s59E pulled stone original pos air"
s59_e_l0:     .asciz "s59E log0 source B36 sticky flags276"
s59_e_l0a:    .asciz "s59E log0 state == 79"
s59_e_l0b:    .asciz "s59E log0 flags == 276"
s59_e_l1:     .asciz "s59E log1 source BE moved base42 dir5 ext0 source1"
s59_e_l1a:    .asciz "s59E log1 movedState == 42"
s59_e_l1d:    .asciz "s59E log1 source flag == 1"
s59_e_l2:     .asciz "s59E log2 updateNeighbors pos movingState dir6"
s59_e_l3:     .asciz "s59E log3 updateNeighbourShapes pos flags2"
s59_e_l4:     .asciz "s59E log4 moveBlocks head clear AIR flags276 at arm"
s59_e_l5:     .asciz "s59E log5 arm B36 flags324"
s59_e_l6:     .asciz "s59E log6 BE arm moved stone ext0 source0"
s59_e_l7:     .asciz "s59E log7 pulled stone old pos AIR flags82"
s59_e_l11:    .asciz "s59E log11 updateNeighbors pulled stone state1 dir4"
s59_e_l12:    .asciz "s59E log12 piston CONTRACT sound id1"
s59_e_l13:    .asciz "s59E log13 gameEvent BLOCK_DEACTIVATE(4)"
s59_e_bem:    .asciz "s59E BE(0,0,0) movedState == default base42"
s59_e_bed:    .asciz "s59E BE(0,0,0) dir == 5"
s59_e_bee:    .asciz "s59E BE(0,0,0) extending == 0"
s59_e_bes:    .asciz "s59E BE(0,0,0) source == 1"
s59_e_armm:   .asciz "s59E BE(1,0,0) movedState == stone 1"
s59_e_armd:   .asciz "s59E BE(1,0,0) source == 0"
# Test F
s59_f_ret:    .asciz "s59F sticky blocked retract returns 1"
s59_f_cnt:    .asciz "s59F log count 7"
s59_f_g0:     .asciz "s59F source B36 sticky"
s59_f_g1:     .asciz "s59F arm removed"
s59_f_g2:     .asciz "s59F obsidian intact at twoPos"
s59_f_l0:     .asciz "s59F log0 source B36 flags276"
s59_f_l4:     .asciz "s59F log4 REMOVE_BLOCK arm flag0"
s59_f_l5:     .asciz "s59F log5 CONTRACT sound id1"
s59_f_l6:     .asciz "s59F log6 gameEvent DEACTIVATE"
s59_f_bem:    .asciz "s59F source BE moved default base42"
s59_f_nobe:   .asciz "s59F no BE at arm (not pulled)"
# Test G
s59_g_ret:    .asciz "s59G b0=2 pistonPiece retract returns 1"
s59_g_cnt:    .asciz "s59G log count 9"
s59_g_g0:     .asciz "s59G source B36 sticky"
s59_g_g1:     .asciz "s59G piston head at arm untouched"
s59_g_g2:     .asciz "s59G twoPos B36 finalized to stone1"
s59_g_l4:     .asciz "s59G log4 finalTick remove moving BE at twoPos"
s59_g_l5:     .asciz "s59G log5 finalTick set stone flags3"
s59_g_l6:     .asciz "s59G log6 finalTick neighborChanged state1 dir5"
s59_g_l7:     .asciz "s59G log7 contract sound"
s59_g_l8:     .asciz "s59G log8 gameEvent DEACTIVATE"
s59_g_nobe:   .asciz "s59G BE at twoPos removed"
# Test H
s59_h_ret:    .asciz "s59H non-sticky retract returns 1"
s59_h_cnt:    .asciz "s59H log count 7"
s59_h_g0:     .asciz "s59H source B36 non-sticky east 78"
s59_h_g1:     .asciz "s59H arm removed by removeBlock"
s59_h_g2:     .asciz "s59H stone at twoPos untouched"
s59_h_l4:     .asciz "s59H log4 REMOVE_BLOCK arm flag0"
s59_h_bem:    .asciz "s59H source BE moved default base40"
# Test I
s59_i_ret:    .asciz "s59I extend trigger returns 1"
s59_i_cnt:    .asciz "s59I log count 9"
s59_i_g0:     .asciz "s59I source piston extended state41"
s59_i_g1:     .asciz "s59I arm B36 78"
s59_i_g2:     .asciz "s59I dest B36 78"
s59_i_l7:     .asciz "s59I log6 set extended piston base flags67"
s59_i_l7a:    .asciz "s59I log6 flags == 67"
s59_i_l8:     .asciz "s59I log7 EXTEND sound id0"
s59_i_l9:     .asciz "s59I log8 gameEvent BLOCK_ACTIVATE(0)"
s59_i_bem:    .asciz "s59I BE arm moved head64 source1"
s59_i_bed:    .asciz "s59I BE dest moved stone1 source0"

.section .text

.macro S59_EQ expect, name
    mov     edi, eax
    mov     esi, \expect
    lea     rdx, [rip + \name]
    call    rt_check_eq
.endm

.macro S59_GRID x, y, z, expect, name
    mov     edi, \x
    mov     esi, \y
    mov     edx, \z
    call    s59_grid_get
    S59_EQ \expect, \name
.endm

.macro S59_BEF x, y, z, off, expect, name
    mov     edi, \x
    mov     esi, \y
    mov     edx, \z
    mov     ecx, \off
    call    s59_be_get_field
    S59_EQ \expect, \name
.endm

.macro S59_LOG idx, type, x, y, z, a, name
    mov     edi, \idx
    mov     esi, \type
    mov     edx, \x
    mov     ecx, \y
    mov     r8d, \z
    mov     r9d, \a
    call    s59_log_match
    S59_EQ 1, \name
.endm

.macro S59_LOGF idx, off, expect, name
    mov     edi, \idx
    mov     esi, \off
    call    s59_log_get
    S59_EQ \expect, \name
.endm

# ---------------- mock world callbacks ----------------
.global s59_get_state
s59_get_state:
    jmp     world_get_block
.global s59_set_state
s59_set_state:
    # args: rdi world, esi x, edx y, ecx z, r8d state, r9d flags
    mov     eax, dword ptr [rip + s59_log_count]
    cmp     eax, 512
    jae     .Ls59ss_logskip
    mov     r10d, eax
    shl     r10d, 5
    lea     r11, [rip + s59_log]
    add     r11, r10
    mov     dword ptr [r11 + 0], 1
    mov     dword ptr [r11 + 4], esi
    mov     dword ptr [r11 + 8], edx
    mov     dword ptr [r11 + 12], ecx
    mov     dword ptr [r11 + 16], r8d
    mov     dword ptr [r11 + 20], r9d
    mov     dword ptr [r11 + 24], 0
    mov     dword ptr [r11 + 28], 0
    inc     eax
    mov     dword ptr [rip + s59_log_count], eax
.Ls59ss_logskip:
    jmp     world_set_block

.global s59_add_moving
s59_add_moving:
    # rdi world, esi x, edx y, ecx z, r8 req*
    mov     eax, dword ptr [rip + s59_log_count]
    cmp     eax, 512
    jae     .Ls59am_logskip
    mov     r10d, eax
    shl     r10d, 5
    lea     r11, [rip + s59_log]
    add     r11, r10
    mov     dword ptr [r11 + 0], 2
    mov     dword ptr [r11 + 4], esi
    mov     dword ptr [r11 + 8], edx
    mov     dword ptr [r11 + 12], ecx
    mov     r9d, dword ptr [r8 + 0]
    mov     dword ptr [r11 + 16], r9d
    mov     r9d, dword ptr [r8 + 4]
    mov     dword ptr [r11 + 20], r9d
    mov     r9d, dword ptr [r8 + 8]
    mov     dword ptr [r11 + 24], r9d
    mov     r9d, dword ptr [r8 + 12]
    mov     dword ptr [r11 + 28], r9d
    inc     eax
    mov     dword ptr [rip + s59_log_count], eax
.Ls59am_logskip:
    xor     r10d, r10d
.Ls59am_find:
    cmp     r10d, 16
    jae     .Ls59am_done
    mov     r11d, r10d
    shl     r11d, 5
    lea     r9, [rip + s59_be]
    add     r9, r11
    cmp     dword ptr [r9 + 0], 0
    je      .Ls59am_store
    inc     r10d
    jmp     .Ls59am_find
.Ls59am_store:
    mov     dword ptr [r9 + 0], 1
    mov     dword ptr [r9 + 4], esi
    mov     dword ptr [r9 + 8], edx
    mov     dword ptr [r9 + 12], ecx
    mov     eax, dword ptr [r8 + 0]
    mov     dword ptr [r9 + 16], eax
    mov     eax, dword ptr [r8 + 4]
    mov     dword ptr [r9 + 20], eax
    mov     eax, dword ptr [r8 + 8]
    mov     dword ptr [r9 + 24], eax
    mov     eax, dword ptr [r8 + 12]
    mov     dword ptr [r9 + 28], eax
.Ls59am_done:
    ret

.global s59_get_moving
s59_get_moving:
    # rdi world, esi x, edx y, ecx z, r8 out
    xor     r9d, r9d
.Ls59gm_find:
    cmp     r9d, 16
    jae     .Ls59gm_none
    mov     r10d, r9d
    shl     r10d, 5
    lea     r11, [rip + s59_be]
    add     r11, r10
    cmp     dword ptr [r11 + 0], 0
    je      .Ls59gm_next
    cmp     dword ptr [r11 + 4], esi
    jne     .Ls59gm_next
    cmp     dword ptr [r11 + 8], edx
    jne     .Ls59gm_next
    cmp     dword ptr [r11 + 12], ecx
    jne     .Ls59gm_next
    mov     eax, dword ptr [r11 + 16]
    mov     dword ptr [r8 + 0], eax
    mov     eax, dword ptr [r11 + 20]
    mov     dword ptr [r8 + 4], eax
    mov     eax, dword ptr [r11 + 24]
    mov     dword ptr [r8 + 8], eax
    mov     eax, dword ptr [r11 + 28]
    mov     dword ptr [r8 + 12], eax
    mov     eax, 1
    ret
.Ls59gm_next:
    inc     r9d
    jmp     .Ls59gm_find
.Ls59gm_none:
    xor     eax, eax
    ret

.global s59_remove_moving
s59_remove_moving:
    mov     eax, dword ptr [rip + s59_log_count]
    cmp     eax, 512
    jae     .Ls59rm_logskip
    mov     r10d, eax
    shl     r10d, 5
    lea     r11, [rip + s59_log]
    add     r11, r10
    mov     dword ptr [r11 + 0], 10
    mov     dword ptr [r11 + 4], esi
    mov     dword ptr [r11 + 8], edx
    mov     dword ptr [r11 + 12], ecx
    mov     dword ptr [r11 + 16], 0
    mov     dword ptr [r11 + 20], 0
    mov     dword ptr [r11 + 24], 0
    mov     dword ptr [r11 + 28], 0
    inc     eax
    mov     dword ptr [rip + s59_log_count], eax
.Ls59rm_logskip:
    xor     r9d, r9d
.Ls59rm_find:
    cmp     r9d, 16
    jae     .Ls59rm_done
    mov     r10d, r9d
    shl     r10d, 5
    lea     r11, [rip + s59_be]
    add     r11, r10
    cmp     dword ptr [r11 + 0], 0
    je      .Ls59rm_next
    cmp     dword ptr [r11 + 4], esi
    jne     .Ls59rm_next
    cmp     dword ptr [r11 + 8], edx
    jne     .Ls59rm_next
    cmp     dword ptr [r11 + 12], ecx
    jne     .Ls59rm_next
    mov     dword ptr [r11 + 0], 0
    ret
.Ls59rm_next:
    inc     r9d
    jmp     .Ls59rm_find
.Ls59rm_done:
    ret

# callback macros: log type and a=arg5 (r8d) plus optional b=r9d
.macro S59_CB1 name, num
.global \name
\name:
    mov     eax, dword ptr [rip + s59_log_count]
    cmp     eax, 512
    jae     .Ls59cb1_skip\@
    mov     r10d, eax
    shl     r10d, 5
    lea     r11, [rip + s59_log]
    add     r11, r10
    mov     dword ptr [r11 + 0], \num
    mov     dword ptr [r11 + 4], esi
    mov     dword ptr [r11 + 8], edx
    mov     dword ptr [r11 + 12], ecx
    mov     dword ptr [r11 + 16], r8d
    mov     dword ptr [r11 + 20], 0
    mov     dword ptr [r11 + 24], 0
    mov     dword ptr [r11 + 28], 0
    inc     eax
    mov     dword ptr [rip + s59_log_count], eax
.Ls59cb1_skip\@:
    ret
.endm

.macro S59_CB2 name, num
.global \name
\name:
    mov     eax, dword ptr [rip + s59_log_count]
    cmp     eax, 512
    jae     .Ls59cb2_skip\@
    mov     r10d, eax
    shl     r10d, 5
    lea     r11, [rip + s59_log]
    add     r11, r10
    mov     dword ptr [r11 + 0], \num
    mov     dword ptr [r11 + 4], esi
    mov     dword ptr [r11 + 8], edx
    mov     dword ptr [r11 + 12], ecx
    mov     dword ptr [r11 + 16], r8d
    mov     dword ptr [r11 + 20], r9d
    mov     dword ptr [r11 + 24], 0
    mov     dword ptr [r11 + 28], 0
    inc     eax
    mov     dword ptr [rip + s59_log_count], eax
.Ls59cb2_skip\@:
    ret
.endm

S59_CB1 s59_drop, 3
S59_CB1 s59_game_event, 4
S59_CB2 s59_level_event, 5
S59_CB2 s59_update_neighbors, 6
S59_CB2 s59_update_indirect, 7
S59_CB2 s59_update_neighbor_shapes, 8
S59_CB1 s59_affect_removal, 9
S59_CB1 s59_sound, 13
S59_CB2 s59_neighbor_changed, 12

.global s59_remove_block
s59_remove_block:
    mov     eax, dword ptr [rip + s59_log_count]
    cmp     eax, 512
    jae     .Ls59rb_logskip
    mov     r10d, eax
    shl     r10d, 5
    lea     r11, [rip + s59_log]
    add     r11, r10
    mov     dword ptr [r11 + 0], 11
    mov     dword ptr [r11 + 4], esi
    mov     dword ptr [r11 + 8], edx
    mov     dword ptr [r11 + 12], ecx
    mov     dword ptr [r11 + 16], r8d
    mov     dword ptr [r11 + 20], 0
    mov     dword ptr [r11 + 24], 0
    mov     dword ptr [r11 + 28], 0
    inc     eax
    mov     dword ptr [rip + s59_log_count], eax
.Ls59rb_logskip:
    xor     r8d, r8d
    jmp     world_set_block

# ---------------- helpers ----------------
s59_reset:
    lea     rdi, [rip + s59_be]
    xor     eax, eax
    mov     ecx, 64
    rep     stosq
    mov     dword ptr [rip + s59_log_count], 0
    sub     rsp, 8
    xor     edi, edi
    call    world_create
    mov     qword ptr [rip + s59_world], rax
    add     rsp, 8
    ret

s59_put:
    # edi=x, esi=y, edx=z, ecx=state
    mov     r8d, ecx
    mov     ecx, edx
    mov     edx, esi
    mov     esi, edi
    mov     rdi, qword ptr [rip + s59_world]
    jmp     world_set_block

s59_grid_get:
    mov     ecx, edx
    mov     edx, esi
    mov     esi, edi
    mov     rdi, qword ptr [rip + s59_world]
    jmp     world_get_block

s59_be_get_field:
    # edi=x, esi=y, edx=z, ecx=offset -> eax value or -1
    xor     r8d, r8d
.Ls59bgf_loop:
    cmp     r8d, 16
    jae     .Ls59bgf_none
    mov     r9d, r8d
    shl     r9d, 5
    lea     r10, [rip + s59_be]
    add     r10, r9
    cmp     dword ptr [r10 + 0], 0
    je      .Ls59bgf_next
    cmp     dword ptr [r10 + 4], edi
    jne     .Ls59bgf_next
    cmp     dword ptr [r10 + 8], esi
    jne     .Ls59bgf_next
    cmp     dword ptr [r10 + 12], edx
    jne     .Ls59bgf_next
    mov     eax, dword ptr [r10 + rcx + 16]
    ret
.Ls59bgf_next:
    inc     r8d
    jmp     .Ls59bgf_loop
.Ls59bgf_none:
    mov     eax, -1
    ret

s59_log_match:
    # edi idx, esi type, edx x, ecx y, r8d z, r9d a -> eax 1/0
    cmp     edi, dword ptr [rip + s59_log_count]
    jae     .Ls59lm_no
    mov     eax, edi
    shl     eax, 5
    lea     r10, [rip + s59_log]
    add     r10, rax
    cmp     dword ptr [r10 + 0], esi
    jne     .Ls59lm_no
    cmp     dword ptr [r10 + 4], edx
    jne     .Ls59lm_no
    cmp     dword ptr [r10 + 8], ecx
    jne     .Ls59lm_no
    cmp     dword ptr [r10 + 12], r8d
    jne     .Ls59lm_no
    cmp     dword ptr [r10 + 16], r9d
    jne     .Ls59lm_no
    mov     eax, 1
    ret
.Ls59lm_no:
    xor     eax, eax
    ret

s59_log_get:
    # edi idx, esi offset -> eax value or -1
    cmp     edi, dword ptr [rip + s59_log_count]
    jae     .Ls59lg_bad
    mov     eax, edi
    shl     eax, 5
    lea     r10, [rip + s59_log]
    add     r10, rax
    mov     eax, dword ptr [r10 + rsi]
    ret
.Ls59lg_bad:
    mov     eax, -1
    ret

s59_log_find:
    # edi type, esi x, edx y, ecx z, r8d a -> eax index or -1
    xor     r9d, r9d
    mov     r10d, dword ptr [rip + s59_log_count]
.Ls59lf_loop:
    cmp     r9d, r10d
    jae     .Ls59lf_no
    mov     eax, r9d
    shl     eax, 5
    lea     r11, [rip + s59_log]
    add     r11, rax
    cmp     dword ptr [r11 + 0], edi
    jne     .Ls59lf_next
    cmp     dword ptr [r11 + 4], esi
    jne     .Ls59lf_next
    cmp     dword ptr [r11 + 8], edx
    jne     .Ls59lf_next
    cmp     dword ptr [r11 + 12], ecx
    jne     .Ls59lf_next
    cmp     dword ptr [r11 + 16], r8d
    jne     .Ls59lf_next
    mov     eax, r9d
    ret
.Ls59lf_next:
    inc     r9d
    jmp     .Ls59lf_loop
.Ls59lf_no:
    mov     eax, -1
    ret

s59_init_input:
    # rdi=in, esi=px, edx=py, ecx=pz, r8d=dir, r9d=ext
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    push    rbp
    sub     rsp, 8
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14d, ecx
    mov     r15d, r8d
    mov     ebp, r9d
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, S59_I_SIZE
    call    rt_memset
    mov     rax, qword ptr [rip + s59_world]
    mov     qword ptr [rbx + S59_I_WORLD], rax
    mov     rax, qword ptr [rip + s59_bb_table]
    mov     qword ptr [rbx + S59_I_BB], rax
    lea     rax, [rip + s59_ops]
    mov     qword ptr [rbx + S59_I_OPS], rax
    mov     qword ptr [rbx + S59_I_BORDER], 0
    mov     dword ptr [rbx + S59_I_PX], r12d
    mov     dword ptr [rbx + S59_I_PY], r13d
    mov     dword ptr [rbx + S59_I_PZ], r14d
    mov     dword ptr [rbx + S59_I_DIR], r15d
    mov     dword ptr [rbx + S59_I_EXT], ebp
    mov     dword ptr [rbx + S59_I_STICKY], 0
    mov     dword ptr [rbx + S59_I_MINY], -64
    mov     dword ptr [rbx + S59_I_MAXY], 319
    mov     dword ptr [rbx + S59_I_CLIENT], 0
    mov     edi, r15d
    xor     esi, esi
    mov     edx, ebp
    call    pe_make_base
    mov     dword ptr [rbx + S59_I_PSTATE], eax
    mov     dword ptr [rbx + S59_I_SIGNAL], 0
    mov     dword ptr [rbx + S59_I_B0], 0
    mov     dword ptr [rbx + S59_I_B1], r15d
    mov     dword ptr [rbx + S59_I_SIZE - 4], 0
    add     rsp, 8
    pop     rbp
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------- Test A: push stages, pop destroy, B36, head source ----
s59_test_a:
    push    rbx
    push    r12
    sub     rsp, 104
    mov     r12, rsp
    call    s59_reset
    mov     edi, 0
    mov     esi, 0
    mov     edx, 0
    mov     ecx, 40
    call    s59_put
    mov     edi, 1
    mov     esi, 0
    mov     edx, 0
    mov     ecx, 1
    call    s59_put
    mov     edi, 2
    mov     esi, 0
    mov     edx, 0
    mov     ecx, 1
    call    s59_put
    mov     edi, 3
    mov     esi, 0
    mov     edx, 0
    mov     ecx, 5
    call    s59_put
    mov     rdi, r12
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 5
    xor     r9d, r9d
    call    s59_init_input
    mov     dword ptr [r12 + S59_I_EXT], 1
    mov     rdi, r12
    call    piston_exec_move_blocks
    S59_EQ 1, s59_a_ret
    mov     eax, dword ptr [rip + s59_log_count]
    S59_EQ 15, s59_a_cnt
    S59_GRID 0, 0, 0, 40, s59_a_g0
    S59_GRID 1, 0, 0, 78, s59_a_g1
    S59_GRID 2, 0, 0, 78, s59_a_g2
    S59_GRID 3, 0, 0, 78, s59_a_g3
    S59_GRID 4, 0, 0, 0, s59_a_g4
    S59_LOG 0, 3, 3, 0, 0, 5, s59_a_l0
    S59_LOG 1, 1, 3, 0, 0, 0, s59_a_l1
    S59_LOGF 1, 20, 18, s59_a_l1b
    S59_LOG 2, 4, 3, 0, 0, 5, s59_a_l2
    S59_LOG 3, 1, 3, 0, 0, 78, s59_a_l3
    S59_LOGF 3, 20, 324, s59_a_l3b
    S59_LOG 4, 2, 3, 0, 0, 1, s59_a_l4
    S59_LOGF 4, 28, 0, s59_a_l4d
    S59_LOG 6, 2, 2, 0, 0, 1, s59_a_l6
    S59_LOG 8, 2, 1, 0, 0, 64, s59_a_l8
    S59_LOGF 8, 16, 64, s59_a_l8c
    S59_LOGF 8, 28, 1, s59_a_l8d
    S59_LOG 9, 9, 3, 0, 0, 5, s59_a_l9
    S59_LOG 10, 7, 3, 0, 0, 5, s59_a_l10
    S59_LOG 11, 6, 3, 0, 0, 5, s59_a_l11
    S59_LOG 12, 6, 2, 0, 0, 1, s59_a_l12
    S59_LOG 13, 6, 1, 0, 0, 1, s59_a_l13
    S59_LOG 14, 6, 1, 0, 0, 64, s59_a_l14
    S59_BEF 1, 0, 0, 0, 64, s59_a_be1
    S59_BEF 1, 0, 0, 4, 5, s59_a_be1d
    S59_BEF 1, 0, 0, 8, 1, s59_a_be1e
    S59_BEF 1, 0, 0, 12, 1, s59_a_be1s
    S59_BEF 2, 0, 0, 0, 1, s59_a_be2m
    S59_BEF 2, 0, 0, 4, 5, s59_a_be2d
    S59_BEF 2, 0, 0, 12, 0, s59_a_be2s
    S59_BEF 3, 0, 0, 0, 1, s59_a_be3m
    add     rsp, 104
    pop     r12
    pop     rbx
    ret

# ---------------- Test B: sticky branch deleted with flags82 ----
s59_test_b:
    push    rbx
    push    r12
    sub     rsp, 104
    mov     r12, rsp
    call    s59_reset
    # base (0,0,0)=40, slime (1,0,0)=2, stone (2,0,0)=1, stone (1,1,0)=1
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 40
    call    s59_put
    mov     edi, 1
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 2
    call    s59_put
    mov     edi, 2
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 1
    call    s59_put
    mov     edi, 1
    mov     esi, 1
    xor     edx, edx
    mov     ecx, 1
    call    s59_put
    mov     rdi, r12
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 5
    xor     r9d, r9d
    call    s59_init_input
    mov     dword ptr [r12 + S59_I_EXT], 1
    mov     rdi, r12
    call    piston_exec_move_blocks
    S59_EQ 1, s59_b_ret
    S59_GRID 1, 1, 0, 0, s59_b_g
    mov     edi, 1
    mov     esi, 1
    mov     edx, 1
    xor     ecx, ecx
    xor     r8d, r8d
    call    s59_log_find
    mov     ebx, eax
    cmp     eax, -1
    setne   al
    movzx   eax, al
    S59_EQ 1, s59_b_find82
    mov     edi, ebx
    mov     esi, 20
    call    s59_log_get
    S59_EQ 82, s59_b_flag82
    S59_GRID 1, 0, 0, 78, s59_b_src
    S59_GRID 2, 0, 0, 78, s59_b_line2
    S59_GRID 3, 0, 0, 78, s59_b_line3
    S59_GRID 2, 1, 0, 78, s59_b_dest
    S59_BEF 2, 1, 0, 0, 1, s59_b_bem
    S59_BEF 2, 0, 0, 0, 2, s59_b_bes
    S59_BEF 1, 0, 0, 0, 64, s59_b_head
    add     rsp, 104
    pop     r12
    pop     rbx
    ret

# ---------------- Test C: retract moveBlocks flags 276/324/82 ----
s59_test_c:
    push    rbx
    push    r12
    sub     rsp, 104
    mov     r12, rsp
    call    s59_reset
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 41
    call    s59_put
    mov     edi, 1
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 64
    call    s59_put
    mov     edi, 2
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 1
    call    s59_put
    mov     rdi, r12
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 5
    xor     r9d, r9d
    call    s59_init_input
    mov     dword ptr [r12 + S59_I_EXT], 0
    mov     rdi, r12
    call    piston_exec_move_blocks
    S59_EQ 1, s59_c_ret
    mov     eax, dword ptr [rip + s59_log_count]
    S59_EQ 8, s59_c_cnt
    S59_GRID 0, 0, 0, 41, s59_c_g0
    S59_GRID 1, 0, 0, 78, s59_c_g1
    S59_GRID 2, 0, 0, 0, s59_c_g2
    S59_LOG 0, 1, 1, 0, 0, 0, s59_c_l0
    S59_LOGF 0, 20, 276, s59_c_l0b
    S59_LOG 1, 1, 1, 0, 0, 78, s59_c_l1
    S59_LOG 2, 2, 1, 0, 0, 1, s59_c_l2
    S59_LOG 3, 1, 2, 0, 0, 0, s59_c_l3
    S59_LOGF 3, 20, 82, s59_c_l3b
    S59_LOG 4, 7, 2, 0, 0, 1, s59_c_l4
    S59_LOG 5, 8, 2, 0, 0, 0, s59_c_l5
    S59_LOG 6, 7, 2, 0, 0, 0, s59_c_l6
    S59_LOG 7, 6, 2, 0, 0, 1, s59_c_l7
    S59_BEF 1, 0, 0, 0, 1, s59_c_be1m
    S59_BEF 1, 0, 0, 8, 0, s59_c_be1e
    S59_BEF 1, 0, 0, 12, 0, s59_c_be1s
    add     rsp, 104
    pop     r12
    pop     rbx
    ret

# ---------------- Test D: finalTick ordinary + source retracting ----
s59_test_d:
    push    rbx
    push    r12
    sub     rsp, 104
    mov     r12, rsp
    call    s59_reset
    # set world B36 at (1,0,0)=78 and BE stone dir5 ext1 source0
    mov     edi, 1
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 78
    call    s59_put
    # BE via mock add (use local req at rsp+88)
    mov     dword ptr [rsp + 88], 1
    mov     dword ptr [rsp + 92], 5
    mov     dword ptr [rsp + 96], 1
    mov     dword ptr [rsp + 100], 0
    mov     rdi, qword ptr [rip + s59_world]
    mov     esi, 1
    xor     edx, edx
    xor     ecx, ecx
    lea     r8, [rsp + 88]
    call    s59_add_moving
    mov     dword ptr [rip + s59_log_count], 0
    mov     rdi, r12
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 5
    mov     r9d, 1
    call    s59_init_input
    mov     rdi, r12
    mov     esi, 1
    xor     edx, edx
    xor     ecx, ecx
    call    piston_exec_final_tick
    S59_EQ 1, s59_d_ret
    S59_GRID 1, 0, 0, 1, s59_d_g
    mov     eax, dword ptr [rip + s59_log_count]
    S59_EQ 3, s59_d_cnt
    S59_LOG 0, 10, 1, 0, 0, 0, s59_d_l0
    S59_LOG 1, 1, 1, 0, 0, 1, s59_d_l1
    S59_LOGF 1, 20, 3, s59_d_l1b
    S59_LOG 2, 12, 1, 0, 0, 1, s59_d_l2
    S59_LOGF 2, 20, 5, s59_d_l2
    S59_BEF 1, 0, 0, 0, -1, s59_d_be
    # source retract BE at (2,0,0): head66 dir5 ext0 source1
    call    s59_reset
    mov     edi, 2
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 78
    call    s59_put
    mov     dword ptr [rsp + 88], 66
    mov     dword ptr [rsp + 92], 5
    mov     dword ptr [rsp + 96], 0
    mov     dword ptr [rsp + 100], 1
    mov     rdi, qword ptr [rip + s59_world]
    mov     esi, 2
    xor     edx, edx
    xor     ecx, ecx
    lea     r8, [rsp + 88]
    call    s59_add_moving
    mov     dword ptr [rip + s59_log_count], 0
    mov     rdi, r12
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 5
    xor     r9d, r9d
    call    s59_init_input
    mov     rdi, r12
    mov     esi, 2
    xor     edx, edx
    xor     ecx, ecx
    call    piston_exec_final_tick
    S59_EQ 1, s59_d2_ret
    S59_GRID 2, 0, 0, 0, s59_d2_g
    S59_LOG 1, 1, 2, 0, 0, 0, s59_d2_l1
    S59_LOG 2, 12, 2, 0, 0, 0, s59_d2_l2
    add     rsp, 104
    pop     r12
    pop     rbx
    ret

# ---------------- Test E: sticky retract pulls block through B36 ----
s59_test_e:
    push    rbx
    push    r12
    sub     rsp, 104
    mov     r12, rsp
    call    s59_reset
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 43
    call    s59_put
    mov     edi, 1
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 66
    call    s59_put
    mov     edi, 2
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 1
    call    s59_put
    mov     rdi, r12
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 5
    xor     r9d, r9d
    call    s59_init_input
    mov     dword ptr [r12 + S59_I_PSTATE], 43
    mov     dword ptr [r12 + S59_I_STICKY], 1
    mov     dword ptr [r12 + S59_I_B0], 1
    mov     dword ptr [r12 + S59_I_B1], 5
    mov     rdi, r12
    call    piston_exec_trigger_event
    S59_EQ 1, s59_e_ret
    mov     eax, dword ptr [rip + s59_log_count]
    S59_EQ 14, s59_e_cnt
    S59_GRID 0, 0, 0, 79, s59_e_g0
    S59_GRID 1, 0, 0, 78, s59_e_g1
    S59_GRID 2, 0, 0, 0, s59_e_g2
    S59_LOG 0, 1, 0, 0, 0, 79, s59_e_l0
    S59_LOGF 0, 20, 276, s59_e_l0b
    S59_LOG 1, 2, 0, 0, 0, 42, s59_e_l1
    S59_LOGF 1, 28, 1, s59_e_l1d
    S59_LOG 2, 6, 0, 0, 0, 79, s59_e_l2
    S59_LOG 3, 8, 0, 0, 0, 79, s59_e_l3
    S59_LOG 4, 1, 1, 0, 0, 0, s59_e_l4
    S59_LOG 5, 1, 1, 0, 0, 78, s59_e_l5
    S59_LOG 6, 2, 1, 0, 0, 1, s59_e_l6
    S59_LOG 7, 1, 2, 0, 0, 0, s59_e_l7
    S59_LOG 11, 6, 2, 0, 0, 1, s59_e_l11
    S59_LOG 12, 13, 0, 0, 0, 1, s59_e_l12
    S59_LOG 13, 4, 0, 0, 0, 4, s59_e_l13
    S59_BEF 0, 0, 0, 0, 42, s59_e_bem
    S59_BEF 0, 0, 0, 4, 5, s59_e_bed
    S59_BEF 0, 0, 0, 8, 0, s59_e_bee
    S59_BEF 0, 0, 0, 12, 1, s59_e_bes
    S59_BEF 1, 0, 0, 0, 1, s59_e_armm
    S59_BEF 1, 0, 0, 12, 0, s59_e_armd
    add     rsp, 104
    pop     r12
    pop     rbx
    ret

# ---------------- Test F: sticky pull blocked by obsidian -> removeBlock ----
s59_test_f:
    push    rbx
    push    r12
    sub     rsp, 104
    mov     r12, rsp
    call    s59_reset
    xor     edi, edi
    mov     esi, 4
    xor     edx, edx
    mov     ecx, 43
    call    s59_put
    mov     edi, 1
    mov     esi, 4
    xor     edx, edx
    mov     ecx, 66
    call    s59_put
    mov     edi, 2
    mov     esi, 4
    xor     edx, edx
    mov     ecx, 6
    call    s59_put
    mov     rdi, r12
    xor     esi, esi
    mov     edx, 4
    xor     ecx, ecx
    mov     r8d, 5
    xor     r9d, r9d
    call    s59_init_input
    mov     dword ptr [r12 + S59_I_PSTATE], 43
    mov     dword ptr [r12 + S59_I_B0], 1
    mov     dword ptr [r12 + S59_I_B1], 5
    mov     rdi, r12
    call    piston_exec_trigger_event
    S59_EQ 1, s59_f_ret
    mov     eax, dword ptr [rip + s59_log_count]
    S59_EQ 7, s59_f_cnt
    S59_GRID 0, 4, 0, 79, s59_f_g0
    S59_GRID 1, 4, 0, 0, s59_f_g1
    S59_GRID 2, 4, 0, 6, s59_f_g2
    S59_LOG 0, 1, 0, 4, 0, 79, s59_f_l0
    S59_LOG 4, 11, 1, 4, 0, 0, s59_f_l4
    S59_LOG 5, 13, 0, 4, 0, 1, s59_f_l5
    S59_LOG 6, 4, 0, 4, 0, 4, s59_f_l6
    S59_BEF 0, 4, 0, 0, 42, s59_f_bem
    S59_BEF 1, 4, 0, 0, -1, s59_f_nobe
    add     rsp, 104
    pop     r12
    pop     rbx
    ret

# ---------------- Test G: b0=2 sees extending B36 at twoPos -> finalTick, pistonPiece ----
s59_test_g:
    push    rbx
    push    r12
    sub     rsp, 104
    mov     r12, rsp
    call    s59_reset
    xor     edi, edi
    mov     esi, 8
    xor     edx, edx
    mov     ecx, 43
    call    s59_put
    mov     edi, 1
    mov     esi, 8
    xor     edx, edx
    mov     ecx, 66
    call    s59_put
    mov     edi, 2
    mov     esi, 8
    xor     edx, edx
    mov     ecx, 78
    call    s59_put
    # BE at twoPos: stone dir5 ext1 source0
    mov     dword ptr [rsp + 88], 1
    mov     dword ptr [rsp + 92], 5
    mov     dword ptr [rsp + 96], 1
    mov     dword ptr [rsp + 100], 0
    mov     rdi, qword ptr [rip + s59_world]
    mov     esi, 2
    mov     edx, 8
    xor     ecx, ecx
    lea     r8, [rsp + 88]
    call    s59_add_moving
    mov     dword ptr [rip + s59_log_count], 0
    mov     rdi, r12
    xor     esi, esi
    mov     edx, 8
    xor     ecx, ecx
    mov     r8d, 5
    xor     r9d, r9d
    call    s59_init_input
    mov     dword ptr [r12 + S59_I_PSTATE], 43
    mov     dword ptr [r12 + S59_I_B0], 2
    mov     dword ptr [r12 + S59_I_B1], 5
    mov     rdi, r12
    call    piston_exec_trigger_event
    S59_EQ 1, s59_g_ret
    mov     eax, dword ptr [rip + s59_log_count]
    S59_EQ 9, s59_g_cnt
    S59_GRID 0, 8, 0, 79, s59_g_g0
    S59_GRID 1, 8, 0, 66, s59_g_g1
    S59_GRID 2, 8, 0, 1, s59_g_g2
    S59_LOG 4, 10, 2, 8, 0, 0, s59_g_l4
    S59_LOG 5, 1, 2, 8, 0, 1, s59_g_l5
    S59_LOG 6, 12, 2, 8, 0, 1, s59_g_l6
    S59_LOG 7, 13, 0, 8, 0, 1, s59_g_l7
    S59_LOG 8, 4, 0, 8, 0, 4, s59_g_l8
    S59_BEF 2, 8, 0, 0, -1, s59_g_nobe
    add     rsp, 104
    pop     r12
    pop     rbx
    ret

# ---------------- Test H: non-sticky retract removes head, no pull ----
s59_test_h:
    push    rbx
    push    r12
    sub     rsp, 104
    mov     r12, rsp
    call    s59_reset
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 41
    call    s59_put
    mov     edi, 1
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 64
    call    s59_put
    mov     edi, 2
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 1
    call    s59_put
    mov     rdi, r12
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 5
    xor     r9d, r9d
    call    s59_init_input
    mov     dword ptr [r12 + S59_I_PSTATE], 41
    mov     dword ptr [r12 + S59_I_B0], 1
    mov     dword ptr [r12 + S59_I_B1], 5
    mov     rdi, r12
    call    piston_exec_trigger_event
    S59_EQ 1, s59_h_ret
    mov     eax, dword ptr [rip + s59_log_count]
    S59_EQ 7, s59_h_cnt
    S59_GRID 0, 0, 0, 78, s59_h_g0
    S59_GRID 1, 0, 0, 0, s59_h_g1
    S59_GRID 2, 0, 0, 1, s59_h_g2
    S59_LOG 4, 11, 1, 0, 0, 0, s59_h_l4
    S59_BEF 0, 0, 0, 0, 40, s59_h_bem
    add     rsp, 104
    pop     r12
    pop     rbx
    ret

# ---------------- Test I: trigger b0=0 extend sets extended state flags67 ----
s59_test_i:
    push    rbx
    push    r12
    sub     rsp, 104
    mov     r12, rsp
    call    s59_reset
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 40
    call    s59_put
    mov     edi, 1
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 1
    call    s59_put
    mov     rdi, r12
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 5
    xor     r9d, r9d
    call    s59_init_input
    mov     dword ptr [r12 + S59_I_PSTATE], 40
    mov     dword ptr [r12 + S59_I_SIGNAL], 1
    mov     dword ptr [r12 + S59_I_B0], 0
    mov     dword ptr [r12 + S59_I_B1], 5
    mov     rdi, r12
    call    piston_exec_trigger_event
    S59_EQ 1, s59_i_ret
    mov     eax, dword ptr [rip + s59_log_count]
    S59_EQ 9, s59_i_cnt
    S59_GRID 0, 0, 0, 41, s59_i_g0
    S59_GRID 1, 0, 0, 78, s59_i_g1
    S59_GRID 2, 0, 0, 78, s59_i_g2
    S59_LOG 6, 1, 0, 0, 0, 41, s59_i_l7
    S59_LOGF 6, 20, 67, s59_i_l7a
    S59_LOG 7, 13, 0, 0, 0, 0, s59_i_l8
    S59_LOG 8, 4, 0, 0, 0, 0, s59_i_l9
    S59_BEF 1, 0, 0, 0, 64, s59_i_bem
    S59_BEF 1, 0, 0, 12, 1, s59_i_bem
    S59_BEF 2, 0, 0, 0, 1, s59_i_bed
    S59_BEF 2, 0, 0, 12, 0, s59_i_bed
    add     rsp, 104
    pop     r12
    pop     rbx
    ret

.global selftest59_main
.type selftest59_main, @function
selftest59_main:
    push    rbx
    push    r12
    sub     rsp, 8
    call    pe_table_create
    mov     qword ptr [rip + s59_bb_table], rax
    test    rax, rax
    setne   al
    movzx   eax, al
    S59_EQ 1, s59_table_nn
    call    s59_test_a
    call    s59_test_b
    call    s59_test_c
    call    s59_test_d
    call    s59_test_e
    call    s59_test_f
    call    s59_test_g
    call    s59_test_h
    call    s59_test_i
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.size selftest59_main, . - selftest59_main

.section .note.GNU-stack,"",@progbits
