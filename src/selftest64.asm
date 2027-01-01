.intel_syntax noprefix
# Slice 64 selftest: official NBT structure templates + nether/end structure hook API.
.section .text
.global selftest64_main
.type selftest64_main, @function
selftest64_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 120
    # locals: 0 grid, 8..31 info[6], 32..47 content[4], 48..56 temp, 60 cx, 64 cz, 68 found
    call    chunk_grid_create
    test    rax, rax
    jnz     .Ls64_grid_ok
    S64_FAIL_MARKER:
    mov     eax, 999
    lea     rdx, [rip + s64_n_grid]
    movsxd  rdi, eax
    mov     rsi, 0
    call    rt_check_eq
    jmp     .Ls64_done
.Ls64_grid_ok:
    mov     qword ptr [rsp + 0], rax
    lea     rdi, [rip + st_template_count]
    mov     eax, dword ptr [rdi]
    movsxd  rdi, eax
    mov     rsi, 21
    lea     rdx, [rip + s64_n_template_count]
    call    rt_check_eq
    mov     edi, 0
    call    st_template_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_ptr_0]
    call    rt_check_eq
    mov     edi, 1
    call    st_template_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_ptr_1]
    call    rt_check_eq
    mov     edi, 4
    call    st_template_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_ptr_4]
    call    rt_check_eq
    mov     edi, 5
    call    st_template_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_ptr_5]
    call    rt_check_eq
    mov     edi, 9
    call    st_template_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_ptr_9]
    call    rt_check_eq
    mov     edi, 11
    call    st_template_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_ptr_11]
    call    rt_check_eq
    mov     edi, 12
    call    st_template_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_ptr_12]
    call    rt_check_eq
    mov     edi, 13
    call    st_template_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_ptr_13]
    call    rt_check_eq
    mov     edi, 14
    call    st_template_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_ptr_14]
    call    rt_check_eq
    mov     edi, 17
    call    st_template_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_ptr_17]
    call    rt_check_eq
    mov     edi, 18
    call    st_template_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_ptr_18]
    call    rt_check_eq
    mov     edi, 19
    call    st_template_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_ptr_19]
    call    rt_check_eq
    mov     edi, 20
    call    st_template_ptr
    test    rax, rax
    setne   al
    movzx   eax, al
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_ptr_20]
    call    rt_check_eq
    mov     edi, 2
    call    st_template_ptr
    test    rax, rax
    sete    al
    movzx   eax, al
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_ptr_absent_2]
    call    rt_check_eq
    mov     edi, 3
    call    st_template_ptr
    test    rax, rax
    sete    al
    movzx   eax, al
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_ptr_absent_3]
    call    rt_check_eq
    mov     edi, 6
    call    st_template_ptr
    test    rax, rax
    sete    al
    movzx   eax, al
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_ptr_absent_6]
    call    rt_check_eq
    mov     edi, 7
    call    st_template_ptr
    test    rax, rax
    sete    al
    movzx   eax, al
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_ptr_absent_7]
    call    rt_check_eq
    mov     edi, 8
    call    st_template_ptr
    test    rax, rax
    sete    al
    movzx   eax, al
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_ptr_absent_8]
    call    rt_check_eq
    mov     edi, 10
    call    st_template_ptr
    test    rax, rax
    sete    al
    movzx   eax, al
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_ptr_absent_10]
    call    rt_check_eq
    mov     edi, 15
    call    st_template_ptr
    test    rax, rax
    sete    al
    movzx   eax, al
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_ptr_absent_15]
    call    rt_check_eq
    mov     edi, 16
    call    st_template_ptr
    test    rax, rax
    sete    al
    movzx   eax, al
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_ptr_absent_16]
    call    rt_check_eq
    mov     edi, 0
    lea     rsi, [rsp + 8]
    call    st_template_info
    mov     eax, dword ptr [rsp + 8]
    movsxd  rdi, eax
    mov     rsi, 10
    lea     rdx, [rip + s64_n_w_0]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 12]
    movsxd  rdi, eax
    mov     rsi, 4
    lea     rdx, [rip + s64_n_h_0]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 16]
    movsxd  rdi, eax
    mov     rsi, 10
    lea     rdx, [rip + s64_n_d_0]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 20]
    movsxd  rdi, eax
    mov     rsi, 132
    lea     rdx, [rip + s64_n_cnt_0]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 24]
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_ccnt_0]
    call    rt_check_eq
    mov     edi, 0
    call    st_template_hash
    mov     rdi, rax
    mov     rsi, 744855881
    lea     rdx, [rip + s64_n_hash_0]
    call    rt_check_eq
    mov     edi, 1
    lea     rsi, [rsp + 8]
    call    st_template_info
    mov     eax, dword ptr [rsp + 8]
    movsxd  rdi, eax
    mov     rsi, 12
    lea     rdx, [rip + s64_n_w_1]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 12]
    movsxd  rdi, eax
    mov     rsi, 6
    lea     rdx, [rip + s64_n_h_1]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 16]
    movsxd  rdi, eax
    mov     rsi, 11
    lea     rdx, [rip + s64_n_d_1]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 20]
    movsxd  rdi, eax
    mov     rsi, 272
    lea     rdx, [rip + s64_n_cnt_1]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 24]
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_ccnt_1]
    call    rt_check_eq
    mov     edi, 1
    call    st_template_hash
    mov     rdi, rax
    mov     rsi, 1867645149
    lea     rdx, [rip + s64_n_hash_1]
    call    rt_check_eq
    mov     edi, 4
    lea     rsi, [rsp + 8]
    call    st_template_info
    mov     eax, dword ptr [rsp + 8]
    movsxd  rdi, eax
    mov     rsi, 9
    lea     rdx, [rip + s64_n_w_4]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 12]
    movsxd  rdi, eax
    mov     rsi, 16
    lea     rdx, [rip + s64_n_h_4]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 16]
    movsxd  rdi, eax
    mov     rsi, 9
    lea     rdx, [rip + s64_n_d_4]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 20]
    movsxd  rdi, eax
    mov     rsi, 327
    lea     rdx, [rip + s64_n_cnt_4]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 24]
    movsxd  rdi, eax
    mov     rsi, 0
    lea     rdx, [rip + s64_n_ccnt_4]
    call    rt_check_eq
    mov     edi, 4
    call    st_template_hash
    mov     rdi, rax
    mov     rsi, 223422781
    lea     rdx, [rip + s64_n_hash_4]
    call    rt_check_eq
    mov     edi, 5
    lea     rsi, [rsp + 8]
    call    st_template_info
    mov     eax, dword ptr [rsp + 8]
    movsxd  rdi, eax
    mov     rsi, 7
    lea     rdx, [rip + s64_n_w_5]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 12]
    movsxd  rdi, eax
    mov     rsi, 11
    lea     rdx, [rip + s64_n_h_5]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 16]
    movsxd  rdi, eax
    mov     rsi, 9
    lea     rdx, [rip + s64_n_d_5]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 20]
    movsxd  rdi, eax
    mov     rsi, 294
    lea     rdx, [rip + s64_n_cnt_5]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 24]
    movsxd  rdi, eax
    mov     rsi, 2
    lea     rdx, [rip + s64_n_ccnt_5]
    call    rt_check_eq
    mov     edi, 5
    call    st_template_hash
    mov     rdi, rax
    mov     rsi, 466059692
    lea     rdx, [rip + s64_n_hash_5]
    call    rt_check_eq
    mov     edi, 9
    lea     rsi, [rsp + 8]
    call    st_template_info
    mov     eax, dword ptr [rsp + 8]
    movsxd  rdi, eax
    mov     rsi, 7
    lea     rdx, [rip + s64_n_w_9]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 12]
    movsxd  rdi, eax
    mov     rsi, 7
    lea     rdx, [rip + s64_n_h_9]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 16]
    movsxd  rdi, eax
    mov     rsi, 6
    lea     rdx, [rip + s64_n_d_9]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 20]
    movsxd  rdi, eax
    mov     rsi, 26
    lea     rdx, [rip + s64_n_cnt_9]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 24]
    movsxd  rdi, eax
    mov     rsi, 0
    lea     rdx, [rip + s64_n_ccnt_9]
    call    rt_check_eq
    mov     edi, 9
    call    st_template_hash
    mov     rdi, rax
    mov     rsi, 3476080790
    lea     rdx, [rip + s64_n_hash_9]
    call    rt_check_eq
    mov     edi, 11
    lea     rsi, [rsp + 8]
    call    st_template_info
    mov     eax, dword ptr [rsp + 8]
    movsxd  rdi, eax
    mov     rsi, 6
    lea     rdx, [rip + s64_n_w_11]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 12]
    movsxd  rdi, eax
    mov     rsi, 6
    lea     rdx, [rip + s64_n_h_11]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 16]
    movsxd  rdi, eax
    mov     rsi, 7
    lea     rdx, [rip + s64_n_d_11]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 20]
    movsxd  rdi, eax
    mov     rsi, 92
    lea     rdx, [rip + s64_n_cnt_11]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 24]
    movsxd  rdi, eax
    mov     rsi, 0
    lea     rdx, [rip + s64_n_ccnt_11]
    call    rt_check_eq
    mov     edi, 11
    call    st_template_hash
    mov     rdi, rax
    mov     rsi, 1256689121
    lea     rdx, [rip + s64_n_hash_11]
    call    rt_check_eq
    mov     edi, 12
    lea     rsi, [rsp + 8]
    call    st_template_info
    mov     eax, dword ptr [rsp + 8]
    movsxd  rdi, eax
    mov     rsi, 15
    lea     rdx, [rip + s64_n_w_12]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 12]
    movsxd  rdi, eax
    mov     rsi, 21
    lea     rdx, [rip + s64_n_h_12]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 16]
    movsxd  rdi, eax
    mov     rsi, 15
    lea     rdx, [rip + s64_n_d_12]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 20]
    movsxd  rdi, eax
    mov     rsi, 1155
    lea     rdx, [rip + s64_n_cnt_12]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 24]
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_ccnt_12]
    call    rt_check_eq
    mov     edi, 12
    call    st_template_hash
    mov     rdi, rax
    mov     rsi, 2461140889
    lea     rdx, [rip + s64_n_hash_12]
    call    rt_check_eq
    mov     edi, 13
    lea     rsi, [rsp + 8]
    call    st_template_info
    mov     eax, dword ptr [rsp + 8]
    movsxd  rdi, eax
    mov     rsi, 10
    lea     rdx, [rip + s64_n_w_13]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 12]
    movsxd  rdi, eax
    mov     rsi, 9
    lea     rdx, [rip + s64_n_h_13]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 16]
    movsxd  rdi, eax
    mov     rsi, 7
    lea     rdx, [rip + s64_n_d_13]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 20]
    movsxd  rdi, eax
    mov     rsi, 213
    lea     rdx, [rip + s64_n_cnt_13]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 24]
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_ccnt_13]
    call    rt_check_eq
    mov     edi, 13
    call    st_template_hash
    mov     rdi, rax
    mov     rsi, 1683652882
    lea     rdx, [rip + s64_n_hash_13]
    call    rt_check_eq
    mov     edi, 14
    lea     rsi, [rsp + 8]
    call    st_template_info
    mov     eax, dword ptr [rsp + 8]
    movsxd  rdi, eax
    mov     rsi, 9
    lea     rdx, [rip + s64_n_w_14]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 12]
    movsxd  rdi, eax
    mov     rsi, 9
    lea     rdx, [rip + s64_n_h_14]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 16]
    movsxd  rdi, eax
    mov     rsi, 16
    lea     rdx, [rip + s64_n_d_14]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 20]
    movsxd  rdi, eax
    mov     rsi, 414
    lea     rdx, [rip + s64_n_cnt_14]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 24]
    movsxd  rdi, eax
    mov     rsi, 2
    lea     rdx, [rip + s64_n_ccnt_14]
    call    rt_check_eq
    mov     edi, 14
    call    st_template_hash
    mov     rdi, rax
    mov     rsi, 4274427937
    lea     rdx, [rip + s64_n_hash_14]
    call    rt_check_eq
    mov     edi, 17
    lea     rsi, [rsp + 8]
    call    st_template_info
    mov     eax, dword ptr [rsp + 8]
    movsxd  rdi, eax
    mov     rsi, 9
    lea     rdx, [rip + s64_n_w_17]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 12]
    movsxd  rdi, eax
    mov     rsi, 7
    lea     rdx, [rip + s64_n_h_17]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 16]
    movsxd  rdi, eax
    mov     rsi, 6
    lea     rdx, [rip + s64_n_d_17]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 20]
    movsxd  rdi, eax
    mov     rsi, 332
    lea     rdx, [rip + s64_n_cnt_17]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 24]
    movsxd  rdi, eax
    mov     rsi, 0
    lea     rdx, [rip + s64_n_ccnt_17]
    call    rt_check_eq
    mov     edi, 17
    call    st_template_hash
    mov     rdi, rax
    mov     rsi, 2386003976
    lea     rdx, [rip + s64_n_hash_17]
    call    rt_check_eq
    mov     edi, 18
    lea     rsi, [rsp + 8]
    call    st_template_info
    mov     eax, dword ptr [rsp + 8]
    movsxd  rdi, eax
    mov     rsi, 11
    lea     rdx, [rip + s64_n_w_18]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 12]
    movsxd  rdi, eax
    mov     rsi, 7
    lea     rdx, [rip + s64_n_h_18]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 16]
    movsxd  rdi, eax
    mov     rsi, 15
    lea     rdx, [rip + s64_n_d_18]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 20]
    movsxd  rdi, eax
    mov     rsi, 558
    lea     rdx, [rip + s64_n_cnt_18]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 24]
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_ccnt_18]
    call    rt_check_eq
    mov     edi, 18
    call    st_template_hash
    mov     rdi, rax
    mov     rsi, 3601094889
    lea     rdx, [rip + s64_n_hash_18]
    call    rt_check_eq
    mov     edi, 19
    lea     rsi, [rsp + 8]
    call    st_template_info
    mov     eax, dword ptr [rsp + 8]
    movsxd  rdi, eax
    mov     rsi, 7
    lea     rdx, [rip + s64_n_w_19]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 12]
    movsxd  rdi, eax
    mov     rsi, 11
    lea     rdx, [rip + s64_n_h_19]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 16]
    movsxd  rdi, eax
    mov     rsi, 11
    lea     rdx, [rip + s64_n_d_19]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 20]
    movsxd  rdi, eax
    mov     rsi, 335
    lea     rdx, [rip + s64_n_cnt_19]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 24]
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_ccnt_19]
    call    rt_check_eq
    mov     edi, 19
    call    st_template_hash
    mov     rdi, rax
    mov     rsi, 3135266878
    lea     rdx, [rip + s64_n_hash_19]
    call    rt_check_eq
    mov     edi, 20
    lea     rsi, [rsp + 8]
    call    st_template_info
    mov     eax, dword ptr [rsp + 8]
    movsxd  rdi, eax
    mov     rsi, 15
    lea     rdx, [rip + s64_n_w_20]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 12]
    movsxd  rdi, eax
    mov     rsi, 11
    lea     rdx, [rip + s64_n_h_20]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 16]
    movsxd  rdi, eax
    mov     rsi, 15
    lea     rdx, [rip + s64_n_d_20]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 20]
    movsxd  rdi, eax
    mov     rsi, 325
    lea     rdx, [rip + s64_n_cnt_20]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 24]
    movsxd  rdi, eax
    mov     rsi, 0
    lea     rdx, [rip + s64_n_ccnt_20]
    call    rt_check_eq
    mov     edi, 20
    call    st_template_hash
    mov     rdi, rax
    mov     rsi, 1194091345
    lea     rdx, [rip + s64_n_hash_20]
    call    rt_check_eq
    mov     edi, 19
    xor     esi, esi
    lea     rdx, [rsp + 32]
    call    st_template_content
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_c19_ok]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 32]
    movsxd  rdi, eax
    mov     rsi, 4
    lea     rdx, [rip + s64_n_c19_x]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 36]
    movsxd  rdi, eax
    mov     rsi, 5
    lea     rdx, [rip + s64_n_c19_y]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 40]
    movsxd  rdi, eax
    mov     rsi, 8
    lea     rdx, [rip + s64_n_c19_z]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 44]
    movsxd  rdi, eax
    mov     rsi, 359
    lea     rdx, [rip + s64_n_c19_st]
    call    rt_check_eq
    mov     edi, 19
    mov     esi, 1
    lea     rdx, [rsp + 32]
    call    st_template_content
    movsxd  rdi, eax
    mov     rsi, 0
    lea     rdx, [rip + s64_n_c19_oob]
    call    rt_check_eq
    mov     edi, 18
    xor     esi, esi
    lea     rdx, [rsp + 32]
    call    st_template_content
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_c18_ok]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 32]
    movsxd  rdi, eax
    mov     rsi, 9
    lea     rdx, [rip + s64_n_c18_x]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 36]
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_c18_y]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 40]
    movsxd  rdi, eax
    mov     rsi, 7
    lea     rdx, [rip + s64_n_c18_z]
    call    rt_check_eq
    mov     eax, dword ptr [rsp + 44]
    movsxd  rdi, eax
    mov     rsi, 394
    lea     rdx, [rip + s64_n_c18_st]
    call    rt_check_eq
    mov     rdi, qword ptr [rsp + 0]
    call    chunk_grid_clear
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, 19
    mov     edx, 8
    mov     ecx, 8
    mov     r8d, 100
    call    st_place_set_at
    movsxd  rdi, eax
    mov     rsi, 335
    lea     rdx, [rip + s64_n_p19_count]
    call    rt_check_eq
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, 8
    mov     edx, 100
    mov     ecx, 8
    call    chunk_grid_get_block
    movsxd  rdi, eax
    mov     rsi, 341
    lea     rdx, [rip + s64_n_p19_found]
    call    rt_check_eq
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, 8
    mov     edx, 104
    mov     ecx, 8
    call    chunk_grid_get_block
    movsxd  rdi, eax
    mov     rsi, 336
    lea     rdx, [rip + s64_n_p19_planks]
    call    rt_check_eq
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, 8
    mov     edx, 110
    mov     ecx, 8
    call    chunk_grid_get_block
    movsxd  rdi, eax
    mov     rsi, 336
    lea     rdx, [rip + s64_n_p19_roof]
    call    rt_check_eq
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, 9
    mov     edx, 105
    mov     ecx, 11
    call    chunk_grid_get_block
    movsxd  rdi, eax
    mov     rsi, 359
    lea     rdx, [rip + s64_n_p19_chest]
    call    rt_check_eq
    mov     rdi, qword ptr [rsp + 0]
    call    chunk_grid_non_air
    movsxd  rdi, eax
    mov     rsi, 335
    lea     rdx, [rip + s64_n_p19_nonair]
    call    rt_check_eq
    mov     rdi, qword ptr [rsp + 0]
    call    chunk_grid_clear
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, 18
    mov     edx, 8
    mov     ecx, 8
    mov     r8d, 100
    call    st_place_set_at
    movsxd  rdi, eax
    mov     rsi, 558
    lea     rdx, [rip + s64_n_p18_count]
    call    rt_check_eq
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, 12
    mov     edx, 101
    mov     ecx, 8
    call    chunk_grid_get_block
    movsxd  rdi, eax
    mov     rsi, 394
    lea     rdx, [rip + s64_n_p18_trial_spawner]
    call    rt_check_eq
    mov     rdi, qword ptr [rsp + 0]
    call    chunk_grid_clear
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, 2
    mov     edx, 8
    mov     ecx, 8
    mov     r8d, 100
    call    st_place_set_at
    movsxd  rdi, eax
    mov     rsi, 37
    lea     rdx, [rip + s64_n_p2_fallback_count]
    call    rt_check_eq
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, 8
    mov     edx, 100
    mov     ecx, 8
    call    chunk_grid_get_block
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_p2_fallback_floor]
    call    rt_check_eq
    xor     edi, edi
    mov     esi, 19
    mov     edx, 8
    mov     ecx, 8
    mov     r8d, 100
    call    st_place_set_at
    movsxd  rdi, eax
    mov     rsi, -1
    lea     rdx, [rip + s64_n_bad_grid]
    call    rt_check_eq
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, 21
    mov     edx, 8
    mov     ecx, 8
    mov     r8d, 100
    call    st_place_set_at
    movsxd  rdi, eax
    mov     rsi, -1
    lea     rdx, [rip + s64_n_bad_set]
    call    rt_check_eq
    mov     edi, 336
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    call    world_texel_rgba
    shr     eax, 24
    movsxd  rdi, eax
    mov     rsi, 255
    lea     rdx, [rip + s64_n_tex336_alpha]
    call    rt_check_eq
    mov     edi, 336
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    call    world_texel_rgba
    mov     dword ptr [rsp + 48], eax
    mov     edi, 500
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    call    world_texel_rgba
    cmp     eax, dword ptr [rsp + 48]
    setne   al
    movzx   eax, al
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_tex336_diff]
    call    rt_check_eq
    # Slice 64 climate biome source + structure class mapping
    mov     edi, 63
    mov     esi, 1000
    mov     edx, -2000
    call    cl_biome_at
    mov     dword ptr [rsp + 48], eax
    cmp     eax, 29
    setbe   al
    movzx   eax, al
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_cl_range]
    call    rt_check_eq
    mov     edi, 63
    mov     esi, 1000
    mov     edx, -2000
    call    cl_biome_at
    xor     eax, dword ptr [rsp + 48]
    movsxd  rdi, eax
    mov     rsi, 0
    lea     rdx, [rip + s64_n_cl_determ]
    call    rt_check_eq
    xor     edi, edi
    call    cl_structure_class
    movsxd  rdi, eax
    mov     rsi, 0
    lea     rdx, [rip + s64_n_cl_cls0]
    call    rt_check_eq
    mov     edi, 1
    call    cl_structure_class
    movsxd  rdi, eax
    mov     rsi, 2
    lea     rdx, [rip + s64_n_cl_cls1]
    call    rt_check_eq
    mov     edi, 5
    call    cl_structure_class
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_cl_cls5]
    call    rt_check_eq
    mov     edi, 35
    call    cl_structure_class
    movsxd  rdi, eax
    mov     rsi, 3
    lea     rdx, [rip + s64_n_cl_cls35]
    call    rt_check_eq
    mov     edi, 2
    call    cl_structure_class
    movsxd  rdi, eax
    mov     rsi, 0
    lea     rdx, [rip + s64_n_cl_cls2]
    call    rt_check_eq
    mov     edi, 63
    mov     esi, 1000
    mov     edx, -2000
    call    cl_biome_at
    mov     edi, eax
    call    cl_structure_class
    cmp     eax, 3
    setbe   al
    movzx   eax, al
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_cl_class_range]
    call    rt_check_eq
    mov     dword ptr [rsp + 68], 0
    xor     ebx, ebx
.Ls64_scan1_x:
    cmp     ebx, 40
    jge     .Ls64_scan1_done
    xor     ebp, ebp
.Ls64_scan1_z:
    cmp     ebp, 40
    jge     .Ls64_scan1_xnext
    mov     edi, 26
    mov     esi, ebx
    mov     edx, ebp
    mov     ecx, 1
    call    sl_chunk_mask
    test    eax, 0x2300
    jz      .Ls64_scan1_znext
    mov     dword ptr [rsp + 60], ebx
    mov     dword ptr [rsp + 64], ebp
    mov     dword ptr [rsp + 68], 1
    jmp     .Ls64_scan1_done
.Ls64_scan1_znext:
    inc     ebp
    jmp     .Ls64_scan1_z
.Ls64_scan1_xnext:
    inc     ebx
    jmp     .Ls64_scan1_x
.Ls64_scan1_done:
    mov     eax, dword ptr [rsp + 68]
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_dim1_found]
    call    rt_check_eq
    mov     rdi, qword ptr [rsp + 0]
    call    chunk_grid_clear
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, 6
    mov     edx, 1
    call    chunk_grid_fill_section
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, 26
    mov     edx, dword ptr [rsp + 60]
    mov     ecx, dword ptr [rsp + 64]
    mov     r8d, 1
    xor     r9d, r9d
    call    sl_place_dimension_structures
    test    eax, eax
    setg    al
    movzx   eax, al
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_dim1_placed]
    call    rt_check_eq
    mov     dword ptr [rsp + 68], 0
    xor     ebx, ebx
.Ls64_scan2_x:
    cmp     ebx, 80
    jge     .Ls64_scan2_done
    xor     ebp, ebp
.Ls64_scan2_z:
    cmp     ebp, 80
    jge     .Ls64_scan2_xnext
    mov     edi, 26
    mov     esi, ebx
    mov     edx, ebp
    mov     ecx, 2
    call    sl_chunk_mask
    test    eax, 0x10
    jz      .Ls64_scan2_znext
    mov     dword ptr [rsp + 60], ebx
    mov     dword ptr [rsp + 64], ebp
    mov     dword ptr [rsp + 68], 1
    jmp     .Ls64_scan2_done
.Ls64_scan2_znext:
    inc     ebp
    jmp     .Ls64_scan2_z
.Ls64_scan2_xnext:
    inc     ebx
    jmp     .Ls64_scan2_x
.Ls64_scan2_done:
    mov     eax, dword ptr [rsp + 68]
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_dim2_found]
    call    rt_check_eq
    mov     rdi, qword ptr [rsp + 0]
    call    chunk_grid_clear
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, 6
    mov     edx, 1
    call    chunk_grid_fill_section
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, 26
    mov     edx, dword ptr [rsp + 60]
    mov     ecx, dword ptr [rsp + 64]
    mov     r8d, 2
    xor     r9d, r9d
    call    sl_place_dimension_structures
    test    eax, eax
    setg    al
    movzx   eax, al
    movsxd  rdi, eax
    mov     rsi, 1
    lea     rdx, [rip + s64_n_dim2_placed]
    call    rt_check_eq
    jmp     .Ls64_done
.Ls64_done:
    add     rsp, 120
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .rodata
s64_n_template_count: .asciz "s64_template_count"
s64_n_ptr_0: .asciz "s64_ptr_0"
s64_n_ptr_1: .asciz "s64_ptr_1"
s64_n_ptr_4: .asciz "s64_ptr_4"
s64_n_ptr_5: .asciz "s64_ptr_5"
s64_n_ptr_9: .asciz "s64_ptr_9"
s64_n_ptr_11: .asciz "s64_ptr_11"
s64_n_ptr_12: .asciz "s64_ptr_12"
s64_n_ptr_13: .asciz "s64_ptr_13"
s64_n_ptr_14: .asciz "s64_ptr_14"
s64_n_ptr_17: .asciz "s64_ptr_17"
s64_n_ptr_18: .asciz "s64_ptr_18"
s64_n_ptr_19: .asciz "s64_ptr_19"
s64_n_ptr_20: .asciz "s64_ptr_20"
s64_n_ptr_absent_2: .asciz "s64_ptr_absent_2"
s64_n_ptr_absent_3: .asciz "s64_ptr_absent_3"
s64_n_ptr_absent_6: .asciz "s64_ptr_absent_6"
s64_n_ptr_absent_7: .asciz "s64_ptr_absent_7"
s64_n_ptr_absent_8: .asciz "s64_ptr_absent_8"
s64_n_ptr_absent_10: .asciz "s64_ptr_absent_10"
s64_n_ptr_absent_15: .asciz "s64_ptr_absent_15"
s64_n_ptr_absent_16: .asciz "s64_ptr_absent_16"
s64_n_w_0: .asciz "s64_w_0"
s64_n_h_0: .asciz "s64_h_0"
s64_n_d_0: .asciz "s64_d_0"
s64_n_cnt_0: .asciz "s64_cnt_0"
s64_n_ccnt_0: .asciz "s64_ccnt_0"
s64_n_hash_0: .asciz "s64_hash_0"
s64_n_w_1: .asciz "s64_w_1"
s64_n_h_1: .asciz "s64_h_1"
s64_n_d_1: .asciz "s64_d_1"
s64_n_cnt_1: .asciz "s64_cnt_1"
s64_n_ccnt_1: .asciz "s64_ccnt_1"
s64_n_hash_1: .asciz "s64_hash_1"
s64_n_w_4: .asciz "s64_w_4"
s64_n_h_4: .asciz "s64_h_4"
s64_n_d_4: .asciz "s64_d_4"
s64_n_cnt_4: .asciz "s64_cnt_4"
s64_n_ccnt_4: .asciz "s64_ccnt_4"
s64_n_hash_4: .asciz "s64_hash_4"
s64_n_w_5: .asciz "s64_w_5"
s64_n_h_5: .asciz "s64_h_5"
s64_n_d_5: .asciz "s64_d_5"
s64_n_cnt_5: .asciz "s64_cnt_5"
s64_n_ccnt_5: .asciz "s64_ccnt_5"
s64_n_hash_5: .asciz "s64_hash_5"
s64_n_w_9: .asciz "s64_w_9"
s64_n_h_9: .asciz "s64_h_9"
s64_n_d_9: .asciz "s64_d_9"
s64_n_cnt_9: .asciz "s64_cnt_9"
s64_n_ccnt_9: .asciz "s64_ccnt_9"
s64_n_hash_9: .asciz "s64_hash_9"
s64_n_w_11: .asciz "s64_w_11"
s64_n_h_11: .asciz "s64_h_11"
s64_n_d_11: .asciz "s64_d_11"
s64_n_cnt_11: .asciz "s64_cnt_11"
s64_n_ccnt_11: .asciz "s64_ccnt_11"
s64_n_hash_11: .asciz "s64_hash_11"
s64_n_w_12: .asciz "s64_w_12"
s64_n_h_12: .asciz "s64_h_12"
s64_n_d_12: .asciz "s64_d_12"
s64_n_cnt_12: .asciz "s64_cnt_12"
s64_n_ccnt_12: .asciz "s64_ccnt_12"
s64_n_hash_12: .asciz "s64_hash_12"
s64_n_w_13: .asciz "s64_w_13"
s64_n_h_13: .asciz "s64_h_13"
s64_n_d_13: .asciz "s64_d_13"
s64_n_cnt_13: .asciz "s64_cnt_13"
s64_n_ccnt_13: .asciz "s64_ccnt_13"
s64_n_hash_13: .asciz "s64_hash_13"
s64_n_w_14: .asciz "s64_w_14"
s64_n_h_14: .asciz "s64_h_14"
s64_n_d_14: .asciz "s64_d_14"
s64_n_cnt_14: .asciz "s64_cnt_14"
s64_n_ccnt_14: .asciz "s64_ccnt_14"
s64_n_hash_14: .asciz "s64_hash_14"
s64_n_w_17: .asciz "s64_w_17"
s64_n_h_17: .asciz "s64_h_17"
s64_n_d_17: .asciz "s64_d_17"
s64_n_cnt_17: .asciz "s64_cnt_17"
s64_n_ccnt_17: .asciz "s64_ccnt_17"
s64_n_hash_17: .asciz "s64_hash_17"
s64_n_w_18: .asciz "s64_w_18"
s64_n_h_18: .asciz "s64_h_18"
s64_n_d_18: .asciz "s64_d_18"
s64_n_cnt_18: .asciz "s64_cnt_18"
s64_n_ccnt_18: .asciz "s64_ccnt_18"
s64_n_hash_18: .asciz "s64_hash_18"
s64_n_w_19: .asciz "s64_w_19"
s64_n_h_19: .asciz "s64_h_19"
s64_n_d_19: .asciz "s64_d_19"
s64_n_cnt_19: .asciz "s64_cnt_19"
s64_n_ccnt_19: .asciz "s64_ccnt_19"
s64_n_hash_19: .asciz "s64_hash_19"
s64_n_w_20: .asciz "s64_w_20"
s64_n_h_20: .asciz "s64_h_20"
s64_n_d_20: .asciz "s64_d_20"
s64_n_cnt_20: .asciz "s64_cnt_20"
s64_n_ccnt_20: .asciz "s64_ccnt_20"
s64_n_hash_20: .asciz "s64_hash_20"
s64_n_c19_ok: .asciz "s64_c19_ok"
s64_n_c19_x: .asciz "s64_c19_x"
s64_n_c19_y: .asciz "s64_c19_y"
s64_n_c19_z: .asciz "s64_c19_z"
s64_n_c19_st: .asciz "s64_c19_st"
s64_n_c19_oob: .asciz "s64_c19_oob"
s64_n_c18_ok: .asciz "s64_c18_ok"
s64_n_c18_x: .asciz "s64_c18_x"
s64_n_c18_y: .asciz "s64_c18_y"
s64_n_c18_z: .asciz "s64_c18_z"
s64_n_c18_st: .asciz "s64_c18_st"
s64_n_p19_count: .asciz "s64_p19_count"
s64_n_p19_found: .asciz "s64_p19_found"
s64_n_p19_planks: .asciz "s64_p19_planks"
s64_n_p19_roof: .asciz "s64_p19_roof"
s64_n_p19_chest: .asciz "s64_p19_chest"
s64_n_p19_nonair: .asciz "s64_p19_nonair"
s64_n_p18_count: .asciz "s64_p18_count"
s64_n_p18_trial_spawner: .asciz "s64_p18_trial_spawner"
s64_n_p2_fallback_count: .asciz "s64_p2_fallback_count"
s64_n_p2_fallback_floor: .asciz "s64_p2_fallback_floor"
s64_n_bad_grid: .asciz "s64_bad_grid"
s64_n_bad_set: .asciz "s64_bad_set"
s64_n_tex336_alpha: .asciz "s64_tex336_alpha"
s64_n_tex336_diff: .asciz "s64_tex336_diff"
s64_n_dim1_found: .asciz "s64_dim1_found"
s64_n_dim1_placed: .asciz "s64_dim1_placed"
s64_n_dim2_found: .asciz "s64_dim2_found"
s64_n_dim2_placed: .asciz "s64_dim2_placed"
s64_n_grid: .asciz "s64_grid"


s64_n_cl_range: .asciz "s64_cl_range"
s64_n_cl_determ: .asciz "s64_cl_determ"
s64_n_cl_cls0: .asciz "s64_cl_cls0"
s64_n_cl_cls1: .asciz "s64_cl_cls1"
s64_n_cl_cls5: .asciz "s64_cl_cls5"
s64_n_cl_cls35: .asciz "s64_cl_cls35"
s64_n_cl_cls2: .asciz "s64_cl_cls2"
s64_n_cl_class_range: .asciz "s64_cl_class_range"

.section .note.GNU-stack,"",@progbits
