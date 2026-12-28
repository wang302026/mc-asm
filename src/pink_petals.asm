.intel_syntax noprefix

# pink_petals — 粉红色花瓣 count 1..4 / facing 0..3
# 内存 16B: +0 count 0..4; +4 facing 0..3; rest reserved
# wire 24B: magic 0x31504b50, +4.. fields; rest 0
.set PKP_SIZE, 16
.set PKP_WIRE, 24
.set PKP_MAGIC, 0x31504b50
.set PKP_COUNT, 0
.set PKP_COUNT_MAX, 4
.set PKP_FACING, 4
.set PKP_FACING_MAX, 3

.section .text

.global pink_petals_create
.type pink_petals_create, @function
pink_petals_create:
    sub     rsp, 8
    mov     edi, PKP_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .LPKP_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
    mov     dword ptr [rax + 0], 1
.LPKP_cr_ret:
    add     rsp, 8
    ret

.global pink_petals_get_count
.type pink_petals_get_count, @function
pink_petals_get_count:
    test    rdi, rdi
    jz      .LPKP_g_count_bad
    mov     eax, dword ptr [rdi + PKP_COUNT]
    ret
.LPKP_g_count_bad:
    mov     eax, -1
    ret

.global pink_petals_get_facing
.type pink_petals_get_facing, @function
pink_petals_get_facing:
    test    rdi, rdi
    jz      .LPKP_g_facing_bad
    mov     eax, dword ptr [rdi + PKP_FACING]
    ret
.LPKP_g_facing_bad:
    mov     eax, -1
    ret


.global pink_petals_add
.type pink_petals_add, @function
pink_petals_add:
    xor     eax, eax
    test    rdi, rdi
    jz      .LPKP_ad_ret
    cmp     dword ptr [rdi + PKP_COUNT], 4
    jae     .LPKP_ad_ret
    inc     dword ptr [rdi + PKP_COUNT]
    mov     eax, 1
.LPKP_ad_ret:
    ret

.global pink_petals_rotate
.type pink_petals_rotate, @function
pink_petals_rotate:
    xor     eax, eax
    test    rdi, rdi
    jz      .LPKP_ro_ret
    mov     eax, dword ptr [rdi + PKP_FACING]
    inc     eax
    and     eax, 3
    mov     dword ptr [rdi + PKP_FACING], eax
    mov     eax, 1
.LPKP_ro_ret:
    ret

.global pink_petals_reset
.type pink_petals_reset, @function
pink_petals_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .LPKP_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     dword ptr [rdi + 0], 1
    mov     eax, 1
.LPKP_rs_ret:
    ret

.global pink_petals_copy
.type pink_petals_copy, @function
pink_petals_copy:
    test    rdi, rdi
    jz      .LPKP_cp_bad
    test    rsi, rsi
    jz      .LPKP_cp_bad
    mov     edx, PKP_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.LPKP_cp_bad:
    xor     eax, eax
    ret

.global pink_petals_equals
.type pink_petals_equals, @function
pink_petals_equals:
    cmp     rdi, rsi
    je      .LPKP_eq_yes
    test    rdi, rdi
    jz      .LPKP_eq_no
    test    rsi, rsi
    jz      .LPKP_eq_no
    mov     eax, dword ptr [rdi + PKP_COUNT]
    cmp     eax, dword ptr [rsi + PKP_COUNT]
    jne     .LPKP_eq_no
    mov     eax, dword ptr [rdi + PKP_FACING]
    cmp     eax, dword ptr [rsi + PKP_FACING]
    jne     .LPKP_eq_no
.LPKP_eq_yes:
    mov     eax, 1
    ret
.LPKP_eq_no:
    xor     eax, eax
    ret

.global pink_petals_clear
.type pink_petals_clear, @function
pink_petals_clear:
    test    rdi, rdi
    jz      .LPKP_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.LPKP_cc_ret:
    ret

.global pink_petals_serialize
.type pink_petals_serialize, @function
pink_petals_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .LPKP_ser_ret
    test    rsi, rsi
    jz      .LPKP_ser_ret
    cmp     edx, PKP_WIRE
    jl      .LPKP_ser_ret
    mov     ecx, dword ptr [rdi + PKP_COUNT]
    cmp     ecx, PKP_COUNT_MAX
    ja      .LPKP_ser_ret
    mov     ecx, dword ptr [rdi + PKP_FACING]
    cmp     ecx, PKP_FACING_MAX
    ja      .LPKP_ser_ret
    cmp     dword ptr [rdi + PKP_COUNT], 1
    jb      .LPKP_ser_ret
    cmp     dword ptr [rdi + PKP_COUNT], 4
    ja      .LPKP_ser_ret
    mov     dword ptr [rsi + 0], PKP_MAGIC
    mov     ecx, dword ptr [rdi + PKP_COUNT]
    mov     dword ptr [rsi + 4], ecx
    mov     ecx, dword ptr [rdi + PKP_FACING]
    mov     dword ptr [rsi + 8], ecx
    mov     dword ptr [rsi + 12], 0
    mov     dword ptr [rsi + 16], 0
    mov     dword ptr [rsi + 20], 0
    mov     eax, PKP_WIRE
.LPKP_ser_ret:
    ret

.global pink_petals_deserialize
.type pink_petals_deserialize, @function
pink_petals_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .LPKP_de_ret
    cmp     esi, PKP_WIRE
    jl      .LPKP_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], PKP_MAGIC
    jne     .LPKP_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, PKP_COUNT_MAX
    ja      .LPKP_de_no
    mov     r12, rcx
    mov     ecx, dword ptr [rbx + 8]
    cmp     ecx, PKP_FACING_MAX
    ja      .LPKP_de_no
    mov     r13, rcx
    cmp     r12, 1
    jb      .LPKP_de_no
    cmp     r12, 4
    ja      .LPKP_de_no
    call    pink_petals_create
    test    rax, rax
    jz      .LPKP_de_ret
    mov     dword ptr [rax + PKP_COUNT], r12d
    mov     dword ptr [rax + PKP_FACING], r13d
    jmp     .LPKP_de_ret
.LPKP_de_no:
    xor     eax, eax
.LPKP_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
