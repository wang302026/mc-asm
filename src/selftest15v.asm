.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 phase 22 selftests: flower_pot
# ---------------------------------------------------------------------------

.section .bss
.align 16
s15v_buf:  .skip 64
s15v_buf2: .skip 64

.section .rodata
n_v_cre:   .asciz "flower_pot.create.nonnull"
n_v_g0:    .asciz "flower_pot.create.get0"
n_v_e0:    .asciz "flower_pot.create.empty1"
n_v_v0:    .asciz "flower_pot.valid.0_0"
n_v_v1:    .asciz "flower_pot.valid.1_1"
n_v_v28:   .asciz "flower_pot.valid.28_1"
n_v_v29:   .asciz "flower_pot.valid.29_0"
n_v_vneg:  .asciz "flower_pot.valid.neg_0"
n_v_sn:    .asciz "flower_pot.set.null0"
n_v_s29:   .asciz "flower_pot.set.29_0"
n_v_sneg:  .asciz "flower_pot.set.neg_0"
n_v_s0:    .asciz "flower_pot.set.0_ret1"
n_v_g0b:   .asciz "flower_pot.set.0_get0"
n_v_s7:    .asciz "flower_pot.set.7_ret1"
n_v_g7:    .asciz "flower_pot.set.7_get7"
n_v_e7:    .asciz "flower_pot.set.7_empty0"
n_v_rm7:   .asciz "flower_pot.remove.ret7"
n_v_g0c:   .asciz "flower_pot.remove.get0"
n_v_rm0:   .asciz "flower_pot.remove.second_0"
n_v_gn:    .asciz "flower_pot.get.null_m1"
n_v_en:    .asciz "flower_pot.empty.null1"
n_v_rmn:   .asciz "flower_pot.remove.null_m1"
n_v_s9:    .asciz "flower_pot.src.set9_ret1"
n_v_cp_n:  .asciz "flower_pot.copy.null0"
n_v_cp1:   .asciz "flower_pot.copy.ret1"
n_v_eq1:   .asciz "flower_pot.copy.equals1"
n_v_dg9:   .asciz "flower_pot.copy.get9"
n_v_eq0:   .asciz "flower_pot.copy.mutated_equals0"
n_v_clr:   .asciz "flower_pot.clear.dst_empty1"
n_v_cp2:   .asciz "flower_pot.copy.back_ret1"
n_v_eq2:   .asciz "flower_pot.copy.back_equals1"
n_v_ser_n: .asciz "flower_pot.ser.null0"
n_v_ser_c: .asciz "flower_pot.ser.cap23_0"
n_v_ser:   .asciz "flower_pot.ser.len24"
n_v_ser_m: .asciz "flower_pot.ser.magic"
n_v_ser_p: .asciz "flower_pot.ser.plant9"
n_v_ser_r1:.asciz "flower_pot.ser.reserved8_0"
n_v_ser_r2:.asciz "flower_pot.ser.reserved16_0"
n_v_ser_bad:.asciz "flower_pot.ser.kind_bad_0"
n_v_de_n:  .asciz "flower_pot.deser.len23_0"
n_v_de_m:  .asciz "flower_pot.deser.bad_magic0"
n_v_de_29: .asciz "flower_pot.deser.plant29_0"
n_v_de_ok: .asciz "flower_pot.deser.empty_ok"
n_v_de_g0: .asciz "flower_pot.deser.empty_get0"
n_v_de_e0: .asciz "flower_pot.deser.empty_isempty1"
n_v_de_28: .asciz "flower_pot.deser.plant28_ok"
n_v_de_g28:.asciz "flower_pot.deser.plant28_get28"
n_v_de_eq: .asciz "flower_pot.deser.plant28_equals1"

.section .text

.type t15v_chk, @function
t15v_chk:
    jmp     rt_check_eq

.type t15v_get, @function
t15v_get:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdx
    mov     r12d, esi
    call    flower_pot_get
    mov     edi, eax
    mov     esi, r12d
    mov     rdx, rbx
    call    rt_check_eq
    pop     r13
    pop     r12
    pop     rbx
    ret

.global selftest15v_main
.type selftest15v_main, @function
selftest15v_main:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 16

    call    flower_pot_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_v_cre]
    call    t15v_chk
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_v_g0]
    call    t15v_get
    mov     rdi, rbx
    call    flower_pot_is_empty
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_v_e0]
    call    t15v_chk

    xor     edi, edi
    call    flower_pot_valid
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_v_v0]
    call    t15v_chk
    mov     edi, 1
    call    flower_pot_valid
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_v_v1]
    call    t15v_chk
    mov     edi, 28
    call    flower_pot_valid
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_v_v28]
    call    t15v_chk
    mov     edi, 29
    call    flower_pot_valid
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_v_v29]
    call    t15v_chk
    mov     edi, -1
    call    flower_pot_valid
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_v_vneg]
    call    t15v_chk

    xor     edi, edi
    mov     esi, 7
    call    flower_pot_set
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_v_sn]
    call    t15v_chk
    mov     rdi, rbx
    mov     esi, 29
    call    flower_pot_set
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_v_s29]
    call    t15v_chk
    mov     rdi, rbx
    mov     esi, -1
    call    flower_pot_set
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_v_sneg]
    call    t15v_chk
    mov     rdi, rbx
    xor     esi, esi
    call    flower_pot_set
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_v_s0]
    call    t15v_chk
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_v_g0b]
    call    t15v_get
    mov     rdi, rbx
    mov     esi, 7
    call    flower_pot_set
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_v_s7]
    call    t15v_chk
    mov     rdi, rbx
    mov     esi, 7
    lea     rdx, [rip + n_v_g7]
    call    t15v_get
    mov     rdi, rbx
    call    flower_pot_is_empty
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_v_e7]
    call    t15v_chk
    mov     rdi, rbx
    call    flower_pot_remove
    mov     edi, eax
    mov     esi, 7
    lea     rdx, [rip + n_v_rm7]
    call    t15v_chk
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_v_g0c]
    call    t15v_get
    mov     rdi, rbx
    call    flower_pot_remove
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_v_rm0]
    call    t15v_chk
    xor     edi, edi
    call    flower_pot_get
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_v_gn]
    call    t15v_chk
    xor     edi, edi
    call    flower_pot_is_empty
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_v_en]
    call    t15v_chk
    xor     edi, edi
    call    flower_pot_remove
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_v_rmn]
    call    t15v_chk

    mov     rdi, rbx
    mov     esi, 9
    call    flower_pot_set
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_v_s9]
    call    t15v_chk
    call    flower_pot_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    flower_pot_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_v_cp_n]
    call    t15v_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    flower_pot_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_v_cp1]
    call    t15v_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    flower_pot_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_v_eq1]
    call    t15v_chk
    mov     rdi, r12
    mov     esi, 9
    lea     rdx, [rip + n_v_dg9]
    call    t15v_get
    mov     rdi, r12
    xor     esi, esi
    call    flower_pot_set
    mov     rdi, r12
    mov     rsi, rbx
    call    flower_pot_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_v_eq0]
    call    t15v_chk
    mov     rdi, r12
    call    flower_pot_clear
    mov     rdi, r12
    call    flower_pot_is_empty
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_v_clr]
    call    t15v_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    flower_pot_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_v_cp2]
    call    t15v_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    flower_pot_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_v_eq2]
    call    t15v_chk

    # serialize valid: plant 9
    xor     edi, edi
    lea     rsi, [rip + s15v_buf]
    mov     edx, 24
    call    flower_pot_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_v_ser_n]
    call    t15v_chk
    mov     rdi, rbx
    lea     rsi, [rip + s15v_buf]
    mov     edx, 23
    call    flower_pot_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_v_ser_c]
    call    t15v_chk
    mov     rdi, rbx
    lea     rsi, [rip + s15v_buf]
    mov     edx, 24
    call    flower_pot_serialize
    mov     edi, eax
    mov     esi, 24
    lea     rdx, [rip + n_v_ser]
    call    t15v_chk
    mov     edi, dword ptr [rip + s15v_buf]
    mov     esi, 0x31545046
    lea     rdx, [rip + n_v_ser_m]
    call    t15v_chk
    mov     edi, dword ptr [rip + s15v_buf + 4]
    mov     esi, 9
    lea     rdx, [rip + n_v_ser_p]
    call    t15v_chk
    mov     edi, dword ptr [rip + s15v_buf + 8]
    xor     esi, esi
    lea     rdx, [rip + n_v_ser_r1]
    call    t15v_chk
    mov     edi, dword ptr [rip + s15v_buf + 16]
    xor     esi, esi
    lea     rdx, [rip + n_v_ser_r2]
    call    t15v_chk
    call    flower_pot_create
    mov     r13, rax
    mov     dword ptr [r13], 29
    mov     rdi, r13
    lea     rsi, [rip + s15v_buf2]
    mov     edx, 24
    call    flower_pot_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_v_ser_bad]
    call    t15v_chk

    # deserialize
    lea     rdi, [rip + s15v_buf]
    mov     esi, 23
    call    flower_pot_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_v_de_n]
    call    t15v_chk
    lea     rdi, [rip + s15v_buf2]
    lea     rsi, [rip + s15v_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s15v_buf2], 0x31545047
    lea     rdi, [rip + s15v_buf2]
    mov     esi, 24
    call    flower_pot_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_v_de_m]
    call    t15v_chk
    lea     rdi, [rip + s15v_buf2]
    lea     rsi, [rip + s15v_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s15v_buf2 + 4], 29
    lea     rdi, [rip + s15v_buf2]
    mov     esi, 24
    call    flower_pot_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_v_de_29]
    call    t15v_chk
    lea     rdi, [rip + s15v_buf2]
    lea     rsi, [rip + s15v_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s15v_buf2 + 4], 0
    lea     rdi, [rip + s15v_buf2]
    mov     esi, 24
    call    flower_pot_deserialize
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_v_de_ok]
    call    t15v_chk
    mov     rdi, r13
    xor     esi, esi
    lea     rdx, [rip + n_v_de_g0]
    call    t15v_get
    mov     rdi, r13
    call    flower_pot_is_empty
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_v_de_e0]
    call    t15v_chk

    lea     rdi, [rip + s15v_buf2]
    lea     rsi, [rip + s15v_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s15v_buf2 + 4], 28
    lea     rdi, [rip + s15v_buf2]
    mov     esi, 24
    call    flower_pot_deserialize
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_v_de_28]
    call    t15v_chk
    mov     rdi, r13
    mov     esi, 28
    lea     rdx, [rip + n_v_de_g28]
    call    t15v_get
    mov     rdi, rbx
    mov     esi, 28
    call    flower_pot_set
    mov     rdi, r13
    mov     rsi, rbx
    call    flower_pot_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_v_de_eq]
    call    t15v_chk

    add     rsp, 16
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
