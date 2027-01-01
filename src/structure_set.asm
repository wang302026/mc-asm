.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 61 - Java 26.3 StructureSet / RandomSpreadStructurePlacement rules
# (A handwritten pure x86-64 GAS Intel assembly, clean-room from local 26.3
#  analysis sources: RandomSpreadStructurePlacement, RandomSpreadType,
#  AbstractSpreadingStructurePlacement, WorldgenRandom, LegacyRandomSource,
#  BitRandomSource nextInt/nextLong/nextFloat/nextDouble, StructureSet JSONs.)
#
# Data table (B2, src/structure_set_data.asm): 21 official structure sets:
#   abandoned_camp, ancient_cities, buried_treasures, desert_pyramids,
#   end_cities, igloos, jungle_temples, mineshafts, nether_complexes,
#   nether_fossils, ocean_monuments, ocean_ruins, pillager_outposts,
#   ruined_portals, shipwrecks, strongholds, swamp_huts, trail_ruins,
#   trial_chambers, villages, woodland_mansions (52 structure entries).
#
# Entry K (72 bytes):
#   +0  qword name_ptr ("minecraft:<set>")
#   +8  dword placement_type 0=random_spread 1=concentric_rings
#   +12 dword spacing / distance
#   +16 dword separation / spread
#   +20 dword salt
#   +24 dword spread_type 0=linear 1=triangular
#   +28 dword frequency_method 0=default 1=legacy_type_1 2=legacy_type_2 3=legacy_type_3
#   +32 dword locate_x, +36 locate_y, +40 locate_z
#   +44 dword frequency (IEEE754 float32 bits)
#   +48 dword structure_count
#   +52 dword ring_count (concentric only; strongholds=128)
#   +56 qword structures_ptr -> {qword name_ptr; dword weight; dword pad}*N
#   +64 qword preferred_biomes_ptr (concentric only)
#
# API:
#   ss_count() -> eax 21
#   ss_entry(edi=index 0..20) -> rax entry* or 0
#   ss_find(rdi=id_cstr) -> rax entry* or 0 (accepts "minecraft:x" or "x")
#   ss_validate(edi=spacing, esi=separation) -> eax 1/0
#   ss_floor_div(edi=a, esi=b>0) -> eax floor(a/b)
#   ss_lcg_seed(rdi=long seed) -> rax LegacyRandomSource initial 48-bit state
#   ss_large_feature_state(rdi=seed, esi=x, edx=z, ecx=blend) -> rax state
#   ss_lcg_next(rdi=state*, esi=bits 1..32) -> eax
#   ss_lcg_next_int_bound(rdi=state*, esi=bound>0) -> eax
#   ss_lcg_next_long(rdi=state*) -> rax
#   ss_lcg_next_double(rdi=state*) -> xmm0 double
#   ss_spread_eval(rdi=state*, esi=limit, edx=type 0/1) -> eax spread in [0,limit-1]
#   ss_potential_chunk(rdi=seed, esi=sourceX, edx=sourceZ, ecx=spacing,
#                      r8d=separation, r9d=salt, 7th arg spread_type)
#       -> rax=chunkX (sign extended), rdx=chunkZ (sign extended); (-1,-1) invalid
#   ss_is_placement_chunk(same args) -> eax 1/0
#   ss_frequency_should_generate(rdi=seed, esi=method, edx=salt,
#                      ecx=sourceX, r8d=sourceZ, xmm0=float probability) -> eax 1/0
#       methods: 0 default probabilityReducer; 1 legacyPillagerOutpostReducer;
#                2 legacyArbitrarySaltProbabilityReducer;
#                3 legacyProbabilityReducerWithDouble.
# ---------------------------------------------------------------------------

.equ SS_NAME, 0
.equ SS_TYPE, 8
.equ SS_SPACING, 12
.equ SS_SEPARATION, 16
.equ SS_SALT, 20
.equ SS_SPREAD, 24
.equ SS_FREQMETHOD, 28
.equ SS_LOCX, 32
.equ SS_LOCY, 36
.equ SS_LOCZ, 40
.equ SS_FREQBITS, 44
.equ SS_STRUCTCOUNT, 48
.equ SS_RINGCOUNT, 52
.equ SS_STRUCTS, 56
.equ SS_PREFBIOME, 64
.equ SS_SIZE, 72
.equ SS_COUNT, 21

.section .rodata
.align 8
ss_lcg_mult:      .quad 25214903917
ss_lcg_mask:      .quad 0x0000FFFFFFFFFFFF
ss_magic_x:       .quad 341873128712
ss_magic_z:       .quad 132897987541
ss_arbitrary:     .quad 10387320
ss_double_unit:   .double 1.1102230246251565e-16
.align 4
ss_float_unit:    .float 5.9604644775390625e-8
ss_one_f:         .float 1.0

.section .text

# ---------------------------------------------------------------------------
# ss_count() -> eax=21
# ---------------------------------------------------------------------------
.global ss_count
.type ss_count, @function
ss_count:
    mov     eax, SS_COUNT
    ret

# ---------------------------------------------------------------------------
# ss_entry(edi=index) -> rax=&ss_table[index] or 0
# ---------------------------------------------------------------------------
.global ss_entry
.type ss_entry, @function
ss_entry:
    test    edi, edi
    js      .Lse_bad
    cmp     edi, SS_COUNT
    jae     .Lse_bad
    movsxd  rax, edi
    imul    rax, rax, SS_SIZE
    lea     rcx, [rip + ss_table]
    add     rax, rcx
    ret
.Lse_bad:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
# ss_find(rdi=id_cstr) -> rax entry* or 0
# exact match against "minecraft:name" or short "name".
# ---------------------------------------------------------------------------
.global ss_find
.type ss_find, @function
ss_find:
    push    rbx
    push    r12
    push    r13
    test    rdi, rdi
    jz      .Lsf_bad
    mov     rbx, rdi
    xor     r12d, r12d
.Lsf_loop:
    cmp     r12d, SS_COUNT
    jae     .Lsf_bad
    mov     edi, r12d
    call    ss_entry
    test    rax, rax
    jz      .Lsf_bad
    mov     r13, rax
    mov     rdi, rbx
    mov     rsi, qword ptr [r13 + SS_NAME]
    call    rt_strcmp
    test    eax, eax
    jz      .Lsf_found
    mov     rdi, rbx
    mov     rsi, qword ptr [r13 + SS_NAME]
    add     rsi, 10                    # skip "minecraft:" for short id
    call    rt_strcmp
    test    eax, eax
    jz      .Lsf_found
    inc     r12d
    jmp     .Lsf_loop
.Lsf_found:
    mov     rax, r13
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lsf_bad:
    xor     eax, eax
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# ss_validate(edi=spacing, esi=separation) -> eax 1/0
# Codec intRange(0,4096) both + "Spacing has to be larger than separation".
# ---------------------------------------------------------------------------
.global ss_validate
.type ss_validate, @function
ss_validate:
    test    esi, esi
    js      .Lsv_bad
    cmp     esi, 4096
    ja      .Lsv_bad
    cmp     edi, 1
    jl      .Lsv_bad
    cmp     edi, 4096
    ja      .Lsv_bad
    cmp     edi, esi
    jle     .Lsv_bad
    mov     eax, 1
    ret
.Lsv_bad:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
# ss_floor_div(edi=a, esi=b>0) -> eax=floor(a/b)
# ---------------------------------------------------------------------------
.global ss_floor_div
.type ss_floor_div, @function
ss_floor_div:
    test    esi, esi
    jle     .Lfd_bad
    mov     eax, edi
    mov     ecx, esi
    cdq
    idiv    ecx
    test    edx, edx
    jz      .Lfd_done
    jns     .Lfd_done
    dec     eax
.Lfd_done:
    ret
.Lfd_bad:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
# ss_lcg_seed(rdi=seed) -> rax=(seed ^ MULT) & MASK  (LegacyRandomSource.setSeed)
# ---------------------------------------------------------------------------
.global ss_lcg_seed
.type ss_lcg_seed, @function
ss_lcg_seed:
    mov     rax, rdi
    xor     rax, qword ptr [rip + ss_lcg_mult]
    and     rax, qword ptr [rip + ss_lcg_mask]
    ret

# ---------------------------------------------------------------------------
# ss_large_feature_state(rdi=seed, esi=x, edx=z, ecx=blend) -> rax state
# WorldgenRandom.setLargeFeatureWithSalt: x*341873128712 + z*132897987541
# + seed + blend, then LegacyRandomSource.setSeed.
# ---------------------------------------------------------------------------
.global ss_large_feature_state
.type ss_large_feature_state, @function
ss_large_feature_state:
    movsxd  r8, esi
    imul    r8, qword ptr [rip + ss_magic_x]
    movsxd  r9, edx
    imul    r9, qword ptr [rip + ss_magic_z]
    add     r8, r9
    add     rdi, r8
    movsxd  rcx, ecx
    add     rdi, rcx
    xor     rdi, qword ptr [rip + ss_lcg_mult]
    mov     rax, qword ptr [rip + ss_lcg_mask]
    and     rax, rdi
    ret

# ---------------------------------------------------------------------------
# ss_lcg_next(rdi=state*, esi=bits 1..32) -> eax
# ---------------------------------------------------------------------------
.global ss_lcg_next
.type ss_lcg_next, @function
ss_lcg_next:
    mov     rax, qword ptr [rdi]
    imul    rax, qword ptr [rip + ss_lcg_mult]
    add     rax, 11
    and     rax, qword ptr [rip + ss_lcg_mask]
    mov     qword ptr [rdi], rax
    mov     ecx, 48
    sub     ecx, esi
    shr     rax, cl
    ret

# ---------------------------------------------------------------------------
# ss_lcg_next_int_bound(rdi=state*, esi=bound>0) -> eax
# Exact Java BitRandomSource.nextInt(bound): power-of-two fast path
# ((long)bound * next(31)) >> 31; otherwise 31-bit rejection sampling with
# 32-bit signed overflow test sample - modulo + (bound - 1) < 0.
# ---------------------------------------------------------------------------
.global ss_lcg_next_int_bound
.type ss_lcg_next_int_bound, @function
ss_lcg_next_int_bound:
    push    rbx
    push    r12
    sub     rsp, 8
    test    esi, esi
    jle     .Lnib_bad
    mov     rbx, rdi
    mov     r12d, esi
    mov     eax, r12d
    dec     eax
    test    eax, r12d
    jz      .Lnib_pow2
.Lnib_loop:
    mov     rdi, rbx
    mov     esi, 31
    call    ss_lcg_next
    mov     r8d, eax                   # sample (0..2^31-1)
    xor     edx, edx
    mov     ecx, r12d
    div     ecx                        # edx = sample % bound
    mov     r9d, edx                   # modulo
    mov     eax, r8d
    sub     eax, r9d
    mov     edx, r12d
    dec     edx
    add     eax, edx
    test    eax, eax
    js      .Lnib_loop
    mov     eax, r9d
    jmp     .Lnib_done
.Lnib_pow2:
    mov     rdi, rbx
    mov     esi, 31
    call    ss_lcg_next
    movsxd  rax, eax
    movsxd  rcx, r12d
    imul    rax, rcx
    sar     rax, 31
    jmp     .Lnib_done
.Lnib_bad:
    mov     eax, -1
.Lnib_done:
    add     rsp, 8
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# ss_lcg_next_long(rdi=state*) -> rax
# BitRandomSource.nextLong: upper=next(32); lower=next(32);
# ((long)upper << 32) + lower (lower int promoted sign-extended in Java).
# ---------------------------------------------------------------------------
.global ss_lcg_next_long
.type ss_lcg_next_long, @function
ss_lcg_next_long:
    push    rbx
    push    r12
    sub     rsp, 8
    mov     rbx, rdi
    mov     esi, 32
    call    ss_lcg_next
    mov     r12d, eax
    mov     rdi, rbx
    mov     esi, 32
    call    ss_lcg_next
    movsxd  rdx, eax                   # lower sign-extended
    movsxd  rcx, r12d                  # upper sign-extended
    shl     rcx, 32
    add     rcx, rdx
    mov     rax, rcx
    add     rsp, 8
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# ss_lcg_next_double(rdi=state*) -> xmm0
# upper=next(26); lower=next(27); ((long)upper<<27)+lower; * 1.110223E-16F
# ---------------------------------------------------------------------------
.global ss_lcg_next_double
.type ss_lcg_next_double, @function
ss_lcg_next_double:
    push    rbx
    push    r12
    sub     rsp, 8
    mov     rbx, rdi
    mov     esi, 26
    call    ss_lcg_next
    mov     r12d, eax
    mov     rdi, rbx
    mov     esi, 27
    call    ss_lcg_next
    movsxd  rax, eax
    movsxd  rcx, r12d
    shl     rcx, 27
    add     rax, rcx
    cvtsi2sd xmm0, rax
    mulsd   xmm0, qword ptr [rip + ss_double_unit]
    add     rsp, 8
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# ss_spread_eval(rdi=state*, esi=limit, edx=type) -> eax
# RandomSpreadType: LINEAR=nextInt(limit); TRIANGULAR=(nextInt+nextInt)/2.
# ---------------------------------------------------------------------------
.global ss_spread_eval
.type ss_spread_eval, @function
ss_spread_eval:
    push    rbx
    push    r12
    push    r13
    push    r14
    sub     rsp, 8
    mov     rbx, rdi
    mov     r12d, esi                  # limit
    mov     r13d, edx                  # type
    test    r12d, r12d
    jle     .Lspe_bad
    test    r13d, r13d
    jz      .Lspe_linear
    cmp     r13d, 1
    je      .Lspe_tri
    jmp     .Lspe_bad
.Lspe_linear:
    mov     rdi, rbx
    mov     esi, r12d
    call    ss_lcg_next_int_bound
    jmp     .Lspe_done
.Lspe_tri:
    mov     rdi, rbx
    mov     esi, r12d
    call    ss_lcg_next_int_bound
    mov     r14d, eax
    mov     rdi, rbx
    mov     esi, r12d
    call    ss_lcg_next_int_bound
    add     eax, r14d
    shr     eax, 1
    jmp     .Lspe_done
.Lspe_bad:
    mov     eax, -1
.Lspe_done:
    add     rsp, 8
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# ss_potential_chunk(seed, sourceX, sourceZ, spacing, separation, salt,
#                    [rsp+8] spread_type) -> rax=chunkX, rdx=chunkZ
# ---------------------------------------------------------------------------
.global ss_potential_chunk
.type ss_potential_chunk, @function
ss_potential_chunk:
    mov     r11d, dword ptr [rsp + 8]  # 7th arg spread_type
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 32
    # locals: [rsp+0] qword state, [rsp+8] spread_type, [rsp+12] salt,
    #         [rsp+16] gx, [rsp+20] gz
    mov     qword ptr [rsp], 0
    mov     dword ptr [rsp + 8], r11d
    mov     dword ptr [rsp + 12], r9d
    mov     rbx, rdi                   # seed
    mov     r12d, esi                  # sourceX
    mov     r13d, edx                  # sourceZ
    mov     r14d, ecx                  # spacing
    mov     r15d, r8d                  # separation
    # validate spacing/separation/type
    test    r14d, r14d
    jle     .Lspc_bad
    cmp     r14d, 4096
    ja      .Lspc_bad
    test    r15d, r15d
    js      .Lspc_bad
    cmp     r15d, 4096
    ja      .Lspc_bad
    cmp     r14d, r15d
    jle     .Lspc_bad
    cmp     dword ptr [rsp + 8], 1
    ja      .Lspc_bad
    # gx = floorDiv(sourceX, spacing); gz = floorDiv(sourceZ, spacing)
    mov     edi, r12d
    mov     esi, r14d
    call    ss_floor_div
    mov     dword ptr [rsp + 16], eax
    mov     edi, r13d
    mov     esi, r14d
    call    ss_floor_div
    mov     dword ptr [rsp + 20], eax
    # state = largeFeatureState(seed, gx, gz, salt)
    mov     rdi, rbx
    mov     esi, dword ptr [rsp + 16]
    mov     edx, dword ptr [rsp + 20]
    mov     ecx, dword ptr [rsp + 12]
    call    ss_large_feature_state
    mov     qword ptr [rsp], rax
    # limit = spacing - separation
    mov     r12d, r14d
    sub     r12d, r15d
    # spreadX
    lea     rdi, [rsp]
    mov     esi, r12d
    mov     edx, dword ptr [rsp + 8]
    call    ss_spread_eval
    mov     r15d, eax                  # reuse r15d = spreadX
    # spreadZ
    lea     rdi, [rsp]
    mov     esi, r12d
    mov     edx, dword ptr [rsp + 8]
    call    ss_spread_eval
    # chunkX = gx*spacing + spreadX; chunkZ = gz*spacing + spreadZ
    mov     r9d, dword ptr [rsp + 16]
    imul    r9d, r14d
    add     r9d, r15d
    mov     r10d, dword ptr [rsp + 20]
    imul    r10d, r14d
    add     r10d, eax
    movsxd  rax, r9d
    movsxd  rdx, r10d
    jmp     .Lspc_done
.Lspc_bad:
    mov     rax, -1
    mov     rdx, -1
.Lspc_done:
    add     rsp, 32
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# ss_is_placement_chunk(same 7 args) -> eax 1/0
# RandomSpreadStructurePlacement.isPlacementChunk: potential == (sourceX,sourceZ)
# ---------------------------------------------------------------------------
.global ss_is_placement_chunk
.type ss_is_placement_chunk, @function
ss_is_placement_chunk:
    mov     r11d, dword ptr [rsp + 8]
    push    rbx
    push    r12
    push    r13
    sub     rsp, 16
    mov     dword ptr [rsp], r11d      # 7th arg slot for callee
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    # validate placement parameters first: invalid must return 0 even when
    # the caller passes sourceX=sourceZ=-1 (which matches the error sentinel).
    test    ecx, ecx
    jle     .Lspi_no
    cmp     ecx, 4096
    ja      .Lspi_no
    test    r8d, r8d
    js      .Lspi_no
    cmp     r8d, 4096
    ja      .Lspi_no
    cmp     ecx, r8d
    jle     .Lspi_no
    cmp     dword ptr [rsp], 1
    ja      .Lspi_no
    # remaining arg registers still hold ecx/r8d/r9d and rdi/rsi/rdx unchanged
    call    ss_potential_chunk
    movsxd  rcx, r12d
    cmp     rax, rcx
    jne     .Lspi_no
    movsxd  rcx, r13d
    cmp     rdx, rcx
    jne     .Lspi_no
    mov     eax, 1
    jmp     .Lspi_done
.Lspi_no:
    xor     eax, eax
.Lspi_done:
    add     rsp, 16
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# ss_frequency_should_generate(rdi=seed, esi=method, edx=salt,
#                              ecx=sourceX, r8d=sourceZ, xmm0=prob float) -> eax 1/0
# ---------------------------------------------------------------------------
.global ss_frequency_should_generate
.type ss_frequency_should_generate, @function
ss_frequency_should_generate:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 32
    # [rsp+0] state qword, [rsp+8] prob float, [rsp+12] temp
    mov     rbx, rdi                   # seed
    mov     r12d, esi                  # method
    mov     r13d, edx                  # salt
    mov     r14d, ecx                  # sourceX
    mov     r15d, r8d                  # sourceZ
    movss   dword ptr [rsp + 8], xmm0
    cmp     r12d, 0
    je      .Lfsg_default
    cmp     r12d, 1
    je      .Lfsg_legacy1
    cmp     r12d, 2
    je      .Lfsg_legacy2
    cmp     r12d, 3
    je      .Lfsg_legacy3
    xor     eax, eax
    jmp     .Lfsg_done

.Lfsg_default:
    # probabilityReducer: setLargeFeatureWithSalt(seed, salt, sourceX, sourceZ)
    mov     rdi, rbx
    mov     esi, r13d
    mov     edx, r14d
    mov     ecx, r15d
    call    ss_large_feature_state
    mov     qword ptr [rsp], rax
    jmp     .Lfsg_float_cmp

.Lfsg_legacy2:
    # setLargeFeatureWithSalt(seed, sourceX, sourceZ, 10387320)
    mov     rdi, rbx
    mov     esi, r14d
    mov     edx, r15d
    mov     ecx, 10387320
    call    ss_large_feature_state
    mov     qword ptr [rsp], rax
    jmp     .Lfsg_float_cmp

.Lfsg_legacy1:
    # cx = sourceX >> 4; cz = sourceZ >> 4; seed2 = (long)(cx ^ (cz<<4)) ^ seed
    mov     eax, r14d
    sar     eax, 4
    mov     ecx, r15d
    sar     ecx, 4
    shl     ecx, 4
    xor     eax, ecx
    movsxd  rax, eax
    xor     rax, rbx
    mov     rdi, rax
    call    ss_lcg_seed
    mov     qword ptr [rsp], rax
    lea     rdi, [rsp]
    mov     esi, 32
    call    ss_lcg_next                 # random.nextInt()
    # bound = (int)(1.0F / probability)
    movss   xmm1, dword ptr [rip + ss_one_f]
    divss   xmm1, dword ptr [rsp + 8]
    cvttss2si esi, xmm1
    test    esi, esi
    jle     .Lfsg_false
    lea     rdi, [rsp]
    call    ss_lcg_next_int_bound
    test    eax, eax
    jz      .Lfsg_true
    jmp     .Lfsg_false

.Lfsg_legacy3:
    # setLargeFeatureSeed(seed, sourceX, sourceZ)
    mov     rdi, rbx
    call    ss_lcg_seed
    mov     qword ptr [rsp], rax
    lea     rdi, [rsp]
    call    ss_lcg_next_long
    mov     qword ptr [rsp + 24], rax  # xScale
    lea     rdi, [rsp]
    call    ss_lcg_next_long            # zScale
    movsxd  rcx, r14d
    imul    rcx, qword ptr [rsp + 24]   # sourceX * xScale
    movsxd  rdx, r15d
    imul    rdx, rax                    # sourceZ * zScale
    xor     rcx, rdx
    xor     rcx, rbx
    mov     rdi, rcx
    call    ss_lcg_seed
    mov     qword ptr [rsp], rax
    lea     rdi, [rsp]
    call    ss_lcg_next_double
    cvtss2sd xmm1, dword ptr [rsp + 8]
    comisd  xmm0, xmm1
    setb    al
    movzx   eax, al
    jmp     .Lfsg_done

.Lfsg_float_cmp:
    lea     rdi, [rsp]
    mov     esi, 24
    call    ss_lcg_next
    cvtsi2ss xmm0, eax
    mulss   xmm0, dword ptr [rip + ss_float_unit]
    comiss  xmm0, dword ptr [rsp + 8]
    setb    al
    movzx   eax, al
    jmp     .Lfsg_done
.Lfsg_true:
    mov     eax, 1
    jmp     .Lfsg_done
.Lfsg_false:
    xor     eax, eax
.Lfsg_done:
    add     rsp, 32
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
