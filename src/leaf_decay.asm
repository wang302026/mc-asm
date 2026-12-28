.intel_syntax noprefix

# leaf_decay — 树叶腐烂 distance 0..7 / decaying 0/1
# 内存 16B: +0 distance 0..7; +4 decaying 0..1; rest reserved
# wire 24B: magic 0x3144464c, +4.. fields; rest 0
.set LFD_SIZE, 16
.set LFD_WIRE, 24
.set LFD_MAGIC, 0x3144464c
.set LFD_DISTANCE, 0
.set LFD_DISTANCE_MAX, 7
.set LFD_DECAYING, 4
.set LFD_DECAYING_MAX, 1

.section .text

.global leaf_decay_create
.type leaf_decay_create, @function
leaf_decay_create:
    sub     rsp, 8
    mov     edi, LFD_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LLFD_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
    mov     dword ptr [rax + 0], 7
.LLFD_cr_ret:
    add     rsp, 8
    ret

.global leaf_decay_get_distance
.type leaf_decay_get_distance, @function
leaf_decay_get_distance:
    test    rdi, rdi
    jz      .LLFD_g_distance_bad
    mov     eax, dword ptr [rdi + LFD_DISTANCE]
    ret
.LLFD_g_distance_bad:
    mov     eax, -1
    ret

.global leaf_decay_get_decaying
.type leaf_decay_get_decaying, @function
leaf_decay_get_decaying:
    test    rdi, rdi
    jz      .LLFD_g_decaying_bad
    mov     eax, dword ptr [rdi + LFD_DECAYING]
    ret
.LLFD_g_decaying_bad:
    mov     eax, -1
    ret


.global leaf_decay_is_decaying
.type leaf_decay_is_decaying, @function
leaf_decay_is_decaying:
    xor     eax, eax
    test    rdi, rdi
    jz      .LLFD_id_ret
    cmp     dword ptr [rdi + LFD_DECAYING], 0
    je      .LLFD_id_ret
    mov     eax, 1
.LLFD_id_ret:
    ret

.global leaf_decay_start
.type leaf_decay_start, @function
leaf_decay_start:
    xor     eax, eax
    test    rdi, rdi
    jz      .LLFD_st_ret
    cmp     dword ptr [rdi + LFD_DECAYING], 0
    jne     .LLFD_st_ret
    cmp     dword ptr [rdi + LFD_DISTANCE], 0
    je      .LLFD_st_ret
    mov     dword ptr [rdi + LFD_DECAYING], 1
    mov     eax, 1
.LLFD_st_ret:
    ret

.global leaf_decay_tick
.type leaf_decay_tick, @function
leaf_decay_tick:
    test    rdi, rdi
    jz      .LLFD_tk_null
    cmp     dword ptr [rdi + LFD_DECAYING], 0
    je      .LLFD_tk_zero
    cmp     dword ptr [rdi + LFD_DISTANCE], 0
    je      .LLFD_tk_zero
    dec     dword ptr [rdi + LFD_DISTANCE]
    cmp     dword ptr [rdi + LFD_DISTANCE], 0
    jne     .LLFD_tk_zero
    mov     dword ptr [rdi + LFD_DECAYING], 0
    mov     eax, 1
    ret
.LLFD_tk_zero:
    xor     eax, eax
    ret
.LLFD_tk_null:
    mov     eax, -1
    ret

.global leaf_decay_reset
.type leaf_decay_reset, @function
leaf_decay_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LLFD_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     dword ptr [rdi + 0], 7
    mov     eax, 1
.LLFD_rs_ret:
    ret

.global leaf_decay_copy
.type leaf_decay_copy, @function
leaf_decay_copy:
    test    rdi, rdi
    jz      .LLFD_cp_bad
    test    rsi, rsi
    jz      .LLFD_cp_bad
    mov     edx, LFD_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LLFD_cp_bad:
    xor     eax, eax
    ret

.global leaf_decay_equals
.type leaf_decay_equals, @function
leaf_decay_equals:
    cmp     rdi, rsi
    je      .LLFD_eq_yes
    test    rdi, rdi
    jz      .LLFD_eq_no
    test    rsi, rsi
    jz      .LLFD_eq_no
    mov     eax, dword ptr [rdi + LFD_DISTANCE]
    cmp     eax, dword ptr [rsi + LFD_DISTANCE]
    jne     .LLFD_eq_no
    mov     eax, dword ptr [rdi + LFD_DECAYING]
    cmp     eax, dword ptr [rsi + LFD_DECAYING]
    jne     .LLFD_eq_no
.LLFD_eq_yes:
    mov     eax, 1
    ret
.LLFD_eq_no:
    xor     eax, eax
    ret

.global leaf_decay_clear
.type leaf_decay_clear, @function
leaf_decay_clear:
    test    rdi, rdi
    jz      .LLFD_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LLFD_cc_ret:
    ret

.global leaf_decay_serialize
.type leaf_decay_serialize, @function
leaf_decay_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LLFD_ser_ret
    test    rsi, rsi
    jz      .LLFD_ser_ret
    cmp     edx, LFD_WIRE
    jl      .LLFD_ser_ret
    mov     ecx, dword ptr [rdi + LFD_DISTANCE]
    cmp     ecx, LFD_DISTANCE_MAX
    ja      .LLFD_ser_ret
    mov     ecx, dword ptr [rdi + LFD_DECAYING]
    cmp     ecx, LFD_DECAYING_MAX
    ja      .LLFD_ser_ret
    cmp     dword ptr [rdi + LFD_DECAYING], 0
    je      .LLFD_ser_done
    cmp     dword ptr [rdi + LFD_DISTANCE], 1
    jb      .LLFD_ser_ret
.LLFD_ser_done:
    mov     dword ptr [rsi + 0], LFD_MAGIC
    mov     ecx, dword ptr [rdi + LFD_DISTANCE]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + LFD_DECAYING]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, LFD_WIRE
.LLFD_ser_ret:
    ret

.global leaf_decay_deserialize
.type leaf_decay_deserialize, @function
leaf_decay_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LLFD_de_ret
    cmp     esi, LFD_WIRE
    jl      .LLFD_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], LFD_MAGIC
    jne     .LLFD_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, LFD_DISTANCE_MAX
    ja      .LLFD_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, LFD_DECAYING_MAX
    ja      .LLFD_de_no
    mov     r13, rcx
    test    r13, r13
    jz      .LLFD_de_val_ok
    test    r12, r12
    jz      .LLFD_de_no
.LLFD_de_val_ok:
    call    leaf_decay_create
    test    rax, rax
    jz      .LLFD_de_ret
    mov     dword ptr [rax + LFD_DISTANCE], r12d
    mov     dword ptr [rax + LFD_DECAYING], r13d
    jmp     .LLFD_de_ret
.LLFD_de_no:
    xor     eax, eax
.LLFD_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
