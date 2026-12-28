.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 phase 11 - Tab list (header, footer, up to 8 player entries)
#
# TabList (464 bytes, zeroed at create):
#   +0    header[64] bytes (NUL-terminated copy)
#   +64   headerLen dword (0..63)
#   +68   pad dword
#   +72   footer[64] bytes
#   +136  footerLen dword (0..63)
#   +140  count dword (0..8)
#   +144  entries[8], each 40 bytes:
#           +0  name[20] bytes (NUL-terminated; len 1..16)
#           +20 nameLen dword
#           +24 latency dword (-1..1000000)
#           +28 gamemode dword (0..3)
#           +32 listed dword (0/1)
#           +36 pad dword
#   total 464
#
# Wire form (464 bytes):
#   +0   magic 0x31304C54 ("TL01")
#   +4   headerLen, +8 header[64]
#   +72  footerLen, +76 footer[64]
#   +140 count, +144 entries[8] x 40 bytes (same layout as memory)
#
# API:
#   tablist_create() -> ptr
#   tablist_set_header(rdi=tl, rsi=ptr, edx=len) -> 1/0
#   tablist_get_header(rdi=tl) -> rax ptr
#   tablist_header_len(rdi=tl) -> eax or -1
#   tablist_set_footer(rdi=tl, rsi=ptr, edx=len) -> 1/0
#   tablist_get_footer(rdi=tl) -> rax ptr
#   tablist_footer_len(rdi=tl) -> eax or -1
#   tablist_add(rdi=tl, rsi=name, edx=nameLen, ecx=latency, r8d=gamemode)
#       -> eax index 0..7 or -1
#   tablist_find(rdi=tl, rsi=name, edx=len) -> eax index or -1
#   tablist_remove(rdi=tl, esi=idx) -> 1/0 (swap-remove)
#   tablist_set_latency(rdi=tl, esi=idx, edx=latency) -> 1/0
#   tablist_get_latency(rdi=tl, esi=idx) -> eax latency or -2 bad idx
#   tablist_add_latency(rdi=tl, esi=idx, edx=delta) -> eax new latency or
#       0x80000000 on error (clamped to -1..1000000)
#   tablist_set_gamemode(rdi=tl, esi=idx, edx=gm) -> 1/0
#   tablist_get_gamemode(rdi=tl, esi=idx) -> eax or -1
#   tablist_set_listed(rdi=tl, esi=idx, edx=val) -> 1/0
#   tablist_is_listed(rdi=tl, esi=idx) -> 0/1
#   tablist_entry_name(rdi=tl, esi=idx) -> rax ptr or 0
#   tablist_entry_name_len(rdi=tl, esi=idx) -> eax or -1
#   tablist_count(rdi=tl) -> eax or -1
#   tablist_listed_count(rdi=tl) -> eax
#   tablist_clear_entries(rdi=tl) -> void (header/footer preserved)
#   tablist_serialize(rdi=tl, rsi=out, edx=cap) -> eax 464 or 0
#   tablist_deserialize(rdi=buf, rsi=len) -> rax ptr or 0
# ---------------------------------------------------------------------------

.equ TL_HEADER, 0
.equ TL_HEADERLEN, 64
.equ TL_FOOTER, 72
.equ TL_FOOTERLEN, 136
.equ TL_COUNT, 140
.equ TL_ENTRIES, 144
.equ TL_ESIZE, 40
.equ TL_EMAX, 8
.equ TL_BYTES, 464

.equ TE_NAME, 0
.equ TE_NAMELEN, 20
.equ TE_LATENCY, 24
.equ TE_GAMEMODE, 28
.equ TE_LISTED, 32

.equ TL_LAT_MIN, -1
.equ TL_LAT_MAX, 1000000

.section .text

.global tablist_create
.type tablist_create, @function
tablist_create:
    sub     rsp, 8
    mov     edi, TL_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Ltlc_ret
    mov     rdi, rax
    xor     esi, esi
    mov     edx, TL_BYTES
    call    rt_memset
.Ltlc_ret:
    add     rsp, 8
    ret

# ---------------------------------------------------------------------------
# header / footer
# ---------------------------------------------------------------------------
.global tablist_set_header
.type tablist_set_header, @function
tablist_set_header:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltlh_ret
    cmp     edx, 63
    ja      .Ltlh_ret
    test    edx, edx
    js      .Ltlh_ret
    test    edx, edx
    jz      .Ltlh_ok
    test    rsi, rsi
    jz      .Ltlh_ret
.Ltlh_ok:
    push    rbx
    push    rbp
    push    r12
    mov     rbx, rdi
    mov     rbp, rsi
    mov     r12d, edx
    lea     rdi, [rbx + TL_HEADER]
    xor     esi, esi
    mov     edx, 64
    call    rt_memset
    test    r12d, r12d
    jz      .Ltlh_store
    lea     rdi, [rbx + TL_HEADER]
    mov     rsi, rbp
    mov     edx, r12d
    call    rt_memcpy
    lea     rax, [rbx + TL_HEADER]
    mov     byte ptr [rax + r12], 0
.Ltlh_store:
    mov     dword ptr [rbx + TL_HEADERLEN], r12d
    mov     eax, 1
    pop     r12
    pop     rbp
    pop     rbx
.Ltlh_ret:
    ret

.global tablist_get_header
.type tablist_get_header, @function
tablist_get_header:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltlgh_ret
    lea     rax, [rdi + TL_HEADER]
.Ltlgh_ret:
    ret

.global tablist_header_len
.type tablist_header_len, @function
tablist_header_len:
    mov     eax, -1
    test    rdi, rdi
    jz      .Ltlhl_ret
    mov     eax, dword ptr [rdi + TL_HEADERLEN]
.Ltlhl_ret:
    ret

.global tablist_set_footer
.type tablist_set_footer, @function
tablist_set_footer:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltlf_ret
    cmp     edx, 63
    ja      .Ltlf_ret
    test    edx, edx
    js      .Ltlf_ret
    test    edx, edx
    jz      .Ltlf_ok
    test    rsi, rsi
    jz      .Ltlf_ret
.Ltlf_ok:
    push    rbx
    push    rbp
    push    r12
    mov     rbx, rdi
    mov     rbp, rsi
    mov     r12d, edx
    lea     rdi, [rbx + TL_FOOTER]
    xor     esi, esi
    mov     edx, 64
    call    rt_memset
    test    r12d, r12d
    jz      .Ltlf_store
    lea     rdi, [rbx + TL_FOOTER]
    mov     rsi, rbp
    mov     edx, r12d
    call    rt_memcpy
    lea     rax, [rbx + TL_FOOTER]
    mov     byte ptr [rax + r12], 0
.Ltlf_store:
    mov     dword ptr [rbx + TL_FOOTERLEN], r12d
    mov     eax, 1
    pop     r12
    pop     rbp
    pop     rbx
.Ltlf_ret:
    ret

.global tablist_get_footer
.type tablist_get_footer, @function
tablist_get_footer:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltlgf_ret
    lea     rax, [rdi + TL_FOOTER]
.Ltlgf_ret:
    ret

.global tablist_footer_len
.type tablist_footer_len, @function
tablist_footer_len:
    mov     eax, -1
    test    rdi, rdi
    jz      .Ltlfl_ret
    mov     eax, dword ptr [rdi + TL_FOOTERLEN]
.Ltlfl_ret:
    ret

# ---------------------------------------------------------------------------
# tablist_find(rdi=tl, rsi=name, edx=len) -> index or -1
# ---------------------------------------------------------------------------
.global tablist_find
.type tablist_find, @function
tablist_find:
    mov     eax, -1
    test    rdi, rdi
    jz      .Ltlfind_ret
    test    rsi, rsi
    jz      .Ltlfind_ret
    cmp     edx, 1
    jb      .Ltlfind_ret
    cmp     edx, 16
    ja      .Ltlfind_ret
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     rbp, rsi
    mov     r12d, edx
    xor     r13d, r13d
    mov     r14d, dword ptr [rbx + TL_COUNT]
.Ltlfind_loop:
    cmp     r13d, r14d
    jae     .Ltlfind_none
    mov     eax, r13d
    imul    eax, eax, TL_ESIZE
    lea     rcx, [rbx + TL_ENTRIES]
    add     rcx, rax
    cmp     dword ptr [rcx + TE_NAMELEN], r12d
    jne     .Ltlfind_next
    mov     rdi, rcx
    mov     rsi, rbp
    mov     edx, r12d
    call    rt_memcmp
    test    eax, eax
    jz      .Ltlfind_hit
.Ltlfind_next:
    inc     r13d
    jmp     .Ltlfind_loop
.Ltlfind_hit:
    mov     eax, r13d
    jmp     .Ltlfind_done
.Ltlfind_none:
    mov     eax, -1
.Ltlfind_done:
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
.Ltlfind_ret:
    ret

# ---------------------------------------------------------------------------
# tablist_add(rdi=tl, rsi=name, edx=len, ecx=latency, r8d=gamemode)
#   -> index or -1
# ---------------------------------------------------------------------------
.global tablist_add
.type tablist_add, @function
tablist_add:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltladd_fail
    test    rsi, rsi
    jz      .Ltladd_fail
    cmp     edx, 1
    jb      .Ltladd_fail
    cmp     edx, 16
    ja      .Ltladd_fail
    cmp     ecx, TL_LAT_MIN
    jl      .Ltladd_fail
    cmp     ecx, TL_LAT_MAX
    jg      .Ltladd_fail
    cmp     r8d, 3
    ja      .Ltladd_fail
    test    r8d, r8d
    js      .Ltladd_fail
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     rbp, rsi
    mov     r12d, edx
    mov     r13d, ecx
    mov     r14d, r8d
    mov     eax, dword ptr [rbx + TL_COUNT]
    cmp     eax, TL_EMAX
    jae     .Ltladd_fail_pop
    # duplicate check
    mov     rdi, rbx
    mov     rsi, rbp
    mov     edx, r12d
    call    tablist_find
    cmp     eax, -1
    jne     .Ltladd_fail_pop
    mov     eax, dword ptr [rbx + TL_COUNT]
    imul    eax, eax, TL_ESIZE
    lea     rdi, [rbx + TL_ENTRIES]
    add     rdi, rax
    push    rdi
    xor     esi, esi
    mov     edx, TL_ESIZE
    call    rt_memset
    pop     rdi
    mov     rsi, rbp
    mov     edx, r12d
    call    rt_memcpy
    mov     ecx, dword ptr [rbx + TL_COUNT]
    imul    ecx, ecx, TL_ESIZE
    lea     rdx, [rbx + TL_ENTRIES]
    add     rdx, rcx
    mov     byte ptr [rdx + r12], 0
    mov     dword ptr [rdx + TE_NAMELEN], r12d
    mov     dword ptr [rdx + TE_LATENCY], r13d
    mov     dword ptr [rdx + TE_GAMEMODE], r14d
    mov     dword ptr [rdx + TE_LISTED], 1
    mov     eax, dword ptr [rbx + TL_COUNT]
    lea     ecx, [rax + 1]
    mov     dword ptr [rbx + TL_COUNT], ecx
    jmp     .Ltladd_done
.Ltladd_fail_pop:
    mov     eax, -1
.Ltladd_done:
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Ltladd_fail:
    mov     eax, -1
    ret

# helper: entry ptr for index; rdi=tl, esi=idx -> rax ptr or 0
.type tl_entry_ptr, @function
tl_entry_ptr:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltep_ret
    test    esi, esi
    js      .Ltep_ret
    cmp     esi, dword ptr [rdi + TL_COUNT]
    jae     .Ltep_ret
    mov     eax, esi
    imul    eax, eax, TL_ESIZE
    lea     rdx, [rdi + TL_ENTRIES]
    lea     rax, [rdx + rax]
.Ltep_ret:
    ret

# ---------------------------------------------------------------------------
# tablist_remove(rdi=tl, esi=idx) -> 1/0 (swap with last, clear old)
# ---------------------------------------------------------------------------
.global tablist_remove
.type tablist_remove, @function
tablist_remove:
    push    rbx
    push    rbp
    push    r12
    mov     rbx, rdi
    mov     ebp, esi
    call    tl_entry_ptr
    test    rax, rax
    jz      .Ltlrem_fail
    mov     r12, rax                 # entry to remove
    mov     eax, dword ptr [rbx + TL_COUNT]
    dec     eax
    mov     dword ptr [rbx + TL_COUNT], eax
    cmp     ebp, eax
    je      .Ltlrem_clear
    # copy last entry into slot ebp
    mov     ecx, eax
    imul    ecx, ecx, TL_ESIZE
    lea     rdx, [rbx + TL_ENTRIES]
    add     rdx, rcx
    mov     rdi, r12
    mov     rsi, rdx
    mov     edx, TL_ESIZE
    call    rt_memcpy
.Ltlrem_clear:
    # zero the now-unused last slot
    mov     eax, dword ptr [rbx + TL_COUNT]
    imul    eax, eax, TL_ESIZE
    lea     rdi, [rbx + TL_ENTRIES]
    add     rdi, rax
    xor     esi, esi
    mov     edx, TL_ESIZE
    call    rt_memset
    mov     eax, 1
    jmp     .Ltlrem_ret
.Ltlrem_fail:
    xor     eax, eax
.Ltlrem_ret:
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# latency accessors
# ---------------------------------------------------------------------------
.global tablist_set_latency
.type tablist_set_latency, @function
# rdi=tl, esi=idx, edx=latency -> 1/0
tablist_set_latency:
    cmp     edx, TL_LAT_MIN
    jl      .Ltlsl_fail
    cmp     edx, TL_LAT_MAX
    jg      .Ltlsl_fail
    mov     r8d, edx
    call    tl_entry_ptr
    test    rax, rax
    jz      .Ltlsl_fail
    mov     dword ptr [rax + TE_LATENCY], r8d
    mov     eax, 1
    ret
.Ltlsl_fail:
    xor     eax, eax
    ret

.global tablist_get_latency
.type tablist_get_latency, @function
# rdi=tl, esi=idx -> eax latency or -2
tablist_get_latency:
    call    tl_entry_ptr
    test    rax, rax
    jz      .Ltlgl_bad
    mov     eax, dword ptr [rax + TE_LATENCY]
    ret
.Ltlgl_bad:
    mov     eax, -2
    ret

.global tablist_get_gamemode
.type tablist_get_gamemode, @function
tablist_get_gamemode:
    call    tl_entry_ptr
    test    rax, rax
    jz      .Ltlgg_bad
    mov     eax, dword ptr [rax + TE_GAMEMODE]
    ret
.Ltlgg_bad:
    mov     eax, -1
    ret

.global tablist_set_gamemode
.type tablist_set_gamemode, @function
tablist_set_gamemode:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltlsg_ret
    test    edx, edx
    js      .Ltlsg_ret
    cmp     edx, 3
    ja      .Ltlsg_ret
    mov     r8d, edx
    call    tl_entry_ptr
    test    rax, rax
    jz      .Ltlsg_ret
    mov     dword ptr [rax + TE_GAMEMODE], r8d
    mov     eax, 1
.Ltlsg_ret:
    ret

.global tablist_set_listed
.type tablist_set_listed, @function
tablist_set_listed:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltlsl2_ret
    cmp     edx, 1
    ja      .Ltlsl2_ret
    test    edx, edx
    js      .Ltlsl2_ret
    mov     r8d, edx
    call    tl_entry_ptr
    test    rax, rax
    jz      .Ltlsl2_ret
    mov     dword ptr [rax + TE_LISTED], r8d
    mov     eax, 1
.Ltlsl2_ret:
    ret

.global tablist_is_listed
.type tablist_is_listed, @function
tablist_is_listed:
    call    tl_entry_ptr
    test    rax, rax
    jz      .Ltlil_no
    mov     eax, dword ptr [rax + TE_LISTED]
    and     eax, 1
    ret
.Ltlil_no:
    xor     eax, eax
    ret

.global tablist_entry_name
.type tablist_entry_name, @function
tablist_entry_name:
    call    tl_entry_ptr
    ret

.global tablist_entry_name_len
.type tablist_entry_name_len, @function
tablist_entry_name_len:
    call    tl_entry_ptr
    test    rax, rax
    jz      .Ltlen_bad
    mov     eax, dword ptr [rax + TE_NAMELEN]
    ret
.Ltlen_bad:
    mov     eax, -1
    ret

.global tablist_count
.type tablist_count, @function
tablist_count:
    mov     eax, -1
    test    rdi, rdi
    jz      .Ltlcnt_ret
    mov     eax, dword ptr [rdi + TL_COUNT]
.Ltlcnt_ret:
    ret

.global tablist_listed_count
.type tablist_listed_count, @function
tablist_listed_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Ltlsc_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    xor     r12d, r12d
    xor     r13d, r13d
    mov     ecx, dword ptr [rbx + TL_COUNT]
.Ltlsc_loop:
    cmp     r13d, ecx
    jae     .Ltlsc_done
    mov     eax, r13d
    imul    eax, eax, TL_ESIZE
    lea     rdx, [rbx + TL_ENTRIES]
    add     rdx, rax
    mov     eax, dword ptr [rdx + TE_LISTED]
    and     eax, 1
    add     r12d, eax
    inc     r13d
    jmp     .Ltlsc_loop
.Ltlsc_done:
    mov     eax, r12d
    pop     r13
    pop     r12
    pop     rbx
.Ltlsc_ret:
    ret

.global tablist_add_latency
.type tablist_add_latency, @function
# rdi=tl, esi=idx, edx=delta -> eax new latency or 0x80000000
tablist_add_latency:
    push    rbx
    push    rbp
    push    r12
    mov     rbx, rdi
    movsxd  rbp, edx
    call    tl_entry_ptr
    test    rax, rax
    jz      .Ltlal_bad
    mov     r12, rax
    mov     ecx, dword ptr [r12 + TE_LATENCY]
    movsxd  rax, ecx
    add     rax, rbp
    cmp     rax, TL_LAT_MIN
    jge     .Ltlal_hi
    mov     eax, TL_LAT_MIN
    jmp     .Ltlal_store
.Ltlal_hi:
    cmp     rax, TL_LAT_MAX
    jle     .Ltlal_store
    mov     eax, TL_LAT_MAX
.Ltlal_store:
    mov     dword ptr [r12 + TE_LATENCY], eax
    jmp     .Ltlal_done
.Ltlal_bad:
    mov     eax, 0x80000000
.Ltlal_done:
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global tablist_clear_entries
.type tablist_clear_entries, @function
tablist_clear_entries:
    test    rdi, rdi
    jz      .Ltlce_ret
    push    rbx
    mov     rbx, rdi
    mov     dword ptr [rbx + TL_COUNT], 0
    lea     rdi, [rbx + TL_ENTRIES]
    xor     esi, esi
    mov     edx, TL_EMAX * TL_ESIZE
    call    rt_memset
    pop     rbx
.Ltlce_ret:
    ret

# ---------------------------------------------------------------------------
# tablist_serialize(rdi=tl, rsi=out, edx=cap) -> 464 or 0
# ---------------------------------------------------------------------------
.global tablist_serialize
.type tablist_serialize, @function
tablist_serialize:
    push    rbx
    push    rbp
    push    r12
    test    rdi, rdi
    jz      .Ltlser_fail
    test    rsi, rsi
    jz      .Ltlser_fail
    cmp     edx, TL_BYTES
    jb      .Ltlser_fail
    mov     rbx, rdi
    mov     rbp, rsi
    mov     rdi, rbp
    xor     esi, esi
    mov     edx, TL_BYTES
    call    rt_memset
    mov     dword ptr [rbp + 0], 0x31304C54
    mov     eax, dword ptr [rbx + TL_HEADERLEN]
    mov     dword ptr [rbp + 4], eax
    lea     rdi, [rbp + 8]
    lea     rsi, [rbx + TL_HEADER]
    mov     edx, 64
    call    rt_memcpy
    mov     eax, dword ptr [rbx + TL_FOOTERLEN]
    mov     dword ptr [rbp + 72], eax
    lea     rdi, [rbp + 76]
    lea     rsi, [rbx + TL_FOOTER]
    mov     edx, 64
    call    rt_memcpy
    mov     eax, dword ptr [rbx + TL_COUNT]
    mov     dword ptr [rbp + 140], eax
    # copy entries (count * 40)
    imul    edx, eax, TL_ESIZE
    test    edx, edx
    jz      .Ltlser_ok
    lea     rdi, [rbp + 144]
    lea     rsi, [rbx + TL_ENTRIES]
    call    rt_memcpy
.Ltlser_ok:
    mov     eax, TL_BYTES
    jmp     .Ltlser_ret
.Ltlser_fail:
    xor     eax, eax
.Ltlser_ret:
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# tablist_deserialize(rdi=buf, rsi=len) -> ptr or 0
# ---------------------------------------------------------------------------
.global tablist_deserialize
.type tablist_deserialize, @function
tablist_deserialize:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     rbp, rsi
    test    rbx, rbx
    jz      .Ltlde_fail
    cmp     rbp, TL_BYTES
    jb      .Ltlde_fail
    cmp     dword ptr [rbx + 0], 0x31304C54
    jne     .Ltlde_fail
    mov     eax, dword ptr [rbx + 4]
    cmp     eax, 63
    ja      .Ltlde_fail
    mov     eax, dword ptr [rbx + 72]
    cmp     eax, 63
    ja      .Ltlde_fail
    mov     r14d, dword ptr [rbx + 140]
    cmp     r14d, TL_EMAX
    ja      .Ltlde_fail
    xor     r12d, r12d
.Ltlde_val_loop:
    cmp     r12d, r14d
    jae     .Ltlde_valid
    mov     eax, r12d
    imul    eax, eax, TL_ESIZE
    lea     rdx, [rbx + 144]
    add     rdx, rax
    mov     ecx, dword ptr [rdx + TE_NAMELEN]
    cmp     ecx, 1
    jb      .Ltlde_fail
    cmp     ecx, 16
    ja      .Ltlde_fail
    mov     ecx, dword ptr [rdx + TE_LATENCY]
    cmp     ecx, TL_LAT_MIN
    jl      .Ltlde_fail
    cmp     ecx, TL_LAT_MAX
    jg      .Ltlde_fail
    mov     ecx, dword ptr [rdx + TE_GAMEMODE]
    cmp     ecx, 3
    ja      .Ltlde_fail
    mov     ecx, dword ptr [rdx + TE_LISTED]
    cmp     ecx, 1
    ja      .Ltlde_fail
    inc     r12d
    jmp     .Ltlde_val_loop
.Ltlde_valid:
    mov     edi, TL_BYTES
    call    rt_alloc
    test    rax, rax
    jz      .Ltlde_fail
    mov     r12, rax
    mov     rdi, r12
    xor     esi, esi
    mov     edx, TL_BYTES
    call    rt_memset
    # header
    mov     eax, dword ptr [rbx + 4]
    mov     dword ptr [r12 + TL_HEADERLEN], eax
    lea     rdi, [r12 + TL_HEADER]
    lea     rsi, [rbx + 8]
    mov     edx, 64
    call    rt_memcpy
    lea     rax, [r12 + TL_HEADER]
    mov     ecx, dword ptr [r12 + TL_HEADERLEN]
    mov     byte ptr [rax + rcx], 0
    # footer
    mov     eax, dword ptr [rbx + 72]
    mov     dword ptr [r12 + TL_FOOTERLEN], eax
    lea     rdi, [r12 + TL_FOOTER]
    lea     rsi, [rbx + 76]
    mov     edx, 64
    call    rt_memcpy
    lea     rax, [r12 + TL_FOOTER]
    mov     ecx, dword ptr [r12 + TL_FOOTERLEN]
    mov     byte ptr [rax + rcx], 0
    # count and entries
    mov     dword ptr [r12 + TL_COUNT], r14d
    test    r14d, r14d
    jz      .Ltlde_ok
    lea     rdi, [r12 + TL_ENTRIES]
    lea     rsi, [rbx + 144]
    mov     edx, r14d
    imul    edx, edx, TL_ESIZE
    call    rt_memcpy
    # NUL-terminate each name
    xor     r13d, r13d
.Ltlde_nul_loop:
    cmp     r13d, r14d
    jae     .Ltlde_ok
    mov     eax, r13d
    imul    eax, eax, TL_ESIZE
    lea     rdx, [r12 + TL_ENTRIES]
    add     rdx, rax
    mov     ecx, dword ptr [rdx + TE_NAMELEN]
    mov     byte ptr [rdx + rcx], 0
    inc     r13d
    jmp     .Ltlde_nul_loop
.Ltlde_ok:
    mov     rax, r12
    jmp     .Ltlde_ret
.Ltlde_fail:
    xor     eax, eax
.Ltlde_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
