.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 phase 12 - Brewing stand recipes and state machine
#
# Potion ids 0..39 (base forms), 40..79 (splash = base + 40),
# 80..119 (lingering = base + 80).
#   0 water              1 awkward            2 mundane
#   3 thick              4 weakness           5 weakness_long
#   6 night_vision       7 night_vision_long  8 invisibility
#   9 invisibility_long  10 leaping           11 leaping_strong
#   12 leaping_long      13 fire_resistance   14 fire_resistance_long
#   15 swiftness         16 swiftness_strong  17 swiftness_long
#   18 slowness          19 slowness_long     20 healing
#   21 healing_strong    22 harming           23 harming_strong
#   24 poison            25 poison_strong     26 poison_long
#   27 regeneration      28 regen_strong      29 regen_long
#   30 strength          31 strength_strong   32 strength_long
#   33 turtle_master     34 turtle_strong     35 turtle_long
#   36 water_breathing   37 water_breathing_long
#   38 slow_falling      39 slow_falling_long
#
# Ingredient ids 0..16:
#   0 nether_wart, 1 redstone, 2 glowstone, 3 fermented_spider_eye,
#   4 gunpowder, 5 dragon_breath, 6 sugar, 7 rabbit_foot,
#   8 glistering_melon, 9 spider_eye, 10 ghast_tear, 11 magma_cream,
#   12 blaze_powder, 13 golden_carrot, 14 pufferfish, 15 turtle_shell,
#   16 phantom_membrane
#
# BrewingStand (32 bytes):
#   +0 potions[3] dword (water by default)
#   +12 ingredient dword (-1 idle)
#   +16 fuel dword (blaze powder count)
#   +20 brewTime dword (ticks remaining, 400 when active)
#   +24 pad qword
#
# API:
#   brewing_apply(edi=potionId, esi=ingredientId) -> eax newPotionId or -1
#   brewing_potion_valid(edi=id) -> 1/0
#   brewing_base_id(edi=id) -> eax id%40 or -1
#   brewing_is_splash(edi=id) -> 0/1
#   brewing_is_lingering(edi=id) -> 0/1
#   brewing_duration(edi=id) -> eax ticks or -1
#   brewing_amplifier(edi=id) -> eax 0/1 or -1
#   brewing_effect_id(edi=id) -> eax effect id (potion.asm) or -1
#   brewing_stand_create() -> ptr
#   brewing_stand_set_potion(rdi=stand, esi=slot 0..2, edx=potionId) -> 1/0
#   brewing_stand_get_potion(rdi=stand, esi=slot) -> eax or -1
#   brewing_stand_set_fuel(rdi=stand, esi=count 0..64) -> 1/0
#   brewing_stand_get_fuel(rdi=stand) -> eax or -1
#   brewing_stand_start(rdi=stand, esi=ingredientId) -> 1 started,
#       2 no valid reaction, 0 invalid/busy/no fuel
#   brewing_stand_result_at(rdi=stand, esi=slot) -> eax or -1
#   brewing_stand_tick(rdi=stand, esi=ticks) -> eax remaining brewTime
#   brewing_stand_is_active(rdi=stand) -> 0/1
#   brewing_stand_ingredient(rdi=stand) -> eax or -1
#   brewing_stand_brew_time(rdi=stand) -> eax or -1
#   brewing_stand_cancel(rdi=stand) -> 1/0
# ---------------------------------------------------------------------------

.equ BS_POTIONS, 0
.equ BS_INGREDIENT, 12
.equ BS_FUEL, 16
.equ BS_TIME, 20
.equ BS_BYTES, 32
.equ BS_BREW_TICKS, 400

.section .rodata
.align 4
# transition triples: from, ingredient, to
brew_table:
    .long 0,0,1,   0,1,2,   0,2,3,   0,3,4
    .long 1,6,15,  1,7,10,  1,8,20,  1,9,24,  1,10,27, 1,11,13
    .long 1,12,30, 1,13,6,  1,14,36, 1,15,33, 1,16,38
    .long 4,1,5,   6,1,7,   8,1,9,   10,1,12, 13,1,14
    .long 15,1,17, 18,1,19, 24,1,26, 27,1,29, 30,1,32
    .long 33,1,35, 36,1,37, 38,1,39
    .long 10,2,11, 15,2,16, 20,2,21, 22,2,23, 24,2,25
    .long 27,2,28, 30,2,31, 33,2,34
    .long 6,3,8,   7,3,8,   10,3,18, 11,3,18, 12,3,18
    .long 15,3,18, 16,3,18, 17,3,18, 20,3,22, 21,3,22
    .long 24,3,22, 25,3,22, 26,3,22
brew_table_end:

.align 4
# base duration ticks for ids 0..39
brew_duration_tab:
    .long 0, 0, 0, 0, 1800, 4800
    .long 3600, 9600, 3600, 9600, 3600, 1800, 9600
    .long 3600, 9600, 3600, 1800, 9600, 1800, 4800
    .long 0, 0, 0, 0, 900, 432, 1800, 900, 450, 1800
    .long 3600, 1800, 9600, 400, 400, 800, 3600, 9600
    .long 1800, 4800

.align 4
# amplifier 1 for strong variants
brew_amp_tab:
    .long 0,0,0,0,0,0,0,0,0,0,0,1,0,0,0,0,1,0,0,0
    .long 0,1,0,1,0,1,0,0,1,0,0,1,0,0,1,0,0,0,0,0

.align 1
# effect mapping for ids 0..39, 0xFF = none
brew_fx_tab:
    .byte 0xFF,0xFF,0xFF,0xFF,17,17,15,15,13,13,7,7,7,11,11
    .byte 0,0,0,1,1,5,5,6,6,18,18,18,9,9,9,4,4,4
    .byte 10,10,10,12,12,27,27

.section .text

.global brewing_potion_valid
.type brewing_potion_valid, @function
# edi=id -> 1/0 (0..119)
brewing_potion_valid:
    xor     eax, eax
    cmp     edi, 119
    ja      .Lbpv_ret
    test    edi, edi
    js      .Lbpv_ret
    mov     eax, 1
.Lbpv_ret:
    ret

.global brewing_apply
.type brewing_apply, @function
# edi=potionId, esi=ingredientId -> eax new id or -1
brewing_apply:
    mov     eax, -1
    test    edi, edi
    js      .Lbpa_ret
    cmp     edi, 119
    ja      .Lbpa_ret
    test    esi, esi
    js      .Lbpa_ret
    cmp     esi, 16
    ja      .Lbpa_ret
    # gunpowder: base 0..39 -> splash
    cmp     esi, 4
    jne     .Lbpa_chk_breath
    cmp     edi, 39
    ja      .Lbpa_ret
    lea     eax, [rdi + 40]
    ret
.Lbpa_chk_breath:
    cmp     esi, 5
    jne     .Lbpa_chk_table
    cmp     edi, 40
    jb      .Lbpa_ret
    cmp     edi, 79
    ja      .Lbpa_ret
    lea     eax, [rdi + 40]
    ret
.Lbpa_chk_table:
    # table lookup only for base ids 0..39
    cmp     edi, 39
    ja      .Lbpa_ret
    lea     rcx, [rip + brew_table]
    lea     rdx, [rip + brew_table_end]
.Lbpa_loop:
    cmp     rcx, rdx
    jae     .Lbpa_ret
    cmp     dword ptr [rcx], edi
    jne     .Lbpa_next
    cmp     dword ptr [rcx + 4], esi
    jne     .Lbpa_next
    mov     eax, dword ptr [rcx + 8]
    ret
.Lbpa_next:
    add     rcx, 12
    jmp     .Lbpa_loop
.Lbpa_ret:
    ret

.global brewing_base_id
.type brewing_base_id, @function
brewing_base_id:
    mov     eax, -1
    cmp     edi, 119
    ja      .Lbpb_ret
    test    edi, edi
    js      .Lbpb_ret
    mov     eax, edi
    xor     edx, edx
    mov     ecx, 40
    div     ecx
    mov     eax, edx
.Lbpb_ret:
    ret

.global brewing_is_splash
.type brewing_is_splash, @function
brewing_is_splash:
    xor     eax, eax
    cmp     edi, 40
    jb      .Lbpis_ret
    cmp     edi, 79
    ja      .Lbpis_ret
    mov     eax, 1
.Lbpis_ret:
    ret

.global brewing_is_lingering
.type brewing_is_lingering, @function
brewing_is_lingering:
    xor     eax, eax
    cmp     edi, 80
    jb      .Lbpil_ret
    cmp     edi, 119
    ja      .Lbpil_ret
    mov     eax, 1
.Lbpil_ret:
    ret

.global brewing_duration
.type brewing_duration, @function
# edi=id -> ticks (splash 3/4, lingering 1/4) or -1
brewing_duration:
    mov     eax, -1
    test    edi, edi
    js      .Lbpd_ret
    cmp     edi, 119
    ja      .Lbpd_ret
    mov     eax, edi
    xor     edx, edx
    mov     ecx, 40
    div     ecx                     # eax = form (0/1/2), edx = base
    lea     rcx, [rip + brew_duration_tab]
    mov     eax, dword ptr [rcx + rdx*4]
    test    eax, eax
    jz      .Lbpd_ret
    cmp     edi, 40
    jb      .Lbpd_ret                # base
    cmp     edi, 79
    jbe     .Lbpd_splash
    # lingering = base / 4
    shr     eax, 2
    ret
.Lbpd_splash:
    # splash = base * 3 / 4
    lea     ecx, [rax + rax*2]
    shr     ecx, 2
    mov     eax, ecx
.Lbpd_ret:
    ret

.global brewing_amplifier
.type brewing_amplifier, @function
brewing_amplifier:
    mov     eax, -1
    test    edi, edi
    js      .Lbpam_ret
    cmp     edi, 119
    ja      .Lbpam_ret
    mov     eax, edi
    xor     edx, edx
    mov     ecx, 40
    div     ecx
    lea     rcx, [rip + brew_amp_tab]
    mov     eax, dword ptr [rcx + rdx*4]
.Lbpam_ret:
    ret

.global brewing_effect_id
.type brewing_effect_id, @function
brewing_effect_id:
    mov     eax, -1
    test    edi, edi
    js      .Lbpfe_ret
    cmp     edi, 119
    ja      .Lbpfe_ret
    mov     eax, edi
    xor     edx, edx
    mov     ecx, 40
    div     ecx
    lea     rcx, [rip + brew_fx_tab]
    movzx   eax, byte ptr [rcx + rdx]
    cmp     eax, 0xFF
    jne     .Lbpfe_ret
    mov     eax, -1
.Lbpfe_ret:
    ret

# ---------------------------------------------------------------------------
# BrewingStand
# ---------------------------------------------------------------------------
.global brewing_stand_create
.type brewing_stand_create, @function
brewing_stand_create:
    sub     rsp, 8
    mov     edi, BS_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Lbsc_ret
    mov     rdi, rax
    xor     esi, esi
    mov     edx, BS_BYTES
    call    rt_memset                # rax = dst
    mov     dword ptr [rax + BS_INGREDIENT], -1
.Lbsc_ret:
    add     rsp, 8
    ret

# helper: slot address; rdi=stand, esi=slot -> rax or 0
.type bs_slot_ptr, @function
bs_slot_ptr:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbslot_ret
    cmp     esi, 2
    ja      .Lbslot_ret
    test    esi, esi
    js      .Lbslot_ret
    lea     rax, [rdi + rsi*4]
.Lbslot_ret:
    ret

.global brewing_stand_set_potion
.type brewing_stand_set_potion, @function
# rdi=stand, esi=slot, edx=potionId -> 1/0
brewing_stand_set_potion:
    cmp     edx, 119
    ja      .Lbssp_fail
    test    edx, edx
    js      .Lbssp_fail
    mov     r8d, edx
    call    bs_slot_ptr
    test    rax, rax
    jz      .Lbssp_fail
    mov     dword ptr [rax], r8d
    mov     eax, 1
    ret
.Lbssp_fail:
    xor     eax, eax
    ret

.global brewing_stand_get_potion
.type brewing_stand_get_potion, @function
brewing_stand_get_potion:
    call    bs_slot_ptr
    test    rax, rax
    jz      .Lbsgp_bad
    mov     eax, dword ptr [rax]
    ret
.Lbsgp_bad:
    mov     eax, -1
    ret

.global brewing_stand_set_fuel
.type brewing_stand_set_fuel, @function
brewing_stand_set_fuel:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbssf_ret
    cmp     esi, 64
    ja      .Lbssf_ret
    test    esi, esi
    js      .Lbssf_ret
    mov     dword ptr [rdi + BS_FUEL], esi
    mov     eax, 1
.Lbssf_ret:
    ret

.global brewing_stand_get_fuel
.type brewing_stand_get_fuel, @function
brewing_stand_get_fuel:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lbsgf_ret
    mov     eax, dword ptr [rdi + BS_FUEL]
.Lbsgf_ret:
    ret

.global brewing_stand_result_at
.type brewing_stand_result_at, @function
# rdi=stand, esi=slot -> eax new potion or -1
brewing_stand_result_at:
    test    rdi, rdi
    jz      .Lbsra_bad
    cmp     esi, 2
    ja      .Lbsra_bad
    test    esi, esi
    js      .Lbsra_bad
    mov     ecx, dword ptr [rdi + BS_INGREDIENT]
    test    ecx, ecx
    js      .Lbsra_bad
    mov     edi, dword ptr [rdi + rsi*4]
    mov     esi, ecx
    jmp     brewing_apply
.Lbsra_bad:
    mov     eax, -1
    ret

.global brewing_stand_start
.type brewing_stand_start, @function
# rdi=stand, esi=ingredientId -> 1 started, 2 no reaction, 0 invalid/busy/fuel
brewing_stand_start:
    push    rbx
    push    rbp
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12d, esi
    test    rbx, rbx
    jz      .Lbss0
    cmp     dword ptr [rbx + BS_TIME], 0
    jne     .Lbss0
    test    r12d, r12d
    js      .Lbss0
    cmp     r12d, 16
    ja      .Lbss0
    cmp     dword ptr [rbx + BS_FUEL], 0
    jle     .Lbss0
    xor     r13d, r13d
.Lbss_chk:
    cmp     r13d, 3
    jae     .Lbss_none
    mov     edi, dword ptr [rbx + r13*4]
    mov     esi, r12d
    call    brewing_apply
    cmp     eax, -1
    jne     .Lbss_go
    inc     r13d
    jmp     .Lbss_chk
.Lbss_go:
    mov     dword ptr [rbx + BS_INGREDIENT], r12d
    mov     dword ptr [rbx + BS_TIME], BS_BREW_TICKS
    dec     dword ptr [rbx + BS_FUEL]
    mov     eax, 1
    jmp     .Lbss_ret
.Lbss_none:
    mov     eax, 2
    jmp     .Lbss_ret
.Lbss0:
    xor     eax, eax
.Lbss_ret:
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global brewing_stand_tick
.type brewing_stand_tick, @function
# rdi=stand, esi=ticks -> remaining brewTime
brewing_stand_tick:
    push    rbx
    push    rbp
    push    r12
    push    r13
    mov     rbx, rdi
    test    rbx, rbx
    jz      .Lbst_zero
    mov     eax, dword ptr [rbx + BS_TIME]
    test    eax, eax
    jz      .Lbst_zero
    test    esi, esi
    jle     .Lbst_ret_cur
    cmp     esi, eax
    jae     .Lbst_finish
    sub     eax, esi
    mov     dword ptr [rbx + BS_TIME], eax
    jmp     .Lbst_ret
.Lbst_ret_cur:
    jmp     .Lbst_ret
.Lbst_finish:
    mov     ebp, dword ptr [rbx + BS_INGREDIENT]
    xor     r12d, r12d
.Lbst_loop:
    cmp     r12d, 3
    jae     .Lbst_done
    mov     edi, dword ptr [rbx + r12*4]
    mov     esi, ebp
    call    brewing_apply
    cmp     eax, -1
    je      .Lbst_next
    mov     dword ptr [rbx + r12*4], eax
.Lbst_next:
    inc     r12d
    jmp     .Lbst_loop
.Lbst_done:
    mov     dword ptr [rbx + BS_TIME], 0
    mov     dword ptr [rbx + BS_INGREDIENT], -1
.Lbst_zero:
    xor     eax, eax
    jmp     .Lbst_ret
.Lbst_ret:
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global brewing_stand_is_active
.type brewing_stand_is_active, @function
brewing_stand_is_active:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbsia_ret
    cmp     dword ptr [rdi + BS_TIME], 0
    setne   al
    movzx   eax, al
.Lbsia_ret:
    ret

.global brewing_stand_ingredient
.type brewing_stand_ingredient, @function
brewing_stand_ingredient:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lbsi_ret
    mov     eax, dword ptr [rdi + BS_INGREDIENT]
.Lbsi_ret:
    ret

.global brewing_stand_brew_time
.type brewing_stand_brew_time, @function
brewing_stand_brew_time:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lbstime_ret
    mov     eax, dword ptr [rdi + BS_TIME]
.Lbstime_ret:
    ret

.global brewing_stand_cancel
.type brewing_stand_cancel, @function
brewing_stand_cancel:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbsca_ret
    cmp     dword ptr [rdi + BS_TIME], 0
    je      .Lbsca_ret
    mov     dword ptr [rdi + BS_TIME], 0
    mov     dword ptr [rdi + BS_INGREDIENT], -1
    mov     eax, 1
.Lbsca_ret:
    ret

.section .note.GNU-stack,"",@progbits
