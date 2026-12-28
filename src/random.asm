.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 7 - RandomSource cores: LegacyRandomSource (java.util.Random LCG) and
# XoroshiroRandomSource (Xoroshiro128++ with Stafford-13 seed mixing).
#
# State layout (16 bytes, arena):
#   Legacy:      +0 qword seed (48-bit LCG state)
#   Xoroshiro:   +0 qword seedLo, +8 qword seedHi
#
# ABI:
#   legacy_random_create(rdi=seed) -> rax=state or 0
#   legacy_random_set_seed(rdi=state, rsi=seed)
#   legacy_random_next(rdi=state, esi=bits 1..32) -> eax
#   legacy_random_next_int(rdi=state) -> eax
#   legacy_random_next_int_bound(rdi=state, esi=bound>0) -> eax
#   legacy_random_next_long(rdi=state) -> rax
#   legacy_random_next_boolean(rdi=state) -> eax 0/1
#   legacy_random_next_float(rdi=state) -> xmm0 (float)
#   legacy_random_next_double(rdi=state) -> xmm0 (double)
#   legacy_random_fork(rdi=state) -> rax=new state
#   legacy_positional_at(rdi=factory_seed, esi=x, edx=y, ecx=z) -> rax=state
#   legacy_positional_from_seed(rdi=factory_seed, rsi=seed) -> rax=state
#   legacy_positional_from_hash(rdi=factory_seed, rsi=str, edx=len) -> rax=state
#   xoroshiro_create(rdi=seed) -> rax=state
#   xoroshiro_create_raw(rdi=lo, rsi=hi) -> rax=state
#   xoroshiro_set_seed(rdi=state, rsi=seed)
#   xoroshiro_next_long(rdi=state) -> rax
#   xoroshiro_next_bits(rdi=state, esi=bits 1..64) -> rax
#   xoroshiro_next_int(rdi=state) -> eax
#   xoroshiro_next_int_bound(rdi=state, esi=bound>0) -> eax
#   xoroshiro_next_boolean(rdi=state) -> eax 0/1
#   xoroshiro_next_float(rdi=state) -> xmm0 (float)
#   xoroshiro_next_double(rdi=state) -> xmm0 (double)
#   xoroshiro_positional_at(rdi=seedLo, rsi=seedHi, edx=x, ecx=y, r8d=z) -> rax=state
#   stafford13_mix(rdi=z) -> rax
# ---------------------------------------------------------------------------

.section .rodata
.align 8
rnd_lcg_mask:   .quad 0x0000FFFFFFFFFFFF
rnd_lcg_mult:   .quad 25214903917
rnd_lcg_inc:    .quad 11
rnd_xor_mix_lo: .quad 7640891576956012809     # 0x6A09E667F3BCC909
rnd_xor_mix_hi: .quad -7046029254386353131    # 0x9E3779B97F4A7C15
rnd_staff_mul1: .quad 0xBF58476D1CE4E5B9
rnd_staff_mul2: .quad 0x94D049BB133111EB
.align 4
rnd_float_unit:  .float 5.9604644775390625e-8
.align 8
rnd_double_unit: .double 1.1102230246251565e-16

.section .text

# internal: state ptr allocation 16 bytes zeroed
.type rnd_alloc_state, @function
rnd_alloc_state:
    push    rbx
    mov     rbx, rdi
    mov     edi, 16
    call    rt_alloc
    test    rax, rax
    jz      .Lras_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lras_ret:
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# LegacyRandomSource
# ---------------------------------------------------------------------------
.global legacy_random_create
.type legacy_random_create, @function
legacy_random_create:
    push    rbx
    mov     rbx, rdi               # seed
    call    rnd_alloc_state
    test    rax, rax
    jz      .Llrc_ret
    mov     rcx, rax
    mov     rax, rbx
    xor     rax, qword ptr [rip + rnd_lcg_mult]
    mov     rdx, qword ptr [rip + rnd_lcg_mask]
    and     rax, rdx
    mov     qword ptr [rcx], rax
    mov     rax, rcx
.Llrc_ret:
    pop     rbx
    ret

.global legacy_random_set_seed
.type legacy_random_set_seed, @function
legacy_random_set_seed:
    test    rdi, rdi
    jz      .Llrss_ret
    mov     rax, rsi
    xor     rax, qword ptr [rip + rnd_lcg_mult]
    mov     rdx, qword ptr [rip + rnd_lcg_mask]
    and     rax, rdx
    mov     qword ptr [rdi], rax
.Llrss_ret:
    ret

.global legacy_random_next
.type legacy_random_next, @function
legacy_random_next:
    # rdi=state, esi=bits (1..32)
    test    rdi, rdi
    jz      .Llrn_zero
    cmp     esi, 1
    jb      .Llrn_zero
    cmp     esi, 32
    ja      .Llrn_zero
    mov     rax, qword ptr [rdi]
    mov     rdx, qword ptr [rip + rnd_lcg_mult]
    imul    rax, rdx
    add     rax, qword ptr [rip + rnd_lcg_inc]
    and     rax, qword ptr [rip + rnd_lcg_mask]
    mov     qword ptr [rdi], rax
    mov     ecx, 48
    sub     ecx, esi
    shr     rax, cl
    ret
.Llrn_zero:
    xor     eax, eax
    ret

.global legacy_random_next_int
.type legacy_random_next_int, @function
legacy_random_next_int:
    test    rdi, rdi
    jz      .Llrni_zero
    mov     esi, 32
    jmp     legacy_random_next
.Llrni_zero:
    xor     eax, eax
    ret

.global legacy_random_next_int_bound
.type legacy_random_next_int_bound, @function
legacy_random_next_int_bound:
    # rdi=state, esi=bound
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12d, esi
    test    rbx, rbx
    jz      .Llrlib_zero
    test    r12d, r12d
    jle     .Llrlib_zero
    # power of two?
    mov     ecx, r12d
    dec     ecx
    test    ecx, r12d
    jnz     .Llrlib_loop
    mov     rdi, rbx
    mov     esi, 31
    call    legacy_random_next
    movsxd  rax, eax
    movsxd  rcx, r12d
    imul    rax, rcx
    shr     rax, 31
    jmp     .Llrlib_ret
.Llrlib_loop:
    mov     rdi, rbx
    mov     esi, 31
    call    legacy_random_next
    mov     r13d, eax               # bits
    xor     edx, edx
    div     r12d                    # eax=quotient, edx=val
    mov     r14d, edx               # val
    mov     ecx, r13d
    sub     ecx, r14d               # bits - val
    lea     ecx, [rcx + r12 - 1]    # + bound - 1, 32-bit wrap
    test    ecx, ecx
    js      .Llrlib_loop
    mov     eax, r14d
    jmp     .Llrlib_ret
.Llrlib_zero:
    xor     eax, eax
.Llrlib_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global legacy_random_next_long
.type legacy_random_next_long, @function
legacy_random_next_long:
    push    rbx
    push    r12
    mov     rbx, rdi
    mov     esi, 32
    call    legacy_random_next
    movsxd  r12, eax
    mov     rdi, rbx
    mov     esi, 32
    call    legacy_random_next
    movsxd  rax, eax
    shl     r12, 32
    add     rax, r12
    pop     r12
    pop     rbx
    ret

.global legacy_random_next_boolean
.type legacy_random_next_boolean, @function
legacy_random_next_boolean:
    push    rbx
    mov     rbx, rdi
    mov     esi, 1
    call    legacy_random_next
    test    eax, eax
    setne   al
    movzx   eax, al
    pop     rbx
    ret

.global legacy_random_next_float
.type legacy_random_next_float, @function
legacy_random_next_float:
    push    rbx
    mov     rbx, rdi
    mov     esi, 24
    call    legacy_random_next
    cvtsi2ss xmm0, eax
    mulss   xmm0, dword ptr [rip + rnd_float_unit]
    pop     rbx
    ret

.global legacy_random_next_double
.type legacy_random_next_double, @function
legacy_random_next_double:
    push    rbx
    push    r12
    mov     rbx, rdi
    mov     esi, 26
    call    legacy_random_next
    movsxd  r12, eax
    shl     r12, 27
    mov     rdi, rbx
    mov     esi, 27
    call    legacy_random_next
    movsxd  rax, eax
    add     rax, r12
    cvtsi2sd xmm0, rax
    mulsd   xmm0, qword ptr [rip + rnd_double_unit]
    pop     r12
    pop     rbx
    ret

.global legacy_random_fork
.type legacy_random_fork, @function
legacy_random_fork:
    push    rbx
    call    legacy_random_next_long
    mov     rdi, rax
    call    legacy_random_create
    pop     rbx
    ret

.global legacy_positional_at
.type legacy_positional_at, @function
legacy_positional_at:
    push    rbx
    mov     rbx, rdi               # factory seed
    mov     edi, esi               # x
    mov     esi, edx               # y
    mov     edx, ecx               # z
    call    mth_get_seed
    xor     rax, rbx
    mov     rdi, rax
    call    legacy_random_create
    pop     rbx
    ret

.global legacy_positional_from_seed
.type legacy_positional_from_seed, @function
legacy_positional_from_seed:
    mov     rdi, rsi
    jmp     legacy_random_create

.global legacy_positional_from_hash
.type legacy_positional_from_hash, @function
legacy_positional_from_hash:
    # rdi=factory_seed, rsi=str ptr, edx=len (ASCII bytes treated as chars)
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13d, edx
    xor     eax, eax
    xor     ecx, ecx
.Llpfh_loop:
    cmp     ecx, r13d
    jae     .Llpfh_done
    movzx   edx, byte ptr [r12 + rcx]
    imul    eax, eax, 31
    add     eax, edx
    inc     ecx
    jmp     .Llpfh_loop
.Llpfh_done:
    movsxd  rax, eax
    xor     rax, rbx
    mov     rdi, rax
    call    legacy_random_create
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# Stafford-13 mixing used by RandomSupport.Seed128bit.mixed()
# ---------------------------------------------------------------------------
.global stafford13_mix
.type stafford13_mix, @function
stafford13_mix:
    mov     rax, rdi
    mov     rcx, rax
    shr     rcx, 30
    xor     rax, rcx
    mov     rdx, qword ptr [rip + rnd_staff_mul1]
    imul    rax, rdx
    mov     rcx, rax
    shr     rcx, 27
    xor     rax, rcx
    mov     rdx, qword ptr [rip + rnd_staff_mul2]
    imul    rax, rdx
    mov     rcx, rax
    shr     rcx, 31
    xor     rax, rcx
    ret

# ---------------------------------------------------------------------------
# Xoroshiro128++ RandomSource
# ---------------------------------------------------------------------------
.global xoroshiro_create_raw
.type xoroshiro_create_raw, @function
xoroshiro_create_raw:
    push    rbx
    push    r12
    mov     rbx, rdi               # lo
    mov     r12, rsi               # hi
    call    rnd_alloc_state
    test    rax, rax
    jz      .Lxcr_ret
    mov     rcx, rbx
    or      rcx, r12
    jnz     .Lxcr_store
    mov     rbx, qword ptr [rip + rnd_xor_mix_hi]
    mov     r12, qword ptr [rip + rnd_xor_mix_lo]
.Lxcr_store:
    mov     qword ptr [rax], rbx
    mov     qword ptr [rax + 8], r12
.Lxcr_ret:
    pop     r12
    pop     rbx
    ret

.global xoroshiro_create
.type xoroshiro_create, @function
xoroshiro_create:
    push    rbx
    sub     rsp, 16
    mov     rax, rdi
    xor     rax, qword ptr [rip + rnd_xor_mix_lo]
    mov     rbx, rax
    add     rax, qword ptr [rip + rnd_xor_mix_hi]
    mov     qword ptr [rsp], rax
    mov     rdi, rbx
    call    stafford13_mix
    mov     qword ptr [rsp + 8], rax
    mov     rdi, qword ptr [rsp]
    call    stafford13_mix
    mov     rcx, rax
    mov     rdi, qword ptr [rsp + 8]
    mov     rsi, rcx
    call    xoroshiro_create_raw
    add     rsp, 16
    pop     rbx
    ret

.global xoroshiro_set_seed
.type xoroshiro_set_seed, @function
xoroshiro_set_seed:
    test    rdi, rdi
    jz      .Lxss_ret
    push    rdi
    push    rbx
    sub     rsp, 8
    mov     rax, rsi
    xor     rax, qword ptr [rip + rnd_xor_mix_lo]
    mov     rbx, rax
    add     rax, qword ptr [rip + rnd_xor_mix_hi]
    mov     qword ptr [rsp], rax
    mov     rdi, rbx
    call    stafford13_mix
    mov     rbx, rax
    mov     rdi, qword ptr [rsp]
    call    stafford13_mix
    mov     rdx, rax
    mov     rcx, rbx
    mov     rax, rcx
    or      rax, rdx
    jnz     .Lxss_store
    mov     rcx, qword ptr [rip + rnd_xor_mix_hi]
    mov     rdx, qword ptr [rip + rnd_xor_mix_lo]
.Lxss_store:
    add     rsp, 8
    pop     rbx
    pop     rdi
    mov     qword ptr [rdi], rcx
    mov     qword ptr [rdi + 8], rdx
.Lxss_ret:
    ret

.global xoroshiro_next_long
.type xoroshiro_next_long, @function
xoroshiro_next_long:
    test    rdi, rdi
    jz      .Lxnl_zero
    mov     r8, qword ptr [rdi]     # s0
    mov     r9, qword ptr [rdi + 8] # s1
    mov     rax, r8
    add     rax, r9
    rol     rax, 17
    add     rax, r8                 # result
    xor     r9, r8                  # s1 ^= s0
    mov     rcx, r8
    rol     rcx, 49
    xor     rcx, r9
    mov     rdx, r9
    shl     rdx, 21
    xor     rcx, rdx                # new lo
    mov     rdx, r9
    rol     rdx, 28                 # new hi
    mov     qword ptr [rdi], rcx
    mov     qword ptr [rdi + 8], rdx
    ret
.Lxnl_zero:
    xor     eax, eax
    ret

.global xoroshiro_next_bits
.type xoroshiro_next_bits, @function
xoroshiro_next_bits:
    # rdi=state, esi=bits 1..64 -> rax = nextLong() >>> (64-bits)
    push    rbx
    push    r12
    mov     ebx, esi
    call    xoroshiro_next_long
    cmp     ebx, 64
    ja      .Lxnb_zero
    test    ebx, ebx
    jz      .Lxnb_zero
    mov     ecx, 64
    sub     ecx, ebx
    shr     rax, cl
    pop     r12
    pop     rbx
    ret
.Lxnb_zero:
    xor     eax, eax
    pop     r12
    pop     rbx
    ret

.global xoroshiro_next_int
.type xoroshiro_next_int, @function
xoroshiro_next_int:
    push    rbx
    call    xoroshiro_next_long
    pop     rbx
    ret

.global xoroshiro_next_int_bound
.type xoroshiro_next_int_bound, @function
xoroshiro_next_int_bound:
    # rdi=state, esi=bound
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    mov     r12d, esi
    test    rbx, rbx
    jz      .Lxnib_zero
    test    r12d, r12d
    jle     .Lxnib_zero
    # randomBits = zext32(nextInt()); product = randomBits * bound
    mov     rdi, rbx
    call    xoroshiro_next_int
    mov     eax, eax                # zero-extend unsigned 32
    mov     r13, rax                # randomBits
    imul    r13, r12                # multiplied (64-bit unsigned product)
    mov     r14, r13
    mov     r14d, r14d               # fractionalPart (zero-extend)
    cmp     r14, r12
    jae     .Lxnib_done
    # unbiased start = (-bound unsigned32) % bound
    mov     eax, r12d
    neg     eax
    mov     eax, eax                # zext
    xor     edx, edx
    div     r12d                    # edx = remainder
    mov     r15d, edx               # start
.Lxnib_retry:
    cmp     r14, r15
    jae     .Lxnib_done
    mov     rdi, rbx
    call    xoroshiro_next_int
    mov     eax, eax
    mov     r13, rax
    imul    r13, r12
    mov     r14, r13
    mov     r14d, r14d
    jmp     .Lxnib_retry
.Lxnib_done:
    mov     rax, r13
    shr     rax, 32
    jmp     .Lxnib_ret
.Lxnib_zero:
    xor     eax, eax
.Lxnib_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global xoroshiro_next_boolean
.type xoroshiro_next_boolean, @function
xoroshiro_next_boolean:
    push    rbx
    call    xoroshiro_next_long
    and     eax, 1
    pop     rbx
    ret

.global xoroshiro_next_float
.type xoroshiro_next_float, @function
xoroshiro_next_float:
    push    rbx
    mov     esi, 24
    call    xoroshiro_next_bits
    cvtsi2ss xmm0, rax
    mulss   xmm0, dword ptr [rip + rnd_float_unit]
    pop     rbx
    ret

.global xoroshiro_next_double
.type xoroshiro_next_double, @function
xoroshiro_next_double:
    push    rbx
    mov     esi, 53
    call    xoroshiro_next_bits
    cvtsi2sd xmm0, rax
    mulsd   xmm0, qword ptr [rip + rnd_double_unit]
    pop     rbx
    ret

.global xoroshiro_positional_at
.type xoroshiro_positional_at, @function
xoroshiro_positional_at:
    # rdi=seedLo, rsi=seedHi, edx=x, ecx=y, r8d=z
    push    rbx
    push    r12
    mov     rbx, rdi               # factory lo
    mov     r12, rsi               # factory hi
    mov     edi, edx
    mov     esi, ecx
    mov     edx, r8d
    call    mth_get_seed
    xor     rax, rbx
    mov     rdi, rax
    mov     rsi, r12
    call    xoroshiro_create_raw
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
