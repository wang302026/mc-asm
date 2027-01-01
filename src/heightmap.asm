.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 7 - Heightmap (net.minecraft.world.level.levelgen.Heightmap) data core
#
# Layout (304 bytes, arena, 16-byte aligned):
#   +0    qword raw[37]  ; SimpleBitStorage bits=9, size=256 (host-endian cells)
#   +296  dword minY     ; default -64
#   +300  dword type     ; Heightmap.Types id 0..5 (informational)
#
# Semantics matching 26.3:
#   index(x,z) = x + z*16
#   stored = firstAvailableY - minY, 9 bits (0 => column untouched = minY)
#   getHighestTaken = getFirstAvailable - 1
#   Types: 0 WORLD_SURFACE_WG, 1 WORLD_SURFACE, 2 OCEAN_FLOOR_WG,
#          3 OCEAN_FLOOR, 4 MOTION_BLOCKING, 5 MOTION_BLOCKING_NO_LEAVES
#   Usage: WORLDGEN=0 (types 0,2), LIVE_WORLD=1 (type 3), CLIENT=2 (1,4,5)
#
# ABI:
#   heightmap_raw_longs() -> eax = 37
#   heightmap_create(edi=min_y) -> rax=hm or 0
#   heightmap_create_type(edi=min_y, esi=type) -> rax=hm or 0
#   heightmap_get_raw(rdi=hm) -> rax=raw ptr (37 qwords)
#   heightmap_get_index(rdi=hm, esi=index 0..255) -> eax=firstAvailableY or -1
#   heightmap_get_first_available(rdi=hm, esi=x, edx=z) -> eax y or -1
#   heightmap_get_highest_taken(rdi=hm, esi=x, edx=z) -> eax y or -1
#   heightmap_set_index(rdi=hm, esi=index, edx=world_y) -> eax ok
#   heightmap_set_first_available(rdi=hm, esi=x, edx=z, ecx=world_y) -> eax ok
#   heightmap_update_column(rdi=hm, rsi=grid, edx=x, ecx=z, r8=predicate) -> eax ok
#       predicate: rdi=block_state(u32) -> eax bool; 0 predicate => any non-air
#   heightmap_prime_from_grid(rdi=hm, rsi=grid, rdx=predicate) -> eax ok
#   heightmap_type_name(edi=type) -> rax=ptr, rdx=len, rcx=ok
#   heightmap_type_id(rdi=ptr, rsi=len) -> eax id or -1
#   heightmap_type_usage(edi=type) -> eax 0/1/2 or -1
#   heightmap_type_send_to_client(edi=type) -> eax 0/1
#   heightmap_type_keep_after_worldgen(edi=type) -> eax 0/1
# ---------------------------------------------------------------------------

.equ HM_RAW, 0
.equ HM_MINY, 296
.equ HM_TYPE, 300
.equ HM_SIZE, 304
.equ HM_BITS, 9
.equ HM_COUNT, 256
.equ HM_RAW_LONGS, 37

.section .rodata
hm_t0: .ascii "WORLD_SURFACE_WG"
hm_t0_end:
hm_t1: .ascii "WORLD_SURFACE"
hm_t1_end:
hm_t2: .ascii "OCEAN_FLOOR_WG"
hm_t2_end:
hm_t3: .ascii "OCEAN_FLOOR"
hm_t3_end:
hm_t4: .ascii "MOTION_BLOCKING"
hm_t4_end:
hm_t5: .ascii "MOTION_BLOCKING_NO_LEAVES"
hm_t5_end:
.align 8
hm_type_table:
    .quad hm_t0, hm_t0_end - hm_t0
    .quad hm_t1, hm_t1_end - hm_t1
    .quad hm_t2, hm_t2_end - hm_t2
    .quad hm_t3, hm_t3_end - hm_t3
    .quad hm_t4, hm_t4_end - hm_t4
    .quad hm_t5, hm_t5_end - hm_t5

.section .text

.global heightmap_raw_longs
.type heightmap_raw_longs, @function
heightmap_raw_longs:
    mov     eax, HM_RAW_LONGS
    ret

.global heightmap_create_type
.type heightmap_create_type, @function
heightmap_create_type:
    push    rbx
    push    r12
    mov     ebx, edi               # minY
    mov     r12d, esi              # type
    mov     edi, HM_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lhmct_ret
    mov     rdi, rax
    push    rax
    xor     esi, esi
    mov     edx, HM_SIZE
    call    rt_memset
    pop     rax
    mov     dword ptr [rax + HM_MINY], ebx
    mov     dword ptr [rax + HM_TYPE], r12d
.Lhmct_ret:
    pop     r12
    pop     rbx
    ret

.global heightmap_create
.type heightmap_create, @function
heightmap_create:
    xor     esi, esi
    jmp     heightmap_create_type

.global heightmap_get_min_y
.type heightmap_get_min_y, @function
heightmap_get_min_y:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lhmgm_ret
    mov     eax, dword ptr [rdi + HM_MINY]
.Lhmgm_ret:
    ret

.global heightmap_get_type
.type heightmap_get_type, @function
heightmap_get_type:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lhmgt_ret
    mov     eax, dword ptr [rdi + HM_TYPE]
.Lhmgt_ret:
    ret

.global heightmap_get_raw
.type heightmap_get_raw, @function
heightmap_get_raw:
    test    rdi, rdi
    jz      .Lhmgr_none
    mov     rax, rdi
    ret
.Lhmgr_none:
    xor     eax, eax
    ret

.global heightmap_get_index
.type heightmap_get_index, @function
heightmap_get_index:
    push    rbx
    mov     rbx, rdi
    test    rbx, rbx
    jz      .Lhmgi_bad
    cmp     esi, HM_COUNT
    jae     .Lhmgi_bad
    mov     rdi, rbx
    mov     edx, HM_COUNT
    mov     ecx, esi
    mov     esi, HM_BITS
    call    simple_bit_storage_get
    test    rdx, rdx
    jz      .Lhmgi_bad
    add     eax, dword ptr [rbx + HM_MINY]
    jmp     .Lhmgi_ret
.Lhmgi_bad:
    mov     eax, -1
.Lhmgi_ret:
    pop     rbx
    ret

.global heightmap_get_first_available
.type heightmap_get_first_available, @function
heightmap_get_first_available:
    test    rdi, rdi
    jz      .Lhmgfa_bad
    cmp     esi, 15
    ja      .Lhmgfa_bad
    cmp     edx, 15
    ja      .Lhmgfa_bad
    mov     eax, edx
    shl     eax, 4
    add     eax, esi
    mov     esi, eax
    jmp     heightmap_get_index
.Lhmgfa_bad:
    mov     eax, -1
    ret

.global heightmap_get_highest_taken
.type heightmap_get_highest_taken, @function
heightmap_get_highest_taken:
    push    rbx
    call    heightmap_get_first_available
    sub     eax, 1
    pop     rbx
    ret

.global heightmap_set_index
.type heightmap_set_index, @function
heightmap_set_index:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    test    rbx, rbx
    jz      .Lhmsi_fail
    cmp     r12d, HM_COUNT
    jae     .Lhmsi_fail
    mov     eax, r13d
    sub     eax, dword ptr [rbx + HM_MINY]
    cmp     eax, 511
    ja      .Lhmsi_fail
    mov     rdi, rbx
    mov     esi, HM_BITS
    mov     edx, HM_COUNT
    mov     ecx, r12d
    mov     r8d, eax
    call    simple_bit_storage_set
    # rax=old, rdx=ok
    mov     eax, edx
    jmp     .Lhmsi_ret
.Lhmsi_fail:
    xor     eax, eax
.Lhmsi_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global heightmap_set_first_available
.type heightmap_set_first_available, @function
heightmap_set_first_available:
    test    rdi, rdi
    jz      .Lhmsfa_bad
    cmp     esi, 15
    ja      .Lhmsfa_bad
    cmp     edx, 15
    ja      .Lhmsfa_bad
    mov     eax, edx
    shl     eax, 4
    add     eax, esi
    mov     esi, eax
    mov     edx, ecx
    jmp     heightmap_set_index
.Lhmsfa_bad:
    xor     eax, eax
    ret

.global heightmap_update_column
.type heightmap_update_column, @function
heightmap_update_column:
    # rdi=hm, rsi=grid, edx=x, ecx=z, r8=predicate
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13d, edx
    mov     r14d, ecx
    mov     r15, r8
    test    rbx, rbx
    jz      .Lhmuc_fail
    test    r12, r12
    jz      .Lhmuc_fail
    cmp     r13d, 15
    ja      .Lhmuc_fail
    cmp     r14d, 15
    ja      .Lhmuc_fail
    mov     ebp, 319
.Lhmuc_loop:
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, ebp
    mov     ecx, r14d
    call    chunk_grid_get_block
    cmp     eax, -1
    je      .Lhmuc_next
    test    eax, eax
    jz      .Lhmuc_next
    test    r15, r15
    jz      .Lhmuc_found
    mov     edi, eax
    call    r15
    test    eax, eax
    jnz     .Lhmuc_found
.Lhmuc_next:
    dec     ebp
    cmp     ebp, -64
    jge     .Lhmuc_loop
    # none found: firstAvailable = minY
    mov     ecx, dword ptr [rbx + HM_MINY]
    jmp     .Lhmuc_store
.Lhmuc_found:
    lea     ecx, [rbp + 1]
.Lhmuc_store:
    mov     rdi, rbx
    mov     esi, r13d
    mov     edx, r14d
    call    heightmap_set_first_available
    jmp     .Lhmuc_ret
.Lhmuc_fail:
    xor     eax, eax
.Lhmuc_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.macro HM_FAST_HIT idxreg
    mov     eax, \idxreg
    and     eax, 255
    cmp     byte ptr [rsp + rax], 0
    jne     .Lhmfh_skip\@
    mov     byte ptr [rsp + rax], 1
    dec     r13d
    # stored = (si*16 + local_y + 1) + 64 - minY  (grid min world y = -64)
    mov     r10d, \idxreg
    shr     r10d, 8
    mov     r11d, r14d
    shl     r11d, 4
    add     r10d, r11d
    sub     r10d, 63
    sub     r10d, dword ptr [rbx + HM_MINY]
    # pack 9-bit values, 7 per qword (SimpleBitStorage bits=9 size=256)
    xor     edx, edx
    mov     ecx, 7
    div     ecx                    # eax = col / 7 (cell), edx = col % 7 (lane)
    mov     ecx, edx
    imul    ecx, ecx, 9
    shl     r10, cl
    or      qword ptr [rbx + rax * 8], r10
.Lhmfh_skip\@:
.endm

.global heightmap_prime_from_grid
.type heightmap_prime_from_grid, @function
heightmap_prime_from_grid:
    # rdi=hm, rsi=grid, rdx=predicate -> eax ok
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 264               # found[256] at [rsp]; keeps call alignment
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rdx
    test    rbx, rbx
    jz      .Lhmpfg_fail
    test    r12, r12
    jz      .Lhmpfg_fail
    test    r13, r13
    jnz     .Lhmpfg_slow

    # Fast path: predicate == NULL (any non-air block). Scan sections from the
    # top down in linear memory; the first non-air cell seen for a column is
    # its height. All-zero qwords are skipped two blocks at a time.
    xor     eax, eax
    mov     rdi, rbx
    mov     ecx, 37
    rep stosq                      # clear raw[37]
    mov     rdi, rsp
    mov     ecx, 32
    rep stosq                      # clear found[256]
    mov     r13d, 256              # remaining columns
    mov     r14d, 23               # section index, top-down
.Lhmf_sec_loop:
    mov     eax, r14d
    mov     r15, qword ptr [r12 + rax * 8]
    test    r15, r15
    jz      .Lhmf_next_sec
    mov     ebp, 4094              # low cell index of current qword (cell 0..4095)
    lea     r8, [r15 + 16384]      # one past last qword
.Lhmf_qloop:
    sub     r8, 8
    mov     rax, qword ptr [r8]
    test    rax, rax
    jz      .Lhmf_qnext
    cmp     dword ptr [r8 + 4], 0  # odd cell (high dword)
    je      .Lhmf_check_low
    lea     esi, [rbp + 1]
    HM_FAST_HIT esi
.Lhmf_check_low:
    cmp     dword ptr [r8], 0      # even cell (low dword)
    je      .Lhmf_qnext
    mov     edi, ebp
    HM_FAST_HIT edi
    test    r13d, r13d
    jz      .Lhmf_done
.Lhmf_qnext:
    sub     ebp, 2
    cmp     r8, r15
    ja      .Lhmf_qloop
.Lhmf_next_sec:
    test    r13d, r13d
    jz      .Lhmf_done
    dec     r14d
    jns     .Lhmf_sec_loop
.Lhmf_done:
    mov     eax, 1
    jmp     .Lhmpfg_ret

.Lhmpfg_slow:
    xor     r14d, r14d             # x
.Lhmpfg_x:
    cmp     r14d, 16
    jae     .Lhmpfg_ok
    xor     r15d, r15d             # z
.Lhmpfg_z:
    cmp     r15d, 16
    jae     .Lhmpfg_x_next
    mov     rdi, rbx
    mov     rsi, r12
    mov     edx, r14d
    mov     ecx, r15d
    mov     r8, r13
    call    heightmap_update_column
    inc     r15d
    jmp     .Lhmpfg_z
.Lhmpfg_x_next:
    inc     r14d
    jmp     .Lhmpfg_x
.Lhmpfg_ok:
    mov     eax, 1
    jmp     .Lhmpfg_ret
.Lhmpfg_fail:
    xor     eax, eax
.Lhmpfg_ret:
    add     rsp, 264
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global heightmap_type_name
.type heightmap_type_name, @function
heightmap_type_name:
    cmp     edi, 6
    jae     .Lhmtn_bad
    lea     rax, [rip + hm_type_table]
    mov     ecx, edi
    shl     rcx, 4
    mov     rdx, qword ptr [rax + rcx + 8]
    mov     rax, qword ptr [rax + rcx]
    mov     ecx, 1
    ret
.Lhmtn_bad:
    xor     eax, eax
    xor     edx, edx
    xor     ecx, ecx
    ret

.global heightmap_type_id
.type heightmap_type_id, @function
heightmap_type_id:
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     r12, rdi               # ptr
    mov     r13, rsi               # len
    xor     ebx, ebx
.Lhmti_loop:
    cmp     ebx, 6
    jae     .Lhmti_no
    lea     rax, [rip + hm_type_table]
    mov     ecx, ebx
    shl     rcx, 4
    cmp     qword ptr [rax + rcx + 8], r13
    jne     .Lhmti_next
    mov     rdi, r12
    mov     rsi, qword ptr [rax + rcx]
    mov     rdx, r13
    call    rt_memcmp
    test    eax, eax
    jz      .Lhmti_found
.Lhmti_next:
    inc     ebx
    jmp     .Lhmti_loop
.Lhmti_found:
    mov     eax, ebx
    jmp     .Lhmti_ret
.Lhmti_no:
    mov     eax, -1
.Lhmti_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global heightmap_type_usage
.type heightmap_type_usage, @function
heightmap_type_usage:
    cmp     edi, 6
    jae     .Lhmtu_bad
    cmp     edi, 0
    je      .Lhmtu_worldgen
    cmp     edi, 2
    je      .Lhmtu_worldgen
    cmp     edi, 3
    je      .Lhmtu_live
    mov     eax, 2                  # CLIENT
    ret
.Lhmtu_worldgen:
    xor     eax, eax
    ret
.Lhmtu_live:
    mov     eax, 1
    ret
.Lhmtu_bad:
    mov     eax, -1
    ret

.global heightmap_type_send_to_client
.type heightmap_type_send_to_client, @function
heightmap_type_send_to_client:
    call    heightmap_type_usage
    cmp     eax, 2
    sete    al
    movzx   eax, al
    ret

.global heightmap_type_keep_after_worldgen
.type heightmap_type_keep_after_worldgen, @function
heightmap_type_keep_after_worldgen:
    call    heightmap_type_usage
    test    eax, eax
    js      .Lhmtk_bad
    setne   al
    movzx   eax, al
    ret
.Lhmtk_bad:
    xor     eax, eax
    ret

.section .note.GNU-stack,"",@progbits
