.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 - Play protocol subset codecs, phase 2 (unframed Writers)
#
# Project packet ids (do not collide with playpacket.asm ids 0x26,0x27,0x09,
# 0x59,0x41,0x72):
#   CB_JOIN_GAME        0x2B
#   CB_PLAYER_LIST_ADD  0x3A
#   CB_SPAWN_ENTITY     0x01
#   CB_DESTROY_ENTITIES 0x1F
#   CB_UPDATE_HEALTH    0x52
#   CB_SET_WEATHER      0x6E
#
# All parse functions reject a wrong packet id, truncated fields, invalid
# ranges, and trailing bytes (remaining != 0).
#
# JoinInfo (56 bytes, input to pp2_join_build):
#   +0 entityId dword, +4 hardcore dword (0/1), +8 gamemode dword (0..3),
#   +12 previousGamemode dword (0..3), +16 maxPlayers dword (0..255),
#   +20 viewDistance dword (2..32), +24 simulationDistance dword (1..32),
#   +28 pad, +32 seed qword, +40 dimension ptr, +48 dimension length (1..64)
#
# API:
#   pp2_join_build(rdi=JoinInfo*) -> Writer*
#   pp2_join_parse(rdi=body,rsi=len,rdx=out48,rcx=dimBuf,r8=dimCap) -> 1/0
#       out48: +0 entityId,+4 hardcore,+8 gamemode,+12 prev,+16 maxPlayers,
#              +20 view,+24 sim,+28 dimLen,+32 seed qword
#   pp2_player_list_build(rdi=name,rsi=len,rdx=uuidLo,rcx=uuidHi,
#                         r8d=gamemode,r9d=ping) -> Writer*
#   pp2_player_list_parse(rdi=body,rsi=len,rdx=nameBuf,rcx=nameCap,
#                         r8=out32) -> 1/0
#       out32: +0 nameLen,+4 gamemode,+8 ping,+16 uuidLo,+24 uuidHi
#   pp2_spawn_entity_build(rdi=eid,esi=type,rdx=uuidLo,rcx=uuidHi,
#        xmm0=x,xmm1=y,xmm2=z,xmm3=pitch,xmm4=yaw) -> Writer*
#   pp2_spawn_entity_parse(rdi=body,rsi=len,rdx=out64) -> 1/0
#       out64: +0 eid,+4 type,+8 uuidLo,+16 uuidHi,+24 x double,+32 y,
#              +40 z,+48 pitch double,+56 yaw double
#   pp2_destroy_entities_build(rdi=idsPtr,esi=count) -> Writer*
#   pp2_destroy_entities_parse(rdi=body,rsi=len,rdx=outDwords,ecx=cap)
#        -> eax count or -1
#   pp2_update_health_build(rdi=food,xmm0=health,xmm1=saturation) -> Writer*
#   pp2_update_health_parse(rdi=body,rsi=len,rdx=out24) -> 1/0
#       out24: +0 health double,+8 food dword,+16 saturation double
#   pp2_set_weather_build(edi=state,esi=duration,edx=lightning) -> Writer*
#   pp2_set_weather_parse(rdi=body,rsi=len,rdx=out16) -> 1/0
#       out16: +0 state dword,+4 duration dword,+8 lightning dword
# ---------------------------------------------------------------------------

.equ P2_JOIN_GAME, 0x2B
.equ P2_PLAYER_LIST_ADD, 0x3A
.equ P2_SPAWN_ENTITY, 0x01
.equ P2_DESTROY_ENTITIES, 0x1F
.equ P2_UPDATE_HEALTH, 0x52
.equ P2_SET_WEATHER, 0x6E

.equ JI_EID, 0
.equ JI_HC, 4
.equ JI_GM, 8
.equ JI_PREV, 12
.equ JI_MAXP, 16
.equ JI_VIEW, 20
.equ JI_SIM, 24
.equ JI_PAD, 28
.equ JI_SEED, 32
.equ JI_DIMPTR, 40
.equ JI_DIMLEN, 48
.equ JI_SIZE, 56

.section .text

# pp2_check_end(rdi=reader) -> eax 1 if no bytes remain
.type pp2_check_end, @function
pp2_check_end:
    call    packet_reader_remaining
    test    rax, rax
    sete    al
    movzx   eax, al
    ret

# pp2_w_f64(rdi=writer, xmm0=double) -> eax ok
.global pp2_w_f64
.type pp2_w_f64, @function
pp2_w_f64:
    movq    rax, xmm0
    mov     rsi, rax
    jmp     packet_w_be64

# pp2_r_f64(rdi=reader) -> xmm0 double, edx ok
.global pp2_r_f64
.type pp2_r_f64, @function
pp2_r_f64:
    sub     rsp, 8
    call    packet_r_be64
    test    edx, edx
    jz      .Lp2rf_bad
    movq    xmm0, rax
    mov     edx, 1
    add     rsp, 8
    ret
.Lp2rf_bad:
    pxor    xmm0, xmm0
    xor     edx, edx
    add     rsp, 8
    ret

# ===========================================================================
# Join Game
# ===========================================================================
.global pp2_join_build
.type pp2_join_build, @function
pp2_join_build:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 8
    test    rdi, rdi
    jz      .Ljb_fail
    mov     r12, rdi
    # validate
    cmp     dword ptr [r12 + JI_EID], 0
    jl      .Ljb_fail
    cmp     dword ptr [r12 + JI_HC], 1
    ja      .Ljb_fail
    cmp     dword ptr [r12 + JI_GM], 3
    ja      .Ljb_fail
    cmp     dword ptr [r12 + JI_PREV], 3
    ja      .Ljb_fail
    cmp     dword ptr [r12 + JI_MAXP], 255
    ja      .Ljb_fail
    mov     eax, dword ptr [r12 + JI_VIEW]
    cmp     eax, 2
    jb      .Ljb_fail
    cmp     eax, 32
    ja      .Ljb_fail
    mov     eax, dword ptr [r12 + JI_SIM]
    cmp     eax, 1
    jb      .Ljb_fail
    cmp     eax, 32
    ja      .Ljb_fail
    mov     r13, qword ptr [r12 + JI_DIMLEN]
    cmp     r13, 1
    jb      .Ljb_fail
    cmp     r13, 64
    ja      .Ljb_fail
    cmp     qword ptr [r12 + JI_DIMPTR], 0
    je      .Ljb_fail
    mov     edi, 160
    call    packet_writer_create
    test    rax, rax
    jz      .Ljb_fail
    mov     rbx, rax
    mov     rdi, rbx
    mov     esi, P2_JOIN_GAME
    call    packet_w_varint
    test    eax, eax
    jz      .Ljb_fail
    mov     rdi, rbx
    mov     esi, dword ptr [r12 + JI_EID]
    call    packet_w_be32
    test    eax, eax
    jz      .Ljb_fail
    mov     rdi, rbx
    mov     esi, dword ptr [r12 + JI_HC]
    call    packet_w_u8
    test    eax, eax
    jz      .Ljb_fail
    mov     rdi, rbx
    mov     esi, dword ptr [r12 + JI_GM]
    call    packet_w_u8
    test    eax, eax
    jz      .Ljb_fail
    mov     rdi, rbx
    mov     esi, dword ptr [r12 + JI_PREV]
    call    packet_w_u8
    test    eax, eax
    jz      .Ljb_fail
    mov     rdi, rbx
    mov     rsi, qword ptr [r12 + JI_DIMPTR]
    mov     rdx, r13
    call    packet_w_string
    test    eax, eax
    jz      .Ljb_fail
    mov     rdi, rbx
    mov     rsi, qword ptr [r12 + JI_SEED]
    call    packet_w_be64
    test    eax, eax
    jz      .Ljb_fail
    mov     rdi, rbx
    mov     esi, dword ptr [r12 + JI_MAXP]
    call    packet_w_u8
    test    eax, eax
    jz      .Ljb_fail
    mov     rdi, rbx
    mov     esi, dword ptr [r12 + JI_VIEW]
    call    packet_w_u8
    test    eax, eax
    jz      .Ljb_fail
    mov     rdi, rbx
    mov     esi, dword ptr [r12 + JI_SIM]
    call    packet_w_u8
    test    eax, eax
    jz      .Ljb_fail
    mov     rax, rbx
    jmp     .Ljb_ret
.Ljb_fail:
    xor     eax, eax
.Ljb_ret:
    add     rsp, 8
    pop     r13
    pop     r12
    pop     rbx
    ret

.global pp2_join_parse
.type pp2_join_parse, @function
# rdi=body, rsi=len, rdx=out48, rcx=dimBuf, r8=dimCap -> eax 1/0
pp2_join_parse:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24
    test    rdi, rdi
    jz      .Ljp_fail
    test    rdx, rdx
    jz      .Ljp_fail
    test    rcx, rcx
    jz      .Ljp_fail
    mov     r12, rdx                # out
    mov     r13, rcx                # dim buf
    mov     r14, r8                 # dim cap
    call    packet_reader_create
    test    rax, rax
    jz      .Ljp_fail
    mov     rbx, rax
    mov     rdi, rbx
    call    packet_r_varint
    test    edx, edx
    jz      .Ljp_fail
    cmp     eax, P2_JOIN_GAME
    jne     .Ljp_fail
    mov     rdi, rbx
    call    packet_r_be32
    test    edx, edx
    jz      .Ljp_fail
    mov     dword ptr [r12 + 0], eax
    mov     rdi, rbx
    call    packet_r_u8
    test    edx, edx
    jz      .Ljp_fail
    cmp     eax, 1
    ja      .Ljp_fail
    mov     dword ptr [r12 + 4], eax
    mov     rdi, rbx
    call    packet_r_u8
    test    edx, edx
    jz      .Ljp_fail
    cmp     eax, 3
    ja      .Ljp_fail
    mov     dword ptr [r12 + 8], eax
    mov     rdi, rbx
    call    packet_r_u8
    test    edx, edx
    jz      .Ljp_fail
    cmp     eax, 3
    ja      .Ljp_fail
    mov     dword ptr [r12 + 12], eax
    # dimension string: cap min(dimCap,64)
    mov     r15, r14
    cmp     r15, 64
    jbe     .Ljp_cap_ok
    mov     r15d, 64
.Ljp_cap_ok:
    mov     rdi, rbx
    mov     rsi, r13
    mov     rdx, r15
    call    packet_r_string
    test    edx, edx
    jz      .Ljp_fail
    cmp     rax, 1
    jb      .Ljp_fail
    cmp     rax, 64
    ja      .Ljp_fail
    mov     dword ptr [r12 + 28], eax
    mov     rdi, rbx
    call    packet_r_be64
    test    edx, edx
    jz      .Ljp_fail
    mov     qword ptr [r12 + 32], rax
    mov     rdi, rbx
    call    packet_r_u8
    test    edx, edx
    jz      .Ljp_fail
    mov     dword ptr [r12 + 16], eax
    mov     rdi, rbx
    call    packet_r_u8
    test    edx, edx
    jz      .Ljp_fail
    cmp     eax, 2
    jb      .Ljp_fail
    cmp     eax, 32
    ja      .Ljp_fail
    mov     dword ptr [r12 + 20], eax
    mov     rdi, rbx
    call    packet_r_u8
    test    edx, edx
    jz      .Ljp_fail
    cmp     eax, 1
    jb      .Ljp_fail
    cmp     eax, 32
    ja      .Ljp_fail
    mov     dword ptr [r12 + 24], eax
    mov     rdi, rbx
    call    pp2_check_end
    jmp     .Ljp_ret
.Ljp_fail:
    xor     eax, eax
.Ljp_ret:
    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ===========================================================================
# Player List Add
# ===========================================================================
.global pp2_player_list_build
.type pp2_player_list_build, @function
# rdi=name, rsi=len, rdx=uuidLo, rcx=uuidHi, r8d=gm, r9d=ping -> Writer*
pp2_player_list_build:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 16
    test    rdi, rdi
    jz      .Lplb_fail
    cmp     rsi, 1
    jb      .Lplb_fail
    cmp     rsi, 16
    ja      .Lplb_fail
    cmp     r8d, 3
    ja      .Lplb_fail
    cmp     r9d, 10000
    ja      .Lplb_fail
    test    r9d, r9d
    js      .Lplb_fail
    mov     r12, rdi
    mov     r13, rsi
    mov     r14, rdx
    mov     r15, rcx
    mov     dword ptr [rsp + 0], r8d
    mov     dword ptr [rsp + 4], r9d
    mov     edi, 128
    call    packet_writer_create
    test    rax, rax
    jz      .Lplb_fail
    mov     rbx, rax
    mov     rdi, rbx
    mov     esi, P2_PLAYER_LIST_ADD
    call    packet_w_varint
    test    eax, eax
    jz      .Lplb_fail
    mov     rdi, rbx
    mov     rsi, r12
    mov     rdx, r13
    call    packet_w_string
    test    eax, eax
    jz      .Lplb_fail
    mov     rdi, rbx
    mov     rsi, r14
    call    packet_w_be64
    test    eax, eax
    jz      .Lplb_fail
    mov     rdi, rbx
    mov     rsi, r15
    call    packet_w_be64
    test    eax, eax
    jz      .Lplb_fail
    mov     rdi, rbx
    mov     esi, dword ptr [rsp + 0]
    call    packet_w_varint
    test    eax, eax
    jz      .Lplb_fail
    mov     rdi, rbx
    mov     esi, dword ptr [rsp + 4]
    call    packet_w_varint
    test    eax, eax
    jz      .Lplb_fail
    mov     rax, rbx
    jmp     .Lplb_ret
.Lplb_fail:
    xor     eax, eax
.Lplb_ret:
    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global pp2_player_list_parse
.type pp2_player_list_parse, @function
# rdi=body, rsi=len, rdx=nameBuf, rcx=nameCap, r8=out32 -> eax 1/0
pp2_player_list_parse:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24
    test    rdi, rdi
    jz      .Lplp_fail
    test    rdx, rdx
    jz      .Lplp_fail
    test    r8, r8
    jz      .Lplp_fail
    mov     r12, rdx                # name buf
    mov     r13, rcx                # name cap
    mov     r14, r8                 # out
    call    packet_reader_create
    test    rax, rax
    jz      .Lplp_fail
    mov     rbx, rax
    mov     rdi, rbx
    call    packet_r_varint
    test    edx, edx
    jz      .Lplp_fail
    cmp     eax, P2_PLAYER_LIST_ADD
    jne     .Lplp_fail
    # cap to 16 for name
    mov     r15, r13
    cmp     r15, 16
    jbe     .Lplp_cap
    mov     r15d, 16
.Lplp_cap:
    mov     rdi, rbx
    mov     rsi, r12
    mov     rdx, r15
    call    packet_r_string
    test    edx, edx
    jz      .Lplp_fail
    cmp     rax, 1
    jb      .Lplp_fail
    cmp     rax, 16
    ja      .Lplp_fail
    mov     dword ptr [r14 + 0], eax
    mov     rdi, rbx
    call    packet_r_be64
    test    edx, edx
    jz      .Lplp_fail
    mov     qword ptr [r14 + 16], rax
    mov     rdi, rbx
    call    packet_r_be64
    test    edx, edx
    jz      .Lplp_fail
    mov     qword ptr [r14 + 24], rax
    mov     rdi, rbx
    call    packet_r_varint
    test    edx, edx
    jz      .Lplp_fail
    cmp     eax, 3
    ja      .Lplp_fail
    mov     dword ptr [r14 + 4], eax
    mov     rdi, rbx
    call    packet_r_varint
    test    edx, edx
    jz      .Lplp_fail
    cmp     eax, 10000
    ja      .Lplp_fail
    test    eax, eax
    js      .Lplp_fail
    mov     dword ptr [r14 + 8], eax
    mov     rdi, rbx
    call    pp2_check_end
    jmp     .Lplp_ret
.Lplp_fail:
    xor     eax, eax
.Lplp_ret:
    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ===========================================================================
# Spawn Entity
# ===========================================================================
.global pp2_spawn_entity_build
.type pp2_spawn_entity_build, @function
# rdi=eid, rsi=type, rdx=lo, rcx=hi, xmm0..xmm4 -> Writer*
pp2_spawn_entity_build:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 48
    test    edi, edi
    js      .Lseb_fail
    cmp     rsi, 63
    ja      .Lseb_fail
    test    rsi, rsi
    js      .Lseb_fail
    mov     r12d, edi
    mov     r13d, esi
    mov     r14, rdx
    mov     r15, rcx
    movsd   qword ptr [rsp + 0], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    movsd   qword ptr [rsp + 16], xmm2
    movsd   qword ptr [rsp + 24], xmm3
    movsd   qword ptr [rsp + 32], xmm4
    mov     edi, 128
    call    packet_writer_create
    test    rax, rax
    jz      .Lseb_fail
    mov     rbx, rax
    mov     rdi, rbx
    mov     esi, P2_SPAWN_ENTITY
    call    packet_w_varint
    test    eax, eax
    jz      .Lseb_fail
    mov     rdi, rbx
    mov     esi, r12d
    call    packet_w_varint
    test    eax, eax
    jz      .Lseb_fail
    mov     rdi, rbx
    mov     esi, r13d
    call    packet_w_varint
    test    eax, eax
    jz      .Lseb_fail
    mov     rdi, rbx
    mov     rsi, r14
    call    packet_w_be64
    test    eax, eax
    jz      .Lseb_fail
    mov     rdi, rbx
    mov     rsi, r15
    call    packet_w_be64
    test    eax, eax
    jz      .Lseb_fail
    mov     rdi, rbx
    movsd   xmm0, qword ptr [rsp + 0]
    call    pp2_w_f64
    test    eax, eax
    jz      .Lseb_fail
    mov     rdi, rbx
    movsd   xmm0, qword ptr [rsp + 8]
    call    pp2_w_f64
    test    eax, eax
    jz      .Lseb_fail
    mov     rdi, rbx
    movsd   xmm0, qword ptr [rsp + 16]
    call    pp2_w_f64
    test    eax, eax
    jz      .Lseb_fail
    mov     rdi, rbx
    movsd   xmm0, qword ptr [rsp + 24]
    call    pp_w_f32
    test    eax, eax
    jz      .Lseb_fail
    mov     rdi, rbx
    movsd   xmm0, qword ptr [rsp + 32]
    call    pp_w_f32
    test    eax, eax
    jz      .Lseb_fail
    mov     rax, rbx
    jmp     .Lseb_ret
.Lseb_fail:
    xor     eax, eax
.Lseb_ret:
    add     rsp, 48
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global pp2_spawn_entity_parse
.type pp2_spawn_entity_parse, @function
# rdi=body, rsi=len, rdx=out64 -> eax 1/0
pp2_spawn_entity_parse:
    push    rbx
    push    r12
    sub     rsp, 8
    test    rdi, rdi
    jz      .Lsep_fail
    test    rdx, rdx
    jz      .Lsep_fail
    mov     r12, rdx
    call    packet_reader_create
    test    rax, rax
    jz      .Lsep_fail
    mov     rbx, rax
    mov     rdi, rbx
    call    packet_r_varint
    test    edx, edx
    jz      .Lsep_fail
    cmp     eax, P2_SPAWN_ENTITY
    jne     .Lsep_fail
    mov     rdi, rbx
    call    packet_r_varint
    test    edx, edx
    jz      .Lsep_fail
    test    eax, eax
    js      .Lsep_fail
    mov     dword ptr [r12 + 0], eax
    mov     rdi, rbx
    call    packet_r_varint
    test    edx, edx
    jz      .Lsep_fail
    cmp     eax, 63
    ja      .Lsep_fail
    test    eax, eax
    js      .Lsep_fail
    mov     dword ptr [r12 + 4], eax
    mov     rdi, rbx
    call    packet_r_be64
    test    edx, edx
    jz      .Lsep_fail
    mov     qword ptr [r12 + 8], rax
    mov     rdi, rbx
    call    packet_r_be64
    test    edx, edx
    jz      .Lsep_fail
    mov     qword ptr [r12 + 16], rax
    mov     rdi, rbx
    call    pp2_r_f64
    test    edx, edx
    jz      .Lsep_fail
    movsd   qword ptr [r12 + 24], xmm0
    mov     rdi, rbx
    call    pp2_r_f64
    test    edx, edx
    jz      .Lsep_fail
    movsd   qword ptr [r12 + 32], xmm0
    mov     rdi, rbx
    call    pp2_r_f64
    test    edx, edx
    jz      .Lsep_fail
    movsd   qword ptr [r12 + 40], xmm0
    mov     rdi, rbx
    call    pp_r_f32
    test    edx, edx
    jz      .Lsep_fail
    movsd   qword ptr [r12 + 48], xmm0
    mov     rdi, rbx
    call    pp_r_f32
    test    edx, edx
    jz      .Lsep_fail
    movsd   qword ptr [r12 + 56], xmm0
    mov     rdi, rbx
    call    pp2_check_end
    jmp     .Lsep_ret
.Lsep_fail:
    xor     eax, eax
.Lsep_ret:
    add     rsp, 8
    pop     r12
    pop     rbx
    ret

# ===========================================================================
# Destroy Entities
# ===========================================================================
.global pp2_destroy_entities_build
.type pp2_destroy_entities_build, @function
# rdi=ids ptr dwords, esi=count -> Writer*
pp2_destroy_entities_build:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    mov     r12, rdi
    mov     r13d, esi
    cmp     r13d, 0
    jl      .Ldeb_fail
    cmp     r13d, 255
    ja      .Ldeb_fail
    test    r13d, r13d
    jz      .Ldeb_ok_ptr
    test    r12, r12
    jz      .Ldeb_fail
.Ldeb_ok_ptr:
    # validate ids
    xor     ecx, ecx
.Ldeb_val:
    cmp     ecx, r13d
    jge     .Ldeb_val_done
    cmp     dword ptr [r12 + rcx*4], 0
    jl      .Ldeb_fail
    inc     ecx
    jmp     .Ldeb_val
.Ldeb_val_done:
    mov     edi, 64
    call    packet_writer_create
    test    rax, rax
    jz      .Ldeb_fail
    mov     rbx, rax
    mov     rdi, rbx
    mov     esi, P2_DESTROY_ENTITIES
    call    packet_w_varint
    test    eax, eax
    jz      .Ldeb_fail
    mov     rdi, rbx
    mov     esi, r13d
    call    packet_w_varint
    test    eax, eax
    jz      .Ldeb_fail
    xor     ebp, ebp
.Ldeb_loop:
    cmp     ebp, r13d
    jge     .Ldeb_done
    mov     rdi, rbx
    mov     esi, dword ptr [r12 + rbp*4]
    call    packet_w_varint
    test    eax, eax
    jz      .Ldeb_fail
    inc     ebp
    jmp     .Ldeb_loop
.Ldeb_done:
    mov     rax, rbx
    jmp     .Ldeb_ret
.Ldeb_fail:
    xor     eax, eax
.Ldeb_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global pp2_destroy_entities_parse
.type pp2_destroy_entities_parse, @function
# rdi=body, rsi=len, rdx=out dwords, ecx=cap -> eax count or -1
pp2_destroy_entities_parse:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    mov     r12, rdx
    mov     r13d, ecx
    test    rdi, rdi
    jz      .Ldep_fail
    call    packet_reader_create
    test    rax, rax
    jz      .Ldep_fail
    mov     rbx, rax
    mov     rdi, rbx
    call    packet_r_varint
    test    edx, edx
    jz      .Ldep_fail
    cmp     eax, P2_DESTROY_ENTITIES
    jne     .Ldep_fail
    mov     rdi, rbx
    call    packet_r_varint
    test    edx, edx
    jz      .Ldep_fail
    test    eax, eax
    js      .Ldep_fail
    cmp     eax, 255
    ja      .Ldep_fail
    cmp     eax, r13d
    ja      .Ldep_fail
    test    eax, eax
    jnz     .Ldep_needbuf
    test    r12, r12
    jz      .Ldep_zero
.Ldep_needbuf:
    test    r12, r12
    jz      .Ldep_fail
.Ldep_zero:
    mov     r14d, eax
    xor     r15d, r15d
.Ldep_loop:
    cmp     r15d, r14d
    jge     .Ldep_end
    mov     rdi, rbx
    call    packet_r_varint
    test    edx, edx
    jz      .Ldep_fail
    test    eax, eax
    js      .Ldep_fail
    mov     dword ptr [r12 + r15*4], eax
    inc     r15d
    jmp     .Ldep_loop
.Ldep_end:
    mov     rdi, rbx
    call    pp2_check_end
    test    eax, eax
    jz      .Ldep_fail
    mov     eax, r14d
    jmp     .Ldep_ret
.Ldep_fail:
    mov     eax, -1
.Ldep_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ===========================================================================
# Update Health
# ===========================================================================
.global pp2_update_health_build
.type pp2_update_health_build, @function
# rdi=food, xmm0=health, xmm1=saturation -> Writer*
pp2_update_health_build:
    push    rbx
    push    r12
    sub     rsp, 24
    test    edi, edi
    js      .Luhb_fail
    cmp     edi, 20
    ja      .Luhb_fail
    mov     r12d, edi
    # NaN / range health 0..1024
    ucomisd xmm0, xmm0
    jp      .Luhb_fail
    pxor    xmm2, xmm2
    ucomisd xmm0, xmm2
    jb      .Luhb_fail
    ucomisd xmm0, qword ptr [rip + .Lp2_1024]
    ja      .Luhb_fail
    ucomisd xmm1, xmm1
    jp      .Luhb_fail
    ucomisd xmm1, xmm2
    jb      .Luhb_fail
    ucomisd xmm1, qword ptr [rip + .Lp2_20]
    ja      .Luhb_fail
    movsd   qword ptr [rsp + 0], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    mov     edi, 48
    call    packet_writer_create
    test    rax, rax
    jz      .Luhb_fail
    mov     rbx, rax
    mov     rdi, rbx
    mov     esi, P2_UPDATE_HEALTH
    call    packet_w_varint
    test    eax, eax
    jz      .Luhb_fail
    mov     rdi, rbx
    movsd   xmm0, qword ptr [rsp + 0]
    call    pp_w_f32
    test    eax, eax
    jz      .Luhb_fail
    mov     rdi, rbx
    mov     esi, r12d
    call    packet_w_varint
    test    eax, eax
    jz      .Luhb_fail
    mov     rdi, rbx
    movsd   xmm0, qword ptr [rsp + 8]
    call    pp_w_f32
    test    eax, eax
    jz      .Luhb_fail
    mov     rax, rbx
    jmp     .Luhb_ret
.Luhb_fail:
    xor     eax, eax
.Luhb_ret:
    add     rsp, 24
    pop     r12
    pop     rbx
    ret

.align 8
.Lp2_20:   .double 20.0
.Lp2_1024: .double 1024.0

.global pp2_update_health_parse
.type pp2_update_health_parse, @function
# rdi=body, rsi=len, rdx=out24 -> eax 1/0
pp2_update_health_parse:
    push    rbx
    push    r12
    sub     rsp, 24
    test    rdi, rdi
    jz      .Luhp_fail
    test    rdx, rdx
    jz      .Luhp_fail
    mov     r12, rdx
    call    packet_reader_create
    test    rax, rax
    jz      .Luhp_fail
    mov     rbx, rax
    mov     rdi, rbx
    call    packet_r_varint
    test    edx, edx
    jz      .Luhp_fail
    cmp     eax, P2_UPDATE_HEALTH
    jne     .Luhp_fail
    mov     rdi, rbx
    call    pp_r_f32
    test    edx, edx
    jz      .Luhp_fail
    pxor    xmm2, xmm2
    ucomisd xmm0, xmm2
    jb      .Luhp_fail
    movsd   qword ptr [rsp + 0], xmm0
    mov     rdi, rbx
    call    packet_r_varint
    test    edx, edx
    jz      .Luhp_fail
    test    eax, eax
    js      .Luhp_fail
    cmp     eax, 20
    ja      .Luhp_fail
    mov     dword ptr [r12 + 8], eax
    mov     rdi, rbx
    call    pp_r_f32
    test    edx, edx
    jz      .Luhp_fail
    pxor    xmm2, xmm2
    ucomisd xmm0, xmm2
    jb      .Luhp_fail
    ucomisd xmm0, qword ptr [rip + .Lp2_20]
    ja      .Luhp_fail
    movsd   xmm2, qword ptr [rsp + 0]
    movsd   qword ptr [r12 + 0], xmm2
    movsd   qword ptr [r12 + 16], xmm0
    mov     rdi, rbx
    call    pp2_check_end
    jmp     .Luhp_ret
.Luhp_fail:
    xor     eax, eax
.Luhp_ret:
    add     rsp, 24
    pop     r12
    pop     rbx
    ret

# ===========================================================================
# Set Weather
# ===========================================================================
.global pp2_set_weather_build
.type pp2_set_weather_build, @function
# edi=state, esi=duration, edx=lightning -> Writer*
pp2_set_weather_build:
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     r12d, edi
    mov     r13d, esi
    mov     r14d, edx
    cmp     r12d, 2
    ja      .Lswb_fail
    cmp     r13d, 1
    jb      .Lswb_fail
    cmp     r13d, 65535
    ja      .Lswb_fail
    cmp     r14d, 1
    ja      .Lswb_fail
    mov     edi, 40
    call    packet_writer_create
    test    rax, rax
    jz      .Lswb_fail
    mov     rbx, rax
    mov     rdi, rbx
    mov     esi, P2_SET_WEATHER
    call    packet_w_varint
    test    eax, eax
    jz      .Lswb_fail
    mov     rdi, rbx
    mov     esi, r12d
    call    packet_w_u8
    test    eax, eax
    jz      .Lswb_fail
    mov     rdi, rbx
    mov     esi, r13d
    call    packet_w_u16
    test    eax, eax
    jz      .Lswb_fail
    mov     rdi, rbx
    mov     esi, r14d
    call    packet_w_u8
    test    eax, eax
    jz      .Lswb_fail
    mov     rax, rbx
    jmp     .Lswb_ret
.Lswb_fail:
    xor     eax, eax
.Lswb_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global pp2_set_weather_parse
.type pp2_set_weather_parse, @function
# rdi=body, rsi=len, rdx=out16 -> eax 1/0
pp2_set_weather_parse:
    push    rbx
    push    r12
    sub     rsp, 8
    test    rdi, rdi
    jz      .Lswp_fail
    test    rdx, rdx
    jz      .Lswp_fail
    mov     r12, rdx
    call    packet_reader_create
    test    rax, rax
    jz      .Lswp_fail
    mov     rbx, rax
    mov     rdi, rbx
    call    packet_r_varint
    test    edx, edx
    jz      .Lswp_fail
    cmp     eax, P2_SET_WEATHER
    jne     .Lswp_fail
    mov     rdi, rbx
    call    packet_r_u8
    test    edx, edx
    jz      .Lswp_fail
    cmp     eax, 2
    ja      .Lswp_fail
    mov     dword ptr [r12 + 0], eax
    mov     rdi, rbx
    call    packet_r_u16
    test    edx, edx
    jz      .Lswp_fail
    cmp     eax, 1
    jb      .Lswp_fail
    test    eax, eax
    jz      .Lswp_fail
    mov     dword ptr [r12 + 4], eax
    mov     rdi, rbx
    call    packet_r_u8
    test    edx, edx
    jz      .Lswp_fail
    cmp     eax, 1
    ja      .Lswp_fail
    mov     dword ptr [r12 + 8], eax
    mov     rdi, rbx
    call    pp2_check_end
    jmp     .Lswp_ret
.Lswp_fail:
    xor     eax, eax
.Lswp_ret:
    add     rsp, 8
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
