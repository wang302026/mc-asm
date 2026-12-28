.intel_syntax noprefix

.section .bss
.align 16
t19a_buf:  .skip 256
t19a_rx:   .skip 4
t19a_rz:   .skip 4

.section .rodata
t19a_dir:   .asciz "/tmp/mc-asm-slice19-store"
t19a_empty: .asciz "/tmp/mc-asm-slice19-empty"
t19a_bad:   .asciz "/tmp/mc-asm-slice19-no-such-dir"
t19a_f00:   .asciz "/tmp/mc-asm-slice19-store/r.0.0.mca"
t19a_f10:   .asciz "/tmp/mc-asm-slice19-store/r.1.0.mca"
t19a_fm10:  .asciz "/tmp/mc-asm-slice19-store/r.-1.0.mca"
t19a_fneg:  .asciz "/tmp/mc-asm-slice19-store/r.-3.12.mca"
t19a_n1:    .asciz "r.4.-7.mca"
t19a_n2:    .asciz "r.0.0.mca"
t19a_n3:    .asciz "r.0.mca"
t19a_n4:    .asciz "r..0.mca"
t19a_n5:    .asciz "r.a.0.mca"
t19a_n6:    .asciz "r.0.0.mcaX"
t19a_n7:    .asciz "x.0.0.mca"
t19a_n8:    .asciz "r.0.0.mc"
t19a_short: .asciz "x"
t19a_long:  .fill 241, 1, 0x61
            .byte 0

n19a_rp0:   .asciz "worldstore.region_path.null.out"
n19a_rp1:   .asciz "worldstore.region_path.null.dir"
n19a_rp2:   .asciz "worldstore.region_path.cap.small"
n19a_rp_cap_ret: .asciz "worldstore.region_path.cap.ret"
n19a_rp_cap_rbx: .asciz "worldstore.region_path.cap.rbx"
n19a_rp_cap_r12: .asciz "worldstore.region_path.cap.r12"
n19a_rp_cap_r13: .asciz "worldstore.region_path.cap.r13"
n19a_rp_cap_r14: .asciz "worldstore.region_path.cap.r14"
n19a_rp_cap_r15: .asciz "worldstore.region_path.cap.r15"
n19a_rp_long_ret: .asciz "worldstore.region_path.long.ret"
n19a_rp_long_rbx: .asciz "worldstore.region_path.long.rbx"
n19a_rp_long_r12: .asciz "worldstore.region_path.long.r12"
n19a_rp_long_r13: .asciz "worldstore.region_path.long.r13"
n19a_rp_long_r14: .asciz "worldstore.region_path.long.r14"
n19a_rp_long_r15: .asciz "worldstore.region_path.long.r15"
n19a_rp3:   .asciz "worldstore.region_path.00.len"
n19a_rp4:   .asciz "worldstore.region_path.00.str"
n19a_rp5:   .asciz "worldstore.region_path.neg.len"
n19a_rp6:   .asciz "worldstore.region_path.neg.str"
n19a_pn0:   .asciz "worldstore.parse.valid.positive"
n19a_pn1:   .asciz "worldstore.parse.rx.positive"
n19a_pn2:   .asciz "worldstore.parse.rz.negative"
n19a_pn3:   .asciz "worldstore.parse.valid.zero"
n19a_pn4:   .asciz "worldstore.parse.zero.rx"
n19a_pn5:   .asciz "worldstore.parse.zero.rz"
n19a_pn6:   .asciz "worldstore.parse.invalid.no.rz"
n19a_pn7:   .asciz "worldstore.parse.invalid.empty.rz"
n19a_pn8:   .asciz "worldstore.parse.invalid.alpha"
n19a_pn9:   .asciz "worldstore.parse.invalid.suffix"
n19a_pn10:  .asciz "worldstore.parse.invalid.prefix"
n19a_pn11:  .asciz "worldstore.parse.invalid.ext"
n19a_pn12:  .asciz "worldstore.parse.null"
n19a_sv0:   .asciz "worldstore.save.null.world"
n19a_sv1:   .asciz "worldstore.save.null.dir"
n19a_sv2:   .asciz "worldstore.save.comp.low"
n19a_sv3:   .asciz "worldstore.save.comp.high"
n19a_sv4:   .asciz "worldstore.save.three.regions"
n19a_fr0:   .asciz "worldstore.find.region.00"
n19a_fr1:   .asciz "worldstore.find.region.10"
n19a_fr2:   .asciz "worldstore.find.region.m10"
n19a_fr3:   .asciz "worldstore.find.region.missing"
n19a_fr4:   .asciz "worldstore.find.null"
n19a_w2:    .asciz "worldstore.load.world.create"
n19a_ld:    .asciz "worldstore.load.three.regions"
n19a_w2c:   .asciz "worldstore.load.chunk.count"
n19a_b0:    .asciz "worldstore.load.block.root"
n19a_b1:    .asciz "worldstore.load.block.region1"
n19a_b2:    .asciz "worldstore.load.block.regionm1"
n19a_w2fr:  .asciz "worldstore.load.find.region.10"
n19a_sv5:   .asciz "worldstore.save.overwrite.raw"
n19a_w3c:   .asciz "worldstore.raw.chunk.count"
n19a_b3:    .asciz "worldstore.raw.block.region1"
n19a_w0:    .asciz "worldstore.empty.world.create"
n19a_sv0c:  .asciz "worldstore.empty.save.zero"
n19a_ld0:   .asciz "worldstore.empty.load.zero"
n19a_ldbad: .asciz "worldstore.load.missing.dir"
n19a_ul0:   .asciz "worldstore.unlink.f00"
n19a_ul1:   .asciz "worldstore.unlink.f10"
n19a_ul2:   .asciz "worldstore.unlink.fm10"
n19a_rm0:   .asciz "worldstore.rmdir.store"
n19a_rm1:   .asciz "worldstore.rmdir.empty"

.section .text

.macro C19A reg, val, lbl
    mov     rdi, \reg
    mov     rsi, \val
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.global selftest19a_main
.type selftest19a_main, @function
selftest19a_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 24

    # ---------------- region path builder ----------------
    xor     edi, edi
    mov     esi, 240
    lea     rdx, [rip + t19a_dir]
    xor     ecx, ecx
    xor     r8d, r8d
    call    world_store_region_path
    C19A    rax, -1, n19a_rp0
    lea     rdi, [rip + t19a_buf]
    mov     esi, 240
    xor     edx, edx
    xor     ecx, ecx
    xor     r8d, r8d
    call    world_store_region_path
    C19A    rax, -1, n19a_rp1
    lea     rdi, [rip + t19a_buf]
    mov     esi, 20
    lea     rdx, [rip + t19a_dir]
    xor     ecx, ecx
    xor     r8d, r8d
    call    world_store_region_path
    C19A    rax, -1, n19a_rp2

    # post-prologue failure paths must restore callee-saved registers
    mov     rbx, 1
    mov     r12, 2
    mov     r13, 3
    mov     r14, 4
    mov     r15, 5
    lea     rdi, [rip + t19a_buf]
    mov     esi, 41
    lea     rdx, [rip + t19a_dir]
    xor     ecx, ecx
    xor     r8d, r8d
    call    world_store_region_path
    C19A    rax, -1, n19a_rp_cap_ret
    C19A    rbx, 1, n19a_rp_cap_rbx
    C19A    r12, 2, n19a_rp_cap_r12
    C19A    r13, 3, n19a_rp_cap_r13
    C19A    r14, 4, n19a_rp_cap_r14
    C19A    r15, 5, n19a_rp_cap_r15

    lea     rdi, [rip + t19a_buf]
    mov     esi, 240
    lea     rdx, [rip + t19a_long]
    xor     ecx, ecx
    xor     r8d, r8d
    call    world_store_region_path
    C19A    rax, -1, n19a_rp_long_ret
    C19A    rbx, 1, n19a_rp_long_rbx
    C19A    r12, 2, n19a_rp_long_r12
    C19A    r13, 3, n19a_rp_long_r13
    C19A    r14, 4, n19a_rp_long_r14
    C19A    r15, 5, n19a_rp_long_r15

    lea     rdi, [rip + t19a_buf]
    mov     esi, 240
    lea     rdx, [rip + t19a_dir]
    xor     ecx, ecx
    xor     r8d, r8d
    call    world_store_region_path
    mov     r12, rax
    lea     rdi, [rip + t19a_f00]
    call    rt_strlen
    mov     rdi, r12
    mov     rsi, rax
    lea     rdx, [rip + n19a_rp3]
    call    rt_check_eq
    lea     rdi, [rip + t19a_buf]
    lea     rsi, [rip + t19a_f00]
    call    rt_strcmp
    C19A    rax, 0, n19a_rp4

    lea     rdi, [rip + t19a_buf]
    mov     esi, 240
    lea     rdx, [rip + t19a_dir]
    mov     ecx, -3
    mov     r8d, 12
    call    world_store_region_path
    mov     r12, rax
    lea     rdi, [rip + t19a_fneg]
    call    rt_strlen
    mov     rdi, r12
    mov     rsi, rax
    lea     rdx, [rip + n19a_rp5]
    call    rt_check_eq
    lea     rdi, [rip + t19a_buf]
    lea     rsi, [rip + t19a_fneg]
    call    rt_strcmp
    C19A    rax, 0, n19a_rp6

    # ---------------- region name parser ----------------
    lea     rdi, [rip + t19a_n1]
    lea     rsi, [rip + t19a_rx]
    lea     rdx, [rip + t19a_rz]
    call    world_store_parse_region_name
    C19A    rax, 1, n19a_pn0
    mov     eax, dword ptr [rip + t19a_rx]
    C19A    rax, 4, n19a_pn1
    movsxd  rax, dword ptr [rip + t19a_rz]
    C19A    rax, -7, n19a_pn2
    lea     rdi, [rip + t19a_n2]
    lea     rsi, [rip + t19a_rx]
    lea     rdx, [rip + t19a_rz]
    call    world_store_parse_region_name
    C19A    rax, 1, n19a_pn3
    mov     eax, dword ptr [rip + t19a_rx]
    C19A    rax, 0, n19a_pn4
    mov     eax, dword ptr [rip + t19a_rz]
    C19A    rax, 0, n19a_pn5
    lea     rdi, [rip + t19a_n3]
    lea     rsi, [rip + t19a_rx]
    lea     rdx, [rip + t19a_rz]
    call    world_store_parse_region_name
    C19A    rax, 0, n19a_pn6
    lea     rdi, [rip + t19a_n4]
    lea     rsi, [rip + t19a_rx]
    lea     rdx, [rip + t19a_rz]
    call    world_store_parse_region_name
    C19A    rax, 0, n19a_pn7
    lea     rdi, [rip + t19a_n5]
    lea     rsi, [rip + t19a_rx]
    lea     rdx, [rip + t19a_rz]
    call    world_store_parse_region_name
    C19A    rax, 0, n19a_pn8
    lea     rdi, [rip + t19a_n6]
    lea     rsi, [rip + t19a_rx]
    lea     rdx, [rip + t19a_rz]
    call    world_store_parse_region_name
    C19A    rax, 0, n19a_pn9
    lea     rdi, [rip + t19a_n7]
    lea     rsi, [rip + t19a_rx]
    lea     rdx, [rip + t19a_rz]
    call    world_store_parse_region_name
    C19A    rax, 0, n19a_pn10
    lea     rdi, [rip + t19a_n8]
    lea     rsi, [rip + t19a_rx]
    lea     rdx, [rip + t19a_rz]
    call    world_store_parse_region_name
    C19A    rax, 0, n19a_pn11
    lea     rdi, [rip + t19a_n2]
    lea     rsi, [rip + t19a_rx]
    xor     edx, edx
    call    world_store_parse_region_name
    C19A    rax, 0, n19a_pn12

    # ---------------- save bad args ----------------
    xor     edi, edi
    lea     rsi, [rip + t19a_dir]
    mov     edx, 2
    call    world_store_save
    C19A    rax, -1, n19a_sv0
    mov     edi, 1
    xor     esi, esi
    mov     edx, 2
    call    world_store_save
    C19A    rax, -1, n19a_sv1
    mov     edi, 1
    lea     rsi, [rip + t19a_dir]
    xor     edx, edx
    call    world_store_save
    C19A    rax, -1, n19a_sv2
    mov     edi, 1
    lea     rsi, [rip + t19a_dir]
    mov     edx, 4
    call    world_store_save
    C19A    rax, -1, n19a_sv3

    # ---------------- build world with 3 regions ----------------
    mov     edi, 1901
    call    world_create
    mov     rbx, rax
    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    call    world_get_or_create_chunk
    mov     rdi, rbx
    mov     esi, 32
    xor     edx, edx
    call    world_get_or_create_chunk
    mov     rdi, rbx
    mov     esi, -1
    xor     edx, edx
    call    world_get_or_create_chunk
    mov     rdi, rbx
    mov     esi, 3
    mov     edx, 64
    mov     ecx, 4
    mov     r8d, 111
    call    world_set_block
    mov     rdi, rbx
    mov     esi, 514
    mov     edx, 65
    mov     ecx, 3
    mov     r8d, 222
    call    world_set_block
    mov     rdi, rbx
    mov     esi, -5
    mov     edx, 66
    mov     ecx, 6
    mov     r8d, 333
    call    world_set_block

    mov     rdi, rbx
    lea     rsi, [rip + t19a_dir]
    mov     edx, 2
    call    world_store_save
    C19A    rax, 3, n19a_sv4

    mov     rdi, rbx
    xor     esi, esi
    xor     edx, edx
    call    world_store_find_region
    C19A    rax, 1, n19a_fr0
    mov     rdi, rbx
    mov     esi, 1
    xor     edx, edx
    call    world_store_find_region
    C19A    rax, 1, n19a_fr1
    mov     rdi, rbx
    mov     esi, -1
    xor     edx, edx
    call    world_store_find_region
    C19A    rax, 1, n19a_fr2
    mov     rdi, rbx
    mov     esi, 2
    xor     edx, edx
    call    world_store_find_region
    C19A    rax, 0, n19a_fr3
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    call    world_store_find_region
    C19A    rax, -1, n19a_fr4

    # ---------------- load into fresh world ----------------
    mov     edi, 1902
    call    world_create
    mov     r12, rax
    test    r12, r12
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n19a_w2]
    call    rt_check_eq
    mov     rdi, r12
    lea     rsi, [rip + t19a_dir]
    call    world_store_load
    C19A    rax, 3, n19a_ld
    mov     rdi, r12
    call    world_chunk_count
    C19A    rax, 3, n19a_w2c
    mov     rdi, r12
    mov     esi, 3
    mov     edx, 64
    mov     ecx, 4
    call    world_get_block
    C19A    rax, 111, n19a_b0
    mov     rdi, r12
    mov     esi, 514
    mov     edx, 65
    mov     ecx, 3
    call    world_get_block
    C19A    rax, 222, n19a_b1
    mov     rdi, r12
    mov     esi, -5
    mov     edx, 66
    mov     ecx, 6
    call    world_get_block
    C19A    rax, 333, n19a_b2
    mov     rdi, r12
    mov     esi, 1
    xor     edx, edx
    call    world_store_find_region
    C19A    rax, 1, n19a_w2fr

    # ---------------- overwrite with raw compression and reload ----------------
    mov     rdi, r12
    lea     rsi, [rip + t19a_dir]
    mov     edx, 3
    call    world_store_save
    C19A    rax, 3, n19a_sv5
    mov     edi, 1903
    call    world_create
    mov     r13, rax
    mov     rdi, r13
    lea     rsi, [rip + t19a_dir]
    call    world_store_load
    mov     r14, rax
    C19A    r14, 3, n19a_ld
    mov     rdi, r13
    call    world_chunk_count
    C19A    rax, 3, n19a_w3c
    mov     rdi, r13
    mov     esi, 514
    mov     edx, 65
    mov     ecx, 3
    call    world_get_block
    C19A    rax, 222, n19a_b3

    # ---------------- empty world / empty dir ----------------
    mov     edi, 1904
    call    world_create
    mov     r15, rax
    test    r15, r15
    setne   dil
    movzx   edi, dil
    mov     esi, 1
    lea     rdx, [rip + n19a_w0]
    call    rt_check_eq
    mov     rdi, r15
    lea     rsi, [rip + t19a_empty]
    mov     edx, 2
    call    world_store_save
    C19A    rax, 0, n19a_sv0c
    mov     rdi, r15
    lea     rsi, [rip + t19a_empty]
    call    world_store_load
    C19A    rax, 0, n19a_ld0
    mov     rdi, r15
    lea     rsi, [rip + t19a_bad]
    call    world_store_load
    C19A    rax, -1, n19a_ldbad

    # ---------------- cleanup ----------------
    mov     eax, 87
    lea     rdi, [rip + t19a_f00]
    syscall
    C19A    rax, 0, n19a_ul0
    mov     eax, 87
    lea     rdi, [rip + t19a_f10]
    syscall
    C19A    rax, 0, n19a_ul1
    mov     eax, 87
    lea     rdi, [rip + t19a_fm10]
    syscall
    C19A    rax, 0, n19a_ul2
    mov     eax, 84
    lea     rdi, [rip + t19a_dir]
    syscall
    C19A    rax, 0, n19a_rm0
    mov     eax, 84
    lea     rdi, [rip + t19a_empty]
    syscall
    C19A    rax, 0, n19a_rm1

    add     rsp, 24
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
