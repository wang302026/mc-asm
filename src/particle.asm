.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 phase 13 - Fixed-capacity particle system
#
# Particle (64 bytes):
#   +0  x  double      +8  y  double      +16 z  double
#   +24 vx double      +32 vy double      +40 vz double
#   +48 age dword      +52 lifetime dword (1..72000)
#   +56 type dword (0..15)   +60 flags dword
#
# ParticleSystem (2056 bytes):
#   +0  count dword (0..32)
#   +4  pad dword
#   +8  particles[32] x 64 bytes
#
# Wire form: magic dword 0x31545250 ("PRT1"), count dword,
#            then count x 64-byte particles (8 + count*64 bytes).
#
# API:
#   particle_system_create() -> ptr
#   particle_spawn(rdi=sys, esi=type 0..15, edx=lifetime 1..72000,
#                  xmm0=x, xmm1=y, xmm2=z, xmm3=vx, xmm4=vy, xmm5=vz)
#       -> eax index or -1
#   particle_count(rdi=sys) -> eax or -1
#   particle_at(rdi=sys, esi=idx) -> rax ptr or 0
#   particle_tick(rdi=sys, xmm0=gravity) -> eax removed count
#   particle_clear(rdi=sys) -> void
#   particle_remove_at(rdi=sys, esi=idx) -> 1/0 (swap-remove)
#   particle_serialize(rdi=sys, rsi=out, edx=cap) -> eax bytes or 0
#   particle_deserialize(rdi=buf, rsi=len) -> rax sys or 0
# ---------------------------------------------------------------------------

.equ PS_COUNT, 0
.equ PS_PARTICLES, 8
.equ PS_MAX, 32
.equ P_SIZE, 64
.equ P_X, 0
.equ P_Y, 8
.equ P_Z, 16
.equ P_VX, 24
.equ P_VY, 32
.equ P_VZ, 40
.equ P_AGE, 48
.equ P_LIFE, 52
.equ P_TYPE, 56
.equ P_FLAGS, 60
.equ PS_BYTES, 2056
.equ P_WIRE_HEADER, 8

.section .text

.global particle_system_create
.type particle_system_create, @function
particle_system_create:
    sub     rsp, 8
    mov     edi, PS_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Lpsc_ret
    mov     rdi, rax
    xor     esi, esi
    mov     edx, PS_BYTES
    call    rt_memset
.Lpsc_ret:
    add     rsp, 8
    ret

.global particle_count
.type particle_count, @function
particle_count:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lpscnt_ret
    mov     eax, dword ptr [rdi + PS_COUNT]
.Lpscnt_ret:
    ret

.global particle_at
.type particle_at, @function
# rdi=sys, esi=idx -> rax or 0
particle_at:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpsat_ret
    test    esi, esi
    js      .Lpsat_ret
    cmp     esi, dword ptr [rdi + PS_COUNT]
    jae     .Lpsat_ret
    mov     eax, esi
    shl     eax, 6
    lea     rdx, [rdi + PS_PARTICLES]
    lea     rax, [rdx + rax]
.Lpsat_ret:
    ret

.global particle_spawn
.type particle_spawn, @function
# rdi=sys, esi=type, edx=lifetime, xmm0..5=x,y,z,vx,vy,vz -> idx or -1
particle_spawn:
    push    rbx
    mov     eax, -1
    test    rdi, rdi
    jz      .Lpss_ret
    test    esi, esi
    js      .Lpss_ret
    cmp     esi, 15
    ja      .Lpss_ret
    cmp     edx, 1
    jb      .Lpss_ret
    cmp     edx, 72000
    ja      .Lpss_ret
    mov     eax, dword ptr [rdi + PS_COUNT]
    cmp     eax, PS_MAX
    jae     .Lpss_fail
    # NaN checks on all six doubles
    ucomisd xmm0, xmm0
    jp      .Lpss_fail
    ucomisd xmm1, xmm1
    jp      .Lpss_fail
    ucomisd xmm2, xmm2
    jp      .Lpss_fail
    ucomisd xmm3, xmm3
    jp      .Lpss_fail
    ucomisd xmm4, xmm4
    jp      .Lpss_fail
    ucomisd xmm5, xmm5
    jp      .Lpss_fail
    mov     rbx, rdi
    mov     eax, dword ptr [rbx + PS_COUNT]
    mov     r9d, eax
    shl     eax, 6
    lea     r10, [rbx + PS_PARTICLES]
    add     r10, rax
    movsd   qword ptr [r10 + P_X], xmm0
    movsd   qword ptr [r10 + P_Y], xmm1
    movsd   qword ptr [r10 + P_Z], xmm2
    movsd   qword ptr [r10 + P_VX], xmm3
    movsd   qword ptr [r10 + P_VY], xmm4
    movsd   qword ptr [r10 + P_VZ], xmm5
    mov     dword ptr [r10 + P_AGE], 0
    mov     dword ptr [r10 + P_LIFE], edx
    mov     dword ptr [r10 + P_TYPE], esi
    mov     dword ptr [r10 + P_FLAGS], 0
    lea     eax, [r9d + 1]
    mov     dword ptr [rbx + PS_COUNT], eax
    mov     eax, r9d
    jmp     .Lpss_ret
.Lpss_fail:
    mov     eax, -1
.Lpss_ret:
    pop     rbx
    ret

.global particle_clear
.type particle_clear, @function
particle_clear:
    test    rdi, rdi
    jz      .Lpsclr_ret
    push    rbx
    mov     rbx, rdi
    mov     dword ptr [rbx + PS_COUNT], 0
    lea     rdi, [rbx + PS_PARTICLES]
    xor     esi, esi
    mov     edx, PS_MAX * P_SIZE
    call    rt_memset
    pop     rbx
.Lpsclr_ret:
    ret

.global particle_remove_at
.type particle_remove_at, @function
# rdi=sys, esi=idx -> 1/0 (swap-remove)
particle_remove_at:
    push    rbx
    push    rbp
    push    r12
    mov     rbx, rdi
    mov     ebp, esi
    call    particle_at
    test    rax, rax
    jz      .Lpsrm_fail
    mov     r12, rax
    mov     eax, dword ptr [rbx + PS_COUNT]
    dec     eax
    mov     dword ptr [rbx + PS_COUNT], eax
    cmp     ebp, eax
    je      .Lpsrm_clear
    mov     ecx, eax
    shl     ecx, 6
    lea     rsi, [rbx + PS_PARTICLES]
    add     rsi, rcx
    mov     rdi, r12
    mov     edx, P_SIZE
    call    rt_memcpy
.Lpsrm_clear:
    mov     eax, dword ptr [rbx + PS_COUNT]
    shl     eax, 6
    lea     rdi, [rbx + PS_PARTICLES]
    add     rdi, rax
    xor     esi, esi
    mov     edx, P_SIZE
    call    rt_memset
    mov     eax, 1
    jmp     .Lpsrm_ret
.Lpsrm_fail:
    xor     eax, eax
.Lpsrm_ret:
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# particle_tick(rdi=sys, xmm0=gravity) -> eax removed count
# ---------------------------------------------------------------------------
.global particle_tick
.type particle_tick, @function
particle_tick:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lpst_ret
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    # NaN gravity -> 0
    ucomisd xmm0, xmm0
    jnp     .Lpst_grav_ok
    pxor    xmm0, xmm0
.Lpst_grav_ok:
    mov     r12d, dword ptr [rbx + PS_COUNT]   # old count
    xor     r13d, r13d                          # write index
    xor     r14d, r14d                          # read index
.Lpst_loop:
    cmp     r14d, r12d
    jae     .Lpst_done
    mov     eax, r14d
    shl     eax, 6
    lea     rbp, [rbx + PS_PARTICLES]
    add     rbp, rax
    # vy -= gravity
    movsd   xmm1, qword ptr [rbp + P_VY]
    subsd   xmm1, xmm0
    movsd   qword ptr [rbp + P_VY], xmm1
    # x += vx, y += vy, z += vz
    movsd   xmm2, qword ptr [rbp + P_X]
    addsd   xmm2, qword ptr [rbp + P_VX]
    movsd   qword ptr [rbp + P_X], xmm2
    movsd   xmm2, qword ptr [rbp + P_Y]
    addsd   xmm2, xmm1
    movsd   qword ptr [rbp + P_Y], xmm2
    movsd   xmm2, qword ptr [rbp + P_Z]
    addsd   xmm2, qword ptr [rbp + P_VZ]
    movsd   qword ptr [rbp + P_Z], xmm2
    # age++
    mov     ecx, dword ptr [rbp + P_AGE]
    inc     ecx
    mov     dword ptr [rbp + P_AGE], ecx
    cmp     ecx, dword ptr [rbp + P_LIFE]
    jae     .Lpst_next
    # copy to write slot if needed (8 qwords)
    cmp     r13d, r14d
    je      .Lpst_kept
    mov     eax, r13d
    shl     eax, 6
    lea     rdi, [rbx + PS_PARTICLES]
    add     rdi, rax
    xor     edx, edx
.Lpst_copy:
    cmp     edx, 8
    jae     .Lpst_kept
    mov     rax, qword ptr [rbp + rdx*8]
    mov     qword ptr [rdi + rdx*8], rax
    inc     edx
    jmp     .Lpst_copy
.Lpst_kept:
    inc     r13d
.Lpst_next:
    inc     r14d
    jmp     .Lpst_loop
.Lpst_done:
    mov     dword ptr [rbx + PS_COUNT], r13d
    # zero trailing unused slots (write..old-1)
    mov     ecx, r13d
.Lpst_zero:
    cmp     ecx, r12d
    jae     .Lpst_finish
    mov     eax, ecx
    shl     eax, 6
    lea     rdi, [rbx + PS_PARTICLES]
    add     rdi, rax
    xor     edx, edx
.Lpst_zq:
    cmp     edx, 8
    jae     .Lpst_znext
    mov     qword ptr [rdi + rdx*8], 0
    inc     edx
    jmp     .Lpst_zq
.Lpst_znext:
    inc     ecx
    jmp     .Lpst_zero
.Lpst_finish:
    mov     eax, r12d
    sub     eax, r13d
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
.Lpst_ret:
    ret

# ---------------------------------------------------------------------------
# particle_serialize(rdi=sys, rsi=out, edx=cap) -> bytes or 0
# ---------------------------------------------------------------------------
.global particle_serialize
.type particle_serialize, @function
particle_serialize:
    push    rbx
    push    rbp
    push    r12
    test    rdi, rdi
    jz      .Lpsser_fail
    test    rsi, rsi
    jz      .Lpsser_fail
    mov     rbx, rdi
    mov     rbp, rsi
    mov     r12d, dword ptr [rbx + PS_COUNT]
    mov     eax, r12d
    shl     eax, 6
    add     eax, P_WIRE_HEADER
    cmp     edx, eax
    jb      .Lpsser_fail
    mov     dword ptr [rbp + 0], 0x31545250
    mov     dword ptr [rbp + 4], r12d
    test    r12d, r12d
    jz      .Lpsser_ok
    lea     rdi, [rbp + P_WIRE_HEADER]
    lea     rsi, [rbx + PS_PARTICLES]
    mov     edx, r12d
    shl     edx, 6
    call    rt_memcpy
.Lpsser_ok:
    mov     eax, r12d
    shl     eax, 6
    add     eax, P_WIRE_HEADER
    jmp     .Lpsser_ret
.Lpsser_fail:
    xor     eax, eax
.Lpsser_ret:
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# particle_deserialize(rdi=buf, rsi=len) -> sys or 0
# ---------------------------------------------------------------------------
.global particle_deserialize
.type particle_deserialize, @function
particle_deserialize:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     rbp, rsi
    test    rbx, rbx
    jz      .Lpsde_fail
    cmp     rbp, P_WIRE_HEADER
    jb      .Lpsde_fail
    cmp     dword ptr [rbx + 0], 0x31545250
    jne     .Lpsde_fail
    mov     r14d, dword ptr [rbx + 4]
    cmp     r14d, PS_MAX
    ja      .Lpsde_fail
    mov     eax, r14d
    shl     eax, 6
    add     eax, P_WIRE_HEADER
    mov     ecx, eax
    cmp     rbp, rcx
    jb      .Lpsde_fail
    # validate each particle
    xor     r12d, r12d
.Lpsde_val:
    cmp     r12d, r14d
    jae     .Lpsde_valid
    mov     eax, r12d
    shl     eax, 6
    lea     rdx, [rbx + P_WIRE_HEADER]
    add     rdx, rax
    mov     ecx, dword ptr [rdx + P_TYPE]
    cmp     ecx, 15
    ja      .Lpsde_fail
    mov     ecx, dword ptr [rdx + P_LIFE]
    cmp     ecx, 1
    jb      .Lpsde_fail
    cmp     ecx, 72000
    ja      .Lpsde_fail
    mov     r13d, dword ptr [rdx + P_AGE]
    test    r13d, r13d
    js      .Lpsde_fail
    cmp     r13d, ecx
    ja      .Lpsde_fail
    # all six doubles must not be NaN
    movsd   xmm0, qword ptr [rdx + P_X]
    ucomisd xmm0, xmm0
    jp      .Lpsde_fail
    movsd   xmm0, qword ptr [rdx + P_Y]
    ucomisd xmm0, xmm0
    jp      .Lpsde_fail
    movsd   xmm0, qword ptr [rdx + P_Z]
    ucomisd xmm0, xmm0
    jp      .Lpsde_fail
    movsd   xmm0, qword ptr [rdx + P_VX]
    ucomisd xmm0, xmm0
    jp      .Lpsde_fail
    movsd   xmm0, qword ptr [rdx + P_VY]
    ucomisd xmm0, xmm0
    jp      .Lpsde_fail
    movsd   xmm0, qword ptr [rdx + P_VZ]
    ucomisd xmm0, xmm0
    jp      .Lpsde_fail
    inc     r12d
    jmp     .Lpsde_val
.Lpsde_valid:
    mov     edi, PS_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Lpsde_fail
    mov     r12, rax
    mov     rdi, r12
    xor     esi, esi
    mov     edx, PS_BYTES
    call    rt_memset
    mov     dword ptr [r12 + PS_COUNT], r14d
    test    r14d, r14d
    jz      .Lpsde_ok
    lea     rdi, [r12 + PS_PARTICLES]
    lea     rsi, [rbx + P_WIRE_HEADER]
    mov     edx, r14d
    shl     edx, 6
    call    rt_memcpy
.Lpsde_ok:
    mov     rax, r12
    jmp     .Lpsde_ret
.Lpsde_fail:
    xor     eax, eax
.Lpsde_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
