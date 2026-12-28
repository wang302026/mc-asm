.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 10 - LevelChunk binary snapshot (MCAS format v1)
#
# Purpose: deterministic serialize/deserialize of a LevelChunk independent of
# Anvil/NBT, used for save-load round trips and network chunk payloads.
#
# File layout (all multi-byte fields little-endian):
#   +0  dword magic 'MCAS' (0x5341434D)
#   +4  dword version = 1
#   +8  dword chunkX
#   +12 dword chunkZ
#   +16 dword ChunkStatus (0..11)
#   +20 dword flags (bit0 = light payload present, bit1 = heightmaps present)
#   +24 dword reserved = 0
#   +28 dword FNV-1a 32 checksum over the whole snapshot with bytes 28..31
#            treated as zero
#   +32 body:
#       block sections, for section 0..23:
#         u16 runCount (0 => section pointer absent => all air)
#         runCount * { u32 state, u16 runLength } covering 4096 cells in
#         local index order ((y&15)<<8 | z<<4 | x)
#       if flags bit0:
#         for kind in {block, sky}, for section 0..23:
#           u8 present; if present: 4096 * u8 light level
#       if flags bit1:
#         u32 heightmapMask (bit t = type t present)
#         for each present type, in ascending type order:
#           256 * i32 firstAvailableY (index order x + z*16)
#
# API:
#   chunk_snapshot(rdi=lc, rsi=out, rdx=cap) -> rax=bytes, rdx=ok
#   chunk_deserialize(rdi=buf, rsi=len) -> rax=LevelChunk* or 0
# ---------------------------------------------------------------------------

.equ CIO_BUF, 0
.equ CIO_CAP, 8
.equ CIO_POS, 16
.equ CIO_SIZE, 32
.equ CIO_HDR_SIZE, 32
.equ CIO_MAGIC, 0x5341434D
.equ CIO_VERSION, 1
.equ CIO_MAX_SNAP, 640000

.section .text

# ---------- writer helpers (ctx at rdi) ----------
.type cio_w_bytes, @function
cio_w_bytes:
    # rdi=ctx, rsi=src, rdx=len -> eax 1/0
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rdx
    mov     rax, qword ptr [rbx + CIO_POS]
    lea     rcx, [rax + r13]
    jc      .Lciowb_fail
    cmp     rcx, qword ptr [rbx + CIO_CAP]
    ja      .Lciowb_fail
    mov     rdi, qword ptr [rbx + CIO_BUF]
    add     rdi, rax
    mov     rsi, r12
    mov     rdx, r13
    call    rt_memcpy
    mov     rax, qword ptr [rbx + CIO_POS]
    add     rax, r13
    mov     qword ptr [rbx + CIO_POS], rax
    mov     eax, 1
    jmp     .Lciowb_ret
.Lciowb_fail:
    xor     eax, eax
.Lciowb_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.type cio_w_u8, @function
cio_w_u8:
    sub     rsp, 24
    mov     byte ptr [rsp], sil
    lea     rsi, [rsp]
    mov     edx, 1
    call    cio_w_bytes
    add     rsp, 24
    ret

.type cio_w_u16, @function
cio_w_u16:
    sub     rsp, 24
    mov     word ptr [rsp], si
    lea     rsi, [rsp]
    mov     edx, 2
    call    cio_w_bytes
    add     rsp, 24
    ret

.type cio_w_u32, @function
cio_w_u32:
    sub     rsp, 24
    mov     dword ptr [rsp], esi
    lea     rsi, [rsp]
    mov     edx, 4
    call    cio_w_bytes
    add     rsp, 24
    ret

.type cio_w_u64, @function
cio_w_u64:
    sub     rsp, 24
    mov     qword ptr [rsp], rsi
    lea     rsi, [rsp]
    mov     edx, 8
    call    cio_w_bytes
    add     rsp, 24
    ret

# ---------- reader helpers (ctx at rdi) ----------
.type cio_r_bytes, @function
cio_r_bytes:
    # rdi=ctx, rsi=dst, rdx=len -> eax 1/0
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rdx
    mov     rax, qword ptr [rbx + CIO_POS]
    lea     rcx, [rax + r13]
    jc      .Lciorb_fail
    cmp     rcx, qword ptr [rbx + CIO_CAP]
    ja      .Lciorb_fail
    mov     rsi, qword ptr [rbx + CIO_BUF]
    add     rsi, rax
    mov     rdi, r12
    mov     rdx, r13
    call    rt_memcpy
    mov     rax, qword ptr [rbx + CIO_POS]
    add     rax, r13
    mov     qword ptr [rbx + CIO_POS], rax
    mov     eax, 1
    jmp     .Lciorb_ret
.Lciorb_fail:
    xor     eax, eax
.Lciorb_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.type cio_r_u8, @function
cio_r_u8:
    sub     rsp, 24
    lea     rsi, [rsp]
    mov     edx, 1
    call    cio_r_bytes
    xor     edx, edx
    test    eax, eax
    jz      .Lcioru8_ret
    movzx   eax, byte ptr [rsp]
    mov     edx, 1
.Lcioru8_ret:
    add     rsp, 24
    ret

.type cio_r_u16, @function
cio_r_u16:
    sub     rsp, 24
    lea     rsi, [rsp]
    mov     edx, 2
    call    cio_r_bytes
    xor     edx, edx
    test    eax, eax
    jz      .Lcioru16_ret
    movzx   eax, word ptr [rsp]
    mov     edx, 1
.Lcioru16_ret:
    add     rsp, 24
    ret

.type cio_r_u32, @function
cio_r_u32:
    sub     rsp, 24
    lea     rsi, [rsp]
    mov     edx, 4
    call    cio_r_bytes
    xor     edx, edx
    test    eax, eax
    jz      .Lcioru32_ret
    mov     eax, dword ptr [rsp]
    mov     edx, 1
.Lcioru32_ret:
    add     rsp, 24
    ret

# FNV-1a 32 of snapshot, treating header bytes 28..31 as zero
.type cio_fnv32, @function
cio_fnv32:
    # rdi=buf, rsi=len -> eax
    mov     r8, rdi
    mov     r9, rsi
    mov     eax, 2166136261
    xor     ecx, ecx
.Lciofnv_loop:
    cmp     rcx, r9
    jae     .Lciofnv_done
    movzx   edx, byte ptr [r8 + rcx]
    cmp     rcx, 28
    jb      .Lciofnv_mix
    cmp     rcx, 31
    ja      .Lciofnv_mix
    xor     edx, edx
.Lciofnv_mix:
    xor     eax, edx
    imul    eax, eax, 16777619
    inc     rcx
    jmp     .Lciofnv_loop
.Lciofnv_done:
    ret

# ---------- chunk_snapshot ----------
.global chunk_snapshot
.type chunk_snapshot, @function
chunk_snapshot:
    # rdi=lc, rsi=out, rdx=cap -> rax=bytes, rdx=ok
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 96
    # local ctx at rsp+0 (32 bytes); scratch scalars rsp+32..
    test    rdi, rdi
    jz      .Lcsnap_fail
    test    rsi, rsi
    jz      .Lcsnap_fail
    cmp     rdx, CIO_HDR_SIZE
    jb      .Lcsnap_fail
    mov     r12, rdi                # lc
    mov     qword ptr [rsp + CIO_BUF], rsi
    mov     qword ptr [rsp + CIO_CAP], rdx
    mov     qword ptr [rsp + CIO_POS], 0
    mov     r13, rsi                # out base
    # header
    lea     rdi, [rsp + CIO_BUF]
    mov     esi, CIO_MAGIC
    call    cio_w_u32
    test    eax, eax
    jz      .Lcsnap_fail
    lea     rdi, [rsp + CIO_BUF]
    mov     esi, CIO_VERSION
    call    cio_w_u32
    test    eax, eax
    jz      .Lcsnap_fail
    mov     rdi, r12
    call    level_chunk_x
    mov     esi, eax
    lea     rdi, [rsp + CIO_BUF]
    call    cio_w_u32
    test    eax, eax
    jz      .Lcsnap_fail
    mov     rdi, r12
    call    level_chunk_z
    mov     esi, eax
    lea     rdi, [rsp + CIO_BUF]
    call    cio_w_u32
    test    eax, eax
    jz      .Lcsnap_fail
    mov     rdi, r12
    call    level_chunk_status
    mov     esi, eax
    lea     rdi, [rsp + CIO_BUF]
    call    cio_w_u32
    test    eax, eax
    jz      .Lcsnap_fail
    lea     rdi, [rsp + CIO_BUF]
    mov     esi, 3                  # flags: light | heightmaps
    call    cio_w_u32
    test    eax, eax
    jz      .Lcsnap_fail
    lea     rdi, [rsp + CIO_BUF]
    xor     esi, esi                # reserved
    call    cio_w_u32
    test    eax, eax
    jz      .Lcsnap_fail
    lea     rdi, [rsp + CIO_BUF]
    xor     esi, esi                # checksum placeholder
    call    cio_w_u32
    test    eax, eax
    jz      .Lcsnap_fail

    mov     rdi, r12
    call    level_chunk_grid
    mov     qword ptr [rsp + 40], rax   # grid
    mov     rdi, r12
    call    level_chunk_light
    mov     qword ptr [rsp + 48], rax   # cl

    # ---- sections RLE ----
    xor     r14d, r14d              # section
.Lcsnap_sec:
    cmp     r14d, 24
    jae     .Lcsnap_light
    mov     rdi, qword ptr [rsp + 40]
    mov     esi, r14d
    call    chunk_grid_section
    test    rax, rax
    jz      .Lcsnap_sec_absent
    # placeholder runCount
    mov     rax, qword ptr [rsp + CIO_POS]
    mov     qword ptr [rsp + 56], rax   # runCount offset
    lea     rdi, [rsp + CIO_BUF]
    xor     esi, esi
    call    cio_w_u16
    test    eax, eax
    jz      .Lcsnap_fail
    xor     ebx, ebx                # run count
    mov     dword ptr [rsp + 64], -1 # cur state sentinel
    mov     dword ptr [rsp + 68], 0  # run len
    xor     r15d, r15d              # idx
.Lcsnap_cell:
    cmp     r15d, 4096
    jae     .Lcsnap_cell_end
    mov     eax, r15d
    and     eax, 15                 # x
    mov     edx, r15d
    shr     edx, 4
    and     edx, 15                 # z
    mov     ecx, r15d
    shr     ecx, 8                  # localY
    mov     r8d, r14d
    shl     r8d, 4
    sub     r8d, 64
    add     r8d, ecx                # y
    mov     rdi, qword ptr [rsp + 40]
    mov     esi, eax
    mov     edx, edx
    mov     ecx, r8d
    # need x in esi, y in edx, z in ecx -- recompute cleanly
    mov     eax, r15d
    and     eax, 15
    mov     ecx, r15d
    shr     ecx, 4
    and     ecx, 15
    mov     edi, r15d
    shr     edi, 8
    mov     edx, r14d
    shl     edx, 4
    sub     edx, 64
    add     edx, edi
    mov     esi, eax
    mov     rdi, qword ptr [rsp + 40]
    call    chunk_grid_get_block
    test    eax, eax
    js      .Lcsnap_fail
    cmp     dword ptr [rsp + 68], 0
    jne     .Lcsnap_have_run
    mov     dword ptr [rsp + 64], eax
    mov     dword ptr [rsp + 68], 1
    jmp     .Lcsnap_cell_next
.Lcsnap_have_run:
    cmp     eax, dword ptr [rsp + 64]
    je      .Lcsnap_extend
    # flush current
    lea     rdi, [rsp + CIO_BUF]
    mov     esi, dword ptr [rsp + 64]
    call    cio_w_u32
    test    eax, eax
    jz      .Lcsnap_fail
    lea     rdi, [rsp + CIO_BUF]
    mov     esi, dword ptr [rsp + 68]
    call    cio_w_u16
    test    eax, eax
    jz      .Lcsnap_fail
    inc     ebx
    mov     dword ptr [rsp + 64], eax # wrong? eax is 1 from cio_w_u16, fix below
    jmp     .Lcsnap_reload_state
.Lcsnap_extend:
    inc     dword ptr [rsp + 68]
    jmp     .Lcsnap_cell_next
.Lcsnap_reload_state:
    # state was clobbered by write helpers; recompute current cell state
    mov     eax, r15d
    and     eax, 15
    mov     ecx, r15d
    shr     ecx, 4
    and     ecx, 15
    mov     edi, r15d
    shr     edi, 8
    mov     edx, r14d
    shl     edx, 4
    sub     edx, 64
    add     edx, edi
    mov     esi, eax
    mov     rdi, qword ptr [rsp + 40]
    call    chunk_grid_get_block
    mov     dword ptr [rsp + 64], eax
    mov     dword ptr [rsp + 68], 1
.Lcsnap_cell_next:
    inc     r15d
    jmp     .Lcsnap_cell
.Lcsnap_cell_end:
    cmp     dword ptr [rsp + 68], 0
    je      .Lcsnap_patch
    lea     rdi, [rsp + CIO_BUF]
    mov     esi, dword ptr [rsp + 64]
    call    cio_w_u32
    test    eax, eax
    jz      .Lcsnap_fail
    lea     rdi, [rsp + CIO_BUF]
    mov     esi, dword ptr [rsp + 68]
    call    cio_w_u16
    test    eax, eax
    jz      .Lcsnap_fail
    inc     ebx
.Lcsnap_patch:
    mov     rax, qword ptr [rsp + 56]
    add     rax, r13
    mov     word ptr [rax], bx
    jmp     .Lcsnap_sec_next
.Lcsnap_sec_absent:
    lea     rdi, [rsp + CIO_BUF]
    xor     esi, esi
    call    cio_w_u16
    test    eax, eax
    jz      .Lcsnap_fail
.Lcsnap_sec_next:
    inc     r14d
    jmp     .Lcsnap_sec

    # ---- light payload ----
.Lcsnap_light:
    xor     ebp, ebp                # kind: 0 block, 1 sky
.Lcsnap_lkind:
    cmp     ebp, 2
    jae     .Lcsnap_heights
    xor     r14d, r14d
.Lcsnap_lsec:
    cmp     r14d, 24
    jae     .Lcsnap_lkind_next
    mov     rdi, qword ptr [rsp + 48]
    mov     esi, r14d
    test    ebp, ebp
    jnz     .Lcsnap_lsky_layer
    call    chunk_light_block_layer
    jmp     .Lcsnap_lgot_layer
.Lcsnap_lsky_layer:
    call    chunk_light_sky_layer
.Lcsnap_lgot_layer:
    test    rax, rax
    jnz     .Lcsnap_lpresent
    lea     rdi, [rsp + CIO_BUF]
    xor     esi, esi
    call    cio_w_u8
    test    eax, eax
    jz      .Lcsnap_fail
    jmp     .Lcsnap_lsec_next
.Lcsnap_lpresent:
    lea     rdi, [rsp + CIO_BUF]
    mov     esi, 1
    call    cio_w_u8
    test    eax, eax
    jz      .Lcsnap_fail
    xor     r15d, r15d
.Lcsnap_lcell:
    cmp     r15d, 4096
    jae     .Lcsnap_lsec_next
    mov     rdi, qword ptr [rsp + 48]
    mov     esi, r14d
    mov     edx, r15d
    test    ebp, ebp
    jnz     .Lcsnap_lcell_sky
    call    chunk_light_get_block
    jmp     .Lcsnap_lcell_val
.Lcsnap_lcell_sky:
    call    chunk_light_get_sky
.Lcsnap_lcell_val:
    test    eax, eax
    js      .Lcsnap_fail
    lea     rdi, [rsp + CIO_BUF]
    mov     esi, eax
    call    cio_w_u8
    test    eax, eax
    jz      .Lcsnap_fail
    inc     r15d
    jmp     .Lcsnap_lcell
.Lcsnap_lsec_next:
    inc     r14d
    jmp     .Lcsnap_lsec
.Lcsnap_lkind_next:
    inc     ebp
    jmp     .Lcsnap_lkind

    # ---- heightmaps ----
.Lcsnap_heights:
    xor     ebx, ebx                # mask
    xor     r14d, r14d
.Lcsnap_hm_mask:
    cmp     r14d, 6
    jae     .Lcsnap_hm_write_mask
    mov     rdi, r12
    mov     esi, r14d
    call    level_chunk_heightmap_ready
    test    eax, eax
    jz      .Lcsnap_hm_mask_next
    mov     eax, 1
    mov     ecx, r14d
    shl     eax, cl
    or      ebx, eax
.Lcsnap_hm_mask_next:
    inc     r14d
    jmp     .Lcsnap_hm_mask
.Lcsnap_hm_write_mask:
    lea     rdi, [rsp + CIO_BUF]
    mov     esi, ebx
    call    cio_w_u32
    test    eax, eax
    jz      .Lcsnap_fail
    xor     r14d, r14d
.Lcsnap_hm_type:
    cmp     r14d, 6
    jae     .Lcsnap_checksum
    mov     eax, 1
    mov     ecx, r14d
    shl     eax, cl
    test    ebx, eax
    jz      .Lcsnap_hm_type_next
    mov     rdi, r12
    mov     esi, r14d
    call    level_chunk_heightmap
    mov     qword ptr [rsp + 56], rax   # hm
    xor     r15d, r15d
.Lcsnap_hm_col:
    cmp     r15d, 256
    jae     .Lcsnap_hm_type_next
    mov     rdi, qword ptr [rsp + 56]
    mov     esi, r15d
    and     esi, 15
    mov     edx, r15d
    shr     edx, 4
    call    heightmap_get_first_available
    mov     esi, eax
    lea     rdi, [rsp + CIO_BUF]
    call    cio_w_u32
    test    eax, eax
    jz      .Lcsnap_fail
    inc     r15d
    jmp     .Lcsnap_hm_col
.Lcsnap_hm_type_next:
    inc     r14d
    jmp     .Lcsnap_hm_type

.Lcsnap_checksum:
    mov     rsi, qword ptr [rsp + CIO_POS]
    mov     rdi, r13
    call    cio_fnv32
    mov     dword ptr [r13 + 28], eax
    mov     rax, qword ptr [rsp + CIO_POS]
    mov     edx, 1
    jmp     .Lcsnap_ret
.Lcsnap_fail:
    xor     eax, eax
    xor     edx, edx
.Lcsnap_ret:
    add     rsp, 96
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------- chunk_deserialize ----------
.global chunk_deserialize
.type chunk_deserialize, @function
chunk_deserialize:
    # rdi=buf, rsi=len -> rax=LevelChunk* or 0
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 96
    test    rdi, rdi
    jz      .Lcdes_fail
    cmp     rsi, CIO_HDR_SIZE
    ja      .Lcdes_hdr_ok
    jmp     .Lcdes_fail
.Lcdes_hdr_ok:
    mov     r13, rdi                # buf
    mov     r14, rsi                # len
    cmp     dword ptr [r13], CIO_MAGIC
    jne     .Lcdes_fail
    cmp     dword ptr [r13 + 4], CIO_VERSION
    jne     .Lcdes_fail
    mov     rdi, r13
    mov     rsi, r14
    call    cio_fnv32
    cmp     eax, dword ptr [r13 + 28]
    jne     .Lcdes_fail
    mov     eax, dword ptr [r13 + 16]
    cmp     eax, 11
    ja      .Lcdes_fail
    mov     rdi, r13
    call    chunk_deserialize_magic_check
    # create chunk
    mov     edi, dword ptr [r13 + 8]
    mov     esi, dword ptr [r13 + 12]
    call    level_chunk_create
    test    rax, rax
    jz      .Lcdes_fail
    mov     r12, rax                # lc
    mov     rdi, r12
    mov     esi, dword ptr [r13 + 16]
    call    level_chunk_set_status
    test    eax, eax
    jz      .Lcdes_fail
    # reader ctx at rsp+0
    mov     qword ptr [rsp + CIO_BUF], r13
    mov     qword ptr [rsp + CIO_CAP], r14
    mov     qword ptr [rsp + CIO_POS], CIO_HDR_SIZE
    mov     rdi, r12
    call    level_chunk_grid
    mov     qword ptr [rsp + 40], rax
    mov     rdi, r12
    call    level_chunk_light
    mov     qword ptr [rsp + 48], rax

    # sections
    xor     r14d, r14d              # sec
.Lcdes_sec:
    cmp     r14d, 24
    jae     .Lcdes_light
    lea     rdi, [rsp + CIO_BUF]
    call    cio_r_u16
    test    edx, edx
    jz      .Lcdes_fail
    mov     ebx, eax                # runCount
    test    ebx, ebx
    jz      .Lcdes_sec_next
    xor     ebp, ebp                # total cells
    xor     r15d, r15d              # run index
.Lcdes_run:
    cmp     r15d, ebx
    jae     .Lcdes_run_end
    lea     rdi, [rsp + CIO_BUF]
    call    cio_r_u32
    test    edx, edx
    jz      .Lcdes_fail
    mov     dword ptr [rsp + 56], eax   # state
    lea     rdi, [rsp + CIO_BUF]
    call    cio_r_u16
    test    edx, edx
    jz      .Lcdes_fail
    test    eax, eax
    jz      .Lcdes_fail
    mov     ecx, ebp
    add     ecx, eax
    cmp     ecx, 4096
    ja      .Lcdes_fail
    mov     dword ptr [rsp + 60], ecx   # new total
    mov     dword ptr [rsp + 64], eax   # run length
.Lcdes_cell:
    cmp     dword ptr [rsp + 64], 0
    je      .Lcdes_run_next
    mov     eax, ebp
    and     eax, 15                 # x
    mov     ecx, ebp
    shr     ecx, 4
    and     ecx, 15                 # z
    mov     edx, ebp
    shr     edx, 8                  # localY
    mov     r8d, r14d
    shl     r8d, 4
    sub     r8d, 64
    add     edx, r8d                # y
    mov     rdi, qword ptr [rsp + 40]
    mov     esi, eax
    mov     r8d, dword ptr [rsp + 56]
    call    chunk_grid_set_block
    test    eax, eax
    jz      .Lcdes_fail
    inc     ebp
    dec     dword ptr [rsp + 64]
    jmp     .Lcdes_cell
.Lcdes_run_next:
    inc     r15d
    jmp     .Lcdes_run
.Lcdes_run_end:
    cmp     ebp, 4096
    jne     .Lcdes_fail
.Lcdes_sec_next:
    inc     r14d
    jmp     .Lcdes_sec

    # light
.Lcdes_light:
    test    dword ptr [r13 + 20], 1
    jz      .Lcdes_heights
    xor     ebp, ebp                # kind
.Lcdes_lkind:
    cmp     ebp, 2
    jae     .Lcdes_heights
    xor     r14d, r14d
.Lcdes_lsec:
    cmp     r14d, 24
    jae     .Lcdes_lkind_next
    lea     rdi, [rsp + CIO_BUF]
    call    cio_r_u8
    test    edx, edx
    jz      .Lcdes_fail
    test    eax, eax
    jz      .Lcdes_lsec_next
    cmp     eax, 1
    jne     .Lcdes_fail
    xor     r15d, r15d
.Lcdes_lcell:
    cmp     r15d, 4096
    jae     .Lcdes_lsec_next
    lea     rdi, [rsp + CIO_BUF]
    call    cio_r_u8
    test    edx, edx
    jz      .Lcdes_fail
    cmp     eax, 15
    ja      .Lcdes_fail
    test    eax, eax
    jz      .Lcdes_lcell_next
    mov     r8d, eax
    mov     rdi, qword ptr [rsp + 48]
    mov     esi, r14d
    mov     edx, r15d
    mov     ecx, r8d
    test    ebp, ebp
    jnz     .Lcdes_lcell_sky
    call    chunk_light_set_block
    jmp     .Lcdes_lcell_check
.Lcdes_lcell_sky:
    call    chunk_light_set_sky
.Lcdes_lcell_check:
    test    eax, eax
    jz      .Lcdes_fail
.Lcdes_lcell_next:
    inc     r15d
    jmp     .Lcdes_lcell
.Lcdes_lsec_next:
    inc     r14d
    jmp     .Lcdes_lsec
.Lcdes_lkind_next:
    inc     ebp
    jmp     .Lcdes_lkind

    # heightmaps
.Lcdes_heights:
    test    dword ptr [r13 + 20], 2
    jz      .Lcdes_done
    lea     rdi, [rsp + CIO_BUF]
    call    cio_r_u32
    test    edx, edx
    jz      .Lcdes_fail
    mov     ebx, eax                # mask
    xor     r14d, r14d
.Lcdes_hm_type:
    cmp     r14d, 6
    jae     .Lcdes_done
    mov     eax, 1
    mov     ecx, r14d
    shl     eax, cl
    test    ebx, eax
    jz      .Lcdes_hm_type_next
    mov     rdi, r12
    mov     esi, r14d
    call    level_chunk_heightmap
    mov     qword ptr [rsp + 56], rax
    xor     r15d, r15d
.Lcdes_hm_col:
    cmp     r15d, 256
    jae     .Lcdes_hm_type_next
    lea     rdi, [rsp + CIO_BUF]
    call    cio_r_u32
    test    edx, edx
    jz      .Lcdes_fail
    mov     ecx, eax
    mov     rdi, qword ptr [rsp + 56]
    mov     esi, r15d
    and     esi, 15
    mov     edx, r15d
    shr     edx, 4
    call    heightmap_set_first_available
    test    eax, eax
    jz      .Lcdes_fail
    inc     r15d
    jmp     .Lcdes_hm_col
.Lcdes_hm_type_next:
    inc     r14d
    jmp     .Lcdes_hm_type

.Lcdes_done:
    mov     rdi, r12
    call    level_chunk_clear_dirty
    mov     rax, r12
    jmp     .Lcdes_ret
.Lcdes_fail:
    xor     eax, eax
.Lcdes_ret:
    add     rsp, 96
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# tiny helper to keep a valid call point after magic/version check
.type chunk_deserialize_magic_check, @function
chunk_deserialize_magic_check:
    ret

.section .note.GNU-stack,"",@progbits
