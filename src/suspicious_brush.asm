.intel_syntax noprefix

# suspicious_brush — 可疑方块刷扫进度 0..10、已刷出尘层 0..3、brushing 0/1
# 内存 16B: +0 progress 0..10; +4 dusted 0..3; +8 brushing 0/1
# API: create; get_progress; get_dusted; is_brushing; start_brush; tick; reset; copy/equals/clear/ser/deser
# tick: !brushing->0; progress++; 到 10 时 progress=0, brushing=0, dusted++ 并返回 1
# wire 24B: magic 'BRS1'=0x31535242, +4 progress, +8 dusted, +12 brushing, rest 0
# 校验: progress<=10; dusted<=3; brushing<=1; brushing==0 -> progress==0; dusted==3 -> brushing==0

.set SB_PROG, 0
.set SB_DUST, 4
.set SB_BRUSH, 8
.set SB_SIZE, 16
.set SB_WIRE, 24
.set SB_MAGIC, 0x31535242
.set SB_MAX, 10

.section .text

.global suspicious_brush_create
.type suspicious_brush_create, @function
suspicious_brush_create:
    sub     rsp, 8
    mov     edi, SB_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lsb_cr_ret
    mov     qword ptr [rax], 0
    mov     qword ptr [rax + 8], 0
.Lsb_cr_ret:
    add     rsp, 8
    ret

.global suspicious_brush_get_progress
.type suspicious_brush_get_progress, @function
suspicious_brush_get_progress:
    test    rdi, rdi
    jz      .Lsb_bad
    mov     eax, dword ptr [rdi + SB_PROG]
    ret
.Lsb_bad:
    mov     eax, -1
    ret

.global suspicious_brush_get_dusted
.type suspicious_brush_get_dusted, @function
suspicious_brush_get_dusted:
    test    rdi, rdi
    jz      .Lsb_bad
    mov     eax, dword ptr [rdi + SB_DUST]
    ret

.global suspicious_brush_is_brushing
.type suspicious_brush_is_brushing, @function
suspicious_brush_is_brushing:
    test    rdi, rdi
    jz      .Lsb_bad
    mov     eax, dword ptr [rdi + SB_BRUSH]
    ret

.global suspicious_brush_start_brush
.type suspicious_brush_start_brush, @function
suspicious_brush_start_brush:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsb_st_ret
    cmp     dword ptr [rdi + SB_BRUSH], 0
    jne     .Lsb_st_ret
    cmp     dword ptr [rdi + SB_DUST], 3
    jae     .Lsb_st_ret
    mov     dword ptr [rdi + SB_PROG], 0
    mov     dword ptr [rdi + SB_BRUSH], 1
    mov     eax, 1
.Lsb_st_ret:
    ret

.global suspicious_brush_tick
.type suspicious_brush_tick, @function
suspicious_brush_tick:
    test    rdi, rdi
    jz      .Lsb_tk_null
    cmp     dword ptr [rdi + SB_BRUSH], 0
    je      .Lsb_tk_zero
    mov     eax, dword ptr [rdi + SB_PROG]
    inc     eax
    cmp     eax, SB_MAX
    jb      .Lsb_tk_store
    mov     dword ptr [rdi + SB_PROG], 0
    mov     dword ptr [rdi + SB_BRUSH], 0
    inc     dword ptr [rdi + SB_DUST]
    mov     eax, 1
    ret
.Lsb_tk_store:
    mov     dword ptr [rdi + SB_PROG], eax
    xor     eax, eax
    ret
.Lsb_tk_zero:
    xor     eax, eax
    ret
.Lsb_tk_null:
    mov     eax, -1
    ret

.global suspicious_brush_reset
.type suspicious_brush_reset, @function
suspicious_brush_reset:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsb_rs_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
    mov     eax, 1
.Lsb_rs_ret:
    ret

.global suspicious_brush_copy
.type suspicious_brush_copy, @function
suspicious_brush_copy:
    test    rdi, rdi
    jz      .Lsb_cp_bad
    test    rsi, rsi
    jz      .Lsb_cp_bad
    mov     edx, SB_SIZE
    call    rt_memcpy
    mov     eax, 1
    ret
.Lsb_cp_bad:
    xor     eax, eax
    ret

.global suspicious_brush_equals
.type suspicious_brush_equals, @function
suspicious_brush_equals:
    cmp     rdi, rsi
    je      .Lsb_eq_yes
    test    rdi, rdi
    jz      .Lsb_eq_no
    test    rsi, rsi
    jz      .Lsb_eq_no
    mov     eax, dword ptr [rdi + SB_PROG]
    cmp     eax, dword ptr [rsi + SB_PROG]
    jne     .Lsb_eq_no
    mov     eax, dword ptr [rdi + SB_DUST]
    cmp     eax, dword ptr [rsi + SB_DUST]
    jne     .Lsb_eq_no
    mov     eax, dword ptr [rdi + SB_BRUSH]
    cmp     eax, dword ptr [rsi + SB_BRUSH]
    jne     .Lsb_eq_no
.Lsb_eq_yes:
    mov     eax, 1
    ret
.Lsb_eq_no:
    xor     eax, eax
    ret

.global suspicious_brush_clear
.type suspicious_brush_clear, @function
suspicious_brush_clear:
    test    rdi, rdi
    jz      .Lsb_cc_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lsb_cc_ret:
    ret

# edi=progress, esi=dusted, edx=brushing -> eax 1/0
.type sb_fields_valid, @function
sb_fields_valid:
    cmp     edi, SB_MAX
    ja      .Lsb_fv_bad
    cmp     esi, 3
    ja      .Lsb_fv_bad
    cmp     edx, 1
    ja      .Lsb_fv_bad
    test    edx, edx
    jnz     .Lsb_fv_br
    test    edi, edi
    jnz     .Lsb_fv_bad
    mov     eax, 1
    ret
.Lsb_fv_br:
    cmp     esi, 3
    jae     .Lsb_fv_bad
    mov     eax, 1
    ret
.Lsb_fv_bad:
    xor     eax, eax
    ret

.global suspicious_brush_serialize
.type suspicious_brush_serialize, @function
suspicious_brush_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsb_ser_ret
    test    rsi, rsi
    jz      .Lsb_ser_ret
    cmp     edx, SB_WIRE
    jl      .Lsb_ser_ret
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     edi, dword ptr [rbx + SB_PROG]
    mov     esi, dword ptr [rbx + SB_DUST]
    mov     edx, dword ptr [rbx + SB_BRUSH]
    call    sb_fields_valid
    test    eax, eax
    jz      .Lsb_ser_bad
    mov     dword ptr [r12 + 0], SB_MAGIC
    mov     eax, dword ptr [rbx + SB_PROG]
    mov     dword ptr [r12 + 4], eax
    mov     eax, dword ptr [rbx + SB_DUST]
    mov     dword ptr [r12 + 8], eax
    mov     eax, dword ptr [rbx + SB_BRUSH]
    mov     dword ptr [r12 + 12], eax
    mov     qword ptr [r12 + 16], 0
    mov     eax, SB_WIRE
    jmp     .Lsb_ser_pop
.Lsb_ser_bad:
    xor     eax, eax
.Lsb_ser_pop:
    pop     r13
    pop     r12
    pop     rbx
.Lsb_ser_ret:
    ret

.global suspicious_brush_deserialize
.type suspicious_brush_deserialize, @function
suspicious_brush_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lsb_de_ret
    cmp     esi, SB_WIRE
    jl      .Lsb_de_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], SB_MAGIC
    jne     .Lsb_de_no
    mov     edi, dword ptr [rbx + 4]
    mov     esi, dword ptr [rbx + 8]
    mov     edx, dword ptr [rbx + 12]
    call    sb_fields_valid
    test    eax, eax
    jz      .Lsb_de_no
    call    suspicious_brush_create
    test    rax, rax
    jz      .Lsb_de_ret
    mov     ecx, dword ptr [rbx + 4]
    mov     dword ptr [rax + SB_PROG], ecx
    mov     ecx, dword ptr [rbx + 8]
    mov     dword ptr [rax + SB_DUST], ecx
    mov     ecx, dword ptr [rbx + 12]
    mov     dword ptr [rax + SB_BRUSH], ecx
    jmp     .Lsb_de_ret
.Lsb_de_no:
    xor     eax, eax
.Lsb_de_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
