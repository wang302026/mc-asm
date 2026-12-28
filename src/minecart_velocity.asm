.intel_syntax noprefix

# ---------------------------------------------------------------------------
# minecart_velocity.asm — 矿车速度 0..1000（整数单位）摩擦减速与加速
#
# 内存结构（16 字节）：
#   +0 velocity dword 0..1000
#   +4 reserved dword 0
#   +8 reserved dword 0
#   +12 reserved dword 0
#
# API：
#   minecart_velocity_create() -> 全 0
#   get_velocity / is_moving（velocity>0）（NULL -1/0）
#   accelerate(this, amount 1..1000): velocity=min(1000,velocity+amount) 返回 1；非法 0
#   decelerate(this, amount 1..1000): 非法 0；velocity==0 返回 0；否则 max(0,velocity-amount) 返回 1
#   reset(this): velocity=0 返回 1
#   copy/equals/clear/serialize/deserialize
#
# 线格式（24 字节）：
#   +0 magic dword = 'MCV1' = 0x3156434D
#   +4 velocity, +8..+23 reserved（全 0）
# ---------------------------------------------------------------------------

.set MV_VEL, 0
.set MV_SIZE, 16
.set MV_WIRE, 24
.set MV_MAGIC, 0x3156434D
.set MV_MAX, 1000

.section .text

.global minecart_velocity_create
.type minecart_velocity_create, @function
minecart_velocity_create:
    sub     rsp, 8
    mov     edi, MV_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lmv_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lmv_cr_ret:
    add     rsp, 8
    ret

.global minecart_velocity_get_velocity
.type minecart_velocity_get_velocity, @function
minecart_velocity_get_velocity:
    test    rdi, rdi
    jz      .Lmv_bad
    mov     eax, dword ptr [rdi + MV_VEL]
    ret
.Lmv_bad:
    mov     eax, -1
    ret

.global minecart_velocity_is_moving
.type minecart_velocity_is_moving, @function
minecart_velocity_is_moving:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lmv_im_ret
    cmp     dword ptr [rdi + MV_VEL], 0
    jne     .Lmv_im_yes
    ret
.Lmv_im_yes:
    mov     eax, 1
.Lmv_im_ret:
    ret

.global minecart_velocity_accelerate
.type minecart_velocity_accelerate, @function
minecart_velocity_accelerate:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lmv_ac_ret
    cmp     esi, 1
    jb      .Lmv_ac_ret
    cmp     esi, MV_MAX
    ja      .Lmv_ac_ret
    mov     ecx, dword ptr [rdi + MV_VEL]
    add     ecx, esi
    cmp     ecx, MV_MAX
    jbe     .Lmv_ac_store
    mov     ecx, MV_MAX
.Lmv_ac_store:
    mov     dword ptr [rdi + MV_VEL], ecx
    mov     eax, 1
.Lmv_ac_ret:
    ret

.global minecart_velocity_decelerate
.type minecart_velocity_decelerate, @function
minecart_velocity_decelerate:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lmv_dc_ret
    cmp     esi, 1
    jb      .Lmv_dc_ret
    cmp     esi, MV_MAX
    ja      .Lmv_dc_ret
    mov     ecx, dword ptr [rdi + MV_VEL]
    test    ecx, ecx
    jz      .Lmv_dc_ret
    sub     ecx, esi
    jns     .Lmv_dc_store
    xor     ecx, ecx
.Lmv_dc_store:
    mov     dword ptr [rdi + MV_VEL], ecx
    mov     eax, 1
.Lmv_dc_ret:
    ret

.global minecart_velocity_reset
.type minecart_velocity_reset, @function
minecart_velocity_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lmv_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lmv_rs_ret:
    ret

.global minecart_velocity_copy
.type minecart_velocity_copy, @function
minecart_velocity_copy:
    test    rdi, rdi
    jz      .Lmv_cp_bad
    test    rsi, rsi
    jz      .Lmv_cp_bad
    mov     edx, MV_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lmv_cp_bad:
    xor     eax, eax
    ret

.global minecart_velocity_equals
.type minecart_velocity_equals, @function
minecart_velocity_equals:
    cmp     rdi, rsi
    je      .Lmv_eq_yes
    test    rdi, rdi
    jz      .Lmv_eq_no
    test    rsi, rsi
    jz      .Lmv_eq_no
    mov     eax, dword ptr [rdi + MV_VEL]
    cmp     eax, dword ptr [rsi + MV_VEL]
    jne     .Lmv_eq_no
.Lmv_eq_yes:
    mov     eax, 1
    ret
.Lmv_eq_no:
    xor     eax, eax
    ret

.global minecart_velocity_clear
.type minecart_velocity_clear, @function
minecart_velocity_clear:
    test    rdi, rdi
    jz      .Lmv_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lmv_cc_ret:
    ret

.global minecart_velocity_serialize
.type minecart_velocity_serialize, @function
minecart_velocity_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lmv_ser_ret
    test    rsi, rsi
    jz      .Lmv_ser_ret
    cmp     edx, MV_WIRE
    jl      .Lmv_ser_ret
    mov     ecx, dword ptr [rdi + MV_VEL]
    cmp     ecx, MV_MAX
    ja      .Lmv_ser_ret
    mov     dword ptr [rsi + 0], MV_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], 0
    mov     dword ptr [rsi + 12], 0
    mov     qword ptr [rsi + 16], 0
    mov     eax, MV_WIRE
.Lmv_ser_ret:
    ret

.global minecart_velocity_deserialize
.type minecart_velocity_deserialize, @function
minecart_velocity_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lmv_de_ret
    cmp     esi, MV_WIRE
    jl      .Lmv_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], MV_MAGIC
    jne     .Lmv_de_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, MV_MAX
    ja      .Lmv_de_no
    call    minecart_velocity_create
    test    rax, rax
    jz      .Lmv_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + MV_VEL], ecx
    jmp     .Lmv_de_ret
.Lmv_de_no:
    xor     eax, eax
.Lmv_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
