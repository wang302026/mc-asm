.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 15 - Weather state machine (clear / rain / thunder + lightning)
#
# Weather struct (64 bytes):
#   +0  type dword          0 clear, 1 rain, 2 thunder
#   +4  intensity dword     0 or 1000 (protocol rain level scale)
#   +8  ticksRemaining
#   +12 duration
#   +16 lightningTimer      ticks until next lightning strike (thunder only)
#   +20 rainTicks           total ticks spent raining/thundering
#   +24 thunderTicks        total ticks spent thundering
#   +28 seed dword
#   +32 rngState dword      xorshift32 (never zero)
#   +36 lightningStrikes
#   +40 totalTicks
#   +44 lastFlags
#
# weather_tick returns flags: bit0 = weather type changed, bit1 = lightning
# strike this tick. When a non-clear period ends it always returns to clear
# (duration 600 + rng%1200); when a clear period ends the next type is chosen
# from the RNG (rain 55%, thunder 25%, clear 20%).
#
# API:
#   weather_create(edi=seed) -> Weather*
#   weather_rand(rdi=w) -> eax
#   weather_set(rdi=w, esi=type, edx=duration) -> eax 1/0
#   weather_type(rdi=w) -> eax
#   weather_intensity(rdi=w) -> eax
#   weather_is_raining(rdi=w) -> eax 0/1
#   weather_is_thunder(rdi=w) -> eax 0/1
#   weather_tick(rdi=w) -> eax flags
#   weather_sky_darken(rdi=w) -> eax 0/3/8
#   weather_lightning_count(rdi=w) -> eax
#   weather_set_lightning_timer(rdi=w, esi=ticks) -> eax 1/0
# ---------------------------------------------------------------------------

.equ WX_TYPE, 0
.equ WX_INTENSITY, 4
.equ WX_REMAIN, 8
.equ WX_DURATION, 12
.equ WX_LTIMER, 16
.equ WX_RAINTICKS, 20
.equ WX_THUNDERTICKS, 24
.equ WX_SEED, 28
.equ WX_STATE, 32
.equ WX_STRIKES, 36
.equ WX_TOTAL, 40
.equ WX_FLAGS, 44
.equ WX_SIZE, 64

.section .text

# ---------------------------------------------------------------
# weather_create(edi=seed) -> Weather*
# ---------------------------------------------------------------
.global weather_create
.type weather_create, @function
weather_create:
    push    rbx
    push    r12
    mov     r12d, edi
    mov     edi, WX_SIZE
    call    rt_alloc
    test    rax, rax
    jz      .Lwxcr_ret
    mov     rbx, rax
    mov     rdi, rbx
    xor     esi, esi
    mov     edx, WX_SIZE
    call    rt_memset
    test    r12d, r12d
    jnz     .Lwxcr_seed_ok
    mov     r12d, 0x1234567
.Lwxcr_seed_ok:
    mov     dword ptr [rbx + WX_SEED], r12d
    mov     dword ptr [rbx + WX_STATE], r12d
    mov     dword ptr [rbx + WX_REMAIN], 1200
    mov     dword ptr [rbx + WX_DURATION], 1200
    mov     rax, rbx
.Lwxcr_ret:
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------
# weather_rand(rdi=w) -> eax (xorshift32)
# ---------------------------------------------------------------
.global weather_rand
.type weather_rand, @function
weather_rand:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwxr_ret
    mov     eax, dword ptr [rdi + WX_STATE]
    test    eax, eax
    jnz     .Lwxr_nonzero
    mov     eax, 0x9E3779B9
.Lwxr_nonzero:
    mov     ecx, eax
    shl     ecx, 13
    xor     eax, ecx
    mov     ecx, eax
    shr     ecx, 17
    xor     eax, ecx
    mov     ecx, eax
    shl     ecx, 5
    xor     eax, ecx
    mov     dword ptr [rdi + WX_STATE], eax
.Lwxr_ret:
    ret

# ---------------------------------------------------------------
# weather_set(rdi=w, esi=type, edx=duration) -> eax 1/0
# ---------------------------------------------------------------
.global weather_set
.type weather_set, @function
weather_set:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwxs_ret
    cmp     esi, 2
    ja      .Lwxs_ret
    test    edx, edx
    js      .Lwxs_ret
    mov     dword ptr [rdi + WX_TYPE], esi
    mov     dword ptr [rdi + WX_REMAIN], edx
    mov     dword ptr [rdi + WX_DURATION], edx
    test    esi, esi
    jz      .Lwxs_clear
    mov     dword ptr [rdi + WX_INTENSITY], 1000
    jmp     .Lwxs_type_check
.Lwxs_clear:
    mov     dword ptr [rdi + WX_INTENSITY], 0
    mov     dword ptr [rdi + WX_LTIMER], 0
    jmp     .Lwxs_ok
.Lwxs_type_check:
    cmp     esi, 2
    jne     .Lwxs_ok
    push    rbx
    mov     rbx, rdi
    call    weather_rand
    xor     edx, edx
    mov     ecx, 200
    div     ecx
    add     edx, 80
    mov     dword ptr [rbx + WX_LTIMER], edx
    pop     rbx
.Lwxs_ok:
    mov     eax, 1
.Lwxs_ret:
    ret

# ---------------------------------------------------------------
# getters
# ---------------------------------------------------------------
.global weather_type
.type weather_type, @function
weather_type:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwxt_ret
    mov     eax, dword ptr [rdi + WX_TYPE]
.Lwxt_ret:
    ret

.global weather_intensity
.type weather_intensity, @function
weather_intensity:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwxi_ret
    mov     eax, dword ptr [rdi + WX_INTENSITY]
.Lwxi_ret:
    ret

.global weather_is_raining
.type weather_is_raining, @function
weather_is_raining:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwxir_ret
    cmp     dword ptr [rdi + WX_TYPE], 0
    setne   al
.Lwxir_ret:
    ret

.global weather_is_thunder
.type weather_is_thunder, @function
weather_is_thunder:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwxit_ret
    cmp     dword ptr [rdi + WX_TYPE], 2
    sete    al
.Lwxit_ret:
    ret

.global weather_sky_darken
.type weather_sky_darken, @function
weather_sky_darken:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwxsd_ret
    mov     ecx, dword ptr [rdi + WX_TYPE]
    cmp     ecx, 1
    je      .Lwxsd_rain
    cmp     ecx, 2
    je      .Lwxsd_thunder
    jmp     .Lwxsd_ret
.Lwxsd_rain:
    mov     eax, 3
    jmp     .Lwxsd_ret
.Lwxsd_thunder:
    mov     eax, 8
.Lwxsd_ret:
    ret

.global weather_lightning_count
.type weather_lightning_count, @function
weather_lightning_count:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwxlc_ret
    mov     eax, dword ptr [rdi + WX_STRIKES]
.Lwxlc_ret:
    ret

.global weather_set_lightning_timer
.type weather_set_lightning_timer, @function
weather_set_lightning_timer:
    xor     eax, eax
    test    rdi, rdi
    jz      .Lwxlt_ret
    mov     dword ptr [rdi + WX_LTIMER], esi
    mov     eax, 1
.Lwxlt_ret:
    ret

# ---------------------------------------------------------------
# weather_tick(rdi=w) -> eax flags (bit0 changed, bit1 lightning)
# ---------------------------------------------------------------
.global weather_tick
.type weather_tick, @function
weather_tick:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    xor     r12d, r12d             # flags
    test    rbx, rbx
    jz      .Lwxk_ret
    inc     dword ptr [rbx + WX_TOTAL]
    mov     eax, dword ptr [rbx + WX_TYPE]
    test    eax, eax
    jz      .Lwxk_clear
    inc     dword ptr [rbx + WX_RAINTICKS]
    cmp     eax, 2
    jne     .Lwxk_no_thunder_count
    inc     dword ptr [rbx + WX_THUNDERTICKS]
.Lwxk_no_thunder_count:
    # countdown remaining
    mov     ecx, dword ptr [rbx + WX_REMAIN]
    test    ecx, ecx
    jle     .Lwxk_expire_weather
    dec     ecx
    mov     dword ptr [rbx + WX_REMAIN], ecx
    # lightning timer for thunder
    cmp     dword ptr [rbx + WX_TYPE], 2
    jne     .Lwxk_done
    mov     edx, dword ptr [rbx + WX_LTIMER]
    test    edx, edx
    jle     .Lwxk_strike
    dec     edx
    mov     dword ptr [rbx + WX_LTIMER], edx
    jmp     .Lwxk_done
.Lwxk_strike:
    inc     dword ptr [rbx + WX_STRIKES]
    or      r12d, 2
    mov     rdi, rbx
    call    weather_rand
    xor     edx, edx
    mov     ecx, 200
    div     ecx
    add     edx, 80
    mov     dword ptr [rbx + WX_LTIMER], edx
    jmp     .Lwxk_done
.Lwxk_expire_weather:
    # non-clear period expires -> clear
    mov     dword ptr [rbx + WX_TYPE], 0
    mov     dword ptr [rbx + WX_INTENSITY], 0
    mov     dword ptr [rbx + WX_LTIMER], 0
    or      r12d, 1
    mov     rdi, rbx
    call    weather_rand
    xor     edx, edx
    mov     ecx, 1200
    div     ecx
    add     edx, 600
    mov     dword ptr [rbx + WX_REMAIN], edx
    mov     dword ptr [rbx + WX_DURATION], edx
    jmp     .Lwxk_done
.Lwxk_clear:
    mov     ecx, dword ptr [rbx + WX_REMAIN]
    test    ecx, ecx
    jle     .Lwxk_clear_expire
    dec     ecx
    mov     dword ptr [rbx + WX_REMAIN], ecx
    jmp     .Lwxk_done
.Lwxk_clear_expire:
    # choose next weather from rng % 100
    mov     rdi, rbx
    call    weather_rand
    xor     edx, edx
    mov     ecx, 100
    div     ecx
    mov     r13d, edx              # roll 0..99
    xor     eax, eax               # new type clear
    cmp     r13d, 55
    jb      .Lwxk_choose_rain
    cmp     r13d, 80
    jb      .Lwxk_choose_thunder
    jmp     .Lwxk_chosen
.Lwxk_choose_rain:
    mov     eax, 1
    jmp     .Lwxk_chosen
.Lwxk_choose_thunder:
    mov     eax, 2
.Lwxk_chosen:
    mov     dword ptr [rbx + WX_TYPE], eax
    or      r12d, 1
    test    eax, eax
    jz      .Lwxk_chosen_clear
    mov     dword ptr [rbx + WX_INTENSITY], 1000
    jmp     .Lwxk_chosen_dur
.Lwxk_chosen_clear:
    mov     dword ptr [rbx + WX_INTENSITY], 0
.Lwxk_chosen_dur:
    mov     rdi, rbx
    call    weather_rand
    xor     edx, edx
    mov     ecx, 900
    div     ecx
    add     edx, 300
    mov     dword ptr [rbx + WX_REMAIN], edx
    mov     dword ptr [rbx + WX_DURATION], edx
    cmp     dword ptr [rbx + WX_TYPE], 2
    jne     .Lwxk_done
    mov     rdi, rbx
    call    weather_rand
    xor     edx, edx
    mov     ecx, 200
    div     ecx
    add     edx, 60
    mov     dword ptr [rbx + WX_LTIMER], edx
.Lwxk_done:
    mov     dword ptr [rbx + WX_FLAGS], r12d
    mov     eax, r12d
.Lwxk_ret:
    pop     r13
    pop     r12
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
