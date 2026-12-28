.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 phase 21 - Cauldron (empty / water / lava / powder snow / dye)
#
# Cauldron (16 bytes):
#   +0 kind dword: 0 empty, 1 water, 2 lava, 3 powder_snow, 4 dye-filled
#   +4 level dword: water/powder snow 1..3, lava 1, dye 1, empty 0
#   +8 color dword: dye color 0..15 when kind 4, otherwise 0
#   +12 reserved dword 0
#
# Wire (24 bytes):
#   +0  magic 0x31444C43 ("CLD1")
#   +4  kind
#   +8  level
#   +12 color
#   +16 reserved 8 bytes zero
#
# API:
#   cauldron_create() -> ptr
#   cauldron_set_water(rdi, esi level 1..3) -> 1/0
#   cauldron_set_lava(rdi) -> 1/0 (only if empty)
#   cauldron_set_powder_snow(rdi, esi level 1..3) -> 1/0 (only if empty/water?)
#   cauldron_add_dye(rdi, esi color 0..15) -> 1/0 (water with level >= 1)
#   cauldron_bottle_fill(rdi) -> 1 water consumed / 0 not available / -1 invalid
#   cauldron_bottle_empty(rdi) -> 1 level increased / 0 full or wrong kind / -1 invalid
#   cauldron_drain_one(rdi) -> 1 drained / 0 not drainable / -1 invalid
#   cauldron_empty(rdi) -> void
#   cauldron_get_kind(rdi) -> eax / -1
#   cauldron_get_level(rdi) -> eax / -1
#   cauldron_get_color(rdi) -> eax / -1
#   cauldron_copy(rdi dst, rsi src) -> 1/0
#   cauldron_equals(rdi, rsi) -> 1/0
#   cauldron_clear(rdi) -> void
#   cauldron_serialize(rdi, rsi out, edx cap) -> 24/0
#   cauldron_deserialize(rdi buf, rsi len) -> rax ptr / 0
# ---------------------------------------------------------------------------

.equ CL_KIND, 0
.equ CL_LEVEL, 4
.equ CL_COLOR, 8
.equ CL_BYTES, 16
.equ CL_WIRE, 24

.section .text

.global cauldron_create
.type cauldron_create, @function
cauldron_create:
    sub     rsp, 8
    mov     edi, CL_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Lcdc_ret
    mov     rdi, rax
    xor     esi, esi
    mov     edx, CL_BYTES
    call    rt_memset
.Lcdc_ret:
    add     rsp, 8
    ret

# internal: reset to empty (rdi ptr)
.type cauldron_reset, @function
cauldron_reset:
    mov     dword ptr [rdi + CL_KIND], 0
    mov     dword ptr [rdi + CL_LEVEL], 0
    mov     dword ptr [rdi + CL_COLOR], 0
    mov     dword ptr [rdi + 12], 0
    ret

.global cauldron_set_water
.type cauldron_set_water, @function
# rdi=cauldron, esi=level 1..3 -> 1/0 (requires empty or water)
cauldron_set_water:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcsw_ret
    cmp     esi, 1
    jb      .Lcsw_ret
    cmp     esi, 3
    ja      .Lcsw_ret
    mov     ecx, dword ptr [rdi + CL_KIND]
    test    ecx, ecx
    jz      .Lcsw_ok
    cmp     ecx, 1
    jne     .Lcsw_ret
.Lcsw_ok:
    mov     dword ptr [rdi + CL_KIND], 1
    mov     dword ptr [rdi + CL_LEVEL], esi
    mov     dword ptr [rdi + CL_COLOR], 0
    mov     eax, 1
.Lcsw_ret:
    ret

.global cauldron_set_lava
.type cauldron_set_lava, @function
# rdi=cauldron -> 1/0 (only if empty)
cauldron_set_lava:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcsl_ret
    cmp     dword ptr [rdi + CL_KIND], 0
    jne     .Lcsl_ret
    cmp     dword ptr [rdi + CL_LEVEL], 0
    jne     .Lcsl_ret
    mov     dword ptr [rdi + CL_KIND], 2
    mov     dword ptr [rdi + CL_LEVEL], 1
    mov     dword ptr [rdi + CL_COLOR], 0
    mov     eax, 1
.Lcsl_ret:
    ret

.global cauldron_set_powder_snow
.type cauldron_set_powder_snow, @function
# rdi=cauldron, esi=level 1..3 -> 1/0 (only if empty/powder_snow)
cauldron_set_powder_snow:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcsp_ret
    cmp     esi, 1
    jb      .Lcsp_ret
    cmp     esi, 3
    ja      .Lcsp_ret
    mov     ecx, dword ptr [rdi + CL_KIND]
    test    ecx, ecx
    jz      .Lcsp_ok
    cmp     ecx, 3
    jne     .Lcsp_ret
.Lcsp_ok:
    mov     dword ptr [rdi + CL_KIND], 3
    mov     dword ptr [rdi + CL_LEVEL], esi
    mov     dword ptr [rdi + CL_COLOR], 0
    mov     eax, 1
.Lcsp_ret:
    ret

.global cauldron_add_dye
.type cauldron_add_dye, @function
# rdi=cauldron, esi=color 0..15 -> 1/0 (requires water)
cauldron_add_dye:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lcad_ret
    test    esi, esi
    js      .Lcad_ret
    cmp     esi, 15
    ja      .Lcad_ret
    cmp     dword ptr [rdi + CL_KIND], 1
    jne     .Lcad_ret
    mov     ecx, dword ptr [rdi + CL_LEVEL]
    cmp     ecx, 1
    jb      .Lcad_ret
    cmp     ecx, 3
    ja      .Lcad_ret
    mov     dword ptr [rdi + CL_KIND], 4
    mov     dword ptr [rdi + CL_LEVEL], 1
    mov     dword ptr [rdi + CL_COLOR], esi
    mov     eax, 1
.Lcad_ret:
    ret

.global cauldron_bottle_fill
.type cauldron_bottle_fill, @function
# rdi=cauldron -> 1 consumed one water level, 0 unavailable, -1 invalid
cauldron_bottle_fill:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lcbf_ret
    cmp     dword ptr [rdi + CL_KIND], 1
    jne     .Lcbf_no
    mov     ecx, dword ptr [rdi + CL_LEVEL]
    cmp     ecx, 1
    jb      .Lcbf_no
    cmp     ecx, 3
    ja      .Lcbf_no
    dec     ecx
    test    ecx, ecx
    jz      .Lcbf_empty
    mov     dword ptr [rdi + CL_LEVEL], ecx
    mov     eax, 1
    ret
.Lcbf_empty:
    mov     dword ptr [rdi + CL_KIND], 0
    mov     dword ptr [rdi + CL_LEVEL], 0
    mov     dword ptr [rdi + CL_COLOR], 0
    mov     eax, 1
    ret
.Lcbf_no:
    xor     eax, eax
.Lcbf_ret:
    ret

.global cauldron_bottle_empty
.type cauldron_bottle_empty, @function
# rdi=cauldron -> 1 level increased, 0 full or wrong kind, -1 invalid
cauldron_bottle_empty:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lcbe_ret
    mov     edx, dword ptr [rdi + CL_KIND]
    cmp     edx, 1
    je      .Lcbe_kind_ok
    cmp     edx, 3
    jne     .Lcbe_no
.Lcbe_kind_ok:
    mov     ecx, dword ptr [rdi + CL_LEVEL]
    cmp     ecx, 1
    jb      .Lcbe_no
    cmp     ecx, 3
    jae     .Lcbe_no
    inc     ecx
    mov     dword ptr [rdi + CL_LEVEL], ecx
    mov     eax, 1
    ret
.Lcbe_no:
    xor     eax, eax
.Lcbe_ret:
    ret

.global cauldron_drain_one
.type cauldron_drain_one, @function
# rdi=cauldron -> 1 drained, 0 not drainable, -1 invalid
cauldron_drain_one:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lcdo_ret
    mov     ecx, dword ptr [rdi + CL_KIND]
    cmp     ecx, 1
    je      .Lcdo_water
    cmp     ecx, 3
    je      .Lcdo_powder
    xor     eax, eax
    ret
.Lcdo_water:
.Lcdo_powder:
    mov     edx, dword ptr [rdi + CL_LEVEL]
    cmp     edx, 1
    jb      .Lcdo_no
    cmp     edx, 3
    ja      .Lcdo_no
    dec     edx
    test    edx, edx
    jz      .Lcdo_empty
    mov     dword ptr [rdi + CL_LEVEL], edx
    mov     eax, 1
    ret
.Lcdo_empty:
    mov     rdi, rdi
    call    cauldron_reset
    mov     eax, 1
    ret
.Lcdo_no:
    xor     eax, eax
.Lcdo_ret:
    ret

.global cauldron_empty
.type cauldron_empty, @function
cauldron_empty:
    test    rdi, rdi
    jz      .Lcem_ret
    jmp     cauldron_reset
.Lcem_ret:
    ret

# helper get dword rdi=obj, esi=offset -> eax/-1
.type cl_get, @function
cl_get:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lcg_ret
    mov     eax, dword ptr [rdi + rsi]
.Lcg_ret:
    ret

.global cauldron_get_kind
.type cauldron_get_kind, @function
cauldron_get_kind:
    xor     esi, esi
    jmp     cl_get

.global cauldron_get_level
.type cauldron_get_level, @function
cauldron_get_level:
    mov     esi, CL_LEVEL
    jmp     cl_get

.global cauldron_get_color
.type cauldron_get_color, @function
cauldron_get_color:
    mov     esi, CL_COLOR
    jmp     cl_get

# internal validate -> 1/0
.type cauldron_validate, @function
cauldron_validate:
    test    rdi, rdi
    jz      .Lcv_bad
    cmp     dword ptr [rdi + 12], 0
    jne     .Lcv_bad
    mov     ecx, dword ptr [rdi + CL_KIND]
    mov     edx, dword ptr [rdi + CL_LEVEL]
    mov     r8d, dword ptr [rdi + CL_COLOR]
    cmp     ecx, 0
    je      .Lcv_empty
    cmp     ecx, 1
    je      .Lcv_water
    cmp     ecx, 2
    je      .Lcv_lava
    cmp     ecx, 3
    je      .Lcv_powder
    cmp     ecx, 4
    je      .Lcv_dye
    jmp     .Lcv_bad
.Lcv_empty:
    cmp     edx, 0
    jne     .Lcv_bad
    cmp     r8d, 0
    jne     .Lcv_bad
    jmp     .Lcv_ok
.Lcv_water:
.Lcv_powder:
    cmp     edx, 1
    jb      .Lcv_bad
    cmp     edx, 3
    ja      .Lcv_bad
    cmp     r8d, 0
    jne     .Lcv_bad
    jmp     .Lcv_ok
.Lcv_lava:
    cmp     edx, 1
    jne     .Lcv_bad
    cmp     r8d, 0
    jne     .Lcv_bad
    jmp     .Lcv_ok
.Lcv_dye:
    cmp     edx, 1
    jne     .Lcv_bad
    cmp     r8d, 15
    ja      .Lcv_bad
    jmp     .Lcv_ok
.Lcv_ok:
    mov     eax, 1
    ret
.Lcv_bad:
    xor     eax, eax
    ret

.global cauldron_copy
.type cauldron_copy, @function
# rdi=dst, rsi=src -> 1/0
cauldron_copy:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lccp_ret
    test    rsi, rsi
    jz      .Lccp_ret
    cmp     rdi, rsi
    je      .Lccp_one
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     rdi, rsi
    call    cauldron_validate
    test    eax, eax
    jz      .Lccp_bad2
    mov     eax, dword ptr [r12]
    mov     dword ptr [rbx], eax
    mov     eax, dword ptr [r12 + 4]
    mov     dword ptr [rbx + 4], eax
    mov     eax, dword ptr [r12 + 8]
    mov     dword ptr [rbx + 8], eax
    mov     dword ptr [rbx + 12], 0
    mov     eax, 1
.Lccp_bad2:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lccp_one:
    mov     eax, 1
.Lccp_ret:
    ret

.global cauldron_equals
.type cauldron_equals, @function
cauldron_equals:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lceq_ret
    test    rsi, rsi
    jz      .Lceq_ret
    mov     ecx, dword ptr [rdi]
    cmp     ecx, dword ptr [rsi]
    jne     .Lceq_ret
    mov     ecx, dword ptr [rdi + 4]
    cmp     ecx, dword ptr [rsi + 4]
    jne     .Lceq_ret
    mov     ecx, dword ptr [rdi + 8]
    cmp     ecx, dword ptr [rsi + 8]
    jne     .Lceq_ret
    mov     eax, 1
.Lceq_ret:
    ret

.global cauldron_clear
.type cauldron_clear, @function
cauldron_clear:
    test    rdi, rdi
    jz      .Lccl_ret
    xor     esi, esi
    mov     edx, CL_BYTES
    jmp     rt_memset
.Lccl_ret:
    ret

.global cauldron_serialize
.type cauldron_serialize, @function
# rdi=cauldron, rsi=out, edx=cap -> 24/0
cauldron_serialize:
    push    rbx
    push    rbp
    push    r12
    mov     rbx, rdi
    mov     rbp, rsi
    mov     r12d, edx
    xor     eax, eax
    test    rbx, rbx
    jz      .Lcser_ret
    test    rbp, rbp
    jz      .Lcser_ret
    cmp     r12d, CL_WIRE
    jb      .Lcser_ret
    mov     rdi, rbx
    call    cauldron_validate
    test    eax, eax
    jz      .Lcser_bad
    mov     rdi, rbp
    xor     esi, esi
    mov     edx, CL_WIRE
    call    rt_memset
    mov     dword ptr [rbp], 0x31444C43
    mov     eax, dword ptr [rbx + CL_KIND]
    mov     dword ptr [rbp + 4], eax
    mov     eax, dword ptr [rbx + CL_LEVEL]
    mov     dword ptr [rbp + 8], eax
    mov     eax, dword ptr [rbx + CL_COLOR]
    mov     dword ptr [rbp + 12], eax
    mov     eax, CL_WIRE
    jmp     .Lcser_ret
.Lcser_bad:
    xor     eax, eax
.Lcser_ret:
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global cauldron_deserialize
.type cauldron_deserialize, @function
# rdi=buf, rsi=len -> rax ptr or 0
cauldron_deserialize:
    push    rbx
    push    rbp
    push    r12
    mov     rbx, rdi
    mov     rbp, rsi
    xor     eax, eax
    test    rbx, rbx
    jz      .Lcde_ret
    cmp     rbp, CL_WIRE
    jb      .Lcde_ret
    cmp     dword ptr [rbx], 0x31444C43
    jne     .Lcde_ret
    # validate wire fields (kind, level, color)
    mov     ecx, dword ptr [rbx + 4]
    mov     edx, dword ptr [rbx + 8]
    mov     r8d, dword ptr [rbx + 12]
    cmp     ecx, 0
    je      .Lcde_empty
    cmp     ecx, 1
    je      .Lcde_water
    cmp     ecx, 2
    je      .Lcde_lava
    cmp     ecx, 3
    je      .Lcde_powder
    cmp     ecx, 4
    je      .Lcde_dye
    jmp     .Lcde_bad
.Lcde_empty:
    cmp     edx, 0
    jne     .Lcde_bad
    cmp     r8d, 0
    jne     .Lcde_bad
    jmp     .Lcde_alloc
.Lcde_water:
.Lcde_powder:
    cmp     edx, 1
    jb      .Lcde_bad
    cmp     edx, 3
    ja      .Lcde_bad
    cmp     r8d, 0
    jne     .Lcde_bad
    jmp     .Lcde_alloc
.Lcde_lava:
    cmp     edx, 1
    jne     .Lcde_bad
    cmp     r8d, 0
    jne     .Lcde_bad
    jmp     .Lcde_alloc
.Lcde_dye:
    cmp     edx, 1
    jne     .Lcde_bad
    cmp     r8d, 15
    ja      .Lcde_bad
.Lcde_alloc:
    mov     edi, CL_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Lcde_ret
    mov     r12, rax
    mov     rdi, r12
    xor     esi, esi
    mov     edx, CL_BYTES
    call    rt_memset
    mov     eax, dword ptr [rbx + 4]
    mov     dword ptr [r12 + CL_KIND], eax
    mov     eax, dword ptr [rbx + 8]
    mov     dword ptr [r12 + CL_LEVEL], eax
    mov     eax, dword ptr [rbx + 12]
    mov     dword ptr [r12 + CL_COLOR], eax
    mov     dword ptr [r12 + 12], 0
    mov     rax, r12
    jmp     .Lcde_ret
.Lcde_bad:
    xor     eax, eax
.Lcde_ret:
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
