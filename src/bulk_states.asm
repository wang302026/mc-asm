.intel_syntax noprefix

# bulk_states — shared engine + macro-generated API wrappers for Bulk1/Bulk2 (766 modules)
# Architecture:
#   * Object (16B): u32 level @0, u32 flag @4, reserved 8B.
#   * Wire  (24B): u32 magic @0, u32 level @4, u32 flag @8, reserved 12B zero.
#   * Engine owns all behavior; each BULK_MOD emits 14 ABI-compatible entry stubs only.
#   * magic/max are immediate arguments per stub, so each prefix remains unique and
#     serialize/deserialize performs the same 24-byte validation as before.

.section .text

.global bulk_sm_create
.type bulk_sm_create, @function
bulk_sm_create:
    sub     rsp, 8
    mov     edi, 16
    call    rt_alloc
    test    rax, rax
    jz      .Lbsm_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lbsm_cr_ret:
    add     rsp, 8
    ret

.global bulk_sm_get_level
.type bulk_sm_get_level, @function
bulk_sm_get_level:
    test    rdi, rdi
    jz      .Lbsm_gl_bad
    mov     eax, dword ptr [rdi]
    ret
.Lbsm_gl_bad:
    mov     eax, -1
    ret

.global bulk_sm_get_flag
.type bulk_sm_get_flag, @function
bulk_sm_get_flag:
    test    rdi, rdi
    jz      .Lbsm_gf_bad
    mov     eax, dword ptr [rdi + 4]
    ret
.Lbsm_gf_bad:
    mov     eax, -1
    ret

# bulk_sm_advance(obj, max) — rsi = max
.global bulk_sm_advance
.type bulk_sm_advance, @function
bulk_sm_advance:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbsm_adv_ret
    mov     ecx, dword ptr [rdi]
    cmp     ecx, esi
    jae     .Lbsm_adv_ret
    inc     ecx
    mov     dword ptr [rdi], ecx
    mov     eax, 1
.Lbsm_adv_ret:
    ret

.global bulk_sm_decay
.type bulk_sm_decay, @function
bulk_sm_decay:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbsm_dec_ret
    mov     ecx, dword ptr [rdi]
    test    ecx, ecx
    jz      .Lbsm_dec_ret
    dec     ecx
    mov     dword ptr [rdi], ecx
    mov     eax, 1
.Lbsm_dec_ret:
    ret

.global bulk_sm_toggle_flag
.type bulk_sm_toggle_flag, @function
bulk_sm_toggle_flag:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbsm_tog_ret
    mov     ecx, dword ptr [rdi + 4]
    xor     ecx, 1
    mov     dword ptr [rdi + 4], ecx
    mov     eax, 1
.Lbsm_tog_ret:
    ret

.global bulk_sm_set_flag
.type bulk_sm_set_flag, @function
bulk_sm_set_flag:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbsm_sf_ret
    cmp     esi, 1
    ja      .Lbsm_sf_ret
    mov     dword ptr [rdi + 4], esi
    mov     eax, 1
.Lbsm_sf_ret:
    ret

# bulk_sm_is_max(obj, max) — rsi = max
.global bulk_sm_is_max
.type bulk_sm_is_max, @function
bulk_sm_is_max:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbsm_im_ret
    cmp     dword ptr [rdi], esi
    sete    al
.Lbsm_im_ret:
    ret

.global bulk_sm_reset
.type bulk_sm_reset, @function
bulk_sm_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbsm_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lbsm_rs_ret:
    ret

.global bulk_sm_copy
.type bulk_sm_copy, @function
bulk_sm_copy:
    test    rdi, rdi
    jz      .Lbsm_cp_bad
    test    rsi, rsi
    jz      .Lbsm_cp_bad
    mov     edx, 16
    call    rt_memcpy
    mov     eax, 1
    ret
.Lbsm_cp_bad:
    xor     eax, eax
    ret

.global bulk_sm_equals
.type bulk_sm_equals, @function
bulk_sm_equals:
    cmp     rdi, rsi
    je      .Lbsm_eq_yes
    test    rdi, rdi
    jz      .Lbsm_eq_no
    test    rsi, rsi
    jz      .Lbsm_eq_no
    mov     eax, dword ptr [rdi]
    cmp     eax, dword ptr [rsi]
    jne     .Lbsm_eq_no
    mov     eax, dword ptr [rdi + 4]
    cmp     eax, dword ptr [rsi + 4]
    jne     .Lbsm_eq_no
.Lbsm_eq_yes:
    mov     eax, 1
    ret
.Lbsm_eq_no:
    xor     eax, eax
    ret

.global bulk_sm_clear
.type bulk_sm_clear, @function
bulk_sm_clear:
    test    rdi, rdi
    jz      .Lbsm_cl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lbsm_cl_ret:
    ret

# bulk_sm_serialize(obj, out, cap, magic, max) — rdi,rsi,edx,ecx,r8d
.global bulk_sm_serialize
.type bulk_sm_serialize, @function
bulk_sm_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbsm_ser_ret
    test    rsi, rsi
    jz      .Lbsm_ser_ret
    cmp     edx, 24
    jl      .Lbsm_ser_ret
    mov     r9d, dword ptr [rdi]
    cmp     r9d, r8d
    ja      .Lbsm_ser_ret
    mov     r10d, dword ptr [rdi + 4]
    cmp     r10d, 1
    ja      .Lbsm_ser_ret
    mov     dword ptr [rsi + 0], ecx
    mov     dword ptr [rsi + 4], r9d
    mov     dword ptr [rsi + 8], r10d
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, 24
.Lbsm_ser_ret:
    ret

# bulk_sm_deserialize(buf, len, magic, max) — rdi,esi,edx,ecx
.global bulk_sm_deserialize
.type bulk_sm_deserialize, @function
bulk_sm_deserialize:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbsm_de_ret
    cmp     esi, 24
    jl      .Lbsm_de_ret
    mov     r14d, edx
    mov     r15d, ecx
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], r14d
    jne     .Lbsm_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, r15d
    ja      .Lbsm_de_no
    mov     r12d, ecx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, 1
    ja      .Lbsm_de_no
    mov     r13d, ecx
    call    bulk_sm_create
    test    rax, rax
    jz      .Lbsm_de_ret
    mov     dword ptr [rax + 0], r12d
    mov     dword ptr [rax + 4], r13d
    jmp     .Lbsm_de_ret
.Lbsm_de_no:
    xor     eax, eax
.Lbsm_de_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.macro BULK_MOD name, p, mx, mg
.set \p\()_SIZE, 16
.set \p\()_WIRE, 24
.set \p\()_MAGIC, \mg
.set \p\()_LEVEL, 0
.set \p\()_LEVEL_MAX, \mx
.set \p\()_FLAG, 4
.set \p\()_FLAG_MAX, 1

.global \name\()_create
.type \name\()_create, @function
\name\()_create:
    jmp     bulk_sm_create

.global \name\()_get_level
.type \name\()_get_level, @function
\name\()_get_level:
    jmp     bulk_sm_get_level

.global \name\()_get_flag
.type \name\()_get_flag, @function
\name\()_get_flag:
    jmp     bulk_sm_get_flag

.global \name\()_advance
.type \name\()_advance, @function
\name\()_advance:
    mov     esi, \mx
    jmp     bulk_sm_advance

.global \name\()_decay
.type \name\()_decay, @function
\name\()_decay:
    jmp     bulk_sm_decay

.global \name\()_toggle_flag
.type \name\()_toggle_flag, @function
\name\()_toggle_flag:
    jmp     bulk_sm_toggle_flag

.global \name\()_set_flag
.type \name\()_set_flag, @function
\name\()_set_flag:
    jmp     bulk_sm_set_flag

.global \name\()_is_max
.type \name\()_is_max, @function
\name\()_is_max:
    mov     esi, \mx
    jmp     bulk_sm_is_max

.global \name\()_reset
.type \name\()_reset, @function
\name\()_reset:
    jmp     bulk_sm_reset

.global \name\()_copy
.type \name\()_copy, @function
\name\()_copy:
    jmp     bulk_sm_copy

.global \name\()_equals
.type \name\()_equals, @function
\name\()_equals:
    jmp     bulk_sm_equals

.global \name\()_clear
.type \name\()_clear, @function
\name\()_clear:
    jmp     bulk_sm_clear

.global \name\()_serialize
.type \name\()_serialize, @function
\name\()_serialize:
    mov     ecx, \mg
    mov     r8d, \mx
    jmp     bulk_sm_serialize

.global \name\()_deserialize
.type \name\()_deserialize, @function
\name\()_deserialize:
    mov     edx, \mg
    mov     ecx, \mx
    jmp     bulk_sm_deserialize
.endm


BULK_MOD oak_sapling_state, AAA, 7, 0x41414131
BULK_MOD oak_sapling_tick, AAB, 15, 0x42414131
BULK_MOD oak_sapling_power, AAC, 3, 0x43414131
BULK_MOD oak_sapling_charge, AAD, 31, 0x44414131
BULK_MOD oak_sapling_level, AAE, 5, 0x45414131
BULK_MOD oak_sapling_phase, AAF, 11, 0x46414131
BULK_MOD oak_sapling_timer, AAG, 7, 0x47414131
BULK_MOD oak_sapling_stage, AAH, 15, 0x48414131
BULK_MOD oak_sapling_progress, AAI, 3, 0x49414131
BULK_MOD oak_sapling_cooldown, AAJ, 31, 0x4a414131
BULK_MOD oak_sapling_age, AAK, 5, 0x4b414131
BULK_MOD oak_sapling_moisture, AAL, 11, 0x4c414131
BULK_MOD oak_sapling_heat, AAM, 7, 0x4d414131
BULK_MOD oak_sapling_open, AAN, 15, 0x4e414131
BULK_MOD oak_sapling_lit, AAO, 3, 0x4f414131
BULK_MOD oak_sapling_bloom, AAP, 31, 0x50414131
BULK_MOD oak_sapling_growth, AAQ, 5, 0x51414131
BULK_MOD oak_sapling_decay, AAR, 11, 0x52414131
BULK_MOD oak_sapling_fuse, AAS, 7, 0x53414131
BULK_MOD spruce_sapling_state, AAT, 15, 0x54414131
BULK_MOD spruce_sapling_tick, AAU, 3, 0x55414131
BULK_MOD spruce_sapling_power, AAV, 31, 0x56414131
BULK_MOD spruce_sapling_charge, AAW, 5, 0x57414131
BULK_MOD spruce_sapling_level, AAX, 11, 0x58414131
BULK_MOD spruce_sapling_phase, AAY, 7, 0x59414131
BULK_MOD spruce_sapling_timer, AAZ, 15, 0x5a414131
BULK_MOD spruce_sapling_stage, ABA, 3, 0x41424131
BULK_MOD spruce_sapling_progress, ABB, 31, 0x42424131
BULK_MOD spruce_sapling_cooldown, ABC, 5, 0x43424131
BULK_MOD spruce_sapling_age, ABD, 11, 0x44424131
BULK_MOD spruce_sapling_moisture, ABE, 7, 0x45424131
BULK_MOD spruce_sapling_heat, ABF, 15, 0x46424131
BULK_MOD spruce_sapling_open, ABG, 3, 0x47424131
BULK_MOD spruce_sapling_lit, ABH, 31, 0x48424131
BULK_MOD spruce_sapling_bloom, ABI, 5, 0x49424131
BULK_MOD spruce_sapling_growth, ABJ, 11, 0x4a424131
BULK_MOD spruce_sapling_decay, ABK, 7, 0x4b424131
BULK_MOD spruce_sapling_fuse, ABL, 15, 0x4c424131
BULK_MOD birch_sapling_state, ABM, 3, 0x4d424131
BULK_MOD birch_sapling_tick, ABN, 31, 0x4e424131
BULK_MOD birch_sapling_power, ABO, 5, 0x4f424131
BULK_MOD birch_sapling_charge, ABP, 11, 0x50424131
BULK_MOD birch_sapling_level, ABQ, 7, 0x51424131
BULK_MOD birch_sapling_phase, ABR, 15, 0x52424131
BULK_MOD birch_sapling_timer, ABS, 3, 0x53424131
BULK_MOD birch_sapling_stage, ABT, 31, 0x54424131
BULK_MOD birch_sapling_progress, ABU, 5, 0x55424131
BULK_MOD birch_sapling_cooldown, ABV, 11, 0x56424131
BULK_MOD birch_sapling_age, ABW, 7, 0x57424131
BULK_MOD birch_sapling_moisture, ABX, 15, 0x58424131
BULK_MOD birch_sapling_heat, ABY, 3, 0x59424131
BULK_MOD birch_sapling_open, ABZ, 31, 0x5a424131
BULK_MOD birch_sapling_lit, ACA, 5, 0x41434131
BULK_MOD birch_sapling_bloom, ACB, 11, 0x42434131
BULK_MOD birch_sapling_growth, ACC, 7, 0x43434131
BULK_MOD birch_sapling_decay, ACD, 15, 0x44434131
BULK_MOD birch_sapling_fuse, ACE, 3, 0x45434131
BULK_MOD jungle_sapling_state, ACF, 31, 0x46434131
BULK_MOD jungle_sapling_tick, ACG, 5, 0x47434131
BULK_MOD jungle_sapling_power, ACH, 11, 0x48434131
BULK_MOD jungle_sapling_charge, ACI, 7, 0x49434131
BULK_MOD jungle_sapling_level, ACJ, 15, 0x4a434131
BULK_MOD jungle_sapling_phase, ACK, 3, 0x4b434131
BULK_MOD jungle_sapling_timer, ACL, 31, 0x4c434131
BULK_MOD jungle_sapling_stage, ACM, 5, 0x4d434131
BULK_MOD jungle_sapling_progress, ACN, 11, 0x4e434131
BULK_MOD jungle_sapling_cooldown, ACO, 7, 0x4f434131
BULK_MOD jungle_sapling_age, ACP, 15, 0x50434131
BULK_MOD jungle_sapling_moisture, ACQ, 3, 0x51434131
BULK_MOD jungle_sapling_heat, ACR, 31, 0x52434131
BULK_MOD jungle_sapling_open, ACS, 5, 0x53434131
BULK_MOD jungle_sapling_lit, ACT, 11, 0x54434131
BULK_MOD jungle_sapling_bloom, ACU, 7, 0x55434131
BULK_MOD jungle_sapling_growth, ACV, 15, 0x56434131
BULK_MOD jungle_sapling_decay, ACW, 3, 0x57434131
BULK_MOD jungle_sapling_fuse, ACX, 31, 0x58434131
BULK_MOD acacia_sapling_state, ACY, 5, 0x59434131
BULK_MOD acacia_sapling_tick, ACZ, 11, 0x5a434131
BULK_MOD acacia_sapling_power, ADA, 7, 0x41444131
BULK_MOD acacia_sapling_charge, ADB, 15, 0x42444131
BULK_MOD acacia_sapling_level, ADC, 3, 0x43444131
BULK_MOD acacia_sapling_phase, ADD, 31, 0x44444131
BULK_MOD acacia_sapling_timer, ADE, 5, 0x45444131
BULK_MOD acacia_sapling_stage, ADF, 11, 0x46444131
BULK_MOD acacia_sapling_progress, ADG, 7, 0x47444131
BULK_MOD acacia_sapling_cooldown, ADH, 15, 0x48444131
BULK_MOD acacia_sapling_age, ADI, 3, 0x49444131
BULK_MOD acacia_sapling_moisture, ADJ, 31, 0x4a444131
BULK_MOD acacia_sapling_heat, ADK, 5, 0x4b444131
BULK_MOD acacia_sapling_open, ADL, 11, 0x4c444131
BULK_MOD acacia_sapling_lit, ADM, 7, 0x4d444131
BULK_MOD acacia_sapling_bloom, ADN, 15, 0x4e444131
BULK_MOD acacia_sapling_growth, ADO, 3, 0x4f444131
BULK_MOD acacia_sapling_decay, ADP, 31, 0x50444131
BULK_MOD acacia_sapling_fuse, ADQ, 5, 0x51444131
BULK_MOD dark_oak_sapling_state, ADR, 11, 0x52444131
BULK_MOD dark_oak_sapling_tick, ADS, 7, 0x53444131
BULK_MOD dark_oak_sapling_power, ADT, 15, 0x54444131
BULK_MOD dark_oak_sapling_charge, ADU, 3, 0x55444131
BULK_MOD dark_oak_sapling_level, ADV, 31, 0x56444131
BULK_MOD dark_oak_sapling_phase, ADW, 5, 0x57444131
BULK_MOD dark_oak_sapling_timer, ADX, 11, 0x58444131
BULK_MOD dark_oak_sapling_stage, ADY, 7, 0x59444131
BULK_MOD dark_oak_sapling_progress, ADZ, 15, 0x5a444131
BULK_MOD dark_oak_sapling_cooldown, AEA, 3, 0x41454131
BULK_MOD dark_oak_sapling_age, AEB, 31, 0x42454131
BULK_MOD dark_oak_sapling_moisture, AEC, 5, 0x43454131
BULK_MOD dark_oak_sapling_heat, AED, 11, 0x44454131
BULK_MOD dark_oak_sapling_open, AEE, 7, 0x45454131
BULK_MOD dark_oak_sapling_lit, AEF, 15, 0x46454131
BULK_MOD dark_oak_sapling_bloom, AEG, 3, 0x47454131
BULK_MOD dark_oak_sapling_growth, AEH, 31, 0x48454131
BULK_MOD dark_oak_sapling_decay, AEI, 5, 0x49454131
BULK_MOD dark_oak_sapling_fuse, AEJ, 11, 0x4a454131
BULK_MOD cherry_sapling_state, AEK, 7, 0x4b454131
BULK_MOD cherry_sapling_tick, AEL, 15, 0x4c454131
BULK_MOD cherry_sapling_power, AEM, 3, 0x4d454131
BULK_MOD cherry_sapling_charge, AEN, 31, 0x4e454131
BULK_MOD cherry_sapling_level, AEO, 5, 0x4f454131
BULK_MOD cherry_sapling_phase, AEP, 11, 0x50454131
BULK_MOD cherry_sapling_timer, AEQ, 7, 0x51454131
BULK_MOD cherry_sapling_stage, AER, 15, 0x52454131
BULK_MOD cherry_sapling_progress, AES, 3, 0x53454131
BULK_MOD cherry_sapling_cooldown, AET, 31, 0x54454131
BULK_MOD cherry_sapling_age, AEU, 5, 0x55454131
BULK_MOD cherry_sapling_moisture, AEV, 11, 0x56454131
BULK_MOD cherry_sapling_heat, AEW, 7, 0x57454131
BULK_MOD cherry_sapling_open, AEX, 15, 0x58454131
BULK_MOD cherry_sapling_lit, AEY, 3, 0x59454131
BULK_MOD cherry_sapling_bloom, AEZ, 31, 0x5a454131
BULK_MOD cherry_sapling_growth, AFA, 5, 0x41464131
BULK_MOD cherry_sapling_decay, AFB, 11, 0x42464131
BULK_MOD cherry_sapling_fuse, AFC, 7, 0x43464131
BULK_MOD mangrove_propagule_state, AFD, 15, 0x44464131
BULK_MOD mangrove_propagule_tick, AFE, 3, 0x45464131
BULK_MOD mangrove_propagule_power, AFF, 31, 0x46464131
BULK_MOD mangrove_propagule_charge, AFG, 5, 0x47464131
BULK_MOD mangrove_propagule_level, AFH, 11, 0x48464131
BULK_MOD mangrove_propagule_phase, AFI, 7, 0x49464131
BULK_MOD mangrove_propagule_timer, AFJ, 15, 0x4a464131
BULK_MOD mangrove_propagule_stage, AFK, 3, 0x4b464131
BULK_MOD mangrove_propagule_progress, AFL, 31, 0x4c464131
BULK_MOD mangrove_propagule_cooldown, AFM, 5, 0x4d464131
BULK_MOD mangrove_propagule_age, AFN, 11, 0x4e464131
BULK_MOD mangrove_propagule_moisture, AFO, 7, 0x4f464131
BULK_MOD mangrove_propagule_heat, AFP, 15, 0x50464131
BULK_MOD mangrove_propagule_open, AFQ, 3, 0x51464131
BULK_MOD mangrove_propagule_lit, AFR, 31, 0x52464131
BULK_MOD mangrove_propagule_bloom, AFS, 5, 0x53464131
BULK_MOD mangrove_propagule_growth, AFT, 11, 0x54464131
BULK_MOD mangrove_propagule_decay, AFU, 7, 0x55464131
BULK_MOD mangrove_propagule_fuse, AFV, 15, 0x56464131
BULK_MOD oak_leaves_state, AFW, 3, 0x57464131
BULK_MOD oak_leaves_tick, AFX, 31, 0x58464131
BULK_MOD oak_leaves_power, AFY, 5, 0x59464131
BULK_MOD oak_leaves_charge, AFZ, 11, 0x5a464131
BULK_MOD oak_leaves_level, AGA, 7, 0x41474131
BULK_MOD oak_leaves_phase, AGB, 15, 0x42474131
BULK_MOD oak_leaves_timer, AGC, 3, 0x43474131
BULK_MOD oak_leaves_stage, AGD, 31, 0x44474131
BULK_MOD oak_leaves_progress, AGE, 5, 0x45474131
BULK_MOD oak_leaves_cooldown, AGF, 11, 0x46474131
BULK_MOD oak_leaves_age, AGG, 7, 0x47474131
BULK_MOD oak_leaves_moisture, AGH, 15, 0x48474131
BULK_MOD oak_leaves_heat, AGI, 3, 0x49474131
BULK_MOD oak_leaves_open, AGJ, 31, 0x4a474131
BULK_MOD oak_leaves_lit, AGK, 5, 0x4b474131
BULK_MOD oak_leaves_bloom, AGL, 11, 0x4c474131
BULK_MOD oak_leaves_growth, AGM, 7, 0x4d474131
BULK_MOD oak_leaves_decay, AGN, 15, 0x4e474131
BULK_MOD oak_leaves_fuse, AGO, 3, 0x4f474131
BULK_MOD spruce_leaves_state, AGP, 31, 0x50474131
BULK_MOD spruce_leaves_tick, AGQ, 5, 0x51474131
BULK_MOD spruce_leaves_power, AGR, 11, 0x52474131
BULK_MOD spruce_leaves_charge, AGS, 7, 0x53474131
BULK_MOD spruce_leaves_level, AGT, 15, 0x54474131
BULK_MOD spruce_leaves_phase, AGU, 3, 0x55474131
BULK_MOD spruce_leaves_timer, AGV, 31, 0x56474131
BULK_MOD spruce_leaves_stage, AGW, 5, 0x57474131
BULK_MOD spruce_leaves_progress, AGX, 11, 0x58474131
BULK_MOD spruce_leaves_cooldown, AGY, 7, 0x59474131
BULK_MOD spruce_leaves_age, AGZ, 15, 0x5a474131
BULK_MOD spruce_leaves_moisture, AHA, 3, 0x41484131
BULK_MOD spruce_leaves_heat, AHB, 31, 0x42484131
BULK_MOD spruce_leaves_open, AHC, 5, 0x43484131
BULK_MOD spruce_leaves_lit, AHD, 11, 0x44484131
BULK_MOD spruce_leaves_bloom, AHE, 7, 0x45484131
BULK_MOD spruce_leaves_growth, AHF, 15, 0x46484131
BULK_MOD spruce_leaves_decay, AHG, 3, 0x47484131
BULK_MOD spruce_leaves_fuse, AHH, 31, 0x48484131
BULK_MOD birch_leaves_state, AHI, 5, 0x49484131
BULK_MOD birch_leaves_tick, AHJ, 11, 0x4a484131
BULK_MOD birch_leaves_power, AHK, 7, 0x4b484131
BULK_MOD birch_leaves_charge, AHL, 15, 0x4c484131
BULK_MOD birch_leaves_level, AHM, 3, 0x4d484131
BULK_MOD birch_leaves_phase, AHN, 31, 0x4e484131
BULK_MOD birch_leaves_timer, AHO, 5, 0x4f484131
BULK_MOD birch_leaves_stage, AHP, 11, 0x50484131
BULK_MOD birch_leaves_progress, AHQ, 7, 0x51484131
BULK_MOD birch_leaves_cooldown, AHR, 15, 0x52484131
BULK_MOD birch_leaves_age, AHS, 3, 0x53484131
BULK_MOD birch_leaves_moisture, AHT, 31, 0x54484131
BULK_MOD birch_leaves_heat, AHU, 5, 0x55484131
BULK_MOD birch_leaves_open, AHV, 11, 0x56484131
BULK_MOD birch_leaves_lit, AHW, 7, 0x57484131
BULK_MOD birch_leaves_bloom, AHX, 15, 0x58484131
BULK_MOD birch_leaves_growth, AHY, 3, 0x59484131
BULK_MOD birch_leaves_decay, AHZ, 31, 0x5a484131
BULK_MOD birch_leaves_fuse, AIA, 5, 0x41494131
BULK_MOD jungle_leaves_state, AIB, 11, 0x42494131
BULK_MOD jungle_leaves_tick, AIC, 7, 0x43494131
BULK_MOD jungle_leaves_power, AID, 15, 0x44494131
BULK_MOD jungle_leaves_charge, AIE, 3, 0x45494131
BULK_MOD jungle_leaves_level, AIF, 31, 0x46494131
BULK_MOD jungle_leaves_phase, AIG, 5, 0x47494131
BULK_MOD jungle_leaves_timer, AIH, 11, 0x48494131
BULK_MOD jungle_leaves_stage, AII, 7, 0x49494131
BULK_MOD jungle_leaves_progress, AIJ, 15, 0x4a494131
BULK_MOD jungle_leaves_cooldown, AIK, 3, 0x4b494131
BULK_MOD jungle_leaves_age, AIL, 31, 0x4c494131
BULK_MOD jungle_leaves_moisture, AIM, 5, 0x4d494131
BULK_MOD jungle_leaves_heat, AIN, 11, 0x4e494131
BULK_MOD jungle_leaves_open, AIO, 7, 0x4f494131
BULK_MOD jungle_leaves_lit, AIP, 15, 0x50494131
BULK_MOD jungle_leaves_bloom, AIQ, 3, 0x51494131
BULK_MOD jungle_leaves_growth, AIR, 31, 0x52494131
BULK_MOD jungle_leaves_decay, AIS, 5, 0x53494131
BULK_MOD jungle_leaves_fuse, AIT, 11, 0x54494131
BULK_MOD acacia_leaves_state, AIU, 7, 0x55494131
BULK_MOD acacia_leaves_tick, AIV, 15, 0x56494131
BULK_MOD acacia_leaves_power, AIW, 3, 0x57494131
BULK_MOD acacia_leaves_charge, AIX, 31, 0x58494131
BULK_MOD acacia_leaves_level, AIY, 5, 0x59494131
BULK_MOD acacia_leaves_phase, AIZ, 11, 0x5a494131
BULK_MOD acacia_leaves_timer, AJA, 7, 0x414a4131
BULK_MOD acacia_leaves_stage, AJB, 15, 0x424a4131
BULK_MOD acacia_leaves_progress, AJC, 3, 0x434a4131
BULK_MOD acacia_leaves_cooldown, AJD, 31, 0x444a4131
BULK_MOD acacia_leaves_age, AJE, 5, 0x454a4131
BULK_MOD acacia_leaves_moisture, AJF, 11, 0x464a4131
BULK_MOD acacia_leaves_heat, AJG, 7, 0x474a4131
BULK_MOD acacia_leaves_open, AJH, 15, 0x484a4131
BULK_MOD acacia_leaves_lit, AJI, 3, 0x494a4131
BULK_MOD acacia_leaves_bloom, AJJ, 31, 0x4a4a4131
BULK_MOD acacia_leaves_growth, AJK, 5, 0x4b4a4131
BULK_MOD acacia_leaves_decay, AJL, 11, 0x4c4a4131
BULK_MOD acacia_leaves_fuse, AJM, 7, 0x4d4a4131
BULK_MOD dark_oak_leaves_state, AJN, 15, 0x4e4a4131
BULK_MOD dark_oak_leaves_tick, AJO, 3, 0x4f4a4131
BULK_MOD dark_oak_leaves_power, AJP, 31, 0x504a4131
BULK_MOD dark_oak_leaves_charge, AJQ, 5, 0x514a4131
BULK_MOD dark_oak_leaves_level, AJR, 11, 0x524a4131
BULK_MOD dark_oak_leaves_phase, AJS, 7, 0x534a4131
BULK_MOD dark_oak_leaves_timer, AJT, 15, 0x544a4131
BULK_MOD dark_oak_leaves_stage, AJU, 3, 0x554a4131
BULK_MOD dark_oak_leaves_progress, AJV, 31, 0x564a4131
BULK_MOD dark_oak_leaves_cooldown, AJW, 5, 0x574a4131
BULK_MOD dark_oak_leaves_age, AJX, 11, 0x584a4131
BULK_MOD dark_oak_leaves_moisture, AJY, 7, 0x594a4131
BULK_MOD dark_oak_leaves_heat, AJZ, 15, 0x5a4a4131
BULK_MOD dark_oak_leaves_open, AKA, 3, 0x414b4131
BULK_MOD dark_oak_leaves_lit, AKB, 31, 0x424b4131
BULK_MOD dark_oak_leaves_bloom, AKC, 5, 0x434b4131
BULK_MOD dark_oak_leaves_growth, AKD, 11, 0x444b4131
BULK_MOD dark_oak_leaves_decay, AKE, 7, 0x454b4131
BULK_MOD dark_oak_leaves_fuse, AKF, 15, 0x464b4131
BULK_MOD cherry_leaves_state, AKG, 3, 0x474b4131
BULK_MOD cherry_leaves_tick, AKH, 31, 0x484b4131
BULK_MOD cherry_leaves_power, AKI, 5, 0x494b4131
BULK_MOD cherry_leaves_charge, AKJ, 11, 0x4a4b4131
BULK_MOD cherry_leaves_level, AKK, 7, 0x4b4b4131
BULK_MOD cherry_leaves_phase, AKL, 15, 0x4c4b4131
BULK_MOD cherry_leaves_timer, AKM, 3, 0x4d4b4131
BULK_MOD cherry_leaves_stage, AKN, 31, 0x4e4b4131
BULK_MOD cherry_leaves_progress, AKO, 5, 0x4f4b4131
BULK_MOD cherry_leaves_cooldown, AKP, 11, 0x504b4131
BULK_MOD cherry_leaves_age, AKQ, 7, 0x514b4131
BULK_MOD cherry_leaves_moisture, AKR, 15, 0x524b4131
BULK_MOD cherry_leaves_heat, AKS, 3, 0x534b4131
BULK_MOD cherry_leaves_open, AKT, 31, 0x544b4131
BULK_MOD cherry_leaves_lit, AKU, 5, 0x554b4131
BULK_MOD cherry_leaves_bloom, AKV, 11, 0x564b4131
BULK_MOD cherry_leaves_growth, AKW, 7, 0x574b4131
BULK_MOD cherry_leaves_decay, AKX, 15, 0x584b4131
BULK_MOD cherry_leaves_fuse, AKY, 3, 0x594b4131
BULK_MOD mangrove_leaves_state, AKZ, 31, 0x5a4b4131
BULK_MOD mangrove_leaves_tick, ALA, 5, 0x414c4131
BULK_MOD mangrove_leaves_power, ALB, 11, 0x424c4131
BULK_MOD mangrove_leaves_charge, ALC, 7, 0x434c4131
BULK_MOD mangrove_leaves_level, ALD, 7, 0x444c4131
BULK_MOD mangrove_leaves_phase, ALE, 15, 0x454c4131
BULK_MOD mangrove_leaves_timer, ALF, 3, 0x464c4131
BULK_MOD mangrove_leaves_stage, ALG, 31, 0x474c4131
BULK_MOD mangrove_leaves_progress, ALH, 5, 0x484c4131
BULK_MOD mangrove_leaves_cooldown, ALI, 11, 0x494c4131
BULK_MOD mangrove_leaves_age, ALJ, 7, 0x4a4c4131
BULK_MOD mangrove_leaves_moisture, ALK, 15, 0x4b4c4131
BULK_MOD mangrove_leaves_heat, ALL, 3, 0x4c4c4131
BULK_MOD mangrove_leaves_open, ALM, 31, 0x4d4c4131
BULK_MOD mangrove_leaves_lit, ALN, 5, 0x4e4c4131
BULK_MOD mangrove_leaves_bloom, ALO, 11, 0x4f4c4131
BULK_MOD mangrove_leaves_growth, ALP, 7, 0x504c4131
BULK_MOD mangrove_leaves_decay, ALQ, 15, 0x514c4131
BULK_MOD mangrove_leaves_fuse, ALR, 3, 0x524c4131
BULK_MOD oak_log_state, ALS, 31, 0x534c4131
BULK_MOD oak_log_tick, ALT, 5, 0x544c4131
BULK_MOD oak_log_power, ALU, 11, 0x554c4131
BULK_MOD oak_log_charge, ALV, 7, 0x564c4131
BULK_MOD oak_log_level, ALW, 15, 0x574c4131
BULK_MOD oak_log_phase, ALX, 3, 0x584c4131
BULK_MOD oak_log_timer, ALZ, 31, 0x5a4c4131
BULK_MOD oak_log_stage, AMA, 5, 0x414d4131
BULK_MOD oak_log_progress, AMB, 11, 0x424d4131
BULK_MOD oak_log_cooldown, AMC, 7, 0x434d4131
BULK_MOD oak_log_age, AMD, 15, 0x444d4131
BULK_MOD oak_log_moisture, AME, 3, 0x454d4131
BULK_MOD oak_log_heat, AMF, 31, 0x464d4131
BULK_MOD oak_log_open, AMG, 5, 0x474d4131
BULK_MOD oak_log_lit, AMH, 11, 0x484d4131
BULK_MOD oak_log_bloom, AMI, 7, 0x494d4131
BULK_MOD oak_log_growth, AMJ, 15, 0x4a4d4131
BULK_MOD oak_log_decay, AMK, 3, 0x4b4d4131
BULK_MOD oak_log_fuse, AML, 31, 0x4c4d4131
BULK_MOD spruce_log_state, AMM, 5, 0x4d4d4131
BULK_MOD spruce_log_tick, AMN, 11, 0x4e4d4131
BULK_MOD spruce_log_power, AMO, 7, 0x4f4d4131
BULK_MOD spruce_log_charge, AMP, 15, 0x504d4131
BULK_MOD spruce_log_level, AMQ, 3, 0x514d4131
BULK_MOD spruce_log_phase, AMR, 31, 0x524d4131
BULK_MOD spruce_log_timer, AMS, 5, 0x534d4131
BULK_MOD spruce_log_stage, AMT, 11, 0x544d4131
BULK_MOD spruce_log_progress, AMU, 7, 0x554d4131
BULK_MOD spruce_log_cooldown, AMV, 15, 0x564d4131
BULK_MOD spruce_log_age, AMW, 3, 0x574d4131
BULK_MOD spruce_log_moisture, AMX, 31, 0x584d4131
BULK_MOD spruce_log_heat, AMY, 5, 0x594d4131
BULK_MOD spruce_log_open, AMZ, 11, 0x5a4d4131
BULK_MOD spruce_log_lit, ANA, 7, 0x414e4131
BULK_MOD spruce_log_bloom, ANB, 15, 0x424e4131
BULK_MOD spruce_log_growth, ANC, 3, 0x434e4131
BULK_MOD spruce_log_decay, AND, 31, 0x444e4131
BULK_MOD spruce_log_fuse, ANE, 5, 0x454e4131
BULK_MOD birch_log_state, ANF, 11, 0x464e4131
BULK_MOD birch_log_tick, ANG, 7, 0x474e4131
BULK_MOD birch_log_power, ANH, 15, 0x484e4131
BULK_MOD birch_log_charge, ANI, 3, 0x494e4131
BULK_MOD birch_log_level, ANJ, 31, 0x4a4e4131
BULK_MOD birch_log_phase, ANK, 5, 0x4b4e4131
BULK_MOD birch_log_timer, ANL, 11, 0x4c4e4131
BULK_MOD birch_log_stage, ANM, 7, 0x4d4e4131
BULK_MOD birch_log_progress, ANN, 15, 0x4e4e4131
BULK_MOD birch_log_cooldown, ANO, 3, 0x4f4e4131
BULK_MOD birch_log_age, ANP, 31, 0x504e4131
BULK_MOD birch_log_moisture, ANQ, 5, 0x514e4131
BULK_MOD birch_log_heat, ANR, 11, 0x524e4131
BULK_MOD birch_log_open, ANS, 7, 0x534e4131
BULK_MOD birch_log_lit, ANT, 15, 0x544e4131
BULK_MOD birch_log_bloom, ANU, 3, 0x554e4131
BULK_MOD birch_log_growth, ANV, 31, 0x564e4131
BULK_MOD birch_log_decay, ANW, 5, 0x574e4131
BULK_MOD birch_log_fuse, ANX, 11, 0x584e4131
BULK_MOD jungle_log_state, ANY, 7, 0x594e4131
BULK_MOD jungle_log_tick, ANZ, 15, 0x5a4e4131
BULK_MOD jungle_log_power, AOA, 3, 0x414f4131
BULK_MOD jungle_log_charge, AOB, 31, 0x424f4131
BULK_MOD jungle_log_level, AOC, 5, 0x434f4131
BULK_MOD jungle_log_phase, AOD, 11, 0x444f4131
BULK_MOD jungle_log_timer, AOE, 7, 0x454f4131
BULK_MOD jungle_log_stage, AOF, 15, 0x464f4131
BULK_MOD jungle_log_progress, AOG, 3, 0x474f4131
BULK_MOD jungle_log_cooldown, AOH, 31, 0x484f4131
BULK_MOD jungle_log_age, AOI, 5, 0x494f4131
BULK_MOD jungle_log_moisture, AOJ, 11, 0x4a4f4131
BULK_MOD jungle_log_heat, AOK, 7, 0x4b4f4131
BULK_MOD jungle_log_open, AOL, 15, 0x4c4f4131
BULK_MOD jungle_log_lit, AOM, 3, 0x4d4f4131
BULK_MOD jungle_log_bloom, AON, 31, 0x4e4f4131
BULK_MOD jungle_log_growth, AOO, 5, 0x4f4f4131
BULK_MOD jungle_log_decay, AOP, 11, 0x504f4131
BULK_MOD jungle_log_fuse, AOQ, 7, 0x514f4131
BULK_MOD acacia_log_state, AOR, 15, 0x524f4131
BULK_MOD acacia_log_tick, AOS, 3, 0x534f4131
BULK_MOD acacia_log_power, AOT, 31, 0x544f4131
BULK_MOD acacia_log_charge, AOU, 5, 0x554f4131
BULK_MOD acacia_log_level, AOV, 11, 0x564f4131
BULK_MOD acacia_log_phase, AOW, 7, 0x574f4131
BULK_MOD acacia_log_timer, AOX, 15, 0x584f4131
BULK_MOD acacia_log_stage, AOY, 3, 0x594f4131
BULK_MOD acacia_log_progress, AOZ, 31, 0x5a4f4131
BULK_MOD acacia_log_cooldown, APA, 5, 0x41504131
BULK_MOD acacia_log_age, APB, 11, 0x42504131
BULK_MOD acacia_log_moisture, APC, 7, 0x43504131
BULK_MOD acacia_log_heat, APD, 15, 0x44504131
BULK_MOD acacia_log_open, APE, 3, 0x45504131
BULK_MOD acacia_log_lit, APF, 31, 0x46504131
BULK_MOD acacia_log_bloom, APG, 5, 0x47504131
BULK_MOD acacia_log_growth, APH, 11, 0x48504131
BULK_MOD acacia_log_decay, API, 7, 0x49504131
BULK_MOD acacia_log_fuse, APJ, 15, 0x4a504131
BULK_MOD dark_oak_log_state, APK, 3, 0x4b504131
BULK_MOD dark_oak_log_tick, APL, 31, 0x4c504131
BULK_MOD dark_oak_log_power, APM, 5, 0x4d504131
BULK_MOD dark_oak_log_charge, APN, 11, 0x4e504131
BULK_MOD dark_oak_log_level, APO, 7, 0x4f504131
BULK_MOD dark_oak_log_phase, APP, 15, 0x50504131
BULK_MOD dark_oak_log_timer, APQ, 3, 0x51504131
BULK_MOD dark_oak_log_stage, APR, 31, 0x52504131
BULK_MOD dark_oak_log_progress, APS, 5, 0x53504131
BULK_MOD dark_oak_log_cooldown, APT, 11, 0x54504131
BULK_MOD dark_oak_log_age, APU, 7, 0x55504131
BULK_MOD dark_oak_log_moisture, APV, 15, 0x56504131
BULK_MOD dark_oak_log_heat, APW, 3, 0x57504131
BULK_MOD dark_oak_log_open, APX, 31, 0x58504131
BULK_MOD dark_oak_log_lit, APY, 5, 0x59504131
BULK_MOD dark_oak_log_bloom, APZ, 11, 0x5a504131
BULK_MOD dark_oak_log_growth, AQA, 7, 0x41514131
BULK_MOD dark_oak_log_decay, AQB, 15, 0x42514131
BULK_MOD dark_oak_log_fuse, AQC, 3, 0x43514131
BULK_MOD cherry_log_state, AQD, 31, 0x44514131
BULK_MOD cherry_log_tick, AQE, 5, 0x45514131
BULK_MOD cherry_log_power, AQF, 11, 0x46514131
BULK_MOD cherry_log_charge, AQG, 7, 0x47514131
BULK_MOD cherry_log_level, AQH, 15, 0x48514131
BULK_MOD cherry_log_phase, AQI, 3, 0x49514131
BULK_MOD cherry_log_timer, AQJ, 31, 0x4a514131
BULK_MOD cherry_log_stage, AQK, 5, 0x4b514131
BULK_MOD cherry_log_progress, AQL, 11, 0x4c514131
BULK_MOD cherry_log_cooldown, AQM, 7, 0x4d514131
BULK_MOD cherry_log_age, AQN, 15, 0x4e514131
BULK_MOD cherry_log_moisture, AQO, 3, 0x4f514131
BULK_MOD cherry_log_heat, AQP, 31, 0x50514131
BULK_MOD cherry_log_open, AQQ, 5, 0x51514131
BULK_MOD cherry_log_lit, AQR, 11, 0x52514131
BULK_MOD cherry_log_bloom, AQS, 7, 0x53514131
BULK_MOD cherry_log_growth, AQT, 15, 0x54514131
BULK_MOD cherry_log_decay, AQU, 3, 0x55514131
BULK_MOD cherry_log_fuse, AQV, 31, 0x56514131
BULK_MOD mangrove_log_state, AQW, 5, 0x57514131
BULK_MOD mangrove_log_tick, AQX, 11, 0x58514131
BULK_MOD mangrove_log_power, AQY, 7, 0x59514131
BULK_MOD mangrove_log_charge, AQZ, 15, 0x5a514131
BULK_MOD mangrove_log_level, ARA, 3, 0x41524131
BULK_MOD mangrove_log_phase, ARB, 31, 0x42524131
BULK_MOD mangrove_log_timer, ARC, 5, 0x43524131
BULK_MOD mangrove_log_stage, ARD, 11, 0x44524131
BULK_MOD mangrove_log_progress, ARE, 7, 0x45524131
BULK_MOD mangrove_log_cooldown, ARF, 15, 0x46524131
BULK_MOD mangrove_log_age, ARG, 3, 0x47524131
BULK_MOD mangrove_log_moisture, ARH, 31, 0x48524131
BULK_MOD mangrove_log_heat, ARI, 5, 0x49524131
BULK_MOD mangrove_log_open, ARJ, 11, 0x4a524131
BULK_MOD mangrove_log_lit, ARK, 7, 0x4b524131
BULK_MOD mangrove_log_bloom, ARL, 15, 0x4c524131
BULK_MOD mangrove_log_growth, ARM, 3, 0x4d524131
BULK_MOD mangrove_log_decay, ARN, 31, 0x4e524131
BULK_MOD mangrove_log_fuse, ARO, 5, 0x4f524131
BULK_MOD oak_planks_state, ARP, 11, 0x50524131
BULK_MOD oak_planks_tick, ARQ, 7, 0x51524131
BULK_MOD oak_planks_power, ARR, 15, 0x52524131
BULK_MOD oak_planks_charge, ARS, 3, 0x53524131
BULK_MOD oak_planks_level, ART, 31, 0x54524131
BULK_MOD oak_planks_phase, ARU, 5, 0x55524131
BULK_MOD oak_planks_timer, ARV, 11, 0x56524131
BULK_MOD oak_planks_stage, ARW, 7, 0x57524131
BULK_MOD oak_planks_progress, ARX, 15, 0x58524131
BULK_MOD oak_planks_cooldown, ARY, 3, 0x59524131
BULK_MOD oak_planks_age, ARZ, 31, 0x5a524131
BULK_MOD oak_planks_moisture, ASA, 5, 0x41534131
BULK_MOD oak_planks_heat, ASB, 11, 0x42534131
BULK_MOD oak_planks_open, ASC, 7, 0x43534131
BULK_MOD oak_planks_lit, ASD, 15, 0x44534131
BULK_MOD oak_planks_bloom, ASE, 3, 0x45534131
BULK_MOD oak_planks_growth, ASF, 31, 0x46534131
BULK_MOD oak_planks_decay, ASG, 5, 0x47534131
BULK_MOD oak_planks_fuse, ASH, 11, 0x48534131
BULK_MOD spruce_planks_state, ASI, 7, 0x49534131
BULK_MOD spruce_planks_tick, ASJ, 15, 0x4a534131
BULK_MOD spruce_planks_power, ASK, 3, 0x4b534131
BULK_MOD spruce_planks_charge, ASL, 31, 0x4c534131
BULK_MOD spruce_planks_level, ASM, 5, 0x4d534131
BULK_MOD spruce_planks_phase, ASN, 11, 0x4e534131
BULK_MOD spruce_planks_timer, ASO, 7, 0x4f534131
BULK_MOD spruce_planks_stage, ASP, 15, 0x50534131
BULK_MOD spruce_planks_progress, ASQ, 3, 0x51534131
BULK_MOD spruce_planks_cooldown, ASR, 31, 0x52534131
BULK_MOD spruce_planks_age, ASS, 5, 0x53534131
BULK_MOD spruce_planks_moisture, AST, 11, 0x54534131
BULK_MOD spruce_planks_heat, ASU, 7, 0x55534131
BULK_MOD spruce_planks_open, ASV, 15, 0x56534131
BULK_MOD spruce_planks_lit, ASW, 3, 0x57534131
BULK_MOD spruce_planks_bloom, ASX, 31, 0x58534131
BULK_MOD spruce_planks_growth, ASY, 5, 0x59534131
BULK_MOD spruce_planks_decay, ASZ, 11, 0x5a534131
BULK_MOD spruce_planks_fuse, ATA, 7, 0x41544131
BULK_MOD birch_planks_state, ATB, 15, 0x42544131
BULK_MOD birch_planks_tick, ATC, 3, 0x43544131
BULK_MOD birch_planks_power, ATD, 31, 0x44544131
BULK_MOD birch_planks_charge, ATE, 5, 0x45544131
BULK_MOD birch_planks_level, ATF, 11, 0x46544131
BULK_MOD birch_planks_phase, ATG, 7, 0x47544131
BULK_MOD birch_planks_timer, ATH, 15, 0x48544131
BULK_MOD birch_planks_stage, ATI, 3, 0x49544131
BULK_MOD birch_planks_progress, ATJ, 31, 0x4a544131
BULK_MOD birch_planks_cooldown, ATK, 5, 0x4b544131
BULK_MOD birch_planks_age, ATL, 11, 0x4c544131
BULK_MOD birch_planks_moisture, ATM, 7, 0x4d544131
BULK_MOD birch_planks_heat, ATN, 15, 0x4e544131
BULK_MOD birch_planks_open, ATO, 3, 0x4f544131
BULK_MOD birch_planks_lit, ATP, 31, 0x50544131
BULK_MOD birch_planks_bloom, ATQ, 5, 0x51544131
BULK_MOD birch_planks_growth, ATR, 11, 0x52544131
BULK_MOD birch_planks_decay, ATS, 7, 0x53544131
BULK_MOD birch_planks_fuse, ATT, 15, 0x54544131
BULK_MOD jungle_planks_state, ATU, 3, 0x55544131
BULK_MOD jungle_planks_tick, ATV, 31, 0x56544131
BULK_MOD jungle_planks_power, ATW, 5, 0x57544131
BULK_MOD jungle_planks_charge, ATX, 11, 0x58544131
BULK_MOD jungle_planks_level, ATY, 7, 0x59544131
BULK_MOD jungle_planks_phase, ATZ, 15, 0x5a544131
BULK_MOD jungle_planks_timer, AUA, 3, 0x41554131
BULK_MOD jungle_planks_stage, AUB, 31, 0x42554131
BULK_MOD jungle_planks_progress, AUC, 5, 0x43554131
BULK_MOD jungle_planks_cooldown, AUD, 11, 0x44554131
BULK_MOD jungle_planks_age, AUE, 7, 0x45554131
BULK_MOD jungle_planks_moisture, AUF, 15, 0x46554131
BULK_MOD jungle_planks_heat, AUG, 3, 0x47554131
BULK_MOD jungle_planks_open, AUH, 31, 0x48554131
BULK_MOD jungle_planks_lit, AUI, 5, 0x49554131
BULK_MOD jungle_planks_bloom, AUJ, 11, 0x4a554131
BULK_MOD jungle_planks_growth, AUK, 7, 0x4b554131
BULK_MOD jungle_planks_decay, AUL, 15, 0x4c554131
BULK_MOD jungle_planks_fuse, AUM, 3, 0x4d554131
BULK_MOD acacia_planks_state, AUN, 31, 0x4e554131
BULK_MOD acacia_planks_tick, AUO, 5, 0x4f554131
BULK_MOD acacia_planks_power, AUP, 11, 0x50554131
BULK_MOD acacia_planks_charge, AUQ, 7, 0x51554131
BULK_MOD acacia_planks_level, AUR, 15, 0x52554131
BULK_MOD acacia_planks_phase, AUS, 3, 0x53554131
BULK_MOD acacia_planks_timer, AUT, 31, 0x54554131
BULK_MOD acacia_planks_stage, AUU, 5, 0x55554131
BULK_MOD acacia_planks_progress, AUV, 11, 0x56554131
BULK_MOD acacia_planks_cooldown, AUW, 7, 0x57554131
BULK_MOD acacia_planks_age, AUX, 15, 0x58554131
BULK_MOD acacia_planks_moisture, AUY, 3, 0x59554131
BULK_MOD acacia_planks_heat, AUZ, 31, 0x5a554131
BULK_MOD acacia_planks_open, AVA, 5, 0x41564131
BULK_MOD acacia_planks_lit, AVB, 11, 0x42564131
BULK_MOD acacia_planks_bloom, AVC, 7, 0x43564131
BULK_MOD acacia_planks_growth, AVD, 15, 0x44564131
BULK_MOD acacia_planks_decay, AVE, 3, 0x45564131
BULK_MOD acacia_planks_fuse, AVF, 31, 0x46564131
BULK_MOD dark_oak_planks_state, AVG, 5, 0x47564131
BULK_MOD dark_oak_planks_tick, AVH, 11, 0x48564131
BULK_MOD dark_oak_planks_power, AVI, 7, 0x49564131
BULK_MOD dark_oak_planks_charge, AVJ, 15, 0x4a564131
BULK_MOD dark_oak_planks_level, AVK, 3, 0x4b564131
BULK_MOD dark_oak_planks_phase, AVL, 31, 0x4c564131
BULK_MOD dark_oak_planks_timer, AVM, 5, 0x4d564131
BULK_MOD dark_oak_planks_stage, AVN, 11, 0x4e564131
BULK_MOD dark_oak_planks_progress, AVO, 7, 0x4f564131
BULK_MOD dark_oak_planks_cooldown, AVP, 15, 0x50564131
BULK_MOD dark_oak_planks_age, AVQ, 3, 0x51564131
BULK_MOD dark_oak_planks_moisture, AVR, 31, 0x52564131
BULK_MOD dark_oak_planks_heat, AVS, 5, 0x53564131
BULK_MOD dark_oak_planks_open, AVT, 11, 0x54564131
BULK_MOD dark_oak_planks_lit, AVU, 7, 0x55564131
BULK_MOD dark_oak_planks_bloom, AVV, 15, 0x56564131
BULK_MOD dark_oak_planks_growth, AVW, 3, 0x57564131
BULK_MOD dark_oak_planks_decay, AVX, 31, 0x58564131
BULK_MOD dark_oak_planks_fuse, AVY, 5, 0x59564131
BULK_MOD cherry_planks_state, AVZ, 11, 0x5a564131
BULK_MOD cherry_planks_tick, AWA, 7, 0x41574131
BULK_MOD cherry_planks_power, AWB, 15, 0x42574131
BULK_MOD cherry_planks_charge, AWC, 3, 0x43574131
BULK_MOD cherry_planks_level, AWD, 31, 0x44574131
BULK_MOD cherry_planks_phase, AWE, 5, 0x45574131
BULK_MOD cherry_planks_timer, AWF, 11, 0x46574131
BULK_MOD cherry_planks_stage, AWG, 7, 0x47574131
BULK_MOD cherry_planks_progress, AWH, 15, 0x48574131
BULK_MOD cherry_planks_cooldown, AWI, 3, 0x49574131
BULK_MOD cherry_planks_age, AWJ, 31, 0x4a574131
BULK_MOD cherry_planks_moisture, AWK, 5, 0x4b574131
BULK_MOD cherry_planks_heat, AWL, 11, 0x4c574131
BULK_MOD cherry_planks_open, AWM, 7, 0x4d574131
BULK_MOD cherry_planks_lit, AWN, 15, 0x4e574131
BULK_MOD cherry_planks_bloom, AWO, 3, 0x4f574131
BULK_MOD cherry_planks_growth, AWP, 31, 0x50574131
BULK_MOD cherry_planks_decay, AWQ, 5, 0x51574131
BULK_MOD cherry_planks_fuse, AWR, 11, 0x52574131
BULK_MOD mangrove_planks_state, AWS, 7, 0x53574131
BULK_MOD mangrove_planks_tick, AWT, 15, 0x54574131
BULK_MOD mangrove_planks_power, AWU, 3, 0x55574131
BULK_MOD mangrove_planks_charge, AWV, 31, 0x56574131
BULK_MOD mangrove_planks_level, AWW, 5, 0x57574131
BULK_MOD mangrove_planks_phase, AWX, 11, 0x58574131
BULK_MOD mangrove_planks_timer, AWY, 7, 0x59574131
BULK_MOD mangrove_planks_stage, AWZ, 15, 0x5a574131
BULK_MOD mangrove_planks_progress, AXA, 3, 0x41584131
BULK_MOD mangrove_planks_cooldown, AXB, 31, 0x42584131
BULK_MOD mangrove_planks_age, AXC, 5, 0x43584131
BULK_MOD mangrove_planks_moisture, AXD, 11, 0x44584131
BULK_MOD mangrove_planks_heat, AXE, 7, 0x45584131
BULK_MOD mangrove_planks_open, AXF, 15, 0x46584131
BULK_MOD mangrove_planks_lit, AXG, 3, 0x47584131
BULK_MOD mangrove_planks_bloom, AXH, 31, 0x48584131
BULK_MOD mangrove_planks_growth, AXI, 5, 0x49584131
BULK_MOD mangrove_planks_decay, AXJ, 11, 0x4a584131
BULK_MOD mangrove_planks_fuse, AXK, 7, 0x4b584131
BULK_MOD coarse_dirt_state, AXL, 15, 0x4c584131
BULK_MOD coarse_dirt_tick, AXM, 3, 0x4d584131
BULK_MOD coarse_dirt_power, AXN, 31, 0x4e584131
BULK_MOD coarse_dirt_charge, AXO, 5, 0x4f584131
BULK_MOD coarse_dirt_level, AXP, 11, 0x50584131
BULK_MOD coarse_dirt_phase, AXQ, 7, 0x51584131
BULK_MOD coarse_dirt_timer, AXR, 15, 0x52584131
BULK_MOD coarse_dirt_stage, AXS, 3, 0x53584131
BULK_MOD coarse_dirt_progress, AXT, 31, 0x54584131
BULK_MOD coarse_dirt_cooldown, AXU, 5, 0x55584131
BULK_MOD coarse_dirt_age, AXV, 11, 0x56584131
BULK_MOD coarse_dirt_moisture, AXW, 7, 0x57584131
BULK_MOD coarse_dirt_heat, AXX, 15, 0x58584131
BULK_MOD coarse_dirt_open, AXY, 3, 0x59584131
BULK_MOD coarse_dirt_lit, AXZ, 31, 0x5a584131
BULK_MOD coarse_dirt_bloom, AYA, 5, 0x41594131
BULK_MOD coarse_dirt_growth, AYB, 11, 0x42594131
BULK_MOD coarse_dirt_decay, AYC, 7, 0x43594131
BULK_MOD coarse_dirt_fuse, AYD, 15, 0x44594131
BULK_MOD rooted_dirt_state, AYE, 3, 0x45594131
BULK_MOD rooted_dirt_tick, AYF, 31, 0x46594131
BULK_MOD rooted_dirt_power, AYG, 5, 0x47594131
BULK_MOD rooted_dirt_charge, AYH, 11, 0x48594131
BULK_MOD rooted_dirt_level, AYI, 7, 0x49594131
BULK_MOD rooted_dirt_phase, AYJ, 15, 0x4a594131
BULK_MOD rooted_dirt_timer, AYK, 3, 0x4b594131
BULK_MOD rooted_dirt_stage, AYL, 31, 0x4c594131
BULK_MOD rooted_dirt_progress, AYM, 5, 0x4d594131
BULK_MOD rooted_dirt_cooldown, AYN, 11, 0x4e594131
BULK_MOD rooted_dirt_age, AYO, 7, 0x4f594131
BULK_MOD rooted_dirt_moisture, AYP, 15, 0x50594131
BULK_MOD rooted_dirt_heat, AYQ, 3, 0x51594131
BULK_MOD rooted_dirt_open, AYR, 31, 0x52594131
BULK_MOD rooted_dirt_lit, AYS, 5, 0x53594131
BULK_MOD rooted_dirt_bloom, AYT, 11, 0x54594131
BULK_MOD rooted_dirt_growth, AYU, 7, 0x55594131
BULK_MOD rooted_dirt_decay, AYV, 15, 0x56594131
BULK_MOD rooted_dirt_fuse, AYW, 3, 0x57594131
BULK_MOD podzol_state, AYX, 31, 0x58594131
BULK_MOD podzol_tick, AYY, 5, 0x59594131
BULK_MOD podzol_power, AYZ, 11, 0x5a594131
BULK_MOD podzol_charge, AZA, 7, 0x415a4131
BULK_MOD podzol_level, AZC, 15, 0x435a4131
BULK_MOD podzol_phase, AZD, 3, 0x445a4131
BULK_MOD podzol_timer, AZE, 31, 0x455a4131
BULK_MOD podzol_stage, AZF, 5, 0x465a4131
BULK_MOD podzol_progress, AZG, 11, 0x475a4131
BULK_MOD podzol_cooldown, AZH, 7, 0x485a4131
BULK_MOD podzol_age, AZI, 15, 0x495a4131
BULK_MOD podzol_moisture, AZJ, 3, 0x4a5a4131
BULK_MOD podzol_heat, AZK, 31, 0x4b5a4131
BULK_MOD podzol_open, AZL, 5, 0x4c5a4131
BULK_MOD podzol_lit, AZM, 11, 0x4d5a4131
BULK_MOD podzol_bloom, AZN, 7, 0x4e5a4131
BULK_MOD podzol_growth, AZO, 15, 0x4f5a4131
BULK_MOD podzol_decay, AZP, 3, 0x505a4131
BULK_MOD podzol_fuse, AZQ, 31, 0x515a4131
BULK_MOD mycelium_state, AZR, 5, 0x525a4131
BULK_MOD mycelium_tick, AZS, 11, 0x535a4131
BULK_MOD mycelium_power, AZT, 7, 0x545a4131
BULK_MOD mycelium_charge, AZU, 15, 0x555a4131
BULK_MOD mycelium_level, AZV, 3, 0x565a4131
BULK_MOD mycelium_phase, AZW, 31, 0x575a4131
BULK_MOD mycelium_timer, AZX, 5, 0x585a4131
BULK_MOD mycelium_stage, AZY, 11, 0x595a4131
BULK_MOD mycelium_progress, AZZ, 7, 0x5a5a4131
BULK_MOD mycelium_cooldown, BAA, 15, 0x41414231
BULK_MOD mycelium_age, BAB, 3, 0x42414231
BULK_MOD mycelium_moisture, BAC, 31, 0x43414231
BULK_MOD mycelium_heat, BAD, 5, 0x44414231
BULK_MOD mycelium_open, BAE, 11, 0x45414231
BULK_MOD mycelium_lit, BAF, 7, 0x46414231
BULK_MOD mycelium_bloom, BAG, 15, 0x47414231
BULK_MOD mycelium_growth, BAH, 3, 0x48414231
BULK_MOD mycelium_decay, BAI, 31, 0x49414231
BULK_MOD mycelium_fuse, BAJ, 5, 0x4a414231
BULK_MOD farm_land_state, BAK, 11, 0x4b414231
BULK_MOD farm_land_tick, BAL, 7, 0x4c414231
BULK_MOD farm_land_power, BAM, 15, 0x4d414231
BULK_MOD farm_land_charge, BAO, 3, 0x4f414231
BULK_MOD farm_land_level, BAP, 31, 0x50414231
BULK_MOD farm_land_phase, BAQ, 5, 0x51414231
BULK_MOD farm_land_timer, BAR, 11, 0x52414231
BULK_MOD farm_land_stage, BAS, 7, 0x53414231
BULK_MOD farm_land_progress, BAT, 15, 0x54414231
BULK_MOD farm_land_cooldown, BAU, 3, 0x55414231
BULK_MOD farm_land_age, BAV, 31, 0x56414231
BULK_MOD farm_land_moisture, BAW, 5, 0x57414231
BULK_MOD farm_land_heat, BAX, 11, 0x58414231
BULK_MOD farm_land_open, BAY, 7, 0x59414231
BULK_MOD farm_land_lit, BAZ, 15, 0x5a414231
BULK_MOD farm_land_bloom, BBA, 3, 0x41424231
BULK_MOD farm_land_growth, BBB, 31, 0x42424231
BULK_MOD farm_land_decay, BBC, 5, 0x43424231
BULK_MOD farm_land_fuse, BBD, 11, 0x44424231
BULK_MOD dirt_path_state, BBE, 7, 0x45424231
BULK_MOD dirt_path_tick, BBF, 15, 0x46424231
BULK_MOD dirt_path_power, BBG, 3, 0x47424231
BULK_MOD dirt_path_charge, BBH, 31, 0x48424231
BULK_MOD dirt_path_level, BBI, 5, 0x49424231
BULK_MOD dirt_path_phase, BBJ, 11, 0x4a424231
BULK_MOD dirt_path_timer, BBK, 7, 0x4b424231
BULK_MOD dirt_path_stage, BBL, 15, 0x4c424231
BULK_MOD dirt_path_progress, BBM, 3, 0x4d424231
BULK_MOD dirt_path_cooldown, BBN, 31, 0x4e424231
BULK_MOD dirt_path_age, BBO, 5, 0x4f424231
BULK_MOD dirt_path_moisture, BBP, 11, 0x50424231
BULK_MOD dirt_path_heat, BBQ, 7, 0x51424231
BULK_MOD dirt_path_open, BBR, 15, 0x52424231
BULK_MOD dirt_path_lit, BBT, 3, 0x54424231
BULK_MOD dirt_path_bloom, BBU, 31, 0x55424231
BULK_MOD dirt_path_growth, BBV, 5, 0x56424231
BULK_MOD dirt_path_decay, BBW, 11, 0x57424231
BULK_MOD dirt_path_fuse, BBX, 7, 0x58424231
BULK_MOD mud_state, BBY, 15, 0x59424231
BULK_MOD mud_tick, BBZ, 3, 0x5a424231
BULK_MOD mud_power, BCA, 31, 0x41434231
BULK_MOD mud_charge, BCB, 5, 0x42434231
BULK_MOD mud_level, BCC, 11, 0x43434231
BULK_MOD mud_phase, BCD, 7, 0x44434231
BULK_MOD mud_timer, BCE, 15, 0x45434231
BULK_MOD mud_stage, BCF, 3, 0x46434231
BULK_MOD mud_progress, BCG, 31, 0x47434231
BULK_MOD mud_cooldown, BCH, 5, 0x48434231
BULK_MOD mud_age, BCI, 11, 0x49434231
BULK_MOD mud_moisture, BCJ, 7, 0x4a434231
BULK_MOD mud_heat, BCK, 15, 0x4b434231
BULK_MOD mud_open, BCL, 3, 0x4c434231
BULK_MOD mud_lit, BCM, 31, 0x4d434231
BULK_MOD mud_bloom, BCN, 5, 0x4e434231
BULK_MOD mud_growth, BCO, 11, 0x4f434231
BULK_MOD mud_decay, BCP, 7, 0x50434231
BULK_MOD mud_fuse, BCQ, 15, 0x51434231
BULK_MOD clay_state, BCR, 3, 0x52434231
BULK_MOD clay_tick, BCS, 31, 0x53434231
BULK_MOD clay_power, BCT, 5, 0x54434231
BULK_MOD clay_charge, BCU, 11, 0x55434231
BULK_MOD clay_level, BCV, 7, 0x56434231
BULK_MOD clay_phase, BCW, 15, 0x57434231
BULK_MOD clay_timer, BCX, 3, 0x58434231
BULK_MOD clay_stage, BCY, 31, 0x59434231
BULK_MOD clay_progress, BCZ, 5, 0x5a434231
BULK_MOD clay_cooldown, BDA, 11, 0x41444231
BULK_MOD clay_age, BDB, 7, 0x42444231
BULK_MOD clay_moisture, BDC, 15, 0x43444231
BULK_MOD clay_heat, BDD, 3, 0x44444231
BULK_MOD clay_open, BDE, 31, 0x45444231
BULK_MOD clay_lit, BDF, 5, 0x46444231
BULK_MOD clay_bloom, BDG, 11, 0x47444231
BULK_MOD clay_growth, BDH, 7, 0x48444231
BULK_MOD clay_decay, BDI, 15, 0x49444231
BULK_MOD clay_fuse, BDJ, 3, 0x4a444231
BULK_MOD gravel_state, BDK, 31, 0x4b444231
BULK_MOD gravel_tick, BDL, 5, 0x4c444231
BULK_MOD gravel_power, BDM, 11, 0x4d444231
BULK_MOD gravel_charge, BDN, 7, 0x4e444231
BULK_MOD gravel_level, BDO, 15, 0x4f444231
BULK_MOD gravel_phase, BDP, 3, 0x50444231

.section .note.GNU-stack,"",@progbits
