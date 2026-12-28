.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 - Player statistics table (32 counters, lookup/serialize)
#
# Stats struct: 128 bytes = 32 unsigned 32-bit counters.
# Indices:
#   0 damage_dealt  1 damage_taken  2 deaths        3 mob_kills
#   4 player_kills  5 blocks_broken 6 blocks_placed 7 items_crafted
#   8 items_used    9 play_ticks    10 walk_cm      11 sprint_cm
#   12 sneak_cm     13 fly_cm       14 fall_cm      15 fish_caught
#   16 animals_bred 17 chest_opened 18 sleep_count  19 net_sent
#   20 net_recv     21 commands_run 22 jumps        23 trades
#   24 raids_won    25 note_played  26 time_since_death 27 time_since_rest
#   28 damage_absorbed 29 cake_slices_eaten 30 armor_pieces 31 drop_count
#
# Serialization (136 bytes):
#   +0  magic "STAT" (0x54415453 little-endian dword)
#   +4  version = 1
#   +8  count = 32
#   +12..139? actually +12 + 32*4 = +140 -> size 140 bytes
#   Wait: header 12 bytes + 128 counters = 140 bytes total.
#
# API:
#   stats_create() -> Stats*
#   stats_get(rdi=s, esi=idx) -> eax
#   stats_set(rdi=s, esi=idx, edx=value) -> eax 1/0
#   stats_add(rdi=s, esi=idx, edx=delta) -> eax new value (clamped >= 0)
#   stats_inc(rdi=s, esi=idx) -> eax new value
#   stats_reset(rdi=s)
#   stats_index_of(rdi=name cstr) -> eax index or -1
#   stats_serialize(rdi=s, rsi=out, edx=cap) -> eax bytes or 0
#   stats_deserialize(rdi=s, rsi=buf, rdx=len) -> eax 1/0
# ---------------------------------------------------------------------------

.equ STATS_COUNT, 32
.equ STATS_SIZE, 128
.equ STATS_SER, 140

.section .rodata
st_magic: .ascii "STAT"
.align 4
st_names:
    .quad st_n0, st_n1, st_n2, st_n3, st_n4, st_n5, st_n6, st_n7
    .quad st_n8, st_n9, st_n10, st_n11, st_n12, st_n13, st_n14, st_n15
    .quad st_n16, st_n17, st_n18, st_n19, st_n20, st_n21, st_n22, st_n23
    .quad st_n24, st_n25, st_n26, st_n27, st_n28, st_n29, st_n30, st_n31
st_n0:  .asciz "damage_dealt"
st_n1:  .asciz "damage_taken"
st_n2:  .asciz "deaths"
st_n3:  .asciz "mob_kills"
st_n4:  .asciz "player_kills"
st_n5:  .asciz "blocks_broken"
st_n6:  .asciz "blocks_placed"
st_n7:  .asciz "items_crafted"
st_n8:  .asciz "items_used"
st_n9:  .asciz "play_ticks"
st_n10: .asciz "walk_cm"
st_n11: .asciz "sprint_cm"
st_n12: .asciz "sneak_cm"
st_n13: .asciz "fly_cm"
st_n14: .asciz "fall_cm"
st_n15: .asciz "fish_caught"
st_n16: .asciz "animals_bred"
st_n17: .asciz "chest_opened"
st_n18: .asciz "sleep_count"
st_n19: .asciz "net_sent"
st_n20: .asciz "net_recv"
st_n21: .asciz "commands_run"
st_n22: .asciz "jumps"
st_n23: .asciz "trades"
st_n24: .asciz "raids_won"
st_n25: .asciz "note_played"
st_n26: .asciz "time_since_death"
st_n27: .asciz "time_since_rest"
st_n28: .asciz "damage_absorbed"
st_n29: .asciz "cake_slices_eaten"
st_n30: .asciz "armor_pieces"
st_n31: .asciz "drop_count"

.section .text

.global stats_create
.type stats_create, @function
stats_create:
    push    rbx
    mov     edi, STATS_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lstc_ret
    mov     rbx, rax
    mov     rdi, rax
    xor     esi, esi
    mov     edx, STATS_SIZE
    call    rt_memset
    mov     rax, rbx
.Lstc_ret:
    pop     rbx
    ret

.global stats_get
.type stats_get, @function
stats_get:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lstg_ret
    cmp     esi, STATS_COUNT
    jae     .Lstg_ret
    mov     eax, dword ptr [rdi + rsi*4]
.Lstg_ret:
    ret

.global stats_set
.type stats_set, @function
stats_set:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsts_ret
    cmp     esi, STATS_COUNT
    jae     .Lsts_ret
    mov     dword ptr [rdi + rsi*4], edx
    mov     eax, 1
.Lsts_ret:
    ret

.global stats_add
.type stats_add, @function
stats_add:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsta_ret
    cmp     esi, STATS_COUNT
    jae     .Lsta_ret
    mov     eax, dword ptr [rdi + rsi*4]
    add     eax, edx
    jns     .Lsta_store
    xor     eax, eax
.Lsta_store:
    mov     dword ptr [rdi + rsi*4], eax
.Lsta_ret:
    ret

.global stats_inc
.type stats_inc, @function
stats_inc:
    mov     edx, 1
    jmp     stats_add

.global stats_reset
.type stats_reset, @function
stats_reset:
    test    rdi, rdi
    jz      .Lstr_ret
    push    rbx
    mov     rbx, rdi
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, STATS_SIZE
    call    rt_memset
    pop     rbx
.Lstr_ret:
    ret

.global stats_index_of
.type stats_index_of, @function
stats_index_of:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    xor     r12d, r12d
    test    rbx, rbx
    jz      .Lstio_fail
.Lstio_loop:
    cmp     r12d, STATS_COUNT
    jae     .Lstio_fail
    mov     rdi, rbx
    lea     rax, [rip + st_names]
    mov     rsi, qword ptr [rax + r12*8]
    call    rt_strcmp
    test    eax, eax
    jz      .Lstio_found
    inc     r12d
    jmp     .Lstio_loop
.Lstio_found:
    mov     eax, r12d
    jmp     .Lstio_ret
.Lstio_fail:
    mov     eax, -1
.Lstio_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# stats_serialize(rdi=s, rsi=out, edx=cap) -> eax bytes or 0
# ---------------------------------------------------------------
.global stats_serialize
.type stats_serialize, @function
stats_serialize:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13d, edx
    test    rbx, rbx
    jz      .Lstsr_fail
    test    r12, r12
    jz      .Lstsr_fail
    cmp     r13d, STATS_SER
    jb      .Lstsr_fail
    mov     dword ptr [r12 + 0], 0x54415453
    mov     dword ptr [r12 + 4], 1
    mov     dword ptr [r12 + 8], STATS_COUNT
    lea     rdi, [r12 + 12]
    mov     rsi, rbx
    mov     edx, STATS_SIZE
    call    rt_memcpy
    mov     eax, STATS_SER
    jmp     .Lstsr_ret
.Lstsr_fail:
    xor     eax, eax
.Lstsr_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# stats_deserialize(rdi=s, rsi=buf, rdx=len) -> eax 1/0
# ---------------------------------------------------------------
.global stats_deserialize
.type stats_deserialize, @function
stats_deserialize:
    push    rbx
    push    r12
    mov     rbx, rdi
    mov     r12, rsi
    test    rbx, rbx
    jz      .Lstds_fail
    test    r12, r12
    jz      .Lstds_fail
    cmp     rdx, STATS_SER
    jb      .Lstds_fail
    cmp     dword ptr [r12 + 0], 0x54415453
    jne     .Lstds_fail
    cmp     dword ptr [r12 + 4], 1
    jne     .Lstds_fail
    cmp     dword ptr [r12 + 8], STATS_COUNT
    jne     .Lstds_fail
    mov     rdi, rbx
    lea     rsi, [r12 + 12]
    mov     edx, STATS_SIZE
    call    rt_memcpy
    mov     eax, 1
    jmp     .Lstds_ret
.Lstds_fail:
    xor     eax, eax
.Lstds_ret:
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
