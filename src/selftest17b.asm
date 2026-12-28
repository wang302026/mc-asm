.intel_syntax noprefix

.section .rodata
t17b_path:    .asciz "/tmp/mc-asm-slice17-world.mca"
t17b_missing: .asciz "/tmp/mc-asm-slice17-missing.mca"

n17b_sv0:      .asciz "worldfile.bad.save.world"
n17b_sv1:      .asciz "worldfile.bad.save.path"
n17b_sv2:      .asciz "worldfile.bad.save.comp"
n17b_ld0:      .asciz "worldfile.bad.load.world"
n17b_ld1:      .asciz "worldfile.bad.load.path"
n17b_w1:       .asciz "worldfile.world.create"
n17b_chunk1:   .asciz "worldfile.chunk00.create"
n17b_chunk2:   .asciz "worldfile.chunk10.create"
n17b_set1:     .asciz "worldfile.set.block1"
n17b_set2:     .asciz "worldfile.set.block2"
n17b_count1:   .asciz "worldfile.world.chunk.count"
n17b_savez:    .asciz "worldfile.save.zlib.bytes"
n17b_savealign:.asciz "worldfile.save.aligned"
n17b_loadz:    .asciz "worldfile.load.zlib.chunks"
n17b_loadcnt:  .asciz "worldfile.load.chunk.count"
n17b_blk1:     .asciz "worldfile.load.block1"
n17b_blk2:     .asciz "worldfile.load.block2"
n17b_air:      .asciz "worldfile.load.air"
n17b_saver:    .asciz "worldfile.save.raw.bytes"
n17b_loadr:    .asciz "worldfile.load.raw.chunks"
n17b_rawblk:   .asciz "worldfile.raw.block"
n17b_saveg:    .asciz "worldfile.save.gzip.bytes"
n17b_loadg:    .asciz "worldfile.load.gzip.chunks"
n17b_gzipblk:  .asciz "worldfile.gzip.block"
n17b_missingf: .asciz "worldfile.load.missing"
n17b_cleanup:  .asciz "worldfile.unlink"

.section .text

.macro T17BC reg, val, lbl
    mov     rdi, \reg
    mov     rsi, \val
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.macro T17BPOS reg, lbl
    test    \reg, \reg
    setg    dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.global selftest17b_main
.type selftest17b_main, @function
selftest17b_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24

    # ---------------- invalid arguments ----------------
    xor     edi, edi
    lea     rsi, [rip + t17b_path]
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 2
    call    world_file_save
    T17BC   rax, -1, n17b_sv0
    mov     edi, 1
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 2
    call    world_file_save
    T17BC   rax, -1, n17b_sv1
    mov     edi, 1
    lea     rsi, [rip + t17b_path]
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 9
    call    world_file_save
    T17BC   rax, -1, n17b_sv2
    xor     edi, edi
    lea     rsi, [rip + t17b_path]
    xor     edx, edx
    xor     ecx, ecx
    call    world_file_load
    T17BC   rax, -1, n17b_ld0
    mov     edi, 1
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    call    world_file_load
    T17BC   rax, -1, n17b_ld1

    # ---------------- build world1 with two chunks ----------------
    mov     edi, 4242
    call    world_create
    mov     rbx, rax
    test    rbx, rbx
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n17b_w1]
    call    rt_check_eq
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    call    world_get_or_create_chunk
    test    rax, rax
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n17b_chunk1]
    call    rt_check_eq
    mov     rdi, rbx
    mov     esi, 1
    xor     edx, edx
    call    world_get_or_create_chunk
    test    rax, rax
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n17b_chunk2]
    call    rt_check_eq

    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 64
    mov     ecx, 5
    mov     r8d, 123
    call    world_set_block
    T17BC   rax, 1, n17b_set1
    mov     rdi, rbx
    mov     esi, 20
    mov     edx, 70
    mov     ecx, 7
    mov     r8d, 789
    call    world_set_block
    T17BC   rax, 1, n17b_set2
    mov     rdi, rbx
    call    world_chunk_count
    T17BC   rax, 2, n17b_count1

    # ---------------- save zlib + load into world2 ----------------
    mov     rdi, rbx
    lea     rsi, [rip + t17b_path]
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 2
    call    world_file_save
    mov     r13, rax                # bytes
    T17BPOS r13, n17b_savez
    mov     rax, r13
    and     eax, 4095
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n17b_savealign]
    call    rt_check_eq

    mov     edi, 999
    call    world_create
    mov     r12, rax                # world2
    mov     rdi, r12
    lea     rsi, [rip + t17b_path]
    xor     edx, edx
    xor     ecx, ecx
    call    world_file_load
    T17BC   rax, 2, n17b_loadz
    mov     rdi, r12
    call    world_chunk_count
    T17BC   rax, 2, n17b_loadcnt
    mov     rdi, r12
    mov     esi, 3
    mov     edx, 64
    mov     ecx, 5
    call    world_get_block
    T17BC   rax, 123, n17b_blk1
    mov     rdi, r12
    mov     esi, 20
    mov     edx, 70
    mov     ecx, 7
    call    world_get_block
    T17BC   rax, 789, n17b_blk2
    mov     rdi, r12
    mov     esi, 3
    mov     edx, 65
    mov     ecx, 5
    call    world_get_block
    T17BC   rax, 0, n17b_air

    # ---------------- overwrite with raw (compression 3) ----------------
    mov     rdi, rbx
    lea     rsi, [rip + t17b_path]
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 3
    call    world_file_save
    mov     r13, rax
    T17BPOS r13, n17b_saver
    mov     edi, 777
    call    world_create
    mov     r14, rax                # world3
    mov     rdi, r14
    lea     rsi, [rip + t17b_path]
    xor     edx, edx
    xor     ecx, ecx
    call    world_file_load
    T17BC   rax, 2, n17b_loadr
    mov     rdi, r14
    mov     esi, 20
    mov     edx, 70
    mov     ecx, 7
    call    world_get_block
    T17BC   rax, 789, n17b_rawblk

    # ---------------- gzip (compression 1) ----------------
    mov     rdi, rbx
    lea     rsi, [rip + t17b_path]
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 1
    call    world_file_save
    mov     r13, rax
    T17BPOS r13, n17b_saveg
    mov     edi, 555
    call    world_create
    mov     r15, rax                # world4
    mov     rdi, r15
    lea     rsi, [rip + t17b_path]
    xor     edx, edx
    xor     ecx, ecx
    call    world_file_load
    T17BC   rax, 2, n17b_loadg
    mov     rdi, r15
    mov     esi, 3
    mov     edx, 64
    mov     ecx, 5
    call    world_get_block
    T17BC   rax, 123, n17b_gzipblk

    # ---------------- missing file + cleanup ----------------
    mov     rdi, r12
    lea     rsi, [rip + t17b_missing]
    xor     edx, edx
    xor     ecx, ecx
    call    world_file_load
    T17BC   rax, -1, n17b_missingf
    mov     eax, 87                 # unlink(path)
    lea     rdi, [rip + t17b_path]
    syscall
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + n17b_cleanup]
    call    rt_check_eq

    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
