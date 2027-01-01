.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 64 - Climate-driven overworld biome source (A handwritten).
#
# Uses the existing Slice 24 terrain climate fields (continuous
# continentalness / erosion / peaks-valleys / weirdness noise) and the
# Slice 24 30-biome climate selector `bio_select`, then maps the selected
# biome to the 4-class structure biome proxy consumed by sl_biome_allows.
# This replaces the old 2-octave temperature / 3-octave humidity 4-biome
# stub on the structure-placement path.  Noise and thresholds are the
# project's deterministic approximations; not an official multi-noise router.
#
# API:
#   cl_biome_at(rdi=seed, esi=wx, edx=wz) -> eax biome id 0..29
#   cl_structure_class(edi=biome_id) -> eax 0 ocean / 1 temperate / 2 warm / 3 snowy
# ---------------------------------------------------------------------------

.section .text

.global cl_biome_at
.type cl_biome_at, @function
cl_biome_at:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 32
    # locals: 0 seed, 4 wx, 8 wz, 12 cont, 16 ero, 20 weird, 24 peaks, 28 h/depth
    mov     qword ptr [rsp + 0], rdi
    mov     dword ptr [rsp + 4], esi
    mov     dword ptr [rsp + 8], edx
    call    tr_continental
    mov     dword ptr [rsp + 12], eax
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, dword ptr [rsp + 4]
    mov     edx, dword ptr [rsp + 8]
    call    tr_erosion
    mov     dword ptr [rsp + 16], eax
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, dword ptr [rsp + 4]
    mov     edx, dword ptr [rsp + 8]
    call    tr_weirdness
    mov     dword ptr [rsp + 20], eax
    mov     rdi, qword ptr [rsp + 0]
    mov     esi, dword ptr [rsp + 4]
    mov     edx, dword ptr [rsp + 8]
    call    tr_peaks
    mov     dword ptr [rsp + 24], eax
    mov     edi, dword ptr [rsp + 12]
    mov     esi, dword ptr [rsp + 16]
    mov     edx, dword ptr [rsp + 24]
    mov     ecx, dword ptr [rsp + 20]
    call    tr_base_height
    sub     eax, 63                     # surface depth relative to sea level (63)
    mov     dword ptr [rsp + 28], eax
    mov     edi, dword ptr [rsp + 12]
    mov     esi, dword ptr [rsp + 16]
    mov     edx, dword ptr [rsp + 28]
    mov     ecx, dword ptr [rsp + 20]
    call    bio_select
    add     rsp, 32
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
.size cl_biome_at, . - cl_biome_at

.global cl_structure_class
.type cl_structure_class, @function
cl_structure_class:
    push    rbx
    sub     rsp, 8
    mov     ebx, edi
    call    bio_is_ocean
    test    eax, eax
    jnz     .Lcsc_ocean
    mov     edi, ebx
    call    bio_temperature
    cmp     eax, 1500
    jge     .Lcsc_warm
    cmp     eax, -300
    jle     .Lcsc_snowy
    mov     eax, 1
    jmp     .Lcsc_ret
.Lcsc_ocean:
    xor     eax, eax
    jmp     .Lcsc_ret
.Lcsc_warm:
    mov     eax, 2
    jmp     .Lcsc_ret
.Lcsc_snowy:
    mov     eax, 3
.Lcsc_ret:
    add     rsp, 8
    pop     rbx
    ret
.size cl_structure_class, . - cl_structure_class

.section .note.GNU-stack,"",@progbits
