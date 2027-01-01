.intel_syntax noprefix

# selftest56.asm - Slice 56: official 26.3 JSON catalog store (domain 22)
# Exact-byte store: path/hash/size lookup + whole-store FNV-1a verification.

.section .rodata
.align 8
s56_path_stone:    .asciz "data/minecraft/recipe/stone.json"
s56_path_block:    .asciz "assets/minecraft/blockstates/stone.json"
s56_path_missing:  .asciz "data/minecraft/recipe/__missing__.json"

s56_count:         .asciz "s56 cat_store_count == 15697"
s56_total:         .asciz "s56 cat_store_total_len == 8874017"
s56_len0_pos:      .asciz "s56 entry0 len > 0"
s56_data0:         .asciz "s56 entry0 data non-null"
s56_path0:         .asciz "s56 entry0 path non-null"
s56_plen0_pos:     .asciz "s56 entry0 path_len > 0"
s56_path0_nul:     .asciz "s56 entry0 path NUL terminated"
s56_data_oob:      .asciz "s56 data(oob) == NULL"
s56_len_oob:       .asciz "s56 len(oob) == 0"
s56_hash_oob:      .asciz "s56 hash(oob) == -1"
s56_path_oob:      .asciz "s56 path(oob) == NULL"
s56_hash_all:      .asciz "s56 cat_store_verify_all == 0 mismatches"
s56_find_stone:    .asciz "s56 find_path recipe/stone == 12792"
s56_stone_len:     .asciz "s56 recipe/stone len == 189"
s56_stone_hash:    .asciz "s56 recipe/stone FNV64 matches manifest"
s56_stone_first:   .asciz "s56 recipe/stone starts with {"
s56_find_block:    .asciz "s56 find_path blockstates/stone == 1067"
s56_block_len:     .asciz "s56 blockstates/stone len == 324"
s56_block_hash:    .asciz "s56 blockstates/stone FNV64 matches manifest"
s56_find_missing:  .asciz "s56 find_path missing == -1"
s56_find_null:     .asciz "s56 find_path NULL == -1"
s56_findhash_ok:   .asciz "s56 find_hash(recipe stone hash) == 12792"
s56_findhash_z:    .asciz "s56 find_hash(0) == -1"
s56_findhash_ff:   .asciz "s56 find_hash(~0) == -1"
s56_fnv_empty:     .asciz "s56 fnv1a(empty) == offset basis"

.text
.macro T56_EQ expect, name
    mov     edi, eax
    mov     esi, \expect
    lea     rdx, [rip + \name]
    call    rt_check_eq
.endm

.global selftest56_main
.type selftest56_main, @function
selftest56_main:
    push    rbx
    push    r12

    call    cat_store_count
    T56_EQ 15697, s56_count
    call    cat_store_total_len
    T56_EQ 8874017, s56_total

    xor     edi, edi
    call    cat_store_len
    test    eax, eax
    setne   al
    movzx   eax, al
    T56_EQ 1, s56_len0_pos
    xor     edi, edi
    call    cat_store_path_len
    test    eax, eax
    setne   al
    movzx   eax, al
    T56_EQ 1, s56_plen0_pos

    xor     edi, edi
    call    cat_store_data
    test    rax, rax
    setne   al
    movzx   eax, al
    T56_EQ 1, s56_data0
    xor     edi, edi
    call    cat_store_path
    mov     r12, rax
    test    rax, rax
    setne   al
    movzx   eax, al
    T56_EQ 1, s56_path0
    xor     edi, edi
    call    cat_store_path_len
    mov     ecx, eax
    xor     eax, eax
    mov     al, byte ptr [r12 + rcx]
    T56_EQ 0, s56_path0_nul

    mov     edi, 15697
    call    cat_store_data
    test    rax, rax
    sete    al
    movzx   eax, al
    T56_EQ 1, s56_data_oob
    mov     edi, 15697
    call    cat_store_len
    T56_EQ 0, s56_len_oob
    mov     edi, 15697
    call    cat_store_hash
    T56_EQ -1, s56_hash_oob
    mov     edi, 15697
    call    cat_store_path
    test    rax, rax
    sete    al
    movzx   eax, al
    T56_EQ 1, s56_path_oob

    call    cat_store_verify_all
    T56_EQ 0, s56_hash_all

    lea     rdi, [rip + s56_path_stone]
    call    cat_store_find_path
    T56_EQ 12792, s56_find_stone
    mov     edi, 12792
    call    cat_store_len
    T56_EQ 189, s56_stone_len
    mov     edi, 12792
    call    cat_store_hash
    mov     rbx, rax
    mov     rax, 0xe2a7af4ef45d15e9
    cmp     rbx, rax
    sete    al
    movzx   eax, al
    T56_EQ 1, s56_stone_hash
    mov     edi, 12792
    call    cat_store_data
    xor     ecx, ecx
    mov     cl, byte ptr [rax]
    mov     eax, ecx
    T56_EQ 0x7b, s56_stone_first

    lea     rdi, [rip + s56_path_block]
    call    cat_store_find_path
    T56_EQ 1067, s56_find_block
    mov     edi, 1067
    call    cat_store_len
    T56_EQ 324, s56_block_len
    mov     edi, 1067
    call    cat_store_hash
    mov     rbx, rax
    mov     rax, 0xbb572ec8eb535b77
    cmp     rbx, rax
    sete    al
    movzx   eax, al
    T56_EQ 1, s56_block_hash

    lea     rdi, [rip + s56_path_missing]
    call    cat_store_find_path
    T56_EQ -1, s56_find_missing
    xor     edi, edi
    call    cat_store_find_path
    T56_EQ -1, s56_find_null

    mov     rax, 0xe2a7af4ef45d15e9
    mov     rdi, rax
    call    cat_store_find_hash
    T56_EQ 12792, s56_findhash_ok
    xor     edi, edi
    call    cat_store_find_hash
    T56_EQ -1, s56_findhash_z
    mov     rdi, -1
    call    cat_store_find_hash
    T56_EQ -1, s56_findhash_ff

    xor     edi, edi
    xor     esi, esi
    call    cat_store_fnv1a
    mov     rbx, rax
    mov     rax, 0xcbf29ce484222325
    cmp     rbx, rax
    sete    al
    movzx   eax, al
    T56_EQ 1, s56_fnv_empty

    pop     r12
    pop     rbx
    ret
.size selftest56_main, . - selftest56_main

.section .note.GNU-stack,"",@progbits
