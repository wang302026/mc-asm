.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 phase 19 - Note block state and pitch
#
# NoteBlock (16 bytes):
#   +0  instrument dword 0..15 (harp, basedrum, snare, hat, bass, flute,
#                              bell, guitar, chime, xylophone, iron_xylophone,
#                              cow_bell, didgeridoo, bit, banjo, pling)
#   +4  note dword 0..24
#   +8  powered dword 0/1
#   +12 reserved dword 0
#
# Wire (24 bytes):
#   +0  magic 0x3142544E ("NTB1")
#   +4  instrument
#   +8  note
#   +12 powered
#   +16 reserved 8 bytes zero
#
# API:
#   note_block_create() -> ptr
#   note_block_set_instrument(rdi, esi 0..15) -> 1/0
#   note_block_set_note(rdi, esi 0..24) -> 1/0
#   note_block_increment_note(rdi) -> new note 0..24 or -1
#   note_block_set_powered(rdi, esi 0/1) -> 1/0
#   note_block_press(rdi) -> 1 play / 0 already powered / -1 invalid
#   note_block_release(rdi) -> 1 released / 0 not powered / -1 invalid
#   note_block_get_instrument(rdi) -> eax / -1
#   note_block_get_note(rdi) -> eax / -1
#   note_block_get_powered(rdi) -> eax / -1
#   note_block_pitch(edi note 0..24) -> xmm0 double 2^((note-12)/12), 0.0 invalid
#   note_block_copy(rdi dst, rsi src) -> 1/0
#   note_block_equals(rdi, rsi) -> 1/0
#   note_block_clear(rdi) -> void
#   note_block_serialize(rdi, rsi out, edx cap) -> 24/0
#   note_block_deserialize(rdi buf, rsi len) -> rax note_block / 0
# ---------------------------------------------------------------------------

.equ NB_INSTRUMENT, 0
.equ NB_NOTE, 4
.equ NB_POWERED, 8
.equ NB_BYTES, 16
.equ NB_WIRE, 24
.equ NB_MAX_NOTE, 24

.section .rodata
.align 8
note_block_pitch_table:
    .double 0.5
    .double 0.5297315471796477
    .double 0.5612310241546865
    .double 0.5946035575013605
    .double 0.6299605249474366
    .double 0.6674199270850172
    .double 0.7071067811865476
    .double 0.7491535384383408
    .double 0.7937005259840998
    .double 0.8408964152537145
    .double 0.8908987181403393
    .double 0.9438743126816935
    .double 1.0
    .double 1.0594630943592953
    .double 1.122462048309373
    .double 1.189207115002721
    .double 1.2599210498948732
    .double 1.3348398541700344
    .double 1.4142135623730951
    .double 1.4983070768766815
    .double 1.5874010519681994
    .double 1.681792830507429
    .double 1.7817974362806785
    .double 1.8877486253633868
    .double 2.0

.section .text

.global note_block_create
.type note_block_create, @function
note_block_create:
    sub     rsp, 8
    mov     edi, NB_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Lnbc_ret
    mov     rdi, rax
    xor     esi, esi
    mov     edx, NB_BYTES
    call    rt_memset
.Lnbc_ret:
    add     rsp, 8
    ret

# helper: bounded dword setter rdi=obj, esi=val, edx=max, ecx=off -> 1/0
.type nb_set_dword, @function
nb_set_dword:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lnsd_ret
    test    esi, esi
    js      .Lnsd_ret
    cmp     esi, edx
    ja      .Lnsd_ret
    mov     dword ptr [rdi + rcx], esi
    mov     eax, 1
.Lnsd_ret:
    ret

.global note_block_set_instrument
.type note_block_set_instrument, @function
note_block_set_instrument:
    mov     edx, 15
    xor     ecx, ecx
    jmp     nb_set_dword

.global note_block_set_note
.type note_block_set_note, @function
note_block_set_note:
    mov     edx, NB_MAX_NOTE
    mov     ecx, NB_NOTE
    jmp     nb_set_dword

.global note_block_set_powered
.type note_block_set_powered, @function
note_block_set_powered:
    mov     edx, 1
    mov     ecx, NB_POWERED
    jmp     nb_set_dword

.global note_block_increment_note
.type note_block_increment_note, @function
# rdi=nb -> new note or -1
note_block_increment_note:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lnbi_ret
    mov     eax, dword ptr [rdi + NB_NOTE]
    cmp     eax, NB_MAX_NOTE
    ja      .Lnbi_bad
    inc     eax
    cmp     eax, NB_MAX_NOTE
    jbe     .Lnbi_store
    xor     eax, eax
.Lnbi_store:
    mov     dword ptr [rdi + NB_NOTE], eax
    ret
.Lnbi_bad:
    mov     eax, -1
.Lnbi_ret:
    ret

.global note_block_press
.type note_block_press, @function
# rdi=nb -> 1 played, 0 already powered, -1 invalid
note_block_press:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lnbp_ret
    mov     ecx, dword ptr [rdi + NB_INSTRUMENT]
    cmp     ecx, 15
    ja      .Lnbp_ret
    mov     edx, dword ptr [rdi + NB_NOTE]
    cmp     edx, NB_MAX_NOTE
    ja      .Lnbp_ret
    mov     ecx, dword ptr [rdi + NB_POWERED]
    cmp     ecx, 1
    ja      .Lnbp_ret
    test    ecx, ecx
    jz      .Lnbp_play
    xor     eax, eax
    ret
.Lnbp_play:
    mov     dword ptr [rdi + NB_POWERED], 1
    mov     eax, 1
.Lnbp_ret:
    ret

.global note_block_release
.type note_block_release, @function
# rdi=nb -> 1 released, 0 not powered, -1 invalid
note_block_release:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lnbr_ret
    mov     ecx, dword ptr [rdi + NB_INSTRUMENT]
    cmp     ecx, 15
    ja      .Lnbr_ret
    mov     edx, dword ptr [rdi + NB_NOTE]
    cmp     edx, NB_MAX_NOTE
    ja      .Lnbr_ret
    mov     ecx, dword ptr [rdi + NB_POWERED]
    cmp     ecx, 1
    ja      .Lnbr_ret
    test    ecx, ecx
    jz      .Lnbr_no
    mov     dword ptr [rdi + NB_POWERED], 0
    mov     eax, 1
    ret
.Lnbr_no:
    xor     eax, eax
.Lnbr_ret:
    ret

# helper get dword: rdi=obj, esi=offset -> eax/-1
.type nb_get_dword, @function
nb_get_dword:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lngd_ret
    mov     eax, dword ptr [rdi + rsi]
.Lngd_ret:
    ret

.global note_block_get_instrument
.type note_block_get_instrument, @function
note_block_get_instrument:
    xor     esi, esi
    jmp     nb_get_dword

.global note_block_get_note
.type note_block_get_note, @function
note_block_get_note:
    mov     esi, NB_NOTE
    jmp     nb_get_dword

.global note_block_get_powered
.type note_block_get_powered, @function
note_block_get_powered:
    mov     esi, NB_POWERED
    jmp     nb_get_dword

.global note_block_pitch
.type note_block_pitch, @function
# edi=note 0..24 -> xmm0 double 2^((note-12)/12), 0.0 invalid
note_block_pitch:
    xorpd   xmm0, xmm0
    cmp     edi, NB_MAX_NOTE
    ja      .Lnpi_ret
    test    edi, edi
    js      .Lnpi_ret
    lea     rax, [rip + note_block_pitch_table]
    movsd   xmm0, qword ptr [rax + rdi*8]
.Lnpi_ret:
    ret

# internal validate -> eax 1/0
.type note_block_validate, @function
note_block_validate:
    test    rdi, rdi
    jz      .Lnbv_bad
    cmp     dword ptr [rdi + NB_INSTRUMENT], 15
    ja      .Lnbv_bad
    cmp     dword ptr [rdi + NB_NOTE], NB_MAX_NOTE
    ja      .Lnbv_bad
    cmp     dword ptr [rdi + NB_POWERED], 1
    ja      .Lnbv_bad
    cmp     dword ptr [rdi + 12], 0
    jne     .Lnbv_bad
    mov     eax, 1
    ret
.Lnbv_bad:
    xor     eax, eax
    ret

.global note_block_copy
.type note_block_copy, @function
# rdi=dst, rsi=src -> 1/0
note_block_copy:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lncp_ret
    test    rsi, rsi
    jz      .Lncp_ret
    cmp     rdi, rsi
    je      .Lncp_one
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     rdi, rsi
    call    note_block_validate
    test    eax, eax
    jz      .Lncp_bad2
    mov     eax, dword ptr [r12 + 0]
    mov     dword ptr [rbx + 0], eax
    mov     eax, dword ptr [r12 + 4]
    mov     dword ptr [rbx + 4], eax
    mov     eax, dword ptr [r12 + 8]
    mov     dword ptr [rbx + 8], eax
    mov     dword ptr [rbx + 12], 0
    mov     eax, 1
.Lncp_bad2:
    pop     r13
    pop     r12
    pop     rbx
    ret
.Lncp_one:
    mov     eax, 1
.Lncp_ret:
    ret

.global note_block_equals
.type note_block_equals, @function
# rdi=a, rsi=b -> 1/0
note_block_equals:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lneq_ret
    test    rsi, rsi
    jz      .Lneq_ret
    mov     ecx, dword ptr [rdi]
    cmp     ecx, dword ptr [rsi]
    jne     .Lneq_ret
    mov     ecx, dword ptr [rdi + 4]
    cmp     ecx, dword ptr [rsi + 4]
    jne     .Lneq_ret
    mov     ecx, dword ptr [rdi + 8]
    cmp     ecx, dword ptr [rsi + 8]
    jne     .Lneq_ret
    mov     eax, 1
.Lneq_ret:
    ret

.global note_block_clear
.type note_block_clear, @function
note_block_clear:
    test    rdi, rdi
    jz      .Lncl_ret
    xor     esi, esi
    mov     edx, NB_BYTES
    jmp     rt_memset
.Lncl_ret:
    ret

.global note_block_serialize
.type note_block_serialize, @function
# rdi=nb, rsi=out, edx=cap -> 24/0
note_block_serialize:
    push    rbx
    push    rbp
    push    r12
    mov     rbx, rdi
    mov     rbp, rsi
    mov     r12d, edx
    xor     eax, eax
    test    rbx, rbx
    jz      .Lnser_ret
    test    rbp, rbp
    jz      .Lnser_ret
    cmp     r12d, NB_WIRE
    jb      .Lnser_ret
    mov     rdi, rbx
    call    note_block_validate
    test    eax, eax
    jz      .Lnser_bad
    mov     rdi, rbp
    xor     esi, esi
    mov     edx, NB_WIRE
    call    rt_memset
    mov     dword ptr [rbp], 0x3142544E
    mov     eax, dword ptr [rbx + NB_INSTRUMENT]
    mov     dword ptr [rbp + 4], eax
    mov     eax, dword ptr [rbx + NB_NOTE]
    mov     dword ptr [rbp + 8], eax
    mov     eax, dword ptr [rbx + NB_POWERED]
    mov     dword ptr [rbp + 12], eax
    mov     eax, NB_WIRE
    jmp     .Lnser_ret
.Lnser_bad:
    xor     eax, eax
.Lnser_ret:
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global note_block_deserialize
.type note_block_deserialize, @function
# rdi=buf, rsi=len -> rax nb or 0
note_block_deserialize:
    push    rbx
    push    rbp
    push    r12
    mov     rbx, rdi
    mov     rbp, rsi
    xor     eax, eax
    test    rbx, rbx
    jz      .Lnde_ret
    cmp     rbp, NB_WIRE
    jb      .Lnde_ret
    cmp     dword ptr [rbx], 0x3142544E
    jne     .Lnde_ret
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, 15
    ja      .Lnde_bad
    mov     edx, dword ptr [rbx + 8]
    cmp     edx, NB_MAX_NOTE
    ja      .Lnde_bad
    mov     r8d, dword ptr [rbx + 12]
    cmp     r8d, 1
    ja      .Lnde_bad
    mov     edi, NB_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Lnde_ret
    mov     r12, rax
    mov     rdi, r12
    xor     esi, esi
    mov     edx, NB_BYTES
    call    rt_memset
    mov     eax, dword ptr [rbx + 4]
    mov     dword ptr [r12 + NB_INSTRUMENT], eax
    mov     eax, dword ptr [rbx + 8]
    mov     dword ptr [r12 + NB_NOTE], eax
    mov     eax, dword ptr [rbx + 12]
    mov     dword ptr [r12 + NB_POWERED], eax
    mov     dword ptr [r12 + 12], 0
    mov     rax, r12
    jmp     .Lnde_ret
.Lnde_bad:
    xor     eax, eax
.Lnde_ret:
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
