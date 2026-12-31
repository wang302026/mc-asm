.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 55 - 生存 HUD 与原版 Boss 血条（纯软件像素绘制）
#
# API:
#   hud_survival_draw(rdi=fb, esi=w, edx=h, rcx=player) -> eax 1/0/-1
#       Reads Player health/maxHealth/food/xpLevel/xpTotal and armor slots
#       36..39 (each occupied slot contributes 5 armor points, cap 20).
#       Draws: armor row (when >0), 10 hearts (full/half/empty), 10 hunger
#       icons, 182x5 XP bar + centered level number, and the active boss bar
#       at the top of the screen.
#   hud_boss_set(rdi=name_cstr, esi=permille 0..1000) -> eax 1/0
#   hud_boss_clear() -> eax 1
#   hud_boss_active() -> eax 0/1
#   hud_boss_permille() -> eax 0..1000
#   hud_boss_name() -> rax cstr pointer
# ---------------------------------------------------------------------------

.equ PL_HEALTH, 20
.equ PL_MAXHEALTH, 24
.equ PL_FOOD, 28
.equ PL_XPLEVEL, 40
.equ PL_XPTOTAL, 44
.equ PL_INV, 8

.equ HS_COL_HEART, 0xFFE12828
.equ HS_COL_HEART_EMPTY, 0xFF3A0C10
.equ HS_COL_FOOD, 0xFFB86A2C
.equ HS_COL_FOOD_EMPTY, 0xFF33200F
.equ HS_COL_ARMOR, 0xFFB8C2D0
.equ HS_COL_ARMOR_EMPTY, 0xFF2A2E36
.equ HS_COL_XP_BG, 0xFF1C260E
.equ HS_COL_XP_FILL, 0xFF80FF20
.equ HS_COL_BAR_BG, 0xFF1A0A10
.equ HS_COL_BAR_FILL, 0xFFC01838

.section .bss
.align 4
hs_boss_active:   .skip 4
hs_boss_permille: .skip 4
hs_boss_name:     .skip 64

.section .rodata
hs_default_boss: .asciz "Ender Dragon"

.section .text

# hs_fill(rdi=fb, esi=w, edx=h, ecx=x, r8d=y, r9d=rw, [rsp+8]=rh, [rsp+16]=color)
.type hs_fill, @function
hs_fill:
    mov     eax, dword ptr [rsp + 8]        # rh
    add     eax, r8d                        # y1
    add     r9d, ecx                        # x1
    mov     r10d, dword ptr [rsp + 16]      # color
    sub     rsp, 24
    mov     dword ptr [rsp], eax
    mov     dword ptr [rsp + 8], r10d
    call    raster_fill_rect
    add     rsp, 24
    ret

# Macro: fill rect at (base + xoff, base + yoff) using r12=fb, r13d=w,
# r14d=h, r15d=baseX, ebx=baseY. Stack must be 16-byte aligned at call.
.macro HSICON xoff, yoff, rw, rh, col
    sub     rsp, 16
    mov     dword ptr [rsp], \rh
    mov     dword ptr [rsp + 8], \col
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, r14d
    lea     ecx, [r15d + \xoff]
    lea     r8d, [ebx + \yoff]
    mov     r9d, \rw
    call    hs_fill
    add     rsp, 16
.endm

# hs_heart(rdi=fb, esi=w, edx=h, ecx=x, r8d=y, r9d=mode 0 empty/1 half/2 full)
.type hs_heart, @function
hs_heart:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24
    mov     r12, rdi
    mov     r13d, esi
    mov     r14d, edx
    mov     r15d, ecx
    mov     ebx, r8d
    mov     ebp, r9d
    # dark base silhouette
    HSICON 0, 0, 3, 2, HS_COL_HEART_EMPTY
    HSICON 5, 0, 3, 2, HS_COL_HEART_EMPTY
    HSICON 0, 2, 9, 3, HS_COL_HEART_EMPTY
    HSICON 1, 5, 7, 2, HS_COL_HEART_EMPTY
    HSICON 3, 7, 3, 1, HS_COL_HEART_EMPTY
    test    ebp, ebp
    jz      .Lhh_done
    cmp     ebp, 1
    je      .Lhh_half
    HSICON 0, 0, 3, 2, HS_COL_HEART
    HSICON 5, 0, 3, 2, HS_COL_HEART
    HSICON 0, 2, 9, 3, HS_COL_HEART
    HSICON 1, 5, 7, 2, HS_COL_HEART
    HSICON 3, 7, 3, 1, HS_COL_HEART
    jmp     .Lhh_done
.Lhh_half:
    HSICON 0, 0, 3, 2, HS_COL_HEART
    HSICON 0, 2, 4, 3, HS_COL_HEART
    HSICON 1, 5, 3, 2, HS_COL_HEART
.Lhh_done:
    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# hs_hunger(rdi=fb, esi=w, edx=h, ecx=x, r8d=y, r9d=mode 0/2)
.type hs_hunger, @function
hs_hunger:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24
    mov     r12, rdi
    mov     r13d, esi
    mov     r14d, edx
    mov     r15d, ecx
    mov     ebx, r8d
    mov     ebp, r9d
    # bone + meat
    HSICON 0, 1, 7, 5, HS_COL_FOOD_EMPTY
    HSICON 6, 3, 2, 2, 0xFFE8E0CC
    test    ebp, ebp
    jz      .Lhhu_done
    HSICON 0, 1, 6, 4, HS_COL_FOOD
.Lhhu_done:
    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# hs_armor(rdi=fb, esi=w, edx=h, ecx=x, r8d=y, r9d=mode 0/2)
.type hs_armor, @function
hs_armor:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24
    mov     r12, rdi
    mov     r13d, esi
    mov     r14d, edx
    mov     r15d, ecx
    mov     ebx, r8d
    mov     ebp, r9d
    HSICON 0, 0, 7, 2, HS_COL_ARMOR_EMPTY
    HSICON 1, 2, 5, 4, HS_COL_ARMOR_EMPTY
    HSICON 2, 6, 3, 1, HS_COL_ARMOR_EMPTY
    test    ebp, ebp
    jz      .Lha_done
    HSICON 0, 0, 7, 2, HS_COL_ARMOR
    HSICON 1, 2, 5, 3, HS_COL_ARMOR
.Lha_done:
    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------------------
.global hud_boss_set
.type hud_boss_set, @function
hud_boss_set:
    # rdi=name or 0, esi=permille -> eax 1
    push    rbx
    push    r12
    sub     rsp, 8
    mov     rbx, rdi
    mov     r12d, esi
    test    r12d, r12d
    jns     .Lhbs_p_ok
    xor     r12d, r12d
.Lhbs_p_ok:
    cmp     r12d, 1000
    jle     .Lhbs_p_ok2
    mov     r12d, 1000
.Lhbs_p_ok2:
    mov     dword ptr [rip + hs_boss_permille], r12d
    test    rbx, rbx
    jnz     .Lhbs_copy
    lea     rbx, [rip + hs_default_boss]
.Lhbs_copy:
    lea     rdi, [rip + hs_boss_name]
    mov     rsi, rbx
    mov     edx, 63
    call    hs_strlcpy
    test    eax, eax
    jnz     .Lhbs_empty
    mov     dword ptr [rip + hs_boss_active], 1
    mov     eax, 1
    jmp     .Lhbs_ret
.Lhbs_empty:
    lea     rdi, [rip + hs_boss_name]
    lea     rsi, [rip + hs_default_boss]
    mov     edx, 63
    call    hs_strlcpy
    mov     dword ptr [rip + hs_boss_active], 1
    mov     eax, 1
.Lhbs_ret:
    add     rsp, 8
    pop     r12
    pop     rbx
    ret

# hs_strlcpy(rdi=dst, rsi=src, edx=cap) -> eax length copied
.type hs_strlcpy, @function
hs_strlcpy:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lhsl_ret
    test    rsi, rsi
    jz      .Lhsl_term
.Lhsl_loop:
    cmp     eax, edx
    jae     .Lhsl_term
    mov     cl, byte ptr [rsi + rax]
    test    cl, cl
    jz      .Lhsl_term
    mov     byte ptr [rdi + rax], cl
    inc     eax
    jmp     .Lhsl_loop
.Lhsl_term:
    cmp     eax, edx
    jae     .Lhsl_ret
    mov     byte ptr [rdi + rax], 0
.Lhsl_ret:
    ret

.global hud_boss_clear
.type hud_boss_clear, @function
hud_boss_clear:
    mov     dword ptr [rip + hs_boss_active], 0
    mov     dword ptr [rip + hs_boss_permille], 0
    mov     byte ptr [rip + hs_boss_name], 0
    mov     eax, 1
    ret

.global hud_boss_active
.type hud_boss_active, @function
hud_boss_active:
    mov     eax, dword ptr [rip + hs_boss_active]
    ret

.global hud_boss_permille
.type hud_boss_permille, @function
hud_boss_permille:
    mov     eax, dword ptr [rip + hs_boss_permille]
    ret

.global hud_boss_name
.type hud_boss_name, @function
hud_boss_name:
    lea     rax, [rip + hs_boss_name]
    ret

# ---------------------------------------------------------------------------
.global hud_survival_draw
.type hud_survival_draw, @function
hud_survival_draw:
    # rdi=fb, esi=w, edx=h, rcx=player -> eax 1/0/-1
    test    rdi, rdi
    jz      .Lhsd_bad
    test    esi, esi
    jle     .Lhsd_bad
    test    edx, edx
    jle     .Lhsd_bad
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 136
    # locals: 0 fb, 8 w, 12 h, 16 x0, 20 y0, 24 player
    # 28 health, 32 maxhp, 36 food, 40 xpLevel, 44 xpTotal, 48 armor
    # 52 heartsY, 56 xpY, 60 i, 64 dexbuf[16], 80 textColor? 88 etc
    mov     qword ptr [rsp + 0], rdi
    mov     dword ptr [rsp + 8], esi
    mov     dword ptr [rsp + 12], edx
    mov     qword ptr [rsp + 96], rcx
    # Tiny framebuffers (self-test canvases narrower than the 182 px hotbar)
    # cannot hold the vanilla survival cluster; skip it before any fill.
    cmp     esi, 182
    jl      .Lhsd_done_ok
    cmp     edx, 80
    jl      .Lhsd_done_ok
    test    rcx, rcx
    jz      .Lhsd_done_ok
    # hotbar geometry: x0=(w-182)/2, y0=h-22
    mov     eax, esi
    sub     eax, 182
    sar     eax, 1
    mov     dword ptr [rsp + 16], eax
    mov     eax, edx
    sub     eax, 22
    mov     dword ptr [rsp + 20], eax
    # defaults
    mov     dword ptr [rsp + 28], 0
    mov     dword ptr [rsp + 32], 20
    mov     dword ptr [rsp + 36], 0
    mov     dword ptr [rsp + 40], 0
    mov     dword ptr [rsp + 44], 0
    mov     dword ptr [rsp + 48], 0
    # read player stats
    mov     rdi, qword ptr [rsp + 96]
    call    player_get_health
    mov     dword ptr [rsp + 28], eax
    mov     rdi, qword ptr [rsp + 96]
    call    player_get_max_health
    mov     dword ptr [rsp + 32], eax
    mov     rdi, qword ptr [rsp + 96]
    call    player_get_food
    mov     dword ptr [rsp + 36], eax
    mov     rdi, qword ptr [rsp + 96]
    call    player_get_xp_level
    mov     dword ptr [rsp + 40], eax
    mov     rdi, qword ptr [rsp + 96]
    call    player_get_xp_total
    mov     dword ptr [rsp + 44], eax
    # armor points from occupied armor slots 36..39 (5 each, cap 20)
    mov     rdi, qword ptr [rsp + 96]
    call    player_get_inventory
    test    rax, rax
    jz      .Lhsd_armor_ready
    xor     ecx, ecx
    xor     edx, edx
.Lhsd_armor_loop:
    cmp     ecx, 4
    jge     .Lhsd_armor_done
    mov     esi, ecx
    add     esi, 36
    imul    rsi, rsi, 32
    cmp     dword ptr [rax + rsi], 0
    jle     .Lhsd_armor_next
    add     edx, 5
.Lhsd_armor_next:
    inc     ecx
    jmp     .Lhsd_armor_loop
.Lhsd_armor_done:
    cmp     edx, 20
    jle     .Lhsd_armor_store
    mov     edx, 20
.Lhsd_armor_store:
    mov     dword ptr [rsp + 48], edx
.Lhsd_armor_ready:
    # y positions
    mov     eax, dword ptr [rsp + 20]
    sub     eax, 18
    mov     dword ptr [rsp + 52], eax       # heartsY
    mov     eax, dword ptr [rsp + 20]
    sub     eax, 7
    mov     dword ptr [rsp + 56], eax       # xpY

    # ---- armor row (only if armor > 0) ----
    cmp     dword ptr [rsp + 48], 0
    jle     .Lhsd_hearts
    mov     dword ptr [rsp + 60], 0
.Lhsd_armor_i:
    cmp     dword ptr [rsp + 60], 10
    jge     .Lhsd_hearts
    mov     eax, dword ptr [rsp + 60]
    imul    eax, eax, 2
    mov     ecx, dword ptr [rsp + 48]
    sub     ecx, eax                        # remaining armor points for this icon
    xor     r9d, r9d
    cmp     ecx, 2
    jl      .Lhsd_armor_draw
    mov     r9d, 2
.Lhsd_armor_draw:
    mov     eax, dword ptr [rsp + 60]
    imul    eax, eax, 9
    mov     ecx, dword ptr [rsp + 16]
    add     ecx, eax
    mov     r8d, dword ptr [rsp + 52]
    sub     r8d, 10
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, dword ptr [rsp + 8]
    mov     edx, dword ptr [rsp + 12]
    call    hs_armor
    inc     dword ptr [rsp + 60]
    jmp     .Lhsd_armor_i

.Lhsd_hearts:
    # ---- 10 hearts ----
    mov     dword ptr [rsp + 60], 0
.Lhsd_heart_i:
    cmp     dword ptr [rsp + 60], 10
    jge     .Lhsd_hunger
    mov     eax, dword ptr [rsp + 60]
    imul    eax, eax, 2
    mov     ecx, dword ptr [rsp + 28]
    sub     ecx, eax                        # health remaining
    xor     r9d, r9d                        # empty
    cmp     ecx, 2
    jl      .Lhsd_heart_half_check
    mov     r9d, 2
    jmp     .Lhsd_heart_draw
.Lhsd_heart_half_check:
    cmp     ecx, 1
    jl      .Lhsd_heart_draw
    mov     r9d, 1
.Lhsd_heart_draw:
    mov     eax, dword ptr [rsp + 60]
    imul    eax, eax, 9
    mov     ecx, dword ptr [rsp + 16]
    add     ecx, eax
    mov     r8d, dword ptr [rsp + 52]
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, dword ptr [rsp + 8]
    mov     edx, dword ptr [rsp + 12]
    call    hs_heart
    inc     dword ptr [rsp + 60]
    jmp     .Lhsd_heart_i

.Lhsd_hunger:
    mov     dword ptr [rsp + 60], 0
.Lhsd_hunger_i:
    cmp     dword ptr [rsp + 60], 10
    jge     .Lhsd_xp
    mov     eax, dword ptr [rsp + 60]
    imul    eax, eax, 2
    mov     ecx, dword ptr [rsp + 36]
    sub     ecx, eax
    xor     r9d, r9d
    cmp     ecx, 2
    jl      .Lhsd_hunger_draw
    mov     r9d, 2
.Lhsd_hunger_draw:
    mov     eax, dword ptr [rsp + 60]
    imul    eax, eax, 9
    mov     ecx, dword ptr [rsp + 16]
    add     ecx, 182
    sub     ecx, 90
    add     ecx, eax
    mov     r8d, dword ptr [rsp + 52]
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, dword ptr [rsp + 8]
    mov     edx, dword ptr [rsp + 12]
    call    hs_hunger
    inc     dword ptr [rsp + 60]
    jmp     .Lhsd_hunger_i

.Lhsd_xp:
    # background bar 182x5 at (x0, xpY)
    sub     rsp, 16
    mov     dword ptr [rsp], 5
    mov     dword ptr [rsp + 8], HS_COL_XP_BG
    mov     rdi, qword ptr [rsp + 16 + 0]
    mov     esi, dword ptr [rsp + 16 + 8]
    mov     edx, dword ptr [rsp + 16 + 12]
    mov     ecx, dword ptr [rsp + 16 + 16]
    mov     r8d, dword ptr [rsp + 16 + 56]
    mov     r9d, 182
    call    hs_fill
    add     rsp, 16
    # fill width = 182 * (xpTotal % 100) / 100
    mov     eax, dword ptr [rsp + 44]
    xor     edx, edx
    mov     ecx, 100
    div     ecx
    imul    eax, edx, 182
    xor     edx, edx
    mov     ecx, 100
    div     ecx
    test    eax, eax
    jz      .Lhsd_xp_text
    mov     dword ptr [rsp + 84], eax       # fill width
    sub     rsp, 16
    mov     dword ptr [rsp], 5
    mov     dword ptr [rsp + 8], HS_COL_XP_FILL
    mov     rdi, qword ptr [rsp + 16 + 0]
    mov     esi, dword ptr [rsp + 16 + 8]
    mov     edx, dword ptr [rsp + 16 + 12]
    mov     ecx, dword ptr [rsp + 16 + 16]
    mov     r8d, dword ptr [rsp + 16 + 56]
    mov     r9d, dword ptr [rsp + 16 + 84]
    call    hs_fill
    add     rsp, 16
.Lhsd_xp_text:
    # level number via dbg_int_to_dec, centered above the XP bar
    lea     rdi, [rsp + 64]
    mov     esi, dword ptr [rsp + 40]
    call    dbg_int_to_dec
    test    eax, eax
    js      .Lhsd_boss
    lea     rdi, [rsp + 64]
    mov     esi, 1
    call    font_text_width
    test    eax, eax
    js      .Lhsd_boss
    mov     ecx, dword ptr [rsp + 8]
    sub     ecx, eax
    sar     ecx, 1
    mov     r8d, dword ptr [rsp + 52]
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, dword ptr [rsp + 8]
    mov     edx, dword ptr [rsp + 12]
    lea     r9, [rsp + 64]
    sub     rsp, 16
    mov     dword ptr [rsp], 0xFFFFFFFF
    mov     dword ptr [rsp + 8], 1
    call    font_draw_text
    add     rsp, 16

.Lhsd_boss:
    cmp     dword ptr [rip + hs_boss_active], 0
    je      .Lhsd_done_ok
    # bar: 182x5 top-centered at y=28; name centered at y=16
    mov     eax, dword ptr [rsp + 8]
    sub     eax, 182
    sar     eax, 1
    mov     dword ptr [rsp + 88], eax       # boss x
    sub     rsp, 16
    mov     dword ptr [rsp], 5
    mov     dword ptr [rsp + 8], HS_COL_BAR_BG
    mov     rdi, qword ptr [rsp + 16 + 0]
    mov     esi, dword ptr [rsp + 16 + 8]
    mov     edx, dword ptr [rsp + 16 + 12]
    mov     ecx, dword ptr [rsp + 16 + 88]
    mov     r8d, 28
    mov     r9d, 182
    call    hs_fill
    add     rsp, 16
    mov     eax, dword ptr [rip + hs_boss_permille]
    imul    eax, eax, 182
    xor     edx, edx
    mov     ecx, 1000
    div     ecx
    test    eax, eax
    jz      .Lhsd_boss_text
    mov     dword ptr [rsp + 92], eax
    sub     rsp, 16
    mov     dword ptr [rsp], 5
    mov     dword ptr [rsp + 8], HS_COL_BAR_FILL
    mov     rdi, qword ptr [rsp + 16 + 0]
    mov     esi, dword ptr [rsp + 16 + 8]
    mov     edx, dword ptr [rsp + 16 + 12]
    mov     ecx, dword ptr [rsp + 16 + 88]
    mov     r8d, 28
    mov     r9d, dword ptr [rsp + 16 + 92]
    call    hs_fill
    add     rsp, 16
.Lhsd_boss_text:
    lea     rdi, [rip + hs_boss_name]
    mov     esi, 1
    call    font_text_width
    test    eax, eax
    js      .Lhsd_done_ok
    mov     ecx, dword ptr [rsp + 8]
    sub     ecx, eax
    sar     ecx, 1
    mov     r8d, 16
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, dword ptr [rsp + 8]
    mov     edx, dword ptr [rsp + 12]
    lea     r9, [rip + hs_boss_name]
    sub     rsp, 16
    mov     dword ptr [rsp], 0xFFFFFFFF
    mov     dword ptr [rsp + 8], 1
    call    font_draw_text
    add     rsp, 16
.Lhsd_done_ok:
    mov     eax, 1
    jmp     .Lhsd_ret
.Lhsd_bad:
    mov     eax, -1
    ret
.Lhsd_ret:
    add     rsp, 136
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
