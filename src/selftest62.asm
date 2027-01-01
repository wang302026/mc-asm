.intel_syntax noprefix

# selftest62.asm - Slice 62: structure placement interactions + ConcentricRings.
# Vectors generated independently by tools/oracle/PlacementOracle.java (JDK 25 Math).

.equ SS_TYPE, 8

.macro S62_EQ32 expect, name
    movsxd  rdi, eax
    mov     rsi, \expect
    lea     rdx, [rip + \name]
    call    rt_check_eq
.endm

.macro S62_RAX_EQ expect, name
    mov     rdi, rax
    mov     rsi, \expect
    lea     rdx, [rip + \name]
    call    rt_check_eq
.endm

.section .rodata
.align 8
s62_d_25:  .double 2.5
s62_d_m25: .double -2.5
s62_d_049: .double 0.49999999999999994
s62_d_m05: .double -0.5
.align 4
s62_ring_fallback128:
    .long -15, -131, 134, 58, -110, 81, 148, 256, -142, 246, -334, 0, -175, -301, 162, -281
    .long 339, 0, 373, 328, 118, 526, -213, 493, -437, 259, -539, -51, -360, -317, -120, -536
    .long 208, -481, 432, -256, 492, 46, -255, 685, -491, 501, -685, 272, -715, -30, -636, -315
    .long -427, -515, -185, -662, 101, -684, 383, -604, 573, -381, 677, -115, 702, 180, 577, 456
    .long 309, 591, 47, 734, -863, -253, -771, -510, -547, -666, -337, -825, -76, -854, 184, -861
    .long 445, -798, 629, -600, 819, -409, 909, -150, 919, 125, 800, 371, 668, 603, 479, 803
    .long 211, 867, -52, 859, -322, 856, -569, 735, -703, 494, -824, 267, -860, 12, 56, 1054
    .long -191, 1101, -408, 975, -619, 867, -840, 746, -980, 537, -1028, 293, -1063, 56, -1099, -190
    .long -999, -418, -893, -638, -727, -819, -536, -977, -307, -1079, -56, -1058, 180, -1041, 406, -970
    .long 627, -878, 794, -705, 934, -512, 1081, -308, 1104, -58, 1094, 190, 1012, 423, 879, 628
    .long 712, 802, 532, 970, 287, 1010, 411, -1232, 614, -1134, 791, -996, 951, -843, 1074, -660
    .long 1168, -461, 1237, -253, 1270, -35, 1228, 182, 1206, 402, 1130, 612, 995, 790, 863, 973
    .long 683, 1112, 466, 1180, 262, 1281, 34, 1265, -190, 1281, -416, 1249, -628, 1159, -775, 976
    .long -958, 849, -1058, 650, -1175, 464, -1220, 250, -1296, 35, -1227, -182, -1252, -417, -1094, -593
    .long -1032, -820, -826, -932, -651, -1059, -478, -1209, -253, -1237, -34, -1252, 193, -1297, 1062, -994
    .long 1465, -183, 1305, 720, 614, 1312, -279, 1447, -1073, 1004, -1476, 184, -1264, -698, -641, -1369
s62_ring_pattern128:
    .long -20, -128, 138, 55, -111, 85, 152, 253, -148, 242, -334, -6, -178, -302, 162, -287
    .long 339, -5, 371, 323, 117, 525, -213, 496, -437, 253, -539, -47, -363, -311, -125, -537
    .long 208, -488, 439, -252, 495, 45, -260, 684, -489, 501, -680, 278, -713, -33, -629, -310
    .long -433, -519, -186, -658, 95, -685, 390, -605, 571, -385, 673, -115, 696, 178, 576, 454
    .long 304, 588, 44, 734, -863, -257, -765, -506, -548, -669, -339, -827, -81, -855, 180, -856
    .long 451, -793, 631, -607, 812, -403, 904, -144, 924, 124, 803, 369, 675, 603, 479, 797
    .long 211, 862, -51, 861, -322, 862, -566, 734, -700, 498, -818, 272, -860, 14, 56, 1060
    .long -195, 1099, -407, 981, -625, 869, -840, 742, -984, 538, -1023, 299, -1062, 60, -1104, -189
    .long -1004, -415, -892, -641, -724, -819, -534, -972, -304, -1076, -60, -1063, 178, -1046, 411, -975
    .long 620, -879, 796, -704, 938, -516, 1082, -311, 1101, -59, 1090, 186, 1009, 429, 878, 625
    .long 710, 806, 538, 970, 282, 1004, 410, -1227, 620, -1128, 784, -989, 953, -850, 1069, -665
    .long 1167, -457, 1243, -246, 1264, -39, 1229, 189, 1206, 402, 1137, 619, 991, 785, 870, 968
    .long 684, 1108, 459, 1175, 264, 1286, 37, 1259, -193, 1283, -415, 1249, -627, 1163, -777, 971
    .long -953, 849, -1052, 656, -1178, 458, -1217, 251, -1293, 29, -1233, -189, -1256, -416, -1098, -596
    .long -1037, -817, -820, -926, -649, -1057, -476, -1206, -248, -1232, -31, -1257, 192, -1294, 1058, -996
    .long 1471, -189, 1298, 726, 616, 1318, -282, 1444, -1071, 1001, -1473, 179, -1269, -691, -647, -1375
s62_ring_pattern20:
    .long -112, 128, -39, -109, 117, 28, 290, 3, 172, 312, -174, 302, -309, 3, -184, -308
    .long 142, -243, 441, 333, 148, 470, -156, 444, -437, 303, -496, -8, -380, -292, -154, -492
    .long 170, -478, 447, -309, 489, 9, 639, 273
s62_ring_fallback5:
    .long -13, -106, 121, 52, -92, 69, -75, -342, 288, 92
s62_ring_pattern3:
    .long -6, 10, 7, 9, -4, -4
s62_find_vecs:
    .long 8, 8, 0, 0, 0, 0, 0
    .long 8, 8, 0, 1, 0, 0, 0
    .long 8, 8, 1, 0, 1, 0, -96
    .long 8, 8, 1, 1, 1, 12, 4
    .long 8, 8, 2, 0, 1, -48, -80
    .long 8, 8, 2, 1, 1, 0, 0
    .long 0, 0, 0, 0, 0, 0, 0
    .long 0, 0, 0, 1, 0, 0, 0
    .long 0, 0, 1, 0, 1, 36, -20
    .long 0, 0, 1, 1, 1, 0, 0
    .long 0, 0, 2, 0, 1, -64, 64
    .long 0, 0, 2, 1, 1, 0, 0
    .long -1234, 5678, 0, 0, 0, 0, 0
    .long -1234, 5678, 0, 1, 0, 0, 0
    .long -1234, 5678, 1, 0, 1, -1316, 5780
    .long -1234, 5678, 1, 1, 1, -1232, 5680
    .long -1234, 5678, 2, 0, 1, -1328, 5728
    .long -1234, 5678, 2, 1, 1, -1232, 5680
    .long 1000, -2000, 0, 0, 0, 0, 0
    .long 1000, -2000, 0, 1, 0, 0, 0
    .long 1000, -2000, 1, 0, 1, 1096, -2024
    .long 1000, -2000, 1, 1, 1, 996, -2004
    .long 1000, -2000, 2, 0, 1, 1040, -1936
    .long 1000, -2000, 2, 1, 1, 992, -2000
s62_chunk_vecs:
    .long 0, 0, 0, 0
    .long 0, 2, 13, 0
    .long 0, 34, 8, 0
    .long 0, 34, 0, 0
    .long 0, 64, -32, 0
    .long 0, 98, 0, 0
    .long 0, 1000, 2000, 0
    .long 0, -1234, 5678, 0
    .long 0, 77777, -50000, 0
    .long 1, 0, 0, 0
    .long 1, 2, 13, 0
    .long 1, 34, 8, 0
    .long 1, 34, 0, 0
    .long 1, 64, -32, 0
    .long 1, 98, 0, 0
    .long 1, 1000, 2000, 0
    .long 1, -1234, 5678, 0
    .long 1, 77777, -50000, 0
    .long 2, 0, 0, 0
    .long 2, 2, 13, 0
    .long 2, 34, 8, 0
    .long 2, 34, 0, 0
    .long 2, 64, -32, 0
    .long 2, 98, 0, 1
    .long 2, 1000, 2000, 0
    .long 2, -1234, 5678, 0
    .long 2, 77777, -50000, 0
    .long 3, 0, 0, 0
    .long 3, 2, 13, 0
    .long 3, 34, 8, 0
    .long 3, 34, 0, 0
    .long 3, 64, -32, 0
    .long 3, 98, 0, 0
    .long 3, 1000, 2000, 0
    .long 3, -1234, 5678, 0
    .long 3, 77777, -50000, 0
    .long 4, 0, 0, 0
    .long 4, 2, 13, 0
    .long 4, 34, 8, 0
    .long 4, 34, 0, 0
    .long 4, 64, -32, 0
    .long 4, 98, 0, 0
    .long 4, 1000, 2000, 0
    .long 4, -1234, 5678, 0
    .long 4, 77777, -50000, 0
    .long 5, 0, 0, 0
    .long 5, 2, 13, 0
    .long 5, 34, 8, 0
    .long 5, 34, 0, 0
    .long 5, 64, -32, 0
    .long 5, 98, 0, 0
    .long 5, 1000, 2000, 0
    .long 5, -1234, 5678, 0
    .long 5, 77777, -50000, 0
    .long 6, 0, 0, 0
    .long 6, 2, 13, 0
    .long 6, 34, 8, 0
    .long 6, 34, 0, 0
    .long 6, 64, -32, 0
    .long 6, 98, 0, 0
    .long 6, 1000, 2000, 0
    .long 6, -1234, 5678, 0
    .long 6, 77777, -50000, 0
    .long 7, 0, 0, 0
    .long 7, 2, 13, 0
    .long 7, 34, 8, 0
    .long 7, 34, 0, 0
    .long 7, 64, -32, 0
    .long 7, 98, 0, 0
    .long 7, 1000, 2000, 0
    .long 7, -1234, 5678, 0
    .long 7, 77777, -50000, 0
    .long 8, 0, 0, 0
    .long 8, 2, 13, 0
    .long 8, 34, 8, 0
    .long 8, 34, 0, 0
    .long 8, 64, -32, 0
    .long 8, 98, 0, 0
    .long 8, 1000, 2000, 0
    .long 8, -1234, 5678, 0
    .long 8, 77777, -50000, 0
    .long 9, 0, 0, 1
    .long 9, 2, 13, 0
    .long 9, 34, 8, 1
    .long 9, 34, 0, 1
    .long 9, 64, -32, 1
    .long 9, 98, 0, 1
    .long 9, 1000, 2000, 1
    .long 9, -1234, 5678, 1
    .long 9, 77777, -50000, 0
    .long 10, 0, 0, 0
    .long 10, 2, 13, 0
    .long 10, 34, 8, 0
    .long 10, 34, 0, 0
    .long 10, 64, -32, 0
    .long 10, 98, 0, 0
    .long 10, 1000, 2000, 0
    .long 10, -1234, 5678, 0
    .long 10, 77777, -50000, 0
    .long 11, 0, 0, 0
    .long 11, 2, 13, 0
    .long 11, 34, 8, 0
    .long 11, 34, 0, 0
    .long 11, 64, -32, 0
    .long 11, 98, 0, 0
    .long 11, 1000, 2000, 0
    .long 11, -1234, 5678, 0
    .long 11, 77777, -50000, 0
    .long 12, 0, 0, 0
    .long 12, 2, 13, 0
    .long 12, 34, 8, 0
    .long 12, 34, 0, 0
    .long 12, 64, -32, 0
    .long 12, 98, 0, 0
    .long 12, 1000, 2000, 0
    .long 12, -1234, 5678, 0
    .long 12, 77777, -50000, 0
    .long 13, 0, 0, 0
    .long 13, 2, 13, 0
    .long 13, 34, 8, 0
    .long 13, 34, 0, 0
    .long 13, 64, -32, 0
    .long 13, 98, 0, 0
    .long 13, 1000, 2000, 0
    .long 13, -1234, 5678, 0
    .long 13, 77777, -50000, 0
    .long 14, 0, 0, 0
    .long 14, 2, 13, 0
    .long 14, 34, 8, 0
    .long 14, 34, 0, 0
    .long 14, 64, -32, 0
    .long 14, 98, 0, 0
    .long 14, 1000, 2000, 0
    .long 14, -1234, 5678, 0
    .long 14, 77777, -50000, 0
    .long 15, 0, 0, 0
    .long 15, 2, 13, 0
    .long 15, 34, 8, 0
    .long 15, 34, 0, 0
    .long 15, 64, -32, 0
    .long 15, 98, 0, 0
    .long 15, 1000, 2000, 0
    .long 15, -1234, 5678, 0
    .long 15, 77777, -50000, 0
    .long 16, 0, 0, 0
    .long 16, 2, 13, 0
    .long 16, 34, 8, 0
    .long 16, 34, 0, 0
    .long 16, 64, -32, 0
    .long 16, 98, 0, 0
    .long 16, 1000, 2000, 0
    .long 16, -1234, 5678, 0
    .long 16, 77777, -50000, 0
    .long 17, 0, 0, 0
    .long 17, 2, 13, 0
    .long 17, 34, 8, 0
    .long 17, 34, 0, 0
    .long 17, 64, -32, 0
    .long 17, 98, 0, 0
    .long 17, 1000, 2000, 0
    .long 17, -1234, 5678, 0
    .long 17, 77777, -50000, 0
    .long 18, 0, 0, 0
    .long 18, 2, 13, 0
    .long 18, 34, 8, 0
    .long 18, 34, 0, 0
    .long 18, 64, -32, 0
    .long 18, 98, 0, 0
    .long 18, 1000, 2000, 0
    .long 18, -1234, 5678, 0
    .long 18, 77777, -50000, 0
    .long 19, 0, 0, 0
    .long 19, 2, 13, 1
    .long 19, 34, 8, 0
    .long 19, 34, 0, 0
    .long 19, 64, -32, 0
    .long 19, 98, 0, 0
    .long 19, 1000, 2000, 0
    .long 19, -1234, 5678, 0
    .long 19, 77777, -50000, 0
    .long 20, 0, 0, 0
    .long 20, 2, 13, 0
    .long 20, 34, 8, 0
    .long 20, 34, 0, 0
    .long 20, 64, -32, 0
    .long 20, 98, 0, 0
    .long 20, 1000, 2000, 0
    .long 20, -1234, 5678, 0
    .long 20, 77777, -50000, 0
s62_excl_forbidden:
    .long -393, -63, -367, -310, -329, -175, -297, 361, -280, 5, -279, 396, -271, -147, -255, 116
s62_excl_allowed:
    .long -382, 132, -378, 198, -373, -151, -368, -73, -345, 237, -336, -217, -335, 330, -333, -31
s62_range_vecs:
    .long 0, 0, 1, 0
    .long 0, 0, 10, 0
    .long 34, 0, 1, 0
    .long 34, 0, 10, 0
    .long 34, 8, 1, 0
    .long 34, 8, 10, 0
    .long 2, 13, 1, 1
    .long 2, 13, 10, 1
    .long 100, 100, 1, 0
    .long 100, 100, 10, 0
    .long -1234, 5678, 1, 0
    .long -1234, 5678, 10, 1
    .long 200, 200, 1, 0
    .long 200, 200, 10, 1
s62_nonmembers:
    .long 0, 0, 1, 1, 100, 100, 123456, 789
s62_first_fallback:
    .long -15, -131
s62_first_ring:
    .long -20, -128
s62_last_ring:
    .long -647, -1375

s62_n_ring_ret: .asciz "s62 ring count"
s62_n_ring_coord: .asciz "s62 ring coord"
s62_n_find_found: .asciz "s62 find found"
s62_n_find_x: .asciz "s62 find x"
s62_n_find_z: .asciz "s62 find z"
s62_n_chunk: .asciz "s62 chunk"
s62_n_round: .asciz "s62 round"
s62_n_entry_idx: .asciz "s62 entry index"
s62_n_excl_info: .asciz "s62 exclusion info"
s62_n_excl_other: .asciz "s62 exclusion other"
s62_n_excl_count: .asciz "s62 exclusion count"
s62_n_restrict: .asciz "s62 additional restrictions"
s62_n_excl_pill: .asciz "s62 pillager chunk"
s62_n_exclr_forb: .asciz "s62 range forbidden"
s62_n_exclr_allw: .asciz "s62 range allowed"
s62_n_range: .asciz "s62 structure range"
s62_n_sh_count: .asciz "s62 stronghold count"
s62_n_sh_contains: .asciz "s62 stronghold contains"
s62_n_sh_at: .asciz "s62 stronghold at"
s62_n_sh_chunk: .asciz "s62 stronghold chunk"
s62_n_sh_seed: .asciz "s62 stronghold seed mismatch"
s62_n_cb: .asciz "s62 default biome"
s62_n_gen_count: .asciz "s62 ring generate count"
s62_n_gen_none: .asciz "s62 ring invalid"

.section .bss
.align 8
s62_ring_buf: .zero 128 * 8
s62_out_xy:   .zero 8
s62_rand_state: .zero 8

.section .text

s62_cb_none:
    xor     eax, eax
    ret

s62_cb_all:
    mov     eax, 1
    ret

s62_cb_pattern:
    mov     eax, esi
    imul    eax, eax, 73856093
    mov     r8d, ecx
    imul    r8d, r8d, 19349663
    xor     eax, r8d
    xor     eax, edx
    and     eax, 7
    sete    al
    movzx   eax, al
    ret

s62_cb_corner:
    mov     eax, esi
    and     eax, 3
    jnz     .Ls62c_no
    mov     eax, ecx
    and     eax, 3
    sete    al
    movzx   eax, al
    ret
.Ls62c_no:
    xor     eax, eax
    ret

# s62_call_gen(rdi=out, esi=max, rdx=seed, ecx=count, r8d=distance,
#              r9d=spread, r10=cb, r11=ctx) -> rax
s62_call_gen:
    push    rbp
    mov     rbp, rsp
    sub     rsp, 16
    mov     qword ptr [rsp], r10
    mov     qword ptr [rsp + 8], r11
    call    sp_ring_positions_generate
    add     rsp, 16
    pop     rbp
    ret

s62_compare_pairs:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13d, edx
    xor     r14d, r14d
.Ls62cp_loop:
    cmp     r14d, r13d
    jge     .Ls62cp_done
    mov     eax, r14d
    movsxd  rax, eax
    movsxd  rdi, dword ptr [rbx + rax * 8]
    movsxd  rsi, dword ptr [r12 + rax * 8]
    lea     rdx, [rip + s62_n_ring_coord]
    call    rt_check_eq
    mov     eax, r14d
    movsxd  rax, eax
    movsxd  rdi, dword ptr [rbx + rax * 8 + 4]
    movsxd  rsi, dword ptr [r12 + rax * 8 + 4]
    lea     rdx, [rip + s62_n_ring_coord]
    call    rt_check_eq
    inc     r14d
    jmp     .Ls62cp_loop
.Ls62cp_done:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# S62_RING_TEST count, seed, distance, spread, cb_label, expected_label
.macro S62_RING_TEST count, seed, distance, spread, cb_label, expected_label
    lea     rdi, [rip + s62_ring_buf]
    mov     esi, 128
    mov     rdx, \seed
    mov     ecx, \count
    mov     r8d, \distance
    mov     r9d, \spread
    lea     r10, [rip + \cb_label]
    xor     r11d, r11d
    call    s62_call_gen
    mov     rdi, rax
    mov     rsi, \count
    lea     rdx, [rip + s62_n_ring_ret]
    call    rt_check_eq
    lea     rdi, [rip + s62_ring_buf]
    lea     rsi, [rip + \expected_label]
    mov     edx, \count
    call    s62_compare_pairs
.endm

s62_test_basic:
    sub     rsp, 8
    movsd   xmm0, qword ptr [rip + s62_d_25]
    call    sp_round_d_int
    S62_EQ32 3, s62_n_round
    movsd   xmm0, qword ptr [rip + s62_d_m25]
    call    sp_round_d_int
    S62_EQ32 -2, s62_n_round
    movsd   xmm0, qword ptr [rip + s62_d_049]
    call    sp_round_d_int
    S62_EQ32 0, s62_n_round
    movsd   xmm0, qword ptr [rip + s62_d_m05]
    call    sp_round_d_int
    S62_EQ32 0, s62_n_round
    # exclusion metadata arrays: only pillager_outposts (index 12) -> villages (19), count 10
    mov     edi, 12
    lea     rsi, [rip + s62_ring_buf]
    lea     rdx, [rip + s62_ring_buf + 4]
    call    sp_exclusion_info
    S62_EQ32 1, s62_n_excl_info
    mov     eax, dword ptr [rip + s62_ring_buf]
    S62_EQ32 19, s62_n_excl_other
    mov     eax, dword ptr [rip + s62_ring_buf + 4]
    S62_EQ32 10, s62_n_excl_count
    mov     edi, 0
    xor     esi, esi
    xor     edx, edx
    call    sp_exclusion_info
    S62_EQ32 0, s62_n_excl_info
    mov     edi, 19
    xor     esi, esi
    xor     edx, edx
    call    sp_exclusion_info
    S62_EQ32 0, s62_n_excl_info
    mov     edi, -1
    xor     esi, esi
    xor     edx, edx
    call    sp_exclusion_info
    S62_EQ32 0, s62_n_excl_info
    mov     edi, 21
    xor     esi, esi
    xor     edx, edx
    call    sp_exclusion_info
    S62_EQ32 0, s62_n_excl_info
    # entry index lookup for pillager / villages / strongholds
    mov     edi, 12
    call    ss_entry
    mov     rdi, rax
    call    sp_entry_index
    S62_EQ32 12, s62_n_entry_idx
    mov     edi, 15
    call    ss_entry
    mov     rdi, rax
    call    sp_entry_index
    S62_EQ32 15, s62_n_entry_idx
    # frequency=1 entries bypass reducer
    mov     edi, 15
    call    ss_entry
    mov     rdi, rax
    mov     rsi, 26
    xor     edx, edx
    xor     ecx, ecx
    call    sp_apply_additional_restrictions
    S62_EQ32 1, s62_n_restrict
    # pillager legacy_type_1 frequency hit at (32,0) / miss at (0,0)
    mov     edi, 12
    call    ss_entry
    mov     rdi, rax
    mov     rsi, 26
    mov     edx, 32
    xor     ecx, ecx
    call    sp_apply_additional_restrictions
    S62_EQ32 1, s62_n_restrict
    mov     edi, 12
    call    ss_entry
    mov     rdi, rax
    mov     rsi, 26
    xor     edx, edx
    xor     ecx, ecx
    call    sp_apply_additional_restrictions
    S62_EQ32 0, s62_n_restrict
    # buried treasure legacy_type_2 at (98,0) hit
    mov     edi, 2
    call    ss_entry
    mov     rdi, rax
    mov     rsi, 26
    mov     edx, 98
    xor     ecx, ecx
    call    sp_apply_additional_restrictions
    S62_EQ32 1, s62_n_restrict
    # mineshaft legacy_type_3 at (452,0) hit
    mov     edi, 7
    call    ss_entry
    mov     rdi, rax
    mov     rsi, 26
    mov     edx, 452
    xor     ecx, ecx
    call    sp_apply_additional_restrictions
    S62_EQ32 1, s62_n_restrict
    # default callback without a generator refuses safely
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    call    sp_default_biome_allowed
    S62_EQ32 0, s62_n_cb
    add     rsp, 8
    ret

s62_test_rings:
    sub     rsp, 8
    S62_RING_TEST 128, 26, 32, 3, s62_cb_none, s62_ring_fallback128
    S62_RING_TEST 128, 26, 32, 3, s62_cb_pattern, s62_ring_pattern128
    S62_RING_TEST 20, 12345, 32, 3, s62_cb_pattern, s62_ring_pattern20
    S62_RING_TEST 5, 0, 32, 3, s62_cb_none, s62_ring_fallback5
    S62_RING_TEST 3, -7, 1, 1, s62_cb_pattern, s62_ring_pattern3
    # invalid parameters
    lea     rdi, [rip + s62_ring_buf]
    mov     esi, 128
    mov     rdx, 26
    xor     ecx, ecx
    mov     r8d, 32
    mov     r9d, 3
    lea     r10, [rip + s62_cb_none]
    xor     r11d, r11d
    call    s62_call_gen
    S62_RAX_EQ 0, s62_n_ring_ret
    lea     rdi, [rip + s62_ring_buf]
    mov     esi, 128
    mov     rdx, 26
    mov     ecx, 4
    mov     r8d, 32
    mov     r9d, 0
    lea     r10, [rip + s62_cb_none]
    xor     r11d, r11d
    call    s62_call_gen
    S62_RAX_EQ -1, s62_n_ring_ret
    lea     rdi, [rip + s62_ring_buf]
    mov     esi, 2
    mov     rdx, 26
    mov     ecx, 3
    mov     r8d, 32
    mov     r9d, 3
    lea     r10, [rip + s62_cb_none]
    xor     r11d, r11d
    call    s62_call_gen
    S62_RAX_EQ -1, s62_n_ring_ret
    add     rsp, 8
    ret

s62_test_find:
    push    rbp
    mov     rbp, rsp
    push    rbx
    push    r12
    push    r13
    sub     rsp, 40
    lea     r12, [rip + s62_find_vecs]
    mov     r13d, 24
.Ls62f_loop:
    movsxd  rax, dword ptr [r12]
    imul    rax, rax, 31
    movsxd  rcx, dword ptr [r12 + 4]
    add     rax, rcx
    mov     rdi, rax
    call    ss_lcg_seed
    mov     qword ptr [rbp - 32], rax
    mov     eax, dword ptr [r12 + 4]
    mov     dword ptr [rsp], eax
    mov     dword ptr [rsp + 4], 112
    mov     dword ptr [rsp + 8], 1
    mov     eax, dword ptr [r12 + 12]
    mov     dword ptr [rsp + 12], eax
    lea     rsi, [rip + s62_cb_none]
    mov     eax, dword ptr [r12 + 8]
    cmp     eax, 1
    jne     .Ls62f_m2
    lea     rsi, [rip + s62_cb_pattern]
.Ls62f_m2:
    cmp     eax, 2
    jne     .Ls62f_m3
    lea     rsi, [rip + s62_cb_corner]
.Ls62f_m3:
    lea     rdi, [rbp - 40]
    xor     edx, edx
    lea     rcx, [rbp - 32]
    mov     r8d, dword ptr [r12]
    xor     r9d, r9d
    call    sp_find_biome_horizontal
    movsxd  rdi, eax
    movsxd  rsi, dword ptr [r12 + 16]
    lea     rdx, [rip + s62_n_find_found]
    call    rt_check_eq
    cmp     dword ptr [r12 + 16], 0
    je      .Ls62f_next
    movsxd  rdi, dword ptr [rbp - 40]
    movsxd  rsi, dword ptr [r12 + 20]
    lea     rdx, [rip + s62_n_find_x]
    call    rt_check_eq
    movsxd  rdi, dword ptr [rbp - 36]
    movsxd  rsi, dword ptr [r12 + 24]
    lea     rdx, [rip + s62_n_find_z]
    call    rt_check_eq
.Ls62f_next:
    add     r12, 28
    dec     r13d
    jnz     .Ls62f_loop
    add     rsp, 40
    pop     r13
    pop     r12
    pop     rbx
    pop     rbp
    ret

s62_test_chunks:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 8
    call    sp_stronghold_rings_reset
    lea     r12, [rip + s62_chunk_vecs]
    mov     r13d, 189
.Ls62cv_loop:
    mov     edi, dword ptr [r12]
    call    ss_entry
    mov     rbx, rax
    mov     rdi, rbx
    mov     rsi, 26
    mov     edx, dword ptr [r12 + 4]
    mov     ecx, dword ptr [r12 + 8]
    call    sp_is_structure_chunk
    movsxd  rdi, eax
    mov     esi, dword ptr [r12 + 12]
    lea     rdx, [rip + s62_n_chunk]
    call    rt_check_eq
    add     r12, 16
    dec     r13d
    jnz     .Ls62cv_loop
    add     rsp, 8
    pop     r13
    pop     r12
    pop     rbx
    ret

s62_test_exclusions:
    push    rbx
    push    r12
    push    r13
    push    r14
    sub     rsp, 24
    # forbidden points: pillager isStructureChunk=0, villages hasInRange=1
    lea     r12, [rip + s62_excl_forbidden]
    mov     r13d, 8
.Ls62ef_loop:
    mov     edi, 12
    call    ss_entry
    mov     rdi, rax
    mov     rsi, 26
    mov     edx, dword ptr [r12]
    mov     ecx, dword ptr [r12 + 4]
    call    sp_is_structure_chunk
    S62_EQ32 0, s62_n_excl_pill
    mov     edi, 19
    call    ss_entry
    mov     rdi, rax
    mov     rsi, 26
    mov     edx, dword ptr [r12]
    mov     ecx, dword ptr [r12 + 4]
    mov     r8d, 10
    call    sp_has_structure_chunk_in_range
    S62_EQ32 1, s62_n_exclr_forb
    add     r12, 8
    dec     r13d
    jnz     .Ls62ef_loop
    # allowed points: pillager isStructureChunk=1, villages hasInRange=0
    lea     r12, [rip + s62_excl_allowed]
    mov     r13d, 8
.Ls62ea_loop:
    mov     edi, 12
    call    ss_entry
    mov     rdi, rax
    mov     rsi, 26
    mov     edx, dword ptr [r12]
    mov     ecx, dword ptr [r12 + 4]
    call    sp_is_structure_chunk
    S62_EQ32 1, s62_n_excl_pill
    mov     edi, 19
    call    ss_entry
    mov     rdi, rax
    mov     rsi, 26
    mov     edx, dword ptr [r12]
    mov     ecx, dword ptr [r12 + 4]
    mov     r8d, 10
    call    sp_has_structure_chunk_in_range
    S62_EQ32 0, s62_n_exclr_allw
    add     r12, 8
    dec     r13d
    jnz     .Ls62ea_loop
    # range vectors
    lea     r12, [rip + s62_range_vecs]
    mov     r13d, 14
.Ls62rg_loop:
    mov     edi, 19
    call    ss_entry
    mov     rdi, rax
    mov     rsi, 26
    mov     edx, dword ptr [r12]
    mov     ecx, dword ptr [r12 + 4]
    mov     r8d, dword ptr [r12 + 8]
    call    sp_has_structure_chunk_in_range
    movsxd  rdi, eax
    mov     esi, dword ptr [r12 + 12]
    lea     rdx, [rip + s62_n_range]
    call    rt_check_eq
    add     r12, 16
    dec     r13d
    jnz     .Ls62rg_loop
    add     rsp, 24
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

s62_test_stronghold:
    push    rbx
    push    r12
    push    r13
    push    r14
    sub     rsp, 24
    call    sp_stronghold_rings_reset
    mov     rdi, 26
    lea     rsi, [rip + s62_cb_pattern]
    xor     edx, edx
    call    sp_stronghold_rings_generate
    mov     rdi, rax
    mov     rsi, 128
    lea     rdx, [rip + s62_n_sh_count]
    call    rt_check_eq
    call    sp_stronghold_rings_count
    S62_EQ32 128, s62_n_sh_count
    # every pattern128 ring position: contains=1, ring_at matches, chunk=1
    lea     r12, [rip + s62_ring_pattern128]
    lea     r13, [rip + s62_ring_buf]
    mov     r14d, 128
.Ls62sh_loop:
    mov     edi, dword ptr [r12]
    mov     esi, dword ptr [r12 + 4]
    call    sp_stronghold_rings_contains
    S62_EQ32 1, s62_n_sh_contains
    mov     eax, 128
    sub     eax, r14d
    mov     edi, eax
    lea     rsi, [rip + s62_out_xy]
    call    sp_stronghold_ring_at
    S62_EQ32 1, s62_n_sh_at
    movsxd  rdi, dword ptr [rip + s62_out_xy]
    movsxd  rsi, dword ptr [r12]
    lea     rdx, [rip + s62_n_sh_at]
    call    rt_check_eq
    movsxd  rdi, dword ptr [rip + s62_out_xy + 4]
    movsxd  rsi, dword ptr [r12 + 4]
    lea     rdx, [rip + s62_n_sh_at]
    call    rt_check_eq
    mov     edi, 15
    call    ss_entry
    mov     rdi, rax
    mov     rsi, 26
    mov     edx, dword ptr [r12]
    mov     ecx, dword ptr [r12 + 4]
    call    sp_is_structure_chunk
    S62_EQ32 1, s62_n_sh_chunk
    add     r12, 8
    dec     r14d
    jnz     .Ls62sh_loop
    # non-members
    lea     r12, [rip + s62_nonmembers]
    mov     r14d, 4
.Ls62sh_nm:
    mov     edi, dword ptr [r12]
    mov     esi, dword ptr [r12 + 4]
    call    sp_stronghold_rings_contains
    S62_EQ32 0, s62_n_sh_contains
    mov     edi, 15
    call    ss_entry
    mov     rdi, rax
    mov     rsi, 26
    mov     edx, dword ptr [r12]
    mov     ecx, dword ptr [r12 + 4]
    call    sp_is_structure_chunk
    S62_EQ32 0, s62_n_sh_chunk
    add     r12, 8
    dec     r14d
    jnz     .Ls62sh_nm
    # ring_at range edge; seed mismatch returns 0
    mov     edi, 128
    lea     rsi, [rip + s62_out_xy]
    call    sp_stronghold_ring_at
    S62_EQ32 0, s62_n_sh_at
    mov     edi, 15
    call    ss_entry
    mov     rdi, rax
    mov     rsi, 27
    mov     edx, dword ptr [rip + s62_first_ring]
    mov     ecx, dword ptr [rip + s62_first_ring + 4]
    call    sp_is_structure_chunk
    S62_EQ32 0, s62_n_sh_seed
    mov     rdi, 26
    xor     esi, esi
    xor     edx, edx
    call    sp_stronghold_rings_generate
    S62_RAX_EQ 128, s62_n_sh_count
    mov     edi, 15
    call    ss_entry
    mov     rdi, rax
    mov     rsi, 26
    mov     edx, dword ptr [rip + s62_first_fallback]
    mov     ecx, dword ptr [rip + s62_first_fallback + 4]
    call    sp_is_structure_chunk
    S62_EQ32 1, s62_n_sh_chunk
    add     rsp, 24
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

s62_test_gen_rings:
    push    rbx
    push    r12
    push    r13
    push    r14
    sub     rsp, 24
    call    biome_registry_default
    test    rax, rax
    jz      .Ls62gr_done
    mov     r12, rax
    # gen_create(world=0, biomeRegistry, blocks=0, seed=26)
    xor     edi, edi
    mov     rsi, r12
    xor     edx, edx
    mov     ecx, 26
    call    gen_create
    test    rax, rax
    jz      .Ls62gr_done
    mov     r13, rax
    # default callback wraps gen_biome_id_at(gen, nx*4, nz*4) != 0
    mov     rdi, r13
    mov     esi, 5
    mov     edx, 0
    mov     ecx, -7
    mov     dword ptr [rsp], 5
    mov     dword ptr [rsp + 4], -7
    call    sp_default_biome_allowed
    mov     ebx, eax
    mov     rdi, r13
    mov     esi, 20
    mov     edx, -28
    call    gen_biome_id_at
    test    eax, eax
    setne   al
    movzx   eax, al
    cmp     eax, ebx
    sete    al
    movzx   eax, al
    S62_EQ32 1, s62_n_cb
    call    sp_stronghold_rings_reset
    mov     rdi, r13
    mov     rsi, 26
    call    sp_stronghold_rings_generate_gen
    S62_RAX_EQ 128, s62_n_gen_count
    call    sp_stronghold_rings_count
    S62_EQ32 128, s62_n_gen_count
    # deterministic repeat
    mov     edi, 0
    lea     rsi, [rip + s62_out_xy]
    call    sp_stronghold_ring_at
    S62_EQ32 1, s62_n_sh_at
    mov     r14d, dword ptr [rip + s62_out_xy]
    mov     ebx, dword ptr [rip + s62_out_xy + 4]
    mov     rdi, r13
    mov     rsi, 26
    call    sp_stronghold_rings_generate_gen
    S62_RAX_EQ 128, s62_n_gen_count
    mov     edi, 0
    lea     rsi, [rip + s62_out_xy]
    call    sp_stronghold_ring_at
    movsxd  rdi, dword ptr [rip + s62_out_xy]
    movsxd  rsi, r14d
    lea     rdx, [rip + s62_n_gen_count]
    call    rt_check_eq
    movsxd  rdi, dword ptr [rip + s62_out_xy + 4]
    movsxd  rsi, ebx
    lea     rdx, [rip + s62_n_gen_count]
    call    rt_check_eq
    # every generated ring position is a structure chunk for strongholds
    mov     edi, 15
    call    ss_entry
    mov     r12, rax
    xor     r14d, r14d
.Ls62gr_loop:
    mov     edi, r14d
    lea     rsi, [rip + s62_out_xy]
    call    sp_stronghold_ring_at
    S62_EQ32 1, s62_n_sh_at
    mov     rdi, r12
    mov     rsi, 26
    mov     edx, dword ptr [rip + s62_out_xy]
    mov     ecx, dword ptr [rip + s62_out_xy + 4]
    call    sp_is_structure_chunk
    S62_EQ32 1, s62_n_sh_chunk
    inc     r14d
    cmp     r14d, 128
    jb      .Ls62gr_loop
.Ls62gr_done:
    add     rsp, 24
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global selftest62_main
.type selftest62_main, @function
selftest62_main:
    sub     rsp, 8
    call    s62_test_basic
    call    s62_test_rings
    call    s62_test_find
    call    s62_test_chunks
    call    s62_test_exclusions
    call    s62_test_stronghold
    call    s62_test_gen_rings
    add     rsp, 8
    ret
.size selftest62_main, . - selftest62_main

.section .note.GNU-stack,"",@progbits
