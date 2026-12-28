.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 14 - Server command tokenizer and executor (vanilla-like subset)
#
# cmd_execute(rdi=server, esi=callerPlayerId, rdx=cmdline_cstr,
#             rcx=outBuf, r8d=outCap) -> eax status (1 ok,0 error), edx msgLen
#
# Supported commands:
#   help
#   list
#   seed
#   time set <day|noon|night|midnight|number>
#   time add <number>
#   time query <daytime|gametime>
#   gamerule [<name> [<value>]]
#   give <playerId> <itemId> [count]
#   tp <playerId> <x> <y> <z>
#   gamemode <0..3|survival|creative|adventure|spectator> [playerId]
#   say <text...>
#   scoreboard objectives list
#   scoreboard objectives add <name> <criterion>
#   scoreboard players get <holder> <objective>
#   scoreboard players set <holder> <objective> <value>
#   scoreboard players add|remove <holder> <objective> <delta>
#   worldborder get
#   worldborder set <size>
#   worldborder center <x> <z>
#   motd <text...>
#   damage <playerId> <amount>
#   stop
#
# Tokenizer: whitespace separated, double quotes group text, \" and \\ are
# escapes. At most 16 tokens, each up to 255 bytes. Output is always
# NUL-terminated when outCap > 0.
# ---------------------------------------------------------------------------

.equ CM_LINE, 0
.equ CM_TOKS, 1024
.equ CM_PTRS, 2048
.equ CM_LENS, 2176
.equ CM_CTX, 2240
.equ CM_STACK, 2272
.equ CM_SCR, 2304
.equ CM_LOC, 2560
.equ CM_FRAME, 2688

.equ L_SERVER, 0
.equ L_PID, 8
.equ L_STAT, 12
.equ L_NTOK, 16
.equ L_A, 24
.equ L_B, 28
.equ L_C, 32
.equ L_D, 36
.equ L_D0, 40
.equ L_D1, 48
.equ L_D2, 56
.equ L_PTR, 64

.equ O_BUF, 0
.equ O_CAP, 8
.equ O_LEN, 16

.section .rodata
.align 8
cm_hundred: .double 100.0
cm_ten:     .double 10.0
cm_negone:  .double -1.0
cm_half:    .double 0.5
cm_one:     .double 1.0

s_help:       .asciz "help"
s_list:       .asciz "list"
s_seed:       .asciz "seed"
s_time:       .asciz "time"
s_gamerule:   .asciz "gamerule"
s_give:       .asciz "give"
s_tp:         .asciz "tp"
s_gamemode:   .asciz "gamemode"
s_say:        .asciz "say"
s_scoreboard: .asciz "scoreboard"
s_worldborder:.asciz "worldborder"
s_motd:       .asciz "motd"
s_damage:     .asciz "damage"
s_stop:       .asciz "stop"
s_set:        .asciz "set"
s_add:        .asciz "add"
s_remove:     .asciz "remove"
s_query:      .asciz "query"
s_get:        .asciz "get"
s_daytime:    .asciz "daytime"
s_gametime:   .asciz "gametime"
s_day:        .asciz "day"
s_noon:       .asciz "noon"
s_night:      .asciz "night"
s_midnight:   .asciz "midnight"
s_sunrise:    .asciz "sunrise"
s_sunset:     .asciz "sunset"
s_survival:   .asciz "survival"
s_creative:   .asciz "creative"
s_adventure:  .asciz "adventure"
s_spectator:  .asciz "spectator"
s_objectives: .asciz "objectives"
s_players:    .asciz "players"
s_center:     .asciz "center"

s_txt_help: .asciz "Commands: help, list, seed, time, gamerule, give, tp, gamemode, say, scoreboard, worldborder, motd, damage, stop"
s_txt_empty: .asciz "Empty command"
s_txt_unknown: .asciz "Unknown command: "
s_txt_errprefix: .asciz "Error: "
s_txt_seed: .asciz "Seed: ["
s_txt_players: .asciz "Players ("
s_txt_colon: .asciz "):"
s_txt_space: .asciz " "
s_txt_equals: .asciz " = "
s_txt_semi: .asciz "; "
s_txt_time_set: .asciz "Set time to "
s_txt_time_add: .asciz "Time advanced to "
s_txt_gametime: .asciz "Gametime: "
s_txt_daytime: .asciz "Daytime: "
s_txt_grules: .asciz "GameRules: "
s_txt_gave: .asciz "Gave "
s_txt_to_player: .asciz " to player "
s_txt_slot: .asciz " (slot "
s_txt_tp: .asciz "Teleported player "
s_txt_to: .asciz " to "
s_txt_gm: .asciz "Game mode of player "
s_txt_gm_set: .asciz " set to "
s_txt_server: .asciz "[Server] "
s_txt_obj_count: .asciz "Objectives: "
s_txt_obj_added: .asciz "Added objective "
s_txt_score_set: .asciz "Set score "
s_txt_score: .asciz "Score "
s_txt_bad_args: .asciz "Invalid arguments for "
s_txt_bad_number: .asciz "Invalid number"
s_txt_bad_player: .asciz "Player not found"
s_txt_bad_item: .asciz "Invalid item id"
s_txt_inv_full: .asciz "Inventory full"
s_txt_bad_rule: .asciz "Unknown gamerule"
s_txt_wb_size: .asciz "World border size: "
s_txt_wb_center: .asciz "World border center: "
s_txt_wb_set: .asciz "World border size set to "
s_txt_wb_cset: .asciz "World border center set to "
s_txt_stop: .asciz "Stopping server"
s_txt_damaged: .asciz "Damaged player "
s_txt_motd: .asciz "MOTD set to "
s_txt_for: .asciz " for "
s_txt_bytes: .asciz " bytes"
s_txt_objs: .asciz "objectives"
s_txt_unknown_sub: .asciz "Unknown subcommand"
s_txt_comma: .asciz ", "
s_txt_closebracket: .asciz "]"

.section .text

# ===========================================================================
# output context helpers
# ===========================================================================

# cmd_out_init(rdi=ctx, rsi=buf, rdx=cap)
.global cmd_out_init
.type cmd_out_init, @function
cmd_out_init:
    mov     qword ptr [rdi + O_BUF], rsi
    mov     qword ptr [rdi + O_CAP], rdx
    mov     qword ptr [rdi + O_LEN], 0
    test    rdx, rdx
    jz      .Lcoi_ret
    mov     byte ptr [rsi], 0
.Lcoi_ret:
    ret

# cmd_out_mem(rdi=ctx, rsi=ptr, rdx=len) -> eax appended bytes
.global cmd_out_mem
.type cmd_out_mem, @function
cmd_out_mem:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rdx
    mov     rax, qword ptr [rbx + O_LEN]
    mov     rcx, qword ptr [rbx + O_CAP]
    test    rcx, rcx
    jz      .Lcom_zero
    dec     rcx
    cmp     rax, rcx
    jae     .Lcom_zero
    sub     rcx, rax               # free
    cmp     r13, rcx
    cmova   r13, rcx
    test    r13, r13
    jz      .Lcom_zero
    mov     rdi, qword ptr [rbx + O_BUF]
    add     rdi, rax
    mov     rsi, r12
    mov     rdx, r13
    call    rt_memcpy
    mov     rax, qword ptr [rbx + O_LEN]
    add     rax, r13
    mov     qword ptr [rbx + O_LEN], rax
    mov     rcx, qword ptr [rbx + O_BUF]
    mov     byte ptr [rcx + rax], 0
    mov     rax, r13
    jmp     .Lcom_ret
.Lcom_zero:
    xor     eax, eax
.Lcom_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

# cmd_out_cstr(rdi=ctx, rsi=cstr) -> eax appended bytes
.global cmd_out_cstr
.type cmd_out_cstr, @function
cmd_out_cstr:
    push    rbx
    push    r12
    mov     rbx, rdi
    mov     r12, rsi
    test    r12, r12
    jz      .Lcoc_zero
    mov     rdi, r12
    call    rt_strlen
    mov     rdi, rbx
    mov     rsi, r12
    mov     rdx, rax
    call    cmd_out_mem
    pop     r12
    pop     rbx
    ret
.Lcoc_zero:
    xor     eax, eax
    pop     r12
    pop     rbx
    ret

# cmd_out_char(rdi=ctx, esi=char) -> eax appended 0/1
.global cmd_out_char
.type cmd_out_char, @function
cmd_out_char:
    sub     rsp, 8
    mov     byte ptr [rsp], sil
    mov     rsi, rsp
    mov     edx, 1
    call    cmd_out_mem
    add     rsp, 8
    ret

# cmd_out_i64(rdi=ctx, rsi=value)
.global cmd_out_i64
.type cmd_out_i64, @function
cmd_out_i64:
    push    rbx
    push    r12
    sub     rsp, 40
    mov     rbx, rdi
    mov     r12, rsi
    test    r12, r12
    jns     .Lcoi64_pos
    mov     rdi, rbx
    mov     esi, '-'
    call    cmd_out_char
    neg     r12
.Lcoi64_pos:
    lea     rcx, [rsp + 32]
    mov     rax, r12
    mov     r8d, 10
.Lcoi64_loop:
    xor     edx, edx
    div     r8
    add     dl, '0'
    dec     rcx
    mov     byte ptr [rcx], dl
    test    rax, rax
    jnz     .Lcoi64_loop
    lea     rdx, [rsp + 32]
    sub     rdx, rcx
    mov     rdi, rbx
    mov     rsi, rcx
    call    cmd_out_mem
    add     rsp, 40
    pop     r12
    pop     rbx
    ret

# cmd_out_i32(rdi=ctx, esi=value)
.global cmd_out_i32
.type cmd_out_i32, @function
cmd_out_i32:
    movsxd  rsi, esi
    jmp     cmd_out_i64

# cmd_out_double(rdi=ctx, xmm0=value) - fixed 2 decimal places
.global cmd_out_double
.type cmd_out_double, @function
cmd_out_double:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 16
    mov     rbx, rdi
    mulsd   xmm0, qword ptr [rip + cm_hundred]
    cvtsd2si rax, xmm0
    test    rax, rax
    jns     .Lcod_pos
    mov     rdi, rbx
    mov     esi, '-'
    call    cmd_out_char
    neg     rax
.Lcod_pos:
    xor     edx, edx
    mov     rcx, 100
    div     rcx
    mov     r12, rax               # integer part
    mov     r13, rdx               # hundredths
    mov     rdi, rbx
    mov     rsi, r12
    call    cmd_out_i64
    mov     rdi, rbx
    mov     esi, '.'
    call    cmd_out_char
    mov     rax, r13
    xor     edx, edx
    mov     ecx, 10
    div     rcx                    # al tens, dl ones
    push    rdx
    add     al, '0'
    movzx   esi, al
    mov     rdi, rbx
    call    cmd_out_char
    pop     rdx
    add     dl, '0'
    movzx   esi, dl
    mov     rdi, rbx
    call    cmd_out_char
    add     rsp, 16
    pop     r13
    pop     r12
    pop     rbx
    ret

# ===========================================================================
# scalar parsers
# ===========================================================================

# cmd_parse_i32(rdi=cstr) -> eax=value, edx=ok
.global cmd_parse_i32
.type cmd_parse_i32, @function
cmd_parse_i32:
    mov     rsi, rdi
    xor     r8d, r8d               # neg flag
    movzx   eax, byte ptr [rsi]
    cmp     al, '-'
    jne     .Lcpi_plus
    mov     r8d, 1
    inc     rsi
    jmp     .Lcpi_digits_start
.Lcpi_plus:
    cmp     al, '+'
    jne     .Lcpi_digits_start
    inc     rsi
.Lcpi_digits_start:
    xor     r9d, r9d               # accum
    xor     ecx, ecx               # digit count
.Lcpi_loop:
    movzx   eax, byte ptr [rsi]
    test    al, al
    jz      .Lcpi_end
    sub     eax, '0'
    cmp     eax, 9
    ja      .Lcpi_bad
    imul    r9d, r9d, 10
    add     r9d, eax
    inc     ecx
    inc     rsi
    jmp     .Lcpi_loop
.Lcpi_end:
    test    ecx, ecx
    jz      .Lcpi_bad
    mov     eax, r9d
    test    r8d, r8d
    jz      .Lcpi_ok
    neg     eax
.Lcpi_ok:
    mov     edx, 1
    ret
.Lcpi_bad:
    xor     eax, eax
    xor     edx, edx
    ret

# cmd_parse_double(rdi=cstr) -> xmm0 value, eax ok (0/1)
.global cmd_parse_double
.type cmd_parse_double, @function
cmd_parse_double:
    mov     rsi, rdi
    xor     r8d, r8d               # neg flag
    movzx   eax, byte ptr [rsi]
    cmp     al, '-'
    jne     .Lcpd_plus
    mov     r8d, 1
    inc     rsi
    jmp     .Lcpd_begin
.Lcpd_plus:
    cmp     al, '+'
    jne     .Lcpd_begin
    inc     rsi
.Lcpd_begin:
    xor     r9d, r9d               # integer accum
    xor     ecx, ecx               # any digit
    xor     r10d, r10d             # saw dot
    xorpd   xmm1, xmm1             # fraction accum (0 when no dot)
.Lcpd_int_loop:
    movzx   eax, byte ptr [rsi]
    test    al, al
    jz      .Lcpd_done
    cmp     al, '.'
    je      .Lcpd_dot
    sub     eax, '0'
    cmp     eax, 9
    ja      .Lcpd_bad
    imul    r9d, r9d, 10
    add     r9d, eax
    inc     ecx
    inc     rsi
    jmp     .Lcpd_int_loop
.Lcpd_dot:
    inc     rsi
    xorpd   xmm1, xmm1             # fraction accum
    xor     ecx, ecx               # any fraction digit
    movsd   xmm5, qword ptr [rip + cm_one]
.Lcpd_frac_loop:
    movzx   eax, byte ptr [rsi]
    test    al, al
    jz      .Lcpd_done
    sub     eax, '0'
    cmp     eax, 9
    ja      .Lcpd_bad
    divsd   xmm5, qword ptr [rip + cm_ten]
    cvtsi2sd xmm6, eax
    mulsd   xmm6, xmm5
    addsd   xmm1, xmm6
    inc     ecx
    inc     rsi
    jmp     .Lcpd_frac_loop
.Lcpd_done:
    test    ecx, ecx
    jz      .Lcpd_bad
    cvtsi2sd xmm0, r9d
    addsd   xmm0, xmm1
    test    r8d, r8d
    jz      .Lcpd_ok
    mulsd   xmm0, qword ptr [rip + cm_negone]
.Lcpd_ok:
    mov     eax, 1
    ret
.Lcpd_bad:
    xorpd   xmm0, xmm0
    xor     eax, eax
    ret

# ===========================================================================
# tokenizer
# ===========================================================================

# cmd_tokenize(rdi=src, rsi=len, rdx=ptrs, rcx=lens, r8=tbuf, r9=tcap)
#   -> eax token count or -1
.global cmd_tokenize
.type cmd_tokenize, @function
cmd_tokenize:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    push    rbp
    sub     rsp, 24
    mov     rbx, rdi               # src
    mov     r12, rsi               # len
    mov     r13, rdx               # ptrs
    mov     r14, rcx               # lens
    mov     r15, r8                # tbuf
    mov     rbp, r9                # tcap
    xor     r10, r10               # i
    xor     r11d, r11d             # count
    mov     qword ptr [rsp+0], 0   # tpos
.Lctok_skip:
    cmp     r10, r12
    jae     .Lctok_done
    movzx   eax, byte ptr [rbx + r10]
    cmp     al, 32
    ja      .Lctok_start
    inc     r10
    jmp     .Lctok_skip
.Lctok_start:
    cmp     r11d, 16
    jae     .Lctok_fail
    mov     rax, qword ptr [rsp+0]
    lea     rdx, [r15 + rax]
    mov     qword ptr [r13 + r11*8], rdx
    mov     qword ptr [rsp+8], rax # start tpos
    movzx   eax, byte ptr [rbx + r10]
    cmp     al, '"'
    jne     .Lctok_plain
    # quoted token
    inc     r10
.Lctok_quote_loop:
    cmp     r10, r12
    jae     .Lctok_fail
    movzx   eax, byte ptr [rbx + r10]
    cmp     al, '"'
    je      .Lctok_quote_end
    cmp     al, '\\'
    jne     .Lctok_quote_char
    inc     r10
    cmp     r10, r12
    jae     .Lctok_fail
    movzx   eax, byte ptr [rbx + r10]
.Lctok_quote_char:
    mov     rcx, qword ptr [rsp+0]
    cmp     rcx, rbp
    jae     .Lctok_fail
    mov     byte ptr [r15 + rcx], al
    inc     rcx
    mov     qword ptr [rsp+0], rcx
    inc     r10
    jmp     .Lctok_quote_loop
.Lctok_quote_end:
    inc     r10
    # optional trailing spaces are skipped next iteration
    jmp     .Lctok_finish
.Lctok_plain:
    cmp     r10, r12
    jae     .Lctok_finish
    movzx   eax, byte ptr [rbx + r10]
    cmp     al, 32
    jbe     .Lctok_finish
    mov     rcx, qword ptr [rsp+0]
    cmp     rcx, rbp
    jae     .Lctok_fail
    mov     byte ptr [r15 + rcx], al
    inc     rcx
    mov     qword ptr [rsp+0], rcx
    inc     r10
    jmp     .Lctok_plain
.Lctok_finish:
    mov     rcx, qword ptr [rsp+0]
    cmp     rcx, rbp
    jae     .Lctok_fail
    mov     byte ptr [r15 + rcx], 0
    inc     rcx
    mov     qword ptr [rsp+0], rcx
    mov     rax, rcx
    dec     rax
    sub     rax, qword ptr [rsp+8]
    mov     dword ptr [r14 + r11*4], eax
    inc     r11d
    jmp     .Lctok_skip
.Lctok_done:
    mov     eax, r11d
    jmp     .Lctok_ret
.Lctok_fail:
    mov     eax, -1
.Lctok_ret:
    add     rsp, 24
    pop     rbp
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ===========================================================================
# cmd_execute
# ===========================================================================

.global cmd_execute
.type cmd_execute, @function
cmd_execute:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, CM_FRAME
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13, rsp
    lea     r15, [r13 + CM_CTX]
    mov     qword ptr [r13 + L_SERVER], rdi
    mov     dword ptr [r13 + L_PID], esi
    mov     qword ptr [r13 + L_PTR], rdx
    mov     rdi, r15
    mov     rsi, rcx
    mov     edx, r8d
    call    cmd_out_init
    test    rbx, rbx
    jz      .Lcm_err_empty
    mov     rsi, qword ptr [r13 + L_PTR]
    test    rsi, rsi
    jz      .Lcm_err_empty
    mov     rdi, rsi
    call    rt_strlen
    cmp     rax, 1020
    jbe     .Lcm_len_ok
    mov     eax, 1020
.Lcm_len_ok:
    push    rax
    mov     rdx, rax
    mov     rdi, r13
    mov     rsi, qword ptr [r13 + L_PTR]
    call    rt_memcpy
    pop     rcx
    mov     byte ptr [r13 + rcx], 0
    # strip whitespace and optional leading '/'
    lea     rsi, [r13]
.Lcm_skip_lead:
    movzx   eax, byte ptr [rsi]
    test    al, al
    jz      .Lcm_err_empty
    cmp     al, 32
    ja      .Lcm_after_lead
    inc     rsi
    jmp     .Lcm_skip_lead
.Lcm_after_lead:
    cmp     al, '/'
    jne     .Lcm_tokenize
    inc     rsi
.Lcm_skip_slash:
    movzx   eax, byte ptr [rsi]
    test    al, al
    jz      .Lcm_err_empty
    cmp     al, 32
    ja      .Lcm_tokenize
    inc     rsi
    jmp     .Lcm_skip_slash
.Lcm_tokenize:
    mov     rdi, rsi
    call    rt_strlen
    mov     rdi, rsi
    mov     rsi, rax
    lea     rdx, [r13 + CM_PTRS]
    lea     rcx, [r13 + CM_LENS]
    lea     r8, [r13 + CM_TOKS]
    mov     r9d, 1024
    call    cmd_tokenize
    mov     r14d, eax
    test    r14d, r14d
    jle     .Lcm_err_empty
    # ---------------- dispatch ----------------
    mov     rdi, qword ptr [r13 + CM_PTRS]
    lea     rsi, [rip + s_help]
    call    rt_strcmp
    test    eax, eax
    jz      .Lcm_do_help
    mov     rdi, qword ptr [r13 + CM_PTRS]
    lea     rsi, [rip + s_list]
    call    rt_strcmp
    test    eax, eax
    jz      .Lcm_do_list
    mov     rdi, qword ptr [r13 + CM_PTRS]
    lea     rsi, [rip + s_seed]
    call    rt_strcmp
    test    eax, eax
    jz      .Lcm_do_seed
    mov     rdi, qword ptr [r13 + CM_PTRS]
    lea     rsi, [rip + s_time]
    call    rt_strcmp
    test    eax, eax
    jz      .Lcm_do_time
    mov     rdi, qword ptr [r13 + CM_PTRS]
    lea     rsi, [rip + s_gamerule]
    call    rt_strcmp
    test    eax, eax
    jz      .Lcm_do_gamerule
    mov     rdi, qword ptr [r13 + CM_PTRS]
    lea     rsi, [rip + s_give]
    call    rt_strcmp
    test    eax, eax
    jz      .Lcm_do_give
    mov     rdi, qword ptr [r13 + CM_PTRS]
    lea     rsi, [rip + s_tp]
    call    rt_strcmp
    test    eax, eax
    jz      .Lcm_do_tp
    mov     rdi, qword ptr [r13 + CM_PTRS]
    lea     rsi, [rip + s_gamemode]
    call    rt_strcmp
    test    eax, eax
    jz      .Lcm_do_gamemode
    mov     rdi, qword ptr [r13 + CM_PTRS]
    lea     rsi, [rip + s_say]
    call    rt_strcmp
    test    eax, eax
    jz      .Lcm_do_say
    mov     rdi, qword ptr [r13 + CM_PTRS]
    lea     rsi, [rip + s_scoreboard]
    call    rt_strcmp
    test    eax, eax
    jz      .Lcm_do_scoreboard
    mov     rdi, qword ptr [r13 + CM_PTRS]
    lea     rsi, [rip + s_worldborder]
    call    rt_strcmp
    test    eax, eax
    jz      .Lcm_do_worldborder
    mov     rdi, qword ptr [r13 + CM_PTRS]
    lea     rsi, [rip + s_motd]
    call    rt_strcmp
    test    eax, eax
    jz      .Lcm_do_motd
    mov     rdi, qword ptr [r13 + CM_PTRS]
    lea     rsi, [rip + s_damage]
    call    rt_strcmp
    test    eax, eax
    jz      .Lcm_do_damage
    mov     rdi, qword ptr [r13 + CM_PTRS]
    lea     rsi, [rip + s_stop]
    call    rt_strcmp
    test    eax, eax
    jz      .Lcm_do_stop
    # unknown command
    mov     rdi, r15
    lea     rsi, [rip + s_txt_errprefix]
    call    cmd_out_cstr
    mov     rdi, r15
    lea     rsi, [rip + s_txt_unknown]
    call    cmd_out_cstr
    mov     rdi, r15
    mov     rsi, qword ptr [r13 + CM_PTRS]
    call    cmd_out_cstr
    xor     eax, eax
    jmp     .Lcm_finish

# ---------------- help ----------------
.Lcm_do_help:
    mov     rdi, r15
    lea     rsi, [rip + s_txt_help]
    call    cmd_out_cstr
    mov     eax, 1
    jmp     .Lcm_finish

# ---------------- list ----------------
.Lcm_do_list:
    mov     rdi, rbx
    call    server_player_count
    mov     dword ptr [r13 + L_A], eax
    mov     rdi, r15
    lea     rsi, [rip + s_txt_players]
    call    cmd_out_cstr
    mov     rdi, r15
    mov     esi, dword ptr [r13 + L_A]
    call    cmd_out_i32
    mov     rdi, r15
    lea     rsi, [rip + s_txt_colon]
    call    cmd_out_cstr
    mov     dword ptr [r13 + L_B], 0
.Lcm_list_loop:
    mov     eax, dword ptr [r13 + L_B]
    cmp     eax, dword ptr [r13 + L_A]
    jge     .Lcm_ok
    mov     rdi, rbx
    mov     esi, eax
    call    server_player_at
    test    rax, rax
    jz      .Lcm_list_next
    mov     rdi, rax
    call    player_get_id
    push    rax
    mov     rdi, r15
    lea     rsi, [rip + s_txt_space]
    call    cmd_out_cstr
    pop     rsi
    mov     rdi, r15
    call    cmd_out_i32
.Lcm_list_next:
    inc     dword ptr [r13 + L_B]
    jmp     .Lcm_list_loop

# ---------------- seed ----------------
.Lcm_do_seed:
    mov     rdi, rbx
    call    server_get_world
    test    rax, rax
    jz      .Lcm_err_bad_args
    mov     rdi, rax
    call    world_get_seed
    push    rax
    mov     rdi, r15
    lea     rsi, [rip + s_txt_seed]
    call    cmd_out_cstr
    pop     rsi
    mov     rdi, r15
    call    cmd_out_i64
    mov     rdi, r15
    mov     esi, ']'
    call    cmd_out_char
    mov     eax, 1
    jmp     .Lcm_finish

# ---------------- time ----------------
.Lcm_do_time:
    cmp     r14d, 2
    jl      .Lcm_err_bad_args
    mov     rdi, qword ptr [r13 + CM_PTRS + 8]
    lea     rsi, [rip + s_set]
    call    rt_strcmp
    test    eax, eax
    jz      .Lcm_time_set
    mov     rdi, qword ptr [r13 + CM_PTRS + 8]
    lea     rsi, [rip + s_add]
    call    rt_strcmp
    test    eax, eax
    jz      .Lcm_time_add
    mov     rdi, qword ptr [r13 + CM_PTRS + 8]
    lea     rsi, [rip + s_query]
    call    rt_strcmp
    test    eax, eax
    jz      .Lcm_time_query
    jmp     .Lcm_err_bad_args
.Lcm_time_set:
    cmp     r14d, 3
    jl      .Lcm_err_bad_args
    mov     rdi, rbx
    call    server_get_world
    test    rax, rax
    jz      .Lcm_err_bad_args
    mov     qword ptr [r13 + L_D2], rax
    mov     rdi, rax
    call    world_game_time
    mov     qword ptr [r13 + L_D0], rax
    # parse token2: named or numeric
    mov     rdi, qword ptr [r13 + CM_PTRS + 16]
    lea     rsi, [rip + s_day]
    call    rt_strcmp
    test    eax, eax
    jnz     .Lcm_ts_noon
    mov     eax, 1000
    jmp     .Lcm_ts_have
.Lcm_ts_noon:
    mov     rdi, qword ptr [r13 + CM_PTRS + 16]
    lea     rsi, [rip + s_noon]
    call    rt_strcmp
    test    eax, eax
    jnz     .Lcm_ts_night
    mov     eax, 6000
    jmp     .Lcm_ts_have
.Lcm_ts_night:
    mov     rdi, qword ptr [r13 + CM_PTRS + 16]
    lea     rsi, [rip + s_night]
    call    rt_strcmp
    test    eax, eax
    jnz     .Lcm_ts_midnight
    mov     eax, 13000
    jmp     .Lcm_ts_have
.Lcm_ts_midnight:
    mov     rdi, qword ptr [r13 + CM_PTRS + 16]
    lea     rsi, [rip + s_midnight]
    call    rt_strcmp
    test    eax, eax
    jnz     .Lcm_ts_sunrise
    mov     eax, 18000
    jmp     .Lcm_ts_have
.Lcm_ts_sunrise:
    mov     rdi, qword ptr [r13 + CM_PTRS + 16]
    lea     rsi, [rip + s_sunrise]
    call    rt_strcmp
    test    eax, eax
    jnz     .Lcm_ts_sunset
    mov     eax, 23000
    jmp     .Lcm_ts_have
.Lcm_ts_sunset:
    mov     rdi, qword ptr [r13 + CM_PTRS + 16]
    lea     rsi, [rip + s_sunset]
    call    rt_strcmp
    test    eax, eax
    jnz     .Lcm_ts_num
    mov     eax, 12000
    jmp     .Lcm_ts_have
.Lcm_ts_num:
    mov     rdi, qword ptr [r13 + CM_PTRS + 16]
    call    cmd_parse_i32
    test    edx, edx
    jz      .Lcm_err_bad_number
.Lcm_ts_have:
    mov     dword ptr [r13 + L_B], eax
    mov     rdi, qword ptr [r13 + L_D2]
    mov     rsi, qword ptr [r13 + L_D0]
    mov     edx, eax
    call    world_set_time
    mov     rdi, r15
    lea     rsi, [rip + s_txt_time_set]
    call    cmd_out_cstr
    mov     rdi, r15
    mov     esi, dword ptr [r13 + L_B]
    call    cmd_out_i32
    mov     eax, 1
    jmp     .Lcm_finish
.Lcm_time_add:
    cmp     r14d, 3
    jl      .Lcm_err_bad_args
    mov     rdi, rbx
    call    server_get_world
    test    rax, rax
    jz      .Lcm_err_bad_args
    mov     qword ptr [r13 + L_D2], rax
    mov     rdi, qword ptr [r13 + CM_PTRS + 16]
    call    cmd_parse_i32
    test    edx, edx
    jz      .Lcm_err_bad_number
    movsxd  rcx, eax
    mov     qword ptr [r13 + L_D1], rcx
    mov     rdi, qword ptr [r13 + L_D2]
    call    world_game_time
    add     rax, qword ptr [r13 + L_D1]
    mov     qword ptr [r13 + L_D0], rax
    mov     rdi, qword ptr [r13 + L_D2]
    call    world_day_time
    add     rax, qword ptr [r13 + L_D1]
    push    rax
    mov     rdi, qword ptr [r13 + L_D2]
    mov     rsi, qword ptr [r13 + L_D0]
    mov     rdx, rax
    call    world_set_time
    pop     rsi
    push    rsi
    mov     rdi, r15
    lea     rsi, [rip + s_txt_time_add]
    call    cmd_out_cstr
    pop     rsi
    mov     rdi, r15
    call    cmd_out_i64
    mov     eax, 1
    jmp     .Lcm_finish
.Lcm_time_query:
    cmp     r14d, 3
    jl      .Lcm_err_bad_args
    mov     rdi, rbx
    call    server_get_world
    test    rax, rax
    jz      .Lcm_err_bad_args
    mov     qword ptr [r13 + L_D2], rax
    mov     rdi, qword ptr [r13 + CM_PTRS + 16]
    lea     rsi, [rip + s_gametime]
    call    rt_strcmp
    test    eax, eax
    jnz     .Lcm_tq_day
    mov     rdi, qword ptr [r13 + L_D2]
    call    world_game_time
    push    rax
    mov     rdi, r15
    lea     rsi, [rip + s_txt_gametime]
    call    cmd_out_cstr
    pop     rsi
    mov     rdi, r15
    call    cmd_out_i64
    mov     eax, 1
    jmp     .Lcm_finish
.Lcm_tq_day:
    mov     rdi, qword ptr [r13 + CM_PTRS + 16]
    lea     rsi, [rip + s_daytime]
    call    rt_strcmp
    test    eax, eax
    jnz     .Lcm_err_bad_args
    mov     rdi, qword ptr [r13 + L_D2]
    call    world_day_time
    push    rax
    mov     rdi, r15
    lea     rsi, [rip + s_txt_daytime]
    call    cmd_out_cstr
    pop     rsi
    mov     rdi, r15
    call    cmd_out_i64
    mov     eax, 1
    jmp     .Lcm_finish

# ---------------- gamerule ----------------
.Lcm_do_gamerule:
    mov     rdi, rbx
    call    server_get_gamerules
    test    rax, rax
    jz      .Lcm_err_bad_rule
    mov     qword ptr [r13 + L_PTR], rax
    cmp     r14d, 1
    jne     .Lcm_gr_lookup
    mov     rdi, r15
    lea     rsi, [rip + s_txt_grules]
    call    cmd_out_cstr
    mov     dword ptr [r13 + L_A], 0
.Lcm_gr_list_loop:
    mov     rdi, qword ptr [r13 + L_PTR]
    call    gr_count
    cmp     dword ptr [r13 + L_A], eax
    jge     .Lcm_ok
    mov     rdi, qword ptr [r13 + L_PTR]
    mov     esi, dword ptr [r13 + L_A]
    call    gr_entry_at
    test    rax, rax
    jz      .Lcm_gr_list_next
    mov     qword ptr [r13 + L_D2], rax
    mov     rdi, r15
    mov     rsi, qword ptr [rax]
    call    cmd_out_cstr
    mov     rdi, r15
    lea     rsi, [rip + s_txt_equals]
    call    cmd_out_cstr
    mov     rax, qword ptr [r13 + L_D2]
    mov     rdi, r15
    mov     esi, dword ptr [rax + 12]
    call    cmd_out_i32
    mov     rdi, r15
    lea     rsi, [rip + s_txt_semi]
    call    cmd_out_cstr
.Lcm_gr_list_next:
    inc     dword ptr [r13 + L_A]
    jmp     .Lcm_gr_list_loop
.Lcm_gr_lookup:
    mov     rdi, qword ptr [r13 + L_PTR]
    mov     rsi, qword ptr [r13 + CM_PTRS + 8]
    call    gr_find_index
    test    eax, eax
    js      .Lcm_err_bad_rule
    mov     dword ptr [r13 + L_A], eax
    mov     rdi, qword ptr [r13 + L_PTR]
    mov     esi, eax
    call    gr_entry_at
    test    rax, rax
    jz      .Lcm_err_bad_rule
    mov     qword ptr [r13 + L_D2], rax
    cmp     r14d, 2
    jl      .Lcm_gr_set
    # print current value
    mov     rdi, r15
    mov     rsi, qword ptr [rax]
    call    cmd_out_cstr
    mov     rdi, r15
    lea     rsi, [rip + s_txt_equals]
    call    cmd_out_cstr
    mov     rax, qword ptr [r13 + L_D2]
    mov     rdi, r15
    mov     esi, dword ptr [rax + 12]
    call    cmd_out_i32
    mov     eax, 1
    jmp     .Lcm_finish
.Lcm_gr_set:
    cmp     r14d, 3
    jl      .Lcm_err_bad_args
    mov     rdi, qword ptr [r13 + CM_PTRS + 16]
    call    cmd_parse_i32
    test    edx, edx
    jz      .Lcm_err_bad_number
    mov     dword ptr [r13 + L_B], eax
    mov     rcx, qword ptr [r13 + L_D2]
    cmp     dword ptr [rcx + 8], 0
    jne     .Lcm_gr_set_int
    test    eax, eax
    setnz   al
    movzx   edx, al
    mov     dword ptr [r13 + L_B], edx
    mov     rdi, qword ptr [r13 + L_PTR]
    mov     rsi, qword ptr [r13 + CM_PTRS + 8]
    call    gr_set_bool
    jmp     .Lcm_gr_after_set
.Lcm_gr_set_int:
    mov     rdi, qword ptr [r13 + L_PTR]
    mov     rsi, qword ptr [r13 + CM_PTRS + 8]
    mov     edx, dword ptr [r13 + L_B]
    call    gr_set_int
.Lcm_gr_after_set:
    test    eax, eax
    jz      .Lcm_err_bad_args
    mov     rdi, qword ptr [r13 + L_PTR]
    mov     esi, dword ptr [r13 + L_A]
    call    gr_entry_at
    mov     qword ptr [r13 + L_D2], rax
    mov     rdi, r15
    mov     rsi, qword ptr [rax]
    call    cmd_out_cstr
    mov     rdi, r15
    lea     rsi, [rip + s_txt_equals]
    call    cmd_out_cstr
    mov     rax, qword ptr [r13 + L_D2]
    mov     rdi, r15
    mov     esi, dword ptr [rax + 12]
    call    cmd_out_i32
    mov     eax, 1
    jmp     .Lcm_finish

# ---------------- give ----------------
.Lcm_do_give:
    cmp     r14d, 3
    jl      .Lcm_err_bad_args
    mov     rdi, qword ptr [r13 + CM_PTRS + 8]
    call    cmd_parse_i32
    test    edx, edx
    jz      .Lcm_err_bad_number
    mov     dword ptr [r13 + L_A], eax       # player id
    mov     rdi, qword ptr [r13 + CM_PTRS + 16]
    call    cmd_parse_i32
    test    edx, edx
    jz      .Lcm_err_bad_item
    test    eax, eax
    jz      .Lcm_err_bad_item
    mov     dword ptr [r13 + L_B], eax       # item
    mov     dword ptr [r13 + L_C], 1          # count default
    cmp     r14d, 4
    jl      .Lcm_give_count_ok
    mov     rdi, qword ptr [r13 + CM_PTRS + 24]
    call    cmd_parse_i32
    test    edx, edx
    jz      .Lcm_err_bad_number
    mov     dword ptr [r13 + L_C], eax
.Lcm_give_count_ok:
    cmp     dword ptr [r13 + L_C], 1
    jge     .Lcm_give_min_ok
    mov     dword ptr [r13 + L_C], 1
.Lcm_give_min_ok:
    cmp     dword ptr [r13 + L_C], 64
    jle     .Lcm_give_max_ok
    mov     dword ptr [r13 + L_C], 64
.Lcm_give_max_ok:
    mov     rdi, rbx
    mov     esi, dword ptr [r13 + L_A]
    call    server_get_player
    test    rax, rax
    jz      .Lcm_err_bad_player
    mov     qword ptr [r13 + L_PTR], rax
    mov     rdi, rax
    call    player_get_inventory
    test    rax, rax
    jz      .Lcm_err_inv_full
    mov     qword ptr [r13 + L_D2], rax
    mov     rdi, rax
    call    inventory_find_empty_main
    test    eax, eax
    js      .Lcm_err_inv_full
    mov     dword ptr [r13 + L_D], eax
    lea     rdi, [r13 + CM_STACK]
    mov     esi, dword ptr [r13 + L_B]
    mov     edx, dword ptr [r13 + L_C]
    xor     ecx, ecx
    call    item_stack_init
    mov     rdi, qword ptr [r13 + L_D2]
    mov     esi, dword ptr [r13 + L_D]
    lea     rdx, [r13 + CM_STACK]
    call    inventory_set_slot
    test    eax, eax
    jz      .Lcm_err_inv_full
    # message
    mov     rdi, r15
    lea     rsi, [rip + s_txt_gave]
    call    cmd_out_cstr
    mov     rdi, r15
    mov     esi, dword ptr [r13 + L_C]
    call    cmd_out_i32
    mov     rdi, r15
    lea     rsi, [rip + s_txt_space]
    call    cmd_out_cstr
    mov     rdi, r15
    mov     esi, dword ptr [r13 + L_B]
    call    cmd_out_i32
    mov     rdi, r15
    lea     rsi, [rip + s_txt_to_player]
    call    cmd_out_cstr
    mov     rdi, r15
    mov     esi, dword ptr [r13 + L_A]
    call    cmd_out_i32
    mov     rdi, r15
    lea     rsi, [rip + s_txt_slot]
    call    cmd_out_cstr
    mov     rdi, r15
    mov     esi, dword ptr [r13 + L_D]
    call    cmd_out_i32
    mov     rdi, r15
    mov     esi, ')'
    call    cmd_out_char
    mov     eax, 1
    jmp     .Lcm_finish

# ---------------- tp ----------------
.Lcm_do_tp:
    cmp     r14d, 5
    jl      .Lcm_err_bad_args
    mov     rdi, qword ptr [r13 + CM_PTRS + 8]
    call    cmd_parse_i32
    test    edx, edx
    jz      .Lcm_err_bad_number
    mov     dword ptr [r13 + L_A], eax
    mov     rdi, rbx
    mov     esi, eax
    call    server_get_player
    test    rax, rax
    jz      .Lcm_err_bad_player
    mov     qword ptr [r13 + L_PTR], rax
    # parse x y z
    mov     rdi, qword ptr [r13 + CM_PTRS + 16]
    call    cmd_parse_double
    test    eax, eax
    jz      .Lcm_err_bad_number
    movsd   qword ptr [r13 + L_D0], xmm0
    mov     rdi, qword ptr [r13 + CM_PTRS + 24]
    call    cmd_parse_double
    test    eax, eax
    jz      .Lcm_err_bad_number
    movsd   qword ptr [r13 + L_D1], xmm0
    mov     rdi, qword ptr [r13 + CM_PTRS + 32]
    call    cmd_parse_double
    test    eax, eax
    jz      .Lcm_err_bad_number
    movsd   qword ptr [r13 + L_D2], xmm0
    mov     rdi, qword ptr [r13 + L_PTR]
    movsd   xmm0, qword ptr [r13 + L_D0]
    movsd   xmm1, qword ptr [r13 + L_D1]
    movsd   xmm2, qword ptr [r13 + L_D2]
    call    player_teleport
    mov     rdi, r15
    lea     rsi, [rip + s_txt_tp]
    call    cmd_out_cstr
    mov     rdi, r15
    mov     esi, dword ptr [r13 + L_A]
    call    cmd_out_i32
    mov     rdi, r15
    lea     rsi, [rip + s_txt_to]
    call    cmd_out_cstr
    mov     rdi, r15
    movsd   xmm0, qword ptr [r13 + L_D0]
    call    cmd_out_double
    mov     rdi, r15
    lea     rsi, [rip + s_txt_comma]
    call    cmd_out_cstr
    mov     rdi, r15
    movsd   xmm0, qword ptr [r13 + L_D1]
    call    cmd_out_double
    mov     rdi, r15
    lea     rsi, [rip + s_txt_comma]
    call    cmd_out_cstr
    mov     rdi, r15
    movsd   xmm0, qword ptr [r13 + L_D2]
    call    cmd_out_double
    mov     eax, 1
    jmp     .Lcm_finish

# ---------------- gamemode ----------------
.Lcm_do_gamemode:
    cmp     r14d, 2
    jl      .Lcm_err_bad_args
    mov     rdi, qword ptr [r13 + CM_PTRS + 8]
    lea     rsi, [rip + s_survival]
    call    rt_strcmp
    test    eax, eax
    jnz     .Lcm_gm_creative
    xor     eax, eax
    jmp     .Lcm_gm_mode_ok
.Lcm_gm_creative:
    mov     rdi, qword ptr [r13 + CM_PTRS + 8]
    lea     rsi, [rip + s_creative]
    call    rt_strcmp
    test    eax, eax
    jnz     .Lcm_gm_adventure
    mov     eax, 1
    jmp     .Lcm_gm_mode_ok
.Lcm_gm_adventure:
    mov     rdi, qword ptr [r13 + CM_PTRS + 8]
    lea     rsi, [rip + s_adventure]
    call    rt_strcmp
    test    eax, eax
    jnz     .Lcm_gm_spectator
    mov     eax, 2
    jmp     .Lcm_gm_mode_ok
.Lcm_gm_spectator:
    mov     rdi, qword ptr [r13 + CM_PTRS + 8]
    lea     rsi, [rip + s_spectator]
    call    rt_strcmp
    test    eax, eax
    jnz     .Lcm_gm_num
    mov     eax, 3
    jmp     .Lcm_gm_mode_ok
.Lcm_gm_num:
    mov     rdi, qword ptr [r13 + CM_PTRS + 8]
    call    cmd_parse_i32
    test    edx, edx
    jz      .Lcm_err_bad_number
.Lcm_gm_mode_ok:
    cmp     eax, 3
    ja      .Lcm_err_bad_number
    mov     dword ptr [r13 + L_B], eax
    mov     eax, r12d
    cmp     r14d, 3
    jl      .Lcm_gm_pid_ok
    mov     rdi, qword ptr [r13 + CM_PTRS + 16]
    call    cmd_parse_i32
    test    edx, edx
    jz      .Lcm_err_bad_number
.Lcm_gm_pid_ok:
    test    eax, eax
    js      .Lcm_err_bad_player
    mov     dword ptr [r13 + L_A], eax
    mov     rdi, rbx
    mov     esi, eax
    call    server_get_player
    test    rax, rax
    jz      .Lcm_err_bad_player
    mov     rdi, rax
    mov     esi, dword ptr [r13 + L_B]
    call    player_set_game_mode
    test    eax, eax
    jz      .Lcm_err_bad_args
    mov     rdi, r15
    lea     rsi, [rip + s_txt_gm]
    call    cmd_out_cstr
    mov     rdi, r15
    mov     esi, dword ptr [r13 + L_A]
    call    cmd_out_i32
    mov     rdi, r15
    lea     rsi, [rip + s_txt_gm_set]
    call    cmd_out_cstr
    mov     rdi, r15
    mov     esi, dword ptr [r13 + L_B]
    call    cmd_out_i32
    mov     eax, 1
    jmp     .Lcm_finish

# ---------------- say ----------------
.Lcm_do_say:
    mov     rdi, r15
    lea     rsi, [rip + s_txt_server]
    call    cmd_out_cstr
    mov     dword ptr [r13 + L_A], 1
.Lcm_say_loop:
    mov     eax, dword ptr [r13 + L_A]
    cmp     eax, r14d
    jge     .Lcm_say_done
    cmp     eax, 1
    je      .Lcm_say_mem
    mov     rdi, r15
    lea     rsi, [rip + s_txt_space]
    call    cmd_out_cstr
.Lcm_say_mem:
    mov     eax, dword ptr [r13 + L_A]
    mov     rsi, qword ptr [r13 + CM_PTRS + rax*8]
    mov     rdi, r15
    call    cmd_out_cstr
    inc     dword ptr [r13 + L_A]
    jmp     .Lcm_say_loop
.Lcm_say_done:
    mov     eax, 1
    jmp     .Lcm_finish

# ---------------- scoreboard ----------------
.Lcm_do_scoreboard:
    cmp     r14d, 3
    jl      .Lcm_err_bad_args
    mov     rdi, rbx
    call    server_get_scoreboard
    test    rax, rax
    jz      .Lcm_err_bad_args
    mov     qword ptr [r13 + L_D2], rax
    mov     rdi, qword ptr [r13 + CM_PTRS + 8]
    lea     rsi, [rip + s_objectives]
    call    rt_strcmp
    test    eax, eax
    jnz     .Lcm_sb_players
    # objectives ...
    mov     rdi, qword ptr [r13 + CM_PTRS + 16]
    lea     rsi, [rip + s_list]
    call    rt_strcmp
    test    eax, eax
    jnz     .Lcm_sb_obj_add
    mov     rdi, qword ptr [r13 + L_D2]
    call    sb_objective_count
    mov     dword ptr [r13 + L_A], eax
    mov     rdi, r15
    lea     rsi, [rip + s_txt_obj_count]
    call    cmd_out_cstr
    mov     rdi, r15
    mov     esi, dword ptr [r13 + L_A]
    call    cmd_out_i32
    mov     dword ptr [r13 + L_B], 0
.Lcm_sb_obj_list_loop:
    mov     eax, dword ptr [r13 + L_B]
    cmp     eax, dword ptr [r13 + L_A]
    jge     .Lcm_sb_obj_list_done
    mov     rdi, qword ptr [r13 + L_D2]
    mov     esi, eax
    call    sb_objective_at
    test    rax, rax
    jz      .Lcm_sb_obj_list_next
    mov     qword ptr [r13 + L_PTR], rax
    mov     rdi, r15
    lea     rsi, [rip + s_txt_space]
    call    cmd_out_cstr
    mov     rdi, r15
    mov     rsi, qword ptr [r13 + L_PTR]
    call    cmd_out_cstr
.Lcm_sb_obj_list_next:
    inc     dword ptr [r13 + L_B]
    jmp     .Lcm_sb_obj_list_loop
.Lcm_sb_obj_list_done:
    mov     eax, 1
    jmp     .Lcm_finish
.Lcm_sb_obj_add:
    mov     rdi, qword ptr [r13 + CM_PTRS + 16]
    lea     rsi, [rip + s_add]
    call    rt_strcmp
    test    eax, eax
    jnz     .Lcm_err_bad_args
    cmp     r14d, 5
    jl      .Lcm_err_bad_args
    mov     rdi, qword ptr [r13 + L_D2]
    mov     rsi, qword ptr [r13 + CM_PTRS + 24]
    mov     rdx, qword ptr [r13 + CM_PTRS + 32]
    mov     rcx, rsi
    call    sb_objective_add
    test    eax, eax
    js      .Lcm_err_bad_args
    mov     rdi, r15
    lea     rsi, [rip + s_txt_obj_added]
    call    cmd_out_cstr
    mov     rdi, r15
    mov     rsi, qword ptr [r13 + CM_PTRS + 24]
    call    cmd_out_cstr
    mov     eax, 1
    jmp     .Lcm_finish
.Lcm_sb_players:
    mov     rdi, qword ptr [r13 + CM_PTRS + 8]
    lea     rsi, [rip + s_players]
    call    rt_strcmp
    test    eax, eax
    jnz     .Lcm_err_bad_args
    cmp     r14d, 5
    jl      .Lcm_err_bad_args
    mov     rdi, qword ptr [r13 + CM_PTRS + 16]
    lea     rsi, [rip + s_get]
    call    rt_strcmp
    test    eax, eax
    jz      .Lcm_sb_get
    mov     rdi, qword ptr [r13 + CM_PTRS + 16]
    lea     rsi, [rip + s_set]
    call    rt_strcmp
    test    eax, eax
    jz      .Lcm_sb_set
    mov     rdi, qword ptr [r13 + CM_PTRS + 16]
    lea     rsi, [rip + s_add]
    call    rt_strcmp
    test    eax, eax
    jz      .Lcm_sb_add
    mov     rdi, qword ptr [r13 + CM_PTRS + 16]
    lea     rsi, [rip + s_remove]
    call    rt_strcmp
    test    eax, eax
    jz      .Lcm_sb_remove
    jmp     .Lcm_err_unknown_sub
.Lcm_sb_get:
    mov     rdi, qword ptr [r13 + L_D2]
    mov     rsi, qword ptr [r13 + CM_PTRS + 32]   # objective
    mov     rdx, qword ptr [r13 + CM_PTRS + 24]   # holder
    call    sb_score_get
    push    rax
    mov     rdi, r15
    lea     rsi, [rip + s_txt_score]
    call    cmd_out_cstr
    mov     rdi, r15
    mov     rsi, qword ptr [r13 + CM_PTRS + 24]
    call    cmd_out_cstr
    mov     rdi, r15
    lea     rsi, [rip + s_txt_space]
    call    cmd_out_cstr
    mov     rdi, r15
    mov     rsi, qword ptr [r13 + CM_PTRS + 32]
    call    cmd_out_cstr
    mov     rdi, r15
    lea     rsi, [rip + s_txt_equals]
    call    cmd_out_cstr
    pop     rsi
    mov     rdi, r15
    call    cmd_out_i32
    mov     eax, 1
    jmp     .Lcm_finish
.Lcm_sb_set:
    cmp     r14d, 6
    jl      .Lcm_err_bad_args
    mov     rdi, qword ptr [r13 + CM_PTRS + 40]
    call    cmd_parse_i32
    test    edx, edx
    jz      .Lcm_err_bad_number
    mov     ecx, eax
    mov     rdi, qword ptr [r13 + L_D2]
    mov     rsi, qword ptr [r13 + CM_PTRS + 32]
    mov     rdx, qword ptr [r13 + CM_PTRS + 24]
    call    sb_score_set
    test    eax, eax
    jz      .Lcm_err_bad_args
    jmp     .Lcm_sb_show_set
.Lcm_sb_add:
    mov     dword ptr [r13 + L_A], 0
    jmp     .Lcm_sb_delta
.Lcm_sb_remove:
    mov     dword ptr [r13 + L_A], 1
.Lcm_sb_delta:
    cmp     r14d, 6
    jl      .Lcm_err_bad_args
    mov     rdi, qword ptr [r13 + CM_PTRS + 40]
    call    cmd_parse_i32
    test    edx, edx
    jz      .Lcm_err_bad_number
    cmp     dword ptr [r13 + L_A], 0
    je      .Lcm_sb_delta_ok
    neg     eax
.Lcm_sb_delta_ok:
    mov     ecx, eax
    mov     rdi, qword ptr [r13 + L_D2]
    mov     rsi, qword ptr [r13 + CM_PTRS + 32]
    mov     rdx, qword ptr [r13 + CM_PTRS + 24]
    call    sb_score_add
    push    rax
    mov     rdi, r15
    lea     rsi, [rip + s_txt_score]
    call    cmd_out_cstr
    mov     rdi, r15
    mov     rsi, qword ptr [r13 + CM_PTRS + 24]
    call    cmd_out_cstr
    mov     rdi, r15
    lea     rsi, [rip + s_txt_space]
    call    cmd_out_cstr
    mov     rdi, r15
    mov     rsi, qword ptr [r13 + CM_PTRS + 32]
    call    cmd_out_cstr
    mov     rdi, r15
    lea     rsi, [rip + s_txt_equals]
    call    cmd_out_cstr
    pop     rsi
    mov     rdi, r15
    call    cmd_out_i32
    mov     eax, 1
    jmp     .Lcm_finish
.Lcm_sb_show_set:
    mov     rdi, r15
    lea     rsi, [rip + s_txt_score_set]
    call    cmd_out_cstr
    mov     rdi, r15
    mov     rsi, qword ptr [r13 + CM_PTRS + 24]
    call    cmd_out_cstr
    mov     rdi, r15
    lea     rsi, [rip + s_txt_space]
    call    cmd_out_cstr
    mov     rdi, r15
    mov     rsi, qword ptr [r13 + CM_PTRS + 32]
    call    cmd_out_cstr
    mov     rdi, r15
    lea     rsi, [rip + s_txt_equals]
    call    cmd_out_cstr
    mov     rdi, qword ptr [r13 + CM_PTRS + 40]
    call    cmd_parse_i32
    mov     rdi, r15
    mov     esi, eax
    call    cmd_out_i32
    mov     eax, 1
    jmp     .Lcm_finish

# ---------------- worldborder ----------------
.Lcm_do_worldborder:
    cmp     r14d, 2
    jl      .Lcm_err_bad_args
    mov     rdi, rbx
    call    server_get_border
    test    rax, rax
    jz      .Lcm_err_bad_args
    mov     qword ptr [r13 + L_PTR], rax
    mov     rdi, qword ptr [r13 + CM_PTRS + 8]
    lea     rsi, [rip + s_get]
    call    rt_strcmp
    test    eax, eax
    jz      .Lcm_wb_get
    mov     rdi, qword ptr [r13 + CM_PTRS + 8]
    lea     rsi, [rip + s_set]
    call    rt_strcmp
    test    eax, eax
    jz      .Lcm_wb_set
    mov     rdi, qword ptr [r13 + CM_PTRS + 8]
    lea     rsi, [rip + s_center]
    call    rt_strcmp
    test    eax, eax
    jz      .Lcm_wb_center
    jmp     .Lcm_err_bad_args
.Lcm_wb_get:
    mov     rdi, qword ptr [r13 + L_PTR]
    call    wb_size
    movsd   qword ptr [r13 + L_D0], xmm0
    mov     rdi, r15
    lea     rsi, [rip + s_txt_wb_size]
    call    cmd_out_cstr
    mov     rdi, r15
    movsd   xmm0, qword ptr [r13 + L_D0]
    call    cmd_out_double
    mov     eax, 1
    jmp     .Lcm_finish
.Lcm_wb_set:
    cmp     r14d, 3
    jl      .Lcm_err_bad_args
    mov     rdi, qword ptr [r13 + CM_PTRS + 16]
    call    cmd_parse_double
    test    eax, eax
    jz      .Lcm_err_bad_number
    movsd   qword ptr [r13 + L_D0], xmm0
    mov     rdi, qword ptr [r13 + L_PTR]
    call    wb_set_size
    mov     rdi, r15
    lea     rsi, [rip + s_txt_wb_set]
    call    cmd_out_cstr
    mov     rdi, r15
    movsd   xmm0, qword ptr [r13 + L_D0]
    call    cmd_out_double
    mov     eax, 1
    jmp     .Lcm_finish
.Lcm_wb_center:
    cmp     r14d, 4
    jl      .Lcm_err_bad_args
    mov     rdi, qword ptr [r13 + CM_PTRS + 16]
    call    cmd_parse_double
    test    eax, eax
    jz      .Lcm_err_bad_number
    movsd   qword ptr [r13 + L_D0], xmm0
    mov     rdi, qword ptr [r13 + CM_PTRS + 24]
    call    cmd_parse_double
    test    eax, eax
    jz      .Lcm_err_bad_number
    movsd   qword ptr [r13 + L_D1], xmm0
    mov     rdi, qword ptr [r13 + L_PTR]
    movsd   xmm0, qword ptr [r13 + L_D0]
    movsd   xmm1, qword ptr [r13 + L_D1]
    call    wb_set_center
    mov     rdi, r15
    lea     rsi, [rip + s_txt_wb_cset]
    call    cmd_out_cstr
    mov     rdi, r15
    movsd   xmm0, qword ptr [r13 + L_D0]
    call    cmd_out_double
    mov     rdi, r15
    lea     rsi, [rip + s_txt_comma]
    call    cmd_out_cstr
    mov     rdi, r15
    movsd   xmm0, qword ptr [r13 + L_D1]
    call    cmd_out_double
    mov     eax, 1
    jmp     .Lcm_finish

# ---------------- motd ----------------
.Lcm_do_motd:
    cmp     r14d, 2
    jl      .Lcm_err_bad_args
    lea     rdi, [r13 + CM_LOC + 64]
    lea     rsi, [r13 + CM_SCR]
    mov     edx, 256
    call    cmd_out_init
    mov     dword ptr [r13 + L_A], 1
.Lcm_motd_loop:
    mov     eax, dword ptr [r13 + L_A]
    cmp     eax, r14d
    jge     .Lcm_motd_join_done
    cmp     eax, 1
    je      .Lcm_motd_mem
    lea     rdi, [r13 + CM_LOC + 64]
    lea     rsi, [rip + s_txt_space]
    call    cmd_out_cstr
.Lcm_motd_mem:
    mov     eax, dword ptr [r13 + L_A]
    lea     rdi, [r13 + CM_LOC + 64]
    mov     rsi, qword ptr [r13 + CM_PTRS + rax*8]
    call    cmd_out_cstr
    inc     dword ptr [r13 + L_A]
    jmp     .Lcm_motd_loop
.Lcm_motd_join_done:
    mov     rax, qword ptr [r13 + CM_LOC + 64 + O_LEN]
    mov     qword ptr [r13 + L_D2], rax
    lea     rax, [rax + 1]
    mov     rdi, rax
    call    rt_alloc
    test    rax, rax
    jz      .Lcm_err_bad_args
    mov     qword ptr [r13 + L_PTR], rax
    mov     rdi, rax
    lea     rsi, [r13 + CM_SCR]
    mov     rdx, qword ptr [r13 + L_D2]
    call    rt_memcpy
    mov     rax, qword ptr [r13 + L_PTR]
    mov     rcx, qword ptr [r13 + L_D2]
    mov     byte ptr [rax + rcx], 0
    mov     rdi, rbx
    mov     rsi, rax
    call    server_set_motd
    mov     rdi, r15
    lea     rsi, [rip + s_txt_motd]
    call    cmd_out_cstr
    mov     rdi, r15
    mov     rsi, qword ptr [r13 + L_PTR]
    call    cmd_out_cstr
    mov     eax, 1
    jmp     .Lcm_finish

# ---------------- damage ----------------
.Lcm_do_damage:
    cmp     r14d, 3
    jl      .Lcm_err_bad_args
    mov     rdi, qword ptr [r13 + CM_PTRS + 8]
    call    cmd_parse_i32
    test    edx, edx
    jz      .Lcm_err_bad_number
    mov     dword ptr [r13 + L_A], eax
    mov     rdi, qword ptr [r13 + CM_PTRS + 16]
    call    cmd_parse_i32
    test    edx, edx
    jz      .Lcm_err_bad_number
    mov     dword ptr [r13 + L_B], eax
    mov     rdi, rbx
    mov     esi, dword ptr [r13 + L_A]
    call    server_get_player
    test    rax, rax
    jz      .Lcm_err_bad_player
    mov     rdi, rax
    mov     esi, dword ptr [r13 + L_B]
    call    player_damage
    push    rax
    mov     rdi, r15
    lea     rsi, [rip + s_txt_damaged]
    call    cmd_out_cstr
    mov     rdi, r15
    mov     esi, dword ptr [r13 + L_A]
    call    cmd_out_i32
    mov     rdi, r15
    lea     rsi, [rip + s_txt_for]
    call    cmd_out_cstr
    pop     rsi
    mov     rdi, r15
    call    cmd_out_i32
    mov     eax, 1
    jmp     .Lcm_finish

# ---------------- stop ----------------
.Lcm_do_stop:
    mov     rdi, rbx
    xor     esi, esi
    call    server_set_running
    mov     rdi, r15
    lea     rsi, [rip + s_txt_stop]
    call    cmd_out_cstr
    mov     eax, 1
    jmp     .Lcm_finish

# ---------------- error paths ----------------
.Lcm_ok:
    mov     eax, 1
    jmp     .Lcm_finish
.Lcm_err_empty:
    mov     rdi, r15
    lea     rsi, [rip + s_txt_errprefix]
    call    cmd_out_cstr
    mov     rdi, r15
    lea     rsi, [rip + s_txt_empty]
    call    cmd_out_cstr
    xor     eax, eax
    jmp     .Lcm_finish
.Lcm_err_bad_args:
    mov     rdi, r15
    lea     rsi, [rip + s_txt_errprefix]
    call    cmd_out_cstr
    mov     rdi, r15
    lea     rsi, [rip + s_txt_bad_args]
    call    cmd_out_cstr
    mov     rdi, r15
    mov     rsi, qword ptr [r13 + CM_PTRS]
    call    cmd_out_cstr
    xor     eax, eax
    jmp     .Lcm_finish
.Lcm_err_bad_number:
    mov     rdi, r15
    lea     rsi, [rip + s_txt_errprefix]
    call    cmd_out_cstr
    mov     rdi, r15
    lea     rsi, [rip + s_txt_bad_number]
    call    cmd_out_cstr
    xor     eax, eax
    jmp     .Lcm_finish
.Lcm_err_bad_player:
    mov     rdi, r15
    lea     rsi, [rip + s_txt_errprefix]
    call    cmd_out_cstr
    mov     rdi, r15
    lea     rsi, [rip + s_txt_bad_player]
    call    cmd_out_cstr
    xor     eax, eax
    jmp     .Lcm_finish
.Lcm_err_bad_item:
    mov     rdi, r15
    lea     rsi, [rip + s_txt_errprefix]
    call    cmd_out_cstr
    mov     rdi, r15
    lea     rsi, [rip + s_txt_bad_item]
    call    cmd_out_cstr
    xor     eax, eax
    jmp     .Lcm_finish
.Lcm_err_inv_full:
    mov     rdi, r15
    lea     rsi, [rip + s_txt_errprefix]
    call    cmd_out_cstr
    mov     rdi, r15
    lea     rsi, [rip + s_txt_inv_full]
    call    cmd_out_cstr
    xor     eax, eax
    jmp     .Lcm_finish
.Lcm_err_bad_rule:
    mov     rdi, r15
    lea     rsi, [rip + s_txt_errprefix]
    call    cmd_out_cstr
    mov     rdi, r15
    lea     rsi, [rip + s_txt_bad_rule]
    call    cmd_out_cstr
    xor     eax, eax
    jmp     .Lcm_finish
.Lcm_err_unknown_sub:
    mov     rdi, r15
    lea     rsi, [rip + s_txt_errprefix]
    call    cmd_out_cstr
    mov     rdi, r15
    lea     rsi, [rip + s_txt_unknown_sub]
    call    cmd_out_cstr
    xor     eax, eax
    jmp     .Lcm_finish

.Lcm_finish:
    mov     edx, dword ptr [r15 + O_LEN]
    add     rsp, CM_FRAME
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
