.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 phase 19 selftests: note block
# ---------------------------------------------------------------------------

.section .bss
.align 16
s15s_buf:  .skip 64
s15s_buf2: .skip 64

.section .rodata
.align 16
s_abs16: .quad 0x7FFFFFFFFFFFFFFF, 0x7FFFFFFFFFFFFFFF
.align 8
s_tol12: .double 1.0e-12
s_p1:   .double 1.0
s_p2:   .double 2.0
s_p05:  .double 0.5
s_p7:   .double 0.7491535384383408
s_p0:   .double 0.0

n_s_cre:    .asciz "noteblock.create.nonnull"
n_s_i0:     .asciz "noteblock.create.instrument0"
n_s_n0:     .asciz "noteblock.create.note0"
n_s_p0:     .asciz "noteblock.create.powered0"
n_s_pit12:  .asciz "noteblock.pitch.note12_1"
n_s_pit24:  .asciz "noteblock.pitch.note24_2"
n_s_pit0:   .asciz "noteblock.pitch.note0_0_5"
n_s_pit7:   .asciz "noteblock.pitch.note7"
n_s_pitneg: .asciz "noteblock.pitch.note_neg_0"
n_s_pit25:  .asciz "noteblock.pitch.note25_0"
n_s_in:     .asciz "noteblock.set_instrument.null0"
n_s_ineg:   .asciz "noteblock.set_instrument.neg0"
n_s_i16:    .asciz "noteblock.set_instrument.16_0"
n_s_i15:    .asciz "noteblock.set_instrument.15_1"
n_s_gi15:   .asciz "noteblock.get_instrument.15"
n_s_nn:     .asciz "noteblock.set_note.null0"
n_s_nneg:   .asciz "noteblock.set_note.neg0"
n_s_n25:    .asciz "noteblock.set_note.25_0"
n_s_n24:    .asciz "noteblock.set_note.24_1"
n_s_gn24:   .asciz "noteblock.get_note.24"
n_s_incw:   .asciz "noteblock.increment_note.wrap_returns0"
n_s_gn0:    .asciz "noteblock.increment_note.note0"
n_s_inc1:   .asciz "noteblock.increment_note.returns1"
n_s_gn1:    .asciz "noteblock.increment_note.note1"
n_s_incn:   .asciz "noteblock.increment_note.null_m1"
n_s_pwn:    .asciz "noteblock.set_powered.null0"
n_s_pwneg:  .asciz "noteblock.set_powered.neg0"
n_s_pw2:    .asciz "noteblock.set_powered.2_0"
n_s_pw1:    .asciz "noteblock.set_powered.1_1"
n_s_gpw1:   .asciz "noteblock.get_powered.1"
n_s_pr0:    .asciz "noteblock.press.already_powered_0"
n_s_rel1:   .asciz "noteblock.release.ret1"
n_s_gpw0:   .asciz "noteblock.release.powered0"
n_s_rel0:   .asciz "noteblock.release.not_powered_0"
n_s_pr1:    .asciz "noteblock.press.play_ret1"
n_s_gpw1b:  .asciz "noteblock.press.powered1"
n_s_prn:    .asciz "noteblock.press.null_m1"
n_s_reln:   .asciz "noteblock.release.null_m1"
n_s_prbadn: .asciz "noteblock.press.bad_note_m1"
n_s_prbadi: .asciz "noteblock.press.bad_instrument_m1"
n_s_prbadp: .asciz "noteblock.press.bad_powered_m1"
n_s_relbad: .asciz "noteblock.release.bad_note_m1"
n_s_rel1b:  .asciz "noteblock.release.ret1_final"
n_s_cpn:    .asciz "noteblock.copy.null0"
n_s_cp1:    .asciz "noteblock.copy.ret1"
n_s_eq1:    .asciz "noteblock.copy.equals1"
n_s_mut:    .asciz "noteblock.copy.mutate_note_ret1"
n_s_eq0:    .asciz "noteblock.copy.equals0"
n_s_res:    .asciz "noteblock.copy.restore_note_ret1"
n_s_eq2:    .asciz "noteblock.copy.equals1_again"
n_s_clr:    .asciz "noteblock.clear.b2_note0"
n_s_eqclr:  .asciz "noteblock.clear.not_equal0"
n_s_cp2:    .asciz "noteblock.copy.back_ret1"
n_s_ser_n:  .asciz "noteblock.ser.null_set0"
n_s_ser_o:  .asciz "noteblock.ser.null_out0"
n_s_ser_c:  .asciz "noteblock.ser.cap23_0"
n_s_ser:    .asciz "noteblock.ser.len24"
n_s_ser_m:  .asciz "noteblock.ser.magic"
n_s_ser_i:  .asciz "noteblock.ser.instrument15"
n_s_ser_nt: .asciz "noteblock.ser.note1"
n_s_ser_pw: .asciz "noteblock.ser.powered0"
n_s_ser_rs: .asciz "noteblock.ser.reserved_zero"
n_s_ser_bad:.asciz "noteblock.ser.invalid_instrument16_0"
n_s_deok:   .asciz "noteblock.deser.ok"
n_s_deeq:   .asciz "noteblock.deser.equals1"
n_s_dei:    .asciz "noteblock.deser.instrument15"
n_s_den:    .asciz "noteblock.deser.note1"
n_s_depw:   .asciz "noteblock.deser.powered0"
n_s_delen:  .asciz "noteblock.deser.len23_0"
n_s_demag:  .asciz "noteblock.deser.bad_magic0"
n_s_dei16:  .asciz "noteblock.deser.instrument16_0"
n_s_den25:  .asciz "noteblock.deser.note25_0"
n_s_depw2:  .asciz "noteblock.deser.powered2_0"
n_s_deok1:  .asciz "noteblock.deser.powered1_ok"
n_s_deok1p: .asciz "noteblock.deser.powered1_value1"

.section .text

.type t15s_chk, @function
t15s_chk:
    jmp     rt_check_eq

# rdi=nb, esi=expected, rdx=name, ecx=kind (0 instrument,1 note,2 powered)
.type t15s_get, @function
t15s_get:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdx
    mov     r12d, esi
    cmp     ecx, 0
    jne     .Lg1
    call    note_block_get_instrument
    jmp     .Lgcmp
.Lg1:
    cmp     ecx, 1
    jne     .Lg2
    call    note_block_get_note
    jmp     .Lgcmp
.Lg2:
    call    note_block_get_powered
.Lgcmp:
    mov     edi, eax
    mov     esi, r12d
    mov     rdx, rbx
    call    rt_check_eq
    pop     r13
    pop     r12
    pop     rbx
    ret

# rdi=note, xmm0=expected, rsi=name
.type t15s_pitch, @function
t15s_pitch:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rsi
    movq    r12, xmm0
    call    note_block_pitch
    movq    xmm1, r12
    subsd   xmm0, xmm1
    andpd   xmm0, xmmword ptr [rip + s_abs16]
    ucomisd xmm0, qword ptr [rip + s_tol12]
    setbe   al
    setnp   cl
    and     al, cl
    movzx   edi, al
    mov     esi, 1
    mov     rdx, rbx
    call    rt_check_eq
    pop     r13
    pop     r12
    pop     rbx
    ret

.global selftest15s_main
.type selftest15s_main, @function
selftest15s_main:
    push    rbx
    push    r12
    push    r13
    sub     rsp, 16

    call    note_block_create
    mov     rbx, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_s_cre]
    call    t15s_chk
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_s_i0]
    xor     ecx, ecx
    call    t15s_get
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_s_n0]
    mov     ecx, 1
    call    t15s_get
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_s_p0]
    mov     ecx, 2
    call    t15s_get

    # pitch table
    mov     edi, 12
    movsd   xmm0, qword ptr [rip + s_p1]
    lea     rsi, [rip + n_s_pit12]
    call    t15s_pitch
    mov     edi, 24
    movsd   xmm0, qword ptr [rip + s_p2]
    lea     rsi, [rip + n_s_pit24]
    call    t15s_pitch
    xor     edi, edi
    movsd   xmm0, qword ptr [rip + s_p05]
    lea     rsi, [rip + n_s_pit0]
    call    t15s_pitch
    mov     edi, 7
    movsd   xmm0, qword ptr [rip + s_p7]
    lea     rsi, [rip + n_s_pit7]
    call    t15s_pitch
    mov     edi, -1
    movsd   xmm0, qword ptr [rip + s_p0]
    lea     rsi, [rip + n_s_pitneg]
    call    t15s_pitch
    mov     edi, 25
    movsd   xmm0, qword ptr [rip + s_p0]
    lea     rsi, [rip + n_s_pit25]
    call    t15s_pitch

    # instrument
    xor     edi, edi
    mov     esi, 3
    call    note_block_set_instrument
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_s_in]
    call    t15s_chk
    mov     rdi, rbx
    mov     esi, -1
    call    note_block_set_instrument
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_s_ineg]
    call    t15s_chk
    mov     rdi, rbx
    mov     esi, 16
    call    note_block_set_instrument
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_s_i16]
    call    t15s_chk
    mov     rdi, rbx
    mov     esi, 15
    call    note_block_set_instrument
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_s_i15]
    call    t15s_chk
    mov     rdi, rbx
    mov     esi, 15
    lea     rdx, [rip + n_s_gi15]
    xor     ecx, ecx
    call    t15s_get

    # note
    xor     edi, edi
    mov     esi, 5
    call    note_block_set_note
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_s_nn]
    call    t15s_chk
    mov     rdi, rbx
    mov     esi, -1
    call    note_block_set_note
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_s_nneg]
    call    t15s_chk
    mov     rdi, rbx
    mov     esi, 25
    call    note_block_set_note
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_s_n25]
    call    t15s_chk
    mov     rdi, rbx
    mov     esi, 24
    call    note_block_set_note
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_s_n24]
    call    t15s_chk
    mov     rdi, rbx
    mov     esi, 24
    lea     rdx, [rip + n_s_gn24]
    mov     ecx, 1
    call    t15s_get
    mov     rdi, rbx
    call    note_block_increment_note
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_s_incw]
    call    t15s_chk
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_s_gn0]
    mov     ecx, 1
    call    t15s_get
    mov     rdi, rbx
    call    note_block_increment_note
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_s_inc1]
    call    t15s_chk
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_s_gn1]
    mov     ecx, 1
    call    t15s_get
    xor     edi, edi
    call    note_block_increment_note
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_s_incn]
    call    t15s_chk

    # powered / press / release
    xor     edi, edi
    mov     esi, 1
    call    note_block_set_powered
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_s_pwn]
    call    t15s_chk
    mov     rdi, rbx
    mov     esi, -1
    call    note_block_set_powered
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_s_pwneg]
    call    t15s_chk
    mov     rdi, rbx
    mov     esi, 2
    call    note_block_set_powered
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_s_pw2]
    call    t15s_chk
    mov     rdi, rbx
    mov     esi, 1
    call    note_block_set_powered
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_s_pw1]
    call    t15s_chk
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_s_gpw1]
    mov     ecx, 2
    call    t15s_get
    mov     rdi, rbx
    call    note_block_press
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_s_pr0]
    call    t15s_chk
    mov     rdi, rbx
    call    note_block_release
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_s_rel1]
    call    t15s_chk
    mov     rdi, rbx
    xor     esi, esi
    lea     rdx, [rip + n_s_gpw0]
    mov     ecx, 2
    call    t15s_get
    mov     rdi, rbx
    call    note_block_release
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_s_rel0]
    call    t15s_chk
    mov     rdi, rbx
    call    note_block_press
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_s_pr1]
    call    t15s_chk
    mov     rdi, rbx
    mov     esi, 1
    lea     rdx, [rip + n_s_gpw1b]
    mov     ecx, 2
    call    t15s_get
    xor     edi, edi
    call    note_block_press
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_s_prn]
    call    t15s_chk
    xor     edi, edi
    call    note_block_release
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_s_reln]
    call    t15s_chk
    mov     dword ptr [rbx + 4], 25
    mov     rdi, rbx
    call    note_block_press
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_s_prbadn]
    call    t15s_chk
    mov     dword ptr [rbx + 4], 1
    mov     dword ptr [rbx], 16
    mov     rdi, rbx
    call    note_block_press
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_s_prbadi]
    call    t15s_chk
    mov     dword ptr [rbx], 15
    mov     dword ptr [rbx + 8], 2
    mov     rdi, rbx
    call    note_block_press
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_s_prbadp]
    call    t15s_chk
    mov     rdi, rbx
    call    note_block_release
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + n_s_relbad]
    call    t15s_chk
    mov     dword ptr [rbx + 8], 1
    mov     rdi, rbx
    call    note_block_release
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_s_rel1b]
    call    t15s_chk

    # copy / equals / clear
    call    note_block_create
    mov     r12, rax
    xor     edi, edi
    mov     rsi, rbx
    call    note_block_copy
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_s_cpn]
    call    t15s_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    note_block_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_s_cp1]
    call    t15s_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    note_block_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_s_eq1]
    call    t15s_chk
    mov     rdi, r12
    mov     esi, 2
    call    note_block_set_note
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_s_mut]
    call    t15s_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    note_block_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_s_eq0]
    call    t15s_chk
    mov     rdi, r12
    mov     esi, 1
    call    note_block_set_note
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_s_res]
    call    t15s_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    note_block_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_s_eq2]
    call    t15s_chk
    mov     rdi, r12
    call    note_block_clear
    mov     rdi, r12
    xor     esi, esi
    lea     rdx, [rip + n_s_clr]
    mov     ecx, 1
    call    t15s_get
    mov     rdi, r12
    mov     rsi, rbx
    call    note_block_equals
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_s_eqclr]
    call    t15s_chk
    mov     rdi, r12
    mov     rsi, rbx
    call    note_block_copy
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_s_cp2]
    call    t15s_chk

    # serialize (current b: instr15, note1, powered0)
    xor     edi, edi
    lea     rsi, [rip + s15s_buf]
    mov     edx, 24
    call    note_block_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_s_ser_n]
    call    t15s_chk
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, 24
    call    note_block_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_s_ser_o]
    call    t15s_chk
    mov     rdi, rbx
    lea     rsi, [rip + s15s_buf]
    mov     edx, 23
    call    note_block_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_s_ser_c]
    call    t15s_chk
    mov     rdi, rbx
    lea     rsi, [rip + s15s_buf]
    mov     edx, 24
    call    note_block_serialize
    mov     edi, eax
    mov     esi, 24
    lea     rdx, [rip + n_s_ser]
    call    t15s_chk
    mov     edi, dword ptr [rip + s15s_buf]
    mov     esi, 0x3142544E
    lea     rdx, [rip + n_s_ser_m]
    call    t15s_chk
    mov     edi, dword ptr [rip + s15s_buf + 4]
    mov     esi, 15
    lea     rdx, [rip + n_s_ser_i]
    call    t15s_chk
    mov     edi, dword ptr [rip + s15s_buf + 8]
    mov     esi, 1
    lea     rdx, [rip + n_s_ser_nt]
    call    t15s_chk
    mov     edi, dword ptr [rip + s15s_buf + 12]
    xor     esi, esi
    lea     rdx, [rip + n_s_ser_pw]
    call    t15s_chk
    mov     edi, dword ptr [rip + s15s_buf + 16]
    xor     esi, esi
    lea     rdx, [rip + n_s_ser_rs]
    call    t15s_chk
    mov     edi, dword ptr [rip + s15s_buf + 20]
    xor     esi, esi
    call    rt_check_eq
    call    note_block_create
    mov     r13, rax
    mov     dword ptr [r13], 16
    mov     rdi, r13
    lea     rsi, [rip + s15s_buf2]
    mov     edx, 24
    call    note_block_serialize
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n_s_ser_bad]
    call    t15s_chk

    # deserialize valid
    lea     rdi, [rip + s15s_buf]
    mov     esi, 24
    call    note_block_deserialize
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_s_deok]
    call    t15s_chk
    mov     rdi, r13
    mov     rsi, rbx
    call    note_block_equals
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + n_s_deeq]
    call    t15s_chk
    mov     rdi, r13
    mov     esi, 15
    lea     rdx, [rip + n_s_dei]
    xor     ecx, ecx
    call    t15s_get
    mov     rdi, r13
    mov     esi, 1
    lea     rdx, [rip + n_s_den]
    mov     ecx, 1
    call    t15s_get
    mov     rdi, r13
    xor     esi, esi
    lea     rdx, [rip + n_s_depw]
    mov     ecx, 2
    call    t15s_get

    # deserialize invalid
    lea     rdi, [rip + s15s_buf]
    mov     esi, 23
    call    note_block_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_s_delen]
    call    t15s_chk
    lea     rdi, [rip + s15s_buf2]
    lea     rsi, [rip + s15s_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s15s_buf2], 0x3142544F
    lea     rdi, [rip + s15s_buf2]
    mov     esi, 24
    call    note_block_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_s_demag]
    call    t15s_chk
    lea     rdi, [rip + s15s_buf2]
    lea     rsi, [rip + s15s_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s15s_buf2 + 4], 16
    lea     rdi, [rip + s15s_buf2]
    mov     esi, 24
    call    note_block_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_s_dei16]
    call    t15s_chk
    lea     rdi, [rip + s15s_buf2]
    lea     rsi, [rip + s15s_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s15s_buf2 + 8], 25
    lea     rdi, [rip + s15s_buf2]
    mov     esi, 24
    call    note_block_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_s_den25]
    call    t15s_chk
    lea     rdi, [rip + s15s_buf2]
    lea     rsi, [rip + s15s_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s15s_buf2 + 12], 2
    lea     rdi, [rip + s15s_buf2]
    mov     esi, 24
    call    note_block_deserialize
    test    rax, rax
    sete    al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_s_depw2]
    call    t15s_chk
    lea     rdi, [rip + s15s_buf2]
    lea     rsi, [rip + s15s_buf]
    mov     edx, 24
    call    rt_memcpy
    mov     dword ptr [rip + s15s_buf2 + 12], 1
    lea     rdi, [rip + s15s_buf2]
    mov     esi, 24
    call    note_block_deserialize
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + n_s_deok1]
    call    t15s_chk
    mov     rdi, r13
    mov     esi, 1
    lea     rdx, [rip + n_s_deok1p]
    mov     ecx, 2
    call    t15s_get

    add     rsp, 16
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
