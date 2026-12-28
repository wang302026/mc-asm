.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 9 - intra-chunk light propagation (block light emitter flood + sky
# light top-down flood), clean-room fixed-point sweep implementation.
#
# The engine works on one ChunkLight at a time (16 x 384 x 16 cells, no
# cross-chunk borders yet). Propagation is monotone max-relaxation:
#   block light : neighbor >= v - 1 (6 directions, no attenuation vertically)
#   sky light   : downward neighbor >= v (no attenuation), all other
#                 directions >= v - 1
# Repeated full sweeps run until a sweep makes no change, which is equivalent
# to the BFS result and needs no large queue allocation.
#
# Emitter entry layout (16 bytes, u32 fields):
#   +0 x (0..15), +4 y (-64..319), +8 z (0..15), +12 level (1..15, clamped)
#
# ABI:
#   light_engine_propagate_block(rdi=cl, rsi=emitters, edx=count) -> rax 1/-1
#   light_engine_propagate_sky(rdi=cl) -> rax 1/-1
#   light_engine_propagate_all(rdi=cl, rsi=emitters, edx=count) -> rax 1/-1
#   light_engine_count_block_lit(rdi=cl) -> eax cells with block light > 0
#   light_engine_count_sky_lit(rdi=cl) -> eax cells with sky light > 0
# ---------------------------------------------------------------------------

.section .text

# internal: rdi=cl, esi=sec, edx=idx, ecx=level -> eax 1 raised, 0 unchanged
.type le_try_set_block, @function
le_try_set_block:
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14d, ecx
    test    r14d, r14d
    jle     .Lletsb_no
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    call    chunk_light_get_block
    cmp     eax, r14d
    jge     .Lletsb_no
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     ecx, r14d
    call    chunk_light_set_block
    jmp     .Lletsb_ret
.Lletsb_no:
    xor     eax, eax
.Lletsb_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# internal: rdi=cl, esi=sec, edx=idx, ecx=level -> eax 1 raised, 0 unchanged
.type le_try_set_sky, @function
le_try_set_sky:
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14d, ecx
    test    r14d, r14d
    jle     .Lletss_no
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    call    chunk_light_get_sky
    cmp     eax, r14d
    jge     .Lletss_no
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     ecx, r14d
    call    chunk_light_set_sky
    jmp     .Lletss_ret
.Lletss_no:
    xor     eax, eax
.Lletss_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global light_engine_propagate_block
.type light_engine_propagate_block, @function
light_engine_propagate_block:
    # rdi=cl, rsi=emitters, edx=count
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 16
    test    rdi, rdi
    jz      .Llepb_bad
    test    edx, edx
    js      .Llepb_bad
    test    edx, edx
    jz      .Llepb_args_ok
    test    rsi, rsi
    jz      .Llepb_bad
.Llepb_args_ok:
    mov     rbx, rdi                # cl
    mov     r12, rsi                # emitters
    mov     r13d, edx               # count
    # ---- seed emitters ----
    xor     r15d, r15d
.Llepb_seed:
    cmp     r15d, r13d
    jae     .Llepb_sweep
    mov     eax, r15d
    shl     rax, 4
    add     rax, r12                # entry ptr
    cmp     dword ptr [rax], 15
    ja      .Llepb_seed_next
    cmp     dword ptr [rax + 8], 15
    ja      .Llepb_seed_next
    mov     ecx, dword ptr [rax + 4]
    add     ecx, 64
    cmp     ecx, 384
    jae     .Llepb_seed_next
    mov     ebp, dword ptr [rax + 12]
    test    ebp, ebp
    jle     .Llepb_seed_next
    cmp     ebp, 15
    jle     .Llepb_seed_lv_ok
    mov     ebp, 15
.Llepb_seed_lv_ok:
    mov     rdi, rbx
    mov     esi, dword ptr [rax]
    mov     edx, dword ptr [rax + 4]
    mov     ecx, dword ptr [rax + 8]
    call    chunk_light_get_block_xyz
    cmp     eax, ebp
    jge     .Llepb_seed_next
    mov     eax, r15d
    shl     rax, 4
    add     rax, r12
    mov     rdi, rbx
    mov     esi, dword ptr [rax]
    mov     edx, dword ptr [rax + 4]
    mov     ecx, dword ptr [rax + 8]
    mov     r8d, ebp
    call    chunk_light_set_block_xyz
.Llepb_seed_next:
    inc     r15d
    jmp     .Llepb_seed

    # ---- fixed-point sweeps ----
.Llepb_sweep:
    xor     r14d, r14d              # changed flag
    xor     r15d, r15d              # section
.Llepb_sec:
    cmp     r15d, 24
    jae     .Llepb_sweep_end
    xor     ebp, ebp                # idx
.Llepb_idx:
    cmp     ebp, 4096
    jae     .Llepb_sec_next
    mov     rdi, rbx
    mov     esi, r15d
    mov     edx, ebp
    call    chunk_light_get_block
    cmp     eax, 1
    jle     .Llepb_idx_next
    mov     dword ptr [rsp], eax    # v
    dec     eax
    mov     dword ptr [rsp + 4], eax  # v-1
    mov     eax, ebp
    shr     eax, 8                  # localY
    mov     dword ptr [rsp + 8], eax
    mov     eax, ebp
    and     eax, 15                 # x
    mov     dword ptr [rsp + 12], eax

    # X-
    cmp     dword ptr [rsp + 12], 0
    je      .Llepb_xp
    mov     rdi, rbx
    mov     esi, r15d
    mov     edx, ebp
    dec     edx
    mov     ecx, dword ptr [rsp + 4]
    call    le_try_set_block
    or      r14d, eax
.Llepb_xp:
    cmp     dword ptr [rsp + 12], 15
    je      .Llepb_zm
    mov     rdi, rbx
    mov     esi, r15d
    mov     edx, ebp
    inc     edx
    mov     ecx, dword ptr [rsp + 4]
    call    le_try_set_block
    or      r14d, eax
.Llepb_zm:
    mov     eax, ebp
    shr     eax, 4
    and     eax, 15                 # z
    test    eax, eax
    jz      .Llepb_zp
    mov     rdi, rbx
    mov     esi, r15d
    mov     edx, ebp
    sub     edx, 16
    mov     ecx, dword ptr [rsp + 4]
    call    le_try_set_block
    or      r14d, eax
.Llepb_zp:
    mov     eax, ebp
    shr     eax, 4
    and     eax, 15
    cmp     eax, 15
    je      .Llepb_ym
    mov     rdi, rbx
    mov     esi, r15d
    mov     edx, ebp
    add     edx, 16
    mov     ecx, dword ptr [rsp + 4]
    call    le_try_set_block
    or      r14d, eax
.Llepb_ym:
    cmp     dword ptr [rsp + 8], 0
    jne     .Llepb_ym_same
    test    r15d, r15d
    jz      .Llepb_yp
    mov     rdi, rbx
    mov     esi, r15d
    dec     esi
    mov     edx, ebp
    add     edx, 3840
    mov     ecx, dword ptr [rsp + 4]
    call    le_try_set_block
    or      r14d, eax
    jmp     .Llepb_yp
.Llepb_ym_same:
    mov     rdi, rbx
    mov     esi, r15d
    mov     edx, ebp
    sub     edx, 256
    mov     ecx, dword ptr [rsp + 4]
    call    le_try_set_block
    or      r14d, eax
.Llepb_yp:
    cmp     dword ptr [rsp + 8], 15
    jne     .Llepb_yp_same
    cmp     r15d, 23
    jae     .Llepb_idx_next
    mov     rdi, rbx
    mov     esi, r15d
    inc     esi
    mov     edx, ebp
    sub     edx, 3840
    mov     ecx, dword ptr [rsp + 4]
    call    le_try_set_block
    or      r14d, eax
    jmp     .Llepb_idx_next
.Llepb_yp_same:
    mov     rdi, rbx
    mov     esi, r15d
    mov     edx, ebp
    add     edx, 256
    mov     ecx, dword ptr [rsp + 4]
    call    le_try_set_block
    or      r14d, eax
.Llepb_idx_next:
    inc     ebp
    jmp     .Llepb_idx
.Llepb_sec_next:
    inc     r15d
    jmp     .Llepb_sec
.Llepb_sweep_end:
    test    r14d, r14d
    jnz     .Llepb_sweep
    mov     eax, 1
    jmp     .Llepb_ret
.Llepb_bad:
    mov     rax, -1
.Llepb_ret:
    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global light_engine_propagate_sky
.type light_engine_propagate_sky, @function
light_engine_propagate_sky:
    # rdi=cl -> rax 1 ok / -1 bad
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 16
    test    rdi, rdi
    jz      .Lleps_bad
    mov     rbx, rdi
    call    chunk_light_clear_sky
    test    eax, eax
    jz      .Lleps_bad
    # seed top layer: section 23, localY 15 -> index 3840..4095
    xor     r12d, r12d
.Lleps_seed:
    cmp     r12d, 256
    jae     .Lleps_sweep
    mov     rdi, rbx
    mov     esi, 23
    lea     edx, [r12d + 3840]
    mov     ecx, 15
    call    chunk_light_set_sky
    inc     r12d
    jmp     .Lleps_seed

.Lleps_sweep:
    xor     r14d, r14d              # changed
    mov     r15d, 23                # section 23 -> 0
.Lleps_sec:
    test    r15d, r15d
    js      .Lleps_sweep_end
    mov     ebp, 4095               # idx 4095 -> 0
.Lleps_idx:
    test    ebp, ebp
    js      .Lleps_sec_next
    mov     rdi, rbx
    mov     esi, r15d
    mov     edx, ebp
    call    chunk_light_get_sky
    cmp     eax, 1
    jle     .Lleps_idx_next
    mov     dword ptr [rsp], eax    # v
    dec     eax
    mov     dword ptr [rsp + 4], eax  # v-1
    mov     eax, ebp
    shr     eax, 8
    mov     dword ptr [rsp + 8], eax  # localY
    mov     eax, ebp
    and     eax, 15
    mov     dword ptr [rsp + 12], eax # x

    # X-
    cmp     dword ptr [rsp + 12], 0
    je      .Lleps_xp
    mov     rdi, rbx
    mov     esi, r15d
    mov     edx, ebp
    dec     edx
    mov     ecx, dword ptr [rsp + 4]
    call    le_try_set_sky
    or      r14d, eax
.Lleps_xp:
    cmp     dword ptr [rsp + 12], 15
    je      .Lleps_zm
    mov     rdi, rbx
    mov     esi, r15d
    mov     edx, ebp
    inc     edx
    mov     ecx, dword ptr [rsp + 4]
    call    le_try_set_sky
    or      r14d, eax
.Lleps_zm:
    mov     eax, ebp
    shr     eax, 4
    and     eax, 15
    test    eax, eax
    jz      .Lleps_zp
    mov     rdi, rbx
    mov     esi, r15d
    mov     edx, ebp
    sub     edx, 16
    mov     ecx, dword ptr [rsp + 4]
    call    le_try_set_sky
    or      r14d, eax
.Lleps_zp:
    mov     eax, ebp
    shr     eax, 4
    and     eax, 15
    cmp     eax, 15
    je      .Lleps_down
    mov     rdi, rbx
    mov     esi, r15d
    mov     edx, ebp
    add     edx, 16
    mov     ecx, dword ptr [rsp + 4]
    call    le_try_set_sky
    or      r14d, eax
.Lleps_down:
    # downward keeps full level v
    cmp     dword ptr [rsp + 8], 0
    jne     .Lleps_down_same
    test    r15d, r15d
    jz      .Lleps_up
    mov     rdi, rbx
    mov     esi, r15d
    dec     esi
    mov     edx, ebp
    add     edx, 3840
    mov     ecx, dword ptr [rsp]
    call    le_try_set_sky
    or      r14d, eax
    jmp     .Lleps_up
.Lleps_down_same:
    mov     rdi, rbx
    mov     esi, r15d
    mov     edx, ebp
    sub     edx, 256
    mov     ecx, dword ptr [rsp]
    call    le_try_set_sky
    or      r14d, eax
.Lleps_up:
    cmp     dword ptr [rsp + 8], 15
    jne     .Lleps_up_same
    cmp     r15d, 23
    jae     .Lleps_idx_next
    mov     rdi, rbx
    mov     esi, r15d
    inc     esi
    mov     edx, ebp
    sub     edx, 3840
    mov     ecx, dword ptr [rsp + 4]
    call    le_try_set_sky
    or      r14d, eax
    jmp     .Lleps_idx_next
.Lleps_up_same:
    mov     rdi, rbx
    mov     esi, r15d
    mov     edx, ebp
    add     edx, 256
    mov     ecx, dword ptr [rsp + 4]
    call    le_try_set_sky
    or      r14d, eax
.Lleps_idx_next:
    dec     ebp
    jmp     .Lleps_idx
.Lleps_sec_next:
    dec     r15d
    jmp     .Lleps_sec
.Lleps_sweep_end:
    test    r14d, r14d
    jnz     .Lleps_sweep
    mov     eax, 1
    jmp     .Lleps_ret
.Lleps_bad:
    mov     rax, -1
.Lleps_ret:
    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global light_engine_count_block_lit
.type light_engine_count_block_lit, @function
light_engine_count_block_lit:
    test    rdi, rdi
    jz      .Llecb_zero
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    xor     r12d, r12d              # sec
    xor     r13d, r13d              # count
.Llecb_sec:
    cmp     r12d, 24
    jae     .Llecb_done
    xor     r14d, r14d              # idx
.Llecb_idx:
    cmp     r14d, 4096
    jae     .Llecb_sec_next
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r14d
    call    chunk_light_get_block
    test    eax, eax
    jle     .Llecb_idx_next
    inc     r13d
.Llecb_idx_next:
    inc     r14d
    jmp     .Llecb_idx
.Llecb_sec_next:
    inc     r12d
    jmp     .Llecb_sec
.Llecb_done:
    mov     eax, r13d
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Llecb_zero:
    xor     eax, eax
    ret

.global light_engine_count_sky_lit
.type light_engine_count_sky_lit, @function
light_engine_count_sky_lit:
    test    rdi, rdi
    jz      .Llecs_zero
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    xor     r12d, r12d
    xor     r13d, r13d
.Llecs_sec:
    cmp     r12d, 24
    jae     .Llecs_done
    xor     r14d, r14d
.Llecs_idx:
    cmp     r14d, 4096
    jae     .Llecs_sec_next
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r14d
    call    chunk_light_get_sky
    test    eax, eax
    jle     .Llecs_idx_next
    inc     r13d
.Llecs_idx_next:
    inc     r14d
    jmp     .Llecs_idx
.Llecs_sec_next:
    inc     r12d
    jmp     .Llecs_sec
.Llecs_done:
    mov     eax, r13d
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Llecs_zero:
    xor     eax, eax
    ret

.global light_engine_propagate_all
.type light_engine_propagate_all, @function
light_engine_propagate_all:
    # rdi=cl, rsi=emitters, edx=count -> rax 1 ok / -1 bad
    push    rbx
    push    r12
    push    r13
    test    rdi, rdi
    jz      .Llepa_bad
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13d, edx
    call    light_engine_propagate_block
    test    rax, rax
    js      .Llepa_bad
    mov     rdi, rbx
    call    light_engine_propagate_sky
    jmp     .Llepa_ret
.Llepa_bad:
    mov     rax, -1
.Llepa_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
