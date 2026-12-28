.intel_syntax noprefix

# Slice 21 self-test: edit_box + frame_stats

.section .bss
.align 16
t21b_world: .skip 8
t21b_box:   .skip 24

.section .rodata
.align 4
t21b_bx0: .long 1, 60, 1, 3, 61, 2
t21b_bxempty: .long 5, 60, 5, 4, 60, 4

n21b_vol:       .asciz "edit_box.volume.12"
n21b_vol_null:  .asciz "edit_box.volume.null.-1"
n21b_vol_empty: .asciz "edit_box.volume.empty.0"
n21b_fill:      .asciz "edit_box.fill.count12"
n21b_fill_null: .asciz "edit_box.fill.null_world.-1"
n21b_fill_bnull:.asciz "edit_box.fill.null_box.-1"
n21b_count12:   .asciz "edit_box.count.stone12"
n21b_count0:    .asciz "edit_box.count.other0"
n21b_countnull: .asciz "edit_box.count.null_world.-1"
n21b_repl12:    .asciz "edit_box.replace.12"
n21b_repl_old0: .asciz "edit_box.replace.old0"
n21b_repl_new12:.asciz "edit_box.replace.new12"
n21b_repl_null: .asciz "edit_box.replace.null_box.-1"
n21b_empty_fill:.asciz "edit_box.fill.empty_box.0"

n21b_rst_def:   .asciz "fs.reset.default64"
n21b_rst_64:    .asciz "fs.reset.64"
n21b_rst_big:   .asciz "fs.reset.clamp64"
n21b_rst_neg:   .asciz "fs.reset.negative64"
n21b_cnt0:      .asciz "fs.count.initial0"
n21b_last0:     .asciz "fs.last.initial0"
n21b_avg0:      .asciz "fs.average.empty0"
n21b_fps0:      .asciz "fs.fps.empty0"
n21b_max0:      .asciz "fs.max.empty0"
n21b_min0:      .asciz "fs.min.empty0"
n21b_tot0:      .asciz "fs.total.empty0"
n21b_rec1:      .asciz "fs.record.returns1"
n21b_last100:   .asciz "fs.last.100"
n21b_avg100:    .asciz "fs.average.100"
n21b_max100:    .asciz "fs.max.100"
n21b_min100:    .asciz "fs.min.100"
n21b_fps100:    .asciz "fs.fps_milli.10e9"
n21b_tot1:      .asciz "fs.total.frames1"
n21b_rec2:      .asciz "fs.record.returns2"
n21b_last300:   .asciz "fs.last.300"
n21b_avg200:    .asciz "fs.average.200"
n21b_max300:    .asciz "fs.max.300"
n21b_min100b:   .asciz "fs.min.100b"
n21b_fps200:    .asciz "fs.fps_milli.5e9"
n21b_recneg:    .asciz "fs.record.negative.-1"
n21b_wrap_rst:  .asciz "fs.reset.3"
n21b_wrap_rec4: .asciz "fs.record.4th.returns4"
n21b_wrap_cnt3: .asciz "fs.wrap.count3"
n21b_wrap_avg30:.asciz "fs.wrap.average30"
n21b_wrap_max40:.asciz "fs.wrap.max40"
n21b_wrap_min20:.asciz "fs.wrap.min20"
n21b_wrap_last40:.asciz "fs.wrap.last40"
n21b_wrap_total4:.asciz "fs.wrap.total_frames4"

.section .text
.macro C21B reg, val, lbl
    mov     rdi, \reg
    mov     rsi, \val
    lea     rdx, [rip + \lbl]
    call    rt_check_eq
.endm

.global selftest21b_main
.type selftest21b_main, @function
selftest21b_main:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 16

    mov     edi, 2023
    call    world_create
    mov     qword ptr [rip + t21b_world], rax
    mov     rdi, rax
    xor     esi, esi
    xor     edx, edx
    call    world_get_or_create_chunk

    # copy box descriptor into bss
    lea     rdi, [rip + t21b_box]
    lea     rsi, [rip + t21b_bx0]
    mov     edx, 24
    call    rt_memcpy
    lea     rdi, [rip + t21b_box]
    call    edit_box_volume
    C21B    rax, 12, n21b_vol
    xor     edi, edi
    call    edit_box_volume
    mov     rdi, rax
    mov     rsi, -1
    lea     rdx, [rip + n21b_vol_null]
    call    rt_check_eq
    lea     rdi, [rip + t21b_box]
    lea     rsi, [rip + t21b_bxempty]
    mov     edx, 24
    call    rt_memcpy
    lea     rdi, [rip + t21b_box]
    call    edit_box_volume
    C21B    rax, 0, n21b_vol_empty
    lea     rdi, [rip + t21b_box]
    lea     rsi, [rip + t21b_bx0]
    mov     edx, 24
    call    rt_memcpy

    # fill stone
    mov     rdi, qword ptr [rip + t21b_world]
    lea     rsi, [rip + t21b_box]
    mov     edx, 1
    call    edit_fill_box
    C21B    rax, 12, n21b_fill
    xor     edi, edi
    lea     rsi, [rip + t21b_box]
    mov     edx, 1
    call    edit_fill_box
    mov     rdi, rax
    mov     rsi, -1
    lea     rdx, [rip + n21b_fill_null]
    call    rt_check_eq
    mov     rdi, qword ptr [rip + t21b_world]
    xor     esi, esi
    mov     edx, 1
    call    edit_fill_box
    mov     rdi, rax
    mov     rsi, -1
    lea     rdx, [rip + n21b_fill_bnull]
    call    rt_check_eq

    mov     rdi, qword ptr [rip + t21b_world]
    lea     rsi, [rip + t21b_box]
    mov     edx, 1
    call    edit_count_box
    C21B    rax, 12, n21b_count12
    mov     rdi, qword ptr [rip + t21b_world]
    lea     rsi, [rip + t21b_box]
    mov     edx, 2
    call    edit_count_box
    C21B    rax, 0, n21b_count0
    xor     edi, edi
    lea     rsi, [rip + t21b_box]
    mov     edx, 1
    call    edit_count_box
    mov     rdi, rax
    mov     rsi, -1
    lea     rdx, [rip + n21b_countnull]
    call    rt_check_eq

    # replace stone -> grass_block(6)
    mov     rdi, qword ptr [rip + t21b_world]
    lea     rsi, [rip + t21b_box]
    mov     edx, 1
    mov     ecx, 6
    call    edit_replace_box
    C21B    rax, 12, n21b_repl12
    mov     rdi, qword ptr [rip + t21b_world]
    lea     rsi, [rip + t21b_box]
    mov     edx, 1
    call    edit_count_box
    C21B    rax, 0, n21b_repl_old0
    mov     rdi, qword ptr [rip + t21b_world]
    lea     rsi, [rip + t21b_box]
    mov     edx, 6
    call    edit_count_box
    C21B    rax, 12, n21b_repl_new12
    mov     rdi, qword ptr [rip + t21b_world]
    xor     esi, esi
    mov     edx, 1
    mov     ecx, 2
    call    edit_replace_box
    mov     rdi, rax
    mov     rsi, -1
    lea     rdx, [rip + n21b_repl_null]
    call    rt_check_eq
    # empty box fill 0
    lea     rdi, [rip + t21b_box]
    lea     rsi, [rip + t21b_bxempty]
    mov     edx, 24
    call    rt_memcpy
    mov     rdi, qword ptr [rip + t21b_world]
    lea     rsi, [rip + t21b_box]
    mov     edx, 1
    call    edit_fill_box
    C21B    rax, 0, n21b_empty_fill

    # ---------------- frame_stats ----------------
    xor     edi, edi
    call    fs_reset
    C21B    rax, 64, n21b_rst_def
    call    fs_count
    C21B    rax, 0, n21b_cnt0
    call    fs_last
    C21B    rax, 0, n21b_last0
    call    fs_average
    C21B    rax, 0, n21b_avg0
    call    fs_fps_milli
    C21B    rax, 0, n21b_fps0
    call    fs_max_sample
    C21B    rax, 0, n21b_max0
    call    fs_min_sample
    C21B    rax, 0, n21b_min0
    call    fs_total_frames
    C21B    rax, 0, n21b_tot0
    mov     edi, 64
    call    fs_reset
    C21B    rax, 64, n21b_rst_64
    mov     edi, 100
    call    fs_reset
    C21B    rax, 64, n21b_rst_big
    mov     rdi, -5
    call    fs_reset
    C21B    rax, 64, n21b_rst_neg

    mov     edi, 100
    call    fs_record
    C21B    rax, 1, n21b_rec1
    call    fs_last
    C21B    rax, 100, n21b_last100
    call    fs_average
    C21B    rax, 100, n21b_avg100
    call    fs_max_sample
    C21B    rax, 100, n21b_max100
    call    fs_min_sample
    C21B    rax, 100, n21b_min100
    call    fs_fps_milli
    mov     rdi, rax
    mov     rsi, 10000000000
    lea     rdx, [rip + n21b_fps100]
    call    rt_check_eq
    call    fs_total_frames
    C21B    rax, 1, n21b_tot1

    mov     edi, 300
    call    fs_record
    C21B    rax, 2, n21b_rec2
    call    fs_last
    C21B    rax, 300, n21b_last300
    call    fs_average
    C21B    rax, 200, n21b_avg200
    call    fs_max_sample
    C21B    rax, 300, n21b_max300
    call    fs_min_sample
    C21B    rax, 100, n21b_min100b
    call    fs_fps_milli
    mov     rdi, rax
    mov     rsi, 5000000000
    lea     rdx, [rip + n21b_fps200]
    call    rt_check_eq
    mov     rdi, -1
    call    fs_record
    mov     rdi, rax
    mov     rsi, -1
    lea     rdx, [rip + n21b_recneg]
    call    rt_check_eq

    # ring wrap cap=3: 10,20,30,40 -> retained 20,30,40
    mov     edi, 3
    call    fs_reset
    C21B    rax, 3, n21b_wrap_rst
    mov     edi, 10
    call    fs_record
    mov     edi, 20
    call    fs_record
    mov     edi, 30
    call    fs_record
    mov     edi, 40
    call    fs_record
    C21B    rax, 4, n21b_wrap_rec4
    call    fs_count
    C21B    rax, 3, n21b_wrap_cnt3
    call    fs_average
    C21B    rax, 30, n21b_wrap_avg30
    call    fs_max_sample
    C21B    rax, 40, n21b_wrap_max40
    call    fs_min_sample
    C21B    rax, 20, n21b_wrap_min20
    call    fs_last
    C21B    rax, 40, n21b_wrap_last40
    call    fs_total_frames
    C21B    rax, 4, n21b_wrap_total4

    add     rsp, 16
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
