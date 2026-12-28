.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 phase 14 selftests: sign block entity
# ---------------------------------------------------------------------------

.section .bss
.align 16
s15n_buf:  .skip 256
s15n_buf2: .skip 256

.section .rodata
n_l0: .asciz "Hello"
n_l1: .asciz "World"
n_l2: .asciz "Line 3"
n_l3: .asciz "End"
n_ed: .asciz "Edit"
n_bl: .asciz "Blocked"
n_em: .asciz ""

n_n_cre:    .asciz "sign.create.nonnull"
n_n_len0:   .asciz "sign.create.line0_len0"
n_n_col0:   .asciz "sign.create.color0"
n_n_gl0:    .asciz "sign.create.glowing0"
n_n_wx0:    .asciz "sign.create.waxed0"
n_n_tot0:   .asciz "sign.create.total_len0"
n_n_emp:    .asciz "sign.create.line0_empty"

n_n_s0:     .asciz "sign.line0.set_ok"
n_n_s1:     .asciz "sign.line1.set_ok"
n_n_s2:     .asciz "sign.line2.set_ok"
n_n_s3:     .asciz "sign.line3.set_ok"
n_n_s0s:    .asciz "sign.line0.string"
n_n_s1s:    .asciz "sign.line1.string"
n_n_s2s:    .asciz "sign.line2.string"
n_n_s3s:    .asciz "sign.line3.string"
n_n_l0:     .asciz "sign.line0.len5"
n_n_l1:     .asciz "sign.line1.len5"
n_n_l2:     .asciz "sign.line2.len6"
n_n_l3:     .asciz "sign.line3.len3"
n_n_tot19:  .asciz "sign.total_len19"
n_n_bad4:   .asciz "sign.set_line.line4_reject"
n_n_badneg: .asciz "sign.set_line.line_neg_reject"
n_n_bad48:  .asciz "sign.set_line.len48_reject"
n_n_badptr: .asciz "sign.set_line.null_ptr_reject"
n_n_kept:   .asciz "sign.set_line.reject_keeps_len5"
n_n_clr:    .asciz "sign.set_line.clear_empty_ok"
n_n_clrlen: .asciz "sign.set_line.clear_len0"
n_n_clrstr: .asciz "sign.set_line.clear_string_empty"
n_n_tot14:  .asciz "sign.set_line.total_after_clear14"

n_n_col11:  .asciz "sign.color.set11_ok"
n_n_col11g: .asciz "sign.color.get11"
n_n_col16:  .asciz "sign.color.16_reject"
n_n_col16g: .asciz "sign.color.keeps11"
n_n_colneg: .asciz "sign.color.neg_reject"
n_n_gl1:    .asciz "sign.glowing.set1_ok"
n_n_gl1g:   .asciz "sign.glowing.get1"
n_n_gl2:    .asciz "sign.glowing.2_reject"
n_n_gl2g:   .asciz "sign.glowing.keeps1"
n_n_glneg:  .asciz "sign.glowing.neg_reject"

n_n_cp1:    .asciz "sign.copy.ok"
n_n_cp2s:   .asciz "sign.copy.dst_line0_hello"
n_n_cp2c:   .asciz "sign.copy.dst_color11"
n_n_cp2g:   .asciz "sign.copy.dst_glowing1"
n_n_cp2w:   .asciz "sign.copy.dst_not_waxed"
n_n_cp2ed:  .asciz "sign.copy.dst_edit_ok"
n_n_cp2eds: .asciz "sign.copy.dst_line0_edit"
n_n_cp2edl: .asciz "sign.copy.dst_line0_len4"
n_n_cpnull1:.asciz "sign.copy.null_dst_reject"
n_n_cpnull2:.asciz "sign.copy.null_src_reject"

n_n_wax1:   .asciz "sign.wax.ret1"
n_n_waxg:   .asciz "sign.wax.is_waxed1"
n_n_wax2:   .asciz "sign.wax.again_ret2"
n_n_waxedl: .asciz "sign.wax.set_line_reject"
n_n_waxedls: .asciz "sign.wax.keeps_line_hello"
n_n_waxedc: .asciz "sign.wax.set_color_reject"
n_n_waxedcg: .asciz "sign.wax.keeps_color11"
n_n_waxedg: .asciz "sign.wax.set_glowing_reject"
n_n_waxedgg: .asciz "sign.wax.keeps_glowing1"
n_n_waxedcl:.asciz "sign.wax.clear_reject"
n_n_waxedll:.asciz "sign.wax.keeps_total_len19"
n_n_waxnull:.asciz "sign.wax.null_ret0"
n_n_waxnullg:.asciz "sign.wax.null_is_waxed0"
n_n_cpw:    .asciz "sign.copy.waxed_flag_copied"
n_n_cpws:   .asciz "sign.copy.waxed_line0_hello"
n_n_cpwt:   .asciz "sign.copy.waxed_total19"
n_n_cpwed:  .asciz "sign.copy.waxed_edit_reject"

n_n_ser:    .asciz "sign.serialize.len224"
n_n_mag:    .asciz "sign.serialize.magic"
n_n_sercap: .asciz "sign.serialize.cap223_reject"
n_n_sercn:  .asciz "sign.serialize.null_sys_reject"
n_n_serno:  .asciz "sign.serialize.null_out_reject"
n_n_de:     .asciz "sign.deserialize.ok"
n_n_des0:   .asciz "sign.deserialize.line0_hello"
n_n_des1:   .asciz "sign.deserialize.line1_world"
n_n_des2:   .asciz "sign.deserialize.line2_line3"
n_n_des3:   .asciz "sign.deserialize.line3_end"
n_n_del0:   .asciz "sign.deserialize.line0_len5"
n_n_del1:   .asciz "sign.deserialize.line1_len5"
n_n_del2:   .asciz "sign.deserialize.line2_len6"
n_n_del3:   .asciz "sign.deserialize.line3_len3"
n_n_detot:  .asciz "sign.deserialize.total19"
n_n_decol:  .asciz "sign.deserialize.color11"
n_n_degl:   .asciz "sign.deserialize.glowing1"
n_n_dewx:   .asciz "sign.deserialize.waxed1"

n_n_delen:  .asciz "sign.deserialize.len223_reject"
n_n_demag:  .asciz "sign.deserialize.bad_magic_reject"
n_n_decolb: .asciz "sign.deserialize.bad_color16_reject"
n_n_deglb:  .asciz "sign.deserialize.bad_glowing2_reject"
n_n_dewxb:  .asciz "sign.deserialize.bad_waxed2_reject"
n_n_del0h:  .asciz "sign.deserialize.bad_line0len48_reject"
n_n_del3h:  .asciz "sign.deserialize.bad_line3len48_reject"
n_n_de0ok:  .asciz "sign.deserialize.empty_line0_ok"
n_n_de0s:   .asciz "sign.deserialize.empty_line0_string"
n_n_de0l:   .asciz "sign.deserialize.empty_line0_len0"
n_n_de0tot: .asciz "sign.deserialize.empty_line0_total14"

n_n_ngl:    .asciz "sign.null.get_line0"
n_n_nll:    .asciz "sign.null.line_len_neg1"
n_n_nl4:    .asciz "sign.line_len.line4_neg1"
n_n_nc:     .asciz "sign.null.get_color_neg1"
n_n_ng:     .asciz "sign.null.is_glowing0"
n_n_nw:     .asciz "sign.null.is_waxed0"
n_n_nt:     .asciz "sign.null.text_length_neg1"
n_n_ncl:    .asciz "sign.null.clear0"
n_n_nsc:    .asciz "sign.null.set_color0"
n_n_nsg:    .asciz "sign.null.set_glowing0"
n_n_nsl:    .asciz "sign.null.set_line0"

.section .text

.type t15n_str, @function
# rdi=ptr, rsi=expected cstr, rdx=name
t15n_str:
    push    rbx
    push    r12
    mov     rbx, rsi
    mov     r12, rdx
    mov     rsi, rbx
    call    rt_strcmp
    mov     edi, eax
    xor     esi, esi
    mov     rdx, r12
    call    rt_check_eq
    pop     r12
    pop     rbx
    ret

.type t15n_chk, @function
# rdi=expected? use standard (rdi=actual, esi=expected, rdx=name)
t15n_chk:
    jmp     rt_check_eq

# copy buf -> buf2 (224 bytes)
.type t15n_reset_buf2, @function
t15n_reset_buf2:
    lea     rdi, [rip + s15n_buf2]
    lea     rsi, [rip + s15n_buf]
    mov     edx, 224
    call    rt_memcpy
    ret

# validate buf2 len224 invalid -> NULL
.type t15n_de_bad, @function
# rdi=name
t15n_de_bad:
    push    rbx
    mov     rbx, rdi
    lea     rdi, [rip + s15n_buf2]
    mov     esi, 224
    call    sign_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    mov     rdx, rbx
    call    rt_check_eq
    pop     rbx
    ret

.global selftest15n_main
.type selftest15n_main, @function
selftest15n_main:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 16

    call    sign_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_n_cre]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    sign_line_len
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_len0]
    call    rt_check_eq
    mov     rdi, rbx
    call    sign_get_color
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_col0]
    call    rt_check_eq
    mov     rdi, rbx
    call    sign_is_glowing
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_gl0]
    call    rt_check_eq
    mov     rdi, rbx
    call    sign_is_waxed
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_wx0]
    call    rt_check_eq
    mov     rdi, rbx
    call    sign_text_length
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_tot0]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    sign_get_line
    mov     rdi, rax
    lea     rsi, [rip + n_em]
    lea     rdx, [rip + n_n_emp]
    call    t15n_str

    # set 4 lines
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_l0]
    mov     ecx, 5
    call    sign_set_line
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_n_s0]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_l1]
    mov     ecx, 5
    call    sign_set_line
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_n_s1]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    lea     rdx, [rip + n_l2]
    mov     ecx, 6
    call    sign_set_line
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_n_s2]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    lea     rdx, [rip + n_l3]
    mov     ecx, 3
    call    sign_set_line
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_n_s3]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    sign_get_line
    mov     rdi, rax
    lea     rsi, [rip + n_l0]
    lea     rdx, [rip + n_n_s0s]
    call    t15n_str
    mov     rdi, rbx
    mov     esi, 1
    call    sign_get_line
    mov     rdi, rax
    lea     rsi, [rip + n_l1]
    lea     rdx, [rip + n_n_s1s]
    call    t15n_str
    mov     rdi, rbx
    mov     esi, 2
    call    sign_get_line
    mov     rdi, rax
    lea     rsi, [rip + n_l2]
    lea     rdx, [rip + n_n_s2s]
    call    t15n_str
    mov     rdi, rbx
    mov     esi, 3
    call    sign_get_line
    mov     rdi, rax
    lea     rsi, [rip + n_l3]
    lea     rdx, [rip + n_n_s3s]
    call    t15n_str
    mov     rdi, rbx
    xor     esi, esi
    call    sign_line_len
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + n_n_l0]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    sign_line_len
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + n_n_l1]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    call    sign_line_len
    mov     edi, eax
    mov     esi, 6
    lea     rdx, [rip + n_n_l2]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 3
    call    sign_line_len
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_n_l3]
    call    rt_check_eq
    mov     rdi, rbx
    call    sign_text_length
    mov     edi, eax
    mov     esi, 19
    lea     rdx, [rip + n_n_tot19]
    call    rt_check_eq

    # set_line validation
    mov     rdi, rbx
    mov     esi, 4
    lea     rdx, [rip + n_l0]
    mov     ecx, 5
    call    sign_set_line
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_bad4]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, -1
    lea     rdx, [rip + n_l0]
    mov     ecx, 5
    call    sign_set_line
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_badneg]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_l0]
    mov     ecx, 48
    call    sign_set_line
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_bad48]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 2
    call    sign_set_line
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_badptr]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    sign_line_len
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + n_n_kept]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    call    sign_set_line
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_n_clr]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    sign_line_len
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_clrlen]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    sign_get_line
    mov     rdi, rax
    lea     rsi, [rip + n_em]
    lea     rdx, [rip + n_n_clrstr]
    call    t15n_str
    mov     rdi, rbx
    call    sign_text_length
    mov     edi, eax
    mov     esi, 14
    lea     rdx, [rip + n_n_tot14]
    call    rt_check_eq
    # restore line0
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_l0]
    mov     ecx, 5
    call    sign_set_line

    # color / glowing
    mov     rdi, rbx
    mov     esi, 11
    call    sign_set_color
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_n_col11]
    call    rt_check_eq
    mov     rdi, rbx
    call    sign_get_color
    mov     edi, eax
    mov     esi, 11
    lea     rdx, [rip + n_n_col11g]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 16
    call    sign_set_color
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_col16]
    call    rt_check_eq
    mov     rdi, rbx
    call    sign_get_color
    mov     edi, eax
    mov     esi, 11
    lea     rdx, [rip + n_n_col16g]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, -1
    call    sign_set_color
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_colneg]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    call    sign_set_glowing
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_n_gl1]
    call    rt_check_eq
    mov     rdi, rbx
    call    sign_is_glowing
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_n_gl1g]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 2
    call    sign_set_glowing
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_gl2]
    call    rt_check_eq
    mov     rdi, rbx
    call    sign_is_glowing
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_n_gl2g]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, -1
    call    sign_set_glowing
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_glneg]
    call    rt_check_eq

    # copy to second sign (unwaxed)
    call    sign_create
    mov     r12, rax
    mov     rdi, r12
    mov     rsi, rbx
    call    sign_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_n_cp1]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    call    sign_get_line
    mov     rdi, rax
    lea     rsi, [rip + n_l0]
    lea     rdx, [rip + n_n_cp2s]
    call    t15n_str
    mov     rdi, r12
    call    sign_get_color
    mov     edi, eax
    mov     esi, 11
    lea     rdx, [rip + n_n_cp2c]
    call    rt_check_eq
    mov     rdi, r12
    call    sign_is_glowing
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_n_cp2g]
    call    rt_check_eq
    mov     rdi, r12
    call    sign_is_waxed
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_cp2w]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    lea     rdx, [rip + n_ed]
    mov     ecx, 4
    call    sign_set_line
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_n_cp2ed]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    call    sign_get_line
    mov     rdi, rax
    lea     rsi, [rip + n_ed]
    lea     rdx, [rip + n_n_cp2eds]
    call    t15n_str
    mov     rdi, r12
    xor     esi, esi
    call    sign_line_len
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + n_n_cp2edl]
    call    rt_check_eq
    xor     edi, edi
    mov     rsi, rbx
    call    sign_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_cpnull1]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    call    sign_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_cpnull2]
    call    rt_check_eq

    # wax lock
    mov     rdi, rbx
    call    sign_wax
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_n_wax1]
    call    rt_check_eq
    mov     rdi, rbx
    call    sign_is_waxed
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_n_waxg]
    call    rt_check_eq
    mov     rdi, rbx
    call    sign_wax
    mov     edi, eax
    mov     esi, 2
    lea     rdx, [rip + n_n_wax2]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_bl]
    mov     ecx, 7
    call    sign_set_line
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_waxedl]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    sign_get_line
    mov     rdi, rax
    lea     rsi, [rip + n_l0]
    lea     rdx, [rip + n_n_waxedls]
    call    t15n_str
    mov     rdi, rbx
    mov     esi, 3
    call    sign_set_color
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_waxedc]
    call    rt_check_eq
    mov     rdi, rbx
    call    sign_get_color
    mov     edi, eax
    mov     esi, 11
    lea     rdx, [rip + n_n_waxedcg]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    call    sign_set_glowing
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_waxedg]
    call    rt_check_eq
    mov     rdi, rbx
    call    sign_is_glowing
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_n_waxedgg]
    call    rt_check_eq
    mov     rdi, rbx
    call    sign_clear
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_waxedcl]
    call    rt_check_eq
    mov     rdi, rbx
    call    sign_text_length
    mov     edi, eax
    mov     esi, 19
    lea     rdx, [rip + n_n_waxedll]
    call    rt_check_eq
    xor     edi, edi
    call    sign_wax
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_waxnull]
    call    rt_check_eq
    xor     edi, edi
    call    sign_is_waxed
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_waxnullg]
    call    rt_check_eq

    # copy waxed sign over unwaxed second sign
    mov     rdi, r12
    mov     rsi, rbx
    call    sign_copy
    mov     rdi, r12
    call    sign_is_waxed
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_n_cpw]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    call    sign_get_line
    mov     rdi, rax
    lea     rsi, [rip + n_l0]
    lea     rdx, [rip + n_n_cpws]
    call    t15n_str
    mov     rdi, r12
    call    sign_text_length
    mov     edi, eax
    mov     esi, 19
    lea     rdx, [rip + n_n_cpwt]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    lea     rdx, [rip + n_ed]
    mov     ecx, 4
    call    sign_set_line
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_cpwed]
    call    rt_check_eq

    # serialize / deserialize
    mov     rdi, rbx
    lea     rsi, [rip + s15n_buf]
    mov     edx, 224
    call    sign_serialize
    mov     edi, eax
    mov     esi, 224
    lea     rdx, [rip + n_n_ser]
    call    rt_check_eq
    mov     edi, dword ptr [rip + s15n_buf]
    mov     esi, 0x314E4753
    lea     rdx, [rip + n_n_mag]
    call    rt_check_eq
    mov     rdi, rbx
    lea     rsi, [rip + s15n_buf]
    mov     edx, 223
    call    sign_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_sercap]
    call    rt_check_eq
    xor     edi, edi
    lea     rsi, [rip + s15n_buf]
    mov     edx, 224
    call    sign_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_sercn]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 224
    call    sign_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_serno]
    call    rt_check_eq

    lea     rdi, [rip + s15n_buf]
    mov     esi, 224
    call    sign_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_n_de]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    call    sign_get_line
    mov     rdi, rax
    lea     rsi, [rip + n_l0]
    lea     rdx, [rip + n_n_des0]
    call    t15n_str
    mov     rdi, r12
    mov     esi, 1
    call    sign_get_line
    mov     rdi, rax
    lea     rsi, [rip + n_l1]
    lea     rdx, [rip + n_n_des1]
    call    t15n_str
    mov     rdi, r12
    mov     esi, 2
    call    sign_get_line
    mov     rdi, rax
    lea     rsi, [rip + n_l2]
    lea     rdx, [rip + n_n_des2]
    call    t15n_str
    mov     rdi, r12
    mov     esi, 3
    call    sign_get_line
    mov     rdi, rax
    lea     rsi, [rip + n_l3]
    lea     rdx, [rip + n_n_des3]
    call    t15n_str
    mov     rdi, r12
    xor     esi, esi
    call    sign_line_len
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + n_n_del0]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 1
    call    sign_line_len
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + n_n_del1]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 2
    call    sign_line_len
    mov     edi, eax
    mov     esi, 6
    lea     rdx, [rip + n_n_del2]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 3
    call    sign_line_len
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + n_n_del3]
    call    rt_check_eq
    mov     rdi, r12
    call    sign_text_length
    mov     edi, eax
    mov     esi, 19
    lea     rdx, [rip + n_n_detot]
    call    rt_check_eq
    mov     rdi, r12
    call    sign_get_color
    mov     edi, eax
    mov     esi, 11
    lea     rdx, [rip + n_n_decol]
    call    rt_check_eq
    mov     rdi, r12
    call    sign_is_glowing
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_n_degl]
    call    rt_check_eq
    mov     rdi, r12
    call    sign_is_waxed
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_n_dewx]
    call    rt_check_eq

    # deserialize invalid variants
    lea     rdi, [rip + s15n_buf]
    mov     esi, 223
    call    sign_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_n_delen]
    call    rt_check_eq
    call    t15n_reset_buf2
    mov     dword ptr [rip + s15n_buf2], 0x314E4754
    lea     rdi, [rip + n_n_demag]
    call    t15n_de_bad
    call    t15n_reset_buf2
    mov     dword ptr [rip + s15n_buf2 + 4], 16
    lea     rdi, [rip + n_n_decolb]
    call    t15n_de_bad
    call    t15n_reset_buf2
    mov     dword ptr [rip + s15n_buf2 + 8], 2
    lea     rdi, [rip + n_n_deglb]
    call    t15n_de_bad
    call    t15n_reset_buf2
    mov     dword ptr [rip + s15n_buf2 + 12], 2
    lea     rdi, [rip + n_n_dewxb]
    call    t15n_de_bad
    call    t15n_reset_buf2
    mov     dword ptr [rip + s15n_buf2 + 16], 48
    lea     rdi, [rip + n_n_del0h]
    call    t15n_de_bad
    call    t15n_reset_buf2
    mov     dword ptr [rip + s15n_buf2 + 28], 48
    lea     rdi, [rip + n_n_del3h]
    call    t15n_de_bad

    # line0 len 0 with dirty buffer must yield empty string
    call    t15n_reset_buf2
    mov     dword ptr [rip + s15n_buf2 + 16], 0
    mov     byte ptr [rip + s15n_buf2 + 32], 'X'
    lea     rdi, [rip + s15n_buf2]
    mov     esi, 224
    call    sign_deserialize
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_n_de0ok]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    call    sign_get_line
    mov     rdi, rax
    lea     rsi, [rip + n_em]
    lea     rdx, [rip + n_n_de0s]
    call    t15n_str
    mov     rdi, r12
    xor     esi, esi
    call    sign_line_len
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_de0l]
    call    rt_check_eq
    mov     rdi, r12
    call    sign_text_length
    mov     edi, eax
    mov     esi, 14
    lea     rdx, [rip + n_n_de0tot]
    call    rt_check_eq

    # null handling
    xor     edi, edi
    xor     esi, esi
    call    sign_get_line
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_n_ngl]
    call    rt_check_eq
    xor     edi, edi
    xor     esi, esi
    call    sign_line_len
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_n_nll]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 4
    call    sign_line_len
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_n_nl4]
    call    rt_check_eq
    xor     edi, edi
    call    sign_get_color
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_n_nc]
    call    rt_check_eq
    xor     edi, edi
    call    sign_is_glowing
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_ng]
    call    rt_check_eq
    xor     edi, edi
    call    sign_is_waxed
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_nw]
    call    rt_check_eq
    xor     edi, edi
    call    sign_text_length
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_n_nt]
    call    rt_check_eq
    xor     edi, edi
    call    sign_clear
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_ncl]
    call    rt_check_eq
    xor     edi, edi
    xor     esi, esi
    call    sign_set_color
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_nsc]
    call    rt_check_eq
    xor     edi, edi
    xor     esi, esi
    call    sign_set_glowing
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_nsg]
    call    rt_check_eq
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    call    sign_set_line
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_n_nsl]
    call    rt_check_eq

    add     rsp, 16
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
