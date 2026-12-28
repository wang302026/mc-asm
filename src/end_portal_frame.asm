.intel_syntax noprefix

# ---------------------------------------------------------------------------
# end_portal_frame.asm — 末地传送门框架（是否插眼、朝向 0..3）
#
# 内存结构（8 字节）：
#   +0 has_eye dword 0/1
#   +4 facing  dword 0..3
#
# 线格式（16 字节）：
#   +0 magic dword = 'EPF1' = 0x31465045
#   +4 has_eye
#   +8 facing
#   +12 reserved dword 0
#
# API：
#   end_portal_frame_create() -> eye0 facing0
#   end_portal_frame_set_eye(0/1)/has_eye
#   end_portal_frame_set_facing(0..3)/get_facing
#   end_portal_frame_can_activate(this) -> 1 有眼 / 0
#   copy/equals/clear/serialize/deserialize
# ---------------------------------------------------------------------------

.set EPF_EYE, 0
.set EPF_FACING, 4
.set EPF_SIZE, 8
.set EPF_WIRE, 16
.set EPF_MAGIC, 0x31465045

.section .text

.global end_portal_frame_create
.type end_portal_frame_create, @function
end_portal_frame_create:
    sub     rsp, 8
    mov     edi, EPF_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lepfcr_ret
    mov     qword ptr [rax], 0
.Lepfcr_ret:
    add     rsp, 8
    ret

.global end_portal_frame_set_eye
.type end_portal_frame_set_eye, @function
end_portal_frame_set_eye:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lepfse_ret
    cmp     esi, 1
    ja      .Lepfse_ret
    mov     dword ptr [rdi + EPF_EYE], esi
    mov     eax, 1
.Lepfse_ret:
    ret

.global end_portal_frame_has_eye
.type end_portal_frame_has_eye, @function
end_portal_frame_has_eye:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lepfhe_ret
    mov     eax, dword ptr [rdi + EPF_EYE]
.Lepfhe_ret:
    ret

.global end_portal_frame_set_facing
.type end_portal_frame_set_facing, @function
end_portal_frame_set_facing:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lepfsf_ret
    cmp     esi, 3
    ja      .Lepfsf_ret
    mov     dword ptr [rdi + EPF_FACING], esi
    mov     eax, 1
.Lepfsf_ret:
    ret

.global end_portal_frame_get_facing
.type end_portal_frame_get_facing, @function
end_portal_frame_get_facing:
    test    rdi, rdi
    jz      .Lepfgf_bad
    mov     eax, dword ptr [rdi + EPF_FACING]
    ret
.Lepfgf_bad:
    mov     eax, -1
    ret

.global end_portal_frame_can_activate
.type end_portal_frame_can_activate, @function
end_portal_frame_can_activate:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lepfca_ret
    mov     eax, dword ptr [rdi + EPF_EYE]
.Lepfca_ret:
    ret

.global end_portal_frame_copy
.type end_portal_frame_copy, @function
end_portal_frame_copy:
    test    rdi, rdi
    jz      .Lepfcp_bad
    test    rsi, rsi
    jz      .Lepfcp_bad
    mov     edx, EPF_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lepfcp_bad:
    xor     eax, eax
    ret

.global end_portal_frame_equals
.type end_portal_frame_equals, @function
end_portal_frame_equals:
    cmp     rdi, rsi
    je      .Lepfeq_yes
    test    rdi, rdi
    jz      .Lepfeq_no
    test    rsi, rsi
    jz      .Lepfeq_no
    mov     eax, dword ptr [rdi + EPF_EYE]
    cmp     eax, dword ptr [rsi + EPF_EYE]
    jne     .Lepfeq_no
    mov     eax, dword ptr [rdi + EPF_FACING]
    cmp     eax, dword ptr [rsi + EPF_FACING]
    jne     .Lepfeq_no
.Lepfeq_yes:
    mov     eax, 1
    ret
.Lepfeq_no:
    xor     eax, eax
    ret

.global end_portal_frame_clear
.type end_portal_frame_clear, @function
end_portal_frame_clear:
    test    rdi, rdi
    jz      .Lepfcl_ret
    mov     qword ptr [rdi], 0
.Lepfcl_ret:
    ret

.global end_portal_frame_serialize
.type end_portal_frame_serialize, @function
end_portal_frame_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lepfser_ret
    test    rsi, rsi
    jz      .Lepfser_ret
    cmp     edx, EPF_WIRE
    jl      .Lepfser_ret
    mov     ecx, dword ptr [rdi + EPF_EYE]
    cmp     ecx, 1
    ja      .Lepfser_ret
    mov     r8d, dword ptr [rdi + EPF_FACING]
    cmp     r8d, 3
    ja      .Lepfser_ret
    mov     dword ptr [rsi + 0], EPF_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], r8d
    mov     dword ptr [rsi + 12], 0
    mov     eax, EPF_WIRE
.Lepfser_ret:
    ret

.global end_portal_frame_deserialize
.type end_portal_frame_deserialize, @function
end_portal_frame_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lepfd_ret
    cmp     esi, EPF_WIRE
    jl      .Lepfd_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], EPF_MAGIC
    jne     .Lepfd_no
    mov     ecx, dword ptr [rbx + 4]
    cmp     ecx, 1
    ja      .Lepfd_no
    mov     edx, dword ptr [rbx + 8]
    cmp     edx, 3
    ja      .Lepfd_no
    call    end_portal_frame_create
    test    rax, rax
    jz      .Lepfd_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + EPF_EYE], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + EPF_FACING], ecx
    jmp     .Lepfd_ret
.Lepfd_no:
    xor     eax, eax
.Lepfd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
