.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 5 - net.minecraft.resources.Identifier core (26.3)
#
# Identifier object (32 bytes, arena allocated):
#   +0  qword namespace ptr   +8  dword namespace len
#   +16 qword path ptr        +24 dword path len
#
# API:
#   identifier_valid_path_char(edi=char) -> eax 0/1
#   identifier_valid_namespace_char(edi=char) -> eax 0/1
#   identifier_is_valid_path(rdi=ptr, rsi=len) -> eax
#   identifier_is_valid_namespace(rdi=ptr, rsi=len) -> eax
#   identifier_try_parse(rdi=str, rsi=len) -> rax=id or 0
#   identifier_parse(rdi=str, rsi=len) -> rax=id or 0
#   identifier_try_build(rdi=ns, rsi=nslen, rdx=path, rcx=pathlen) -> rax=id or 0
#   identifier_from_namespace_and_path(...) same
#   identifier_with_default_namespace(rdi=path, rsi=len) -> rax=id or 0
#   identifier_with_path(rdi=id, rsi=newpath, rdx=newlen) -> rax=id or 0
#   identifier_namespace(rdi=id) -> rax=ptr, rdx=len
#   identifier_path(rdi=id) -> rax=ptr, rdx=len
#   identifier_equals(rdi=a, rsi=b) -> eax 0/1
#   identifier_compare(rdi=a, rsi=b) -> eax signed compare (path, then namespace)
#   identifier_hash(rdi=id) -> eax Java String hashCode combination
#   identifier_to_string(rdi=id, rsi=out, rdx=cap) -> rax=len, rdx=ok
#   identifier_to_language_key(rdi=id, rsi=out, rdx=cap) -> rax=len, rdx=ok
#   identifier_to_short_string(rdi=id, rsi=out, rdx=cap) -> rax=len, rdx=ok
# ---------------------------------------------------------------------------

.section .rodata
id_default_ns: .ascii "minecraft"

.section .text

.global identifier_valid_path_char
.type identifier_valid_path_char, @function
identifier_valid_path_char:
    xor     eax, eax
    cmp     edi, 'a'
    jb      .Lvpc_num
    cmp     edi, 'z'
    jbe     .Lvpc_yes
.Lvpc_num:
    cmp     edi, '0'
    jb      .Lvpc_sym
    cmp     edi, '9'
    jbe     .Lvpc_yes
.Lvpc_sym:
    cmp     edi, '_'
    je      .Lvpc_yes
    cmp     edi, '-'
    je      .Lvpc_yes
    cmp     edi, '.'
    je      .Lvpc_yes
    cmp     edi, '/'
    je      .Lvpc_yes
    ret
.Lvpc_yes:
    mov     eax, 1
    ret

.global identifier_valid_namespace_char
.type identifier_valid_namespace_char, @function
identifier_valid_namespace_char:
    xor     eax, eax
    cmp     edi, 'a'
    jb      .Lvnc_num
    cmp     edi, 'z'
    jbe     .Lvnc_yes
.Lvnc_num:
    cmp     edi, '0'
    jb      .Lvnc_sym
    cmp     edi, '9'
    jbe     .Lvnc_yes
.Lvnc_sym:
    cmp     edi, '_'
    je      .Lvnc_yes
    cmp     edi, '-'
    je      .Lvnc_yes
    cmp     edi, '.'
    je      .Lvnc_yes
    ret
.Lvnc_yes:
    mov     eax, 1
    ret

.global identifier_is_valid_path
.type identifier_is_valid_path, @function
identifier_is_valid_path:
    push    rbx
    push    r12
    mov     rbx, rdi
    mov     r12, rsi
    xor     ecx, ecx
.Livp_loop:
    cmp     rcx, r12
    jae     .Livp_ok
    movzx   edi, byte ptr [rbx + rcx]
    push    rcx
    call    identifier_valid_path_char
    pop     rcx
    test    eax, eax
    jz      .Livp_no
    inc     rcx
    jmp     .Livp_loop
.Livp_ok:
    mov     eax, 1
    jmp     .Livp_ret
.Livp_no:
    xor     eax, eax
.Livp_ret:
    pop     r12
    pop     rbx
    ret

.global identifier_is_valid_namespace
.type identifier_is_valid_namespace, @function
identifier_is_valid_namespace:
    push    rbx
    push    r12
    mov     rbx, rdi
    mov     r12, rsi
    # reject ".."
    cmp     r12, 2
    jne     .Livn_chars
    cmp     byte ptr [rbx], '.'
    jne     .Livn_chars
    cmp     byte ptr [rbx + 1], '.'
    je      .Livn_no
.Livn_chars:
    xor     ecx, ecx
.Livn_loop:
    cmp     rcx, r12
    jae     .Livn_ok
    movzx   edi, byte ptr [rbx + rcx]
    push    rcx
    call    identifier_valid_namespace_char
    pop     rcx
    test    eax, eax
    jz      .Livn_no
    inc     rcx
    jmp     .Livn_loop
.Livn_ok:
    mov     eax, 1
    jmp     .Livn_ret
.Livn_no:
    xor     eax, eax
.Livn_ret:
    pop     r12
    pop     rbx
    ret

# internal: dup len bytes (len>0) -> rax=ptr or 0
.type id_dup, @function
id_dup:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     rdi, rsi
    call    rt_alloc
    test    rax, rax
    jz      .Lid_dup_fail
    mov     r13, rax
    mov     rdi, rax
    mov     rsi, rbx
    mov     rdx, r12
    call    rt_memcpy
    mov     rax, r13
    jmp     .Lid_dup_ret
.Lid_dup_fail:
    xor     eax, eax
.Lid_dup_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.global identifier_try_build
.type identifier_try_build, @function
# (rdi=ns ptr, rsi=ns len, rdx=path ptr, rcx=path len) -> rax=id or 0
identifier_try_build:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    mov     r12, rdi              # ns ptr
    mov     r13, rsi              # ns len
    mov     r14, rdx              # path ptr
    mov     r15, rcx              # path len
    # validate namespace
    mov     rdi, r12
    mov     rsi, r13
    call    identifier_is_valid_namespace
    test    eax, eax
    jz      .Litb_fail
    mov     rdi, r14
    mov     rsi, r15
    call    identifier_is_valid_path
    test    eax, eax
    jz      .Litb_fail
    mov     edi, 32
    call    rt_alloc
    test    rax, rax
    jz      .Litb_fail
    mov     rbx, rax
    mov     qword ptr [rbx], 0
    mov     dword ptr [rbx + 8], 0
    mov     qword ptr [rbx + 16], 0
    mov     dword ptr [rbx + 24], 0
    test    r13, r13
    jz      .Litb_ns_empty
    mov     rdi, r12
    mov     rsi, r13
    call    id_dup
    test    rax, rax
    jz      .Litb_fail
    mov     qword ptr [rbx], rax
    mov     dword ptr [rbx + 8], r13d
.Litb_ns_empty:
    test    r15, r15
    jz      .Litb_path_empty
    mov     rdi, r14
    mov     rsi, r15
    call    id_dup
    test    rax, rax
    jz      .Litb_fail
    mov     qword ptr [rbx + 16], rax
    mov     dword ptr [rbx + 24], r15d
.Litb_path_empty:
    mov     rax, rbx
    jmp     .Litb_ret
.Litb_fail:
    xor     eax, eax
.Litb_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global identifier_from_namespace_and_path
.type identifier_from_namespace_and_path, @function
identifier_from_namespace_and_path:
    jmp     identifier_try_build

.global identifier_with_default_namespace
.type identifier_with_default_namespace, @function
# (rdi=path ptr, rsi=path len) -> rax=id or 0
identifier_with_default_namespace:
    mov     rcx, rsi
    mov     rdx, rdi
    lea     rdi, [rip + id_default_ns]
    mov     esi, 9
    jmp     identifier_try_build

.global identifier_try_parse
.type identifier_try_parse, @function
# (rdi=str ptr, rsi=len) -> rax=id or 0
identifier_try_parse:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    mov     r12, rdi              # str
    mov     r13, rsi              # len
    test    r12, r12
    jz      .Litp_fail
.Litp_scan:
    # find first ':' by rbx=index
    xor     ebx, ebx
.Litp_colon:
    cmp     rbx, r13
    jae     .Litp_no_colon
    cmp     byte ptr [r12 + rbx], ':'
    je      .Litp_has_colon
    inc     rbx
    jmp     .Litp_colon
.Litp_no_colon:
    # default namespace + whole string as path
    lea     rdi, [rip + id_default_ns]
    mov     esi, 9
    mov     rdx, r12
    mov     rcx, r13
    call    identifier_try_build
    jmp     .Litp_ret
.Litp_has_colon:
    # path = str + rbx + 1, len = r13 - rbx - 1
    mov     r14, r12
    add     r14, rbx
    inc     r14                   # path ptr
    mov     r15, r13
    sub     r15, rbx
    dec     r15                   # path len
    test    rbx, rbx
    jnz     .Litp_with_ns
    lea     rdi, [rip + id_default_ns]
    mov     esi, 9
    mov     rdx, r14
    mov     rcx, r15
    call    identifier_try_build
    jmp     .Litp_ret
.Litp_with_ns:
    mov     rdi, r12
    mov     rsi, rbx
    mov     rdx, r14
    mov     rcx, r15
    call    identifier_try_build
    jmp     .Litp_ret
.Litp_fail:
    xor     eax, eax
.Litp_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global identifier_parse
.type identifier_parse, @function
identifier_parse:
    jmp     identifier_try_parse

.global identifier_with_path
.type identifier_with_path, @function
# (rdi=id, rsi=newpath ptr, rdx=newpath len) -> rax=new id or 0
identifier_with_path:
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rdx
    test    rbx, rbx
    jz      .Liwp_fail
    mov     rdi, r12
    mov     rsi, r13
    call    identifier_is_valid_path
    test    eax, eax
    jz      .Liwp_fail
    mov     rdi, qword ptr [rbx]
    mov     rsi, rbx
    mov     esi, dword ptr [rbx + 8]
    mov     rdx, r12
    mov     rcx, r13
    call    identifier_try_build
    jmp     .Liwp_ret
.Liwp_fail:
    xor     eax, eax
.Liwp_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.global identifier_namespace
.type identifier_namespace, @function
identifier_namespace:
    xor     eax, eax
    xor     edx, edx
    test    rdi, rdi
    jz      .Lidns_done
    mov     rax, qword ptr [rdi]
    mov     edx, dword ptr [rdi + 8]
.Lidns_done:
    ret

.global identifier_path
.type identifier_path, @function
identifier_path:
    xor     eax, eax
    xor     edx, edx
    test    rdi, rdi
    jz      .Lidpath_done
    mov     rax, qword ptr [rdi + 16]
    mov     edx, dword ptr [rdi + 24]
.Lidpath_done:
    ret

# internal: byte compare p1(len1) vs p2(len2) -> eax signed diff
.type id_strcmp, @function
# rdi=p1, rsi=len1, rdx=p2, rcx=len2
id_strcmp:
    xor     r8d, r8d
    mov     r9, rsi
    cmp     r9, rcx
    cmova   r9, rcx               # min len
.Lidsc_loop:
    cmp     r8, r9
    jae     .Lidsc_len
    movzx   eax, byte ptr [rdi + r8]
    movzx   r10d, byte ptr [rdx + r8]
    sub     eax, r10d
    jnz     .Lidsc_ret
    inc     r8
    jmp     .Lidsc_loop
.Lidsc_len:
    mov     eax, esi
    sub     eax, ecx
.Lidsc_ret:
    ret

.global identifier_equals
.type identifier_equals, @function
identifier_equals:
    push    rbx
    push    r12
    test    rdi, rdi
    jz      .Lieq_no
    test    rsi, rsi
    jz      .Lieq_no
    mov     rbx, rdi
    mov     r12, rsi
    # compare namespace lengths
    mov     eax, dword ptr [rbx + 8]
    cmp     eax, dword ptr [r12 + 8]
    jne     .Lieq_no
    # compare namespace bytes
    mov     edx, eax
    test    edx, edx
    jz      .Lieq_ns_ok
    mov     rdi, qword ptr [rbx]
    mov     rsi, qword ptr [r12]
    # rdx=len
    call    rt_memcmp
    test    eax, eax
    jnz     .Lieq_no
.Lieq_ns_ok:
    mov     eax, dword ptr [rbx + 24]
    cmp     eax, dword ptr [r12 + 24]
    jne     .Lieq_no
    mov     edx, eax
    test    edx, edx
    jz      .Lieq_yes
    mov     rdi, qword ptr [rbx + 16]
    mov     rsi, qword ptr [r12 + 16]
    call    rt_memcmp
    test    eax, eax
    jnz     .Lieq_no
.Lieq_yes:
    mov     eax, 1
    jmp     .Lieq_ret
.Lieq_no:
    xor     eax, eax
.Lieq_ret:
    pop     r12
    pop     rbx
    ret

.global identifier_compare
.type identifier_compare, @function
identifier_compare:
    push    rbx
    push    r12
    mov     rbx, rdi
    mov     r12, rsi
    # path compare first
    mov     rdi, qword ptr [rbx + 16]
    mov     esi, dword ptr [rbx + 24]
    mov     rdx, qword ptr [r12 + 16]
    mov     ecx, dword ptr [r12 + 24]
    call    id_strcmp
    test    eax, eax
    jnz     .Licmp_ret
    mov     rdi, qword ptr [rbx]
    mov     esi, dword ptr [rbx + 8]
    mov     rdx, qword ptr [r12]
    mov     ecx, dword ptr [r12 + 8]
    call    id_strcmp
.Licmp_ret:
    pop     r12
    pop     rbx
    ret

# internal: Java String.hashCode(ptr,len) -> eax
.type id_java_hash, @function
# rdi=ptr, rsi=len
id_java_hash:
    xor     eax, eax
    xor     ecx, ecx
.Lijh_loop:
    cmp     rcx, rsi
    jae     .Lijh_done
    imul    eax, eax, 31
    movzx   edx, byte ptr [rdi + rcx]
    add     eax, edx
    inc     rcx
    jmp     .Lijh_loop
.Lijh_done:
    ret

.global identifier_hash
.type identifier_hash, @function
identifier_hash:
    push    rbx
    push    r12
    mov     rbx, rdi
    test    rbx, rbx
    jz      .Lih_zero
    mov     rdi, qword ptr [rbx]
    mov     esi, dword ptr [rbx + 8]
    call    id_java_hash
    mov     r12d, eax
    imul    r12d, r12d, 31
    mov     rdi, qword ptr [rbx + 16]
    mov     esi, dword ptr [rbx + 24]
    call    id_java_hash
    add     eax, r12d
    jmp     .Lih_ret
.Lih_zero:
    xor     eax, eax
.Lih_ret:
    pop     r12
    pop     rbx
    ret

# internal join: rdi=id, esi=sep char, rdx=out, rcx=cap -> rax=len, rdx=ok
.type id_join, @function
id_join:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbx, rdi
    mov     ebp, esi
    mov     r12, rdx
    mov     r13, rcx
    test    rbx, rbx
    jz      .Lij_fail
    mov     r14d, dword ptr [rbx + 8]  # ns len
    mov     r15d, dword ptr [rbx + 24] # path len
    mov     rax, r14
    add     rax, r15
    inc     rax
    cmp     rax, r13
    ja      .Lij_fail
    # copy ns
    mov     rdi, r12
    mov     rsi, qword ptr [rbx]
    mov     rdx, r14
    call    rt_memcpy
    # sep
    mov     byte ptr [r12 + r14], bpl
    # copy path
    lea     rdi, [r12 + r14 + 1]
    mov     rsi, qword ptr [rbx + 16]
    mov     rdx, r15
    call    rt_memcpy
    mov     rax, r14
    add     rax, r15
    inc     rax
    mov     edx, 1
    jmp     .Lij_ret
.Lij_fail:
    xor     eax, eax
    xor     edx, edx
.Lij_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.global identifier_to_string
.type identifier_to_string, @function
identifier_to_string:
    mov     rcx, rdx
    mov     rdx, rsi
    mov     esi, ':'
    jmp     id_join

.global identifier_to_language_key
.type identifier_to_language_key, @function
identifier_to_language_key:
    mov     rcx, rdx
    mov     rdx, rsi
    mov     esi, '.'
    jmp     id_join

.global identifier_to_short_string
.type identifier_to_short_string, @function
# (rdi=id, rsi=out, rdx=cap) -> rax=len, rdx=ok
identifier_to_short_string:
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     rbx, rdi
    mov     r12, rsi
    mov     r13, rdx
    test    rbx, rbx
    jz      .Liss_fail
    # namespace == "minecraft"?
    mov     eax, dword ptr [rbx + 8]
    cmp     eax, 9
    jne     .Liss_full
    mov     rdi, qword ptr [rbx]
    lea     rsi, [rip + id_default_ns]
    mov     edx, 9
    call    rt_memcmp
    test    eax, eax
    jnz     .Liss_full
    # copy path only
    mov     r14d, dword ptr [rbx + 24]
    cmp     r14, r13
    ja      .Liss_fail
    mov     rdi, r12
    mov     rsi, qword ptr [rbx + 16]
    mov     rdx, r14
    call    rt_memcpy
    mov     rax, r14
    mov     edx, 1
    jmp     .Liss_ret
.Liss_full:
    mov     rdi, rbx
    mov     rsi, r12
    mov     rdx, r13
    call    identifier_to_string
    jmp     .Liss_ret
.Liss_fail:
    xor     eax, eax
    xor     edx, edx
.Liss_ret:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
