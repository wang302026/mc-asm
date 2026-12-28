.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 phase 23 selftests: cake
# ---------------------------------------------------------------------------

.section .bss
.align 16
s15w_buf:  .skip 64
s15w_buf2: .skip 64

.section .rodata
n_w_cre:  .asciz "cake.create.nonnull"
n_w_g0:   .asciz "cake.create.get0"
n_w_s7:   .asciz "cake.create.slices7"
n_w_e0:   .asciz "cake.create.empty0"
n_w_e1:   .asciz "cake.eat.first_ret1"
n_w_b1:   .asciz "cake.eat.first_bites1"
n_w_sl6:  .asciz "cake.eat.first_slices6"
n_w_loop: .asciz "cake.eat.seven_total_ret1"
n_w_b7:   .asciz "cake.eat.bites7"
n_w_e7:   .asciz "cake.eat.empty1"
n_w_s0:   .asciz "cake.eat.slices0"
n_w_eat0: .asciz "cake.eat.empty_ret0"
n_w_setn: .asciz "cake.set.null0"
n_w_setneg:.asciz "cake.set.neg_0"
n_w_set8: .asciz "cake.set.8_0"
n_w_set3: .asciz "cake.set.3_ret1"
n_w_g3:   .asciz "cake.set.3_bites3"
n_w_sl4:  .asciz "cake.set.3_slices4"
n_w_set7: .asciz "cake.set.7_ret1"
n_w_e7b:  .asciz "cake.set.7_empty1"
n_w_clr:  .asciz "cake.clear.bites0"
n_w_clre: .asciz "cake.clear.empty0"
n_w_gn:   .asciz "cake.get.null_m1"
n_w_sn:   .asciz "cake.slices.null_m1"
n_w_eatn: .asciz "cake.eat.null_m1"
n_w_en:   .asciz "cake.empty.null1"
n_w_cp_n: .asciz "cake.copy.null0"
n_w_cp1:  .asciz "cake.copy.ret1"
n_w_eq1:  .asciz "cake.copy.equals1"
n_w_dg6:  .asciz "cake.copy.get6"
n_w_eq0:  .asciz "cake.copy.mutated_equals0"
n_w_cp2:  .asciz "cake.copy.recopy_ret1"
n_w_eq2:  .asciz "cake.copy.equals1_again"
n_w_ser_n:.asciz "cake.ser.null0"
n_w_ser_c:.asciz "cake.ser.cap15_0"
n_w_ser:  .asciz "cake.ser.len16"
n_w_ser_m:.asciz "cake.ser.magic"
n_w_ser_b:.asciz "cake.ser.bites6"
n_w_ser_r:.asciz "cake.ser.reserved0"
n_w_ser_bad:.asciz "cake.ser.bites8_0"
n_w_de_n: .asciz "cake.deser.len15_0"
n_w_de_m: .asciz "cake.deser.bad_magic0"
n_w_de_8: .asciz "cake.deser.bites8_0"
n_w_de_7: .asciz "cake.deser.bites7_ok"
n_w_de_g7:.asciz "cake.deser.bites7_get7"
n_w_de_e7:.asciz "cake.deser.bites7_empty1"
n_w_de_6: .asciz "cake.deser.bites6_ok"
n_w_de_g6:.asciz "cake.deser.bites6_get6"
n_w_de_s1:.asciz "cake.deser.bites6_slices1"
n_w_de_eq:.asciz "cake.deser.bites6_equals1"

.section .text

.type t15w_chk, @function
t15w_chk:
    jmp     rt_check_eq

.type t15w_get, @function
t15w_get:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdx
    mov     r12d, esi
    call    cake_get_bites
    mov     edi, eax
    mov     esi, r12d
    mov     rdx, rbx
    call    rt_check_eq
    pop     r13
    pop     r12
    pop     rbx
    ret

.type t15w_slices, @function
t15w_slices:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdx
    mov     r12d, esi
    call    cake_slice_count
    mov     edi, eax
    mov     esi, r12d
    mov     rdx, rbx
    call    rt_check_eq
    pop     r13
    pop     r12
    pop     rbx
    ret

.global selftest15w_main
.type selftest15w_main, @function
selftest15w_main:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 16

    call    cake_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_w_cre]
    call    t15w_chk
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_w_g0]
    call    t15w_get
    mov     rdi, rbx
    mov     esi, 7
    lea     rdx, [rip + n_w_s7]
    call    t15w_slices
    mov     rdi, rbx
    call    cake_is_empty
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_w_e0]
    call    t15w_chk

    mov     rdi, rbx
    call    cake_eat
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_w_e1]
    call    t15w_chk
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_w_b1]
    call    t15w_get
    mov     rdi, rbx
    mov     esi, 6
    lea     rdx, [rip + n_w_sl6]
    call    t15w_slices
    mov     rdi, rbx
    call    cake_clear
    xor     r12d, r12d
.Lw_loop:
    mov     rdi, rbx
    call    cake_eat
    cmp     eax, 1
    jne     .Lw_loop_fail
    inc     r12d
    cmp     r12d, 7
    jl      .Lw_loop
    mov     edi, 1
    mov     esi, 1
    lea     rdx, [rip + n_w_loop]
    call    t15w_chk
    jmp     .Lw_loop_done
.Lw_loop_fail:
    xor     edi, edi
    mov     esi, 1
    lea     rdx, [rip + n_w_loop]
    call    t15w_chk
.Lw_loop_done:
    mov     rdi, rbx
    mov     esi, 7
    lea     rdx, [rip + n_w_b7]
    call    t15w_get
    mov     rdi, rbx
    call    cake_is_empty
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_w_e7]
    call    t15w_chk
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_w_s0]
    call    t15w_slices
    mov     rdi, rbx
    call    cake_eat
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_w_eat0]
    call    t15w_chk

    xor     edi, edi
    mov     esi, 3
    call    cake_set_bites
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_w_setn]
    call    t15w_chk
    mov     rdi, rbx
    mov     esi, -1
    call    cake_set_bites
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_w_setneg]
    call    t15w_chk
    mov     rdi, rbx
    mov     esi, 8
    call    cake_set_bites
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_w_set8]
    call    t15w_chk
    mov     rdi, rbx
    mov     esi, 3
    call    cake_set_bites
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_w_set3]
    call    t15w_chk
    mov     rdi, rbx
    mov     esi, 3
    lea     rdx, [rip + n_w_g3]
    call    t15w_get
    mov     rdi, rbx
    mov     esi, 4
    lea     rdx, [rip + n_w_sl4]
    call    t15w_slices
    mov     rdi, rbx
    mov     esi, 7
    call    cake_set_bites
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_w_set7]
    call    t15w_chk
    mov     rdi, rbx
    call    cake_is_empty
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_w_e7b]
    call    t15w_chk
    mov     rdi, rbx
    call    cake_clear
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_w_clr]
    call    t15w_get
    mov     rdi, rbx
    call    cake_is_empty
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_w_clre]
    call    t15w_chk
    xor     edi, edi
    call    cake_get_bites
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_w_gn]
    call    t15w_chk
    xor     edi, edi
    call    cake_slice_count
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_w_sn]
    call    t15w_chk
    xor     edi, edi
    call    cake_eat
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_w_eatn]
    call    t15w_chk
    xor     edi, edi
    call    cake_is_empty
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_w_en]
    call    t15w_chk

    mov     rdi, rbx
    mov     esi, 6
    call    cake_set_bites
    call    cake_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    cake_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_w_cp_n]
    call    t15w_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    cake_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_w_cp1]
    call    t15w_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    cake_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_w_eq1]
    call    t15w_chk
    mov     rdi, r12
    mov     esi, 6
    lea     rdx, [rip + n_w_dg6]
    call    t15w_get
    mov     rdi, r12
    xor     esi, esi
    call    cake_set_bites
    mov     rdi, r12
    mov     rsi, rbx
    call    cake_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_w_eq0]
    call    t15w_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    cake_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_w_cp2]
    call    t15w_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    cake_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_w_eq2]
    call    t15w_chk

    xor     edi, edi
    lea     rsi, [rip + s15w_buf]
    mov     edx, 16
    call    cake_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_w_ser_n]
    call    t15w_chk
    mov     rdi, rbx
    lea     rsi, [rip + s15w_buf]
    mov     edx, 15
    call    cake_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_w_ser_c]
    call    t15w_chk
    mov     rdi, rbx
    lea     rsi, [rip + s15w_buf]
    mov     edx, 16
    call    cake_serialize
    mov     edi, eax
    mov     esi, 16
    lea     rdx, [rip + n_w_ser]
    call    t15w_chk
    mov     edi, dword ptr [rip + s15w_buf]
    mov     esi, 0x314B4143
    lea     rdx, [rip + n_w_ser_m]
    call    t15w_chk
    mov     edi, dword ptr [rip + s15w_buf + 4]
    mov     esi, 6
    lea     rdx, [rip + n_w_ser_b]
    call    t15w_chk
    mov     edi, dword ptr [rip + s15w_buf + 8]
    xor     esi, esi
    lea     rdx, [rip + n_w_ser_r]
    call    t15w_chk
    call    cake_create
    mov     r13, rax
    mov     dword ptr [r13], 8
    mov     rdi, r13
    lea     rsi, [rip + s15w_buf2]
    mov     edx, 16
    call    cake_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_w_ser_bad]
    call    t15w_chk

    lea     rdi, [rip + s15w_buf]
    mov     esi, 15
    call    cake_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_w_de_n]
    call    t15w_chk
    lea     rdi, [rip + s15w_buf2]
    lea     rsi, [rip + s15w_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s15w_buf2], 0x314B4144
    lea     rdi, [rip + s15w_buf2]
    mov     esi, 16
    call    cake_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_w_de_m]
    call    t15w_chk
    lea     rdi, [rip + s15w_buf2]
    lea     rsi, [rip + s15w_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s15w_buf2 + 4], 8
    lea     rdi, [rip + s15w_buf2]
    mov     esi, 16
    call    cake_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_w_de_8]
    call    t15w_chk
    lea     rdi, [rip + s15w_buf2]
    lea     rsi, [rip + s15w_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s15w_buf2 + 4], 7
    lea     rdi, [rip + s15w_buf2]
    mov     esi, 16
    call    cake_deserialize
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_w_de_7]
    call    t15w_chk
    mov     rdi, r13
    mov     esi, 7
    lea     rdx, [rip + n_w_de_g7]
    call    t15w_get
    mov     rdi, r13
    call    cake_is_empty
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_w_de_e7]
    call    t15w_chk
    lea     rdi, [rip + s15w_buf]
    mov     esi, 16
    call    cake_deserialize
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_w_de_6]
    call    t15w_chk
    mov     rdi, r13
    mov     esi, 6
    lea     rdx, [rip + n_w_de_g6]
    call    t15w_get
    mov     rdi, r13
    mov     esi, 1
    lea     rdx, [rip + n_w_de_s1]
    call    t15w_slices
    mov     rdi, r13
    mov     rsi, rbx
    call    cake_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_w_de_eq]
    call    t15w_chk

    add     rsp, 16
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
