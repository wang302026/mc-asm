#!/usr/bin/env python3
"""Slice 51 - independent float32 reference for 26.3 End gateway beam state.

Models TheEndGatewayBlockEntity.getSpawnPercent/getCooldownPercent,
TheEndGatewayRenderer.extractRenderState and BeaconRenderer.submitBeaconBeam
float arithmetic using IEEE-754 binary32 rounding at each Java `float` op.
Mth.sin uses the same 65536-entry table as Mth.java.
"""
import math
import struct

def f32(x):
    return struct.unpack('<f', struct.pack('<f', x))[0]

def fbits(x):
    return struct.unpack('<I', struct.pack('<f', f32(x)))[0]

def sin_table():
    return [f32(math.sin(i / 10430.378350470453)) for i in range(65536)]

SIN = sin_table()

def mth_sin(x):
    idx = int(x * 10430.378350470453) & 65535
    return SIN[idx]

def clamp(v, lo, hi):
    if v < lo:
        return lo
    return min(v, hi)

def spawn_percent(age, a):
    return f32(clamp(f32(f32(f32(age) + a) / 200.0), 0.0, 1.0))

def cooldown_percent(cd, a):
    return f32(1.0 - clamp(f32(f32(f32(cd) - a) / 40.0), 0.0, 1.0))

def extract(age, cd, partial, game_time, max_y=255):
    spawning = age < 200
    cooling = cd > 0
    height = 0
    scale = 0.0
    color = 0
    anim = 0.0
    if spawning or cooling:
        p = spawn_percent(age, partial) if spawning else cooldown_percent(cd, partial)
        arg = f32(p * f32(math.pi))
        scale = mth_sin(arg)
        dist = float(max_y) if spawning else 50.0
        height = math.floor(float(scale) * dist)
        color = 0xFFC74EBD if spawning else 0xFF8932B8
        anim = f32((game_time % 40) + partial)
    return dict(height=height, scale=scale, color=color, anim=anim,
                spawning=int(spawning), cooling=int(cooling), p=p if (spawning or cooling) else 0.0)

def tex_v_off(anim, height):
    scroll = f32(anim if height < 0 else -anim)
    t = f32(f32(scroll * 0.2) - math.floor(f32(scroll * 0.1)))
    return f32(t - math.floor(t))

def beam_uv(anim, height, scale, solid_r, glow_r):
    # TheEndGatewayRenderer passes heightParam = state.height * 2.
    height_param = 2 * height
    vv2 = f32(-1.0 + tex_v_off(anim, height_param))
    prod = f32(f32(height_param) * scale)
    solid_v1 = f32(f32(prod * f32(0.5 / solid_r)) + vv2)
    glow_v1 = f32(prod + vv2)
    return tex_v_off(anim, height_param), vv2, solid_v1, glow_v1

def main():
    for age in [0, 1, 50, 100, 150, 198, 199, 200, 201]:
        for p in [0.0, 0.5, 1.0]:
            r = extract(age, 0, p, 0)
            print(f"age={age} cd=0 p={p:.1f} h={r['height']} scale=0x{fbits(r['scale']):08x}({r['scale']:.9f}) color=0x{r['color']:08x} anim=0x{fbits(r['anim']):08x}({r['anim']:.9f}) spawn={r['spawning']} cool={r['cooling']}")
    for cd in [0, 1, 10, 20, 30, 40, 41]:
        for p in [0.0, 0.5, 1.0]:
            r = extract(200, cd, p, 7)
            print(f"age=200 cd={cd} p={p:.1f} h={r['height']} scale=0x{fbits(r['scale']):08x}({r['scale']:.9f}) color=0x{r['color']:08x} anim=0x{fbits(r['anim']):08x}({r['anim']:.9f}) spawn={r['spawning']} cool={r['cooling']}")
    for gt in [0, 7, 40, 41, -1]:
        r = extract(50, 20, 0.5, gt)
        print(f"both age=50 cd=20 p=0.5 gt={gt} h={r['height']} scale=0x{fbits(r['scale']):08x} color=0x{r['color']:08x} anim=0x{fbits(r['anim']):08x}")
    for anim in [0.0, 0.5, 1.0, 7.5, 39.5, 40.0]:
        off, vv2, sv1, gv1 = beam_uv(anim, 20, 0.5, 0.15, 0.175)
        print(f"anim={anim:.1f} off=0x{fbits(off):08x}({off:.9f}) vv2=0x{fbits(vv2):08x}({vv2:.9f}) sv1=0x{fbits(sv1):08x}({sv1:.9f}) gv1=0x{fbits(gv1):08x}({gv1:.9f})")

if __name__ == '__main__':
    main()
