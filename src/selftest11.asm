.intel_syntax noprefix
.section .bss
.align 16
rg: .zero 8
rg2: .zero 8
buf: .zero 262144
info: .zero 16
rec: .zero 8
grid: .zero 36
stk: .zero 32
stk2: .zero 32
fn: .zero 8
w: .zero 8
srv: .zero 8
out: .zero 512
p: .zero 8
inv: .zero 8
rd: .zero 8
sb: .zero 8
.section .rodata
.align 8
d1: .double 1.0
d2: .double 2.0
d3: .double 3.0
placeholder: .asciz "x"
pay: .ascii "HELLO"
zpay: .byte 0x78,0x9c,0xcb,0x48,0xcd,0xc9,0xc9,0x07,0x00,0x06,0x2c,0x02,0x15
s_pat1: .long 101,102,0,0,0,0,0,0,0
s_planks: .long 101,0,0,101,0,0,0,0,0
s_mir: .long 102,101,0,0,0,0,0,0,0
s_pick: .long 107,107,107,0,102,0,0,102,0
c_seed: .asciz "seed"
c_timeset: .asciz "time set day"
c_timeq: .asciz "time query daytime"
c_timeadd: .asciz "/time add 50"
c_grq: .asciz "gamerule doDaylightCycle"
c_grset: .asciz "gamerule doDaylightCycle false"
c_grget: .asciz "gamerule doDaylightCycle"
c_give: .asciz "give 1 101 10"
c_tp: .asciz "tp 1 1.5 70 2.5"
c_tpq: .asciz "time query daytime"
c_sbadd: .asciz "scoreboard objectives add kills dummy"
c_sbset: .asciz "scoreboard players set Steve kills 7"
c_sbget: .asciz "scoreboard players get Steve kills"
c_sb2: .asciz "scoreboard players add Steve kills 5"
c_wbget: .asciz "worldborder get"
c_wbset: .asciz "worldborder set 100"
c_say: .asciz "say hello world"
c_motd: .asciz "motd Welcome Home"
c_dmg: .asciz "damage 1 3"
c_stop: .asciz "stop"
c_bad: .asciz "nonesuch 1"
c_gm: .asciz "gamemode creative 1"
s_m_hello: .asciz "hello"
s_m_welcome: .asciz "Welcome Home"
s_n_rc: .asciz "recipe.count"
s_n_craft: .asciz "recipe.craft.count"
s_n_craftitem: .asciz "recipe.craft.item"
s_n_craftclear: .asciz "recipe.craft.cleared"
s_n_mir0: .asciz "recipe.mirror.no"
s_n_mir1: .asciz "recipe.mirror.yes"
s_n_pick: .asciz "recipe.pickaxe"
s_n_smelt: .asciz "furnace.smelt"
s_n_outitem: .asciz "furnace.out.item"
s_n_outcnt: .asciz "furnace.out.count"
s_n_fuel: .asciz "furnace.fuel.left"
s_n_reg_has: .asciz "region.has"
s_n_reg_get: .asciz "region.get.len"
s_n_reg_pay: .asciz "region.get.payload"
s_n_reg_info: .asciz "region.info.comp"
s_n_reg_bytes: .asciz "region.bytes"
s_n_reg2_has: .asciz "region.parsed.has"
s_n_reg2_get: .asciz "region.parsed.get"
s_n_reg2_pay: .asciz "region.parsed.payload"
s_n_zl: .asciz "region.zlib.len"
s_n_zl_pay: .asciz "region.zlib.payload"
s_n_rem: .asciz "region.remove"
s_n_rem2: .asciz "region.removed.has"
s_n_comp: .asciz "region.compact"
s_n_cmd_seed: .asciz "cmd.seed.status"
s_n_cmd_time: .asciz "cmd.time.set.day"
s_n_cmd_timeq: .asciz "cmd.time.query"
s_n_cmd_gr: .asciz "cmd.gamerule.set"
s_n_cmd_grq: .asciz "cmd.gamerule.get"
s_n_cmd_give: .asciz "cmd.give.invcount"
s_n_cmd_tp: .asciz "cmd.tp.x"
s_n_cmd_sb1: .asciz "cmd.sb.add"
s_n_cmd_sb2: .asciz "cmd.sb.get"
s_n_cmd_sb3: .asciz "cmd.sb.new"
s_n_cmd_wb: .asciz "cmd.wb.size"
s_n_cmd_motd: .asciz "cmd.motd"
s_n_cmd_dmg: .asciz "cmd.damage.health"
s_n_cmd_stop: .asciz "cmd.stop.running"
s_n_cmd_gm: .asciz "cmd.gamemode"
s_n_cmd_bad: .asciz "cmd.unknown"
.section .text
tcheck:
    push rbx
    mov rbx, rdx
    call rt_check_eq
    pop rbx
    ret

mark:
    ret

.global selftest11_main
.type selftest11_main, @function
selftest11_main:
    push rbx
    push rbp
    push r12
    push r13
    push r14
    push r15
    # region
    xor edi,edi
    xor esi,esi
    call region_create
    mov [rip+rg],rax
    mov rdi,rax
    mov esi,1
    mov edx,2
    lea rcx,[rip+pay]
    mov r8d,5
    mov r9d,3
    call region_set_chunk
    mov rdi,[rip+rg]
    mov esi,1
    mov edx,2
    call region_has_chunk
    mov rdi,rax
    mov esi,1
    lea rdx,[rip+s_n_reg_has]
    call tcheck
    mov rdi,[rip+rg]
    mov esi,1
    mov edx,2
    lea rcx,[rip+buf]
    mov r8d,64
    call region_get_chunk
    mov [rip+rd],rax
    mov rdi,rax
    mov esi,5
    lea rdx,[rip+s_n_reg_get]
    call tcheck
    lea rdi,[rip+buf]
    lea rsi,[rip+pay]
    mov edx,5
    call rt_memcmp
    mov rdi,rax
    xor esi,esi
    lea rdx,[rip+s_n_reg_pay]
    call tcheck
    mov rdi,[rip+rg]
    mov esi,1
    mov edx,2
    lea rcx,[rip+info]
    call region_chunk_info
    mov edi,dword ptr [rip+info]
    mov esi,3
    lea rdx,[rip+s_n_reg_info]
    call tcheck
    call mark
    # zlib chunk
    mov rdi,[rip+rg]
    mov esi,5
    mov edx,6
    lea rcx,[rip+zpay]
    mov r8d,13
    mov r9d,2
    call region_set_chunk
    mov rdi,[rip+rg]
    mov esi,5
    mov edx,6
    lea rcx,[rip+buf]
    mov r8d,64
    call region_get_chunk
    mov rdi,rax
    mov esi,5
    lea rdx,[rip+s_n_zl]
    call tcheck
    lea rdi,[rip+buf]
    lea rsi,[rip+s_m_hello]
    call rt_strcmp
    mov rdi,rax
    xor esi,esi
    lea rdx,[rip+s_n_zl_pay]
    call tcheck
    call mark
    # serialize and parse
    mov rdi,[rip+rg]
    lea rsi,[rip+buf]
    mov edx,262144
    call region_serialize
    mov [rip+rd],rax
    lea rdi,[rip+buf]
    mov rsi,rax
    call region_from_bytes
    mov [rip+rg2],rax
    mov rdi,rax
    mov esi,1
    mov edx,2
    call region_has_chunk
    mov rdi,rax
    mov esi,1
    lea rdx,[rip+s_n_reg2_has]
    call tcheck
    mov rdi,[rip+rg2]
    mov esi,1
    mov edx,2
    lea rcx,[rip+buf]
    mov r8d,64
    call region_get_chunk
    mov [rip+rd],rax
    mov rdi,rax
    mov esi,5
    lea rdx,[rip+s_n_reg2_get]
    call tcheck
    lea rdi,[rip+buf]
    lea rsi,[rip+pay]
    mov edx,5
    call rt_memcmp
    mov rdi,rax
    xor esi,esi
    lea rdx,[rip+s_n_reg2_pay]
    call tcheck
    call mark
    # remove after compact
    mov rdi,[rip+rg]
    mov esi,1
    mov edx,2
    call region_remove_chunk
    mov rdi,rax
    mov esi,1
    lea rdx,[rip+s_n_rem]
    call tcheck
    mov rdi,[rip+rg]
    mov esi,1
    mov edx,2
    call region_has_chunk
    mov rdi,rax
    xor esi,esi
    lea rdx,[rip+s_n_rem2]
    call tcheck
    mov rdi,[rip+rg]
    call region_compact
    mov rdi,rax
    mov esi,3
    lea rdx,[rip+s_n_comp]
    call tcheck
    call mark
    # recipes
    call recipe_registry_builtin
    mov [rip+rec],rax
    mov rdi,rax
    call recipe_count
    mov rdi,rax
    mov esi,15
    lea rdx,[rip+s_n_rc]
    call tcheck
    lea rdi,[rip+grid]
    xor esi,esi
    mov edx,36
    call rt_memset
    lea rax,[rip+grid]
    mov dword ptr [rax+0],101
    mov dword ptr [rax+12],101
    mov rdi,[rip+rec]
    lea rsi,[rip+grid]
    xor edx,edx
    lea rcx,[rip+stk]
    call recipe_craft_shaped
    mov rdi,rax
    mov esi,4
    lea rdx,[rip+s_n_craft]
    call tcheck
    mov edi,dword ptr [rip+stk]
    mov esi,102
    lea rdx,[rip+s_n_craftitem]
    call tcheck
    mov edi,dword ptr [rip+grid]
    xor esi,esi
    lea rdx,[rip+s_n_craftclear]
    call tcheck
    call mark
    # custom mirror recipe add
    lea rdi,[rip+stk2]
    mov esi,2
    mov edx,1
    lea rcx,[rip+s_pat1]
    mov r8d,200
    mov r9d,1
    call recipe_make_shaped
    mov rdi,[rip+rec]
    lea rsi,[rip+stk2]
    call recipe_add
    call mark
    # mirrored grid
    lea rdi,[rip+grid]
    xor esi,esi
    mov edx,36
    call rt_memset
    lea rax,[rip+grid]
    mov dword ptr [rax+0],102
    mov dword ptr [rax+4],101
    mov rdi,[rip+rec]
    lea rsi,[rip+grid]
    xor edx,edx
    call recipe_find_shaped
    mov rdi,rax
    mov esi,-1
    lea rdx,[rip+s_n_mir0]
    call tcheck
    mov rdi,[rip+rec]
    lea rsi,[rip+grid]
    mov edx,1
    call recipe_find_shaped
    test eax,eax
    setns al
    movzx edi,al
    mov esi,1
    lea rdx,[rip+s_n_mir1]
    call tcheck
    call mark
    # pick
    lea rdi,[rip+grid]
    xor esi,esi
    mov edx,36
    call rt_memset
    lea rax,[rip+grid]
    lea rcx,[rip+s_pick]
    xor esi,esi
.Lcp:
    mov edx,dword ptr [rcx+rsi*4]
    mov dword ptr [rax+rsi*4],edx
    inc esi
    cmp esi,9
    jb .Lcp
    mov rdi,[rip+rec]
    lea rsi,[rip+grid]
    xor edx,edx
    call recipe_find_shaped
    test eax,eax
    setns al
    movzx edi,al
    mov esi,1
    lea rdx,[rip+s_n_pick]
    call tcheck
    call mark
    # furnace
    mov rdi,[rip+rec]
    call furnace_create
    mov [rip+fn],rax
    mov rdi,rax
    mov esi,113
    mov edx,2
    mov ecx,1
    call furnace_insert_item
    mov rdi,[rip+fn]
    mov esi,109
    mov edx,2
    xor ecx,ecx
    call furnace_insert_item
    mov rdi,[rip+fn]
    mov esi,200
    call furnace_run_ticks
    mov rdi,rax
    mov esi,1
    lea rdx,[rip+s_n_smelt]
    call tcheck
    mov rdi,[rip+fn]
    call furnace_output
    mov edi,dword ptr [rax]
    mov esi,110
    lea rdx,[rip+s_n_outitem]
    call tcheck
    mov edi,dword ptr [rax+4]
    mov esi,1
    lea rdx,[rip+s_n_outcnt]
    call tcheck
    mov rdi,[rip+fn]
    call furnace_fuel
    mov edi,dword ptr [rax+4]
    mov esi,1
    lea rdx,[rip+s_n_fuel]
    call tcheck
    call mark
    # commands
    mov edi,12345
    call server_create
    mov [rip+srv],rax
    call mark
    mov rdi,rax
    movsd xmm0,qword ptr [rip+d1]
    movsd xmm1,qword ptr [rip+d2]
    movsd xmm2,qword ptr [rip+d3]
    call server_add_player
    mov dword ptr [rip+rd],eax
    call mark
    mov rdi,[rip+srv]
    mov esi,1
    lea rdx,[rip+c_seed]
    lea rcx,[rip+out]
    mov r8d,512
    call cmd_execute
    call mark
    mov edi,eax
    mov esi,1
    lea rdx,[rip+s_n_cmd_seed]
    call tcheck
    mov rdi,[rip+srv]
    mov esi,1
    lea rdx,[rip+c_timeset]
    lea rcx,[rip+out]
    mov r8d,512
    call cmd_execute
    call mark
    mov rdi,[rip+srv]
    call server_get_world
    mov [rip+w],rax
    mov rdi,rax
    call world_day_time
    mov rdi,rax
    mov esi,1000
    lea rdx,[rip+s_n_cmd_time]
    call tcheck
    mov rdi,[rip+srv]
    mov esi,1
    lea rdx,[rip+c_timeq]
    lea rcx,[rip+out]
    mov r8d,512
    call cmd_execute
    call mark
    mov rdi,[rip+srv]
    mov esi,1
    lea rdx,[rip+c_grset]
    lea rcx,[rip+out]
    mov r8d,512
    call cmd_execute
    call mark
    mov rdi,rax
    mov esi,1
    lea rdx,[rip+s_n_cmd_gr]
    call tcheck
    mov rdi,[rip+srv]
    call server_get_gamerules
    mov [rip+sb],rax
    mov rdi,[rip+srv]
    mov esi,1
    lea rdx,[rip+c_give]
    lea rcx,[rip+out]
    mov r8d,512
    call cmd_execute
    call mark
    mov rdi,[rip+srv]
    # server_get_player needs esi=0
    mov rdi,[rip+srv]
    mov esi,1
    call server_get_player
    mov [rip+p],rax
    mov rdi,rax
    call player_get_inventory
    mov [rip+inv],rax
    mov rdi,rax
    mov esi,101
    call inventory_count_item
    mov rdi,rax
    mov esi,10
    lea rdx,[rip+s_n_cmd_give]
    call tcheck
    mov rdi,[rip+srv]
    mov esi,1
    lea rdx,[rip+c_tp]
    lea rcx,[rip+out]
    mov r8d,512
    call cmd_execute
    call mark
    mov rdi,[rip+p]
    call player_get_x
    cvttsd2si rax,xmm0
    mov rdi,rax
    mov esi,1
    lea rdx,[rip+s_n_cmd_tp]
    call tcheck
    mov rdi,[rip+srv]
    mov esi,1
    lea rdx,[rip+c_sbadd]
    lea rcx,[rip+out]
    mov r8d,512
    call cmd_execute
    call mark
    mov edi,eax
    mov esi,1
    lea rdx,[rip+s_n_cmd_sb1]
    call tcheck
    mov rdi,[rip+srv]
    mov esi,1
    lea rdx,[rip+c_sbset]
    lea rcx,[rip+out]
    mov r8d,512
    call cmd_execute
    call mark
    mov rdi,[rip+srv]
    mov esi,1
    lea rdx,[rip+c_sb2]
    lea rcx,[rip+out]
    mov r8d,512
    call cmd_execute
    call mark
    mov rdi,[rip+srv]
    call server_get_scoreboard
    mov [rip+sb],rax
    mov rdi,[rip+srv]
    mov esi,1
    lea rdx,[rip+c_wbset]
    lea rcx,[rip+out]
    mov r8d,512
    call cmd_execute
    call mark
    mov rdi,[rip+srv]
    call server_get_border
    mov rdi,rax
    call wb_size
    cvttsd2si rax,xmm0
    mov rdi,rax
    mov esi,100
    lea rdx,[rip+s_n_cmd_wb]
    call tcheck
    mov rdi,[rip+srv]
    mov esi,1
    lea rdx,[rip+c_motd]
    lea rcx,[rip+out]
    mov r8d,512
    call cmd_execute
    call mark
    mov rdi,[rip+srv]
    call server_get_motd
    mov rdi,rax
    lea rsi,[rip+s_m_welcome]
    call rt_strcmp
    mov rdi,rax
    xor esi,esi
    lea rdx,[rip+s_n_cmd_motd]
    call tcheck
    mov rdi,[rip+srv]
    mov esi,1
    lea rdx,[rip+c_dmg]
    lea rcx,[rip+out]
    mov r8d,512
    call cmd_execute
    call mark
    mov rdi,[rip+p]
    call player_get_health
    mov rdi,rax
    mov esi,17
    lea rdx,[rip+s_n_cmd_dmg]
    call tcheck
    mov rdi,[rip+srv]
    mov esi,1
    lea rdx,[rip+c_stop]
    lea rcx,[rip+out]
    mov r8d,512
    call cmd_execute
    call mark
    mov rdi,[rip+srv]
    call server_is_running
    mov rdi,rax
    xor esi,esi
    lea rdx,[rip+s_n_cmd_stop]
    call tcheck
    mov rdi,[rip+srv]
    mov esi,1
    lea rdx,[rip+c_bad]
    lea rcx,[rip+out]
    mov r8d,512
    call cmd_execute
    call mark
    mov edi,eax
    xor esi,esi
    lea rdx,[rip+s_n_cmd_bad]
    call tcheck
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.section .rodata
nl: .asciz "\n"
offset_crit: .asciz "dummy"
.section .note.GNU-stack,"",@progbits
