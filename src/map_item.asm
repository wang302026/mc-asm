.intel_syntax noprefix

# ---------------------------------------------------------------------------
# map_item.asm — 地图物品元数据（地图 ID、缩放等级、锁定/追踪标记）
#
# 内存结构（16 字节）：
#   +0  map_id  dword >=0
#   +4  scale   dword 0..4
#   +8  flags   dword bit0=locked, bit1=tracking_position, bit2=unlimited_tracking
#   +12 reserved dword
#
# 线格式（24 字节）：
#   +0  magic dword = 'MAP1' = 0x3150414D
#   +4  map_id
#   +8  scale
#   +12 flags
#   +16 reserved qword
#
# API：
#   map_item_create()
#   map_item_set_id/get_id
#   map_item_set_scale(this, 0..4)/get_scale
#   map_item_scale_up(this) -> 1 成功 +1 / 0 已满或非法
#   map_item_set_locked / is_locked
#   map_item_set_tracking / is_tracking
#   map_item_set_unlimited / is_unlimited
#   copy/equals/clear/serialize/deserialize
# ---------------------------------------------------------------------------

.set MP_ID,    0
.set MP_SCALE, 4
.set MP_FLAGS, 8
.set MP_SIZE,  16
.set MP_WIRE,  24
.set MP_MAGIC, 0x3150414D
.set MP_LOCKED, 1
.set MP_TRACK,  2
.set MP_UNLIM,  4

.section .text

.global map_item_create
.type map_item_create, @function
map_item_create:
    sub     rsp, 8
    mov     edi, MP_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lmcr_ret
    mov     rdi, rax
    xor     esi, esi
    mov     edx, MP_SIZE
    call    rt_memset
.Lmcr_ret:
    add     rsp, 8
    ret

.global map_item_set_id
.type map_item_set_id, @function
map_item_set_id:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lmsi_ret
    test    esi, esi
    js      .Lmsi_ret
    mov     dword ptr [rdi + MP_ID], esi
    mov     eax, 1
.Lmsi_ret:
    ret

.global map_item_get_id
.type map_item_get_id, @function
map_item_get_id:
    test    rdi, rdi
    jz      .Lmgi_bad
    mov     eax, dword ptr [rdi + MP_ID]
    ret
.Lmgi_bad:
    mov     eax, -1
    ret

.global map_item_set_scale
.type map_item_set_scale, @function
map_item_set_scale:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lmss_ret
    cmp     esi, 4
    ja      .Lmss_ret
    mov     dword ptr [rdi + MP_SCALE], esi
    mov     eax, 1
.Lmss_ret:
    ret

.global map_item_get_scale
.type map_item_get_scale, @function
map_item_get_scale:
    test    rdi, rdi
    jz      .Lmgs_bad
    mov     eax, dword ptr [rdi + MP_SCALE]
    ret
.Lmgs_bad:
    mov     eax, -1
    ret

.global map_item_scale_up
.type map_item_scale_up, @function
map_item_scale_up:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lmsu_ret
    mov     ecx, dword ptr [rdi + MP_SCALE]
    cmp     ecx, 4
    jae     .Lmsu_ret
    inc     ecx
    mov     dword ptr [rdi + MP_SCALE], ecx
    mov     eax, 1
.Lmsu_ret:
    ret

# internal set/clear flag: rdi=obj, esi=value, edx=mask
.type map_item_flag, @function
map_item_flag:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lmf_ret
    cmp     esi, 1
    ja      .Lmf_ret
    mov     ecx, dword ptr [rdi + MP_FLAGS]
    mov     r8d, edx
    not     r8d
    and     ecx, r8d
    test    esi, esi
    jz      .Lmf_store
    or      ecx, edx
.Lmf_store:
    mov     dword ptr [rdi + MP_FLAGS], ecx
    mov     eax, 1
.Lmf_ret:
    ret

.global map_item_set_locked
.type map_item_set_locked, @function
map_item_set_locked:
    mov     edx, MP_LOCKED
    jmp     map_item_flag

.global map_item_is_locked
.type map_item_is_locked, @function
map_item_is_locked:
    test    rdi, rdi
    jz      .Lmil_no
    mov     eax, dword ptr [rdi + MP_FLAGS]
    and     eax, MP_LOCKED
    ret
.Lmil_no:
    xor     eax, eax
    ret

.global map_item_set_tracking
.type map_item_set_tracking, @function
map_item_set_tracking:
    mov     edx, MP_TRACK
    jmp     map_item_flag

.global map_item_is_tracking
.type map_item_is_tracking, @function
map_item_is_tracking:
    test    rdi, rdi
    jz      .Lmit_no
    mov     eax, dword ptr [rdi + MP_FLAGS]
    and     eax, MP_TRACK
    ret
.Lmit_no:
    xor     eax, eax
    ret

.global map_item_set_unlimited
.type map_item_set_unlimited, @function
map_item_set_unlimited:
    mov     edx, MP_UNLIM
    jmp     map_item_flag

.global map_item_is_unlimited
.type map_item_is_unlimited, @function
map_item_is_unlimited:
    test    rdi, rdi
    jz      .Lmiu_no
    mov     eax, dword ptr [rdi + MP_FLAGS]
    and     eax, MP_UNLIM
    ret
.Lmiu_no:
    xor     eax, eax
    ret

.global map_item_copy
.type map_item_copy, @function
map_item_copy:
    test    rdi, rdi
    jz      .Lmcp_bad
    test    rsi, rsi
    jz      .Lmcp_bad
    mov     eax, dword ptr [rsi + MP_ID]
    mov     dword ptr [rdi + MP_ID], eax
    mov     eax, dword ptr [rsi + MP_SCALE]
    mov     dword ptr [rdi + MP_SCALE], eax
    mov     eax, dword ptr [rsi + MP_FLAGS]
    mov     dword ptr [rdi + MP_FLAGS], eax
    mov     dword ptr [rdi + 12], 0
    mov     eax, 1
    ret
.Lmcp_bad:
    xor     eax, eax
    ret

.global map_item_equals
.type map_item_equals, @function
map_item_equals:
    cmp     rdi, rsi
    je      .Lmeq_yes
    test    rdi, rdi
    jz      .Lmeq_no
    test    rsi, rsi
    jz      .Lmeq_no
    mov     eax, dword ptr [rdi + MP_ID]
    cmp     eax, dword ptr [rsi + MP_ID]
    jne     .Lmeq_no
    mov     eax, dword ptr [rdi + MP_SCALE]
    cmp     eax, dword ptr [rsi + MP_SCALE]
    jne     .Lmeq_no
    mov     eax, dword ptr [rdi + MP_FLAGS]
    cmp     eax, dword ptr [rsi + MP_FLAGS]
    jne     .Lmeq_no
.Lmeq_yes:
    mov     eax, 1
    ret
.Lmeq_no:
    xor     eax, eax
    ret

.global map_item_clear
.type map_item_clear, @function
map_item_clear:
    test    rdi, rdi
    jz      .Lmcl_ret
    mov     qword ptr [rdi], 0
    mov     qword ptr [rdi + 8], 0
.Lmcl_ret:
    ret

.global map_item_serialize
.type map_item_serialize, @function
map_item_serialize:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lmser_ret
    test    rsi, rsi
    jz      .Lmser_ret
    cmp     edx, MP_WIRE
    jl      .Lmser_ret
    mov     ecx, dword ptr [rdi + MP_ID]
    test    ecx, ecx
    js      .Lmser_ret
    mov     r8d, dword ptr [rdi + MP_SCALE]
    cmp     r8d, 4
    ja      .Lmser_ret
    mov     r9d, dword ptr [rdi + MP_FLAGS]
    test    r9d, ~7
    jnz     .Lmser_ret
    mov     dword ptr [rsi + 0], MP_MAGIC
    mov     dword ptr [rsi + 4], ecx
    mov     dword ptr [rsi + 8], r8d
    mov     dword ptr [rsi + 12], r9d
    mov     qword ptr [rsi + 16], 0
    mov     eax, MP_WIRE
.Lmser_ret:
    ret

.global map_item_deserialize
.type map_item_deserialize, @function
map_item_deserialize:
    push    rbx
    push    r12
    push    r13
    xor     eax, eax
    test    rdi, rdi
    jz      .Lmd_ret
    cmp     esi, MP_WIRE
    jl      .Lmd_ret
    mov     rbx, rdi
    cmp     dword ptr [rbx + 0], MP_MAGIC
    jne     .Lmd_no
    mov     r12d, dword ptr [rbx + 4]
    test    r12d, r12d
    js      .Lmd_no
    mov     r13d, dword ptr [rbx + 8]
    cmp     r13d, 4
    ja      .Lmd_no
    mov     ecx, dword ptr [rbx + 12]
    test    ecx, ~7
    jnz     .Lmd_no
    call    map_item_create
    test    rax, rax
    jz      .Lmd_ret
    mov     dword ptr [rax + MP_ID], r12d
    mov     dword ptr [rax + MP_SCALE], r13d
    mov     ecx, dword ptr [rbx + 12]
    mov     dword ptr [rax + MP_FLAGS], ecx
    jmp     .Lmd_ret
.Lmd_no:
    xor     eax, eax
.Lmd_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
