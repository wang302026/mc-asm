.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 14 - Water / lava cellular fluid simulation over World blocks
#
# Fluid state encoding (stored as u32 block state in World):
#   bits 0..7   fluid type id (3 = water, 8 = lava by default)
#   bits 8..11  level (0 = source/falling top, 1..7 water, 1..3 lava)
#   bit  16     falling (1 = fed from above; level forced to 0)
# Air is state 0. Water max level 7, lava max level 3 (overworld).
#
# Rules implemented:
#   - non-source fluid recomputes level from fluid above (falling) or
#     min(horizontal same-fluid neighbor level)+1; no supply => removed (0)
#   - two adjacent source water neighbors turn flowing water into a source
#   - fluid flows downward into air, converting an existing same-fluid
#     non-source below into falling state
#   - horizontal spread one level higher while level < maxLevel; falling
#     columns do not spread sideways until they hit support
#
# API:
#   fluid_make_state(edi=typeId, esi=level, edx=falling) -> eax
#   fluid_state_type(edi=state) -> eax low 8 bits
#   fluid_state_level(edi=state) -> eax (state>>8)&15
#   fluid_state_falling(edi=state) -> eax 0/1
#   fluid_is_source(edi=state) -> eax 0/1 (level 0 and not falling, type!=0)
#   fluid_is_water(edi=state) -> eax 0/1
#   fluid_is_lava(edi=state) -> eax 0/1
#   fluid_tick_at(rdi=world, esi=x, edx=y, ecx=z) -> eax changed 0/1
#   fluid_spread(rdi=world, esi=x, edx=y, ecx=z) -> eax total cell updates
#       runs a deterministic 10-pass sweep in box x±3, z±3, y-3..y+2
# ---------------------------------------------------------------------------

.equ FL_TYPE_WATER, 3
.equ FL_TYPE_LAVA, 8
.equ FL_WATER_MAX, 7
.equ FL_LAVA_MAX, 3

.section .rodata
.align 4
fl_dx: .long 1, -1, 0, 0
fl_dz: .long 0, 0, 1, -1

.section .text

# fluid_make_state(edi=typeId, esi=level, edx=falling) -> eax
.global fluid_make_state
.type fluid_make_state, @function
fluid_make_state:
    mov     eax, edi
    and     eax, 255
    mov     ecx, esi
    and     ecx, 15
    shl     ecx, 8
    or      eax, ecx
    mov     ecx, edx
    and     ecx, 1
    shl     ecx, 16
    or      eax, ecx
    ret

.global fluid_state_type
.type fluid_state_type, @function
fluid_state_type:
    mov     eax, edi
    and     eax, 255
    ret

.global fluid_state_level
.type fluid_state_level, @function
fluid_state_level:
    mov     eax, edi
    shr     eax, 8
    and     eax, 15
    ret

.global fluid_state_falling
.type fluid_state_falling, @function
fluid_state_falling:
    mov     eax, edi
    shr     eax, 16
    and     eax, 1
    ret

.global fluid_is_source
.type fluid_is_source, @function
fluid_is_source:
    mov     eax, edi
    and     eax, 255
    jz      .Lfis_no
    test    edi, 0x000f0000
    jnz     .Lfis_no
    test    edi, 0x00000f00
    jnz     .Lfis_no
    mov     eax, 1
    ret
.Lfis_no:
    xor     eax, eax
    ret

.global fluid_is_water
.type fluid_is_water, @function
fluid_is_water:
    mov     eax, edi
    and     eax, 255
    cmp     eax, FL_TYPE_WATER
    sete    al
    movzx   eax, al
    ret

.global fluid_is_lava
.type fluid_is_lava, @function
fluid_is_lava:
    mov     eax, edi
    and     eax, 255
    cmp     eax, FL_TYPE_LAVA
    sete    al
    movzx   eax, al
    ret

# ---------------------------------------------------------------
# fluid_tick_at(rdi=world, esi=x, edx=y, ecx=z) -> eax changed
#
# stack locals:
#   0 state, 4 type, 8 level, 12 falling, 16 maxLevel, 20 changed
#   24 candLevel, 28 candFalling, 32 haveCand, 36 minNeighbor, 40 temp
#   44 sourceNeighbors, 48 dir index, 52 below, 56 allowHoriz
#   60 nx, 64 nz, 68 newState
# ---------------------------------------------------------------
.global fluid_tick_at
.type fluid_tick_at, @function
fluid_tick_at:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 96
    mov     rbx, rdi               # world
    mov     r12d, esi              # x
    mov     r13d, edx              # y
    mov     r14d, ecx              # z
    test    rbx, rbx
    jz      .Lflt_zero
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     ecx, r14d
    call    world_get_block
    mov     dword ptr [rsp + 0], eax
    test    eax, eax
    jle     .Lflt_zero             # air or invalid y
    mov     ecx, eax
    and     ecx, 255
    mov     dword ptr [rsp + 4], ecx
    cmp     ecx, FL_TYPE_WATER
    je      .Lflt_is_water
    cmp     ecx, FL_TYPE_LAVA
    jne     .Lflt_zero
    mov     dword ptr [rsp + 16], FL_LAVA_MAX
    jmp     .Lflt_type_ok
.Lflt_is_water:
    mov     dword ptr [rsp + 16], FL_WATER_MAX
.Lflt_type_ok:
    mov     eax, dword ptr [rsp + 0]
    shr     eax, 8
    and     eax, 15
    mov     dword ptr [rsp + 8], eax
    mov     eax, dword ptr [rsp + 0]
    shr     eax, 16
    and     eax, 1
    mov     dword ptr [rsp + 12], eax
    mov     dword ptr [rsp + 20], 0    # changed
    # source? flow directly if level==0 && falling==0
    cmp     dword ptr [rsp + 8], 0
    jne     .Lflt_non_source
    cmp     dword ptr [rsp + 12], 0
    je      .Lflt_flow
.Lflt_non_source:
    mov     dword ptr [rsp + 32], 0    # haveCand
    mov     dword ptr [rsp + 36], 99   # min neighbor
    # check fluid above
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    inc     edx
    mov     ecx, r14d
    call    world_get_block
    test    eax, eax
    jle     .Lflt_scan_horiz
    mov     ecx, eax
    and     ecx, 255
    cmp     ecx, dword ptr [rsp + 4]
    jne     .Lflt_scan_horiz
    mov     dword ptr [rsp + 24], 0
    mov     dword ptr [rsp + 28], 1
    mov     dword ptr [rsp + 32], 1
    jmp     .Lflt_after_scan
.Lflt_scan_horiz:
    mov     dword ptr [rsp + 48], 0
.Lflt_scan_loop:
    mov     eax, dword ptr [rsp + 48]
    cmp     eax, 4
    jae     .Lflt_scan_done
    movsxd  rcx, eax
    lea     rdx, [rip + fl_dx]
    mov     esi, dword ptr [rdx + rcx*4]
    add     esi, r12d
    lea     rdx, [rip + fl_dz]
    mov     ecx, dword ptr [rdx + rcx*4]
    add     ecx, r14d
    mov     rdi, rbx
    mov     edx, r13d
    call    world_get_block
    test    eax, eax
    jle     .Lflt_scan_next
    mov     ecx, eax
    and     ecx, 255
    cmp     ecx, dword ptr [rsp + 4]
    jne     .Lflt_scan_next
    mov     ecx, eax
    shr     ecx, 8
    and     ecx, 15
    cmp     ecx, dword ptr [rsp + 36]
    jae     .Lflt_scan_next
    mov     dword ptr [rsp + 36], ecx
.Lflt_scan_next:
    inc     dword ptr [rsp + 48]
    jmp     .Lflt_scan_loop
.Lflt_scan_done:
    cmp     dword ptr [rsp + 36], 99
    je      .Lflt_after_scan
    mov     eax, dword ptr [rsp + 36]
    inc     eax
    cmp     eax, dword ptr [rsp + 16]
    ja      .Lflt_after_scan
    mov     dword ptr [rsp + 24], eax
    mov     dword ptr [rsp + 28], 0
    mov     dword ptr [rsp + 32], 1
.Lflt_after_scan:
    # infinite water source: two horizontal source neighbors
    cmp     dword ptr [rsp + 4], FL_TYPE_WATER
    jne     .Lflt_cand_decide
    cmp     dword ptr [rsp + 8], 0
    je      .Lflt_cand_decide
    mov     dword ptr [rsp + 44], 0
    mov     dword ptr [rsp + 48], 0
.Lflt_src_loop:
    mov     eax, dword ptr [rsp + 48]
    cmp     eax, 4
    jae     .Lflt_src_done
    movsxd  rcx, eax
    lea     rdx, [rip + fl_dx]
    mov     esi, dword ptr [rdx + rcx*4]
    add     esi, r12d
    lea     rdx, [rip + fl_dz]
    mov     ecx, dword ptr [rdx + rcx*4]
    add     ecx, r14d
    mov     rdi, rbx
    mov     edx, r13d
    call    world_get_block
    mov     edi, eax
    call    fluid_is_source
    add     dword ptr [rsp + 44], eax
    inc     dword ptr [rsp + 48]
    jmp     .Lflt_src_loop
.Lflt_src_done:
    cmp     dword ptr [rsp + 44], 2
    jb      .Lflt_cand_decide
    mov     dword ptr [rsp + 24], 0
    mov     dword ptr [rsp + 28], 0
    mov     dword ptr [rsp + 32], 1
.Lflt_cand_decide:
    cmp     dword ptr [rsp + 32], 0
    jne     .Lflt_have_cand
    # no supply: remove fluid
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     ecx, r14d
    xor     r8d, r8d
    call    world_set_block
    mov     eax, 1
    jmp     .Lflt_ret
.Lflt_have_cand:
    mov     edi, dword ptr [rsp + 4]
    mov     esi, dword ptr [rsp + 24]
    mov     edx, dword ptr [rsp + 28]
    call    fluid_make_state
    mov     dword ptr [rsp + 68], eax
    cmp     eax, dword ptr [rsp + 0]
    je      .Lflt_levels_same
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     ecx, r14d
    mov     r8d, eax
    call    world_set_block
    mov     eax, dword ptr [rsp + 68]
    mov     dword ptr [rsp + 0], eax
    mov     ecx, eax
    shr     ecx, 8
    and     ecx, 15
    mov     dword ptr [rsp + 8], ecx
    shr     eax, 16
    and     eax, 1
    mov     dword ptr [rsp + 12], eax
    mov     dword ptr [rsp + 20], 1
.Lflt_levels_same:

# ---------------- flow ----------------
.Lflt_flow:
    mov     dword ptr [rsp + 56], 1    # allowHoriz
    # below block
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    dec     edx
    mov     ecx, r14d
    call    world_get_block
    mov     dword ptr [rsp + 52], eax
    test    eax, eax
    jns     .Lflt_below_valid
    mov     eax, -1
.Lflt_below_valid:
    jnz     .Lflt_below_nonair
    # air below: create falling fluid
    mov     edi, dword ptr [rsp + 4]
    xor     esi, esi
    mov     edx, 1
    call    fluid_make_state
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    dec     edx
    mov     ecx, r14d
    mov     r8d, eax
    call    world_set_block
    mov     dword ptr [rsp + 20], 1
    jmp     .Lflt_check_fall
.Lflt_below_nonair:
    mov     ecx, eax
    and     ecx, 255
    cmp     ecx, dword ptr [rsp + 4]
    jne     .Lflt_below_solid
    # same fluid below: ensure it is falling unless it is a source
    mov     edi, eax
    call    fluid_is_source
    test    eax, eax
    jnz     .Lflt_check_fall
    mov     eax, dword ptr [rsp + 52]
    shr     eax, 16
    and     eax, 1
    test    eax, eax
    jnz     .Lflt_check_fall
    mov     edi, dword ptr [rsp + 4]
    xor     esi, esi
    mov     edx, 1
    call    fluid_make_state
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    dec     edx
    mov     ecx, r14d
    mov     r8d, eax
    call    world_set_block
    mov     dword ptr [rsp + 20], 1
    jmp     .Lflt_check_fall
.Lflt_below_solid:
    jmp     .Lflt_horiz_start
.Lflt_check_fall:
    # if falling and below is air/same fluid, suppress horizontal spread
    cmp     dword ptr [rsp + 12], 0
    je      .Lflt_horiz_start
    mov     eax, dword ptr [rsp + 52]
    test    eax, eax
    jz      .Lflt_suppress_horiz
    mov     ecx, eax
    and     ecx, 255
    cmp     ecx, dword ptr [rsp + 4]
    je      .Lflt_suppress_horiz
    jmp     .Lflt_horiz_start
.Lflt_suppress_horiz:
    mov     dword ptr [rsp + 56], 0
.Lflt_horiz_start:
    cmp     dword ptr [rsp + 56], 0
    je      .Lflt_done
    mov     eax, dword ptr [rsp + 8]
    cmp     eax, dword ptr [rsp + 16]
    jae     .Lflt_done
    inc     eax
    mov     dword ptr [rsp + 72], eax    # new horiz level
    mov     dword ptr [rsp + 48], 0
.Lflt_horiz_loop:
    mov     eax, dword ptr [rsp + 48]
    cmp     eax, 4
    jae     .Lflt_done
    movsxd  rcx, eax
    lea     rdx, [rip + fl_dx]
    mov     esi, dword ptr [rdx + rcx*4]
    add     esi, r12d
    mov     dword ptr [rsp + 60], esi
    lea     rdx, [rip + fl_dz]
    mov     ecx, dword ptr [rdx + rcx*4]
    add     ecx, r14d
    mov     dword ptr [rsp + 64], ecx
    mov     rdi, rbx
    mov     edx, r13d
    call    world_get_block
    test    eax, eax
    jnz     .Lflt_horiz_occupied
    mov     edi, dword ptr [rsp + 4]
    mov     esi, dword ptr [rsp + 72]
    xor     edx, edx
    call    fluid_make_state
    mov     rdi, rbx
    mov     esi, dword ptr [rsp + 60]
    mov     edx, r13d
    mov     ecx, dword ptr [rsp + 64]
    mov     r8d, eax
    call    world_set_block
    mov     dword ptr [rsp + 20], 1
    jmp     .Lflt_horiz_next
.Lflt_horiz_occupied:
    mov     ecx, eax
    and     ecx, 255
    cmp     ecx, dword ptr [rsp + 4]
    jne     .Lflt_horiz_next
    mov     edi, eax
    call    fluid_is_source
    test    eax, eax
    jnz     .Lflt_horiz_next
    test    dword ptr [rsp + 48], 0  # dummy flag update (flag set below)
    mov     eax, dword ptr [rsp + 48]
    # reload neighbor state via direct check: we lost eax; re-fetch
    mov     rdi, rbx
    mov     esi, dword ptr [rsp + 60]
    mov     edx, r13d
    mov     ecx, dword ptr [rsp + 64]
    call    world_get_block
    test    eax, eax
    jle     .Lflt_horiz_next
    test    eax, 0x00010000
    jnz     .Lflt_horiz_next        # never overwrite falling fluid
    mov     ecx, eax
    shr     ecx, 8
    and     ecx, 15
    cmp     ecx, dword ptr [rsp + 72]
    jbe     .Lflt_horiz_next
    mov     edi, dword ptr [rsp + 4]
    mov     esi, dword ptr [rsp + 72]
    xor     edx, edx
    call    fluid_make_state
    mov     rdi, rbx
    mov     esi, dword ptr [rsp + 60]
    mov     edx, r13d
    mov     ecx, dword ptr [rsp + 64]
    mov     r8d, eax
    call    world_set_block
    mov     dword ptr [rsp + 20], 1
.Lflt_horiz_next:
    inc     dword ptr [rsp + 48]
    jmp     .Lflt_horiz_loop
.Lflt_done:
    mov     eax, dword ptr [rsp + 20]
    jmp     .Lflt_ret
.Lflt_zero:
    xor     eax, eax
.Lflt_ret:
    add     rsp, 96
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# fluid_spread(rdi=world, esi=x, edx=y, ecx=z) -> eax total changes
# Deterministic up to 10 passes over box x±3, z±3, y-3..y+2.
# ---------------------------------------------------------------
.global fluid_spread
.type fluid_spread, @function
fluid_spread:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 64
    mov     rbx, rdi
    mov     r12d, esi              # cx
    mov     r13d, edx              # cy
    mov     r14d, ecx              # cz
    mov     dword ptr [rsp + 0], 0   # total
    mov     dword ptr [rsp + 4], 0   # pass
.Lfls_pass:
    cmp     dword ptr [rsp + 4], 10
    jae     .Lfls_done
    mov     dword ptr [rsp + 8], 0   # pass changed
    mov     dword ptr [rsp + 12], -3 # dx
.Lfls_dx:
    cmp     dword ptr [rsp + 12], 3
    jg      .Lfls_pass_end
    mov     dword ptr [rsp + 16], -3 # dz
.Lfls_dz:
    cmp     dword ptr [rsp + 16], 3
    jg      .Lfls_next_dx
    mov     dword ptr [rsp + 20], -3 # dy
.Lfls_dy:
    cmp     dword ptr [rsp + 20], 2
    jg      .Lfls_next_dz
    mov     rdi, rbx
    mov     esi, dword ptr [rsp + 12]
    add     esi, r12d
    mov     edx, dword ptr [rsp + 20]
    add     edx, r13d
    mov     ecx, dword ptr [rsp + 16]
    add     ecx, r14d
    call    fluid_tick_at
    add     dword ptr [rsp + 8], eax
    add     dword ptr [rsp + 0], eax
    inc     dword ptr [rsp + 20]
    jmp     .Lfls_dy
.Lfls_next_dz:
    inc     dword ptr [rsp + 16]
    jmp     .Lfls_dz
.Lfls_next_dx:
    inc     dword ptr [rsp + 12]
    jmp     .Lfls_dx
.Lfls_pass_end:
    cmp     dword ptr [rsp + 8], 0
    je      .Lfls_done
    inc     dword ptr [rsp + 4]
    jmp     .Lfls_pass
.Lfls_done:
    mov     eax, dword ptr [rsp + 0]
    add     rsp, 64
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
