.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 10 - ChunkPos packed-long helpers
#   packed = (uint64)(uint32)cz << 32 | (uint32)cx
#
# API:
#   chunkpos_pack(edi=cx, esi=cz) -> rax
#   chunkpos_x(rdi) / chunkpos_z(rdi) -> eax
#   chunkpos_offset(rdi, esi=dx, edx=dz) -> rax
#   chunkpos_with_x(rdi, esi=x) / chunkpos_with_z(rdi, esi=z) -> rax
#   chunkpos_as_long(rdi) -> rax
#   chunkpos_from_block(edi=wx, esi=wz) -> rax (floor >>4)
#   chunkpos_block_x(rdi) / chunkpos_block_z(rdi) -> eax (cx << 4)
#   chunkpos_region_x(rdi) / chunkpos_region_z(rdi) -> eax (cx >> 10)
#   chunkpos_region_local_x(rdi) / chunkpos_region_local_z(rdi) -> eax (cx & 1023)
#   chunkpos_step(edi=cx, esi=cz, edx=dir) -> rax neighbour chunk pos
#   chunkpos_distance_sqr(rdi=a, rsi=b) -> eax integer squared distance
# ---------------------------------------------------------------------------

.section .text

.global chunkpos_pack
.type chunkpos_pack, @function
chunkpos_pack:
    mov     eax, edi
    mov     ecx, esi
    shl     rcx, 32
    or      rax, rcx
    ret

.global chunkpos_x
.type chunkpos_x, @function
chunkpos_x:
    mov     eax, edi
    ret

.global chunkpos_z
.type chunkpos_z, @function
chunkpos_z:
    mov     rax, rdi
    shr     rax, 32
    ret

.global chunkpos_as_long
.type chunkpos_as_long, @function
chunkpos_as_long:
    mov     rax, rdi
    ret

.global chunkpos_offset
.type chunkpos_offset, @function
chunkpos_offset:
    mov     eax, edi
    add     eax, esi
    mov     ecx, edi
    shr     rcx, 32
    add     ecx, edx
    mov     edx, ecx
    mov     esi, edx
    mov     edi, eax
    jmp     chunkpos_pack

.global chunkpos_with_x
.type chunkpos_with_x, @function
chunkpos_with_x:
    mov     rax, rdi
    shr     rax, 32
    mov     ecx, esi
    shl     rcx, 32
    or      rax, rcx
    ret

.global chunkpos_with_z
.type chunkpos_with_z, @function
chunkpos_with_z:
    mov     eax, edi
    mov     ecx, esi
    shl     rcx, 32
    or      rax, rcx
    ret

.global chunkpos_from_block
.type chunkpos_from_block, @function
chunkpos_from_block:
    mov     eax, edi
    sar     eax, 4
    mov     ecx, esi
    sar     ecx, 4
    mov     edx, ecx
    mov     esi, edx
    mov     edi, eax
    jmp     chunkpos_pack

.global chunkpos_block_x
.type chunkpos_block_x, @function
chunkpos_block_x:
    mov     eax, edi
    shl     eax, 4
    ret

.global chunkpos_block_z
.type chunkpos_block_z, @function
chunkpos_block_z:
    mov     rax, rdi
    shr     rax, 32
    shl     eax, 4
    ret

.global chunkpos_region_x
.type chunkpos_region_x, @function
chunkpos_region_x:
    mov     eax, edi
    sar     eax, 10
    ret

.global chunkpos_region_z
.type chunkpos_region_z, @function
chunkpos_region_z:
    mov     rax, rdi
    shr     rax, 32
    sar     eax, 10
    ret

.global chunkpos_region_local_x
.type chunkpos_region_local_x, @function
chunkpos_region_local_x:
    mov     eax, edi
    and     eax, 1023
    ret

.global chunkpos_region_local_z
.type chunkpos_region_local_z, @function
chunkpos_region_local_z:
    mov     rax, rdi
    shr     rax, 32
    and     eax, 1023
    ret

.global chunkpos_step
.type chunkpos_step, @function
chunkpos_step:
    # edi=cx, esi=cz, edx=dir -> rax
    push    rbx
    push    r12
    push    r13
    mov     ebx, edi
    mov     r12d, esi
    mov     edi, edx
    call    dir_x
    add     ebx, eax
    mov     edi, edx                # edx clobbered by dir_x? dir_x doesn't touch edx
    call    dir_z
    add     r12d, eax
    mov     edi, ebx
    mov     esi, r12d
    call    chunkpos_pack
    pop     r13
    pop     r12
    pop     rbx
    ret

.global chunkpos_distance_sqr
.type chunkpos_distance_sqr, @function
chunkpos_distance_sqr:
    # rdi=a, rsi=b -> eax (int, fits 64k^2)
    mov     eax, edi
    sub     eax, esi
    imul    eax, eax
    mov     rcx, rdi
    shr     rcx, 32
    mov     rdx, rsi
    shr     rdx, 32
    sub     ecx, edx
    imul    ecx, ecx
    add     eax, ecx
    ret

.section .note.GNU-stack,"",@progbits
