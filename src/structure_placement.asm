.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 62 - Java 26.3 structure placement interactions + ConcentricRings.
# A handwritten pure x86-64 GAS Intel assembly, clean-room from local 26.3
# analysis sources:
#   AbstractSpreadingStructurePlacement.isStructureChunk / ExclusionZone,
#   ChunkGeneratorStructureState.hasStructureChunkInRange / generateRingPositions,
#   BiomeSource.findBiomeHorizontal, ConcentricRingsStructurePlacement.
#
# API:
#   sp_entry_index(rdi=entry*) -> eax index 0..20 or -1
#   sp_apply_additional_restrictions(rdi=entry*, rsi=seed, edx=sourceX,
#                                    ecx=sourceZ) -> eax 1/0
#   sp_exclusion_info(edi=set_index, rsi=out_other_index*, rdx=out_chunk_count*)
#                                    -> eax 1/0 (0 = no exclusion_zone)
#   sp_has_structure_chunk_in_range(rdi=entry*, rsi=seed, edx=sourceX,
#                                   ecx=sourceZ, r8d=range) -> eax 1/0
#   sp_is_structure_chunk(rdi=entry*, rsi=seed, edx=sourceX, ecx=sourceZ)
#                                    -> eax 1/0
#   sp_find_biome_horizontal(rdi=out_xy*, rsi=allowed_cb, rdx=ctx,
#                            rcx=rand_state*, r8d=originX, r9d=originY,
#                            [stack] originZ, searchRadius, skipSteps,
#                            findClosest) -> eax 1/0
#       allowed_cb(ctx, noiseX, noiseY, noiseZ) -> eax 1/0
#       out_xy = two dwords {blockX, blockZ}; exact BiomeSource scan order,
#       reservoir sampling and QuartPos conversions.
#   sp_ring_positions_generate(rdi=out_xy*, esi=max_out, rdx=seed, ecx=count,
#                              r8d=distance, r9d=spread, [stack] allowed_cb,
#                              [stack] ctx) -> rax=count or -1
#       out_xy = count pairs of dwords {chunkX, chunkZ}. allowed_cb may be 0
#       to model "no preferred biome found" (RNG fork still consumed).
#   sp_stronghold_rings_generate(rdi=seed, rsi=allowed_cb, rdx=ctx)
#                                    -> rax=count or -1 (strongholds cache)
#   sp_stronghold_rings_generate_gen(rdi=gen, rsi=seed) -> rax=count or -1
#   sp_stronghold_rings_count() -> eax cached count
#   sp_stronghold_rings_ready(rdi=seed) -> eax 1 if cache valid and seed matches
#   sp_stronghold_ring_at(edi=index, rsi=out_xy*) -> eax 1/0
#   sp_stronghold_rings_contains(edi=x, esi=z) -> eax 1/0
#   sp_stronghold_rings_reset() -> eax 0
#   sp_default_biome_allowed(rdi=gen, esi=noiseX, edx=noiseY, ecx=noiseZ)
#                                    -> eax 1/0 (biome id != 0 ocean)
# ---------------------------------------------------------------------------

.equ SS_TYPE, 8
.equ SS_SPACING, 12
.equ SS_SEPARATION, 16
.equ SS_SALT, 20
.equ SS_SPREAD, 24
.equ SS_FREQMETHOD, 28
.equ SS_FREQBITS, 44
.equ SS_RINGCOUNT, 52
.equ SS_SIZE, 72
.equ SP_MAX_RINGS, 128

.section .rodata
.align 8
sp_pi:             .double 3.14159265358979311599796346854
sp_two_pi:         .double 6.28318530717958623199592693709
sp_two:            .double 2.0
sp_half:           .double 0.5
sp_two_point_five: .double 2.5
.align 4
sp_one_f:          .float 1.0
sp_strongholds_id: .asciz "minecraft:strongholds"

.section .bss
.align 8
sp_ring_cache:       .zero SP_MAX_RINGS * 8
sp_ring_cache_seed:  .zero 8
sp_ring_cache_cb:    .zero 8
sp_ring_cache_ctx:   .zero 8
sp_ring_cache_count: .zero 4
sp_ring_cache_valid: .zero 4

.section .text

# ---------------------------------------------------------------------------
# sp_round_d_int: xmm0 double -> eax = (int)Math.round(x), matching JDK 25
# java.lang.Math.round(double) bit algorithm (Minecraft 26.3 java_version=25),
# not the older floor(x + 0.5) identity (differs at 0.49999999999999994).
# ---------------------------------------------------------------------------
.global sp_round_d_int
.type sp_round_d_int, @function
sp_round_d_int:
    movq    rax, xmm0                  # raw bits
    mov     rcx, rax
    movabs  rdx, 0x7FF0000000000000
    and     rcx, rdx
    shr     rcx, 52                    # exponent field
    mov     rdx, 1074
    sub     rdx, rcx                   # shift
    mov     r8, rdx
    and     r8, -64
    jnz     .Lsrd_fallback
    movabs  r8, 0x000FFFFFFFFFFFFF
    and     r8, rax
    movabs  r9, 0x0010000000000000
    or      r8, r9                     # significand
    test    rax, rax
    jns     .Lsrd_positive
    neg     r8
.Lsrd_positive:
    mov     rcx, rdx
    sar     r8, cl
    inc     r8
    sar     r8, 1
    mov     rax, r8
    ret
.Lsrd_fallback:
    cvttsd2si rax, xmm0
    ret

# ---------------------------------------------------------------------------
# sp_sin_d / sp_cos_d: xmm0 double -> xmm0 double (x87 fsin/fcos, 64-bit)
# ---------------------------------------------------------------------------
.global sp_sin_d
.type sp_sin_d, @function
sp_sin_d:
    sub     rsp, 16
    movsd   qword ptr [rsp], xmm0
    fld     qword ptr [rsp]
    fsin
    fstp    qword ptr [rsp]
    movsd   xmm0, qword ptr [rsp]
    add     rsp, 16
    ret

.global sp_cos_d
.type sp_cos_d, @function
sp_cos_d:
    sub     rsp, 16
    movsd   qword ptr [rsp], xmm0
    fld     qword ptr [rsp]
    fcos
    fstp    qword ptr [rsp]
    movsd   xmm0, qword ptr [rsp]
    add     rsp, 16
    ret

# ---------------------------------------------------------------------------
# sp_entry_index(rdi=entry*) -> eax index 0..20 or -1
# ---------------------------------------------------------------------------
.global sp_entry_index
.type sp_entry_index, @function
sp_entry_index:
    push    rbx
    push    r12
    push    r13
    mov     r12, rdi
    call    ss_count
    mov     r13d, eax
    xor     ebx, ebx
.Lspei_loop:
    cmp     ebx, r13d
    jae     .Lspei_bad
    mov     edi, ebx
    call    ss_entry
    cmp     rax, r12
    je      .Lspei_found
    inc     ebx
    jmp     .Lspei_loop
.Lspei_found:
    mov     eax, ebx
    jmp     .Lspei_done
.Lspei_bad:
    mov     eax, -1
.Lspei_done:
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# sp_apply_additional_restrictions(rdi=entry*, rsi=seed, edx=sourceX,
#                                  ecx=sourceZ) -> eax 1/0
# AbstractSpreadingStructurePlacement.applyAdditionalChunkRestrictions:
#   return !(frequency < 1.0F) || method.shouldGenerate(...)
# ---------------------------------------------------------------------------
.global sp_apply_additional_restrictions
.type sp_apply_additional_restrictions, @function
sp_apply_additional_restrictions:
    test    rdi, rdi
    jz      .Lspaar_bad
    movss   xmm0, dword ptr [rdi + SS_FREQBITS]
    comiss  xmm0, dword ptr [rip + sp_one_f]
    jb      .Lspaar_reduce
    mov     eax, 1
    ret
.Lspaar_reduce:
    mov     r10, rdi
    mov     rax, rsi
    mov     r8d, ecx                   # sourceZ
    mov     ecx, edx                   # sourceX
    mov     edx, dword ptr [r10 + SS_SALT]
    mov     esi, dword ptr [r10 + SS_FREQMETHOD]
    mov     rdi, rax                   # seed
    movss   xmm0, dword ptr [r10 + SS_FREQBITS]
    jmp     ss_frequency_should_generate
.Lspaar_bad:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
# sp_exclusion_info(edi=set_index, rsi=out_other*, rdx=out_count*) -> eax 1/0
# Reads B2 fallback arrays emitted beside ss_table by gen_structure_set_data.py.
# ---------------------------------------------------------------------------
.global sp_exclusion_info
.type sp_exclusion_info, @function
sp_exclusion_info:
    push    rbx
    push    r12
    push    r13
    mov     ebx, edi
    mov     r12, rsi
    mov     r13, rdx
    test    ebx, ebx
    js      .Lspxi_bad
    call    ss_count
    cmp     ebx, eax
    jae     .Lspxi_bad
    movsxd  rcx, ebx
    lea     rax, [rip + ss_exclusion_other]
    mov     eax, dword ptr [rax + rcx * 4]
    test    eax, eax
    js      .Lspxi_bad
    test    r12, r12
    jz      .Lspxi_no_other
    mov     dword ptr [r12], eax
.Lspxi_no_other:
    lea     rax, [rip + ss_exclusion_count]
    mov     edx, dword ptr [rax + rcx * 4]
    test    r13, r13
    jz      .Lspxi_no_count
    mov     dword ptr [r13], edx
.Lspxi_no_count:
    mov     eax, 1
    jmp     .Lspxi_done
.Lspxi_bad:
    xor     eax, eax
.Lspxi_done:
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# sp_has_structure_chunk_in_range(rdi=entry*, rsi=seed, edx=sourceX,
#                                 ecx=sourceZ, r8d=range) -> eax 1/0
# Exact ChunkGeneratorStructureState.hasStructureChunkInRange: square scan
# sourceX-range..sourceX+range x sourceZ-range..sourceZ+range.
# ---------------------------------------------------------------------------
.global sp_has_structure_chunk_in_range
.type sp_has_structure_chunk_in_range, @function
sp_has_structure_chunk_in_range:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 32
    test    rdi, rdi
    jz      .Lsph_no
    mov     r12, rdi                   # entry
    mov     r13, rsi                   # seed
    mov     eax, edx
    sub     eax, r8d
    mov     ebx, eax                   # testX = sourceX-range
    mov     r14d, edx
    add     r14d, r8d                  # endX = sourceX+range
    mov     eax, ecx
    sub     eax, r8d
    mov     dword ptr [rsp + 24], eax  # startZ
    mov     r15d, ecx
    add     r15d, r8d                  # endZ
.Lsph_x:
    cmp     ebx, r14d
    jg      .Lsph_no
    mov     eax, dword ptr [rsp + 24]
    mov     dword ptr [rsp + 20], eax  # testZ = startZ
.Lsph_z:
    mov     eax, dword ptr [rsp + 20]
    cmp     eax, r15d
    jg      .Lsph_x_next
    mov     rdi, r12
    mov     rsi, r13
    mov     edx, ebx
    mov     ecx, eax
    call    sp_is_structure_chunk
    test    eax, eax
    jnz     .Lsph_yes
    inc     dword ptr [rsp + 20]
    jmp     .Lsph_z
.Lsph_x_next:
    inc     ebx
    jmp     .Lsph_x
.Lsph_yes:
    mov     eax, 1
    jmp     .Lsph_done
.Lsph_no:
    xor     eax, eax
.Lsph_done:
    add     rsp, 32
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# sp_exclusion_allowed(rdi=entry*, rsi=seed, edx=sourceX, ecx=sourceZ)
#   -> eax 1 if no exclusion zone OR other set not in range, 0 if forbidden.
# ---------------------------------------------------------------------------
.global sp_exclusion_allowed
.type sp_exclusion_allowed, @function
sp_exclusion_allowed:
    push    rbx
    push    r12
    push    r13
    push    r14
    sub     rsp, 24
    test    rdi, rdi
    jz      .Lspex_allow
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13d, edx
    mov     r14d, ecx
    mov     rdi, rbx
    call    sp_entry_index
    test    eax, eax
    js      .Lspex_allow
    mov     edi, eax
    lea     rsi, [rsp]
    lea     rdx, [rsp + 4]
    call    sp_exclusion_info
    test    eax, eax
    jz      .Lspex_allow
    mov     edi, dword ptr [rsp]
    call    ss_entry
    test    rax, rax
    jz      .Lspex_allow
    mov     rdi, rax
    mov     rsi, r12
    mov     edx, r13d
    mov     ecx, r14d
    mov     r8d, dword ptr [rsp + 4]
    call    sp_has_structure_chunk_in_range
    test    eax, eax
    jnz     .Lspex_forbid
.Lspex_allow:
    mov     eax, 1
    jmp     .Lspex_done
.Lspex_forbid:
    xor     eax, eax
.Lspex_done:
    add     rsp, 24
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# sp_is_structure_chunk(rdi=entry*, rsi=seed, edx=sourceX, ecx=sourceZ)
#   -> eax 1/0
# AbstractSpreadingStructurePlacement.isStructureChunk:
#   isPlacementChunk && applyAdditionalChunkRestrictions
#     && applyInteractionsWithOtherStructures
# For concentric_rings the caller must first generate the strongholds cache
# (sp_stronghold_rings_generate / _gen) with the same ring seed.
# ---------------------------------------------------------------------------
.global sp_is_structure_chunk
.type sp_is_structure_chunk, @function
sp_is_structure_chunk:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 32
    test    rdi, rdi
    jz      .Lspis_no
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13d, edx
    mov     r14d, ecx
    mov     eax, dword ptr [rbx + SS_TYPE]
    test    eax, eax
    jz      .Lspis_random
    cmp     eax, 1
    jne     .Lspis_no
    # concentric_rings: ring cache membership with seed check
    cmp     dword ptr [rip + sp_ring_cache_valid], 0
    je      .Lspis_no
    mov     rax, qword ptr [rip + sp_ring_cache_seed]
    cmp     rax, r12
    jne     .Lspis_no
    mov     edi, r13d
    mov     esi, r14d
    call    sp_stronghold_rings_contains
    test    eax, eax
    jz      .Lspis_no
    jmp     .Lspis_restrictions
.Lspis_random:
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, r14d
    mov     ecx, dword ptr [rbx + SS_SPACING]
    mov     r8d, dword ptr [rbx + SS_SEPARATION]
    mov     r9d, dword ptr [rbx + SS_SALT]
    mov     eax, dword ptr [rbx + SS_SPREAD]
    mov     dword ptr [rsp], eax
    call    ss_is_placement_chunk
    test    eax, eax
    jz      .Lspis_no
.Lspis_restrictions:
    mov     rdi, rbx
    mov     rsi, r12
    mov     edx, r13d
    mov     ecx, r14d
    call    sp_apply_additional_restrictions
    test    eax, eax
    jz      .Lspis_no
    mov     rdi, rbx
    mov     rsi, r12
    mov     edx, r13d
    mov     ecx, r14d
    call    sp_exclusion_allowed
    test    eax, eax
    jz      .Lspis_no
    mov     eax, 1
    jmp     .Lspis_done
.Lspis_no:
    xor     eax, eax
.Lspis_done:
    add     rsp, 32
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# sp_find_biome_horizontal(rdi=out_xy*, rsi=allowed_cb, rdx=ctx,
#                          rcx=rand_state*, r8d=originX, r9d=originY,
#                          [rbp+16] originZ, [rbp+20] searchRadius,
#                          [rbp+24] skipSteps, [rbp+28] findClosest) -> eax 1/0
# Exact BiomeSource.findBiomeHorizontal with production debug flags false.
# ---------------------------------------------------------------------------
.global sp_find_biome_horizontal
.type sp_find_biome_horizontal, @function
sp_find_biome_horizontal:
    push    rbp
    mov     rbp, rsp
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 72
    test    rdi, rdi
    jz      .Lfbh_notfound
    test    rsi, rsi
    jz      .Lfbh_notfound
    test    rcx, rcx
    jz      .Lfbh_notfound
    mov     qword ptr [rsp + 0], rdi    # out_xy
    mov     rbx, rsi                   # allowed_cb
    mov     r12, rdx                   # ctx
    mov     r13, rcx                   # rand_state*
    mov     eax, r8d
    sar     eax, 2
    mov     dword ptr [rsp + 8], eax   # noiseCenterX
    mov     eax, r9d
    sar     eax, 2
    mov     dword ptr [rsp + 20], eax  # noiseY
    mov     eax, dword ptr [rbp + 16]
    sar     eax, 2
    mov     dword ptr [rsp + 12], eax  # noiseCenterZ
    mov     eax, dword ptr [rbp + 20]
    sar     eax, 2
    mov     dword ptr [rsp + 16], eax  # noiseRadius
    mov     eax, dword ptr [rbp + 24]
    mov     dword ptr [rsp + 28], eax  # skipSteps
    test    eax, eax
    jle     .Lfbh_notfound
    mov     eax, dword ptr [rbp + 28]
    test    eax, eax
    setne   al
    movzx   eax, al
    mov     dword ptr [rsp + 32], eax  # findClosest
    xor     eax, eax
    mov     dword ptr [rsp + 36], eax  # resultX
    mov     dword ptr [rsp + 40], eax  # resultZ
    mov     dword ptr [rsp + 44], eax  # found
    mov     dword ptr [rsp + 48], eax  # resultFlag
    mov     dword ptr [rsp + 52], eax  # zEdge
    mov     eax, dword ptr [rsp + 16]
    cmp     dword ptr [rsp + 32], 0
    je      .Lfbh_start_set
    xor     eax, eax
.Lfbh_start_set:
    mov     dword ptr [rsp + 24], eax  # currentRadius
.Lfbh_radius:
    mov     eax, dword ptr [rsp + 24]
    mov     ecx, dword ptr [rsp + 16]
    cmp     eax, ecx
    jg      .Lfbh_write
    mov     r14d, eax
    neg     r14d                       # z = -currentRadius
.Lfbh_z:
    mov     ecx, dword ptr [rsp + 24]
    cmp     r14d, ecx
    jg      .Lfbh_radius_next
    mov     eax, r14d
    cdq
    xor     eax, edx
    sub     eax, edx
    cmp     eax, ecx
    sete    al
    movzx   eax, al
    mov     dword ptr [rsp + 52], eax  # zEdge
    mov     r15d, ecx
    neg     r15d                       # x = -currentRadius
.Lfbh_x:
    mov     ecx, dword ptr [rsp + 24]
    cmp     r15d, ecx
    jg      .Lfbh_z_next
    cmp     dword ptr [rsp + 32], 0
    je      .Lfbh_sample
    mov     eax, r15d
    cdq
    xor     eax, edx
    sub     eax, edx
    cmp     eax, ecx
    je      .Lfbh_sample
    cmp     dword ptr [rsp + 52], 0
    je      .Lfbh_x_next
.Lfbh_sample:
    mov     eax, dword ptr [rsp + 8]
    add     eax, r15d
    mov     dword ptr [rsp + 56], eax  # noiseX
    mov     eax, dword ptr [rsp + 12]
    add     eax, r14d
    mov     dword ptr [rsp + 60], eax  # noiseZ
    mov     rdi, r12
    mov     esi, dword ptr [rsp + 56]
    mov     edx, dword ptr [rsp + 20]
    mov     ecx, dword ptr [rsp + 60]
    call    rbx
    test    eax, eax
    jz      .Lfbh_x_next
    cmp     dword ptr [rsp + 48], 0
    je      .Lfbh_take
    mov     rdi, r13
    mov     esi, dword ptr [rsp + 44]
    inc     esi
    call    ss_lcg_next_int_bound
    test    eax, eax
    jnz     .Lfbh_found_inc
.Lfbh_take:
    mov     eax, dword ptr [rsp + 56]
    shl     eax, 2
    mov     dword ptr [rsp + 36], eax
    mov     eax, dword ptr [rsp + 60]
    shl     eax, 2
    mov     dword ptr [rsp + 40], eax
    mov     dword ptr [rsp + 48], 1
    cmp     dword ptr [rsp + 32], 0
    je      .Lfbh_found_inc
    mov     rax, qword ptr [rsp + 0]
    mov     ecx, dword ptr [rsp + 36]
    mov     dword ptr [rax], ecx
    mov     ecx, dword ptr [rsp + 40]
    mov     dword ptr [rax + 4], ecx
    mov     eax, 1
    jmp     .Lfbh_pop
.Lfbh_found_inc:
    inc     dword ptr [rsp + 44]
.Lfbh_x_next:
    mov     eax, dword ptr [rsp + 28]
    add     r15d, eax
    jmp     .Lfbh_x
.Lfbh_z_next:
    mov     eax, dword ptr [rsp + 28]
    add     r14d, eax
    jmp     .Lfbh_z
.Lfbh_radius_next:
    mov     eax, dword ptr [rsp + 28]
    add     dword ptr [rsp + 24], eax
    jmp     .Lfbh_radius
.Lfbh_write:
    cmp     dword ptr [rsp + 48], 0
    je      .Lfbh_notfound
    mov     rax, qword ptr [rsp + 0]
    mov     ecx, dword ptr [rsp + 36]
    mov     dword ptr [rax], ecx
    mov     ecx, dword ptr [rsp + 40]
    mov     dword ptr [rax + 4], ecx
    mov     eax, 1
    jmp     .Lfbh_pop
.Lfbh_notfound:
    xor     eax, eax
.Lfbh_pop:
    add     rsp, 72
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    pop     rbp
    ret

# ---------------------------------------------------------------------------
# sp_ring_positions_generate(rdi=out_xy*, esi=max_out, rdx=seed, ecx=count,
#                            r8d=distance, r9d=spread,
#                            [rbp+16] allowed_cb, [rbp+24] ctx) -> rax=count/-1
# Exact ChunkGeneratorStructureState.generateRingPositions schedule.
# ---------------------------------------------------------------------------
.global sp_ring_positions_generate
.type sp_ring_positions_generate, @function
sp_ring_positions_generate:
    push    rbp
    mov     rbp, rsp
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 88
    test    rdi, rdi
    jz      .Lrp_invalid
    test    esi, esi
    jle     .Lrp_invalid
    test    ecx, ecx
    js      .Lrp_invalid
    jz      .Lrp_zero
    cmp     ecx, 4095
    ja      .Lrp_invalid
    cmp     ecx, esi
    ja      .Lrp_invalid
    cmp     r8d, 1023
    ja      .Lrp_invalid
    cmp     r9d, 1023
    ja      .Lrp_invalid
    test    r9d, r9d
    jle     .Lrp_invalid
    mov     rbx, rdi
    mov     r12, qword ptr [rbp + 16]  # allowed_cb (may be 0)
    mov     r13, qword ptr [rbp + 24]  # ctx
    mov     dword ptr [rbp - 80], esi
    mov     dword ptr [rbp - 64], ecx
    mov     dword ptr [rbp - 68], r8d
    mov     dword ptr [rbp - 72], r9d
    mov     rdi, rdx
    call    ss_lcg_seed
    mov     qword ptr [rbp - 48], rax
    mov     dword ptr [rbp - 76], 0
    xor     r15d, r15d                 # circle
    xor     r14d, r14d                 # i
    lea     rdi, [rbp - 48]
    call    ss_lcg_next_double
    mulsd   xmm0, qword ptr [rip + sp_pi]
    mulsd   xmm0, qword ptr [rip + sp_two]
    movsd   qword ptr [rbp - 96], xmm0
.Lrp_loop:
    cmp     r14d, dword ptr [rbp - 64]
    jge     .Lrp_done
    # base int = 4*distance + distance*circle*6
    mov     eax, dword ptr [rbp - 68]
    mov     ecx, eax
    shl     eax, 2
    imul    ecx, r15d
    imul    ecx, 6
    add     eax, ecx
    cvtsi2sd xmm1, eax
    lea     rdi, [rbp - 48]
    call    ss_lcg_next_double
    subsd   xmm0, qword ptr [rip + sp_half]
    mov     eax, dword ptr [rbp - 68]
    cvtsi2sd xmm2, eax
    mulsd   xmm2, qword ptr [rip + sp_two_point_five]
    mulsd   xmm0, xmm2
    addsd   xmm1, xmm0
    movsd   qword ptr [rbp - 104], xmm1
    # initialX = round(cos(angle) * dist)
    movsd   xmm0, qword ptr [rbp - 96]
    call    sp_cos_d
    mulsd   xmm0, qword ptr [rbp - 104]
    call    sp_round_d_int
    mov     dword ptr [rbp - 84], eax
    # initialZ = round(sin(angle) * dist)
    movsd   xmm0, qword ptr [rbp - 96]
    call    sp_sin_d
    mulsd   xmm0, qword ptr [rbp - 104]
    call    sp_round_d_int
    mov     dword ptr [rbp - 88], eax
    # biomeSearchGenerator = random.fork() (always consumes nextLong)
    lea     rdi, [rbp - 48]
    call    ss_lcg_next_long
    mov     rdi, rax
    call    ss_lcg_seed
    mov     qword ptr [rbp - 56], rax
    test    r12, r12
    jz      .Lrp_fallback
    mov     eax, dword ptr [rbp - 84]
    shl     eax, 4
    add     eax, 8                     # originX = sectionToBlockCoord(x, 8)
    mov     ecx, dword ptr [rbp - 88]
    shl     ecx, 4
    add     ecx, 8                     # originZ
    sub     rsp, 32
    mov     dword ptr [rsp], ecx
    mov     dword ptr [rsp + 4], 112
    mov     dword ptr [rsp + 8], 1
    mov     dword ptr [rsp + 12], 0
    lea     rdi, [rbp - 120]
    mov     rsi, r12
    mov     rdx, r13
    lea     rcx, [rbp - 56]
    mov     r8d, eax
    xor     r9d, r9d
    call    sp_find_biome_horizontal
    add     rsp, 32
    test    eax, eax
    jz      .Lrp_fallback
    mov     eax, dword ptr [rbp - 120]
    sar     eax, 4
    mov     edx, dword ptr [rbp - 116]
    sar     edx, 4
    jmp     .Lrp_store
.Lrp_fallback:
    mov     eax, dword ptr [rbp - 84]
    mov     edx, dword ptr [rbp - 88]
.Lrp_store:
    mov     ecx, r14d
    movsxd  rcx, ecx
    mov     dword ptr [rbx + rcx * 8], eax
    mov     dword ptr [rbx + rcx * 8 + 4], edx
    # angle += (Math.PI * 2) / spread
    mov     eax, dword ptr [rbp - 72]
    cvtsi2sd xmm0, eax
    movsd   xmm1, qword ptr [rip + sp_two_pi]
    divsd   xmm1, xmm0
    addsd   xmm1, qword ptr [rbp - 96]
    movsd   qword ptr [rbp - 96], xmm1
    # if (++positionInCircle == spread)
    inc     dword ptr [rbp - 76]
    mov     eax, dword ptr [rbp - 76]
    cmp     eax, dword ptr [rbp - 72]
    jne     .Lrp_loop_next
    inc     r15d                       # circle++
    mov     dword ptr [rbp - 76], 0
    # spread += 2 * spread / (circle + 1)
    mov     eax, dword ptr [rbp - 72]
    imul    eax, eax, 2
    mov     ecx, r15d
    inc     ecx
    cdq
    idiv    ecx
    add     eax, dword ptr [rbp - 72]
    mov     ecx, dword ptr [rbp - 64]
    sub     ecx, r14d                  # count - i
    cmp     eax, ecx
    jle     .Lrp_spread_min
    mov     eax, ecx
.Lrp_spread_min:
    mov     dword ptr [rbp - 72], eax
    # angle += random.nextDouble() * Math.PI * 2.0
    lea     rdi, [rbp - 48]
    call    ss_lcg_next_double
    mulsd   xmm0, qword ptr [rip + sp_pi]
    mulsd   xmm0, qword ptr [rip + sp_two]
    addsd   xmm0, qword ptr [rbp - 96]
    movsd   qword ptr [rbp - 96], xmm0
.Lrp_loop_next:
    inc     r14d
    jmp     .Lrp_loop
.Lrp_done:
    mov     eax, dword ptr [rbp - 64]
    jmp     .Lrp_ret
.Lrp_zero:
    xor     eax, eax
    jmp     .Lrp_ret
.Lrp_invalid:
    mov     rax, -1
.Lrp_ret:
    add     rsp, 88
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    pop     rbp
    ret

# ---------------------------------------------------------------------------
# sp_stronghold_rings_generate(rdi=seed, rsi=allowed_cb, rdx=ctx)
#   -> eax=count or -1. Generates and caches strongholds ring positions.
# ---------------------------------------------------------------------------
.global sp_stronghold_rings_generate
.type sp_stronghold_rings_generate, @function
sp_stronghold_rings_generate:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 32
    mov     r12, rdi                   # seed
    mov     r13, rsi                   # allowed_cb
    mov     r14, rdx                   # ctx
    lea     rdi, [rip + sp_strongholds_id]
    call    ss_find
    test    rax, rax
    jz      .Lsrg_bad
    cmp     dword ptr [rax + SS_TYPE], 1
    jne     .Lsrg_bad
    mov     ebx, dword ptr [rax + SS_RINGCOUNT]
    test    ebx, ebx
    jle     .Lsrg_bad
    cmp     ebx, SP_MAX_RINGS
    ja      .Lsrg_bad
    mov     r15d, dword ptr [rax + SS_SPACING]   # distance
    mov     edx, dword ptr [rax + SS_SEPARATION] # spread
    # stack args for sp_ring_positions_generate
    sub     rsp, 16
    mov     qword ptr [rsp], r13
    mov     qword ptr [rsp + 8], r14
    lea     rdi, [rip + sp_ring_cache]
    mov     esi, SP_MAX_RINGS
    mov     ecx, ebx
    mov     r8d, r15d
    # rdx currently spread -> need seed in rdx, spread in r9d
    mov     r9d, edx
    mov     rdx, r12
    call    sp_ring_positions_generate
    add     rsp, 16
    test    rax, rax
    js      .Lsrg_bad
    mov     dword ptr [rip + sp_ring_cache_count], eax
    mov     qword ptr [rip + sp_ring_cache_seed], r12
    mov     qword ptr [rip + sp_ring_cache_cb], r13
    mov     qword ptr [rip + sp_ring_cache_ctx], r14
    mov     dword ptr [rip + sp_ring_cache_valid], 1
    jmp     .Lsrg_done
.Lsrg_bad:
    mov     rax, -1
.Lsrg_done:
    add     rsp, 32
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# sp_default_biome_allowed(rdi=gen, esi=noiseX, edx=noiseY, ecx=noiseZ)
#   -> eax 1/0. In the simplified 4-biome generator ids 1 plains, 2 desert,
#   3 snowy are all in #minecraft:stronghold_biased_to; 0 ocean is not.
# ---------------------------------------------------------------------------
.global sp_default_biome_allowed
.type sp_default_biome_allowed, @function
sp_default_biome_allowed:
    test    rdi, rdi
    jz      .Lsdba_bad
    mov     r8, rdi
    mov     eax, esi
    shl     eax, 2                     # QuartPos.toBlock(noiseX)
    mov     r9d, ecx
    shl     r9d, 2                     # QuartPos.toBlock(noiseZ)
    mov     rdi, r8
    mov     esi, eax
    mov     edx, r9d
    sub     rsp, 8
    call    gen_biome_id_at
    add     rsp, 8
    test    eax, eax
    setne   al
    movzx   eax, al
    ret
.Lsdba_bad:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
# sp_stronghold_rings_generate_gen(rdi=gen, rsi=seed) -> eax=count or -1
# ---------------------------------------------------------------------------
.global sp_stronghold_rings_generate_gen
.type sp_stronghold_rings_generate_gen, @function
sp_stronghold_rings_generate_gen:
    mov     rdx, rdi                   # ctx = gen
    mov     rdi, rsi                   # seed
    lea     rsi, [rip + sp_default_biome_allowed]
    jmp     sp_stronghold_rings_generate

# ---------------------------------------------------------------------------
# sp_stronghold_rings_count() -> eax cached count (0 if not generated)
# ---------------------------------------------------------------------------
.global sp_stronghold_rings_count
.type sp_stronghold_rings_count, @function
sp_stronghold_rings_count:
    xor     eax, eax
    cmp     dword ptr [rip + sp_ring_cache_valid], 0
    je      .Lsrc_ret
    mov     eax, dword ptr [rip + sp_ring_cache_count]
.Lsrc_ret:
    ret

# ---------------------------------------------------------------------------
# sp_stronghold_ring_at(edi=index, rsi=out_xy*) -> eax 1/0
# ---------------------------------------------------------------------------
.global sp_stronghold_ring_at
.type sp_stronghold_ring_at, @function
sp_stronghold_ring_at:
    test    rsi, rsi
    jz      .Lsra_bad
    test    edi, edi
    js      .Lsra_bad
    cmp     dword ptr [rip + sp_ring_cache_valid], 0
    je      .Lsra_bad
    cmp     edi, dword ptr [rip + sp_ring_cache_count]
    jae     .Lsra_bad
    movsxd  rcx, edi
    lea     rax, [rip + sp_ring_cache]
    mov     edx, dword ptr [rax + rcx * 8]
    mov     dword ptr [rsi], edx
    mov     edx, dword ptr [rax + rcx * 8 + 4]
    mov     dword ptr [rsi + 4], edx
    mov     eax, 1
    ret
.Lsra_bad:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
# sp_stronghold_rings_contains(edi=x, esi=z) -> eax 1/0
# ---------------------------------------------------------------------------
.global sp_stronghold_rings_contains
.type sp_stronghold_rings_contains, @function
sp_stronghold_rings_contains:
    xor     eax, eax
    cmp     dword ptr [rip + sp_ring_cache_valid], 0
    je      .Lsrcs_ret
    mov     ecx, dword ptr [rip + sp_ring_cache_count]
    lea     r8, [rip + sp_ring_cache]
    xor     r9d, r9d
.Lsrcs_loop:
    cmp     r9d, ecx
    jae     .Lsrcs_ret
    cmp     dword ptr [r8 + r9 * 8], edi
    jne     .Lsrcs_next
    cmp     dword ptr [r8 + r9 * 8 + 4], esi
    jne     .Lsrcs_next
    mov     eax, 1
    ret
.Lsrcs_next:
    inc     r9d
    jmp     .Lsrcs_loop
.Lsrcs_ret:
    ret

# ---------------------------------------------------------------------------
# sp_stronghold_rings_ready(rdi=seed) -> eax 1/0 (Slice 63 helper)
# True only when the static stronghold cache is valid and was built for seed.
# ---------------------------------------------------------------------------
.global sp_stronghold_rings_ready
.type sp_stronghold_rings_ready, @function
sp_stronghold_rings_ready:
    xor     eax, eax
    cmp     dword ptr [rip + sp_ring_cache_valid], 0
    je      .Lsrr_ret
    cmp     qword ptr [rip + sp_ring_cache_seed], rdi
    sete    al
    movzx   eax, al
.Lsrr_ret:
    ret

# ---------------------------------------------------------------------------
# sp_stronghold_rings_reset() -> eax 0
# ---------------------------------------------------------------------------
.global sp_stronghold_rings_reset
.type sp_stronghold_rings_reset, @function
sp_stronghold_rings_reset:
    mov     dword ptr [rip + sp_ring_cache_valid], 0
    mov     dword ptr [rip + sp_ring_cache_count], 0
    mov     qword ptr [rip + sp_ring_cache_seed], 0
    mov     qword ptr [rip + sp_ring_cache_cb], 0
    mov     qword ptr [rip + sp_ring_cache_ctx], 0
    xor     eax, eax
    ret

.section .note.GNU-stack,"",@progbits
