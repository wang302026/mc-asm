.intel_syntax noprefix

# ---------------------------------------------------------------------------
# piston_exec.asm - Slice 59
# Exact translation of Java 26.3:
#   net/minecraft/world/level/block/piston/PistonBaseBlock.java
#     moveBlocks(Level, BlockPos, Direction, boolean)
#     triggerEvent(BlockState, Level, BlockPos, int, int)
#   and PistonMovingBlockEntity.finalTick() block replacement part.
#
# The executor is world-agnostic: callers pass a PistonExecInput with a
# PistonExecOps callback table.  The callbacks mirror the Level operations
# used by vanilla so this same code can be bound to World/LevelChunk later.
#
# PistonExecInput (88 bytes):
#   +0  qword world
#   +8  qword BlockBehaviourTable*
#   +16 qword PistonExecOps*
#   +24 qword WorldBorder* (NULL = vanilla default +/-29999984)
#   +32 dword piston x
#   +36 dword piston y
#   +40 dword piston z
#   +44 dword direction (0 DOWN,1 UP,2 NORTH,3 SOUTH,4 WEST,5 EAST)
#   +48 dword extending 0/1
#   +52 dword isSticky 0/1   (moveBlocks: this.isSticky; triggerEvent uses state)
#   +56 dword minY
#   +60 dword maxY
#   +64 dword clientSide 0/1
#   +68 dword pistonState  (triggerEvent: base state 20..43)
#   +72 dword hasSignal    (triggerEvent: getNeighborSignal result)
#   +76 dword event b0
#   +80 dword event b1
#   +84 dword reserved
#
# PistonExecOps (120 bytes, 15 function pointers):
#   +0   get_state(world,x,y,z) -> eax state
#   +8   set_state(world,x,y,z,state,flags)
#   +16  add_moving_be(world,x,y,z,req*) ; req +0 moved,+4 dir,+8 ext,+12 source,
#                                          +16 b36_state
#   +24  drop_resources(world,x,y,z,state)
#   +32  game_event(world,x,y,z,event)
#   +40  level_event(world,x,y,z,event,param)
#   +48  update_neighbors_at(world,x,y,z,state,dir)
#   +56  update_indirect_shapes(world,x,y,z,state,flags)
#   +64  update_neighbor_shapes(world,x,y,z,state,flags)
#   +72  affect_removal(world,x,y,z,state)
#   +80  get_moving_be(world,x,y,z,out*) -> eax 1/0
#         out: +0 moved_state,+4 dir,+8 extending,+12 source
#   +88  remove_moving_be(world,x,y,z)
#   +96  remove_block(world,x,y,z,flag)
#   +104 neighbor_changed(world,x,y,z,state,dir)
#   +112 sound(world,x,y,z,sound_id) ; 0 extend, 1 contract
#
# Synthetic state ID scheme (matches ps_def_specs states 0..12):
#   0 air, 1 stone, 2 slime, 3 honey, 4 glass, 5 poppy(POPPED),
#   6 obsidian(IMMOVEABLE), 7 chest(BE), 8 push_only(PUSH),
#   9 unbreakable(-1), 10 sand, 11 legacy piston base, 12 legacy extended base
#   20..43 piston base: 20 + dir*4 + sticky*2 + extended
#   44..67 piston head: 44 + dir*4 + sticky*2 + short
#   68..79 moving_piston (B36): 68 + dir*2 + sticky
#
# API:
#   piston_exec_input_size() -> 88 ; ops_size() -> 120
#   pe_table_create() -> BlockBehaviourTable* with states 0..12 and 20..79
#   pe_make_base(dir,sticky,ext) / pe_make_head(dir,sticky,short) /
#   pe_make_moving(dir,sticky)
#   pe_is_piston_base / pe_is_piston_head / pe_is_moving_piston
#   pe_base_dir / pe_base_sticky / pe_base_ext / pe_base_extended(state)
#   piston_exec_move_blocks(input) -> eax 1/0
#   piston_exec_final_tick(input,x,y,z) -> eax 1/0
#   piston_exec_trigger_event(input) -> eax 1/0
# ---------------------------------------------------------------------------

.set PE_WORLD, 0
.set PE_BB, 8
.set PE_OPS, 16
.set PE_BORDER, 24
.set PE_PX, 32
.set PE_PY, 36
.set PE_PZ, 40
.set PE_DIR, 44
.set PE_EXT, 48
.set PE_STICKY, 52
.set PE_MINY, 56
.set PE_MAXY, 60
.set PE_CLIENT, 64
.set PE_PSTATE, 68
.set PE_SIGNAL, 72
.set PE_B0, 76
.set PE_B1, 80
.set PE_SIZE, 88

.set PE_OPS_GET_STATE, 0
.set PE_OPS_SET_STATE, 8
.set PE_OPS_ADD_MOVING, 16
.set PE_OPS_DROP, 24
.set PE_OPS_GAME_EVENT, 32
.set PE_OPS_LEVEL_EVENT, 40
.set PE_OPS_UPDATE_NEIGHBORS, 48
.set PE_OPS_UPDATE_INDIRECT, 56
.set PE_OPS_UPDATE_NEIGHBOR_SHAPES, 64
.set PE_OPS_AFFECT_REMOVAL, 72
.set PE_OPS_GET_MOVING, 80
.set PE_OPS_REMOVE_MOVING, 88
.set PE_OPS_REMOVE_BLOCK, 96
.set PE_OPS_NEIGHBOR_CHANGED, 104
.set PE_OPS_SOUND, 112
.set PE_OPS_SIZE, 120

.set PE_GAME_BLOCK_ACTIVATE, 0
.set PE_GAME_BLOCK_DEACTIVATE, 4
.set PE_GAME_BLOCK_DESTROY, 5

.section .rodata
.align 4
pe_dir_dx: .long 0, 0, 0, 0, -1, 1
pe_dir_dy: .long -1, 1, 0, 0, 0, 0
pe_dir_dz: .long 0, 0, -1, 1, 0, 0

.section .text

.macro PE_GET_STATE x, y, z
    mov     rax, qword ptr [r14 + PE_OPS_GET_STATE]
    mov     rdi, r12
    mov     esi, \x
    mov     edx, \y
    mov     ecx, \z
    call    rax
.endm

.macro PE_SET_STATE x, y, z, s, fl
    mov     rax, qword ptr [r14 + PE_OPS_SET_STATE]
    mov     rdi, r12
    mov     esi, \x
    mov     edx, \y
    mov     ecx, \z
    mov     r8d, \s
    mov     r9d, \fl
    call    rax
.endm

.macro PE_ADD_MOVING x, y, z, req
    mov     rax, qword ptr [r14 + PE_OPS_ADD_MOVING]
    mov     rdi, r12
    mov     esi, \x
    mov     edx, \y
    mov     ecx, \z
    lea     r8, [\req]
    call    rax
.endm

.macro PE_DROP x, y, z, s
    mov     rax, qword ptr [r14 + PE_OPS_DROP]
    mov     rdi, r12
    mov     esi, \x
    mov     edx, \y
    mov     ecx, \z
    mov     r8d, \s
    call    rax
.endm

.macro PE_GAME_EVENT x, y, z, ev
    mov     rax, qword ptr [r14 + PE_OPS_GAME_EVENT]
    mov     rdi, r12
    mov     esi, \x
    mov     edx, \y
    mov     ecx, \z
    mov     r8d, \ev
    call    rax
.endm

.macro PE_LEVEL_EVENT x, y, z, ev, param
    mov     rax, qword ptr [r14 + PE_OPS_LEVEL_EVENT]
    mov     rdi, r12
    mov     esi, \x
    mov     edx, \y
    mov     ecx, \z
    mov     r8d, \ev
    mov     r9d, \param
    call    rax
.endm

.macro PE_UPDATE_NEIGHBORS x, y, z, s, d
    mov     rax, qword ptr [r14 + PE_OPS_UPDATE_NEIGHBORS]
    mov     rdi, r12
    mov     esi, \x
    mov     edx, \y
    mov     ecx, \z
    mov     r8d, \s
    mov     r9d, \d
    call    rax
.endm

.macro PE_UPDATE_INDIRECT x, y, z, s, fl
    mov     rax, qword ptr [r14 + PE_OPS_UPDATE_INDIRECT]
    mov     rdi, r12
    mov     esi, \x
    mov     edx, \y
    mov     ecx, \z
    mov     r8d, \s
    mov     r9d, \fl
    call    rax
.endm

.macro PE_UPDATE_NEIGHBOR_SHAPES x, y, z, s, fl
    mov     rax, qword ptr [r14 + PE_OPS_UPDATE_NEIGHBOR_SHAPES]
    mov     rdi, r12
    mov     esi, \x
    mov     edx, \y
    mov     ecx, \z
    mov     r8d, \s
    mov     r9d, \fl
    call    rax
.endm

.macro PE_AFFECT_REMOVAL x, y, z, s
    mov     rax, qword ptr [r14 + PE_OPS_AFFECT_REMOVAL]
    mov     rdi, r12
    mov     esi, \x
    mov     edx, \y
    mov     ecx, \z
    mov     r8d, \s
    call    rax
.endm

.macro PE_GET_MOVING x, y, z, out
    mov     rax, qword ptr [r14 + PE_OPS_GET_MOVING]
    mov     rdi, r12
    mov     esi, \x
    mov     edx, \y
    mov     ecx, \z
    lea     r8, [\out]
    call    rax
.endm

.macro PE_REMOVE_MOVING x, y, z
    mov     rax, qword ptr [r14 + PE_OPS_REMOVE_MOVING]
    mov     rdi, r12
    mov     esi, \x
    mov     edx, \y
    mov     ecx, \z
    call    rax
.endm

.macro PE_REMOVE_BLOCK x, y, z, fl
    mov     rax, qword ptr [r14 + PE_OPS_REMOVE_BLOCK]
    mov     rdi, r12
    mov     esi, \x
    mov     edx, \y
    mov     ecx, \z
    mov     r8d, \fl
    call    rax
.endm

.macro PE_NEIGHBOR_CHANGED x, y, z, s, d
    mov     rax, qword ptr [r14 + PE_OPS_NEIGHBOR_CHANGED]
    mov     rdi, r12
    mov     esi, \x
    mov     edx, \y
    mov     ecx, \z
    mov     r8d, \s
    mov     r9d, \d
    call    rax
.endm

.macro PE_SOUND x, y, z, id
    mov     rax, qword ptr [r14 + PE_OPS_SOUND]
    mov     rdi, r12
    mov     esi, \x
    mov     edx, \y
    mov     ecx, \z
    mov     r8d, \id
    call    rax
.endm

.global piston_exec_input_size
.type piston_exec_input_size, @function
piston_exec_input_size:
    mov     eax, PE_SIZE
    ret

.global piston_exec_ops_size
.type piston_exec_ops_size, @function
piston_exec_ops_size:
    mov     eax, PE_OPS_SIZE
    ret

# ---------------- synthetic state helpers ----------------

.global pe_make_base
.type pe_make_base, @function
pe_make_base:
    # edi=dir, esi=sticky, edx=ext
    mov     eax, edi
    shl     eax, 2
    add     eax, 20
    mov     ecx, esi
    and     ecx, 1
    shl     ecx, 1
    add     eax, ecx
    mov     ecx, edx
    and     ecx, 1
    add     eax, ecx
    ret

.global pe_make_head
.type pe_make_head, @function
pe_make_head:
    # edi=dir, esi=sticky, edx=short
    mov     eax, edi
    shl     eax, 2
    add     eax, 44
    mov     ecx, esi
    and     ecx, 1
    shl     ecx, 1
    add     eax, ecx
    mov     ecx, edx
    and     ecx, 1
    add     eax, ecx
    ret

.global pe_make_moving
.type pe_make_moving, @function
pe_make_moving:
    # edi=dir, esi=sticky
    mov     eax, edi
    shl     eax, 1
    add     eax, 68
    mov     ecx, esi
    and     ecx, 1
    add     eax, ecx
    ret

.global pe_is_piston_base
.type pe_is_piston_base, @function
pe_is_piston_base:
    # synthetic base range 20..43, plus legacy solver test states 11/12
    xor     eax, eax
    cmp     edi, 11
    je      .Lpbase_yes
    cmp     edi, 12
    je      .Lpbase_yes
    cmp     edi, 20
    jb      .Lpbase_no
    cmp     edi, 43
    ja      .Lpbase_no
.Lpbase_yes:
    mov     eax, 1
.Lpbase_no:
    ret

.global pe_is_piston_head
.type pe_is_piston_head, @function
pe_is_piston_head:
    xor     eax, eax
    cmp     edi, 44
    jb      .Lphead_no
    cmp     edi, 67
    ja      .Lphead_no
    mov     eax, 1
.Lphead_no:
    ret

.global pe_is_moving_piston
.type pe_is_moving_piston, @function
pe_is_moving_piston:
    xor     eax, eax
    cmp     edi, 68
    jb      .Lpmov_no
    cmp     edi, 79
    ja      .Lpmov_no
    mov     eax, 1
.Lpmov_no:
    ret

.global pe_base_dir
.type pe_base_dir, @function
pe_base_dir:
    mov     eax, -1
    cmp     edi, 20
    jb      .Lpbdir_ret
    cmp     edi, 43
    ja      .Lpbdir_ret
    sub     edi, 20
    mov     eax, edi
    shr     eax, 2
.Lpbdir_ret:
    ret

.global pe_base_sticky
.type pe_base_sticky, @function
pe_base_sticky:
    xor     eax, eax
    cmp     edi, 20
    jb      .Lpbst_ret
    cmp     edi, 43
    ja      .Lpbst_ret
    sub     edi, 20
    shr     edi, 1
    mov     eax, edi
    and     eax, 1
.Lpbst_ret:
    ret

.global pe_base_ext
.type pe_base_ext, @function
pe_base_ext:
    xor     eax, eax
    cmp     edi, 20
    jb      .Lpbex_ret
    cmp     edi, 43
    ja      .Lpbex_ret
    sub     edi, 20
    mov     eax, edi
    and     eax, 1
.Lpbex_ret:
    ret

.global pe_base_extended
.type pe_base_extended, @function
pe_base_extended:
    # edi=base state -> eax state with EXTENDED bit set (state|1)
    mov     eax, edi
    or      eax, 1
    ret

# pe_spec_fill(rdi=64B spec, esi=state) - no calls, writes all fields.
.type pe_spec_fill, @function
pe_spec_fill:
    mov     dword ptr [rdi + 0], esi
    mov     dword ptr [rdi + 4], 0x07
    mov     dword ptr [rdi + 8], 0x3FC00000       # 1.5f
    mov     dword ptr [rdi + 12], 0x40C00000      # 6.0f
    mov     dword ptr [rdi + 16], 0
    mov     dword ptr [rdi + 20], 15
    mov     dword ptr [rdi + 24], 0
    mov     dword ptr [rdi + 28], 1
    mov     dword ptr [rdi + 32], 0x7F7F7F
    mov     dword ptr [rdi + 36], 1
    mov     qword ptr [rdi + 40], 0
    mov     qword ptr [rdi + 48], 0
    mov     qword ptr [rdi + 56], 0
    test    esi, esi
    jnz     .Lpsf_not_air
    mov     dword ptr [rdi + 4], 0x10
    mov     dword ptr [rdi + 8], 0
    mov     dword ptr [rdi + 12], 0
    mov     dword ptr [rdi + 20], 0
    mov     dword ptr [rdi + 28], 0
    mov     dword ptr [rdi + 32], 0
    mov     dword ptr [rdi + 36], 0
    ret
.Lpsf_not_air:
    cmp     esi, 1
    je      .Lpsf_ret
    cmp     esi, 2
    jne     .Lpsf_not_slime
    mov     dword ptr [rdi + 4], 0x105
    mov     dword ptr [rdi + 8], 0
    mov     dword ptr [rdi + 12], 0
    mov     dword ptr [rdi + 32], 0x7FB238
    ret
.Lpsf_not_slime:
    cmp     esi, 3
    jne     .Lpsf_not_honey
    mov     dword ptr [rdi + 4], 0x205
    mov     dword ptr [rdi + 8], 0
    mov     dword ptr [rdi + 12], 0
    mov     dword ptr [rdi + 32], 0xFA7F14
    ret
.Lpsf_not_honey:
    cmp     esi, 4
    jne     .Lpsf_not_glass
    mov     dword ptr [rdi + 4], 0x05
    mov     dword ptr [rdi + 8], 0x3E99999A     # 0.3f
    mov     dword ptr [rdi + 12], 0x3E99999A
    mov     dword ptr [rdi + 20], 0
    mov     dword ptr [rdi + 32], 0xFFFFFF
    ret
.Lpsf_not_glass:
    cmp     esi, 5
    jne     .Lpsf_not_poppy
    mov     dword ptr [rdi + 4], 0
    mov     dword ptr [rdi + 8], 0
    mov     dword ptr [rdi + 12], 0
    mov     dword ptr [rdi + 24], 2
    mov     dword ptr [rdi + 32], 0xFFFF00
    mov     dword ptr [rdi + 36], 4
    ret
.Lpsf_not_poppy:
    cmp     esi, 6
    jne     .Lpsf_not_obsidian
    mov     dword ptr [rdi + 8], 0x42480000     # 50.0f
    mov     dword ptr [rdi + 12], 0x44960000    # 1200.0f
    mov     dword ptr [rdi + 24], 3
    mov     dword ptr [rdi + 32], 0x1F1F3F
    ret
.Lpsf_not_obsidian:
    cmp     esi, 7
    jne     .Lpsf_not_chest
    mov     dword ptr [rdi + 4], 0x87
    mov     dword ptr [rdi + 8], 0x40200000     # 2.5f
    mov     dword ptr [rdi + 12], 0x40200000
    mov     dword ptr [rdi + 20], 0
    mov     dword ptr [rdi + 32], 0xA77A33
    mov     dword ptr [rdi + 36], 3
    ret
.Lpsf_not_chest:
    cmp     esi, 8
    jne     .Lpsf_not_pushonly
    mov     dword ptr [rdi + 24], 1
    mov     dword ptr [rdi + 32], 0x808080
    ret
.Lpsf_not_pushonly:
    cmp     esi, 9
    jne     .Lpsf_not_unbreak
    mov     dword ptr [rdi + 8], 0xBF800000     # -1.0f
    mov     dword ptr [rdi + 12], 0x4A5B8E00    # 3600000.0f
    mov     dword ptr [rdi + 32], 0
    ret
.Lpsf_not_unbreak:
    cmp     esi, 10
    jne     .Lpsf_not_sand
    mov     dword ptr [rdi + 4], 0x27
    mov     dword ptr [rdi + 8], 0x3F000000     # 0.5f
    mov     dword ptr [rdi + 12], 0x3F000000
    mov     dword ptr [rdi + 32], 0xDBD3A0
    mov     dword ptr [rdi + 36], 3
    ret
.Lpsf_not_sand:
    cmp     esi, 11
    jne     .Lpsf_not_legacy11
    mov     dword ptr [rdi + 4], 0x407
    ret
.Lpsf_not_legacy11:
    cmp     esi, 12
    jne     .Lpsf_not_legacy12
    mov     dword ptr [rdi + 4], 0xC07
    ret
.Lpsf_not_legacy12:
    cmp     esi, 20
    jb      .Lpsf_ret
    cmp     esi, 43
    jbe     .Lpsf_base
    cmp     esi, 44
    jb      .Lpsf_ret
    cmp     esi, 67
    jbe     .Lpsf_head
    cmp     esi, 68
    jb      .Lpsf_ret
    cmp     esi, 79
    ja      .Lpsf_ret
    # moving_piston: strength(-1), pushReaction IMMOVEABLE
    mov     dword ptr [rdi + 8], 0xBF800000
    mov     dword ptr [rdi + 12], 0x4A5B8E00
    mov     dword ptr [rdi + 24], 3
    ret
.Lpsf_base:
    # piston base: flags 0x407, EXTENDED adds 0x800, PushReaction entry IMMOVEABLE
    mov     dword ptr [rdi + 4], 0x407
    mov     eax, esi
    sub     eax, 20
    test    eax, 1
    jz      .Lpsf_ret
    mov     dword ptr [rdi + 4], 0xC07
    ret
.Lpsf_head:
    mov     dword ptr [rdi + 20], 0
    mov     dword ptr [rdi + 24], 3
    ret
.Lpsf_ret:
    ret

.global pe_table_create
.type pe_table_create, @function
pe_table_create:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 64
    call    bb_table_create
    test    rax, rax
    jz      .Lptc_fail
    mov     rbx, rax
    xor     r12d, r12d
.Lptc_loop:
    cmp     r12d, 80
    jae     .Lptc_done
    # skip 13..19 (undefined)
    cmp     r12d, 13
    jb      .Lptc_fill
    cmp     r12d, 19
    jbe     .Lptc_next
.Lptc_fill:
    mov     rdi, rsp
    xor     esi, esi
    mov     edx, 64
    call    rt_memset
    mov     rdi, rsp
    mov     esi, r12d
    call    pe_spec_fill
    mov     rdi, rbx
    mov     rsi, rsp
    call    bb_define
    test    eax, eax
    jz      .Lptc_fail
.Lptc_next:
    inc     r12d
    jmp     .Lptc_loop
.Lptc_done:
    mov     rax, rbx
    add     rsp, 64
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lptc_fail:
    xor     eax, eax
    add     rsp, 64
    pop     r13
    pop     r12
    pop     rbx
    ret

# pe_map_remove(rdi=map16, rsi=count*, edx=x, ecx=y, r8d=z) -> eax 1/0
.type pe_map_remove, @function
pe_map_remove:
    mov     r9d, dword ptr [rsi]
    xor     eax, eax
.Lpmr_scan:
    cmp     eax, r9d
    jge     .Lpmr_no
    mov     r10d, eax
    shl     r10d, 4
    add     r10, rdi
    cmp     dword ptr [r10 + 0], edx
    jne     .Lpmr_next
    cmp     dword ptr [r10 + 4], ecx
    jne     .Lpmr_next
    cmp     dword ptr [r10 + 8], r8d
    jne     .Lpmr_next
    # found at index eax: shift entries eax..count-2 left
    mov     r11d, eax
.Lpmr_shift:
    lea     r10d, [r11d + 1]
    cmp     r10d, r9d
    jge     .Lpmr_shift_done
    mov     r10d, r11d
    shl     r10d, 4
    add     r10, rdi
    mov     rcx, qword ptr [r10 + 16]
    mov     qword ptr [r10 + 0], rcx
    mov     rcx, qword ptr [r10 + 24]
    mov     qword ptr [r10 + 8], rcx
    inc     r11d
    jmp     .Lpmr_shift
.Lpmr_shift_done:
    dec     r9d
    mov     dword ptr [rsi], r9d
    mov     eax, 1
    ret
.Lpmr_next:
    inc     eax
    jmp     .Lpmr_scan
.Lpmr_no:
    xor     eax, eax
    ret

# pe_pos_step(edi=dir) -> edx=dx, eax=dy, ecx=dz   (uses rdx,rax,rcx)
.type pe_pos_step, @function
pe_pos_step:
    movsxd  rax, edi
    lea     r10, [rip + pe_dir_dx]
    mov     edx, dword ptr [r10 + rax*4]
    lea     r10, [rip + pe_dir_dy]
    mov     ecx, dword ptr [r10 + rax*4]
    lea     r10, [rip + pe_dir_dz]
    mov     r11d, dword ptr [r10 + rax*4]
    mov     eax, ecx
    mov     ecx, r11d
    ret

# ---------------------------------------------------------------------------
# piston_exec_final_tick(input*, x, y, z) -> eax 1/0
# Mirrors PistonMovingBlockEntity.finalTick() server-side block replacement:
#   remove BE; if block is MOVING_PISTON -> newState=source?AIR:movedState;
#   setBlockAndUpdate(state,3) then neighborChanged(pos,newState,pushDirection).
# ---------------------------------------------------------------------------
.global piston_exec_final_tick
.type piston_exec_final_tick, @function
piston_exec_final_tick:
    push    rbp
    mov     rbp, rsp
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 56
    mov     r15, rdi
    mov     dword ptr [rsp + 32], esi
    mov     dword ptr [rsp + 36], edx
    mov     dword ptr [rsp + 40], ecx
    xor     eax, eax
    test    r15, r15
    jz      .Lpft_ret
    mov     rax, qword ptr [r15 + PE_OPS]
    test    rax, rax
    jz      .Lpft_ret
    mov     r12, qword ptr [r15 + PE_WORLD]
    test    r12, r12
    jz      .Lpft_ret
    mov     r14, rax
    # get_moving_be(world,x,y,z,rec)
    PE_GET_MOVING [rsp + 32], [rsp + 36], [rsp + 40], rsp
    test    eax, eax
    jz      .Lpft_ret0
    # save BE fields
    mov     ebx, dword ptr [rsp + 0]       # movedState
    mov     r13d, dword ptr [rsp + 4]      # direction
    mov     r15d, dword ptr [rsp + 8]      # extending
    mov     ebp, dword ptr [rsp + 12]      # source
    # remove_moving_be
    PE_REMOVE_MOVING [rsp + 32], [rsp + 36], [rsp + 40]
    # current state
    PE_GET_STATE [rsp + 32], [rsp + 36], [rsp + 40]
    mov     dword ptr [rsp + 44], eax
    test    eax, eax
    js      .Lpft_ret0
    mov     edi, eax
    call    pe_is_moving_piston
    test    eax, eax
    jz      .Lpft_ret1_keep
    # newState = source ? 0 : movedState
    xor     eax, eax
    test    ebp, ebp
    jnz     .Lpft_have_new
    mov     eax, ebx
.Lpft_have_new:
    mov     dword ptr [rsp + 44], eax
    PE_SET_STATE [rsp + 32], [rsp + 36], [rsp + 40], [rsp + 44], 3
    # pushDirection = extending ? dir : dir^1
    mov     eax, r13d
    test    r15d, r15d
    jnz     .Lpft_have_dir
    xor     eax, 1
.Lpft_have_dir:
    mov     r9d, eax
    mov     rax, qword ptr [r14 + PE_OPS_NEIGHBOR_CHANGED]
    mov     rdi, r12
    mov     esi, dword ptr [rsp + 32]
    mov     edx, dword ptr [rsp + 36]
    mov     ecx, dword ptr [rsp + 40]
    mov     r8d, dword ptr [rsp + 44]
    call    rax
    mov     eax, 1
    jmp     .Lpft_ret
.Lpft_ret1_keep:
    mov     eax, 1
    jmp     .Lpft_ret
.Lpft_ret0:
    xor     eax, eax
.Lpft_ret:
    add     rsp, 56
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    pop     rbp
    ret

# ---------------------------------------------------------------------------
# piston_exec_move_blocks(input*) -> eax 1/0
# ---------------------------------------------------------------------------
.set EM_INPUT, 0
.set EM_CTX, 8
.set EM_PSIN, 616
.set EM_SHAPES, 672
.set EM_DEL, 720
.set EM_UPD, 912
.set EM_DELN, 1088
.set EM_PUSHN, 1092
.set EM_DESTN, 1096
.set EM_I, 1100
.set EM_UPDIDX, 1104
.set EM_ARMX, 1108
.set EM_ARMY, 1112
.set EM_ARMZ, 1116
.set EM_PUSHX, 1120
.set EM_PUSHY, 1124
.set EM_PUSHZ, 1128
.set EM_PUSHDIR, 1132
.set EM_STATE, 1136
.set EM_DESTX, 1140
.set EM_DESTY, 1144
.set EM_DESTZ, 1148
.set EM_HEADSTATE, 1152
.set EM_MOVINGSTATE, 1156
.set EM_TMP, 1160
.set EM_REQ, 1176
.set EM_FRAME, 1224

.global piston_exec_move_blocks
.type piston_exec_move_blocks, @function
piston_exec_move_blocks:
    push    rbp
    mov     rbp, rsp
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, EM_FRAME
    xor     eax, eax
    test    rdi, rdi
    jz      .Lem_ret
    mov     r15, rdi
    mov     rax, qword ptr [r15 + PE_OPS]
    test    rax, rax
    jz      .Lem_ret0
    mov     r12, qword ptr [r15 + PE_WORLD]
    test    r12, r12
    jz      .Lem_ret0
    mov     r13, qword ptr [r15 + PE_BB]
    test    r13, r13
    jz      .Lem_ret0
    mov     r14, rax
    # direction valid?
    mov     eax, dword ptr [r15 + PE_DIR]
    cmp     eax, 5
    ja      .Lem_ret0
    # arm = piston + dir
    mov     edi, eax
    call    pe_pos_step
    add     edx, dword ptr [r15 + PE_PX]
    mov     dword ptr [rsp + EM_ARMX], edx
    add     eax, dword ptr [r15 + PE_PY]
    mov     dword ptr [rsp + EM_ARMY], eax
    add     ecx, dword ptr [r15 + PE_PZ]
    mov     dword ptr [rsp + EM_ARMZ], ecx
    # if !extending && arm is PISTON_HEAD -> set AIR flags 276
    cmp     dword ptr [r15 + PE_EXT], 0
    jne     .Lem_no_head_clear
    PE_GET_STATE [rsp + EM_ARMX], [rsp + EM_ARMY], [rsp + EM_ARMZ]
    mov     edi, eax
    call    pe_is_piston_head
    test    eax, eax
    jz      .Lem_no_head_clear
    PE_SET_STATE [rsp + EM_ARMX], [rsp + EM_ARMY], [rsp + EM_ARMZ], 0, 276
.Lem_no_head_clear:
    # PistonInput for resolver
    lea     rdi, [rsp + EM_PSIN]
    xor     esi, esi
    mov     edx, 56
    call    rt_memset
    mov     qword ptr [rsp + EM_PSIN + 0], r12
    mov     qword ptr [rsp + EM_PSIN + 8], r13
    mov     eax, dword ptr [r15 + PE_PX]
    mov     dword ptr [rsp + EM_PSIN + 16], eax
    mov     eax, dword ptr [r15 + PE_PY]
    mov     dword ptr [rsp + EM_PSIN + 20], eax
    mov     eax, dword ptr [r15 + PE_PZ]
    mov     dword ptr [rsp + EM_PSIN + 24], eax
    mov     eax, dword ptr [r15 + PE_DIR]
    mov     dword ptr [rsp + EM_PSIN + 28], eax
    mov     eax, dword ptr [r15 + PE_EXT]
    mov     dword ptr [rsp + EM_PSIN + 32], eax
    mov     eax, dword ptr [r15 + PE_MINY]
    mov     dword ptr [rsp + EM_PSIN + 36], eax
    mov     eax, dword ptr [r15 + PE_MAXY]
    mov     dword ptr [rsp + EM_PSIN + 40], eax
    mov     rax, qword ptr [r15 + PE_BORDER]
    mov     qword ptr [rsp + EM_PSIN + 48], rax
    lea     rdi, [rsp + EM_CTX]
    lea     rsi, [rsp + EM_PSIN]
    call    piston_ctx_init
    test    eax, eax
    jz      .Lem_ret0
    lea     rdi, [rsp + EM_CTX]
    call    piston_ctx_resolve
    test    eax, eax
    jz      .Lem_ret0
    mov     eax, dword ptr [rsp + EM_CTX + 52]
    mov     dword ptr [rsp + EM_PUSHN], eax
    mov     ecx, dword ptr [rsp + EM_CTX + 56]
    mov     dword ptr [rsp + EM_DESTN], ecx
    # save toPush shapes + initial deleteAfterMove entries
    xor     ebx, ebx
.Lem_fill_loop:
    cmp     ebx, dword ptr [rsp + EM_PUSHN]
    jge     .Lem_fill_done
    lea     rdi, [rsp + EM_CTX]
    mov     esi, ebx
    call    piston_ctx_push_at
    test    rax, rax
    jz      .Lem_ret0
    mov     ecx, dword ptr [rax + 0]
    mov     dword ptr [rsp + EM_PUSHX], ecx
    mov     ecx, dword ptr [rax + 4]
    mov     dword ptr [rsp + EM_PUSHY], ecx
    mov     ecx, dword ptr [rax + 8]
    mov     dword ptr [rsp + EM_PUSHZ], ecx
    PE_GET_STATE [rsp + EM_PUSHX], [rsp + EM_PUSHY], [rsp + EM_PUSHZ]
    mov     ecx, ebx
    mov     dword ptr [rsp + EM_SHAPES + rcx*4], eax
    mov     edx, ebx
    shl     edx, 4
    lea     rdi, [rsp + EM_DEL + rdx]
    mov     ecx, dword ptr [rsp + EM_PUSHX]
    mov     dword ptr [rdi + 0], ecx
    mov     ecx, dword ptr [rsp + EM_PUSHY]
    mov     dword ptr [rdi + 4], ecx
    mov     ecx, dword ptr [rsp + EM_PUSHZ]
    mov     dword ptr [rdi + 8], ecx
    mov     dword ptr [rdi + 12], eax
    inc     ebx
    jmp     .Lem_fill_loop
.Lem_fill_done:
    mov     eax, dword ptr [rsp + EM_PUSHN]
    mov     dword ptr [rsp + EM_DELN], eax
    # pushDirection
    mov     eax, dword ptr [r15 + PE_DIR]
    cmp     dword ptr [r15 + PE_EXT], 0
    jne     .Lem_pushdir_ok
    xor     eax, 1
.Lem_pushdir_ok:
    mov     dword ptr [rsp + EM_PUSHDIR], eax
    mov     dword ptr [rsp + EM_UPDIDX], 0
    # ---- 2) destroy reverse: drop, levelEvent, set AIR flags18, gameEvent, save update ----
    mov     eax, dword ptr [rsp + EM_DESTN]
    dec     eax
    mov     dword ptr [rsp + EM_I], eax
.Lem_destroy_loop:
    cmp     dword ptr [rsp + EM_I], 0
    jl      .Lem_destroy_done
    lea     rdi, [rsp + EM_CTX]
    mov     esi, dword ptr [rsp + EM_I]
    call    piston_ctx_destroy_at
    test    rax, rax
    jz      .Lem_ret0
    mov     ecx, dword ptr [rax + 0]
    mov     dword ptr [rsp + EM_PUSHX], ecx
    mov     ecx, dword ptr [rax + 4]
    mov     dword ptr [rsp + EM_PUSHY], ecx
    mov     ecx, dword ptr [rax + 8]
    mov     dword ptr [rsp + EM_PUSHZ], ecx
    PE_GET_STATE [rsp + EM_PUSHX], [rsp + EM_PUSHY], [rsp + EM_PUSHZ]
    mov     dword ptr [rsp + EM_STATE], eax
    PE_DROP [rsp + EM_PUSHX], [rsp + EM_PUSHY], [rsp + EM_PUSHZ], [rsp + EM_STATE]
    cmp     dword ptr [r15 + PE_CLIENT], 0
    je      .Lem_destroy_no_level_event
    PE_LEVEL_EVENT [rsp + EM_PUSHX], [rsp + EM_PUSHY], [rsp + EM_PUSHZ], 2001, [rsp + EM_STATE]
.Lem_destroy_no_level_event:
    PE_SET_STATE [rsp + EM_PUSHX], [rsp + EM_PUSHY], [rsp + EM_PUSHZ], 0, 18
    PE_GAME_EVENT [rsp + EM_PUSHX], [rsp + EM_PUSHY], [rsp + EM_PUSHZ], PE_GAME_BLOCK_DESTROY
    mov     ecx, dword ptr [rsp + EM_UPDIDX]
    lea     rdx, [rsp + EM_UPD]
    mov     eax, dword ptr [rsp + EM_STATE]
    mov     dword ptr [rdx + rcx*4], eax
    inc     ecx
    mov     dword ptr [rsp + EM_UPDIDX], ecx
    dec     dword ptr [rsp + EM_I]
    jmp     .Lem_destroy_loop
.Lem_destroy_done:
    # ---- 3) push reverse: set MOVING_PISTON flags324 + BE + save update ----
    mov     eax, dword ptr [rsp + EM_PUSHN]
    dec     eax
    mov     dword ptr [rsp + EM_I], eax
.Lem_push_loop:
    cmp     dword ptr [rsp + EM_I], 0
    jl      .Lem_push_done
    lea     rdi, [rsp + EM_CTX]
    mov     esi, dword ptr [rsp + EM_I]
    call    piston_ctx_push_at
    test    rax, rax
    jz      .Lem_ret0
    mov     ecx, dword ptr [rax + 0]
    mov     dword ptr [rsp + EM_PUSHX], ecx
    mov     ecx, dword ptr [rax + 4]
    mov     dword ptr [rsp + EM_PUSHY], ecx
    mov     ecx, dword ptr [rax + 8]
    mov     dword ptr [rsp + EM_PUSHZ], ecx
    PE_GET_STATE [rsp + EM_PUSHX], [rsp + EM_PUSHY], [rsp + EM_PUSHZ]
    mov     dword ptr [rsp + EM_STATE], eax
    # dest = pos + pushDir
    mov     edi, dword ptr [rsp + EM_PUSHDIR]
    call    pe_pos_step
    add     edx, dword ptr [rsp + EM_PUSHX]
    mov     dword ptr [rsp + EM_DESTX], edx
    add     eax, dword ptr [rsp + EM_PUSHY]
    mov     dword ptr [rsp + EM_DESTY], eax
    add     ecx, dword ptr [rsp + EM_PUSHZ]
    mov     dword ptr [rsp + EM_DESTZ], ecx
    # deleteAfterMove.remove(dest)
    lea     rdi, [rsp + EM_DEL]
    lea     rsi, [rsp + EM_DELN]
    mov     edx, dword ptr [rsp + EM_DESTX]
    mov     ecx, dword ptr [rsp + EM_DESTY]
    mov     r8d, dword ptr [rsp + EM_DESTZ]
    call    pe_map_remove
    # actualState = moving_piston facing=direction, type=DEFAULT
    mov     edi, dword ptr [r15 + PE_DIR]
    xor     esi, esi
    call    pe_make_moving
    mov     dword ptr [rsp + EM_MOVINGSTATE], eax
    PE_SET_STATE [rsp + EM_DESTX], [rsp + EM_DESTY], [rsp + EM_DESTZ], [rsp + EM_MOVINGSTATE], 324
    # req
    mov     ecx, dword ptr [rsp + EM_I]
    lea     rdx, [rsp + EM_SHAPES]
    mov     eax, dword ptr [rdx + rcx*4]
    mov     dword ptr [rsp + EM_REQ + 0], eax
    mov     eax, dword ptr [r15 + PE_DIR]
    mov     dword ptr [rsp + EM_REQ + 4], eax
    mov     eax, dword ptr [r15 + PE_EXT]
    mov     dword ptr [rsp + EM_REQ + 8], eax
    mov     dword ptr [rsp + EM_REQ + 12], 0
    mov     eax, dword ptr [rsp + EM_MOVINGSTATE]
    mov     dword ptr [rsp + EM_REQ + 16], eax
    mov     dword ptr [rsp + EM_REQ + 20], 0
    mov     qword ptr [rsp + EM_REQ + 24], 0
    PE_ADD_MOVING [rsp + EM_DESTX], [rsp + EM_DESTY], [rsp + EM_DESTZ], rsp + EM_REQ
    mov     ecx, dword ptr [rsp + EM_UPDIDX]
    lea     rdx, [rsp + EM_UPD]
    mov     eax, dword ptr [rsp + EM_STATE]
    mov     dword ptr [rdx + rcx*4], eax
    inc     ecx
    mov     dword ptr [rsp + EM_UPDIDX], ecx
    dec     dword ptr [rsp + EM_I]
    jmp     .Lem_push_loop
.Lem_push_done:
    # ---- 4/5) extending: source arm B36 + source BE ----
    cmp     dword ptr [r15 + PE_EXT], 0
    je      .Lem_no_extend_source
    mov     edi, dword ptr [r15 + PE_DIR]
    mov     esi, dword ptr [r15 + PE_STICKY]
    xor     edx, edx
    call    pe_make_head
    mov     dword ptr [rsp + EM_HEADSTATE], eax
    mov     edi, dword ptr [r15 + PE_DIR]
    mov     esi, dword ptr [r15 + PE_STICKY]
    call    pe_make_moving
    mov     dword ptr [rsp + EM_MOVINGSTATE], eax
    lea     rdi, [rsp + EM_DEL]
    lea     rsi, [rsp + EM_DELN]
    mov     edx, dword ptr [rsp + EM_ARMX]
    mov     ecx, dword ptr [rsp + EM_ARMY]
    mov     r8d, dword ptr [rsp + EM_ARMZ]
    call    pe_map_remove
    PE_SET_STATE [rsp + EM_ARMX], [rsp + EM_ARMY], [rsp + EM_ARMZ], [rsp + EM_MOVINGSTATE], 324
    mov     eax, dword ptr [rsp + EM_HEADSTATE]
    mov     dword ptr [rsp + EM_REQ + 0], eax
    mov     eax, dword ptr [r15 + PE_DIR]
    mov     dword ptr [rsp + EM_REQ + 4], eax
    mov     dword ptr [rsp + EM_REQ + 8], 1
    mov     dword ptr [rsp + EM_REQ + 12], 1
    mov     eax, dword ptr [rsp + EM_MOVINGSTATE]
    mov     dword ptr [rsp + EM_REQ + 16], eax
    mov     dword ptr [rsp + EM_REQ + 20], 0
    mov     qword ptr [rsp + EM_REQ + 24], 0
    PE_ADD_MOVING [rsp + EM_ARMX], [rsp + EM_ARMY], [rsp + EM_ARMZ], rsp + EM_REQ
.Lem_no_extend_source:
    # ---- deleteAfterMove remaining: set AIR flags82 ----
    xor     ebx, ebx
.Lem_del_set_loop:
    cmp     ebx, dword ptr [rsp + EM_DELN]
    jge     .Lem_del_set_done
    mov     eax, ebx
    shl     eax, 4
    lea     rcx, [rsp + EM_DEL + rax]
    mov     edx, dword ptr [rcx + 0]
    mov     dword ptr [rsp + EM_PUSHX], edx
    mov     edx, dword ptr [rcx + 4]
    mov     dword ptr [rsp + EM_PUSHY], edx
    mov     edx, dword ptr [rcx + 8]
    mov     dword ptr [rsp + EM_PUSHZ], edx
    PE_SET_STATE [rsp + EM_PUSHX], [rsp + EM_PUSHY], [rsp + EM_PUSHZ], 0, 82
    inc     ebx
    jmp     .Lem_del_set_loop
.Lem_del_set_done:
    # deleteAfterMove remaining: old indirect, air neighbor shapes, air indirect
    xor     ebx, ebx
.Lem_del_upd_loop:
    cmp     ebx, dword ptr [rsp + EM_DELN]
    jge     .Lem_del_upd_done
    mov     eax, ebx
    shl     eax, 4
    lea     rcx, [rsp + EM_DEL + rax]
    mov     edx, dword ptr [rcx + 0]
    mov     dword ptr [rsp + EM_PUSHX], edx
    mov     edx, dword ptr [rcx + 4]
    mov     dword ptr [rsp + EM_PUSHY], edx
    mov     edx, dword ptr [rcx + 8]
    mov     dword ptr [rsp + EM_PUSHZ], edx
    mov     eax, dword ptr [rcx + 12]
    mov     dword ptr [rsp + EM_STATE], eax
    PE_UPDATE_INDIRECT [rsp + EM_PUSHX], [rsp + EM_PUSHY], [rsp + EM_PUSHZ], [rsp + EM_STATE], 2
    PE_UPDATE_NEIGHBOR_SHAPES [rsp + EM_PUSHX], [rsp + EM_PUSHY], [rsp + EM_PUSHZ], 0, 2
    PE_UPDATE_INDIRECT [rsp + EM_PUSHX], [rsp + EM_PUSHY], [rsp + EM_PUSHZ], 0, 2
    inc     ebx
    jmp     .Lem_del_upd_loop
.Lem_del_upd_done:
    # ---- 6a) destroy update pass ----
    mov     dword ptr [rsp + EM_UPDIDX], 0
    mov     eax, dword ptr [rsp + EM_DESTN]
    dec     eax
    mov     dword ptr [rsp + EM_I], eax
.Lem_destroy_upd_loop:
    cmp     dword ptr [rsp + EM_I], 0
    jl      .Lem_destroy_upd_done
    mov     ecx, dword ptr [rsp + EM_UPDIDX]
    lea     rdx, [rsp + EM_UPD]
    mov     eax, dword ptr [rdx + rcx*4]
    mov     dword ptr [rsp + EM_STATE], eax
    inc     ecx
    mov     dword ptr [rsp + EM_UPDIDX], ecx
    lea     rdi, [rsp + EM_CTX]
    mov     esi, dword ptr [rsp + EM_I]
    call    piston_ctx_destroy_at
    test    rax, rax
    jz      .Lem_ret0
    mov     ecx, dword ptr [rax + 0]
    mov     dword ptr [rsp + EM_PUSHX], ecx
    mov     ecx, dword ptr [rax + 4]
    mov     dword ptr [rsp + EM_PUSHY], ecx
    mov     ecx, dword ptr [rax + 8]
    mov     dword ptr [rsp + EM_PUSHZ], ecx
    cmp     dword ptr [r15 + PE_CLIENT], 0
    jne     .Lem_destroy_no_affect
    PE_AFFECT_REMOVAL [rsp + EM_PUSHX], [rsp + EM_PUSHY], [rsp + EM_PUSHZ], [rsp + EM_STATE]
.Lem_destroy_no_affect:
    PE_UPDATE_INDIRECT [rsp + EM_PUSHX], [rsp + EM_PUSHY], [rsp + EM_PUSHZ], [rsp + EM_STATE], 2
    PE_UPDATE_NEIGHBORS [rsp + EM_PUSHX], [rsp + EM_PUSHY], [rsp + EM_PUSHZ], [rsp + EM_STATE], [rsp + EM_PUSHDIR]
    dec     dword ptr [rsp + EM_I]
    jmp     .Lem_destroy_upd_loop
.Lem_destroy_upd_done:
    # ---- 6b) push update pass ----
    mov     eax, dword ptr [rsp + EM_PUSHN]
    dec     eax
    mov     dword ptr [rsp + EM_I], eax
.Lem_push_upd_loop:
    cmp     dword ptr [rsp + EM_I], 0
    jl      .Lem_push_upd_done
    mov     ecx, dword ptr [rsp + EM_UPDIDX]
    lea     rdx, [rsp + EM_UPD]
    mov     eax, dword ptr [rdx + rcx*4]
    mov     dword ptr [rsp + EM_STATE], eax
    inc     ecx
    mov     dword ptr [rsp + EM_UPDIDX], ecx
    lea     rdi, [rsp + EM_CTX]
    mov     esi, dword ptr [rsp + EM_I]
    call    piston_ctx_push_at
    test    rax, rax
    jz      .Lem_ret0
    mov     ecx, dword ptr [rax + 0]
    mov     dword ptr [rsp + EM_PUSHX], ecx
    mov     ecx, dword ptr [rax + 4]
    mov     dword ptr [rsp + EM_PUSHY], ecx
    mov     ecx, dword ptr [rax + 8]
    mov     dword ptr [rsp + EM_PUSHZ], ecx
    PE_UPDATE_NEIGHBORS [rsp + EM_PUSHX], [rsp + EM_PUSHY], [rsp + EM_PUSHZ], [rsp + EM_STATE], [rsp + EM_PUSHDIR]
    dec     dword ptr [rsp + EM_I]
    jmp     .Lem_push_upd_loop
.Lem_push_upd_done:
    # ---- 6c) extending arm update with PISTON_HEAD ----
    cmp     dword ptr [r15 + PE_EXT], 0
    je      .Lem_ret1
    PE_UPDATE_NEIGHBORS [rsp + EM_ARMX], [rsp + EM_ARMY], [rsp + EM_ARMZ], [rsp + EM_HEADSTATE], [rsp + EM_PUSHDIR]
.Lem_ret1:
    mov     eax, 1
    jmp     .Lem_ret
.Lem_ret0:
    xor     eax, eax
.Lem_ret:
    add     rsp, EM_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    pop     rbp
    ret

# ---------------------------------------------------------------------------
# piston_exec_trigger_event(input*) -> eax 1/0
# ---------------------------------------------------------------------------
.set TE_IN, 0
.set TE_CTX, 88
.set TE_PSIN, 696
.set TE_REC, 752
.set TE_ARMX, 768
.set TE_ARMY, 772
.set TE_ARMZ, 776
.set TE_TWOX, 780
.set TE_TWOY, 784
.set TE_TWOZ, 788
.set TE_PSTATE, 792
.set TE_DIR, 796
.set TE_STICKY, 800
.set TE_B0, 804
.set TE_B1, 808
.set TE_STATE, 812
.set TE_BASE, 816
.set TE_EXTSTATE, 820
.set TE_MOVING, 824
.set TE_REQ, 840
.set TE_FRAME, 888

.global piston_exec_trigger_event
.type piston_exec_trigger_event, @function
piston_exec_trigger_event:
    push    rbp
    mov     rbp, rsp
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, TE_FRAME
    xor     eax, eax
    test    rdi, rdi
    jz      .Lte_ret
    mov     r15, rdi
    mov     rax, qword ptr [r15 + PE_OPS]
    test    rax, rax
    jz      .Lte_ret0
    mov     r12, qword ptr [r15 + PE_WORLD]
    test    r12, r12
    jz      .Lte_ret0
    mov     r13, qword ptr [r15 + PE_BB]
    test    r13, r13
    jz      .Lte_ret0
    mov     r14, rax
    # state must be a synthetic piston base 20..43
    mov     eax, dword ptr [r15 + PE_PSTATE]
    cmp     eax, 20
    jb      .Lte_ret0
    cmp     eax, 43
    ja      .Lte_ret0
    mov     dword ptr [rsp + TE_PSTATE], eax
    mov     edi, eax
    call    pe_base_dir
    cmp     eax, 5
    ja      .Lte_ret0
    mov     dword ptr [rsp + TE_DIR], eax
    mov     edi, dword ptr [rsp + TE_PSTATE]
    call    pe_base_sticky
    mov     dword ptr [rsp + TE_STICKY], eax
    mov     eax, dword ptr [rsp + TE_PSTATE]
    and     eax, 0xFFFFFFFE
    mov     dword ptr [rsp + TE_BASE], eax
    or      eax, 1
    mov     dword ptr [rsp + TE_EXTSTATE], eax
    mov     eax, dword ptr [r15 + PE_B0]
    mov     dword ptr [rsp + TE_B0], eax
    mov     eax, dword ptr [r15 + PE_B1]
    mov     dword ptr [rsp + TE_B1], eax
    # server-side neighbor signal gate
    cmp     dword ptr [r15 + PE_CLIENT], 0
    jne     .Lte_gate_done
    cmp     dword ptr [r15 + PE_SIGNAL], 0
    je      .Lte_signal_false
    mov     eax, dword ptr [rsp + TE_B0]
    cmp     eax, 1
    je      .Lte_cancel_extend
    cmp     eax, 2
    jne     .Lte_gate_done
.Lte_cancel_extend:
    PE_SET_STATE [r15 + PE_PX], [r15 + PE_PY], [r15 + PE_PZ], [rsp + TE_EXTSTATE], 2
    jmp     .Lte_ret0
.Lte_signal_false:
    cmp     dword ptr [rsp + TE_B0], 0
    je      .Lte_ret0
.Lte_gate_done:
    # direction steps: arm and two
    mov     edi, dword ptr [rsp + TE_DIR]
    call    pe_pos_step
    mov     r10d, edx
    add     r10d, dword ptr [r15 + PE_PX]
    mov     dword ptr [rsp + TE_ARMX], r10d
    mov     r11d, eax
    add     r11d, dword ptr [r15 + PE_PY]
    mov     dword ptr [rsp + TE_ARMY], r11d
    mov     ebx, ecx
    add     ebx, dword ptr [r15 + PE_PZ]
    mov     dword ptr [rsp + TE_ARMZ], ebx
    add     edx, r10d
    mov     dword ptr [rsp + TE_TWOX], edx
    add     eax, r11d
    mov     dword ptr [rsp + TE_TWOY], eax
    add     ecx, ebx
    mov     dword ptr [rsp + TE_TWOZ], ecx
    # b0 selection
    mov     eax, dword ptr [rsp + TE_B0]
    test    eax, eax
    jnz     .Lte_retract
    # ---- b0 == 0: extend ----
    lea     rdi, [rsp + TE_IN]
    mov     rsi, r15
    mov     edx, PE_SIZE
    call    rt_memcpy
    mov     dword ptr [rsp + TE_IN + PE_EXT], 1
    lea     rdi, [rsp + TE_IN]
    call    piston_exec_move_blocks
    test    eax, eax
    jz      .Lte_ret0
    PE_SET_STATE [r15 + PE_PX], [r15 + PE_PY], [r15 + PE_PZ], [rsp + TE_EXTSTATE], 67
    PE_SOUND [r15 + PE_PX], [r15 + PE_PY], [r15 + PE_PZ], 0
    PE_GAME_EVENT [r15 + PE_PX], [r15 + PE_PY], [r15 + PE_PZ], PE_GAME_BLOCK_ACTIVATE
    jmp     .Lte_ret1
.Lte_retract:
    cmp     eax, 1
    je      .Lte_do_retract
    cmp     eax, 2
    jne     .Lte_ret0
.Lte_do_retract:
    # if get_moving_be(arm) -> finalTick(arm)
    PE_GET_MOVING [rsp + TE_ARMX], [rsp + TE_ARMY], [rsp + TE_ARMZ], rsp + TE_REC
    test    eax, eax
    jz      .Lte_no_arm_be
    mov     rdi, r15
    mov     esi, dword ptr [rsp + TE_ARMX]
    mov     edx, dword ptr [rsp + TE_ARMY]
    mov     ecx, dword ptr [rsp + TE_ARMZ]
    call    piston_exec_final_tick
.Lte_no_arm_be:
    # movingPistonState = B36 facing dir type=this.isSticky
    mov     edi, dword ptr [rsp + TE_DIR]
    mov     esi, dword ptr [rsp + TE_STICKY]
    call    pe_make_moving
    mov     dword ptr [rsp + TE_MOVING], eax
    PE_SET_STATE [r15 + PE_PX], [r15 + PE_PY], [r15 + PE_PZ], [rsp + TE_MOVING], 276
    # BE at piston pos: movedState = default base facing dir, direction=dir, extending=false, source=true
    mov     eax, dword ptr [rsp + TE_BASE]
    mov     dword ptr [rsp + TE_REQ + 0], eax
    mov     eax, dword ptr [rsp + TE_DIR]
    mov     dword ptr [rsp + TE_REQ + 4], eax
    mov     dword ptr [rsp + TE_REQ + 8], 0
    mov     dword ptr [rsp + TE_REQ + 12], 1
    mov     eax, dword ptr [rsp + TE_MOVING]
    mov     dword ptr [rsp + TE_REQ + 16], eax
    mov     dword ptr [rsp + TE_REQ + 20], 0
    mov     qword ptr [rsp + TE_REQ + 24], 0
    PE_ADD_MOVING [r15 + PE_PX], [r15 + PE_PY], [r15 + PE_PZ], rsp + TE_REQ
    # updateNeighborsAt(pos, movingPistonBlock) ; orientation none sentinel 6
    PE_UPDATE_NEIGHBORS [r15 + PE_PX], [r15 + PE_PY], [r15 + PE_PZ], [rsp + TE_MOVING], 6
    PE_UPDATE_NEIGHBOR_SHAPES [r15 + PE_PX], [r15 + PE_PY], [r15 + PE_PZ], [rsp + TE_MOVING], 2
    # sticky?
    cmp     dword ptr [rsp + TE_STICKY], 0
    jne     .Lte_sticky_branch
    PE_REMOVE_BLOCK [rsp + TE_ARMX], [rsp + TE_ARMY], [rsp + TE_ARMZ], 0
    jmp     .Lte_finish_contract
.Lte_sticky_branch:
    # twoPos state
    PE_GET_STATE [rsp + TE_TWOX], [rsp + TE_TWOY], [rsp + TE_TWOZ]
    mov     dword ptr [rsp + TE_STATE], eax
    xor     ebx, ebx                       # pistonPiece = false
    mov     edi, eax
    call    pe_is_moving_piston
    test    eax, eax
    jz      .Lte_piece_done
    PE_GET_MOVING [rsp + TE_TWOX], [rsp + TE_TWOY], [rsp + TE_TWOZ], rsp + TE_REC
    test    eax, eax
    jz      .Lte_piece_done
    mov     eax, dword ptr [rsp + TE_REC + 4]
    cmp     eax, dword ptr [rsp + TE_DIR]
    jne     .Lte_piece_done
    cmp     dword ptr [rsp + TE_REC + 8], 0
    je      .Lte_piece_done
    mov     rdi, r15
    mov     esi, dword ptr [rsp + TE_TWOX]
    mov     edx, dword ptr [rsp + TE_TWOY]
    mov     ecx, dword ptr [rsp + TE_TWOZ]
    call    piston_exec_final_tick
    mov     ebx, 1
.Lte_piece_done:
    test    ebx, ebx
    jnz     .Lte_finish_contract
    # default: check removal conditions
    xor     ebx, ebx                       # ebx = should_remove
    cmp     dword ptr [rsp + TE_B0], 1
    jne     .Lte_remove_yes
    cmp     dword ptr [rsp + TE_STATE], 0
    je      .Lte_remove_yes
    # ctx for isPushable with extending=false
    lea     rdi, [rsp + TE_PSIN]
    xor     esi, esi
    mov     edx, 56
    call    rt_memset
    mov     qword ptr [rsp + TE_PSIN + 0], r12
    mov     qword ptr [rsp + TE_PSIN + 8], r13
    mov     eax, dword ptr [r15 + PE_PX]
    mov     dword ptr [rsp + TE_PSIN + 16], eax
    mov     eax, dword ptr [r15 + PE_PY]
    mov     dword ptr [rsp + TE_PSIN + 20], eax
    mov     eax, dword ptr [r15 + PE_PZ]
    mov     dword ptr [rsp + TE_PSIN + 24], eax
    mov     eax, dword ptr [rsp + TE_DIR]
    mov     dword ptr [rsp + TE_PSIN + 28], eax
    mov     dword ptr [rsp + TE_PSIN + 32], 0
    mov     eax, dword ptr [r15 + PE_MINY]
    mov     dword ptr [rsp + TE_PSIN + 36], eax
    mov     eax, dword ptr [r15 + PE_MAXY]
    mov     dword ptr [rsp + TE_PSIN + 40], eax
    mov     rax, qword ptr [r15 + PE_BORDER]
    mov     qword ptr [rsp + TE_PSIN + 48], rax
    lea     rdi, [rsp + TE_CTX]
    lea     rsi, [rsp + TE_PSIN]
    call    piston_ctx_init
    test    eax, eax
    jz      .Lte_remove_yes
    lea     rdi, [rsp + TE_CTX]
    lea     rsi, [rsp + TE_TWOX]
    xor     edx, edx                       # allowDestroyable=false
    mov     ecx, dword ptr [rsp + TE_DIR]  # connectionDirection=direction
    call    ps_is_pushable_at
    test    eax, eax
    jz      .Lte_remove_yes
    # reaction != PUSH_PULL && !(PISTON || STICKY_PISTON) -> remove
    mov     rdi, r13
    mov     esi, dword ptr [rsp + TE_STATE]
    call    bb_get_push_reaction
    test    eax, eax
    jz      .Lte_pull_ok
    mov     edi, dword ptr [rsp + TE_STATE]
    call    pe_is_piston_base
    test    eax, eax
    jz      .Lte_remove_yes
.Lte_pull_ok:
    # moveBlocks(extending=false)
    lea     rdi, [rsp + TE_IN]
    mov     rsi, r15
    mov     edx, PE_SIZE
    call    rt_memcpy
    mov     dword ptr [rsp + TE_IN + PE_EXT], 0
    lea     rdi, [rsp + TE_IN]
    call    piston_exec_move_blocks
    jmp     .Lte_finish_contract
.Lte_remove_yes:
    PE_REMOVE_BLOCK [rsp + TE_ARMX], [rsp + TE_ARMY], [rsp + TE_ARMZ], 0
.Lte_finish_contract:
    PE_SOUND [r15 + PE_PX], [r15 + PE_PY], [r15 + PE_PZ], 1
    PE_GAME_EVENT [r15 + PE_PX], [r15 + PE_PY], [r15 + PE_PZ], PE_GAME_BLOCK_DEACTIVATE
    jmp     .Lte_ret1
.Lte_ret1:
    mov     eax, 1
    jmp     .Lte_ret
.Lte_ret0:
    xor     eax, eax
.Lte_ret:
    add     rsp, TE_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    pop     rbp
    ret

.section .note.GNU-stack,"",@progbits
