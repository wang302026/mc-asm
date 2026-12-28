.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 phase 18 - Firework rocket explosion metadata
#
# Firework (40 bytes):
#   +0  flight dword 0..3
#   +4  shape dword 0..4 (0 small_ball, 1 large_ball, 2 star, 3 creeper, 4 burst)
#   +8  trail dword 0/1
#   +12 twinkle dword 0/1
#   +16 colorCount dword 0..8
#   +20 fadeCount dword 0..8
#   +24 colors[8] bytes (dye color 0..15)
#   +32 fadeColors[8] bytes (dye color 0..15)
#   total 40
#
# Wire (48 bytes):
#   +0  magic 0x314B5746 ("FWK1")
#   +4  flight
#   +8  shape
#   +12 trail
#   +16 twinkle
#   +20 colorCount
#   +24 fadeCount
#   +28 colors[8]
#   +36 fadeColors[8]
#   +44 reserved dword 0
#
# API:
#   firework_create() -> ptr
#   firework_set_flight(rdi, esi 0..3) -> 1/0
#   firework_set_shape(rdi, esi 0..4) -> 1/0
#   firework_set_trail(rdi, esi 0/1) -> 1/0
#   firework_set_twinkle(rdi, esi 0/1) -> 1/0
#   firework_add_color(rdi, esi color 0..15) -> 1/0
#   firework_add_fade(rdi, esi color 0..15) -> 1/0
#   firework_get_color(rdi, esi idx) -> eax 0..15 / -1
#   firework_get_fade(rdi, esi idx) -> eax 0..15 / -1
#   firework_get_flight(rdi) -> eax / -1
#   firework_get_shape(rdi) -> eax / -1
#   firework_get_trail(rdi) -> eax / -1
#   firework_get_twinkle(rdi) -> eax / -1
#   firework_clear_colors(rdi) -> 1/0
#   firework_clear_fades(rdi) -> 1/0
#   firework_copy(rdi dst, rsi src) -> 1/0
#   firework_equals(rdi, rsi) -> 1/0
#   firework_clear(rdi) -> void
#   firework_serialize(rdi, rsi out, edx cap) -> 48/0
#   firework_deserialize(rdi buf, rsi len) -> rax firework / 0
# ---------------------------------------------------------------------------

.equ FW_FLIGHT, 0
.equ FW_SHAPE, 4
.equ FW_TRAIL, 8
.equ FW_TWINKLE, 12
.equ FW_CCOUNT, 16
.equ FW_FCOUNT, 20
.equ FW_COLORS, 24
.equ FW_FADES, 32
.equ FW_MAX, 8
.equ FW_BYTES, 40
.equ FW_WIRE, 48

.section .text

.global firework_create
.type firework_create, @function
firework_create:
    sub     rsp, 8
    mov     edi, FW_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Lfwc_ret
    mov     rdi, rax
    xor     esi, esi
    mov     edx, FW_BYTES
    call    rt_memset
.Lfwc_ret:
    add     rsp, 8
    ret

# helper: simple bounded dword setter
# rdi=obj, esi=value, edx=max, ecx=offset -> 1/0
.type fw_set_dword, @function
fw_set_dword:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lfsd_ret
    test    esi, esi
    js      .Lfsd_ret
    cmp     esi, edx
    ja      .Lfsd_ret
    mov     dword ptr [rdi + rcx], esi
    mov     eax, 1
.Lfsd_ret:
    ret

.global firework_set_flight
.type firework_set_flight, @function
firework_set_flight:
    mov     edx, 3
    xor     ecx, ecx
    jmp     fw_set_dword

.global firework_set_shape
.type firework_set_shape, @function
firework_set_shape:
    mov     edx, 4
    mov     ecx, FW_SHAPE
    jmp     fw_set_dword

.global firework_set_trail
.type firework_set_trail, @function
firework_set_trail:
    mov     edx, 1
    mov     ecx, FW_TRAIL
    jmp     fw_set_dword

.global firework_set_twinkle
.type firework_set_twinkle, @function
firework_set_twinkle:
    mov     edx, 1
    mov     ecx, FW_TWINKLE
    jmp     fw_set_dword

# helper: append color; rdi=fw, esi=color, edx=count offset, ecx=array offset
.type fw_add_color, @function
fw_add_color:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lfac_ret
    test    esi, esi
    js      .Lfac_ret
    cmp     esi, 15
    ja      .Lfac_ret
    mov     r8d, dword ptr [rdi + rdx]
    cmp     r8d, FW_MAX
    jae     .Lfac_ret
    test    r8d, r8d
    js      .Lfac_ret
    mov     r9d, ecx
    add     r9, rdi
    mov     byte ptr [r9 + r8], sil
    inc     r8d
    mov     dword ptr [rdi + rdx], r8d
    mov     eax, 1
.Lfac_ret:
    ret

.global firework_add_color
.type firework_add_color, @function
firework_add_color:
    mov     edx, FW_CCOUNT
    mov     ecx, FW_COLORS
    jmp     fw_add_color

.global firework_add_fade
.type firework_add_fade, @function
firework_add_fade:
    mov     edx, FW_FCOUNT
    mov     ecx, FW_FADES
    jmp     fw_add_color

# helper: get color; rdi=fw, esi=idx, edx=count offset, ecx=array offset -> eax/-1
.type fw_get_color, @function
fw_get_color:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lfgc_ret
    test    esi, esi
    js      .Lfgc_ret
    mov     r8d, dword ptr [rdi + rdx]
    cmp     r8d, FW_MAX
    ja      .Lfgc_bad
    cmp     esi, r8d
    jae     .Lfgc_ret
    mov     r9d, ecx
    add     r9, rdi
    movzx   eax, byte ptr [r9 + rsi]
    ret
.Lfgc_bad:
    mov     eax, -1
.Lfgc_ret:
    ret

.global firework_get_color
.type firework_get_color, @function
firework_get_color:
    mov     edx, FW_CCOUNT
    mov     ecx, FW_COLORS
    jmp     fw_get_color

.global firework_get_fade
.type firework_get_fade, @function
firework_get_fade:
    mov     edx, FW_FCOUNT
    mov     ecx, FW_FADES
    jmp     fw_get_color

# helper: get dword field; rdi=fw, esi=offset (small) -> eax/-1
.type fw_get_dword, @function
fw_get_dword:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lfgd_ret
    mov     eax, dword ptr [rdi + rsi]
.Lfgd_ret:
    ret

.global firework_get_flight
.type firework_get_flight, @function
firework_get_flight:
    xor     esi, esi
    jmp     fw_get_dword

.global firework_get_shape
.type firework_get_shape, @function
firework_get_shape:
    mov     esi, FW_SHAPE
    jmp     fw_get_dword

.global firework_get_trail
.type firework_get_trail, @function
firework_get_trail:
    mov     esi, FW_TRAIL
    jmp     fw_get_dword

.global firework_get_twinkle
.type firework_get_twinkle, @function
firework_get_twinkle:
    mov     esi, FW_TWINKLE
    jmp     fw_get_dword

# helper: clear array; rdi=fw, esi=count offset, edx=array offset -> 1/0
.type fw_clear_arr, @function
fw_clear_arr:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lfca_ret
    mov     dword ptr [rdi + rsi], 0
    mov     ecx, edx
    add     rcx, rdi
    mov     qword ptr [rcx], 0
    mov     eax, 1
.Lfca_ret:
    ret

.global firework_clear_colors
.type firework_clear_colors, @function
firework_clear_colors:
    mov     esi, FW_CCOUNT
    mov     edx, FW_COLORS
    jmp     fw_clear_arr

.global firework_clear_fades
.type firework_clear_fades, @function
firework_clear_fades:
    mov     esi, FW_FCOUNT
    mov     edx, FW_FADES
    jmp     fw_clear_arr

# internal validate struct -> eax 1/0
.type firework_validate, @function
firework_validate:
    test    rdi, rdi
    jz      .Lfv_bad
    cmp     dword ptr [rdi + FW_FLIGHT], 3
    ja      .Lfv_bad
    cmp     dword ptr [rdi + FW_SHAPE], 4
    ja      .Lfv_bad
    cmp     dword ptr [rdi + FW_TRAIL], 1
    ja      .Lfv_bad
    cmp     dword ptr [rdi + FW_TWINKLE], 1
    ja      .Lfv_bad
    mov     ecx, dword ptr [rdi + FW_CCOUNT]
    cmp     ecx, FW_MAX
    ja      .Lfv_bad
    mov     edx, dword ptr [rdi + FW_FCOUNT]
    cmp     edx, FW_MAX
    ja      .Lfv_bad
    xor     r8d, r8d
.Lfv_cloop:
    cmp     r8d, ecx
    jae     .Lfv_floop_start
    cmp     byte ptr [rdi + FW_COLORS + r8], 15
    ja      .Lfv_bad
    inc     r8d
    jmp     .Lfv_cloop
.Lfv_floop_start:
    xor     r8d, r8d
.Lfv_floop:
    cmp     r8d, edx
    jae     .Lfv_ok
    cmp     byte ptr [rdi + FW_FADES + r8], 15
    ja      .Lfv_bad
    inc     r8d
    jmp     .Lfv_floop
.Lfv_ok:
    mov     eax, 1
    ret
.Lfv_bad:
    xor     eax, eax
    ret

.global firework_copy
.type firework_copy, @function
# rdi=dst, rsi=src -> 1/0
firework_copy:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lfcp_ret
    test    rsi, rsi
    jz      .Lfcp_ret
    cmp     rdi, rsi
    je      .Lfcp_one
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     rdi, rsi
    call    firework_validate
    test    eax, eax
    jz      .Lfcp_bad2
    mov     rdi, rbx
    mov     rsi, r12
    mov     edx, FW_BYTES
    call    rt_memcpy
    mov     eax, 1
.Lfcp_bad2:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lfcp_one:
    mov     eax, 1
.Lfcp_ret:
    ret

.global firework_equals
.type firework_equals, @function
# rdi=a, rsi=b -> 1/0
firework_equals:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lfe_ret
    test    rsi, rsi
    jz      .Lfe_ret
    mov     ecx, FW_BYTES
.Lfe_loop:
    test    ecx, ecx
    jz      .Lfe_yes
    movzx   edx, byte ptr [rdi]
    cmp     dl, byte ptr [rsi]
    jne     .Lfe_no
    inc     rdi
    inc     rsi
    dec     ecx
    jmp     .Lfe_loop
.Lfe_yes:
    mov     eax, 1
    ret
.Lfe_no:
    xor     eax, eax
.Lfe_ret:
    ret

.global firework_clear
.type firework_clear, @function
firework_clear:
    test    rdi, rdi
    jz      .Lfcl_ret
    xor     esi, esi
    mov     edx, FW_BYTES
    jmp     rt_memset
.Lfcl_ret:
    ret

.global firework_serialize
.type firework_serialize, @function
# rdi=fw, rsi=out, edx=cap -> 48/0
firework_serialize:
    push    rbx
    push    rbp
    push    r12
    mov     rbx, rdi
    mov     rbp, rsi
    mov     r12d, edx
    xor     eax, eax
    test    rbx, rbx
    jz      .Lfser_ret
    test    rbp, rbp
    jz      .Lfser_ret
    cmp     r12d, FW_WIRE
    jb      .Lfser_ret
    mov     rdi, rbx
    call    firework_validate
    test    eax, eax
    jz      .Lfser_bad
    mov     rdi, rbp
    xor     esi, esi
    mov     edx, FW_WIRE
    call    rt_memset
    mov     dword ptr [rbp], 0x314B5746
    mov     eax, dword ptr [rbx + FW_FLIGHT]
    mov     dword ptr [rbp + 4], eax
    mov     eax, dword ptr [rbx + FW_SHAPE]
    mov     dword ptr [rbp + 8], eax
    mov     eax, dword ptr [rbx + FW_TRAIL]
    mov     dword ptr [rbp + 12], eax
    mov     eax, dword ptr [rbx + FW_TWINKLE]
    mov     dword ptr [rbp + 16], eax
    mov     eax, dword ptr [rbx + FW_CCOUNT]
    mov     dword ptr [rbp + 20], eax
    mov     eax, dword ptr [rbx + FW_FCOUNT]
    mov     dword ptr [rbp + 24], eax
    xor     ecx, ecx
.Lfser_c:
    cmp     ecx, 8
    jae     .Lfser_fstart
    lea     r8, [rbx + FW_COLORS]
    movzx   eax, byte ptr [r8 + rcx]
    lea     r9, [rbp + 28]
    mov     byte ptr [r9 + rcx], al
    inc     ecx
    jmp     .Lfser_c
.Lfser_fstart:
    xor     ecx, ecx
.Lfser_f:
    cmp     ecx, 8
    jae     .Lfser_ok
    lea     r8, [rbx + FW_FADES]
    movzx   eax, byte ptr [r8 + rcx]
    lea     r9, [rbp + 36]
    mov     byte ptr [r9 + rcx], al
    inc     ecx
    jmp     .Lfser_f
.Lfser_ok:
    mov     eax, FW_WIRE
    jmp     .Lfser_ret
.Lfser_bad:
    xor     eax, eax
.Lfser_ret:
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global firework_deserialize
.type firework_deserialize, @function
# rdi=buf, rsi=len -> rax fw or 0
firework_deserialize:
    push    rbx
    push    rbp
    push    r12
    mov     rbx, rdi
    mov     rbp, rsi
    xor     eax, eax
    test    rbx, rbx
    jz      .Lfde_ret
    cmp     rbp, FW_WIRE
    jb      .Lfde_ret
    cmp     dword ptr [rbx], 0x314B5746
    jne     .Lfde_ret
    cmp     dword ptr [rbx + 4], 3
    ja      .Lfde_bad
    cmp     dword ptr [rbx + 8], 4
    ja      .Lfde_bad
    cmp     dword ptr [rbx + 12], 1
    ja      .Lfde_bad
    cmp     dword ptr [rbx + 16], 1
    ja      .Lfde_bad
    mov     ecx, dword ptr [rbx + 20]
    cmp     ecx, FW_MAX
    ja      .Lfde_bad
    mov     edx, dword ptr [rbx + 24]
    cmp     edx, FW_MAX
    ja      .Lfde_bad
    xor     r8d, r8d
.Lfde_cloop:
    cmp     r8d, ecx
    jae     .Lfde_floop_start
    lea     r9, [rbx + 28]
    cmp     byte ptr [r9 + r8], 15
    ja      .Lfde_bad
    inc     r8d
    jmp     .Lfde_cloop
.Lfde_floop_start:
    xor     r8d, r8d
.Lfde_floop:
    cmp     r8d, edx
    jae     .Lfde_valid
    lea     r9, [rbx + 36]
    cmp     byte ptr [r9 + r8], 15
    ja      .Lfde_bad
    inc     r8d
    jmp     .Lfde_floop
.Lfde_valid:
    mov     edi, FW_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Lfde_ret
    mov     r12, rax
    mov     rdi, r12
    xor     esi, esi
    mov     edx, FW_BYTES
    call    rt_memset
    mov     eax, dword ptr [rbx + 4]
    mov     dword ptr [r12 + FW_FLIGHT], eax
    mov     eax, dword ptr [rbx + 8]
    mov     dword ptr [r12 + FW_SHAPE], eax
    mov     eax, dword ptr [rbx + 12]
    mov     dword ptr [r12 + FW_TRAIL], eax
    mov     eax, dword ptr [rbx + 16]
    mov     dword ptr [r12 + FW_TWINKLE], eax
    mov     eax, dword ptr [rbx + 20]
    mov     dword ptr [r12 + FW_CCOUNT], eax
    mov     eax, dword ptr [rbx + 24]
    mov     dword ptr [r12 + FW_FCOUNT], eax
    xor     ecx, ecx
.Lfde_ccopy:
    cmp     ecx, 8
    jae     .Lfde_fcopy_start
    lea     r8, [rbx + 28]
    movzx   eax, byte ptr [r8 + rcx]
    lea     r9, [r12 + FW_COLORS]
    mov     byte ptr [r9 + rcx], al
    inc     ecx
    jmp     .Lfde_ccopy
.Lfde_fcopy_start:
    xor     ecx, ecx
.Lfde_fcopy:
    cmp     ecx, 8
    jae     .Lfde_done
    lea     r8, [rbx + 36]
    movzx   eax, byte ptr [r8 + rcx]
    lea     r9, [r12 + FW_FADES]
    mov     byte ptr [r9 + rcx], al
    inc     ecx
    jmp     .Lfde_fcopy
.Lfde_done:
    mov     rax, r12
    jmp     .Lfde_ret
.Lfde_bad:
    xor     eax, eax
.Lfde_ret:
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
