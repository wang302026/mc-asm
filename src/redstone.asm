.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 - Simplified redstone power simulation over World blocks
#
# Block-state conventions (documented for this project layer):
#   2000..2015  redstone wire, stored power = state - 2000
#   2100        redstone block (source, emits 15)
#   2101        redstone torch (source, emits 15)
#   2200        redstone lamp (unlit)
#   2201        redstone lamp (lit)
#
# Rules (subset of vanilla):
#   - a wire's power = max(0, max(neighbor emitted power) - 1), 6-neighborhood
#   - sources emit 15; wires emit their stored power; lamps emit 0
#   - a lamp is lit iff at least one 6-neighbor emits power > 0
#   - redstone_update iterates a local box (x +/- radius, z +/- radius,
#     y +/- 2, radius clamped 1..12) until a pass changes nothing or 32
#     passes have run; returns total block changes across all passes.
#
# API:
#   redstone_power_at(rdi=world, esi=x, edx=y, ecx=z) -> eax 0..15
#   redstone_set_source(rdi=world, esi=x, edx=y, ecx=z, r8d=kind) -> 1/0
#       kind 0 clears to air, 1 places block 2100, 2 places torch 2101
#   redstone_place_wire(rdi=world, esi=x, edx=y, ecx=z) -> 1/0
#   redstone_place_lamp(rdi=world, esi=x, edx=y, ecx=z) -> 1/0
#   redstone_is_lit(edi=blockState) -> eax 0/1
#   redstone_update(rdi=world, esi=cx, edx=cy, ecx=cz, r8d=radius)
#       -> eax total changes
# ---------------------------------------------------------------------------

.equ RS_WIRE_BASE, 2000
.equ RS_WIRE_MAX, 2015
.equ RS_BLOCK, 2100
.equ RS_TORCH, 2101
.equ RS_LAMP_OFF, 2200
.equ RS_LAMP_ON, 2201

.section .text

# ---------------------------------------------------------------
# redstone_power_at(rdi=world, esi=x, edx=y, ecx=z) -> eax power
# ---------------------------------------------------------------
.global redstone_power_at
.type redstone_power_at, @function
redstone_power_at:
    push    rbx
    test    rdi, rdi
    jz      .Lrpa_zero
    call    world_get_block
    cmp     eax, RS_BLOCK
    je      .Lrpa_full
    cmp     eax, RS_TORCH
    je      .Lrpa_full
    cmp     eax, RS_WIRE_BASE
    jb      .Lrpa_zero
    cmp     eax, RS_WIRE_MAX
    ja      .Lrpa_zero
    sub     eax, RS_WIRE_BASE
    pop     rbx
    ret
.Lrpa_full:
    mov     eax, 15
    pop     rbx
    ret
.Lrpa_zero:
    xor     eax, eax
    pop     rbx
    ret

# ---------------------------------------------------------------
# rs_neighbor_max_power(rdi=world, esi=x, edx=y, ecx=z) -> eax max
# ---------------------------------------------------------------
.type rs_neighbor_max_power, @function
rs_neighbor_max_power:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 32
    mov     rbx, rdi
    mov     r12d, esi              # x
    mov     r13d, edx              # y
    mov     r14d, ecx              # z
    xor     r15d, r15d             # max
    # 6 neighbor offsets stored as dwords (dx,dy,dz)
    mov     dword ptr [rsp + 0], 1
    mov     dword ptr [rsp + 4], 0
    mov     dword ptr [rsp + 8], 0
    mov     dword ptr [rsp + 12], -1
    mov     dword ptr [rsp + 16], 0
    mov     dword ptr [rsp + 20], 0
    mov     dword ptr [rsp + 24], 0
    mov     dword ptr [rsp + 28], 1
    # simpler: unrolled direct calls
    # +X
    mov     rdi, rbx
    lea     esi, [r12 + 1]
    mov     edx, r13d
    mov     ecx, r14d
    call    redstone_power_at
    cmp     eax, r15d
    jle     .Lrnm_xm
    mov     r15d, eax
.Lrnm_xm:
    mov     rdi, rbx
    lea     esi, [r12 - 1]
    mov     edx, r13d
    mov     ecx, r14d
    call    redstone_power_at
    cmp     eax, r15d
    jle     .Lrnm_yp
    mov     r15d, eax
.Lrnm_yp:
    mov     rdi, rbx
    mov     esi, r12d
    lea     edx, [r13 + 1]
    mov     ecx, r14d
    call    redstone_power_at
    cmp     eax, r15d
    jle     .Lrnm_ym
    mov     r15d, eax
.Lrnm_ym:
    mov     rdi, rbx
    mov     esi, r12d
    lea     edx, [r13 - 1]
    mov     ecx, r14d
    call    redstone_power_at
    cmp     eax, r15d
    jle     .Lrnm_zp
    mov     r15d, eax
.Lrnm_zp:
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    lea     ecx, [r14 + 1]
    call    redstone_power_at
    cmp     eax, r15d
    jle     .Lrnm_zm
    mov     r15d, eax
.Lrnm_zm:
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    lea     ecx, [r14 - 1]
    call    redstone_power_at
    cmp     eax, r15d
    jle     .Lrnm_done
    mov     r15d, eax
.Lrnm_done:
    mov     eax, r15d
    add     rsp, 32
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# redstone_set_source(rdi=world, esi=x, edx=y, ecx=z, r8d=kind) -> 1/0
# ---------------------------------------------------------------
.global redstone_set_source
.type redstone_set_source, @function
redstone_set_source:
    test    rdi, rdi
    jz      .Lrss_fail
    cmp     r8d, 0
    je      .Lrss_clear
    cmp     r8d, 1
    je      .Lrss_block
    cmp     r8d, 2
    je      .Lrss_torch
    jmp     .Lrss_fail
.Lrss_clear:
    xor     r8d, r8d
    jmp     world_set_block
.Lrss_block:
    mov     r8d, RS_BLOCK
    jmp     world_set_block
.Lrss_torch:
    mov     r8d, RS_TORCH
    jmp     world_set_block
.Lrss_fail:
    xor     eax, eax
    ret

.global redstone_place_wire
.type redstone_place_wire, @function
redstone_place_wire:
    test    rdi, rdi
    jz      .Lrpw_fail
    mov     r8d, RS_WIRE_BASE
    jmp     world_set_block
.Lrpw_fail:
    xor     eax, eax
    ret

.global redstone_place_lamp
.type redstone_place_lamp, @function
redstone_place_lamp:
    test    rdi, rdi
    jz      .Lrpl_fail
    mov     r8d, RS_LAMP_OFF
    jmp     world_set_block
.Lrpl_fail:
    xor     eax, eax
    ret

.global redstone_is_lit
.type redstone_is_lit, @function
redstone_is_lit:
    xor     eax, eax
    cmp     edi, RS_LAMP_ON
    sete    al
    ret

# ---------------------------------------------------------------
# redstone_update(rdi=world, esi=cx, edx=cy, ecx=cz, r8d=radius)
#                 -> eax total changes
# stack locals:
#   0 x0, 4 x1, 8 y0, 12 y1, 16 z0, 20 z1,
#   24 pass, 28 total, 32 changes, 36 x, 40 y, 44 z, 48 state
# ---------------------------------------------------------------
.global redstone_update
.type redstone_update, @function
redstone_update:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 96
    mov     rbx, rdi               # world
    mov     r12d, esi              # cx
    mov     r13d, edx              # cy
    mov     r14d, ecx              # cz
    mov     r15d, r8d              # radius
    mov     dword ptr [rsp + 28], 0
    test    rbx, rbx
    jz      .Lru_done
    cmp     r15d, 1
    jge     .Lru_rad_min
    mov     r15d, 1
.Lru_rad_min:
    cmp     r15d, 12
    jle     .Lru_rad_ok
    mov     r15d, 12
.Lru_rad_ok:
    mov     eax, r12d
    sub     eax, r15d
    mov     dword ptr [rsp + 0], eax       # x0
    mov     eax, r12d
    add     eax, r15d
    mov     dword ptr [rsp + 4], eax       # x1
    mov     eax, r14d
    sub     eax, r15d
    mov     dword ptr [rsp + 16], eax      # z0
    mov     eax, r14d
    add     eax, r15d
    mov     dword ptr [rsp + 20], eax      # z1
    mov     eax, r13d
    sub     eax, 2
    test    eax, eax
    jns     .Lru_y0_ok
    xor     eax, eax
.Lru_y0_ok:
    mov     dword ptr [rsp + 8], eax       # y0
    mov     eax, r13d
    add     eax, 2
    cmp     eax, 255
    jle     .Lru_y1_ok
    mov     eax, 255
.Lru_y1_ok:
    mov     dword ptr [rsp + 12], eax      # y1
    mov     dword ptr [rsp + 24], 0        # pass
.Lru_pass:
    cmp     dword ptr [rsp + 24], 32
    jae     .Lru_done
    mov     dword ptr [rsp + 32], 0        # changes
    mov     eax, dword ptr [rsp + 0]
    mov     dword ptr [rsp + 36], eax      # x
.Lru_loop_x:
    mov     eax, dword ptr [rsp + 36]
    cmp     eax, dword ptr [rsp + 4]
    jg      .Lru_pass_end
    mov     eax, dword ptr [rsp + 8]
    mov     dword ptr [rsp + 40], eax      # y
.Lru_loop_y:
    mov     eax, dword ptr [rsp + 40]
    cmp     eax, dword ptr [rsp + 12]
    jg      .Lru_next_x
    mov     eax, dword ptr [rsp + 16]
    mov     dword ptr [rsp + 44], eax      # z
.Lru_loop_z:
    mov     eax, dword ptr [rsp + 44]
    cmp     eax, dword ptr [rsp + 20]
    jg      .Lru_next_y
    # state = world_get_block(world,x,y,z)
    mov     rdi, rbx
    mov     esi, dword ptr [rsp + 36]
    mov     edx, dword ptr [rsp + 40]
    mov     ecx, dword ptr [rsp + 44]
    call    world_get_block
    mov     dword ptr [rsp + 48], eax
    # wire?
    cmp     eax, RS_WIRE_BASE
    jb      .Lru_check_lamp
    cmp     eax, RS_WIRE_MAX
    ja      .Lru_check_lamp
    # wire update
    mov     rdi, rbx
    mov     esi, dword ptr [rsp + 36]
    mov     edx, dword ptr [rsp + 40]
    mov     ecx, dword ptr [rsp + 44]
    call    rs_neighbor_max_power
    test    eax, eax
    jle     .Lru_wire_zero
    dec     eax
    jmp     .Lru_wire_have
.Lru_wire_zero:
    xor     eax, eax
.Lru_wire_have:
    mov     ecx, dword ptr [rsp + 48]
    sub     ecx, RS_WIRE_BASE       # old power
    cmp     eax, ecx
    je      .Lru_next_z
    add     eax, RS_WIRE_BASE
    mov     rdi, rbx
    mov     esi, dword ptr [rsp + 36]
    mov     edx, dword ptr [rsp + 40]
    mov     ecx, dword ptr [rsp + 44]
    mov     r8d, eax
    call    world_set_block
    test    eax, eax
    jz      .Lru_next_z
    inc     dword ptr [rsp + 32]
    jmp     .Lru_next_z
.Lru_check_lamp:
    mov     eax, dword ptr [rsp + 48]
    cmp     eax, RS_LAMP_OFF
    je      .Lru_lamp_eval
    cmp     eax, RS_LAMP_ON
    jne     .Lru_next_z
.Lru_lamp_eval:
    mov     rdi, rbx
    mov     esi, dword ptr [rsp + 36]
    mov     edx, dword ptr [rsp + 40]
    mov     ecx, dword ptr [rsp + 44]
    call    rs_neighbor_max_power
    xor     ecx, ecx
    test    eax, eax
    setg    cl
    add     ecx, RS_LAMP_OFF
    cmp     ecx, dword ptr [rsp + 48]
    je      .Lru_next_z
    mov     r8d, ecx
    mov     rdi, rbx
    mov     esi, dword ptr [rsp + 36]
    mov     edx, dword ptr [rsp + 40]
    mov     ecx, dword ptr [rsp + 44]
    call    world_set_block
    test    eax, eax
    jz      .Lru_next_z
    inc     dword ptr [rsp + 32]
.Lru_next_z:
    inc     dword ptr [rsp + 44]
    jmp     .Lru_loop_z
.Lru_next_y:
    inc     dword ptr [rsp + 40]
    jmp     .Lru_loop_y
.Lru_next_x:
    inc     dword ptr [rsp + 36]
    jmp     .Lru_loop_x
.Lru_pass_end:
    mov     eax, dword ptr [rsp + 32]
    add     dword ptr [rsp + 28], eax
    test    eax, eax
    jz      .Lru_done
    inc     dword ptr [rsp + 24]
    jmp     .Lru_pass
.Lru_done:
    mov     eax, dword ptr [rsp + 28]
    add     rsp, 96
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
