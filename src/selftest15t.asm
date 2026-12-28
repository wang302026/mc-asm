.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 phase 20 selftests: composter
# ---------------------------------------------------------------------------

.section .bss
.align 16
s15t_buf:  .skip 64
s15t_buf2: .skip 64

.section .rodata
n_t_cre:    .asciz "composter.create.nonnull"
n_t_lv0:    .asciz "composter.create.level0"
n_t_rdy0:   .asciz "composter.create.ready0"
n_t_ext0:   .asciz "composter.create.extract_not_ready0"
n_t_an:     .asciz "composter.add.null_m1"
n_t_an0:    .asciz "composter.add.chance0_m1"
n_t_ac101:  .asciz "composter.add.chance101_m1"
n_t_arn:    .asciz "composter.add.rollneg_m1"
n_t_ar100:  .asciz "composter.add.roll100_m1"
n_t_inc1:   .asciz "composter.add.chance50_roll49_inc1"
n_t_lv1:    .asciz "composter.add.level1"
n_t_no50:   .asciz "composter.add.chance50_roll50_no0"
n_t_lv1b:   .asciz "composter.add.level1_again"
n_t_no99:   .asciz "composter.add.chance50_roll99_no0"
n_t_inc2:   .asciz "composter.add.chance1_roll0_inc1"
n_t_lv2:    .asciz "composter.add.level2"
n_t_inc3:   .asciz "composter.add.chance100_roll99_inc1"
n_t_lv3:    .asciz "composter.add.level3"
n_t_ext3:   .asciz "composter.extract.level3_not_ready0"
n_t_lv3b:   .asciz "composter.extract.level3_kept"
n_t_f4:     .asciz "composter.add.level4_ret1"
n_t_f5:     .asciz "composter.add.level5_ret1"
n_t_f6:     .asciz "composter.add.level6_ret1"
n_t_f7:     .asciz "composter.add.level7_ret1"
n_t_f8:     .asciz "composter.add.level8_ret1"
n_t_lv8:    .asciz "composter.add.level8"
n_t_full:   .asciz "composter.add.full_no0"
n_t_lv8b:   .asciz "composter.add.level8_still"
n_t_rdy1:   .asciz "composter.ready.at_level8_1"
n_t_ext1:   .asciz "composter.extract.level8_harvest1"
n_t_lv0b:   .asciz "composter.extract.reset_level0"
n_t_ext0b:  .asciz "composter.extract.empty_not_ready0"
n_t_rdy0b:  .asciz "composter.ready.empty0"
n_t_badlv:  .asciz "composter.corrupt.level9_raw"
n_t_badrdy: .asciz "composter.corrupt.ready_m1"
n_t_badadd: .asciz "composter.corrupt.add_m1"
n_t_badext: .asciz "composter.corrupt.extract_m1"
n_t_fill3a: .asciz "composter.fill3.add1"
n_t_fill3b: .asciz "composter.fill3.add2"
n_t_fill3c: .asciz "composter.fill3.add3"
n_t_lv3c:   .asciz "composter.fill3.level3"
n_t_cpn:    .asciz "composter.copy.null0"
n_t_cp1:    .asciz "composter.copy.ret1"
n_t_eq1:    .asciz "composter.copy.equals1"
n_t_mut:    .asciz "composter.copy.mutate_level4_ret1"
n_t_eq0:    .asciz "composter.copy.equals0"
n_t_cp2:    .asciz "composter.copy.recopy_ret1"
n_t_eq2:    .asciz "composter.copy.equals1_again"
n_t_clr:    .asciz "composter.clear.level0"
n_t_eqclr:  .asciz "composter.clear.not_equal0"
n_t_cp3:    .asciz "composter.copy.back_ret1"
n_t_ser_n:  .asciz "composter.ser.null_set0"
n_t_ser_o:  .asciz "composter.ser.null_out0"
n_t_ser_c:  .asciz "composter.ser.cap15_0"
n_t_ser:    .asciz "composter.ser.len16"
n_t_ser_m:  .asciz "composter.ser.magic"
n_t_ser_l:  .asciz "composter.ser.level3"
n_t_ser_r:  .asciz "composter.ser.reserved0"
n_t_ser_bad:.asciz "composter.ser.invalid_level9_0"
n_t_deok:   .asciz "composter.deser.ok"
n_t_deeq:   .asciz "composter.deser.equals1"
n_t_del3:   .asciz "composter.deser.level3"
n_t_delen:  .asciz "composter.deser.len15_0"
n_t_demag:  .asciz "composter.deser.bad_magic0"
n_t_del9:   .asciz "composter.deser.level9_0"
n_t_de8ok:  .asciz "composter.deser.level8_ok"
n_t_de8lv:  .asciz "composter.deser.level8_value8"
n_t_de8rdy: .asciz "composter.deser.level8_ready1"

.section .text

.type t15t_chk, @function
t15t_chk:
    jmp     rt_check_eq

# rdi=comp, esi=expected, rdx=name -> compare composter_level
.type t15t_lv, @function
t15t_lv:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdx
    mov     r12d, esi
    call    composter_level
    mov     edi, eax
    mov     esi, r12d
    mov     rdx, rbx
    call    rt_check_eq
    pop     r13
    pop     r12
    pop     rbx
    ret

# rdi=comp, esi=expected, rdx=name -> compare composter_is_ready
.type t15t_rdy, @function
t15t_rdy:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdx
    mov     r12d, esi
    call    composter_is_ready
    mov     edi, eax
    mov     esi, r12d
    mov     rdx, rbx
    call    rt_check_eq
    pop     r13
    pop     r12
    pop     rbx
    ret

# rdi=comp, esi=chance, edx=roll, ecx=expected, r8=name
.type t15t_add, @function
t15t_add:
    push    rbx
    push    r12
    push    r13
    mov     rbx, r8
    mov     r12d, ecx
    call    composter_add
    mov     edi, eax
    mov     esi, r12d
    mov     rdx, rbx
    call    rt_check_eq
    pop     r13
    pop     r12
    pop     rbx
    ret

# rdi=comp, esi=expected, rdx=name -> compare composter_extract
.type t15t_ext, @function
t15t_ext:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdx
    mov     r12d, esi
    call    composter_extract
    mov     edi, eax
    mov     esi, r12d
    mov     rdx, rbx
    call    rt_check_eq
    pop     r13
    pop     r12
    pop     rbx
    ret

.global selftest15t_main
.type selftest15t_main, @function
selftest15t_main:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 16

    call    composter_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_t_cre]
    call    t15t_chk
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_t_lv0]
    call    t15t_lv
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_t_rdy0]
    call    t15t_rdy
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_t_ext0]
    call    t15t_ext

    # invalid add args
    xor     edi, edi
    mov     esi, 50
    mov     edx, 0
    call    composter_add
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_t_an]
    call    t15t_chk
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    call    composter_add
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_t_an0]
    call    t15t_chk
    mov     rdi, rbx
    mov     esi, 101
    xor     edx, edx
    call    composter_add
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_t_ac101]
    call    t15t_chk
    mov     rdi, rbx
    mov     esi, 50
    mov     edx, -1
    call    composter_add
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_t_arn]
    call    t15t_chk
    mov     rdi, rbx
    mov     esi, 50
    mov     edx, 100
    call    composter_add
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_t_ar100]
    call    t15t_chk

    # probabilistic boundary logic
    mov     rdi, rbx
    mov     esi, 50
    mov     edx, 49
    mov     ecx, 1
    lea     r8, [rip + n_t_inc1]
    call    t15t_add
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_t_lv1]
    call    t15t_lv
    mov     rdi, rbx
    mov     esi, 50
    mov     edx, 50
    mov     ecx, 0
    lea     r8, [rip + n_t_no50]
    call    t15t_add
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_t_lv1b]
    call    t15t_lv
    mov     rdi, rbx
    mov     esi, 50
    mov     edx, 99
    mov     ecx, 0
    lea     r8, [rip + n_t_no99]
    call    t15t_add
    mov     rdi, rbx
    mov     esi, 1
    xor     edx, edx
    mov     ecx, 1
    lea     r8, [rip + n_t_inc2]
    call    t15t_add
    mov     rdi, rbx
    mov     esi, 2
    lea     rdx, [rip + n_t_lv2]
    call    t15t_lv
    mov     rdi, rbx
    mov     esi, 100
    mov     edx, 99
    mov     ecx, 1
    lea     r8, [rip + n_t_inc3]
    call    t15t_add
    mov     rdi, rbx
    mov     esi, 3
    lea     rdx, [rip + n_t_lv3]
    call    t15t_lv
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_t_ext3]
    call    t15t_ext
    mov     rdi, rbx
    mov     esi, 3
    lea     rdx, [rip + n_t_lv3b]
    call    t15t_lv

    # fill to 8
    mov     rdi, rbx
    mov     esi, 100
    xor     edx, edx
    mov     ecx, 1
    lea     r8, [rip + n_t_f4]
    call    t15t_add
    mov     rdi, rbx
    mov     esi, 100
    xor     edx, edx
    mov     ecx, 1
    lea     r8, [rip + n_t_f5]
    call    t15t_add
    mov     rdi, rbx
    mov     esi, 100
    xor     edx, edx
    mov     ecx, 1
    lea     r8, [rip + n_t_f6]
    call    t15t_add
    mov     rdi, rbx
    mov     esi, 100
    xor     edx, edx
    mov     ecx, 1
    lea     r8, [rip + n_t_f7]
    call    t15t_add
    mov     rdi, rbx
    mov     esi, 100
    xor     edx, edx
    mov     ecx, 1
    lea     r8, [rip + n_t_f8]
    call    t15t_add
    mov     rdi, rbx
    mov     esi, 8
    lea     rdx, [rip + n_t_lv8]
    call    t15t_lv
    mov     rdi, rbx
    mov     esi, 100
    xor     edx, edx
    mov     ecx, 0
    lea     r8, [rip + n_t_full]
    call    t15t_add
    mov     rdi, rbx
    mov     esi, 8
    lea     rdx, [rip + n_t_lv8b]
    call    t15t_lv
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_t_rdy1]
    call    t15t_rdy
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_t_ext1]
    call    t15t_ext
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_t_lv0b]
    call    t15t_lv
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_t_ext0b]
    call    t15t_ext
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_t_rdy0b]
    call    t15t_rdy

    # corrupt level 9
    mov     dword ptr [rbx], 9
    mov     rdi, rbx
    call    composter_level
    mov     edi, eax
    mov     esi, 9
    lea     rdx, [rip + n_t_badlv]
    call    t15t_chk
    mov     rdi, rbx
    mov     esi, -1
    lea     rdx, [rip + n_t_badrdy]
    call    t15t_rdy
    mov     rdi, rbx
    mov     esi, 100
    xor     edx, edx
    mov     ecx, -1
    lea     r8, [rip + n_t_badadd]
    call    t15t_add
    mov     rdi, rbx
    mov     esi, -1
    lea     rdx, [rip + n_t_badext]
    call    t15t_ext
    mov     dword ptr [rbx], 0

    # fill to 3 for copy/serialize
    mov     rdi, rbx
    mov     esi, 100
    xor     edx, edx
    mov     ecx, 1
    lea     r8, [rip + n_t_fill3a]
    call    t15t_add
    mov     rdi, rbx
    mov     esi, 100
    xor     edx, edx
    mov     ecx, 1
    lea     r8, [rip + n_t_fill3b]
    call    t15t_add
    mov     rdi, rbx
    mov     esi, 100
    xor     edx, edx
    mov     ecx, 1
    lea     r8, [rip + n_t_fill3c]
    call    t15t_add
    mov     rdi, rbx
    mov     esi, 3
    lea     rdx, [rip + n_t_lv3c]
    call    t15t_lv

    call    composter_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    composter_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_t_cpn]
    call    t15t_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    composter_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_t_cp1]
    call    t15t_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    composter_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_t_eq1]
    call    t15t_chk
    mov     rdi, r12
    mov     esi, 100
    xor     edx, edx
    mov     ecx, 1
    lea     r8, [rip + n_t_mut]
    call    t15t_add
    mov     rdi, r12
    mov     rsi, rbx
    call    composter_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_t_eq0]
    call    t15t_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    composter_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_t_cp2]
    call    t15t_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    composter_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_t_eq2]
    call    t15t_chk
    mov     rdi, r12
    call    composter_clear
    mov     rdi, r12
    xor     esi, esi
    lea     rdx, [rip + n_t_clr]
    call    t15t_lv
    mov     rdi, r12
    mov     rsi, rbx
    call    composter_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_t_eqclr]
    call    t15t_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    composter_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_t_cp3]
    call    t15t_chk

    # serialize
    xor     edi, edi
    lea     rsi, [rip + s15t_buf]
    mov     edx, 16
    call    composter_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_t_ser_n]
    call    t15t_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 16
    call    composter_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_t_ser_o]
    call    t15t_chk
    mov     rdi, rbx
    lea     rsi, [rip + s15t_buf]
    mov     edx, 15
    call    composter_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_t_ser_c]
    call    t15t_chk
    mov     rdi, rbx
    lea     rsi, [rip + s15t_buf]
    mov     edx, 16
    call    composter_serialize
    mov     edi, eax
    mov     esi, 16
    lea     rdx, [rip + n_t_ser]
    call    t15t_chk
    mov     edi, dword ptr [rip + s15t_buf]
    mov     esi, 0x31504D43
    lea     rdx, [rip + n_t_ser_m]
    call    t15t_chk
    mov     edi, dword ptr [rip + s15t_buf + 4]
    mov     esi, 3
    lea     rdx, [rip + n_t_ser_l]
    call    t15t_chk
    mov     edi, dword ptr [rip + s15t_buf + 8]
    xor     esi, esi
    lea     rdx, [rip + n_t_ser_r]
    call    t15t_chk
    mov     edi, dword ptr [rip + s15t_buf + 12]
    xor     esi, esi
    call    rt_check_eq
    call    composter_create
    mov     r13, rax
    mov     dword ptr [r13], 9
    mov     rdi, r13
    lea     rsi, [rip + s15t_buf2]
    mov     edx, 16
    call    composter_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_t_ser_bad]
    call    t15t_chk

    # deserialize valid
    lea     rdi, [rip + s15t_buf]
    mov     esi, 16
    call    composter_deserialize
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_t_deok]
    call    t15t_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    composter_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_t_deeq]
    call    t15t_chk
    mov     rdi, r13
    mov     esi, 3
    lea     rdx, [rip + n_t_del3]
    call    t15t_lv

    # invalid deserialize
    lea     rdi, [rip + s15t_buf]
    mov     esi, 15
    call    composter_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_t_delen]
    call    t15t_chk
    lea     rdi, [rip + s15t_buf2]
    lea     rsi, [rip + s15t_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s15t_buf2], 0x31504D44
    lea     rdi, [rip + s15t_buf2]
    mov     esi, 16
    call    composter_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_t_demag]
    call    t15t_chk
    lea     rdi, [rip + s15t_buf2]
    lea     rsi, [rip + s15t_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s15t_buf2 + 4], 9
    lea     rdi, [rip + s15t_buf2]
    mov     esi, 16
    call    composter_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_t_del9]
    call    t15t_chk
    lea     rdi, [rip + s15t_buf2]
    lea     rsi, [rip + s15t_buf]
    mov     edx, 16
    call    rt_memcpy
    mov     dword ptr [rip + s15t_buf2 + 4], 8
    lea     rdi, [rip + s15t_buf2]
    mov     esi, 16
    call    composter_deserialize
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_t_de8ok]
    call    t15t_chk
    mov     rdi, r13
    mov     esi, 8
    lea     rdx, [rip + n_t_de8lv]
    call    t15t_lv
    mov     rdi, r13
    mov     esi, 1
    lea     rdx, [rip + n_t_de8rdy]
    call    t15t_rdy

    add     rsp, 16
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
