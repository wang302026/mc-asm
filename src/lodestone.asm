.intel_syntax noprefix

# ---------------------------------------------------------------------------
# lodestone.asm — 磁石指南针目标点（坐标、绑定标记）
#
# 内存结构（16 字节）：
#   +0  x       dword 有符号坐标
#   +4  y       dword 有符号坐标
#   +8  z       dword 有符号坐标
#   +12 tracked dword 0/1（是否已绑定指南针）
#
# 线格式（24 字节）：
#   +0  magic dword = 'LDG1' = 0x3147444C
#   +4  x dword
#   +8  y dword
#   +12 z dword
#   +16 tracked dword 0/1
#   +20 reserved dword 0
#
# API：
#   lodestone_create()
#   lodestone_set_pos(this, x, y, z) -> 1/0
#   lodestone_get_x/y/z(this) -> 值 / INT32_MIN(NULL 标识，可测试 -2147483648)
#   lodestone_set_tracked(this, 0/1) -> 1/0
#   lodestone_is_tracked(this) -> 1/0
#   lodestone_distance_sq(this, x, y, z) -> int64 平方距离 / -1(NULL)
#   copy/equals/clear/serialize/deserialize
# ---------------------------------------------------------------------------

.set LD_X,    0
.set LD_Y,    4
.set LD_Z,    8
.set LD_TRK,  12
.set LD_SIZE, 16
.set LD_WIRE, 24
.set LD_MAGIC, 0x3147444C
.set LD_SENT, 0x80000000

.section .text

.global lodestone_create
.type lodestone_create, @function
lodestone_create:
    sub     rsp, 8
    mov     edi, LD_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lldcr_ret
    mov     rdi, rax
    xor     esi, esi
    mov     edx, LD_SIZE
    call    rt_memset
.Lldcr_ret:
    add     rsp, 8
    ret

.global lodestone_set_pos
.type lodestone_set_pos, @function
lodestone_set_pos:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lldsp_ret
    mov     dword ptr [rdi + LD_X], esi
    mov     dword ptr [rdi + LD_Y], edx
    mov     dword ptr [rdi + LD_Z], ecx
    mov     eax, 1
.Lldsp_ret:
    ret

.global lodestone_get_x
.type lodestone_get_x, @function
lodestone_get_x:
    test    rdi, rdi
    jz      .Lldgx_bad
    mov     eax, dword ptr [rdi + LD_X]
    ret
.Lldgx_bad:
    mov     eax, LD_SENT
    ret

.global lodestone_get_y
.type lodestone_get_y, @function
lodestone_get_y:
    test    rdi, rdi
    jz      .Lldgy_bad
    mov     eax, dword ptr [rdi + LD_Y]
    ret
.Lldgy_bad:
    mov     eax, LD_SENT
    ret

.global lodestone_get_z
.type lodestone_get_z, @function
lodestone_get_z:
    test    rdi, rdi
    jz      .Lldgz_bad
    mov     eax, dword ptr [rdi + LD_Z]
    ret
.Lldgz_bad:
    mov     eax, LD_SENT
    ret

.global lodestone_set_tracked
.type lodestone_set_tracked, @function
lodestone_set_tracked:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lldst_ret
    cmp     esi, 1
    ja      .Lldst_ret
    mov     dword ptr [rdi + LD_TRK], esi
    mov     eax, 1
.Lldst_ret:
    ret

.global lodestone_is_tracked
.type lodestone_is_tracked, @function
lodestone_is_tracked:
    test    rdi, rdi
    jz      .Lldit_no
    mov     eax, dword ptr [rdi + LD_TRK]
    ret
.Lldit_no:
    xor     eax, eax
    ret

# lodestone_distance_sq(this, x, y, z) -> int64 / -1 NULL
.global lodestone_distance_sq
.type lodestone_distance_sq, @function
lodestone_distance_sq:
    test    rdi, rdi
    jz      .Lldds_null
    mov     r10d, ecx
    movsxd  r8, dword ptr [rdi + LD_X]
    movsxd  r9, esi
    sub     r8, r9
    mov     rax, r8
    imul    rax, r8
    movsxd  r8, dword ptr [rdi + LD_Y]
    movsxd  r9, edx
    sub     r8, r9
    mov     rcx, r8
    imul    rcx, r8
    add     rax, rcx
    movsxd  r8, dword ptr [rdi + LD_Z]
    movsxd  r9, r10d
    sub     r8, r9
    mov     rcx, r8
    imul    rcx, r8
    add     rax, rcx
    ret
.Lldds_null:
    mov     rax, -1
    ret

.global lodestone_copy
.type lodestone_copy, @function
lodestone_copy:
    test    rdi, rdi
    jz      .Lldcp_bad
    test    rsi, rsi
    jz      .Lldcp_bad
    mov     edx, LD_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lldcp_bad:
    xor     eax, eax
    ret

.global lodestone_equals
.type lodestone_equals, @function
lodestone_equals:
    cmp     rdi, rsi
    je      .Lldeq_yes
    test    rdi, rdi
    jz      .Lldeq_no
    test    rsi, rsi
    jz      .Lldeq_no
    mov     eax, dword ptr [rdi + LD_X]
    cmp     eax, dword ptr [rsi + LD_X]
    jne     .Lldeq_no
    mov     eax, dword ptr [rdi + LD_Y]
    cmp     eax, dword ptr [rsi + LD_Y]
    jne     .Lldeq_no
    mov     eax, dword ptr [rdi + LD_Z]
    cmp     eax, dword ptr [rsi + LD_Z]
    jne     .Lldeq_no
    mov     eax, dword ptr [rdi + LD_TRK]
    cmp     eax, dword ptr [rsi + LD_TRK]
    jne     .Lldeq_no
.Lldeq_yes:
    mov     eax, 1
    ret
.Lldeq_no:
    xor     eax, eax
    ret

.global lodestone_clear
.type lodestone_clear, @function
lodestone_clear:
    test    rdi, rdi
    jz      .Lldcl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lldcl_ret:
    ret

.global lodestone_serialize
.type lodestone_serialize, @function
lodestone_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lldser_ret
    test    rsi, rsi
    jz      .Lldser_ret
    cmp     edx, LD_WIRE
    jl      .Lldser_ret
    mov     ecx, dword ptr [rdi + LD_TRK]
    cmp     ecx, 1
    ja      .Lldser_ret
    mov     r8d, dword ptr [rdi + LD_X]
    mov     r9d, dword ptr [rdi + LD_Y]
    mov     r10d, dword ptr [rdi + LD_Z]
    mov     dword ptr [rsi + 0], LD_MAGIC
    mov     dword ptr [rsi + 4], r8d
    mov     dword ptr [rsi + 8], r9d
    mov     dword ptr [rsi + 12], r10d
    mov     dword ptr [rsi + 16], ecx
    mov     dword ptr [rsi + 20], 0
    mov     eax, LD_WIRE
.Lldser_ret:
    ret

.global lodestone_deserialize
.type lodestone_deserialize, @function
lodestone_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lldd_ret
    cmp     esi, LD_WIRE
    jl      .Lldd_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], LD_MAGIC
    jne     .Lldd_no
    cmp     dword ptr [rbx + 16], 1
    ja      .Lldd_no
    call    lodestone_create
    test    rax, rax
    jz      .Lldd_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + LD_X], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + LD_Y], ecx
    mov     ecx, dword ptr [rbx + 12]
    mov     dword ptr [rax + LD_Z], ecx
    mov     ecx, dword ptr [rbx + 16]
    mov     dword ptr [rax + LD_TRK], ecx
    jmp     .Lldd_ret
.Lldd_no:
    xor     eax, eax
.Lldd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
