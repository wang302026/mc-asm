.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 12 - Integrated server state (world + players + rules + packets)
#
# ServerState (96 bytes, arena):
#   +0  qword World*
#   +8  qword Player** array
#   +16 dword playerCount   +20 dword playerCap
#   +24 qword GameRules*
#   +32 qword Scoreboard*
#   +40 qword WorldBorder*
#   +48 qword BlockBehaviourTable*
#   +56 qword BiomeRegistry*
#   +64 qword WorldGenerator*
#   +72 dword tickCount     +76 dword running (0/1)
#   +80 qword nextPlayerId
#   +88 qword motd cstr
#
# API:
#   server_create(rdi=seed) -> rax ServerState* or 0
#   server_get_world(rdi) -> rax
#   server_get_gamerules(rdi) -> rax
#   server_get_scoreboard(rdi) -> rax
#   server_get_border(rdi) -> rax
#   server_get_blocks(rdi) -> rax
#   server_get_biomes(rdi) -> rax
#   server_get_generator(rdi) -> rax
#   server_player_count(rdi) -> eax
#   server_player_at(rdi, esi=index) -> rax Player* or 0
#   server_find_player_index(rdi, esi=playerId) -> eax index or -1
#   server_get_player(rdi, esi=playerId) -> rax Player* or 0
#   server_add_player(rdi=server, xmm0=x, xmm1=y, xmm2=z) -> eax playerId or -1
#   server_remove_player(rdi=server, esi=playerId) -> eax 1/0
#   server_tick(rdi) -> eax tickCount or -1
#   server_run_ticks(rdi, esi=ticks) -> eax tickCount or -1
#   server_set_running(rdi, esi) -> eax 1/0
#   server_is_running(rdi) -> eax 0/1
#   server_tick_count(rdi) -> eax
#   server_set_motd(rdi, rsi=str) -> eax 1/0
#   server_get_motd(rdi) -> rax cstr or 0
#   server_build_chunk_packet(rdi=server, esi=cx, edx=cz) -> rax Writer* or 0
#       (generates the chunk on demand, returns unframed chunk_data body)
#   server_handle_play_packet(rdi=server, esi=playerId, rdx=body, rcx=len)
#       -> eax handled serverbound packet id, or -1 unknown/bad
#       handles: keep_alive 0x1B, move_player_pos 0x1D, chat 0x07
# ---------------------------------------------------------------------------

.equ SV_WORLD, 0
.equ SV_PLAYERS, 8
.equ SV_PCOUNT, 16
.equ SV_PCAP, 20
.equ SV_RULES, 24
.equ SV_SCOREBOARD, 32
.equ SV_BORDER, 40
.equ SV_BLOCKS, 48
.equ SV_BIOMES, 56
.equ SV_GEN, 64
.equ SV_TICKS, 72
.equ SV_RUNNING, 76
.equ SV_NEXTID, 80
.equ SV_MOTD, 88
.equ SV_SIZE, 96
.equ SV_INIT_PC, 8

.equ PL_ENTITY, 0
.equ PL_X, 64
.equ PL_Y, 72
.equ PL_Z, 80
.equ PL_ON_GROUND, 96

.equ PP_SB_KEEP_ALIVE, 0x1B
.equ PP_SB_MOVE_PLAYER_POS, 0x1D
.equ PP_SB_CHAT, 0x07

.section .rodata
sv_default_motd: .asciz "A Minecraft Server (mc-asm pure x86-64 assembly)"

.section .text

.global server_create
.type server_create, @function
server_create:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24
    mov     r12, rdi                # seed
    mov     edi, SV_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lsvc_fail
    mov     rbx, rax
    mov     rdi, rax
    xor     esi, esi
    mov     edx, SV_SIZE
    call    rt_memset
    mov     rdi, r12
    call    world_create
    test    rax, rax
    jz      .Lsvc_fail
    mov     qword ptr [rbx + SV_WORLD], rax
    call    gr_create
    test    rax, rax
    jz      .Lsvc_fail
    mov     r13, rax
    mov     rdi, r13
    call    gr_register_defaults
    test    eax, eax
    js      .Lsvc_fail
    mov     qword ptr [rbx + SV_RULES], r13
    call    sb_create
    test    rax, rax
    jz      .Lsvc_fail
    mov     qword ptr [rbx + SV_SCOREBOARD], rax
    pxor    xmm0, xmm0
    pxor    xmm1, xmm1
    call    wb_create
    test    rax, rax
    jz      .Lsvc_fail
    mov     qword ptr [rbx + SV_BORDER], rax
    call    bb_builtin_table
    test    rax, rax
    jz      .Lsvc_fail
    mov     qword ptr [rbx + SV_BLOCKS], rax
    call    biome_registry_default
    test    rax, rax
    jz      .Lsvc_fail
    mov     qword ptr [rbx + SV_BIOMES], rax
    mov     rdi, qword ptr [rbx + SV_WORLD]
    mov     rsi, rax                # biomes
    mov     rdx, qword ptr [rbx + SV_BLOCKS]
    mov     rcx, r12
    call    gen_create
    test    rax, rax
    jz      .Lsvc_fail
    mov     qword ptr [rbx + SV_GEN], rax
    mov     edi, SV_INIT_PC * 8
    call    rt_alloc
    test    rax, rax
    jz      .Lsvc_fail
    mov     qword ptr [rbx + SV_PLAYERS], rax
    mov     dword ptr [rbx + SV_PCAP], SV_INIT_PC
    mov     qword ptr [rbx + SV_NEXTID], 1
    mov     dword ptr [rbx + SV_RUNNING], 1
    lea     rax, [rip + sv_default_motd]
    mov     qword ptr [rbx + SV_MOTD], rax
    mov     rax, rbx
    jmp     .Lsvc_ret
.Lsvc_fail:
    xor     eax, eax
.Lsvc_ret:
    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.macro SV_GET_PTR name, off
.global \name
.type \name, @function
\name:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsvgp_end_\@
    mov     rax, qword ptr [rdi + \off]
.Lsvgp_end_\@:
    ret
.endm

SV_GET_PTR server_get_world, SV_WORLD
SV_GET_PTR server_get_gamerules, SV_RULES
SV_GET_PTR server_get_scoreboard, SV_SCOREBOARD
SV_GET_PTR server_get_border, SV_BORDER
SV_GET_PTR server_get_blocks, SV_BLOCKS
SV_GET_PTR server_get_biomes, SV_BIOMES
SV_GET_PTR server_get_generator, SV_GEN
SV_GET_PTR server_get_motd, SV_MOTD

.global server_player_count
.type server_player_count, @function
server_player_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsvpc_ret
    mov     eax, dword ptr [rdi + SV_PCOUNT]
.Lsvpc_ret:
    ret

.global server_tick_count
.type server_tick_count, @function
server_tick_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsvtc_ret
    mov     eax, dword ptr [rdi + SV_TICKS]
.Lsvtc_ret:
    ret

.global server_player_at
.type server_player_at, @function
server_player_at:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsvpa_ret
    test    esi, esi
    js      .Lsvpa_ret
    cmp     esi, dword ptr [rdi + SV_PCOUNT]
    jae     .Lsvpa_ret
    mov     rax, qword ptr [rdi + SV_PLAYERS]
    mov     rax, qword ptr [rax + rsi*8]
.Lsvpa_ret:
    ret

.global server_find_player_index
.type server_find_player_index, @function
server_find_player_index:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lsvfpi_ret
    mov     r8, qword ptr [rdi + SV_PLAYERS]
    mov     ecx, dword ptr [rdi + SV_PCOUNT]
    xor     r9d, r9d
.Lsvfpi_loop:
    cmp     r9d, ecx
    jae     .Lsvfpi_none
    mov     rax, qword ptr [r8 + r9*8]
    test    rax, rax
    jz      .Lsvfpi_next
    cmp     dword ptr [rax + 136], esi     # PL_ID == 136
    je      .Lsvfpi_found
.Lsvfpi_next:
    inc     r9d
    jmp     .Lsvfpi_loop
.Lsvfpi_found:
    mov     eax, r9d
    jmp     .Lsvfpi_ret
.Lsvfpi_none:
    mov     eax, -1
.Lsvfpi_ret:
    ret

.global server_get_player
.type server_get_player, @function
server_get_player:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsvgp_ret
    push    rbx
    mov     rbx, rdi
    call    server_find_player_index
    test    eax, eax
    js      .Lsvgp_miss
    mov     ecx, eax
    mov     rax, qword ptr [rbx + SV_PLAYERS]
    mov     rax, qword ptr [rax + rcx*8]
    pop     rbx
    ret
.Lsvgp_miss:
    xor     eax, eax
    pop     rbx
.Lsvgp_ret:
    ret

.global server_add_player
.type server_add_player, @function
server_add_player:
    # rdi=server, xmm0=x, xmm1=y, xmm2=z -> eax playerId or -1
    test    rdi, rdi
    jz      .Lsvap_fail
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 40
    mov     rbx, rdi
    movsd   qword ptr [rsp + 0], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    movsd   qword ptr [rsp + 16], xmm2
    mov     r12, qword ptr [rbx + SV_NEXTID]
    mov     qword ptr [rsp + 24], r12
    # id must fit in 32-bit signed for player_create
    inc     r12
    mov     qword ptr [rbx + SV_NEXTID], r12
    mov     edi, dword ptr [rsp + 24]
    mov     esi, 1                  # entity type 1 = player placeholder
    mov     rdx, qword ptr [rsp + 24]      # uuidLo
    mov     rcx, qword ptr [rbx + SV_WORLD]
    xor     rcx, qword ptr [rsp + 24]      # uuidHi mixes world pointer
    movsd   xmm0, qword ptr [rsp + 0]
    movsd   xmm1, qword ptr [rsp + 8]
    movsd   xmm2, qword ptr [rsp + 16]
    call    player_create
    test    rax, rax
    jz      .Lsvap_fail_pop
    mov     r13, rax
    # grow player array?
    mov     eax, dword ptr [rbx + SV_PCOUNT]
    cmp     eax, dword ptr [rbx + SV_PCAP]
    jb      .Lsvap_append
    mov     r14d, dword ptr [rbx + SV_PCAP]
    shl     r14d, 1
    mov     edi, r14d
    shl     rdi, 3
    call    rt_alloc
    test    rax, rax
    jz      .Lsvap_fail_pop
    mov     rdi, rax
    mov     rsi, qword ptr [rbx + SV_PLAYERS]
    mov     edx, dword ptr [rbx + SV_PCOUNT]
    shl     rdx, 3
    mov     r15, rax
    call    rt_memcpy
    mov     qword ptr [rbx + SV_PLAYERS], r15
    mov     dword ptr [rbx + SV_PCAP], r14d
.Lsvap_append:
    mov     eax, dword ptr [rbx + SV_PCOUNT]
    mov     rcx, qword ptr [rbx + SV_PLAYERS]
    mov     qword ptr [rcx + rax*8], r13
    inc     eax
    mov     dword ptr [rbx + SV_PCOUNT], eax
    mov     eax, dword ptr [rsp + 24]
    jmp     .Lsvap_ret
.Lsvap_fail_pop:
    mov     eax, -1
.Lsvap_ret:
    add     rsp, 40
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lsvap_fail:
    mov     eax, -1
    ret

.global server_remove_player
.type server_remove_player, @function
server_remove_player:
    # rdi=server, esi=playerId -> eax 1/0
    test    rdi, rdi
    jz      .Lsvrp_fail
    push    rbx
    mov     rbx, rdi
    call    server_find_player_index
    test    eax, eax
    js      .Lsvrp_pop_fail
    mov     ecx, eax
    mov     edx, dword ptr [rbx + SV_PCOUNT]
    dec     edx
    cmp     ecx, edx
    je      .Lsvrp_dec
    mov     rax, qword ptr [rbx + SV_PLAYERS]
    mov     r8, qword ptr [rax + rdx*8]
    mov     qword ptr [rax + rcx*8], r8
.Lsvrp_dec:
    dec     dword ptr [rbx + SV_PCOUNT]
    mov     eax, 1
    pop     rbx
    ret
.Lsvrp_pop_fail:
    xor     eax, eax
    pop     rbx
    ret
.Lsvrp_fail:
    xor     eax, eax
    ret

.global server_set_running
.type server_set_running, @function
server_set_running:
    test    rdi, rdi
    jz      .Lsvsr_fail
    xor     eax, eax
    test    esi, esi
    setne   al
    mov     dword ptr [rdi + SV_RUNNING], eax
    mov     eax, 1
    ret
.Lsvsr_fail:
    xor     eax, eax
    ret

.global server_is_running
.type server_is_running, @function
server_is_running:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsvir_ret
    mov     eax, dword ptr [rdi + SV_RUNNING]
    and     eax, 1
.Lsvir_ret:
    ret

.global server_set_motd
.type server_set_motd, @function
server_set_motd:
    test    rdi, rdi
    jz      .Lsvsm_fail
    test    rsi, rsi
    jz      .Lsvsm_fail
    mov     qword ptr [rdi + SV_MOTD], rsi
    mov     eax, 1
    ret
.Lsvsm_fail:
    xor     eax, eax
    ret

.global server_tick
.type server_tick, @function
server_tick:
    # rdi=server -> eax new tickCount or -1
    test    rdi, rdi
    jz      .Lsvt_bad
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    cmp     dword ptr [rbx + SV_RUNNING], 0
    je      .Lsvt_bad_pop
    xor     r12d, r12d
.Lsvt_player_loop:
    cmp     r12d, dword ptr [rbx + SV_PCOUNT]
    jae     .Lsvt_world
    mov     rax, qword ptr [rbx + SV_PLAYERS]
    mov     rdi, qword ptr [rax + r12*8]
    test    rdi, rdi
    jz      .Lsvt_player_next
    call    player_tick
.Lsvt_player_next:
    inc     r12d
    jmp     .Lsvt_player_loop
.Lsvt_world:
    mov     rdi, qword ptr [rbx + SV_WORLD]
    mov     esi, 1
    call    world_tick
    inc     dword ptr [rbx + SV_TICKS]
    mov     eax, dword ptr [rbx + SV_TICKS]
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lsvt_bad_pop:
    mov     eax, -1
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lsvt_bad:
    mov     eax, -1
    ret

.global server_run_ticks
.type server_run_ticks, @function
server_run_ticks:
    # rdi=server, esi=ticks -> eax tickCount or -1
    test    rdi, rdi
    jz      .Lsvrt_bad
    test    esi, esi
    js      .Lsvrt_bad
    push    rbx
    push    r12
    sub     rsp, 8
    mov     rbx, rdi
    mov     r12d, esi
.Lsvrt_loop:
    test    r12d, r12d
    jz      .Lsvrt_done
    mov     rdi, rbx
    call    server_tick
    test    eax, eax
    js      .Lsvrt_pop_bad
    dec     r12d
    jmp     .Lsvrt_loop
.Lsvrt_done:
    mov     eax, dword ptr [rbx + SV_TICKS]
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.Lsvrt_pop_bad:
    mov     eax, -1
    add     rsp, 8
    pop     r12
    pop     rbx
    ret
.Lsvrt_bad:
    mov     eax, -1
    ret

.global server_build_chunk_packet
.type server_build_chunk_packet, @function
server_build_chunk_packet:
    # rdi=server, esi=cx, edx=cz -> rax Writer* or 0
    test    rdi, rdi
    jz      .Lsvbcp_fail
    push    rbx
    push    r12
    push    r13
    push    r14
    sub     rsp, 24
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     rdi, qword ptr [rbx + SV_WORLD]
    test    rdi, rdi
    jz      .Lsvbcp_fail_pop
    call    world_get_chunk
    test    rax, rax
    jnz     .Lsvbcp_have
    mov     rdi, qword ptr [rbx + SV_WORLD]
    mov     esi, r12d
    mov     edx, r13d
    call    world_get_or_create_chunk
    test    rax, rax
    jz      .Lsvbcp_fail_pop
.Lsvbcp_have:
    mov     r14, rax
    mov     rdi, r14
    call    level_chunk_is_full
    test    eax, eax
    jnz     .Lsvbcp_build
    mov     rdi, qword ptr [rbx + SV_GEN]
    test    rdi, rdi
    jz      .Lsvbcp_build
    mov     esi, r12d
    mov     edx, r13d
    mov     rcx, r14
    call    gen_column
    test    eax, eax
    jz      .Lsvbcp_build
    mov     rdi, r14
    mov     esi, 11
    call    level_chunk_set_status
    mov     rdi, r14
    call    level_chunk_clear_dirty
.Lsvbcp_build:
    mov     rdi, r14
    call    pp_chunk_data_build
    jmp     .Lsvbcp_ret
.Lsvbcp_fail_pop:
    xor     eax, eax
.Lsvbcp_ret:
    add     rsp, 24
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lsvbcp_fail:
    xor     eax, eax
    ret

.global server_handle_play_packet
.type server_handle_play_packet, @function
server_handle_play_packet:
    # rdi=server, esi=playerId, rdx=body, rcx=len -> eax handled id or -1
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 320
    test    rdi, rdi
    jz      .Lsvhp_bad
    test    rdx, rdx
    jz      .Lsvhp_bad
    mov     rbx, rdi
    mov     r12d, esi                # playerId
    mov     r13, rdx                 # body
    mov     r14, rcx                 # len
    mov     rdi, r13
    mov     rsi, r14
    call    pp_packet_id
    test    edx, edx
    jz      .Lsvhp_bad
    mov     r15d, eax                # packet id
    cmp     eax, PP_SB_KEEP_ALIVE
    je      .Lsvhp_keepalive
    cmp     eax, PP_SB_MOVE_PLAYER_POS
    je      .Lsvhp_move
    cmp     eax, PP_SB_CHAT
    je      .Lsvhp_chat
    jmp     .Lsvhp_bad
.Lsvhp_keepalive:
    # validate body structurally: id varint + be64 + no trailing bytes
    mov     rdi, r13
    mov     rsi, r14
    call    packet_reader_create
    test    rax, rax
    jz      .Lsvhp_bad
    push    rax
    mov     rdi, rax
    call    packet_r_varint
    pop     rcx
    test    edx, edx
    jz      .Lsvhp_bad
    cmp     eax, PP_SB_KEEP_ALIVE
    jne     .Lsvhp_bad
    push    rcx
    mov     rdi, rcx
    call    packet_r_be64
    pop     rcx
    test    edx, edx
    jz      .Lsvhp_bad
    mov     rdi, rcx
    call    packet_reader_remaining
    test    rax, rax
    jnz     .Lsvhp_bad
    mov     eax, r15d
    jmp     .Lsvhp_ret
.Lsvhp_move:
    # decode into local out32 at rsp+0, apply to player
    mov     rdi, r13
    mov     rsi, r14
    lea     rdx, [rsp + 0]
    call    pp_move_player_parse
    test    eax, eax
    jz      .Lsvhp_bad
    mov     rdi, rbx
    mov     esi, r12d
    call    server_get_player
    test    rax, rax
    jz      .Lsvhp_ok
    mov     rbx, rax                 # player
    # player position fields
    mov     rdi, rbx
    movsd   xmm0, qword ptr [rsp + 0]
    movsd   xmm1, qword ptr [rsp + 8]
    movsd   xmm2, qword ptr [rsp + 16]
    call    player_teleport
    mov     eax, dword ptr [rsp + 24]
    mov     dword ptr [rbx + PL_ON_GROUND], eax
    mov     rdi, qword ptr [rbx + PL_ENTITY]
    test    rdi, rdi
    jz      .Lsvhp_ok
    mov     esi, dword ptr [rsp + 24]
    call    entity_set_on_ground
    jmp     .Lsvhp_ok
.Lsvhp_chat:
    mov     rdi, r13
    mov     rsi, r14
    lea     rdx, [rsp + 0]
    mov     ecx, 256
    call    pp_chat_parse
    test    rax, rax
    js      .Lsvhp_bad
.Lsvhp_ok:
    mov     eax, r15d
    jmp     .Lsvhp_ret
.Lsvhp_bad:
    mov     eax, -1
.Lsvhp_ret:
    add     rsp, 320
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
