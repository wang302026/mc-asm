.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 - Boss bar state (title, progress, style, flags, player audience)
#
# BossBar (112 bytes, zeroed at create):
#   +0  color dword (0..6: pink, blue, red, green, yellow, purple, white)
#   +4  overlay dword (0 progress, 1 notched)
#   +8  flags dword (bit0 darken_sky, bit1 dragon_bar, bit2 fog)
#   +12 visible dword (0/1)
#   +16 progress double (clamped 0.0..1.0)
#   +24 titleLen dword (0..63)
#   +28 pad dword
#   +32 title[64] bytes (copied, always NUL-terminated)
#   +96 playersMask qword (bit per client id 0..63)
#   +104 pad qword
#
# Serialized form (112 bytes):
#   +0  magic dword 0x31535342 ("BSS1" little-endian bytes 42 53 53 31)
#   +4  color, +8 overlay, +12 flags, +16 progress double (bitwise copy),
#   +24 titleLen, +28 visible, +32 title[64], +96 playersMask qword,
#   +104 reserved qword 0
#
# API:
#   bossbar_create(rdi=titlePtr, esi=titleLen, edx=color, ecx=overlay)
#       -> BossBar* or 0
#   bossbar_set_title(rdi=bar, rsi=ptr, edx=len) -> 1/0
#   bossbar_get_title(rdi=bar) -> rax ptr or 0
#   bossbar_title_len(rdi=bar) -> eax or -1
#   bossbar_set_progress(rdi=bar, xmm0=value) -> 1/0 (NaN rejected; others clamp)
#   bossbar_get_progress(rdi=bar) -> xmm0
#   bossbar_set_color(rdi=bar, esi=color) -> 1/0
#   bossbar_get_color(rdi=bar) -> eax or -1
#   bossbar_set_overlay(rdi=bar, esi=overlay) -> 1/0
#   bossbar_get_overlay(rdi=bar) -> eax or -1
#   bossbar_set_visible(rdi=bar, esi=visible) -> 1/0
#   bossbar_is_visible(rdi=bar) -> eax 0/1
#   bossbar_set_flag(rdi=bar, esi=bit 0..2, edx=value 0/1) -> 1/0
#   bossbar_get_flags(rdi=bar) -> eax or -1
#   bossbar_add_player(rdi=bar, esi=clientId 0..63) -> 1 added, 2 already, 0 bad
#   bossbar_remove_player(rdi=bar, esi=clientId) -> 1 removed, 2 absent, 0 bad
#   bossbar_has_player(rdi=bar, esi=clientId) -> 0/1
#   bossbar_player_count(rdi=bar) -> eax bit count
#   bossbar_clear_players(rdi=bar) -> void
#   bossbar_serialize(rdi=bar, rsi=out, edx=cap) -> eax 112 or 0
#   bossbar_deserialize(rdi=buf, rsi=len) -> BossBar* or 0
# ---------------------------------------------------------------------------

.equ BB_COLOR, 0
.equ BB_OVERLAY, 4
.equ BB_FLAGS, 8
.equ BB_VISIBLE, 12
.equ BB_PROGRESS, 16
.equ BB_TITLELEN, 24
.equ BB_TITLE, 32
.equ BB_PLAYERS, 96
.equ BB_BYTES, 112

.section .rodata
.align 8
bb_zero: .double 0.0
bb_one:  .double 1.0

.section .text

.global bossbar_create
.type bossbar_create, @function
# rdi=titlePtr, esi=titleLen, edx=color, ecx=overlay -> BossBar* or 0
bossbar_create:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    mov     rbp, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14d, ecx
    cmp     r13d, 6
    ja      .Lbbc_fail
    test    r13d, r13d
    js      .Lbbc_fail
    cmp     r14d, 1
    ja      .Lbbc_fail
    test    r14d, r14d
    js      .Lbbc_fail
    cmp     r12d, 63
    ja      .Lbbc_fail
    test    r12d, r12d
    js      .Lbbc_fail
    test    r12d, r12d
    jz      .Lbbc_ptr_ok
    test    rbp, rbp
    jz      .Lbbc_fail
.Lbbc_ptr_ok:
    mov     edi, BB_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Lbbc_fail
    mov     rbx, rax
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, BB_BYTES
    call    rt_memset
    mov     dword ptr [rbx + BB_COLOR], r13d
    mov     dword ptr [rbx + BB_OVERLAY], r14d
    mov     dword ptr [rbx + BB_VISIBLE], 1
    movsd   xmm0, qword ptr [rip + bb_one]
    movsd   qword ptr [rbx + BB_PROGRESS], xmm0
    mov     dword ptr [rbx + BB_TITLELEN], r12d
    test    r12d, r12d
    jz      .Lbbc_done
    lea     rdi, [rbx + BB_TITLE]
    mov     rsi, rbp
    mov     edx, r12d
    call    rt_memcpy
    lea     rax, [rbx + BB_TITLE]
    mov     byte ptr [rax + r12], 0
.Lbbc_done:
    mov     rax, rbx
    jmp     .Lbbc_ret
.Lbbc_fail:
    xor     eax, eax
.Lbbc_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global bossbar_set_title
.type bossbar_set_title, @function
# rdi=bar, rsi=ptr, edx=len -> 1/0
bossbar_set_title:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbbst_ret
    cmp     edx, 63
    ja      .Lbbst_ret
    test    edx, edx
    js      .Lbbst_ret
    test    edx, edx
    jz      .Lbbst_empty
    test    rsi, rsi
    jz      .Lbbst_ret
.Lbbst_empty:
    push    rbx
    push    r12
    mov     rbx, rdi
    mov     r12d, edx
    push    rsi
    push    rdx
    # zero title area
    lea     rdi, [rbx + BB_TITLE]
    xor     esi, esi
    mov     edx, 64
    call    rt_memset
    pop     rdx
    pop     rsi
    mov     dword ptr [rbx + BB_TITLELEN], r12d
    test    r12d, r12d
    jz      .Lbbst_done
    lea     rdi, [rbx + BB_TITLE]
    mov     edx, r12d
    call    rt_memcpy
    lea     rax, [rbx + BB_TITLE]
    mov     byte ptr [rax + r12], 0
.Lbbst_done:
    mov     eax, 1
    pop     r12
    pop     rbx
.Lbbst_ret:
    ret

.global bossbar_get_title
.type bossbar_get_title, @function
bossbar_get_title:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbbgt_ret
    lea     rax, [rdi + BB_TITLE]
.Lbbgt_ret:
    ret

.global bossbar_title_len
.type bossbar_title_len, @function
bossbar_title_len:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lbbtl_ret
    mov     eax, dword ptr [rdi + BB_TITLELEN]
.Lbbtl_ret:
    ret

.global bossbar_set_progress
.type bossbar_set_progress, @function
# rdi=bar, xmm0=value -> 1/0
bossbar_set_progress:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbbsp_ret
    ucomisd xmm0, xmm0
    jp      .Lbbsp_ret
    pxor    xmm1, xmm1
    ucomisd xmm0, xmm1
    jae     .Lbbsp_hi
    movapd  xmm0, xmm1
    jmp     .Lbbsp_store
.Lbbsp_hi:
    ucomisd xmm0, qword ptr [rip + bb_one]
    jbe     .Lbbsp_store
    movsd   xmm0, qword ptr [rip + bb_one]
.Lbbsp_store:
    movsd   qword ptr [rdi + BB_PROGRESS], xmm0
    mov     eax, 1
.Lbbsp_ret:
    ret

.global bossbar_get_progress
.type bossbar_get_progress, @function
bossbar_get_progress:
    pxor    xmm0, xmm0
    test    rdi, rdi
    jz      .Lbbgp_ret
    movsd   xmm0, qword ptr [rdi + BB_PROGRESS]
.Lbbgp_ret:
    ret

.global bossbar_set_color
.type bossbar_set_color, @function
bossbar_set_color:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbbsc_ret
    cmp     esi, 6
    ja      .Lbbsc_ret
    test    esi, esi
    js      .Lbbsc_ret
    mov     dword ptr [rdi + BB_COLOR], esi
    mov     eax, 1
.Lbbsc_ret:
    ret

.global bossbar_get_color
.type bossbar_get_color, @function
bossbar_get_color:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lbbgc_ret
    mov     eax, dword ptr [rdi + BB_COLOR]
.Lbbgc_ret:
    ret

.global bossbar_set_overlay
.type bossbar_set_overlay, @function
bossbar_set_overlay:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbbso_ret
    cmp     esi, 1
    ja      .Lbbso_ret
    test    esi, esi
    js      .Lbbso_ret
    mov     dword ptr [rdi + BB_OVERLAY], esi
    mov     eax, 1
.Lbbso_ret:
    ret

.global bossbar_get_overlay
.type bossbar_get_overlay, @function
bossbar_get_overlay:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lbbgo_ret
    mov     eax, dword ptr [rdi + BB_OVERLAY]
.Lbbgo_ret:
    ret

.global bossbar_set_visible
.type bossbar_set_visible, @function
bossbar_set_visible:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbbsv_ret
    cmp     esi, 1
    ja      .Lbbsv_ret
    test    esi, esi
    js      .Lbbsv_ret
    mov     dword ptr [rdi + BB_VISIBLE], esi
    mov     eax, 1
.Lbbsv_ret:
    ret

.global bossbar_is_visible
.type bossbar_is_visible, @function
bossbar_is_visible:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbbiv_ret
    mov     eax, dword ptr [rdi + BB_VISIBLE]
    and     eax, 1
.Lbbiv_ret:
    ret

.global bossbar_set_flag
.type bossbar_set_flag, @function
# rdi=bar, esi=bit 0..2, edx=value 0/1 -> 1/0
bossbar_set_flag:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbbsf_ret
    cmp     esi, 2
    ja      .Lbbsf_ret
    test    esi, esi
    js      .Lbbsf_ret
    cmp     edx, 1
    ja      .Lbbsf_ret
    test    edx, edx
    js      .Lbbsf_ret
    mov     r9d, 1
    mov     ecx, esi
    shl     r9d, cl                 # bit mask 1 << bit
    test    edx, edx
    jz      .Lbbsf_clear
    or      dword ptr [rdi + BB_FLAGS], r9d
    mov     eax, 1
    ret
.Lbbsf_clear:
    not     r9d
    and     dword ptr [rdi + BB_FLAGS], r9d
    mov     eax, 1
.Lbbsf_ret:
    ret

.global bossbar_get_flags
.type bossbar_get_flags, @function
bossbar_get_flags:
    mov     eax, -1
    test    rdi, rdi
    jz      .Lbbgf_ret
    mov     eax, dword ptr [rdi + BB_FLAGS]
.Lbbgf_ret:
    ret

.global bossbar_add_player
.type bossbar_add_player, @function
# rdi=bar, esi=id 0..63 -> 1 added, 2 already, 0 bad
bossbar_add_player:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbbap_ret
    cmp     esi, 63
    ja      .Lbbap_ret
    test    esi, esi
    js      .Lbbap_ret
    mov     ecx, esi
    mov     rax, 1
    shl     rax, cl
    mov     rdx, qword ptr [rdi + BB_PLAYERS]
    test    rdx, rax
    jz      .Lbbap_new
    mov     eax, 2
    ret
.Lbbap_new:
    or      rdx, rax
    mov     qword ptr [rdi + BB_PLAYERS], rdx
    mov     eax, 1
.Lbbap_ret:
    ret

.global bossbar_remove_player
.type bossbar_remove_player, @function
bossbar_remove_player:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbbrp_ret
    cmp     esi, 63
    ja      .Lbbrp_ret
    test    esi, esi
    js      .Lbbrp_ret
    mov     ecx, esi
    mov     rax, 1
    shl     rax, cl
    mov     rdx, qword ptr [rdi + BB_PLAYERS]
    test    rdx, rax
    jnz     .Lbbrp_present
    mov     eax, 2
    ret
.Lbbrp_present:
    not     rax
    and     rdx, rax
    mov     qword ptr [rdi + BB_PLAYERS], rdx
    mov     eax, 1
.Lbbrp_ret:
    ret

.global bossbar_has_player
.type bossbar_has_player, @function
bossbar_has_player:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbbhp_ret
    cmp     esi, 63
    ja      .Lbbhp_ret
    test    esi, esi
    js      .Lbbhp_ret
    mov     ecx, esi
    mov     rax, 1
    shl     rax, cl
    test    qword ptr [rdi + BB_PLAYERS], rax
    setne   al
    movzx   eax, al
.Lbbhp_ret:
    ret

.global bossbar_player_count
.type bossbar_player_count, @function
bossbar_player_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lbbpc_ret
    xor     eax, eax
    mov     rdx, qword ptr [rdi + BB_PLAYERS]
.Lbbpc_pop:
    test    rdx, rdx
    jz      .Lbbpc_ret
    mov     rcx, rdx
    dec     rcx
    and     rdx, rcx
    inc     eax
    jmp     .Lbbpc_pop
.Lbbpc_ret:
    ret

.global bossbar_clear_players
.type bossbar_clear_players, @function
bossbar_clear_players:
    test    rdi, rdi
    jz      .Lbbcp_ret
    mov     qword ptr [rdi + BB_PLAYERS], 0
.Lbbcp_ret:
    ret

# serialize(rdi=bar, rsi=out, edx=cap) -> 112 or 0
.global bossbar_serialize
.type bossbar_serialize, @function
bossbar_serialize:
    push    rbx
    push    r12
    push    r13
    test    rdi, rdi
    jz      .Lbbs0_fail
    test    rsi, rsi
    jz      .Lbbs0_fail
    cmp     edx, BB_BYTES
    jb      .Lbbs0_fail
    mov     rbx, rdi
    mov     r12, rsi
    mov     dword ptr [r12 + 0], 0x31535342
    mov     eax, dword ptr [rbx + BB_COLOR]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + BB_OVERLAY]
    mov     dword ptr [r12 + 8], eax
    mov     eax, dword ptr [rbx + BB_FLAGS]
    mov     dword ptr [r12 + 12], eax
    mov     rax, qword ptr [rbx + BB_PROGRESS]
    mov     qword ptr [r12 + 16], rax
    mov     eax, dword ptr [rbx + BB_TITLELEN]
    mov     dword ptr [r12 + 24], eax
    mov     eax, dword ptr [rbx + BB_VISIBLE]
    mov     dword ptr [r12 + 28], eax
    lea     rdi, [r12 + 32]
    lea     rsi, [rbx + BB_TITLE]
    mov     edx, 64
    call    rt_memcpy
    mov     rax, qword ptr [rbx + BB_PLAYERS]
    mov     qword ptr [r12 + 96], rax
    mov     qword ptr [r12 + 104], 0
    mov     eax, BB_BYTES
    jmp     .Lbbs0_ret
.Lbbs0_fail:
    xor     eax, eax
.Lbbs0_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

# deserialize(rdi=buf, rsi=len) -> BossBar* or 0
.global bossbar_deserialize
.type bossbar_deserialize, @function
# deserialize(rdi=buf, rsi=len) -> BossBar* or 0
# Note: the wire layout (+4 color, +8 overlay, +12 flags, +28 visible)
# differs from the in-memory BossBar layout (+0 color, +4 overlay, +8 flags,
# +12 visible), so fields are translated one by one.
bossbar_deserialize:
    push    rbx
    push    rbp
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    test    rbx, rbx
    jz      .Lbbd_fail
    cmp     r12, BB_BYTES
    jb      .Lbbd_fail
    cmp     dword ptr [rbx + 0], 0x31535342
    jne     .Lbbd_fail
    mov     eax, dword ptr [rbx + 4]
    cmp     eax, 6
    ja      .Lbbd_fail
    mov     eax, dword ptr [rbx + 8]
    cmp     eax, 1
    ja      .Lbbd_fail
    mov     eax, dword ptr [rbx + 12]
    cmp     eax, 7
    ja      .Lbbd_fail
    mov     eax, dword ptr [rbx + 24]
    cmp     eax, 63
    ja      .Lbbd_fail
    mov     eax, dword ptr [rbx + 28]
    cmp     eax, 1
    ja      .Lbbd_fail
    movsd   xmm0, qword ptr [rbx + 16]
    ucomisd xmm0, xmm0
    jp      .Lbbd_fail
    pxor    xmm1, xmm1
    ucomisd xmm0, xmm1
    jb      .Lbbd_fail
    ucomisd xmm0, qword ptr [rip + bb_one]
    ja      .Lbbd_fail
    mov     edi, BB_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Lbbd_fail
    mov     r12, rax
    mov     rdi, r12
    xor     esi, esi
    mov     edx, BB_BYTES
    call    rt_memset
    mov     eax, dword ptr [rbx + 4]
    mov     dword ptr [r12 + BB_COLOR], eax
    mov     eax, dword ptr [rbx + 8]
    mov     dword ptr [r12 + BB_OVERLAY], eax
    mov     eax, dword ptr [rbx + 12]
    mov     dword ptr [r12 + BB_FLAGS], eax
    mov     eax, dword ptr [rbx + 28]
    mov     dword ptr [r12 + BB_VISIBLE], eax
    mov     rax, qword ptr [rbx + 16]
    mov     qword ptr [r12 + BB_PROGRESS], rax
    mov     eax, dword ptr [rbx + 24]
    mov     dword ptr [r12 + BB_TITLELEN], eax
    lea     rdi, [r12 + BB_TITLE]
    lea     rsi, [rbx + 32]
    mov     edx, 64
    call    rt_memcpy
    lea     rax, [r12 + BB_TITLE]
    mov     ecx, dword ptr [r12 + BB_TITLELEN]
    mov     byte ptr [rax + rcx], 0
    mov     rax, qword ptr [rbx + 96]
    mov     qword ptr [r12 + BB_PLAYERS], rax
    mov     rax, r12
    jmp     .Lbbd_ret
.Lbbd_fail:
    xor     eax, eax
.Lbbd_ret:
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
