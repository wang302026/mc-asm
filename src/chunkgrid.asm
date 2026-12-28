.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 6 - sparse 16x384x16 chunk block-state grid
#
# ChunkGrid (200 bytes, arena):
#   +0   qword section[24]   ; each is a lazily allocated Section* (or 0)
#   +192 dword non_air_count
# Section: 16384 bytes = 4096 * u32 block-state ids (air = 0)
# Valid block coords: x,z 0..15; y -64..319 (24 sections, index 0 => y=-64)
# Section index = (y + 64) >> 4; local index = ((y & 15) << 8) | (z << 4) | x.
#
# API:
#   chunk_grid_create() -> rax=grid or 0
#   chunk_grid_y_to_section(edi=y) -> eax index or -1
#   chunk_grid_section_y(edi=index) -> eax y of section bottom or -1
#   chunk_grid_section(rdi=grid, esi=index) -> rax=Section* or 0
#   chunk_grid_get_block(rdi=grid, esi=x, edx=y, ecx=z) -> eax state or -1
#   chunk_grid_set_block(rdi=grid, esi=x, edx=y, ecx=z, r8d=state) -> eax ok
#   chunk_grid_non_air(rdi=grid) -> eax
#   chunk_grid_fill_section(rdi=grid, esi=index, edx=state) -> eax ok
#   chunk_grid_clear(rdi=grid) -> eax ok (zeroes existing sections, count=0)
#   chunk_grid_top_non_air_y(rdi=grid, esi=x, edx=z) -> eax y or -1
# ---------------------------------------------------------------------------

.equ CG_SECS, 0
.equ CG_NONAIR, 192
.equ CG_SIZE, 200
.equ CG_NSECTIONS, 24
.equ CG_SEC_BYTES, 16384

.section .text

.global chunk_grid_create
.type chunk_grid_create, @function
chunk_grid_create:
    push    rbx
    mov     edi, CG_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lcgc_ret
    mov     rbx, rax
    mov     rdi, rax
    xor     esi, esi
    mov     edx, CG_SIZE
    call    rt_memset
    mov     rax, rbx
.Lcgc_ret:
    pop     rbx
    ret

.global chunk_grid_y_to_section
.type chunk_grid_y_to_section, @function
chunk_grid_y_to_section:
    mov     eax, edi
    add     eax, 64
    cmp     eax, 384
    jae     .Lcgys_bad
    shr     eax, 4
    ret
.Lcgys_bad:
    mov     eax, -1
    ret

.global chunk_grid_section_y
.type chunk_grid_section_y, @function
chunk_grid_section_y:
    cmp     edi, CG_NSECTIONS
    jae     .Lcgsy_bad
    mov     eax, edi
    shl     eax, 4
    sub     eax, 64
    ret
.Lcgsy_bad:
    mov     eax, -1
    ret

.global chunk_grid_section
.type chunk_grid_section, @function
chunk_grid_section:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcgsec_ret
    cmp     esi, CG_NSECTIONS
    jae     .Lcgsec_ret
    mov     ecx, esi
    mov     rax, qword ptr [rdi + rcx * 8]
.Lcgsec_ret:
    ret

# internal validate x/z 0..15: esi=x, ecx=z -> eax 1/0 ; x in esi, z in ecx
.type cg_valid_xz, @function
cg_valid_xz:
    cmp     esi, 16
    jae     .Lcvxz_bad
    cmp     ecx, 16
    jae     .Lcvxz_bad
    mov     eax, 1
    ret
.Lcvxz_bad:
    xor     eax, eax
    ret

.global chunk_grid_get_block
.type chunk_grid_get_block, @function
# rdi=grid, esi=x, edx=y, ecx=z -> eax state or -1
chunk_grid_get_block:
    test    rdi, rdi
    jz      .Lcgg_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12d, esi              # x
    mov     r13d, edx              # y
    mov     r14d, ecx              # z
    mov     esi, r12d
    mov     ecx, r14d
    call    cg_valid_xz
    test    eax, eax
    jz      .Lcgg_bad_pop
    mov     edi, r13d
    call    chunk_grid_y_to_section
    cmp     eax, -1
    je      .Lcgg_bad_pop
    mov     rcx, qword ptr [rbx + rax * 8]
    test    rcx, rcx
    jz      .Lcgg_air
    # local index
    mov     edx, r13d
    and     edx, 15
    shl     edx, 8
    mov     eax, r14d
    shl     eax, 4
    or      edx, eax
    or      edx, r12d
    mov     eax, dword ptr [rcx + rdx * 4]
    jmp     .Lcgg_pop
.Lcgg_air:
    xor     eax, eax
    jmp     .Lcgg_pop
.Lcgg_bad_pop:
    mov     eax, -1
.Lcgg_pop:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lcgg_bad:
    mov     eax, -1
    ret

.global chunk_grid_set_block
.type chunk_grid_set_block, @function
# rdi=grid, esi=x, edx=y, ecx=z, r8d=state -> eax 1/0
chunk_grid_set_block:
    test    rdi, rdi
    jz      .Lcgs_bad
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 8
    mov     rbx, rdi
    mov     r12d, esi              # x
    mov     r13d, edx              # y
    mov     r14d, ecx              # z
    mov     r15d, r8d              # state
    mov     esi, r12d
    mov     ecx, r14d
    call    cg_valid_xz
    test    eax, eax
    jz      .Lcgs_fail
    mov     edi, r13d
    call    chunk_grid_y_to_section
    cmp     eax, -1
    je      .Lcgs_fail
    mov     ebp, eax               # section idx
    mov     rcx, qword ptr [rbx + rbp * 8]
    test    rcx, rcx
    jnz     .Lcgs_have_sec
    test    r15d, r15d
    jz      .Lcgs_ok               # setting air in missing section is no-op
    mov     edi, CG_SEC_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Lcgs_fail
    mov     rcx, rax
    mov     qword ptr [rsp], rcx
    mov     rdi, rcx
    xor     esi, esi
    mov     edx, CG_SEC_BYTES
    call    rt_memset
    mov     rcx, qword ptr [rsp]
    mov     qword ptr [rbx + rbp * 8], rcx
.Lcgs_have_sec:
    # local idx = ((y&15)<<8)|(z<<4)|x
    mov     edx, r13d
    and     edx, 15
    shl     edx, 8
    mov     eax, r14d
    shl     eax, 4
    or      edx, eax
    or      edx, r12d
    mov     eax, dword ptr [rcx + rdx * 4]   # old
    # update non_air_count if zero/nonzero transition
    test    eax, eax
    jnz     .Lcgs_old_nonzero
    test    r15d, r15d
    jz      .Lcgs_write
    inc     dword ptr [rbx + CG_NONAIR]
    jmp     .Lcgs_write
.Lcgs_old_nonzero:
    test    r15d, r15d
    jnz     .Lcgs_write
    dec     dword ptr [rbx + CG_NONAIR]
.Lcgs_write:
    mov     dword ptr [rcx + rdx * 4], r15d
.Lcgs_ok:
    mov     eax, 1
    jmp     .Lcgs_ret
.Lcgs_fail:
    xor     eax, eax
.Lcgs_ret:
    add     rsp, 8
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lcgs_bad:
    xor     eax, eax
    ret

.global chunk_grid_non_air
.type chunk_grid_non_air, @function
chunk_grid_non_air:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcgna_ret
    mov     eax, dword ptr [rdi + CG_NONAIR]
.Lcgna_ret:
    ret

.global chunk_grid_fill_section
.type chunk_grid_fill_section, @function
# rdi=grid, esi=section idx, edx=state -> eax ok
chunk_grid_fill_section:
    test    rdi, rdi
    jz      .Lcgfs_bad
    cmp     esi, CG_NSECTIONS
    jae     .Lcgfs_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14, qword ptr [rbx + r12 * 8]
    test    r14, r14
    jnz     .Lcgfs_have
    test    r13d, r13d
    jz      .Lcgfs_ok
    mov     edi, CG_SEC_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Lcgfs_fail
    mov     r14, rax
    mov     rdi, r14
    xor     esi, esi
    mov     edx, CG_SEC_BYTES
    call    rt_memset
    mov     qword ptr [rbx + r12 * 8], r14
.Lcgfs_have:
    # recompute non_air count contribution of this section before overwriting
    xor     r8d, r8d              # new count in section
    xor     ecx, ecx
.Lcgfs_count:
    cmp     ecx, 4096
    jae     .Lcgfs_count_done
    cmp     dword ptr [r14 + rcx * 4], 0
    je      .Lcgfs_count_next
    inc     r8d
.Lcgfs_count_next:
    inc     ecx
    jmp     .Lcgfs_count
.Lcgfs_count_done:
    # subtract old section nonzeros from global
    sub     dword ptr [rbx + CG_NONAIR], r8d
    # fill section with state
    xor     ecx, ecx
.Lcgfs_fill:
    cmp     ecx, 4096
    jae     .Lcgfs_filled
    mov     dword ptr [r14 + rcx * 4], r13d
    inc     ecx
    jmp     .Lcgfs_fill
.Lcgfs_filled:
    test    r13d, r13d
    jz      .Lcgfs_ok
    add     dword ptr [rbx + CG_NONAIR], 4096
.Lcgfs_ok:
    mov     eax, 1
    jmp     .Lcgfs_ret
.Lcgfs_fail:
    xor     eax, eax
.Lcgfs_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lcgfs_bad:
    xor     eax, eax
    ret

.global chunk_grid_clear
.type chunk_grid_clear, @function
chunk_grid_clear:
    test    rdi, rdi
    jz      .Lcgcl_bad
    push    rbx
    push    r12
    mov     rbx, rdi
    xor     r12d, r12d
.Lcgcl_loop:
    cmp     r12d, CG_NSECTIONS
    jae     .Lcgcl_done
    mov     rdi, qword ptr [rbx + r12 * 8]
    test    rdi, rdi
    jz      .Lcgcl_next
    xor     esi, esi
    mov     edx, CG_SEC_BYTES
    call    rt_memset
.Lcgcl_next:
    inc     r12d
    jmp     .Lcgcl_loop
.Lcgcl_done:
    mov     dword ptr [rbx + CG_NONAIR], 0
    mov     eax, 1
    pop     r12
    pop     rbx
    ret
.Lcgcl_bad:
    xor     eax, eax
    ret

.global chunk_grid_top_non_air_y
.type chunk_grid_top_non_air_y, @function
# rdi=grid, esi=x, edx=z -> eax y or -1
chunk_grid_top_non_air_y:
    test    rdi, rdi
    jz      .Lcgt_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    cmp     r12d, 16
    jae     .Lcgt_bad_pop
    cmp     r13d, 16
    jae     .Lcgt_bad_pop
    mov     r14d, CG_NSECTIONS - 1
.Lcgt_sec_loop:
    cmp     r14d, 0
    jl      .Lcgt_none
    mov     r8, qword ptr [rbx + r14 * 8]
    test    r8, r8
    jz      .Lcgt_sec_next
    mov     ecx, 15               # local y
.Lcgt_ly_loop:
    cmp     ecx, 0
    jl      .Lcgt_sec_next
    mov     eax, ecx
    shl     eax, 8
    mov     edx, r13d
    shl     edx, 4
    or      eax, edx
    or      eax, r12d
    cmp     dword ptr [r8 + rax * 4], 0
    jne     .Lcgt_found
    dec     ecx
    jmp     .Lcgt_ly_loop
.Lcgt_found:
    mov     eax, r14d
    shl     eax, 4
    sub     eax, 64
    add     eax, ecx
    jmp     .Lcgt_ret
.Lcgt_sec_next:
    dec     r14d
    jmp     .Lcgt_sec_loop
.Lcgt_none:
    mov     eax, -1
    jmp     .Lcgt_ret
.Lcgt_bad_pop:
    mov     eax, -1
.Lcgt_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lcgt_bad:
    mov     eax, -1
    ret

.section .note.GNU-stack,"",@progbits
