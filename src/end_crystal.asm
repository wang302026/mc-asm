.intel_syntax noprefix

# ---------------------------------------------------------------------------
# end_crystal.asm — 末影水晶（整数坐标 + 显示/光束标志）
#
# 内存结构（16 字节）：
#   +0  x     dword（有符号坐标）
#   +4  y     dword
#   +8  z     dword
#   +12 flags dword bit0 show_bottom, bit1 beam（其它位必须 0）
#
# 线格式（24 字节）：
#   +0 magic dword = 'ECR1' = 0x31524345
#   +4 x
#   +8 y
#   +12 z
#   +16 flags
#   +20 reserved dword 0
#
# API：
#   end_crystal_create(x, y, z, flags 0..3) -> ptr / NULL
#   end_crystal_get_x / get_y / get_z / get_flags
#   end_crystal_set_flag(this, bit 0..1, val 0/1) -> 1/0
#   end_crystal_get_flag(this, bit) -> 1/0 / -1
#   end_crystal_show_bottom(this) / end_crystal_has_beam(this) -> 0/1
#   copy/equals/clear/serialize/deserialize
# ---------------------------------------------------------------------------

.set EC_X, 0
.set EC_Y, 4
.set EC_Z, 8
.set EC_FLAGS, 12
.set EC_SIZE, 16
.set EC_WIRE, 24
.set EC_MAGIC, 0x31524345

.section .text

.global end_crystal_create
.type end_crystal_create, @function
end_crystal_create:
    xor     eax, eax
    test    ecx, ~3
    jnz     .Leccr_ret
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    mov     r12d, edi
    mov     r13d, esi
    mov     r14d, edx
    mov     r15d, ecx
    mov     edi, EC_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Leccr_pop
    mov     dword ptr [rax + EC_X], r12d
    mov     dword ptr [rax + EC_Y], r13d
    mov     dword ptr [rax + EC_Z], r14d
    mov     dword ptr [rax + EC_FLAGS], r15d
.Leccr_pop:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
.Leccr_ret:
    ret

.global end_crystal_get_x
.type end_crystal_get_x, @function
end_crystal_get_x:
    test    rdi, rdi
    jz      .Lecgx_bad
    mov     eax, dword ptr [rdi + EC_X]
    ret
.Lecgx_bad:
    mov     eax, -1
    ret

.global end_crystal_get_y
.type end_crystal_get_y, @function
end_crystal_get_y:
    test    rdi, rdi
    jz      .Lecgy_bad
    mov     eax, dword ptr [rdi + EC_Y]
    ret
.Lecgy_bad:
    mov     eax, -1
    ret

.global end_crystal_get_z
.type end_crystal_get_z, @function
end_crystal_get_z:
    test    rdi, rdi
    jz      .Lecgz_bad
    mov     eax, dword ptr [rdi + EC_Z]
    ret
.Lecgz_bad:
    mov     eax, -1
    ret

.global end_crystal_get_flags
.type end_crystal_get_flags, @function
end_crystal_get_flags:
    test    rdi, rdi
    jz      .Lecgf_bad
    mov     eax, dword ptr [rdi + EC_FLAGS]
    ret
.Lecgf_bad:
    mov     eax, -1
    ret

.global end_crystal_set_flag
.type end_crystal_set_flag, @function
end_crystal_set_flag:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lecsf_ret
    cmp     esi, 1
    ja      .Lecsf_ret
    cmp     edx, 1
    ja      .Lecsf_ret
    mov     r8d, 1
    mov     ecx, esi
    shl     r8d, cl
    mov     eax, dword ptr [rdi + EC_FLAGS]
    mov     r9d, r8d
    not     r9d
    and     eax, r9d
    test    edx, edx
    jz      .Lecsf_store
    or      eax, r8d
.Lecsf_store:
    mov     dword ptr [rdi + EC_FLAGS], eax
    mov     eax, 1
.Lecsf_ret:
    ret

.global end_crystal_get_flag
.type end_crystal_get_flag, @function
end_crystal_get_flag:
    test    rdi, rdi
    jz      .Lecgf2_bad
    cmp     esi, 1
    ja      .Lecgf2_bad
    mov     eax, dword ptr [rdi + EC_FLAGS]
    mov     ecx, esi
    shr     eax, cl
    and     eax, 1
    ret
.Lecgf2_bad:
    mov     eax, -1
    ret

.global end_crystal_show_bottom
.type end_crystal_show_bottom, @function
end_crystal_show_bottom:
    xor     esi, esi
    jmp     end_crystal_get_flag

.global end_crystal_has_beam
.type end_crystal_has_beam, @function
end_crystal_has_beam:
    mov     esi, 1
    jmp     end_crystal_get_flag

.global end_crystal_copy
.type end_crystal_copy, @function
end_crystal_copy:
    test    rdi, rdi
    jz      .Leccp_bad
    test    rsi, rsi
    jz      .Leccp_bad
    mov     edx, EC_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Leccp_bad:
    xor     eax, eax
    ret

.global end_crystal_equals
.type end_crystal_equals, @function
end_crystal_equals:
    cmp     rdi, rsi
    je      .Leceq_yes
    test    rdi, rdi
    jz      .Leceq_no
    test    rsi, rsi
    jz      .Leceq_no
    mov     eax, dword ptr [rdi + EC_X]
    cmp     eax, dword ptr [rsi + EC_X]
    jne     .Leceq_no
    mov     eax, dword ptr [rdi + EC_Y]
    cmp     eax, dword ptr [rsi + EC_Y]
    jne     .Leceq_no
    mov     eax, dword ptr [rdi + EC_Z]
    cmp     eax, dword ptr [rsi + EC_Z]
    jne     .Leceq_no
    mov     eax, dword ptr [rdi + EC_FLAGS]
    cmp     eax, dword ptr [rsi + EC_FLAGS]
    jne     .Leceq_no
.Leceq_yes:
    mov     eax, 1
    ret
.Leceq_no:
    xor     eax, eax
    ret

.global end_crystal_clear
.type end_crystal_clear, @function
end_crystal_clear:
    test    rdi, rdi
    jz      .Leccl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Leccl_ret:
    ret

.global end_crystal_serialize
.type end_crystal_serialize, @function
end_crystal_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lecser_ret
    test    rsi, rsi
    jz      .Lecser_ret
    cmp     edx, EC_WIRE
    jl      .Lecser_ret
    mov     ecx, dword ptr [rdi + EC_FLAGS]
    test    ecx, ~3
    jnz     .Lecser_ret
    mov     dword ptr [rsi + 0], EC_MAGIC
    mov     r8d, dword ptr [rdi + EC_X]
    mov     dword ptr [rsi + 4], r8d
    mov     r8d, dword ptr [rdi + EC_Y]
    mov     dword ptr [rsi + 8], r8d
    mov     r8d, dword ptr [rdi + EC_Z]
    mov     dword ptr [rsi + 12], r8d
    mov     dword ptr [rsi + 16], ecx
    mov     dword ptr [rsi + 20], 0
    mov     eax, EC_WIRE
.Lecser_ret:
    ret

.global end_crystal_deserialize
.type end_crystal_deserialize, @function
end_crystal_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lecd_ret
    cmp     esi, EC_WIRE
    jl      .Lecd_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], EC_MAGIC
    jne     .Lecd_no
    mov     ecx, dword ptr [rbx + 16]
    test    ecx, ~3
    jnz     .Lecd_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    mov     edx, dword ptr [rbx + 12]
    mov     ecx, dword ptr [rbx + 16]
    call    end_crystal_create
    jmp     .Lecd_ret
.Lecd_no:
    xor     eax, eax
.Lecd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
