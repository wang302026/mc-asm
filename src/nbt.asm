.intel_syntax noprefix

# ---------------------------------------------------------------------------
# NBT object tree for Minecraft Java 26.3 (big-endian tags 1..12)
#
# Node layout (32 bytes, arena-allocated):
#   +0   dword  tag type (1..12)
#   +4   dword  name length (root name or compound field name; 0 for list elems)
#   +8   qword  name pointer (arena copy; 0 when name length == 0)
#   +16  qword  scalar bits, or pointer to bytes (string/array) / child ptr array
#   +24  dword  byte length for string/arrays, element count for list/compound
#   +28  dword  list element type (0 for non-list; 0/1..12 for list)
#
# Public API:
#   nbt_parse_root(buf, len)          -> rax=root node or 0 (root must be compound,
#                                        exact buffer consumption)
#   nbt_type(node)                    -> eax=type
#   nbt_count(node)                   -> eax=string bytes / child count
#   nbt_name(node)                    -> rax=ptr, rdx=len
#   nbt_child(compound, name, len)    -> rax=child node or 0 (first match)
#   nbt_child_cstr(compound, cstr)    -> rax=child node or 0
#   nbt_get_index(node, index)        -> rax=child (compound or list) or 0
#   nbt_as_i64(node)                  -> rax=signed value, rdx=ok (tags 1..4)
#   nbt_as_bytes(node)                -> rax=ptr, rdx=len, rcx=ok (tag 8)
#   nbt_list_elem_type(node)          -> eax=elem type or 0
# ---------------------------------------------------------------------------

.equ NBT_NODE_SIZE, 32
.equ NBT_TYPE, 0
.equ NBT_NAME_LEN, 4
.equ NBT_NAME_PTR, 8
.equ NBT_VALUE, 16
.equ NBT_COUNT, 24
.equ NBT_ELEM_TYPE, 28

.section .text

# ---------------------------------------------------------------------------
# nbt_dup_bytes(rdi=src, rsi=len>0) -> rax=arena copy or 0
# preserves rbx, r12-r15
# ---------------------------------------------------------------------------
.type nbt_dup_bytes, @function
nbt_dup_bytes:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     r12, rsi
    mov     rdi, rsi
    call    rt_alloc
    test    rax, rax
    jz      .Ldup_fail
    mov     r13, rax
    mov     rdi, rax
    mov     rsi, rbx
    mov     rdx, r12
    call    rt_memcpy
    mov     rax, r13
    jmp     .Ldup_exit
.Ldup_fail:
    xor     eax, eax
.Ldup_exit:
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# nbt_parse_value(rdi=cursor{pos,end}, esi=type, edx=depth) -> rax=node or 0
# cursor pos is advanced past the payload. Node name is left empty.
# ---------------------------------------------------------------------------
.type nbt_parse_value, @function
nbt_parse_value:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    mov     rbp, rsp
    sub     rsp, 80
    mov     r12, rdi              # cursor
    mov     r13d, esi             # type
    mov     r14d, edx             # depth
    mov     r15, 0                # node

    cmp     r14d, 512
    ja      .Lpv_fail
    cmp     r13d, 1
    jb      .Lpv_fail
    cmp     r13d, 12
    ja      .Lpv_fail

    mov     edi, NBT_NODE_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lpv_fail
    mov     r15, rax
    xor     ecx, ecx
    mov     qword ptr [r15 + 0], rcx
    mov     qword ptr [r15 + 8], rcx
    mov     qword ptr [r15 + 16], rcx
    mov     qword ptr [r15 + 24], rcx
    mov     dword ptr [r15 + NBT_TYPE], r13d

    cmp     r13d, 1
    je      .Lpv_t1
    cmp     r13d, 2
    je      .Lpv_t2
    cmp     r13d, 3
    je      .Lpv_t4
    cmp     r13d, 4
    je      .Lpv_t8
    cmp     r13d, 5
    je      .Lpv_t4
    cmp     r13d, 6
    je      .Lpv_t8
    cmp     r13d, 7
    je      .Lpv_byte_array
    cmp     r13d, 8
    je      .Lpv_string
    cmp     r13d, 9
    je      .Lpv_list
    cmp     r13d, 10
    je      .Lpv_compound
    cmp     r13d, 11
    je      .Lpv_int_array
    jmp     .Lpv_long_array

# ---- scalar: byte ----
.Lpv_t1:
    mov     rax, qword ptr [r12]
    lea     rcx, [rax + 1]
    cmp     rcx, qword ptr [r12 + 8]
    ja      .Lpv_fail
    movzx   edx, byte ptr [rax]
    mov     qword ptr [r15 + NBT_VALUE], rdx
    mov     qword ptr [r12], rcx
    jmp     .Lpv_ok

# ---- scalar: short ----
.Lpv_t2:
    mov     rax, qword ptr [r12]
    lea     rcx, [rax + 2]
    cmp     rcx, qword ptr [r12 + 8]
    ja      .Lpv_fail
    movzx   edx, word ptr [rax]
    rol     dx, 8
    movzx   edx, dx
    mov     qword ptr [r15 + NBT_VALUE], rdx
    mov     qword ptr [r12], rcx
    jmp     .Lpv_ok

# ---- scalar: int / float (4 bytes raw bits) ----
.Lpv_t4:
    mov     rax, qword ptr [r12]
    lea     rcx, [rax + 4]
    cmp     rcx, qword ptr [r12 + 8]
    ja      .Lpv_fail
    mov     edx, dword ptr [rax]
    bswap   edx
    mov     qword ptr [r15 + NBT_VALUE], rdx
    mov     qword ptr [r12], rcx
    jmp     .Lpv_ok

# ---- scalar: long / double (8 bytes raw bits) ----
.Lpv_t8:
    mov     rax, qword ptr [r12]
    lea     rcx, [rax + 8]
    cmp     rcx, qword ptr [r12 + 8]
    ja      .Lpv_fail
    mov     rdx, qword ptr [rax]
    bswap   rdx
    mov     qword ptr [r15 + NBT_VALUE], rdx
    mov     qword ptr [r12], rcx
    jmp     .Lpv_ok

# ---- byte array ----
.Lpv_byte_array:
    mov     rax, qword ptr [r12]
    lea     rcx, [rax + 4]
    cmp     rcx, qword ptr [r12 + 8]
    ja      .Lpv_fail
    mov     edx, dword ptr [rax]
    bswap   edx
    test    edx, edx
    js      .Lpv_fail
    mov     rbx, rdx              # count (zero-extended)
    mov     r8, qword ptr [r12 + 8]
    sub     r8, rcx               # remaining payload bytes
    cmp     rbx, r8
    ja      .Lpv_fail
    mov     dword ptr [r15 + NBT_COUNT], ebx
    test    rbx, rbx
    jz      .Lpv_arr_advance4
    mov     rdi, rcx
    mov     rsi, rbx
    call    nbt_dup_bytes
    test    rax, rax
    jz      .Lpv_fail
    mov     qword ptr [r15 + NBT_VALUE], rax
.Lpv_arr_advance_generic:
    mov     rax, qword ptr [r12]
    add     rax, 4
    add     rax, rbx
    mov     qword ptr [r12], rax
    jmp     .Lpv_ok
.Lpv_arr_advance4:
    mov     rax, qword ptr [r12]
    add     rax, 4
    mov     qword ptr [r12], rax
    jmp     .Lpv_ok

# ---- int array ----
.Lpv_int_array:
    mov     rax, qword ptr [r12]
    lea     rcx, [rax + 4]
    cmp     rcx, qword ptr [r12 + 8]
    ja      .Lpv_fail
    mov     edx, dword ptr [rax]
    bswap   edx
    test    edx, edx
    js      .Lpv_fail
    mov     rbx, rdx
    mov     rsi, rbx
    shl     rsi, 2
    mov     r8, qword ptr [r12 + 8]
    sub     r8, rcx
    cmp     rsi, r8
    ja      .Lpv_fail
    mov     dword ptr [r15 + NBT_COUNT], ebx
    test    rbx, rbx
    jz      .Lpv_arr_advance4
    mov     rdi, rcx
    call    nbt_dup_bytes         # rsi still count*4
    test    rax, rax
    jz      .Lpv_fail
    mov     qword ptr [r15 + NBT_VALUE], rax
    mov     ebx, dword ptr [r15 + NBT_COUNT]
    shl     rbx, 2
    jmp     .Lpv_arr_advance_generic

# ---- long array ----
.Lpv_long_array:
    mov     rax, qword ptr [r12]
    lea     rcx, [rax + 4]
    cmp     rcx, qword ptr [r12 + 8]
    ja      .Lpv_fail
    mov     edx, dword ptr [rax]
    bswap   edx
    test    edx, edx
    js      .Lpv_fail
    mov     rbx, rdx
    mov     rsi, rbx
    shl     rsi, 3
    mov     r8, qword ptr [r12 + 8]
    sub     r8, rcx
    cmp     rsi, r8
    ja      .Lpv_fail
    mov     dword ptr [r15 + NBT_COUNT], ebx
    test    rbx, rbx
    jz      .Lpv_arr_advance4
    mov     rdi, rcx
    call    nbt_dup_bytes
    test    rax, rax
    jz      .Lpv_fail
    mov     qword ptr [r15 + NBT_VALUE], rax
    mov     ebx, dword ptr [r15 + NBT_COUNT]
    shl     rbx, 3
    jmp     .Lpv_arr_advance_generic

# ---- string ----
.Lpv_string:
    mov     rax, qword ptr [r12]
    lea     rcx, [rax + 2]
    cmp     rcx, qword ptr [r12 + 8]
    ja      .Lpv_fail
    movzx   ebx, word ptr [rax]
    rol     bx, 8
    movzx   ebx, bx
    mov     r8, qword ptr [r12 + 8]
    sub     r8, rcx
    cmp     rbx, r8
    ja      .Lpv_fail
    mov     dword ptr [r15 + NBT_COUNT], ebx
    test    rbx, rbx
    jz      .Lpv_str_empty
    mov     rdi, rcx
    mov     rsi, rbx
    call    nbt_dup_bytes
    test    rax, rax
    jz      .Lpv_fail
    mov     qword ptr [r15 + NBT_VALUE], rax
.Lpv_str_empty:
    mov     rax, qword ptr [r12]
    add     rax, 2
    add     rax, rbx
    mov     qword ptr [r12], rax
    jmp     .Lpv_ok

# ---- list ----
.Lpv_list:
    mov     rax, qword ptr [r12]
    lea     rcx, [rax + 5]
    cmp     rcx, qword ptr [r12 + 8]
    ja      .Lpv_fail
    movzx   r8d, byte ptr [rax]     # elem type
    mov     edx, dword ptr [rax + 1]
    bswap   edx
    test    edx, edx
    js      .Lpv_fail
    mov     qword ptr [rbp - 8], rdx   # count
    mov     qword ptr [rbp - 48], r8   # elem type
    mov     qword ptr [rbp - 40], 0    # index
    mov     r9, qword ptr [r12 + 8]
    sub     r9, rcx                    # remaining bytes
    cmp     rdx, r9
    ja      .Lpv_fail
    test    edx, edx
    jnz     .Lpv_list_nonempty
    cmp     r8d, 12
    ja      .Lpv_fail
    mov     dword ptr [r15 + NBT_COUNT], 0
    mov     dword ptr [r15 + NBT_ELEM_TYPE], r8d
    mov     qword ptr [r12], rcx
    jmp     .Lpv_ok
.Lpv_list_nonempty:
    cmp     r8d, 1
    jb      .Lpv_fail
    cmp     r8d, 12
    ja      .Lpv_fail
    mov     dword ptr [r15 + NBT_ELEM_TYPE], r8d
    mov     rdi, rdx
    shl     rdi, 3
    call    rt_alloc
    test    rax, rax
    jz      .Lpv_fail
    mov     rbx, rax
    mov     qword ptr [r15 + NBT_VALUE], rbx
    mov     rdx, qword ptr [rbp - 8]
    mov     dword ptr [r15 + NBT_COUNT], edx
    mov     rax, qword ptr [r12]
    add     rax, 5
    mov     qword ptr [r12], rax
.Lpv_list_loop:
    mov     rax, qword ptr [rbp - 40]
    cmp     rax, qword ptr [rbp - 8]
    jae     .Lpv_ok
    mov     rdi, r12
    mov     esi, dword ptr [rbp - 48]
    mov     edx, r14d
    inc     edx
    call    nbt_parse_value
    test    rax, rax
    jz      .Lpv_fail
    mov     rcx, qword ptr [rbp - 40]
    mov     qword ptr [rbx + rcx * 8], rax
    inc     rcx
    mov     qword ptr [rbp - 40], rcx
    jmp     .Lpv_list_loop

# ---- compound ----
.Lpv_compound:
    mov     edi, 32                # initial capacity 4 pointers
    call    rt_alloc
    test    rax, rax
    jz      .Lpv_fail
    mov     rbx, rax               # child pointer array
    mov     qword ptr [rbp - 8], 0 # count
    mov     qword ptr [rbp - 16], 4 # capacity
.Lpv_comp_loop:
    mov     rcx, qword ptr [r12]
    lea     rax, [rcx + 1]
    cmp     rax, qword ptr [r12 + 8]
    ja      .Lpv_fail
    movzx   edx, byte ptr [rcx]
    mov     qword ptr [r12], rax   # cursor now after type byte
    test    edx, edx
    jz      .Lpv_comp_done
    cmp     edx, 1
    jb      .Lpv_fail
    cmp     edx, 12
    ja      .Lpv_fail
    mov     qword ptr [rbp - 48], rdx  # field type

    # field name: u16 length + bytes
    mov     rcx, qword ptr [r12]
    lea     rax, [rcx + 2]
    cmp     rax, qword ptr [r12 + 8]
    ja      .Lpv_fail
    movzx   r8d, word ptr [rcx]
    rol     r8w, 8
    movzx   r8d, r8w
    add     rcx, 2
    mov     r9, qword ptr [r12 + 8]
    sub     r9, rcx
    cmp     r8, r9
    ja      .Lpv_fail
    mov     qword ptr [rbp - 72], rcx  # name start
    mov     qword ptr [rbp - 32], r8   # name len
    lea     rax, [rcx + r8]
    mov     qword ptr [rbp - 56], rax  # name end
    mov     qword ptr [rbp - 24], 0    # name ptr
    test    r8, r8
    jz      .Lpv_comp_name_done
    mov     rdi, rcx
    mov     rsi, r8
    call    nbt_dup_bytes
    test    rax, rax
    jz      .Lpv_fail
    mov     qword ptr [rbp - 24], rax
.Lpv_comp_name_done:
    mov     rax, qword ptr [rbp - 56]
    mov     qword ptr [r12], rax

    mov     rdi, r12
    mov     esi, dword ptr [rbp - 48]
    mov     edx, r14d
    inc     edx
    call    nbt_parse_value
    test    rax, rax
    jz      .Lpv_fail
    mov     qword ptr [rbp - 40], rax  # child node
    mov     edx, dword ptr [rbp - 32]
    mov     dword ptr [rax + NBT_NAME_LEN], edx
    mov     rdx, qword ptr [rbp - 24]
    mov     qword ptr [rax + NBT_NAME_PTR], rdx

    # grow child pointer array if count == capacity
    mov     rcx, qword ptr [rbp - 8]
    cmp     rcx, qword ptr [rbp - 16]
    jb      .Lpv_comp_store
    mov     rdx, qword ptr [rbp - 16]
    shl     rdx, 1
    mov     qword ptr [rbp - 16], rdx
    mov     rdi, rdx
    shl     rdi, 3
    call    rt_alloc
    test    rax, rax
    jz      .Lpv_fail
    mov     qword ptr [rbp - 64], rax
    mov     rdi, rax
    mov     rsi, rbx
    mov     rdx, qword ptr [rbp - 8]
    shl     rdx, 3
    call    rt_memcpy
    mov     rbx, qword ptr [rbp - 64]
.Lpv_comp_store:
    mov     rcx, qword ptr [rbp - 8]
    mov     rax, qword ptr [rbp - 40]
    mov     qword ptr [rbx + rcx * 8], rax
    inc     rcx
    mov     qword ptr [rbp - 8], rcx
    jmp     .Lpv_comp_loop

.Lpv_comp_done:
    mov     qword ptr [r15 + NBT_VALUE], rbx
    mov     rdx, qword ptr [rbp - 8]
    mov     dword ptr [r15 + NBT_COUNT], edx
    mov     dword ptr [r15 + NBT_ELEM_TYPE], 0
    jmp     .Lpv_ok

.Lpv_ok:
    mov     rax, r15
    jmp     .Lpv_exit
.Lpv_fail:
    xor     eax, eax
.Lpv_exit:
    mov     rsp, rbp
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# nbt_parse_root(rdi=buf, rsi=len) -> rax=root node or 0
# Root must be TAG_Compound; the whole buffer must be consumed.
# ---------------------------------------------------------------------------
.global nbt_parse_root
.type nbt_parse_root, @function
nbt_parse_root:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 32                # [rsp]=cursor.pos, [rsp+8]=cursor.end
    test    rdi, rdi
    jz      .Lpr_fail
    mov     r12, rdi
    mov     r13, rsi
    mov     rax, rdi
    add     rax, rsi
    jc      .Lpr_fail
    mov     qword ptr [rsp], r12
    mov     qword ptr [rsp + 8], rax

    # root tag type byte must be TAG_Compound (10)
    mov     rax, qword ptr [rsp]
    lea     rcx, [rax + 1]
    cmp     rcx, qword ptr [rsp + 8]
    ja      .Lpr_fail
    cmp     byte ptr [rax], 10
    jne     .Lpr_fail
    mov     qword ptr [rsp], rcx

    # root name
    mov     rax, qword ptr [rsp]
    lea     rcx, [rax + 2]
    cmp     rcx, qword ptr [rsp + 8]
    ja      .Lpr_fail
    movzx   r14d, word ptr [rax]
    rol     r14w, 8
    movzx   r14d, r14w
    add     rax, 2
    mov     rdx, qword ptr [rsp + 8]
    sub     rdx, rax
    cmp     r14, rdx
    ja      .Lpr_fail
    mov     qword ptr [rsp], rax   # name start (temporarily)
    xor     r15d, r15d
    test    r14, r14
    jz      .Lpr_name_done
    mov     rdi, rax
    mov     rsi, r14
    call    nbt_dup_bytes
    test    rax, rax
    jz      .Lpr_fail
    mov     r15, rax
.Lpr_name_done:
    mov     rax, qword ptr [rsp]
    add     rax, r14
    mov     qword ptr [rsp], rax

    mov     rdi, rsp
    mov     esi, 10
    xor     edx, edx
    call    nbt_parse_value
    test    rax, rax
    jz      .Lpr_fail
    mov     rbx, rax
    mov     dword ptr [rbx + NBT_NAME_LEN], r14d
    mov     qword ptr [rbx + NBT_NAME_PTR], r15
    mov     rax, qword ptr [rsp]
    cmp     rax, qword ptr [rsp + 8]
    jne     .Lpr_fail
    mov     rax, rbx
    jmp     .Lpr_exit
.Lpr_fail:
    xor     eax, eax
.Lpr_exit:
    add     rsp, 32
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# Accessors
# ---------------------------------------------------------------------------
.global nbt_type
.type nbt_type, @function
nbt_type:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lnt_done
    mov     eax, dword ptr [rdi + NBT_TYPE]
.Lnt_done:
    ret

.global nbt_count
.type nbt_count, @function
nbt_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lnc_done
    mov     eax, dword ptr [rdi + NBT_COUNT]
.Lnc_done:
    ret

.global nbt_list_elem_type
.type nbt_list_elem_type, @function
nbt_list_elem_type:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lnet_done
    cmp     dword ptr [rdi + NBT_TYPE], 9
    jne     .Lnet_done
    mov     eax, dword ptr [rdi + NBT_ELEM_TYPE]
.Lnet_done:
    ret

.global nbt_name
.type nbt_name, @function
nbt_name:
    xor     eax, eax
    xor     edx, edx
    test    rdi, rdi
    jz      .Lnn_done
    mov     rax, qword ptr [rdi + NBT_NAME_PTR]
    mov     edx, dword ptr [rdi + NBT_NAME_LEN]
.Lnn_done:
    ret

# nbt_child(rdi=compound, rsi=name ptr, rdx=name len) -> rax child or 0
.global nbt_child
.type nbt_child, @function
nbt_child:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    test    rdi, rdi
    jz      .Lch_fail
    cmp     dword ptr [rdi + NBT_TYPE], 10
    jne     .Lch_fail
    mov     r12, rdi
    mov     r13, rsi
    mov     r14, rdx
    xor     ebx, ebx
.Lch_loop:
    mov     eax, dword ptr [r12 + NBT_COUNT]
    cmp     rbx, rax
    jae     .Lch_fail
    mov     rax, qword ptr [r12 + NBT_VALUE]
    mov     r15, qword ptr [rax + rbx * 8]
    mov     eax, dword ptr [r15 + NBT_NAME_LEN]
    cmp     rax, r14
    jne     .Lch_next
    test    r14, r14
    jz      .Lch_found
    mov     rdi, qword ptr [r15 + NBT_NAME_PTR]
    mov     rsi, r13
    mov     rdx, r14
    call    rt_memcmp
    test    eax, eax
    jz      .Lch_found
.Lch_next:
    inc     rbx
    jmp     .Lch_loop
.Lch_found:
    mov     rax, r15
    jmp     .Lch_exit
.Lch_fail:
    xor     eax, eax
.Lch_exit:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# nbt_child_cstr(rdi=compound, rsi=cstr) -> rax child or 0
.global nbt_child_cstr
.type nbt_child_cstr, @function
nbt_child_cstr:
    push    rbx
    push    r12
    mov     rbx, rdi
    mov     r12, rsi
    mov     rdi, rsi
    call    rt_strlen
    mov     rdx, rax
    mov     rdi, rbx
    mov     rsi, r12
    call    nbt_child
    pop     r12
    pop     rbx
    ret

# nbt_get_index(rdi=compound/list, esi=index) -> rax child or 0
.global nbt_get_index
.type nbt_get_index, @function
nbt_get_index:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lgi_done
    mov     ecx, dword ptr [rdi + NBT_TYPE]
    cmp     ecx, 9
    je      .Lgi_type_ok
    cmp     ecx, 10
    jne     .Lgi_done
.Lgi_type_ok:
    mov     eax, esi
    mov     ecx, dword ptr [rdi + NBT_COUNT]
    cmp     rax, rcx
    jae     .Lgi_fail
    mov     rdx, qword ptr [rdi + NBT_VALUE]
    mov     rax, qword ptr [rdx + rax * 8]
    ret
.Lgi_fail:
    xor     eax, eax
.Lgi_done:
    ret

# nbt_as_i64(rdi=node) -> rax signed integer, rdx=ok (tags 1..4)
.global nbt_as_i64
.type nbt_as_i64, @function
nbt_as_i64:
    xor     eax, eax
    xor     edx, edx
    test    rdi, rdi
    jz      .Lai_done
    mov     ecx, dword ptr [rdi + NBT_TYPE]
    cmp     ecx, 1
    je      .Lai_byte
    cmp     ecx, 2
    je      .Lai_short
    cmp     ecx, 3
    je      .Lai_int
    cmp     ecx, 4
    je      .Lai_long
.Lai_done:
    ret
.Lai_byte:
    mov     rax, qword ptr [rdi + NBT_VALUE]
    movsx   rax, al
    mov     edx, 1
    ret
.Lai_short:
    mov     rax, qword ptr [rdi + NBT_VALUE]
    movsx   rax, ax
    mov     edx, 1
    ret
.Lai_int:
    mov     eax, dword ptr [rdi + NBT_VALUE]
    cdqe
    mov     edx, 1
    ret
.Lai_long:
    mov     rax, qword ptr [rdi + NBT_VALUE]
    mov     edx, 1
    ret

# nbt_as_bytes(rdi=node) -> rax=ptr, rdx=len, rcx=ok (tag 8 string)
.global nbt_as_bytes
.type nbt_as_bytes, @function
nbt_as_bytes:
    xor     eax, eax
    xor     edx, edx
    xor     ecx, ecx
    test    rdi, rdi
    jz      .Lab_done
    cmp     dword ptr [rdi + NBT_TYPE], 8
    jne     .Lab_done
    mov     rax, qword ptr [rdi + NBT_VALUE]
    mov     edx, dword ptr [rdi + NBT_COUNT]
    mov     ecx, 1
.Lab_done:
    ret


# nbt_as_array(rdi=node) -> rax=ptr, rdx=count, rcx=elem size (1/4/8), r8=ok
# Works for tags 7 (byte array), 11 (int array), 12 (long array).
# The returned bytes are the raw big-endian NBT array payload copy.
.global nbt_as_array
.type nbt_as_array, @function
nbt_as_array:
    xor     eax, eax
    xor     edx, edx
    xor     ecx, ecx
    xor     r8d, r8d
    test    rdi, rdi
    jz      .Laa_done
    mov     r9d, dword ptr [rdi + NBT_TYPE]
    cmp     r9d, 7
    je      .Laa_byte
    cmp     r9d, 11
    je      .Laa_int
    cmp     r9d, 12
    je      .Laa_long
.Laa_done:
    ret
.Laa_byte:
    mov     ecx, 1
    jmp     .Laa_fill
.Laa_int:
    mov     ecx, 4
    jmp     .Laa_fill
.Laa_long:
    mov     ecx, 8
.Laa_fill:
    mov     rax, qword ptr [rdi + NBT_VALUE]
    mov     edx, dword ptr [rdi + NBT_COUNT]
    mov     r8d, 1
    ret

.section .note.GNU-stack,"",@progbits
