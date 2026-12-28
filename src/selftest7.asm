.intel_syntax noprefix

.include "src/testdata7.inc"

.section .rodata
# --- names ---
nm7_leg0_int: .asciz "random.legacy(0).nextInt[6]"
nm7_leg0_long: .asciz "random.legacy(0).nextLong[3]"
nm7_leg0_b100: .asciz "random.legacy(0).nextInt(100)[8]"
nm7_leg0_b16: .asciz "random.legacy(0).nextInt(16)[6]"
nm7_leg0_float: .asciz "random.legacy(0).nextFloat[3]"
nm7_leg0_double: .asciz "random.legacy(0).nextDouble[3]"
nm7_leg0_bool: .asciz "random.legacy(0).nextBoolean[8]"
nm7_leg123_int: .asciz "random.legacy(123456789).nextInt[4]"
nm7_leg123_b1000: .asciz "random.legacy(123456789).nextInt(1000)[6]"
nm7_leg123_long: .asciz "random.legacy(123456789).nextLong[2]"
nm7_leg_fork: .asciz "random.legacy.fork.nextInt[2]"
nm7_leg_pos_at: .asciz "random.legacy.positional.at(1,2,3)[3]"
nm7_leg_pos_hash: .asciz "random.legacy.positional.fromHash[2]"
nm7_leg_setseed: .asciz "random.legacy.setSeed(42)"
nm7_leg_fromseed: .asciz "random.legacy.positional.fromSeed"
nm7_staff: .asciz "random.stafford13.mix[4]"
nm7_leg_invalid: .asciz "random.legacy.invalid.next(0)=0"
nm7_leg_b0: .asciz "random.legacy.nextInt(0)=0"
nm7_xor_badbits: .asciz "random.xoroshiro.nextBits(65)=0"
nm7_xor0_long: .asciz "random.xoroshiro(0).nextLong[5]"
nm7_xor0_int: .asciz "random.xoroshiro(0).nextInt[5]"
nm7_xor0_b1000: .asciz "random.xoroshiro(0).nextInt(1000)[8]"
nm7_xor0_float: .asciz "random.xoroshiro(0).nextFloat[3]"
nm7_xor0_double: .asciz "random.xoroshiro(0).nextDouble[3]"
nm7_xor0_bool: .asciz "random.xoroshiro(0).nextBoolean[8]"
nm7_xor12_long: .asciz "random.xoroshiro.raw(1,2).nextLong[4]"
nm7_xorzero_long: .asciz "random.xoroshiro.raw(0,0).fallback[2]"
nm7_xor_setseed: .asciz "random.xoroshiro.setSeed(0)[3]"
nm7_xor_pos_at: .asciz "random.xoroshiro.positional.at[2]"
nm7_xor_bits64: .asciz "random.xoroshiro.nextBits(64)==nextLong"
nm7_xor_bits1: .asciz "random.xoroshiro.nextBits(1)==nextLong>>63"
nm7_xor_bits0: .asciz "random.xoroshiro.nextBits(0)=0"
nm7_xor_create: .asciz "random.xoroshiro.create.nonnull"
nm7_leg_create: .asciz "random.legacy.create.nonnull"

# --- datalayer names ---
nm7_dl_def: .asciz "dl.create(0).homogeneous/empty"
nm7_dl_get0: .asciz "dl.homog.get(0)=0"
nm7_dl_set0: .asciz "dl.set(0,7)=1"
nm7_dl_hom0: .asciz "dl.afterSet.homogeneous=0"
nm7_dl_empty0: .asciz "dl.afterSet.empty=0"
nm7_dl_get0b: .asciz "dl.get(0)=7"
nm7_dl_get1b: .asciz "dl.get(1)=0"
nm7_dl_set1: .asciz "dl.set(1,15)=1"
nm7_dl_get1c: .asciz "dl.get(1)=15"
nm7_dl_get0c: .asciz "dl.get(0) still 7"
nm7_dl_set4095: .asciz "dl.set(4095,9)=1"
nm7_dl_get4095: .asciz "dl.get(4095)=9"
nm7_dl_oob: .asciz "dl.get(4096)=-1"
nm7_dl_oobset: .asciz "dl.set(4096)=0"
nm7_dl_xyz0: .asciz "dl.xyz.default(1,2,3)=3"
nm7_dl_xyzset: .asciz "dl.xyz.set(1,2,3,14)=1"
nm7_dl_xyzget: .asciz "dl.xyz.get(1,2,3)=14"
nm7_dl_index: .asciz "dl.xyz.index561=14"
nm7_dl_badx: .asciz "dl.xyz.get.x16=-1"
nm7_dl_badset: .asciz "dl.xyz.set.x16=0"
nm7_dl_badrd: .asciz "dl.get(NULL)=-1"
nm7_dl_badwr: .asciz "dl.set(NULL)=0"
nm7_dl_fill: .asciz "dl.fill(5)=1"
nm7_dl_fillhom: .asciz "dl.afterFill.homogeneous=1"
nm7_dl_fillwith: .asciz "dl.afterFill.filled_with(5)=1"
nm7_dl_fillempty: .asciz "dl.afterFill.empty=0"
nm7_dl_fillget: .asciz "dl.afterFill.get(777)=5"
nm7_dl_getdata: .asciz "dl.get_data.alloc"
nm7_dl_gdbyte: .asciz "dl.get_data.byte0=0x55"
nm7_dl_setlow: .asciz "dl.get_data.set(0,2)=1"
nm7_dl_byte52: .asciz "dl.get_data.byte0=0x52"
nm7_dl_gethigh: .asciz "dl.get_data.get(1)=5"
nm7_dl_pack3: .asciz "dl.pack_byte(3)=0x33"
nm7_dl_pack15: .asciz "dl.pack_byte(15)=0xFF"
nm7_dl_packneg: .asciz "dl.pack_byte(-1)=0xFF"
nm7_dl_frombytes: .asciz "dl.from_bytes.nonnull"
nm7_dl_fb0: .asciz "dl.from_bytes.get(0)=0xB"
nm7_dl_fb1: .asciz "dl.from_bytes.get(1)=0xA"
nm7_dl_fbhom: .asciz "dl.from_bytes.homogeneous=0"
nm7_dl_copyhom: .asciz "dl.copy.homog.filled_with(7)"
nm7_dl_copydata: .asciz "dl.copy.data.get(0)=0xB"
nm7_dl_copyiso: .asciz "dl.copy.mutation.isolated"
nm7_dl_nullraw: .asciz "dl.get_data(NULL)=0"
nm7_dl_copynull: .asciz "dl.copy(NULL)=0"
nm7_dl_fillzero: .asciz "dl.fill(0).empty=1"
nm7_dl_fillraw0: .asciz "dl.fill(0).raw_ptr=0"
nm7_dl_nullish: .asciz "dl.is_homogeneous(NULL)=0"

# --- heightmap names ---
nm7_hm_longs: .asciz "heightmap.raw_longs=37"
nm7_hm_new: .asciz "heightmap.create.nonnull"
nm7_hm_miny: .asciz "heightmap.min_y=-64"
nm7_hm_type: .asciz "heightmap.type=4"
nm7_hm_fa0: .asciz "heightmap(empty,0).firstAvail=-64"
nm7_hm_ht0: .asciz "heightmap(empty,0).highestTaken=-65"
nm7_hm_idx0: .asciz "heightmap.get_index(0)=-64"
nm7_hm_corner: .asciz "heightmap(15,15)=-64"
nm7_hm_badx: .asciz "heightmap.get.x16=-1"
nm7_hm_badidx: .asciz "heightmap.get_index(256)=-1"
nm7_hm_set: .asciz "heightmap.set(3,5,100)=1"
nm7_hm_get: .asciz "heightmap.get(3,5)=100"
nm7_hm_ht99: .asciz "heightmap.highestTaken(3,5)=99"
nm7_hm_idx83: .asciz "heightmap.get_index(83)=100"
nm7_hm_raw83: .asciz "heightmap.raw[83]=164"
nm7_hm_setoob: .asciz "heightmap.set(448)=0"
nm7_hm_setoob2: .asciz "heightmap.set(-65)=0"
nm7_hm_m0: .asciz "heightmap.min_y=0"
nm7_hm_m0_0: .asciz "heightmap(0).fa(0,0)=0"
nm7_hm_m0_ht: .asciz "heightmap(0).highest(0,0)=-1"
nm7_hm_m0_set1: .asciz "heightmap(0).set(1)=1"
nm7_hm_m0_get1: .asciz "heightmap(0).get=1"
nm7_hm_m0_set511: .asciz "heightmap(0).set(511)=1"
nm7_hm_m0_get511: .asciz "heightmap(0).get=511"
nm7_hm_m0_set512: .asciz "heightmap(0).set(512)=0"
nm7_grid_new: .asciz "heightmap.grid.create"
nm7_pred1: .asciz "heightmap.pred(2)=1"
nm7_pred0: .asciz "heightmap.pred(3)=0"
nm7_pred00: .asciz "heightmap.pred(0)=0"
nm7_hm_prime: .asciz "heightmap.prime.ok=1"
nm7_hm_prime_col: .asciz "heightmap.prime(2,4)=21"
nm7_hm_prime_ht: .asciz "heightmap.prime.highest(2,4)=20"
nm7_hm_prime_other: .asciz "heightmap.prime(0,0)=-64"
nm7_hm_setodd: .asciz "heightmap.setodd(3,100,4)"
nm7_hm_upd1: .asciz "heightmap.updateColumn(2,4)=1"
nm7_hm_upd1get: .asciz "heightmap.afterOdd.firstAvail=21"
nm7_hm_seteven: .asciz "heightmap.seteven(4,50,4)"
nm7_hm_upd2: .asciz "heightmap.updateColumn2=1"
nm7_hm_upd2get: .asciz "heightmap.afterEven.firstAvail=51"
nm7_hm_updnull: .asciz "heightmap.updateColumn(nullPred)=1"
nm7_hm_updnullget: .asciz "heightmap.afterNullPred.firstAvail=101"
nm7_hm_prime_null: .asciz "heightmap.prime(nullPred)=1"
nm7_hm_prime_nullget: .asciz "heightmap.prime.nullPred(2,4)=101"
nm7_hm_empty_prime: .asciz "heightmap.empty.prime=1"
nm7_hm_empty_prime_get: .asciz "heightmap.empty.prime(7,7)=-64"
nm7_hm_type_rt: .asciz "heightmap.type.name/id roundtrip[6]"
nm7_hm_type_bad: .asciz "heightmap.type_id.unknown=-1"
nm7_hm_type_usage: .asciz "heightmap.type.usage[6]"
nm7_hm_type_send: .asciz "heightmap.type.sendToClient[6]"
nm7_hm_type_keep: .asciz "heightmap.type.keepAfterWorldgen[6]"
nm7_hm_type_badusage: .asciz "heightmap.type.usage(6)=-1"
nm7_hm_raw_null: .asciz "heightmap.get_raw(NULL)=0"
nm7_hm_miny_null: .asciz "heightmap.get_min_y(NULL)=0"
nm7_hm_usage_null: .asciz "heightmap.type_name(6).ok=0"
nm7_hm_upd_badgrid: .asciz "heightmap.updateColumn(NULLgrid)=0"

# type expectations
hm7_names:
    .quad hm7_n0, hm7_n1, hm7_n2, hm7_n3, hm7_n4, hm7_n5
hm7_n0: .ascii "WORLD_SURFACE_WG"
hm7_n0e:
hm7_n1: .ascii "WORLD_SURFACE"
hm7_n1e:
hm7_n2: .ascii "OCEAN_FLOOR_WG"
hm7_n2e:
hm7_n3: .ascii "OCEAN_FLOOR"
hm7_n3e:
hm7_n4: .ascii "MOTION_BLOCKING"
hm7_n4e:
hm7_n5: .ascii "MOTION_BLOCKING_NO_LEAVES"
hm7_n5e:
hm7_nlens: .long hm7_n0e-hm7_n0, hm7_n1e-hm7_n1, hm7_n2e-hm7_n2, hm7_n3e-hm7_n3, hm7_n4e-hm7_n4, hm7_n5e-hm7_n5
hm7_usage: .long 0, 2, 0, 1, 2, 2
hm7_send:  .long 0, 1, 0, 0, 1, 1
hm7_keep:  .long 0, 1, 0, 1, 1, 1
hm7_unknown_name: .ascii "FOO_BAR"
hm7_xorbufbytes: .byte 0xAB, 0xCD, 0xEF

.section .bss
.align 16
st7_dlbytes: .zero 2048
st7_tmp: .zero 16

.section .text

# predicate for heightmap tests: state non-zero and even -> 1
st7_pred_even:
    xor     eax, eax
    test    edi, edi
    jz      .Lp7_ret
    test    edi, 1
    jnz     .Lp7_ret
    mov     eax, 1
.Lp7_ret:
    ret

.global selftest7_main
.type selftest7_main, @function
selftest7_main:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15

# ============================ LEGACY RANDOM ============================
    xor     edi, edi
    call    legacy_random_create
    mov     r12, rax
    test    r12, r12
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm7_leg_create]
    call    rt_check_eq

    # nextInt array (6) — fresh state seed 0
    xor     edi, edi
    call    legacy_random_create
    mov     r13, rax
    xor     ebx, ebx
.L7_l0i_loop:
    cmp     ebx, 6
    jae     .L7_l0i_done
    mov     rdi, r13
    call    legacy_random_next_int
    mov     edi, eax
    lea     rax, [rip + td7_leg0_int]
    mov     esi, dword ptr [rax + rbx * 4]
    lea     rdx, [rip + nm7_leg0_int]
    call    rt_check_eq
    inc     ebx
    jmp     .L7_l0i_loop
.L7_l0i_done:
    # nextLong (3)
    xor     edi, edi
    call    legacy_random_create
    mov     r13, rax
    xor     ebx, ebx
.L7_l0l_loop:
    cmp     ebx, 3
    jae     .L7_l0l_done
    mov     rdi, r13
    call    legacy_random_next_long
    mov     rdi, rax
    lea     rax, [rip + td7_leg0_long]
    mov     rsi, qword ptr [rax + rbx * 8]
    lea     rdx, [rip + nm7_leg0_long]
    call    rt_check_eq
    inc     ebx
    jmp     .L7_l0l_loop
.L7_l0l_done:
    # nextInt(100) (8)
    xor     edi, edi
    call    legacy_random_create
    mov     r13, rax
    xor     ebx, ebx
.L7_l0b100_loop:
    cmp     ebx, 8
    jae     .L7_l0b100_done
    mov     rdi, r13
    mov     esi, 100
    call    legacy_random_next_int_bound
    mov     edi, eax
    lea     rax, [rip + td7_leg0_b100]
    mov     esi, dword ptr [rax + rbx * 4]
    lea     rdx, [rip + nm7_leg0_b100]
    call    rt_check_eq
    inc     ebx
    jmp     .L7_l0b100_loop
.L7_l0b100_done:
    # nextInt(16) (6)
    xor     edi, edi
    call    legacy_random_create
    mov     r13, rax
    xor     ebx, ebx
.L7_l0b16_loop:
    cmp     ebx, 6
    jae     .L7_l0b16_done
    mov     rdi, r13
    mov     esi, 16
    call    legacy_random_next_int_bound
    mov     edi, eax
    lea     rax, [rip + td7_leg0_b16]
    mov     esi, dword ptr [rax + rbx * 4]
    lea     rdx, [rip + nm7_leg0_b16]
    call    rt_check_eq
    inc     ebx
    jmp     .L7_l0b16_loop
.L7_l0b16_done:
    # nextFloat bits (3)
    xor     edi, edi
    call    legacy_random_create
    mov     r13, rax
    xor     ebx, ebx
.L7_l0f_loop:
    cmp     ebx, 3
    jae     .L7_l0f_done
    mov     rdi, r13
    call    legacy_random_next_float
    movd    eax, xmm0
    mov     edi, eax
    lea     rax, [rip + td7_leg0_float]
    mov     esi, dword ptr [rax + rbx * 4]
    lea     rdx, [rip + nm7_leg0_float]
    call    rt_check_eq
    inc     ebx
    jmp     .L7_l0f_loop
.L7_l0f_done:
    # nextDouble bits (3)
    xor     edi, edi
    call    legacy_random_create
    mov     r13, rax
    xor     ebx, ebx
.L7_l0d_loop:
    cmp     ebx, 3
    jae     .L7_l0d_done
    mov     rdi, r13
    call    legacy_random_next_double
    movq    rax, xmm0
    mov     rdi, rax
    lea     rax, [rip + td7_leg0_double]
    mov     rsi, qword ptr [rax + rbx * 8]
    lea     rdx, [rip + nm7_leg0_double]
    call    rt_check_eq
    inc     ebx
    jmp     .L7_l0d_loop
.L7_l0d_done:
    # nextBoolean (8)
    xor     edi, edi
    call    legacy_random_create
    mov     r13, rax
    xor     ebx, ebx
.L7_l0bo_loop:
    cmp     ebx, 8
    jae     .L7_l0bo_done
    mov     rdi, r13
    call    legacy_random_next_boolean
    mov     edi, eax
    lea     rax, [rip + td7_leg0_bool]
    mov     esi, dword ptr [rax + rbx * 4]
    lea     rdx, [rip + nm7_leg0_bool]
    call    rt_check_eq
    inc     ebx
    jmp     .L7_l0bo_loop
.L7_l0bo_done:

    # seed 123456789
    mov     edi, 123456789
    call    legacy_random_create
    mov     r13, rax
    xor     ebx, ebx
.L7_l123i_loop:
    cmp     ebx, 4
    jae     .L7_l123i_done
    mov     rdi, r13
    call    legacy_random_next_int
    mov     edi, eax
    lea     rax, [rip + td7_leg123_int]
    mov     esi, dword ptr [rax + rbx * 4]
    lea     rdx, [rip + nm7_leg123_int]
    call    rt_check_eq
    inc     ebx
    jmp     .L7_l123i_loop
.L7_l123i_done:
    xor     edi, edi
    # fresh state for bound
    push    r13
    mov     edi, 123456789
    call    legacy_random_create
    mov     r13, rax
    pop     rax
    xor     ebx, ebx
.L7_l123b_loop:
    cmp     ebx, 6
    jae     .L7_l123b_done
    mov     rdi, r13
    mov     esi, 1000
    call    legacy_random_next_int_bound
    mov     edi, eax
    lea     rax, [rip + td7_leg123_b1000]
    mov     esi, dword ptr [rax + rbx * 4]
    lea     rdx, [rip + nm7_leg123_b1000]
    call    rt_check_eq
    inc     ebx
    jmp     .L7_l123b_loop
.L7_l123b_done:
    mov     edi, 123456789
    call    legacy_random_create
    mov     r13, rax
    xor     ebx, ebx
.L7_l123l_loop:
    cmp     ebx, 2
    jae     .L7_l123l_done
    mov     rdi, r13
    call    legacy_random_next_long
    mov     rdi, rax
    lea     rax, [rip + td7_leg123_long]
    mov     rsi, qword ptr [rax + rbx * 8]
    lea     rdx, [rip + nm7_leg123_long]
    call    rt_check_eq
    inc     ebx
    jmp     .L7_l123l_loop
.L7_l123l_done:

    # fork from seed 0 → nextInt twice
    xor     edi, edi
    call    legacy_random_create
    mov     rdi, rax
    call    legacy_random_fork
    mov     r13, rax
    xor     ebx, ebx
.L7_fork_loop:
    cmp     ebx, 2
    jae     .L7_fork_done
    mov     rdi, r13
    call    legacy_random_next_int
    mov     edi, eax
    lea     rax, [rip + td7_leg0_fork_int]
    mov     esi, dword ptr [rax + rbx * 4]
    lea     rdx, [rip + nm7_leg_fork]
    call    rt_check_eq
    inc     ebx
    jmp     .L7_fork_loop
.L7_fork_done:

    # setSeed(42) matches fresh Legacy(42): generate from both interleaved
    xor     edi, edi
    call    legacy_random_create
    mov     r13, rax
    mov     rdi, r13
    mov     esi, 42
    call    legacy_random_set_seed
    mov     edi, 42
    call    legacy_random_create
    mov     r14, rax
    xor     ebx, ebx
.L7_setseed_loop:
    cmp     ebx, 4
    jae     .L7_setseed_done
    mov     rdi, r13
    call    legacy_random_next_int
    mov     r15d, eax
    mov     rdi, r14
    call    legacy_random_next_int
    mov     edi, r15d
    mov     esi, eax
    lea     rdx, [rip + nm7_leg_setseed]
    call    rt_check_eq
    inc     ebx
    jmp     .L7_setseed_loop
.L7_setseed_done:

    # positional.at(42, x=1,y=2,z=3)
    mov     edi, 42
    mov     esi, 1
    mov     edx, 2
    mov     ecx, 3
    call    legacy_positional_at
    mov     r13, rax
    xor     ebx, ebx
.L7_posat_loop:
    cmp     ebx, 3
    jae     .L7_posat_done
    mov     rdi, r13
    call    legacy_random_next_int
    mov     edi, eax
    lea     rax, [rip + td7_leg_pos_at_int]
    mov     esi, dword ptr [rax + rbx * 4]
    lea     rdx, [rip + nm7_leg_pos_at]
    call    rt_check_eq
    inc     ebx
    jmp     .L7_posat_loop
.L7_posat_done:

    # positional.from_hash(7, "minecraft:stone", 15)
    mov     edi, 7
    lea     rsi, [rip + .L7_stone]
    mov     edx, 15
    call    legacy_positional_from_hash
    mov     r13, rax
    xor     ebx, ebx
.L7_poshash_loop:
    cmp     ebx, 2
    jae     .L7_poshash_done
    mov     rdi, r13
    call    legacy_random_next_int
    mov     edi, eax
    lea     rax, [rip + td7_leg_pos_hash_int]
    mov     esi, dword ptr [rax + rbx * 4]
    lea     rdx, [rip + nm7_leg_pos_hash]
    call    rt_check_eq
    inc     ebx
    jmp     .L7_poshash_loop
.L7_poshash_done:

    # positional.from_seed(ignored, 123456789) matches fresh Legacy(123456789)
    mov     edi, 999
    mov     esi, 123456789
    call    legacy_positional_from_seed
    mov     r13, rax
    mov     edi, 123456789
    call    legacy_random_create
    mov     r14, rax
    xor     ebx, ebx
.L7_fromseed_loop:
    cmp     ebx, 3
    jae     .L7_fromseed_done
    mov     rdi, r13
    call    legacy_random_next_int
    mov     r15d, eax
    mov     rdi, r14
    call    legacy_random_next_int
    mov     edi, r15d
    mov     esi, eax
    lea     rdx, [rip + nm7_leg_fromseed]
    call    rt_check_eq
    inc     ebx
    jmp     .L7_fromseed_loop
.L7_fromseed_done:

    # invalid bits / bound
    xor     edi, edi
    call    legacy_random_create
    mov     r13, rax
    mov     rdi, r13
    xor     esi, esi
    call    legacy_random_next
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm7_leg_invalid]
    call    rt_check_eq
    mov     rdi, r13
    xor     esi, esi
    call    legacy_random_next_int_bound
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm7_leg_b0]
    call    rt_check_eq

# ============================ XOROSHIRO ============================
    xor     edi, edi
    call    xoroshiro_create
    mov     r13, rax
    test    r13, r13
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm7_xor_create]
    call    rt_check_eq

    xor     edi, edi
    call    xoroshiro_create
    mov     r13, rax
    xor     ebx, ebx
.L7_x0l_loop:
    cmp     ebx, 5
    jae     .L7_x0l_done
    mov     rdi, r13
    call    xoroshiro_next_long
    mov     rdi, rax
    lea     rax, [rip + td7_xor0_long]
    mov     rsi, qword ptr [rax + rbx * 8]
    lea     rdx, [rip + nm7_xor0_long]
    call    rt_check_eq
    inc     ebx
    jmp     .L7_x0l_loop
.L7_x0l_done:

    xor     edi, edi
    call    xoroshiro_create
    mov     r13, rax
    xor     ebx, ebx
.L7_x0i_loop:
    cmp     ebx, 5
    jae     .L7_x0i_done
    mov     rdi, r13
    call    xoroshiro_next_int
    mov     edi, eax
    lea     rax, [rip + td7_xor0_int]
    mov     esi, dword ptr [rax + rbx * 4]
    lea     rdx, [rip + nm7_xor0_int]
    call    rt_check_eq
    inc     ebx
    jmp     .L7_x0i_loop
.L7_x0i_done:

    xor     edi, edi
    call    xoroshiro_create
    mov     r13, rax
    xor     ebx, ebx
.L7_x0b_loop:
    cmp     ebx, 8
    jae     .L7_x0b_done
    mov     rdi, r13
    mov     esi, 1000
    call    xoroshiro_next_int_bound
    mov     edi, eax
    lea     rax, [rip + td7_xor0_b1000]
    mov     esi, dword ptr [rax + rbx * 4]
    lea     rdx, [rip + nm7_xor0_b1000]
    call    rt_check_eq
    inc     ebx
    jmp     .L7_x0b_loop
.L7_x0b_done:

    xor     edi, edi
    call    xoroshiro_create
    mov     r13, rax
    xor     ebx, ebx
.L7_x0f_loop:
    cmp     ebx, 3
    jae     .L7_x0f_done
    mov     rdi, r13
    call    xoroshiro_next_float
    movd    eax, xmm0
    mov     edi, eax
    lea     rax, [rip + td7_xor0_float]
    mov     esi, dword ptr [rax + rbx * 4]
    lea     rdx, [rip + nm7_xor0_float]
    call    rt_check_eq
    inc     ebx
    jmp     .L7_x0f_loop
.L7_x0f_done:

    xor     edi, edi
    call    xoroshiro_create
    mov     r13, rax
    xor     ebx, ebx
.L7_x0d_loop:
    cmp     ebx, 3
    jae     .L7_x0d_done
    mov     rdi, r13
    call    xoroshiro_next_double
    movq    rax, xmm0
    mov     rdi, rax
    lea     rax, [rip + td7_xor0_double]
    mov     rsi, qword ptr [rax + rbx * 8]
    lea     rdx, [rip + nm7_xor0_double]
    call    rt_check_eq
    inc     ebx
    jmp     .L7_x0d_loop
.L7_x0d_done:

    xor     edi, edi
    call    xoroshiro_create
    mov     r13, rax
    xor     ebx, ebx
.L7_x0bo_loop:
    cmp     ebx, 8
    jae     .L7_x0bo_done
    mov     rdi, r13
    call    xoroshiro_next_boolean
    mov     edi, eax
    lea     rax, [rip + td7_xor0_bool]
    mov     esi, dword ptr [rax + rbx * 4]
    lea     rdx, [rip + nm7_xor0_bool]
    call    rt_check_eq
    inc     ebx
    jmp     .L7_x0bo_loop
.L7_x0bo_done:

    # raw(1,2)
    mov     edi, 1
    mov     esi, 2
    call    xoroshiro_create_raw
    mov     r13, rax
    xor     ebx, ebx
.L7_x12_loop:
    cmp     ebx, 4
    jae     .L7_x12_done
    mov     rdi, r13
    call    xoroshiro_next_long
    mov     rdi, rax
    lea     rax, [rip + td7_xor12_long]
    mov     rsi, qword ptr [rax + rbx * 8]
    lea     rdx, [rip + nm7_xor12_long]
    call    rt_check_eq
    inc     ebx
    jmp     .L7_x12_loop
.L7_x12_done:

    # raw(0,0) fallback
    xor     edi, edi
    xor     esi, esi
    call    xoroshiro_create_raw
    mov     r13, rax
    xor     ebx, ebx
.L7_xzero_loop:
    cmp     ebx, 2
    jae     .L7_xzero_done
    mov     rdi, r13
    call    xoroshiro_next_long
    mov     rdi, rax
    lea     rax, [rip + td7_xorzero_long]
    mov     rsi, qword ptr [rax + rbx * 8]
    lea     rdx, [rip + nm7_xorzero_long]
    call    rt_check_eq
    inc     ebx
    jmp     .L7_xzero_loop
.L7_xzero_done:

    # setSeed(0) on raw(1,2)
    mov     edi, 1
    mov     esi, 2
    call    xoroshiro_create_raw
    mov     r13, rax
    mov     rdi, r13
    xor     esi, esi
    call    xoroshiro_set_seed
    xor     ebx, ebx
.L7_xset_loop:
    cmp     ebx, 3
    jae     .L7_xset_done
    mov     rdi, r13
    call    xoroshiro_next_long
    mov     rdi, rax
    lea     rax, [rip + td7_xor_seed0_long]
    mov     rsi, qword ptr [rax + rbx * 8]
    lea     rdx, [rip + nm7_xor_setseed]
    call    rt_check_eq
    inc     ebx
    jmp     .L7_xset_loop
.L7_xset_done:

    # positional_at
    mov     rdi, 0x123456789ABCDEF0
    mov     rsi, 0x0FEDCBA987654321
    mov     edx, 1
    mov     ecx, 2
    mov     r8d, 3
    call    xoroshiro_positional_at
    mov     r13, rax
    xor     ebx, ebx
.L7_xpos_loop:
    cmp     ebx, 2
    jae     .L7_xpos_done
    mov     rdi, r13
    call    xoroshiro_next_long
    mov     rdi, rax
    lea     rax, [rip + td7_xor_pos_at_long]
    mov     rsi, qword ptr [rax + rbx * 8]
    lea     rdx, [rip + nm7_xor_pos_at]
    call    rt_check_eq
    inc     ebx
    jmp     .L7_xpos_loop
.L7_xpos_done:

    # nextBits(64)/(1)/(0)/(65)
    xor     edi, edi
    call    xoroshiro_create
    mov     r13, rax
    mov     rdi, r13
    mov     esi, 64
    call    xoroshiro_next_bits
    mov     r12, rax
    xor     edi, edi
    call    xoroshiro_create
    mov     rdi, rax
    call    xoroshiro_next_long
    mov     rdi, r12
    mov     rsi, rax
    lea     rdx, [rip + nm7_xor_bits64]
    call    rt_check_eq
    xor     edi, edi
    call    xoroshiro_create
    mov     r13, rax
    mov     rdi, r13
    mov     esi, 1
    call    xoroshiro_next_bits
    mov     r12, rax
    xor     edi, edi
    call    xoroshiro_create
    mov     rdi, rax
    call    xoroshiro_next_long
    shr     rax, 63
    mov     rdi, r12
    mov     rsi, rax
    lea     rdx, [rip + nm7_xor_bits1]
    call    rt_check_eq
    xor     edi, edi
    call    xoroshiro_create
    mov     rdi, rax
    xor     esi, esi
    call    xoroshiro_next_bits
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm7_xor_bits0]
    call    rt_check_eq
    xor     edi, edi
    call    xoroshiro_create
    mov     rdi, rax
    mov     esi, 65
    call    xoroshiro_next_bits
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm7_xor_badbits]
    call    rt_check_eq

    # stafford13 mix
    xor     ebx, ebx
.L7_staff_loop:
    cmp     ebx, 4
    jae     .L7_staff_done
    lea     rax, [rip + .L7_staff_inputs]
    mov     rdi, qword ptr [rax + rbx * 8]
    call    stafford13_mix
    mov     rdi, rax
    lea     rax, [rip + td7_staff]
    mov     rsi, qword ptr [rax + rbx * 8]
    lea     rdx, [rip + nm7_staff]
    call    rt_check_eq
    inc     ebx
    jmp     .L7_staff_loop
.L7_staff_done:

# ============================ DATALAYER ============================
    xor     edi, edi
    call    data_layer_create
    mov     r12, rax
    mov     rdi, r12
    call    data_layer_is_homogeneous
    mov     r13d, eax
    mov     rdi, r12
    call    data_layer_is_empty
    and     eax, r13d
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm7_dl_def]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    call    data_layer_get
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm7_dl_get0]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    mov     edx, 7
    call    data_layer_set
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm7_dl_set0]
    call    rt_check_eq
    mov     rdi, r12
    call    data_layer_is_homogeneous
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm7_dl_hom0]
    call    rt_check_eq
    mov     rdi, r12
    call    data_layer_is_empty
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm7_dl_empty0]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    call    data_layer_get
    mov     edi, eax
    mov     esi, 7
    lea     rdx, [rip + nm7_dl_get0b]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 1
    call    data_layer_get
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm7_dl_get1b]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 1
    mov     edx, 15
    call    data_layer_set
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm7_dl_set1]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 1
    call    data_layer_get
    mov     edi, eax
    mov     esi, 15
    lea     rdx, [rip + nm7_dl_get1c]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    call    data_layer_get
    mov     edi, eax
    mov     esi, 7
    lea     rdx, [rip + nm7_dl_get0c]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 4095
    mov     edx, 9
    call    data_layer_set
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm7_dl_set4095]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 4095
    call    data_layer_get
    mov     edi, eax
    mov     esi, 9
    lea     rdx, [rip + nm7_dl_get4095]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 4096
    call    data_layer_get
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + nm7_dl_oob]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 4096
    mov     edx, 1
    call    data_layer_set
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm7_dl_oobset]
    call    rt_check_eq

    # xyz mapping with default 3
    mov     edi, 3
    call    data_layer_create
    mov     r12, rax
    mov     rdi, r12
    mov     esi, 1
    mov     edx, 2
    mov     ecx, 3
    call    data_layer_get_xyz
    mov     edi, eax
    mov     esi, 3
    lea     rdx, [rip + nm7_dl_xyz0]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 1
    mov     edx, 2
    mov     ecx, 3
    mov     r8d, 14
    call    data_layer_set_xyz
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm7_dl_xyzset]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 1
    mov     edx, 2
    mov     ecx, 3
    call    data_layer_get_xyz
    mov     edi, eax
    mov     esi, 14
    lea     rdx, [rip + nm7_dl_xyzget]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 561
    call    data_layer_get
    mov     edi, eax
    mov     esi, 14
    lea     rdx, [rip + nm7_dl_index]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 16
    xor     edx, edx
    xor     ecx, ecx
    call    data_layer_get_xyz
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + nm7_dl_badx]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 16
    xor     edx, edx
    xor     ecx, ecx
    mov     r8d, 1
    call    data_layer_set_xyz
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm7_dl_badset]
    call    rt_check_eq
    xor     edi, edi
    xor     esi, esi
    call    data_layer_get
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + nm7_dl_badrd]
    call    rt_check_eq
    xor     edi, edi
    xor     esi, esi
    xor     edx, edx
    call    data_layer_set
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm7_dl_badwr]
    call    rt_check_eq
    xor     edi, edi
    call    data_layer_is_homogeneous
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm7_dl_nullish]
    call    rt_check_eq

    # fill(5)
    mov     rdi, r12
    mov     esi, 5
    call    data_layer_fill
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm7_dl_fill]
    call    rt_check_eq
    mov     rdi, r12
    call    data_layer_is_homogeneous
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm7_dl_fillhom]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 5
    call    data_layer_is_filled_with
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm7_dl_fillwith]
    call    rt_check_eq
    mov     rdi, r12
    call    data_layer_is_empty
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm7_dl_fillempty]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 777
    call    data_layer_get
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + nm7_dl_fillget]
    call    rt_check_eq
    mov     rdi, r12
    call    data_layer_get_data
    mov     r13, rax
    test    rax, rax
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm7_dl_getdata]
    call    rt_check_eq
    movzx   edi, byte ptr [r13]
    mov     esi, 0x55
    lea     rdx, [rip + nm7_dl_gdbyte]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    mov     edx, 2
    call    data_layer_set
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm7_dl_setlow]
    call    rt_check_eq
    movzx   edi, byte ptr [r13]
    mov     esi, 0x52
    lea     rdx, [rip + nm7_dl_byte52]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 1
    call    data_layer_get
    mov     edi, eax
    mov     esi, 5
    lea     rdx, [rip + nm7_dl_gethigh]
    call    rt_check_eq

    mov     edi, 3
    call    data_layer_pack_byte
    mov     edi, eax
    mov     esi, 0x33
    lea     rdx, [rip + nm7_dl_pack3]
    call    rt_check_eq
    mov     edi, 15
    call    data_layer_pack_byte
    mov     edi, eax
    mov     esi, 0xFF
    lea     rdx, [rip + nm7_dl_pack15]
    call    rt_check_eq
    mov     edi, -1
    call    data_layer_pack_byte
    mov     edi, eax
    mov     esi, 0xFF
    lea     rdx, [rip + nm7_dl_packneg]
    call    rt_check_eq

    # from bytes
    lea     rdi, [rip + st7_dlbytes]
    mov     esi, 2048
    xor     ecx, ecx
    # zero buffer first via rt_memset
    push    rdi
    mov     rdi, rdi
    xor     esi, esi
    mov     edx, 2048
    call    rt_memset
    pop     rdi
    lea     rax, [rip + st7_dlbytes]
    mov     byte ptr [rax], 0xAB
    lea     rdi, [rip + st7_dlbytes]
    call    data_layer_from_bytes
    mov     r13, rax
    test    r13, r13
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm7_dl_frombytes]
    call    rt_check_eq
    mov     rdi, r13
    xor     esi, esi
    call    data_layer_get
    mov     edi, eax
    mov     esi, 0xB
    lea     rdx, [rip + nm7_dl_fb0]
    call    rt_check_eq
    mov     rdi, r13
    mov     esi, 1
    call    data_layer_get
    mov     edi, eax
    mov     esi, 0xA
    lea     rdx, [rip + nm7_dl_fb1]
    call    rt_check_eq
    mov     rdi, r13
    call    data_layer_is_homogeneous
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm7_dl_fbhom]
    call    rt_check_eq
    # copy data layer
    mov     rdi, r13
    call    data_layer_copy
    mov     r14, rax
    mov     rdi, r14
    xor     esi, esi
    call    data_layer_get
    mov     edi, eax
    mov     esi, 0xB
    lea     rdx, [rip + nm7_dl_copydata]
    call    rt_check_eq
    mov     rdi, r14
    xor     esi, esi
    mov     edx, 1
    call    data_layer_set
    mov     rdi, r13
    xor     esi, esi
    call    data_layer_get
    mov     edi, eax
    mov     esi, 0xB
    lea     rdx, [rip + nm7_dl_copyiso]
    call    rt_check_eq
    # copy homogeneous default 7
    mov     edi, 7
    call    data_layer_create
    mov     rdi, rax
    call    data_layer_copy
    mov     rdi, rax
    mov     esi, 7
    call    data_layer_is_filled_with
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm7_dl_copyhom]
    call    rt_check_eq
    # fill zero / raw reset
    mov     rdi, r12
    xor     esi, esi
    call    data_layer_fill
    mov     rdi, r12
    call    data_layer_is_empty
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm7_dl_fillzero]
    call    rt_check_eq
    mov     rdi, r12
    call    data_layer_raw_ptr
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm7_dl_fillraw0]
    call    rt_check_eq
    xor     edi, edi
    call    data_layer_get_data
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm7_dl_nullraw]
    call    rt_check_eq
    xor     edi, edi
    call    data_layer_copy
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm7_dl_copynull]
    call    rt_check_eq

# ============================ HEIGHTMAP ============================
    call    heightmap_raw_longs
    mov     edi, eax
    mov     esi, 37
    lea     rdx, [rip + nm7_hm_longs]
    call    rt_check_eq

    mov     edi, -64
    mov     esi, 4
    call    heightmap_create_type
    mov     r12, rax
    test    r12, r12
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm7_hm_new]
    call    rt_check_eq
    mov     rdi, r12
    call    heightmap_get_min_y
    mov     edi, eax
    mov     esi, -64
    lea     rdx, [rip + nm7_hm_miny]
    call    rt_check_eq
    mov     rdi, r12
    call    heightmap_get_type
    mov     edi, eax
    mov     esi, 4
    lea     rdx, [rip + nm7_hm_type]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    xor     edx, edx
    call    heightmap_get_first_available
    mov     edi, eax
    mov     esi, -64
    lea     rdx, [rip + nm7_hm_fa0]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    xor     edx, edx
    call    heightmap_get_highest_taken
    mov     edi, eax
    mov     esi, -65
    lea     rdx, [rip + nm7_hm_ht0]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    call    heightmap_get_index
    mov     edi, eax
    mov     esi, -64
    lea     rdx, [rip + nm7_hm_idx0]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 15
    mov     edx, 15
    call    heightmap_get_first_available
    mov     edi, eax
    mov     esi, -64
    lea     rdx, [rip + nm7_hm_corner]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 16
    xor     edx, edx
    call    heightmap_get_first_available
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + nm7_hm_badx]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 256
    call    heightmap_get_index
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + nm7_hm_badidx]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 3
    mov     edx, 5
    mov     ecx, 100
    call    heightmap_set_first_available
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm7_hm_set]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 3
    mov     edx, 5
    call    heightmap_get_first_available
    mov     edi, eax
    mov     esi, 100
    lea     rdx, [rip + nm7_hm_get]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 3
    mov     edx, 5
    call    heightmap_get_highest_taken
    mov     edi, eax
    mov     esi, 99
    lea     rdx, [rip + nm7_hm_ht99]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 83
    call    heightmap_get_index
    mov     edi, eax
    mov     esi, 100
    lea     rdx, [rip + nm7_hm_idx83]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 9
    mov     edx, 256
    mov     ecx, 83
    call    simple_bit_storage_get
    mov     rdi, rax
    mov     esi, 164
    lea     rdx, [rip + nm7_hm_raw83]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 3
    mov     edx, 5
    mov     ecx, 448
    call    heightmap_set_first_available
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm7_hm_setoob]
    call    rt_check_eq
    mov     rdi, r12
    mov     esi, 3
    mov     edx, 5
    mov     ecx, -65
    call    heightmap_set_first_available
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm7_hm_setoob2]
    call    rt_check_eq

    # minY = 0
    xor     edi, edi
    call    heightmap_create
    mov     r12, rax
    mov     rdi, r12
    call    heightmap_get_min_y
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm7_hm_m0]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    xor     edx, edx
    call    heightmap_get_first_available
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm7_hm_m0_0]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    xor     edx, edx
    call    heightmap_get_highest_taken
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + nm7_hm_m0_ht]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 1
    call    heightmap_set_first_available
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm7_hm_m0_set1]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    xor     edx, edx
    call    heightmap_get_first_available
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm7_hm_m0_get1]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 511
    call    heightmap_set_first_available
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm7_hm_m0_set511]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    xor     edx, edx
    call    heightmap_get_first_available
    mov     edi, eax
    mov     esi, 511
    lea     rdx, [rip + nm7_hm_m0_get511]
    call    rt_check_eq
    mov     rdi, r12
    xor     esi, esi
    xor     edx, edx
    mov     ecx, 512
    call    heightmap_set_first_available
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm7_hm_m0_set512]
    call    rt_check_eq

    # grid-based prime/update
    call    chunk_grid_create
    mov     r13, rax
    test    r13, r13
    setne   al
    movzx   edi, al
    mov     esi, 1
    lea     rdx, [rip + nm7_grid_new]
    call    rt_check_eq
    mov     edi, 2
    call    st7_pred_even
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm7_pred1]
    call    rt_check_eq
    mov     edi, 3
    call    st7_pred_even
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm7_pred0]
    call    rt_check_eq
    xor     edi, edi
    call    st7_pred_even
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm7_pred00]
    call    rt_check_eq
    # blocks: state 1 at (2,10,4), state 2 at (2,20,4)
    mov     rdi, r13
    mov     esi, 2
    mov     edx, 10
    mov     ecx, 4
    mov     r8d, 1
    call    chunk_grid_set_block
    mov     rdi, r13
    mov     esi, 2
    mov     edx, 20
    mov     ecx, 4
    mov     r8d, 2
    call    chunk_grid_set_block
    # heightmap minY -64
    mov     edi, -64
    call    heightmap_create
    mov     r14, rax
    mov     rdi, r14
    mov     rsi, r13
    lea     rdx, [rip + st7_pred_even]
    call    heightmap_prime_from_grid
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm7_hm_prime]
    call    rt_check_eq
    mov     rdi, r14
    mov     esi, 2
    mov     edx, 4
    call    heightmap_get_first_available
    mov     edi, eax
    mov     esi, 21
    lea     rdx, [rip + nm7_hm_prime_col]
    call    rt_check_eq
    mov     rdi, r14
    mov     esi, 2
    mov     edx, 4
    call    heightmap_get_highest_taken
    mov     edi, eax
    mov     esi, 20
    lea     rdx, [rip + nm7_hm_prime_ht]
    call    rt_check_eq
    mov     rdi, r14
    xor     esi, esi
    xor     edx, edx
    call    heightmap_get_first_available
    mov     edi, eax
    mov     esi, -64
    lea     rdx, [rip + nm7_hm_prime_other]
    call    rt_check_eq
    # add odd block state 3 at y=100 and update: predicate ignores it
    mov     rdi, r13
    mov     esi, 2
    mov     edx, 100
    mov     ecx, 4
    mov     r8d, 3
    call    chunk_grid_set_block
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm7_hm_setodd]
    call    rt_check_eq
    mov     rdi, r14
    mov     rsi, r13
    mov     edx, 2
    mov     ecx, 4
    lea     r8, [rip + st7_pred_even]
    call    heightmap_update_column
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm7_hm_upd1]
    call    rt_check_eq
    mov     rdi, r14
    mov     esi, 2
    mov     edx, 4
    call    heightmap_get_first_available
    mov     edi, eax
    mov     esi, 21
    lea     rdx, [rip + nm7_hm_upd1get]
    call    rt_check_eq
    # even state 4 at y=50 → becomes top matching 51
    mov     rdi, r13
    mov     esi, 2
    mov     edx, 50
    mov     ecx, 4
    mov     r8d, 4
    call    chunk_grid_set_block
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm7_hm_seteven]
    call    rt_check_eq
    mov     rdi, r14
    mov     rsi, r13
    mov     edx, 2
    mov     ecx, 4
    lea     r8, [rip + st7_pred_even]
    call    heightmap_update_column
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm7_hm_upd2]
    call    rt_check_eq
    mov     rdi, r14
    mov     esi, 2
    mov     edx, 4
    call    heightmap_get_first_available
    mov     edi, eax
    mov     esi, 51
    lea     rdx, [rip + nm7_hm_upd2get]
    call    rt_check_eq
    # null predicate: topmost non-air = y100 => 101
    mov     rdi, r14
    mov     rsi, r13
    mov     edx, 2
    mov     ecx, 4
    xor     r8d, r8d
    call    heightmap_update_column
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm7_hm_updnull]
    call    rt_check_eq
    mov     rdi, r14
    mov     esi, 2
    mov     edx, 4
    call    heightmap_get_first_available
    mov     edi, eax
    mov     esi, 101
    lea     rdx, [rip + nm7_hm_updnullget]
    call    rt_check_eq
    # prime with null predicate all columns
    mov     rdi, r14
    mov     rsi, r13
    xor     edx, edx
    call    heightmap_prime_from_grid
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm7_hm_prime_null]
    call    rt_check_eq
    mov     rdi, r14
    mov     esi, 2
    mov     edx, 4
    call    heightmap_get_first_available
    mov     edi, eax
    mov     esi, 101
    lea     rdx, [rip + nm7_hm_prime_nullget]
    call    rt_check_eq
    # empty grid prime even predicate → all -64
    mov     edi, -64
    call    heightmap_create
    mov     r15, rax
    mov     rdi, r15
    mov     rsi, r13
    lea     rdx, [rip + st7_pred_even]
    call    heightmap_prime_from_grid
    mov     edi, eax
    mov     esi, 1
    lea     rdx, [rip + nm7_hm_empty_prime]
    call    rt_check_eq
    mov     rdi, r15
    mov     esi, 7
    mov     edx, 7
    call    heightmap_get_first_available
    mov     edi, eax
    mov     esi, -64
    lea     rdx, [rip + nm7_hm_empty_prime_get]
    call    rt_check_eq

    # heightmap types
    xor     ebx, ebx
.L7_ht_loop:
    cmp     ebx, 6
    jae     .L7_ht_done
    mov     edi, ebx
    call    heightmap_type_name
    # rax=ptr rdx=len rcx=ok
    test    rcx, rcx
    jz      .L7_ht_fail
    # compare pointer to expected string
    lea     r8, [rip + hm7_names]
    mov     r8, qword ptr [r8 + rbx * 8]
    mov     rsi, r8
    mov     rdi, rax
    lea     r8, [rip + hm7_nlens]
    mov     edx, dword ptr [r8 + rbx * 4]
    push    rax
    push    rdx
    call    rt_memcmp
    pop     rdx
    pop     rdi
    mov     esi, eax
    xor     edi, edi                # dummy actual=0 expected? We want memcmp==0 -> pass actual 0 expected 0; rearrange
    # redo properly: rt_check_eq(actual=memcmp, expected=0)
    mov     rdi, rsi
    xor     esi, esi
    lea     rdx, [rip + nm7_hm_type_rt]
    call    rt_check_eq
    jmp     .L7_ht_id
.L7_ht_fail:
    mov     edi, 1
    xor     esi, esi
    lea     rdx, [rip + nm7_hm_type_rt]
    call    rt_check_eq
.L7_ht_id:
    mov     edi, ebx
    call    heightmap_type_name
    mov     rdi, rax
    mov     rsi, rdx
    call    heightmap_type_id
    mov     edi, eax
    mov     esi, ebx
    lea     rdx, [rip + nm7_hm_type_rt]
    call    rt_check_eq
    # usage
    mov     edi, ebx
    call    heightmap_type_usage
    mov     edi, eax
    lea     rax, [rip + hm7_usage]
    mov     esi, dword ptr [rax + rbx * 4]
    lea     rdx, [rip + nm7_hm_type_usage]
    call    rt_check_eq
    mov     edi, ebx
    call    heightmap_type_send_to_client
    mov     edi, eax
    lea     rax, [rip + hm7_send]
    mov     esi, dword ptr [rax + rbx * 4]
    lea     rdx, [rip + nm7_hm_type_send]
    call    rt_check_eq
    mov     edi, ebx
    call    heightmap_type_keep_after_worldgen
    mov     edi, eax
    lea     rax, [rip + hm7_keep]
    mov     esi, dword ptr [rax + rbx * 4]
    lea     rdx, [rip + nm7_hm_type_keep]
    call    rt_check_eq
    inc     ebx
    jmp     .L7_ht_loop
.L7_ht_done:
    lea     rdi, [rip + hm7_unknown_name]
    mov     esi, 7
    call    heightmap_type_id
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + nm7_hm_type_bad]
    call    rt_check_eq
    mov     edi, 6
    call    heightmap_type_usage
    mov     edi, eax
    mov     esi, -1
    lea     rdx, [rip + nm7_hm_type_badusage]
    call    rt_check_eq
    mov     edi, 6
    call    heightmap_type_name
    mov     rdi, rcx
    xor     esi, esi
    lea     rdx, [rip + nm7_hm_usage_null]
    call    rt_check_eq
    xor     edi, edi
    call    heightmap_get_raw
    mov     rdi, rax
    xor     esi, esi
    lea     rdx, [rip + nm7_hm_raw_null]
    call    rt_check_eq
    xor     edi, edi
    call    heightmap_get_min_y
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm7_hm_miny_null]
    call    rt_check_eq
    mov     rdi, r14
    xor     esi, esi
    xor     edx, edx
    xor     ecx, ecx
    lea     r8, [rip + st7_pred_even]
    call    heightmap_update_column
    mov     edi, eax
    xor     esi, esi
    lea     rdx, [rip + nm7_hm_upd_badgrid]
    call    rt_check_eq

    lea     rdi, [rip + st7_ok]
    call    rt_print_cstr
    lea     rdi, [rip + st7_ok2]
    call    rt_print_cstr
    lea     rdi, [rip + st7_ok3]
    call    rt_print_cstr

    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .rodata
.L7_stone: .ascii "minecraft:stone"
.L7_staff_inputs: .quad 0, 1, 0x0123456789ABCDEF, 0xFFFFFFFFFFFFFFFF
st7_ok: .asciz "random/random+random ......... OK (Legacy LCG, Xoroshiro128++, Stafford13, factories)\n"
st7_ok2: .asciz "datalayer .................... OK (nibble layer, xyz, fill, copy, raw)\n"
st7_ok3: .asciz "heightmap .................... OK (9-bit 256-column, prime/update, 6 types)\n"

.section .note.GNU-stack,"",@progbits
