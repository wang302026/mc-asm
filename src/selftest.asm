.intel_syntax noprefix

.equ NBT_GOOD_LEN, 64

.section .bss
.align 16
test_buf:
    .skip 256
pkt_buf:
    .skip 128
frame_buf:
    .skip 160

.section .rodata
.align 16
varint_cases:
    .long 0, 1
    .byte 0x00, 0, 0, 0, 0, 0, 0, 0
    .long 1, 1
    .byte 0x01, 0, 0, 0, 0, 0, 0, 0
    .long 127, 1
    .byte 0x7F, 0, 0, 0, 0, 0, 0, 0
    .long 128, 2
    .byte 0x80, 0x01, 0, 0, 0, 0, 0, 0
    .long 300, 2
    .byte 0xAC, 0x02, 0, 0, 0, 0, 0, 0
    .long 2147483647, 5
    .byte 0xFF, 0xFF, 0xFF, 0xFF, 0x07, 0, 0, 0
    .long 0xFFFFFFFF, 5
    .byte 0xFF, 0xFF, 0xFF, 0xFF, 0x0F, 0, 0, 0

.align 8
varlong_cases:
    .quad 0
    .long 1
    .byte 0x00, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .quad 1
    .long 1
    .byte 0x01, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .quad 127
    .long 1
    .byte 0x7F, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .quad 128
    .long 2
    .byte 0x80, 0x01, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .quad 300
    .long 2
    .byte 0xAC, 0x02, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .quad 0x7FFFFFFFFFFFFFFF
    .long 9
    .byte 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0x7F, 0, 0, 0
    .quad 0xFFFFFFFFFFFFFFFF
    .long 10
    .byte 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0x01, 0, 0

be16_bytes:
    .byte 0x63, 0xDD
be32_bytes:
    .byte 0x01, 0x02, 0x03, 0x04
be64_bytes:
    .byte 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08

str_localhost:
    .ascii "localhost"

nbt_good:
    .byte 0x0A, 0x00, 0x04, 0x44, 0x61, 0x74, 0x61, 0x08, 0x00, 0x04, 0x6E, 0x61, 0x6D, 0x65, 0x00, 0x05
    .byte 0x68, 0x65, 0x6C, 0x6C, 0x6F, 0x03, 0x00, 0x03, 0x6E, 0x75, 0x6D, 0x00, 0x00, 0x00, 0x2A, 0x09
    .byte 0x00, 0x04, 0x6C, 0x69, 0x73, 0x74, 0x03, 0x00, 0x00, 0x00, 0x02, 0x00, 0x00, 0x00, 0x01, 0x00
    .byte 0x00, 0x00, 0x02, 0x0A, 0x00, 0x03, 0x73, 0x75, 0x62, 0x01, 0x00, 0x01, 0x61, 0x01, 0x00, 0x00

s_banner:
    .asciz "MC-ASM 26.3 SLICE 14 - pure x86-64 assembly (GAS Intel syntax)\n"
s_runtime_ok:
    .asciz "runtime .............. OK\n"
s_varint_ok:
    .asciz "varint ............... OK (7 cases, encode+decode)\n"
s_varlong_ok:
    .asciz "varlong .............. OK (7 cases, encode+decode)\n"
s_be_ok:
    .asciz "big-endian ........... OK (u16/u32/u64)\n"
s_nbt_ok:
    .asciz "nbt .................. OK (64-byte compound; truncated/bad-type rejected)\n"
s_handshake:
    .asciz "handshake frame: "
s_handshake_ok:
    .asciz "\nprotocol handshake ... OK (status | protocol 777 | localhost | 25565 | next=1)\n"
s_passed:
    .asciz "tests passed: "
s_failed:
    .asciz "tests failed: "
s_pass:
    .asciz "RESULT: PASS - mc-asm slice 55\n"
s_fail:
    .asciz "RESULT: FAIL - mc-asm slice 55\n"

nm_varint_len:      .asciz "varint.len"
nm_varint_bytes:    .asciz "varint.bytes"
nm_varint_value:    .asciz "varint.value"
nm_varint_consumed: .asciz "varint.consumed"
nm_varlong_len:      .asciz "varlong.len"
nm_varlong_bytes:    .asciz "varlong.bytes"
nm_varlong_value:    .asciz "varlong.value"
nm_varlong_consumed: .asciz "varlong.consumed"
nm_be16_write: .asciz "be16.write"
nm_be16_read:  .asciz "be16.read"
nm_be32_write: .asciz "be32.write"
nm_be32_read:  .asciz "be32.read"
nm_be64_write: .asciz "be64.write"
nm_be64_read:  .asciz "be64.read"
nm_nbt_valid:     .asciz "nbt.valid"
nm_nbt_truncated: .asciz "nbt.truncated"
nm_nbt_badtype:   .asciz "nbt.badtype"
nm_frame_payload: .asciz "frame.payload_len"
nm_frame_prefix:  .asciz "frame.prefix_len"
nm_frame_proto:   .asciz "frame.protocol"

.section .text
.global selftest_main
.type selftest_main, @function
selftest_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15

    lea     rdi, [rip + s_banner]
    call    rt_print_cstr
    lea     rdi, [rip + s_runtime_ok]
    call    rt_print_cstr

# ---------------- varint table ----------------
    lea     r12, [rip + varint_cases]
    mov     r13d, 7
.Lvcase_loop:
    mov     edi, dword ptr [r12]
    lea     rsi, [rip + test_buf]
    call    varint_encode
    mov     r14, rax
    mov     rdi, r14
    mov     esi, dword ptr [r12 + 4]
    lea     rdx, [rip + nm_varint_len]
    call    rt_check_eq

    lea     rdi, [rip + test_buf]
    lea     rsi, [r12 + 8]
    mov     rdx, r14
    call    rt_memcmp
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm_varint_bytes]
    call    rt_check_eq

    lea     rdi, [rip + test_buf]
    mov     rsi, r14
    call    varint_decode
    mov     ebx, eax
    mov     r15d, edx
    mov     edi, ebx
    mov     esi, dword ptr [r12]
    lea     rdx, [rip + nm_varint_value]
    call    rt_check_eq
    mov     edi, r15d
    mov     esi, dword ptr [r12 + 4]
    lea     rdx, [rip + nm_varint_consumed]
    call    rt_check_eq

    add     r12, 16
    dec     r13d
    jnz     .Lvcase_loop
    lea     rdi, [rip + s_varint_ok]
    call    rt_print_cstr

# ---------------- varlong table ----------------
    lea     r12, [rip + varlong_cases]
    mov     r13d, 7
.Lvlcase_loop:
    mov     rdi, qword ptr [r12]
    lea     rsi, [rip + test_buf]
    call    varlong_encode
    mov     r14, rax
    mov     rdi, r14
    mov     esi, dword ptr [r12 + 8]
    lea     rdx, [rip + nm_varlong_len]
    call    rt_check_eq

    lea     rdi, [rip + test_buf]
    lea     rsi, [r12 + 12]
    mov     rdx, r14
    call    rt_memcmp
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm_varlong_bytes]
    call    rt_check_eq

    lea     rdi, [rip + test_buf]
    mov     rsi, r14
    call    varlong_decode
    mov     rbx, rax
    mov     r15, rdx
    mov     rdi, rbx
    mov     rsi, qword ptr [r12]
    lea     rdx, [rip + nm_varlong_value]
    call    rt_check_eq
    mov     rdi, r15
    mov     esi, dword ptr [r12 + 8]
    lea     rdx, [rip + nm_varlong_consumed]
    call    rt_check_eq

    add     r12, 24
    dec     r13d
    jnz     .Lvlcase_loop
    lea     rdi, [rip + s_varlong_ok]
    call    rt_print_cstr

# ---------------- big-endian tests ----------------
    lea     rdi, [rip + test_buf]
    mov     esi, 0x63DD
    call    be_write_u16
    lea     rdi, [rip + test_buf]
    lea     rsi, [rip + be16_bytes]
    mov     edx, 2
    call    rt_memcmp
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm_be16_write]
    call    rt_check_eq
    lea     rdi, [rip + be16_bytes]
    call    be_read_u16
    mov     edi, eax
    mov     esi, 0x63DD
    lea     rdx, [rip + nm_be16_read]
    call    rt_check_eq

    lea     rdi, [rip + test_buf]
    mov     esi, 0x01020304
    call    be_write_u32
    lea     rdi, [rip + test_buf]
    lea     rsi, [rip + be32_bytes]
    mov     edx, 4
    call    rt_memcmp
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm_be32_write]
    call    rt_check_eq
    lea     rdi, [rip + be32_bytes]
    call    be_read_u32
    mov     edi, eax
    mov     esi, 0x01020304
    lea     rdx, [rip + nm_be32_read]
    call    rt_check_eq

    lea     rdi, [rip + test_buf]
    mov     rsi, 0x0102030405060708
    call    be_write_u64
    lea     rdi, [rip + test_buf]
    lea     rsi, [rip + be64_bytes]
    mov     edx, 8
    call    rt_memcmp
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm_be64_write]
    call    rt_check_eq
    lea     rdi, [rip + be64_bytes]
    call    be_read_u64
    mov     rdi, rax
    mov     rsi, 0x0102030405060708
    lea     rdx, [rip + nm_be64_read]
    call    rt_check_eq
    lea     rdi, [rip + s_be_ok]
    call    rt_print_cstr

# ---------------- NBT tests ----------------
    lea     rdi, [rip + nbt_good]
    mov     esi, NBT_GOOD_LEN
    call    nbt_validate
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm_nbt_valid]
    call    rt_check_eq

    lea     rdi, [rip + nbt_good]
    mov     esi, NBT_GOOD_LEN - 1
    call    nbt_validate
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm_nbt_truncated]
    call    rt_check_eq

    lea     rdi, [rip + test_buf]
    lea     rsi, [rip + nbt_good]
    mov     edx, NBT_GOOD_LEN
    call    rt_memcpy
    mov     byte ptr [rip + test_buf], 0x0F
    lea     rdi, [rip + test_buf]
    mov     esi, NBT_GOOD_LEN
    call    nbt_validate
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm_nbt_badtype]
    call    rt_check_eq
    lea     rdi, [rip + s_nbt_ok]
    call    rt_print_cstr

# ---------------- handshake frame ----------------
    lea     r12, [rip + pkt_buf]
    xor     edi, edi
    mov     rsi, r12
    call    varint_encode             # packet id 0x00
    add     r12, rax

    mov     edi, 777
    mov     rsi, r12
    call    varint_encode             # protocol 777
    add     r12, rax

    mov     edi, 9
    mov     rsi, r12
    call    varint_encode             # string length 9
    add     r12, rax
    mov     rdi, r12
    lea     rsi, [rip + str_localhost]
    mov     edx, 9
    call    rt_memcpy
    add     r12, 9

    mov     rdi, r12
    mov     esi, 25565
    call    be_write_u16              # port 25565
    add     r12, 2

    mov     edi, 1
    mov     rsi, r12
    call    varint_encode             # next state = status
    add     r12, rax

    lea     rbx, [rip + pkt_buf]
    mov     r14, r12
    sub     r14, rbx                  # payload length
    mov     rdi, r14
    lea     rsi, [rip + frame_buf]
    call    varint_encode             # frame length prefix
    mov     r15, rax
    lea     rdi, [rip + frame_buf]
    add     rdi, r15
    lea     rsi, [rip + pkt_buf]
    mov     rdx, r14
    call    rt_memcpy
    mov     r12, r15
    add     r12, r14                  # total frame bytes

    lea     rdi, [rip + frame_buf]
    mov     rsi, 5
    call    varint_decode
    mov     ebx, eax
    mov     r13d, edx
    mov     edi, ebx
    mov     rsi, r14
    lea     rdx, [rip + nm_frame_payload]
    call    rt_check_eq
    mov     edi, r13d
    mov     rsi, r15
    lea     rdx, [rip + nm_frame_prefix]
    call    rt_check_eq

    lea     rdi, [rip + frame_buf]
    add     rdi, r15
    inc     rdi
    mov     esi, 5
    call    varint_decode
    mov     edi, eax
    mov     esi, 777
    lea     rdx, [rip + nm_frame_proto]
    call    rt_check_eq

    lea     rdi, [rip + s_handshake]
    call    rt_print_cstr
    lea     rdi, [rip + frame_buf]
    mov     rsi, r12
    call    rt_print_hex_buf
    lea     rdi, [rip + s_handshake_ok]
    call    rt_print_cstr

# ---------------- slice 1 tests ----------------
    call    selftest1_main

# ---------------- slice 2 tests ----------------
    call    selftest2_main

# ---------------- slice 3 tests ----------------
    call    selftest3_main

# ---------------- slice 4 tests ----------------
    call    selftest4_main

# ---------------- slice 5 tests ----------------
    call    selftest5_main

# ---------------- slice 6 tests ----------------
    call    selftest6_main

# ---------------- slice 7 tests ----------------
    call    selftest7_main

# ---------------- slice 8 tests ----------------
    call    selftest8_main

# ---------------- slice 9 tests ----------------
    call    selftest9_main

# ---------------- slice 10 tests ----------------
    call    selftest10_main

# ---------------- slice 11-13 tests ----------------
    call    selftest11_main

# ---------------- slice 14 tests ----------------
    call    selftest14_main

# ---------------- slice 15 tests ----------------
    call    selftest15_main
    call    selftest15b_main
    call    selftest15c_main
    call    selftest15d_main
    call    selftest15e_main
    call    selftest15f_main
    call    selftest15g_main
    call    selftest15h_main
    call    selftest15i_main
    call    selftest15j_main
    call    selftest15k_main
    call    selftest15l_main
    call    selftest15m_main
    call    selftest15n_main
    call    selftest15o_main
    call    selftest15p_main
    call    selftest15q_main
    call    selftest15r_main
    call    selftest15s_main
    call    selftest15t_main
    call    selftest15u_main
    call    selftest15v_main
    call    selftest15w_main
    call    selftest16_main
    call    selftest16b_main
    call    selftest16c_main
    call    selftest16d_main
    call    selftest16e_main
    call    selftest16f_main
    call    selftest16g_main
    call    selftest16h_main
    call    selftest16i_main
    call    selftest16j_main
    call    selftest16k_main
    call    selftest16l_main
    call    selftest16m_main
    call    selftest16n_main
    call    selftest16o_main
    call    selftest16p_main
    call    selftest16q_main
    call    selftest16r_main
    call    selftest16s_main
    call    selftest16t_main
    call    selftest16u_main
    call    selftest16v_main
    call    selftest16w_main
    call    selftest16x_main
    call    selftest16y_main
    call    selftest16z_main
    call    selftest16aa_main
    call    selftest16ab_main
    call    selftest16ac_main
    call    selftest16ad_main
    call    selftest16ae_main
    call    selftest16af_main
    call    selftest16ag_main
    call    selftest16ah_main
    call    selftest16ai_main
    call    selftest16aj_main
    call    selftest16ak_main
    call    selftest16al_main
    call    selftest16am_main
    call    selftest16an_main
    call    selftest16ao_main
    call    selftest16ap_main
    call    selftest16aq_main
    call    selftest16ar_main
    call    selftest16as_main
    call    selftest16at_main
    call    selftest16au_main
    call    selftest_bulk_main
    call    selftest17_main
    call    selftest17b_main
    call    selftest18a_main
    call    selftest18b_main
    call    selftest18c_main
    call    selftest19a_main
    call    selftest19b_main
    call    selftest19c_main
    call    selftest19d_main
    call    selftest19e_main
    call    selftest19f_main
    call    selftest20a_main
    call    selftest20b_main
    call    selftest20c_main
    call    selftest20d_main
    call    selftest20e_main
    call    selftest20f_main
    call    selftest20g_main
    call    selftest21_main
    call    selftest21b_main
    call    selftest22_main
    call    selftest22b_main
    call    selftest23_main
    call    selftest24_main
    call    selftest25_main
    call    selftest26_main
    call    selftest27_main
    call    selftest28_main
    call    selftest29_main
    call    selftest30_main
    call    selftest31_main
    call    selftest32_main
    call    selftest33_main
    call    selftest34_main
    call    selftest35_main
    call    selftest36_main
    call    selftest37_main
    call    selftest38_main
    call    selftest39_main
    call    selftest40_main
    call    selftest41_main
    call    selftest42_main
    call    selftest43_main
    call    selftest44_main

# ---------------- slice 44/45 tests ----------------
    call    selftest45_main
    call    selftest46_main
    call    selftest46b_main
    call    selftest47_main
    call    selftest48_main
    call    selftest49_main
    call    selftest50_main
    call    selftest51_main
    call    selftest52_main
    call    selftest53_main
    call    selftest53b_main
    call    selftest54_main
    call    rt_arena_init
    call    selftest55_main
    call    selftest56_main
    call    selftest57_main
    call    selftest58_main
    call    selftest59_main
    call    selftest60_main
    call    selftest61_main
    call    selftest62_main
    call    selftest63_main
    call    selftest64_main

# ---------------- summary ----------------
    call    rt_get_passed
    mov     rbx, rax
    call    rt_get_failures
    mov     r12, rax
    lea     rdi, [rip + s_passed]
    call    rt_print_cstr
    mov     edi, ebx
    call    rt_print_u32
    lea     rdi, [rip + s_newline]
    call    rt_print_cstr
    lea     rdi, [rip + s_failed]
    call    rt_print_cstr
    mov     edi, r12d
    call    rt_print_u32
    lea     rdi, [rip + s_newline]
    call    rt_print_cstr

    test    r12, r12
    jnz     .Lselftest_fail
    lea     rdi, [rip + s_pass]
    call    rt_print_cstr
    xor     eax, eax
    jmp     .Lselftest_exit
.Lselftest_fail:
    lea     rdi, [rip + s_fail]
    call    rt_print_cstr
    mov     eax, 1
.Lselftest_exit:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
