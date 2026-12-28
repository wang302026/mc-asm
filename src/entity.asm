.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 10 - Entity model, EntityType registry, EntityManager
#
# Entity (128 bytes, arena):
#   +0   dword id                 +4   dword type
#   +8   qword uuidLo             +16  qword uuidHi
#   +24  double x                 +32  double y        +40 double z
#   +48  double vx                +56  double vy       +64 double vz
#   +72  float yaw                +76  float pitch
#   +80  float width              +84  float height
#   +88  dword flags (1=onGround, 2=noGravity, 4=removed, 8=inWater)
#   +92  dword age                +96  dword remainingFireTicks
#   +100 dword airSupply          +104 dword invulnerableTime
#   +108 dword portalCooldown     +112 qword data
#   +120 qword reserved
#
# EntityType (40 bytes, arena):
#   +0 dword id  +4 dword reserved  +8 qword name cstr
#   +16 dword category  +20 dword trackingRange  +24 dword updateInterval
#   +28 dword fireImmune  +32 dword flags  +36 dword reserved
#
# EntityTypeRegistry (24 bytes): +0 count, +4 cap, +8 entries ptr (cap 8)
# EntityManager (32 bytes): +0 count, +4 cap, +8 entries ptr (Entity* array),
#   +16 qword nextId, +24 qword reserved
#
# API:
#   entity_type_create(rdi=id, rsi=name, edx=category, ecx=trackingRange,
#                      r8d=updateInterval, r9d=fireImmune) -> rax
#   entity_type_id/name/category/tracking_range/update_interval/fire_immune(rdi)
#   entity_type_registry_create() -> rax
#   entity_type_register(rdi=reg, rsi=type) -> eax index or -1
#   entity_type_count(rdi=reg) -> eax
#   entity_type_at(rdi=reg, esi=index) -> rax or 0
#   entity_type_find_by_id(rdi=reg, esi=id) -> eax index or -1
#   entity_type_find_by_name(rdi=reg, rsi=name) -> eax index or -1
#   entity_create(edi=id, esi=type, rdx=uuidLo, rcx=uuidHi,
#                 xmm0=x, xmm1=y, xmm2=z) -> rax Entity* or 0
#   entity_id/type/uuid_lo/uuid_hi(rdi) -> rax
#   entity_x/y/z/vx/vy/vz(rdi) -> xmm0 double
#   entity_yaw/pitch/width/height(rdi) -> xmm0 double (converted from float)
#   entity_flags(rdi) -> eax
#   entity_set_pos(rdi, xmm0=x, xmm1=y, xmm2=z)
#   entity_set_motion(rdi, xmm0=vx, xmm1=vy, xmm2=vz)
#   entity_add_motion(rdi, xmm0=dvx, xmm1=dvy, xmm2=dvz)
#   entity_set_rotation(rdi, xmm0=yawDeg, xmm1=pitchDeg)
#   entity_rotate(rdi, xmm0=dyawDeg, xmm1=dpitchDeg)
#   entity_set_width(rdi, xmm0), entity_set_height(rdi, xmm0)
#   entity_set_on_ground(rdi, esi=0/1) -> eax
#   entity_is_on_ground(rdi) -> eax
#   entity_set_no_gravity(rdi, esi) -> eax
#   entity_has_no_gravity(rdi) -> eax
#   entity_is_removed(rdi) -> eax
#   entity_discard(rdi)
#   entity_tick(rdi) -> eax age
#   entity_aabb(rdi, rsi=out48)
#   entity_eye_y(rdi) -> xmm0
#   entity_distance_sqr_to(rdi, xmm0=x, xmm1=y, xmm2=z) -> xmm0
#   entity_distance_to(rdi, xmm0=x, xmm1=y, xmm2=z) -> xmm0
#   entity_facing_dir(rdi) -> eax Direction ordinal
#   em_create() -> rax
#   em_count(rdi) -> eax
#   em_at(rdi, esi) -> rax Entity* or 0
#   em_find_by_id(rdi, esi=id) -> eax index or -1
#   em_get_by_id(rdi, esi=id) -> rax or 0
#   em_add(rdi, rsi=entity) -> eax index or -1
#   em_remove_at(rdi, esi=index) -> eax 1/0
#   em_remove_by_id(rdi, esi=id) -> eax 1/0
#   em_tick_all(rdi) -> eax ticked count or -1
#   em_clear(rdi)
#   em_alive_count(rdi) -> eax
# ---------------------------------------------------------------------------

.equ ENT_ID, 0
.equ ENT_TYPE, 4
.equ ENT_UUID_LO, 8
.equ ENT_UUID_HI, 16
.equ ENT_X, 24
.equ ENT_Y, 32
.equ ENT_Z, 40
.equ ENT_VX, 48
.equ ENT_VY, 56
.equ ENT_VZ, 64
.equ ENT_YAW, 72
.equ ENT_PITCH, 76
.equ ENT_WIDTH, 80
.equ ENT_HEIGHT, 84
.equ ENT_FLAGS, 88
.equ ENT_AGE, 92
.equ ENT_FIRE, 96
.equ ENT_AIR, 100
.equ ENT_INVULN, 104
.equ ENT_PORTAL, 108
.equ ENT_DATA, 112
.equ ENT_RESERVED, 120
.equ ENT_SIZE, 128

.equ ETF_ON_GROUND, 1
.equ ETF_NO_GRAVITY, 2
.equ ETF_REMOVED, 4
.equ ETF_IN_WATER, 8

.equ ET_ID, 0
.equ ET_NAME, 8
.equ ET_CATEGORY, 16
.equ ET_TRACKING, 20
.equ ET_UPDATE, 24
.equ ET_FIREIMMUNE, 28
.equ ET_FLAGS, 32
.equ ET_RESERVED, 36
.equ ET_SIZE, 40

.equ ETR_COUNT, 0
.equ ETR_CAP, 4
.equ ETR_ENTRIES, 8
.equ ETR_SIZE, 24
.equ ETR_INIT_CAP, 8

.equ EM_COUNT, 0
.equ EM_CAP, 4
.equ EM_ENTRIES, 8
.equ EM_NEXTID, 16
.equ EM_RESERVED, 24
.equ EM_SIZE, 32
.equ EM_INIT_CAP, 8

.section .rodata
.align 16
ent_zero:       .double 0.0
ent_one:        .double 1.0
ent_half:       .double 0.5
ent_eye_factor: .double 0.85
ent_180:        .double 180.0
ent_360:        .double 360.0
ent_neg180:     .double -180.0
ent_90:         .double 90.0
ent_neg90:      .double -90.0
ent_45:         .double 45.0
ent_135:        .double 135.0
ent_neg45:      .double -45.0
ent_neg135:     .double -135.0

.section .text

# ---------- EntityType ----------
.global entity_type_create
.type entity_type_create, @function
entity_type_create:
    # rdi=id, rsi=name, edx=category, ecx=tracking, r8d=update, r9d=fireImmune
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24
    mov     dword ptr [rsp], edi
    mov     r12, rsi
    mov     r13d, edx
    mov     r14d, ecx
    mov     r15d, r8d
    mov     dword ptr [rsp + 4], r9d
    mov     edi, ET_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Letc_fail
    mov     rbx, rax
    mov     rdi, rax
    xor     esi, esi
    mov     edx, ET_SIZE
    call    rt_memset
    mov     eax, dword ptr [rsp]
    mov     dword ptr [rbx + ET_ID], eax
    mov     qword ptr [rbx + ET_NAME], r12
    mov     dword ptr [rbx + ET_CATEGORY], r13d
    mov     dword ptr [rbx + ET_TRACKING], r14d
    mov     dword ptr [rbx + ET_UPDATE], r15d
    mov     eax, dword ptr [rsp + 4]
    mov     dword ptr [rbx + ET_FIREIMMUNE], eax
    mov     rax, rbx
    jmp     .Letc_ret
.Letc_fail:
    xor     eax, eax
.Letc_ret:
    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.macro ET_GETTER name, off, ret64=0
.global \name
.type \name, @function
\name:
.if \ret64
    xor     eax, eax
    test    rdi, rdi
    jz      .Letg_end_\@
    mov     rax, qword ptr [rdi + \off]
.else
    xor     eax, eax
    test    rdi, rdi
    jz      .Letg_end_\@
    mov     eax, dword ptr [rdi + \off]
.endif
.Letg_end_\@:
    ret
.endm

ET_GETTER entity_type_id, ET_ID
ET_GETTER entity_type_category, ET_CATEGORY
ET_GETTER entity_type_tracking_range, ET_TRACKING
ET_GETTER entity_type_update_interval, ET_UPDATE
ET_GETTER entity_type_fire_immune, ET_FIREIMMUNE
ET_GETTER entity_type_name, ET_NAME, 1

.global entity_type_registry_create
.type entity_type_registry_create, @function
entity_type_registry_create:
    push    rbx
    mov     edi, ETR_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Letrc_fail
    mov     rbx, rax
    mov     rdi, rax
    xor     esi, esi
    mov     edx, ETR_SIZE
    call    rt_memset
    mov     dword ptr [rbx + ETR_CAP], ETR_INIT_CAP
    mov     edi, ETR_INIT_CAP * 8
    call    rt_alloc
    test    rax, rax
    jz      .Letrc_fail
    mov     qword ptr [rbx + ETR_ENTRIES], rax
    mov     rax, rbx
    pop     rbx
    ret
.Letrc_fail:
    xor     eax, eax
    pop     rbx
    ret

.global entity_type_count
.type entity_type_count, @function
entity_type_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Letcnt_ret
    mov     eax, dword ptr [rdi + ETR_COUNT]
.Letcnt_ret:
    ret

.global entity_type_at
.type entity_type_at, @function
entity_type_at:
    xor     eax, eax
    test    rdi, rdi
    jz      .Letat_ret
    test    esi, esi
    js      .Letat_ret
    cmp     esi, dword ptr [rdi + ETR_COUNT]
    jae     .Letat_ret
    mov     eax, esi
    mov     rax, qword ptr [rdi + ETR_ENTRIES]
    mov     eax, esi
    mov     rax, qword ptr [rdi + ETR_ENTRIES]
    mov     rax, qword ptr [rax + rsi*8]
.Letat_ret:
    ret

.global entity_type_register
.type entity_type_register, @function
entity_type_register:
    push    rbx
    push    r12
    push    r13
    test    rdi, rdi
    jz      .Letr_fail
    test    rsi, rsi
    jz      .Letr_fail
    mov     rbx, rdi
    mov     r12, rsi
    mov     esi, dword ptr [r12 + ET_ID]
    call    entity_type_find_by_id
    test    eax, eax
    js      .Letr_new
    mov     ecx, eax
    mov     rax, qword ptr [rbx + ETR_ENTRIES]
    mov     qword ptr [rax + rcx*8], r12
    mov     eax, ecx
    jmp     .Letr_ret
.Letr_new:
    mov     eax, dword ptr [rbx + ETR_COUNT]
    cmp     eax, dword ptr [rbx + ETR_CAP]
    jb      .Letr_append
    mov     r13d, dword ptr [rbx + ETR_CAP]
    shl     r13d, 1
    mov     edi, r13d
    shl     rdi, 3
    call    rt_alloc
    test    rax, rax
    jz      .Letr_fail
    mov     rdi, rax
    mov     rsi, qword ptr [rbx + ETR_ENTRIES]
    mov     edx, dword ptr [rbx + ETR_COUNT]
    shl     rdx, 3
    push    rax
    call    rt_memcpy
    pop     rax
    mov     qword ptr [rbx + ETR_ENTRIES], rax
    mov     dword ptr [rbx + ETR_CAP], r13d
.Letr_append:
    mov     eax, dword ptr [rbx + ETR_COUNT]
    mov     rcx, qword ptr [rbx + ETR_ENTRIES]
    mov     qword ptr [rcx + rax*8], r12
    inc     eax
    mov     dword ptr [rbx + ETR_COUNT], eax
    dec     eax
    jmp     .Letr_ret
.Letr_fail:
    mov     eax, -1
.Letr_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global entity_type_find_by_id
.type entity_type_find_by_id, @function
entity_type_find_by_id:
    mov     eax, -1
    test    rdi, rdi
    jz      .Letfbi_ret
    mov     r8, qword ptr [rdi + ETR_ENTRIES]
    mov     ecx, dword ptr [rdi + ETR_COUNT]
    xor     r9d, r9d
.Letfbi_loop:
    cmp     r9d, ecx
    jae     .Letfbi_none
    mov     rax, qword ptr [r8 + r9*8]
    test    rax, rax
    jz      .Letfbi_next
    cmp     dword ptr [rax + ET_ID], esi
    je      .Letfbi_found
.Letfbi_next:
    inc     r9d
    jmp     .Letfbi_loop
.Letfbi_found:
    mov     eax, r9d
    jmp     .Letfbi_ret
.Letfbi_none:
    mov     eax, -1
.Letfbi_ret:
    ret

.global entity_type_find_by_name
.type entity_type_find_by_name, @function
entity_type_find_by_name:
    mov     eax, -1
    test    rdi, rdi
    jz      .Letfbn_ret
    test    rsi, rsi
    jz      .Letfbn_ret
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12, rsi
    xor     r13d, r13d
.Letfbn_loop:
    cmp     r13d, dword ptr [rbx + ETR_COUNT]
    jae     .Letfbn_notfound
    mov     rax, qword ptr [rbx + ETR_ENTRIES]
    mov     r14, qword ptr [rax + r13*8]
    test    r14, r14
    jz      .Letfbn_next
    mov     rdi, qword ptr [r14 + ET_NAME]
    test    rdi, rdi
    jz      .Letfbn_next
    mov     rsi, r12
    call    rt_strcmp
    test    eax, eax
    jz      .Letfbn_found
.Letfbn_next:
    inc     r13d
    jmp     .Letfbn_loop
.Letfbn_found:
    mov     eax, r13d
    jmp     .Letfbn_pop
.Letfbn_notfound:
    mov     eax, -1
.Letfbn_pop:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
.Letfbn_ret:
    ret

# ---------- Entity ----------
.global entity_create
.type entity_create, @function
entity_create:
    # edi=id, esi=type, rdx=uuidLo, rcx=uuidHi, xmm0..2 = x,y,z
    push    rbx
    push    r12
    push    r13
    push    r14
    sub     rsp, 48
    mov     dword ptr [rsp], edi
    mov     dword ptr [rsp + 4], esi
    mov     qword ptr [rsp + 8], rdx
    mov     qword ptr [rsp + 16], rcx
    movsd   qword ptr [rsp + 24], xmm0
    movsd   qword ptr [rsp + 32], xmm1
    movsd   qword ptr [rsp + 40], xmm2
    mov     edi, ENT_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lec_fail
    mov     rbx, rax
    mov     rdi, rax
    xor     esi, esi
    mov     edx, ENT_SIZE
    call    rt_memset
    mov     eax, dword ptr [rsp]
    mov     dword ptr [rbx + ENT_ID], eax
    mov     eax, dword ptr [rsp + 4]
    mov     dword ptr [rbx + ENT_TYPE], eax
    mov     rax, qword ptr [rsp + 8]
    mov     qword ptr [rbx + ENT_UUID_LO], rax
    mov     rax, qword ptr [rsp + 16]
    mov     qword ptr [rbx + ENT_UUID_HI], rax
    movsd   xmm0, qword ptr [rsp + 24]
    movsd   qword ptr [rbx + ENT_X], xmm0
    movsd   xmm0, qword ptr [rsp + 32]
    movsd   qword ptr [rbx + ENT_Y], xmm0
    movsd   xmm0, qword ptr [rsp + 40]
    movsd   qword ptr [rbx + ENT_Z], xmm0
    mov     eax, 0x3F19999A          # 0.6f
    mov     dword ptr [rbx + ENT_WIDTH], eax
    mov     eax, 0x3FE66666          # 1.8f
    mov     dword ptr [rbx + ENT_HEIGHT], eax
    mov     dword ptr [rbx + ENT_AIR], 300
    mov     rax, rbx
    jmp     .Lec_ret
.Lec_fail:
    xor     eax, eax
.Lec_ret:
    add     rsp, 48
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.macro ENT_GET_I32 name, off
.global \name
.type \name, @function
\name:
    xor     eax, eax
    test    rdi, rdi
    jz      .Legi_end_\@
    mov     eax, dword ptr [rdi + \off]
.Legi_end_\@:
    ret
.endm

.macro ENT_GET_I64 name, off
.global \name
.type \name, @function
\name:
    xor     eax, eax
    test    rdi, rdi
    jz      .Legl_end_\@
    mov     rax, qword ptr [rdi + \off]
.Legl_end_\@:
    ret
.endm

.macro ENT_GET_D name, off
.global \name
.type \name, @function
\name:
    pxor    xmm0, xmm0
    test    rdi, rdi
    jz      .Legd_end_\@
    movsd   xmm0, qword ptr [rdi + \off]
.Legd_end_\@:
    ret
.endm

.macro ENT_GET_F name, off
.global \name
.type \name, @function
\name:
    pxor    xmm0, xmm0
    test    rdi, rdi
    jz      .Legf_end_\@
    movss   xmm0, dword ptr [rdi + \off]
    cvtss2sd xmm0, xmm0
.Legf_end_\@:
    ret
.endm

ENT_GET_I32 entity_id, ENT_ID
ENT_GET_I32 entity_type, ENT_TYPE
ENT_GET_I32 entity_flags, ENT_FLAGS
ENT_GET_I64 entity_uuid_lo, ENT_UUID_LO
ENT_GET_I64 entity_uuid_hi, ENT_UUID_HI
ENT_GET_D entity_x, ENT_X
ENT_GET_D entity_y, ENT_Y
ENT_GET_D entity_z, ENT_Z
ENT_GET_D entity_vx, ENT_VX
ENT_GET_D entity_vy, ENT_VY
ENT_GET_D entity_vz, ENT_VZ
ENT_GET_F entity_yaw, ENT_YAW
ENT_GET_F entity_pitch, ENT_PITCH
ENT_GET_F entity_width, ENT_WIDTH
ENT_GET_F entity_height, ENT_HEIGHT

.global entity_set_pos
.type entity_set_pos, @function
entity_set_pos:
    test    rdi, rdi
    jz      .Lesp_ret
    movsd   qword ptr [rdi + ENT_X], xmm0
    movsd   qword ptr [rdi + ENT_Y], xmm1
    movsd   qword ptr [rdi + ENT_Z], xmm2
.Lesp_ret:
    ret

.global entity_set_motion
.type entity_set_motion, @function
entity_set_motion:
    test    rdi, rdi
    jz      .Lesm_ret
    movsd   qword ptr [rdi + ENT_VX], xmm0
    movsd   qword ptr [rdi + ENT_VY], xmm1
    movsd   qword ptr [rdi + ENT_VZ], xmm2
.Lesm_ret:
    ret

.global entity_add_motion
.type entity_add_motion, @function
entity_add_motion:
    test    rdi, rdi
    jz      .Leam_ret
    movsd   xmm3, qword ptr [rdi + ENT_VX]
    addsd   xmm3, xmm0
    movsd   qword ptr [rdi + ENT_VX], xmm3
    movsd   xmm3, qword ptr [rdi + ENT_VY]
    addsd   xmm3, xmm1
    movsd   qword ptr [rdi + ENT_VY], xmm3
    movsd   xmm3, qword ptr [rdi + ENT_VZ]
    addsd   xmm3, xmm2
    movsd   qword ptr [rdi + ENT_VZ], xmm3
.Leam_ret:
    ret

.global entity_set_rotation
.type entity_set_rotation, @function
entity_set_rotation:
    test    rdi, rdi
    jz      .Lesr_ret
    cvtsd2ss xmm2, xmm0
    movss   dword ptr [rdi + ENT_YAW], xmm2
    cvtsd2ss xmm3, xmm1
    movss   dword ptr [rdi + ENT_PITCH], xmm3
.Lesr_ret:
    ret

.global entity_rotate
.type entity_rotate, @function
entity_rotate:
    # rdi=entity, xmm0=dyaw, xmm1=dpitch
    test    rdi, rdi
    jz      .Ler_ret
    push    rbx
    sub     rsp, 16
    mov     rbx, rdi
    movsd   qword ptr [rsp], xmm0
    movsd   qword ptr [rsp + 8], xmm1
    movss   xmm0, dword ptr [rbx + ENT_YAW]
    cvtss2sd xmm0, xmm0
    addsd   xmm0, qword ptr [rsp]
    call    entity_wrap_yaw
    cvtsd2ss xmm0, xmm0
    movss   dword ptr [rbx + ENT_YAW], xmm0
    movss   xmm0, dword ptr [rbx + ENT_PITCH]
    cvtss2sd xmm0, xmm0
    addsd   xmm0, qword ptr [rsp + 8]
    call    entity_clamp_pitch
    cvtsd2ss xmm0, xmm0
    movss   dword ptr [rbx + ENT_PITCH], xmm0
    add     rsp, 16
    pop     rbx
.Ler_ret:
    ret

# internal: wrap yaw double into [-180,180), xmm0 in/out
.type entity_wrap_yaw, @function
entity_wrap_yaw:
.Lewy_hi:
    ucomisd xmm0, qword ptr [rip + ent_180]
    jb      .Lewy_lo
    subsd   xmm0, qword ptr [rip + ent_360]
    jmp     .Lewy_hi
.Lewy_lo:
    ucomisd xmm0, qword ptr [rip + ent_neg180]
    jae     .Lewy_done
    addsd   xmm0, qword ptr [rip + ent_360]
    jmp     .Lewy_lo
.Lewy_done:
    ret

# internal: clamp pitch double into [-90,90], xmm0 in/out
.type entity_clamp_pitch, @function
entity_clamp_pitch:
    ucomisd xmm0, qword ptr [rip + ent_90]
    jbe     .Lecp_low
    movsd   xmm0, qword ptr [rip + ent_90]
    ret
.Lecp_low:
    ucomisd xmm0, qword ptr [rip + ent_neg90]
    jae     .Lecp_done
    movsd   xmm0, qword ptr [rip + ent_neg90]
.Lecp_done:
    ret

.macro ENT_SET_F name, off
.global \name
.type \name, @function
\name:
    test    rdi, rdi
    jz      .Lesf_end_\@
    cvtsd2ss xmm1, xmm0
    movss   dword ptr [rdi + \off], xmm1
.Lesf_end_\@:
    ret
.endm

ENT_SET_F entity_set_width, ENT_WIDTH
ENT_SET_F entity_set_height, ENT_HEIGHT

.global entity_set_on_ground
.type entity_set_on_ground, @function
entity_set_on_ground:
    test    rdi, rdi
    jz      .Lesog_fail
    test    esi, esi
    jz      .Lesog_clear
    or      dword ptr [rdi + ENT_FLAGS], ETF_ON_GROUND
    mov     eax, 1
    ret
.Lesog_clear:
    and     dword ptr [rdi + ENT_FLAGS], ~ETF_ON_GROUND
    mov     eax, 1
    ret
.Lesog_fail:
    xor     eax, eax
    ret

.global entity_is_on_ground
.type entity_is_on_ground, @function
entity_is_on_ground:
    xor     eax, eax
    test    rdi, rdi
    jz      .Leiog_ret
    test    dword ptr [rdi + ENT_FLAGS], ETF_ON_GROUND
    setne   al
.Leiog_ret:
    ret

.global entity_set_no_gravity
.type entity_set_no_gravity, @function
entity_set_no_gravity:
    test    rdi, rdi
    jz      .Lesng_fail
    test    esi, esi
    jz      .Lesng_clear
    or      dword ptr [rdi + ENT_FLAGS], ETF_NO_GRAVITY
    mov     eax, 1
    ret
.Lesng_clear:
    and     dword ptr [rdi + ENT_FLAGS], ~ETF_NO_GRAVITY
    mov     eax, 1
    ret
.Lesng_fail:
    xor     eax, eax
    ret

.global entity_has_no_gravity
.type entity_has_no_gravity, @function
entity_has_no_gravity:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lehng_ret
    test    dword ptr [rdi + ENT_FLAGS], ETF_NO_GRAVITY
    setne   al
.Lehng_ret:
    ret

.global entity_is_removed
.type entity_is_removed, @function
entity_is_removed:
    xor     eax, eax
    test    rdi, rdi
    jz      .Leir_ret
    test    dword ptr [rdi + ENT_FLAGS], ETF_REMOVED
    setne   al
.Leir_ret:
    ret

.global entity_discard
.type entity_discard, @function
entity_discard:
    test    rdi, rdi
    jz      .Led_ret
    or      dword ptr [rdi + ENT_FLAGS], ETF_REMOVED
.Led_ret:
    ret

.global entity_tick
.type entity_tick, @function
entity_tick:
    xor     eax, eax
    test    rdi, rdi
    jz      .Let_ret
    test    dword ptr [rdi + ENT_FLAGS], ETF_REMOVED
    jnz     .Let_age
    inc     dword ptr [rdi + ENT_AGE]
    mov     eax, dword ptr [rdi + ENT_FIRE]
    test    eax, eax
    jle     .Let_air
    dec     dword ptr [rdi + ENT_FIRE]
.Let_air:
    mov     eax, dword ptr [rdi + ENT_AIR]
    cmp     eax, 300
    jge     .Let_age
    inc     dword ptr [rdi + ENT_AIR]
.Let_age:
    mov     eax, dword ptr [rdi + ENT_AGE]
.Let_ret:
    ret

.global entity_aabb
.type entity_aabb, @function
entity_aabb:
    # rdi=entity, rsi=out48: minx,miny,minz,maxx,maxy,maxz doubles
    test    rdi, rdi
    jz      .Leaa_ret
    test    rsi, rsi
    jz      .Leaa_ret
    movss   xmm0, dword ptr [rdi + ENT_WIDTH]
    cvtss2sd xmm0, xmm0
    mulsd   xmm0, qword ptr [rip + ent_half]
    movsd   xmm1, qword ptr [rdi + ENT_X]
    movsd   xmm2, qword ptr [rdi + ENT_Y]
    movsd   xmm3, qword ptr [rdi + ENT_Z]
    movsd   xmm6, xmm1
    subsd   xmm6, xmm0
    movsd   qword ptr [rsi + 0], xmm6
    movsd   qword ptr [rsi + 8], xmm2
    movsd   xmm6, xmm3
    subsd   xmm6, xmm0
    movsd   qword ptr [rsi + 16], xmm6
    addsd   xmm1, xmm0
    movsd   qword ptr [rsi + 24], xmm1
    movss   xmm7, dword ptr [rdi + ENT_HEIGHT]
    cvtss2sd xmm7, xmm7
    addsd   xmm2, xmm7
    movsd   qword ptr [rsi + 32], xmm2
    addsd   xmm3, xmm0
    movsd   qword ptr [rsi + 40], xmm3
.Leaa_ret:
    ret

.global entity_eye_y
.type entity_eye_y, @function
entity_eye_y:
    pxor    xmm0, xmm0
    test    rdi, rdi
    jz      .Leey_ret
    movss   xmm0, dword ptr [rdi + ENT_HEIGHT]
    cvtss2sd xmm0, xmm0
    mulsd   xmm0, qword ptr [rip + ent_eye_factor]
    addsd   xmm0, qword ptr [rdi + ENT_Y]
.Leey_ret:
    ret

.global entity_distance_sqr_to
.type entity_distance_sqr_to, @function
entity_distance_sqr_to:
    # rdi=entity, xmm0=x, xmm1=y, xmm2=z -> xmm0
    pxor    xmm3, xmm3
    test    rdi, rdi
    jz      .Leds_ret
    movsd   xmm3, qword ptr [rdi + ENT_X]
    subsd   xmm3, xmm0
    mulsd   xmm3, xmm3
    movsd   xmm4, qword ptr [rdi + ENT_Y]
    subsd   xmm4, xmm1
    mulsd   xmm4, xmm4
    addsd   xmm3, xmm4
    movsd   xmm4, qword ptr [rdi + ENT_Z]
    subsd   xmm4, xmm2
    mulsd   xmm4, xmm4
    addsd   xmm3, xmm4
.Leds_ret:
    movsd   xmm0, xmm3
    ret

.global entity_distance_to
.type entity_distance_to, @function
entity_distance_to:
    sub     rsp, 8
    call    entity_distance_sqr_to
    sqrtsd  xmm0, xmm0
    add     rsp, 8
    ret

.global entity_facing_dir
.type entity_facing_dir, @function
entity_facing_dir:
    # yaw 0 => SOUTH(3), 90 => WEST(4), +-180 => NORTH(2), -90 => EAST(5)
    mov     eax, 2                  # NORTH default
    test    rdi, rdi
    jz      .Lefd_ret
    movss   xmm0, dword ptr [rdi + ENT_YAW]
    cvtss2sd xmm0, xmm0
    call    entity_wrap_yaw
    ucomisd xmm0, qword ptr [rip + ent_neg135]
    jb      .Lefd_west_test
    ucomisd xmm0, qword ptr [rip + ent_neg45]
    jb      .Lefd_east
    ucomisd xmm0, qword ptr [rip + ent_45]
    jb      .Lefd_south
    ucomisd xmm0, qword ptr [rip + ent_135]
    jb      .Lefd_west
    mov     eax, 2                  # NORTH
    ret
.Lefd_west_test:
    # [-180,-135) => NORTH, but wrapping already yields >= -180
    mov     eax, 2
    ret
.Lefd_east:
    mov     eax, 5
    ret
.Lefd_south:
    mov     eax, 3
    ret
.Lefd_west:
    mov     eax, 4
.Lefd_ret:
    ret

# ---------- EntityManager ----------
.global em_create
.type em_create, @function
em_create:
    push    rbx
    mov     edi, EM_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lemc_fail
    mov     rbx, rax
    mov     rdi, rax
    xor     esi, esi
    mov     edx, EM_SIZE
    call    rt_memset
    mov     dword ptr [rbx + EM_CAP], EM_INIT_CAP
    mov     edi, EM_INIT_CAP * 8
    call    rt_alloc
    test    rax, rax
    jz      .Lemc_fail
    mov     qword ptr [rbx + EM_ENTRIES], rax
    mov     qword ptr [rbx + EM_NEXTID], 1
    mov     rax, rbx
    pop     rbx
    ret
.Lemc_fail:
    xor     eax, eax
    pop     rbx
    ret

.global em_count
.type em_count, @function
em_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lemcnt_ret
    mov     eax, dword ptr [rdi + EM_COUNT]
.Lemcnt_ret:
    ret

.global em_at
.type em_at, @function
em_at:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lemat_ret
    test    esi, esi
    js      .Lemat_ret
    cmp     esi, dword ptr [rdi + EM_COUNT]
    jae     .Lemat_ret
    mov     rax, qword ptr [rdi + EM_ENTRIES]
    mov     rax, qword ptr [rax + rsi*8]
.Lemat_ret:
    ret

.global em_find_by_id
.type em_find_by_id, @function
em_find_by_id:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lemfbi_ret
    mov     r8, qword ptr [rdi + EM_ENTRIES]
    mov     ecx, dword ptr [rdi + EM_COUNT]
    xor     r9d, r9d
.Lemfbi_loop:
    cmp     r9d, ecx
    jae     .Lemfbi_none
    mov     rax, qword ptr [r8 + r9*8]
    test    rax, rax
    jz      .Lemfbi_next
    cmp     dword ptr [rax + ENT_ID], esi
    je      .Lemfbi_found
.Lemfbi_next:
    inc     r9d
    jmp     .Lemfbi_loop
.Lemfbi_found:
    mov     eax, r9d
    jmp     .Lemfbi_ret
.Lemfbi_none:
    mov     eax, -1
.Lemfbi_ret:
    ret

.global em_get_by_id
.type em_get_by_id, @function
em_get_by_id:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lemgbi_ret
    push    rbx
    mov     rbx, rdi
    call    em_find_by_id
    test    eax, eax
    js      .Lemgbi_pop
    mov     ecx, eax
    mov     rax, qword ptr [rbx + EM_ENTRIES]
    mov     rax, qword ptr [rax + rcx*8]
.Lemgbi_pop:
    pop     rbx
.Lemgbi_ret:
    ret

.global em_add
.type em_add, @function
em_add:
    push    rbx
    push    r12
    push    r13
    push    r14
    test    rdi, rdi
    jz      .Lema_fail
    test    rsi, rsi
    jz      .Lema_fail
    mov     rbx, rdi
    mov     r12, rsi
    cmp     qword ptr [rbx + EM_NEXTID], 0
    jne     .Lema_check_id
    mov     qword ptr [rbx + EM_NEXTID], 1
.Lema_check_id:
    cmp     dword ptr [r12 + ENT_ID], 0
    jne     .Lema_cap
    mov     eax, dword ptr [rbx + EM_NEXTID]
    mov     dword ptr [r12 + ENT_ID], eax
    inc     dword ptr [rbx + EM_NEXTID]
.Lema_cap:
    mov     eax, dword ptr [rbx + EM_COUNT]
    cmp     eax, dword ptr [rbx + EM_CAP]
    jb      .Lema_append
    mov     r13d, dword ptr [rbx + EM_CAP]
    shl     r13d, 1
    mov     edi, r13d
    shl     rdi, 3
    call    rt_alloc
    test    rax, rax
    jz      .Lema_fail
    mov     rdi, rax
    mov     rsi, qword ptr [rbx + EM_ENTRIES]
    mov     edx, dword ptr [rbx + EM_COUNT]
    shl     rdx, 3
    mov     r14, rax
    call    rt_memcpy
    mov     qword ptr [rbx + EM_ENTRIES], r14
    mov     dword ptr [rbx + EM_CAP], r13d
.Lema_append:
    mov     eax, dword ptr [rbx + EM_COUNT]
    mov     rcx, qword ptr [rbx + EM_ENTRIES]
    mov     qword ptr [rcx + rax*8], r12
    mov     r13d, eax
    inc     eax
    mov     dword ptr [rbx + EM_COUNT], eax
    mov     eax, r13d
    jmp     .Lema_ret
.Lema_fail:
    mov     eax, -1
.Lema_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global em_remove_at
.type em_remove_at, @function
em_remove_at:
    mov     eax, 0
    test    rdi, rdi
    jz      .Lemra_ret
    test    esi, esi
    js      .Lemra_ret
    cmp     esi, dword ptr [rdi + EM_COUNT]
    jae     .Lemra_ret
    mov     ecx, dword ptr [rdi + EM_COUNT]
    dec     ecx
    mov     r8, qword ptr [rdi + EM_ENTRIES]
    mov     eax, esi
    cmp     esi, ecx
    je      .Lemra_shrink
    mov     r9, qword ptr [r8 + rcx*8]
    mov     qword ptr [r8 + rax*8], r9
.Lemra_shrink:
    mov     dword ptr [rdi + EM_COUNT], ecx
    mov     eax, 1
.Lemra_ret:
    ret

.global em_remove_by_id
.type em_remove_by_id, @function
em_remove_by_id:
    mov     eax, 0
    test    rdi, rdi
    jz      .Lemrbi_ret
    push    rbx
    mov     rbx, rdi
    call    em_find_by_id
    test    eax, eax
    js      .Lemrbi_pop
    mov     rdi, rbx
    mov     esi, eax
    pop     rbx
    jmp     em_remove_at
.Lemrbi_pop:
    pop     rbx
.Lemrbi_ret:
    ret

.global em_tick_all
.type em_tick_all, @function
em_tick_all:
    test    rdi, rdi
    jz      .Lemta_bad
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    xor     r12d, r12d
    xor     r13d, r13d
.Lemta_loop:
    cmp     r12d, dword ptr [rbx + EM_COUNT]
    jae     .Lemta_done
    mov     rax, qword ptr [rbx + EM_ENTRIES]
    mov     rdi, qword ptr [rax + r12*8]
    test    rdi, rdi
    jz      .Lemta_next
    call    entity_tick
    inc     r13d
.Lemta_next:
    inc     r12d
    jmp     .Lemta_loop
.Lemta_done:
    mov     eax, r13d
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lemta_bad:
    mov     eax, -1
    ret

.global em_clear
.type em_clear, @function
em_clear:
    test    rdi, rdi
    jz      .Lemcl_ret
    mov     dword ptr [rdi + EM_COUNT], 0
.Lemcl_ret:
    ret

.global em_alive_count
.type em_alive_count, @function
em_alive_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lemac_ret
    xor     ecx, ecx
    xor     edx, edx
    mov     r8, qword ptr [rdi + EM_ENTRIES]
.Lemac_loop:
    cmp     ecx, dword ptr [rdi + EM_COUNT]
    jae     .Lemac_done
    mov     r9, qword ptr [r8 + rcx*8]
    test    r9, r9
    jz      .Lemac_next
    test    dword ptr [r9 + ENT_FLAGS], ETF_REMOVED
    jnz     .Lemac_next
    inc     edx
.Lemac_next:
    inc     ecx
    jmp     .Lemac_loop
.Lemac_done:
    mov     eax, edx
.Lemac_ret:
    ret

.section .note.GNU-stack,"",@progbits
