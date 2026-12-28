#!/usr/bin/env python3
"""Slice 45 - independent Python reference for official 26.3 FogRenderer.

Reproduces the formulas in:
  client/renderer/fog/FogRenderer.java
  client/renderer/fog/environment/*.java
  world/attribute/{EnvironmentAttributes,WeatherAttributes}.java
  data/minecraft/timeline/day.json
  assets/minecraft/shaders/include/fog.glsl (apply_fog, linear_fog_value)

Usage:
  python3 tools/fog_ref.py                 # run built-in vector summary
  python3 tools/fog_ref.py setup <case>    # print FogData fields
  python3 tools/fog_ref.py pixel <src> <r> <g> <b> <a> <fv>
"""
import json
import math
import os
import struct
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ANALYSIS = os.path.join(os.path.dirname(ROOT), "mc-26.3-analysis")
DAY_JSON = os.path.join(ANALYSIS, "src", "data", "minecraft", "timeline", "day.json")
PERIOD = 24000


def f32(x):
    return struct.unpack("<f", struct.pack("<f", x))[0]


def clamp(x, lo, hi):
    return max(lo, min(hi, x))


def argb(s):
    s = s.lstrip("#")
    return int(s, 16)


def sample_track(tick, ticks, vals, round_channels=True):
    """Linear keyframe track over period 24000; channel values fade linearly.
    vals are ARGB ints. Existing timeline sampler rounds to nearest int channels."""
    t = tick % PERIOD
    n = len(ticks)
    if n == 1:
        va = vals[0]
        return va
    if t < ticks[0]:
        a_t, b_t, va, vb = ticks[-1] - PERIOD, ticks[0], vals[-1], vals[0]
    else:
        a_t = b_t = va = vb = None
        for i in range(n - 1):
            if ticks[i] <= t < ticks[i + 1]:
                a_t, b_t, va, vb = ticks[i], ticks[i + 1], vals[i], vals[i + 1]
                break
        if a_t is None:
            a_t, b_t, va, vb = ticks[-1], ticks[0] + PERIOD, vals[-1], vals[0]
    alpha = (t - a_t) / (b_t - a_t)
    out = 0
    for shift in (0, 8, 16, 24):
        ca = (va >> shift) & 255
        cb = (vb >> shift) & 255
        v = ca + (cb - ca) * alpha
        c = round(v) if round_channels else int(v)
        out |= (c & 255) << shift
    return out


def sample_float_track(tick, ticks, vals):
    t = tick % PERIOD
    n = len(ticks)
    if t < ticks[0]:
        a_t, b_t, va, vb = ticks[-1] - PERIOD, ticks[0], vals[-1], vals[0]
    else:
        a_t = b_t = va = vb = None
        for i in range(n - 1):
            if ticks[i] <= t < ticks[i + 1]:
                a_t, b_t, va, vb = ticks[i], ticks[i + 1], vals[i], vals[i + 1]
                break
        if a_t is None:
            a_t, b_t, va, vb = ticks[-1], ticks[0] + PERIOD, vals[-1], vals[0]
    alpha = (t - a_t) / (b_t - a_t)
    return va + (vb - va) * alpha


def load_tracks():
    d = json.load(open(DAY_JSON))
    tr = d["tracks"]
    out = {}
    for key in ("minecraft:visual/fog_color", "minecraft:visual/sky_color",
                "minecraft:visual/sunrise_sunset_color"):
        kf = tr[key]["keyframes"]
        out[key] = ([k["ticks"] for k in kf], [argb(k["value"]) for k in kf])
    # sun angle: existing sky_timeline_angle uses cubic bezier controls
    sun = tr["minecraft:visual/sun_angle"]["keyframes"]
    out["sun_ticks"] = [k["ticks"] for k in sun]
    out["sun_vals"] = [float(k["value"]) for k in sun]
    return out


TR = load_tracks()


def fog_color(tick, rain_raw, thunder_raw):
    r = clamp(rain_raw, 0.0, 1.0)
    th = clamp(thunder_raw, 0.0, 1.0) * r
    rl = r - th
    mult = sample_track(tick, *TR["minecraft:visual/fog_color"], round_channels=False)
    mr = ((mult >> 16) & 255) / 255.0
    mg = ((mult >> 8) & 255) / 255.0
    mb = (mult & 255) / 255.0
    c = [f32(192 / 255.0) * mr, f32(216 / 255.0) * mg, f32(1.0) * mb]
    if rl > 0:
        mul = [0.5, 0.5, 0.6]
        c = [c[i] + rl * (c[i] * mul[i] - c[i]) for i in range(3)]
    if th > 0:
        mul = [0.25, 0.25, 0.3]
        c = [c[i] + th * (c[i] * mul[i] - c[i]) for i in range(3)]
    return [clamp(float(f32(x)), 0.0, 1.0) for x in c]


def sky_color(tick, rain_raw, thunder_raw):
    # sky_timeline_sky_color: base #78a7ff * timeline track (int multiply rounding)
    mult = sample_track(tick, *TR["minecraft:visual/sky_color"])
    base = 0x78A7FF
    rgb = 0
    for i, shift in enumerate((16, 8, 0)):
        m = (mult >> shift) & 255
        b = (base >> shift) & 255
        v = (b * m + 127) // 255
        rgb |= v << shift
    # weather layers: BLEND_TO_GRAY_RGB brightness/factor (see WeatherAttributes)
    r = clamp(rain_raw, 0.0, 1.0)
    th = clamp(thunder_raw, 0.0, 1.0) * r
    rl = r - th
    v = [((rgb >> 16) & 255) / 255.0, ((rgb >> 8) & 255) / 255.0, (rgb & 255) / 255.0]
    for weight, b, fac in ((rl, 0.6, 0.75), (th, 0.24, 0.94)):
        if weight > 0:
            gs = clamp((0.3 * v[0] + 0.59 * v[1] + 0.11 * v[2]) * b, 0.0, 1.0)
            tgt = [x + (gs - x) * fac for x in v]
            v = [x + (t - x) * weight for x, t in zip(v, tgt)]
    # quantized by sky_weather_sky_color: floor(clamp*255 + 1e-9)
    return [int(clamp(x, 0.0, 1.0) * 255 + 1e-9) for x in v]


def sunrise_argb(tick, rain_raw, thunder_raw):
    c = sample_track(tick, *TR["minecraft:visual/sunrise_sunset_color"])
    # weather adjust preserves alpha, scales rgb by quantized factor
    r = clamp(rain_raw, 0.0, 1.0)
    th = clamp(thunder_raw, 0.0, 1.0) * r
    rl = r - th
    alpha = (c >> 24) & 255
    rgb = [((c >> 16) & 255) / 255.0, ((c >> 8) & 255) / 255.0, (c & 255) / 255.0]
    for weight, fac in ((rl, (0.5, 0.5, 0.6)),):
        if weight > 0:
            rgb = [rgb[i] + weight * (rgb[i] * fac[i] - rgb[i]) for i in range(3)]
    for weight, fac in ((th, (0.25, 0.25, 0.3)),):
        if weight > 0:
            rgb = [rgb[i] + weight * (rgb[i] * fac[i] - rgb[i]) for i in range(3)]
    return alpha, rgb


def sun_dir_x(tick):
    """dir.x = -sin(angle_deg) using sky_timeline_angle (0..360)."""
    # day.json sun keyframes 6000:360, 6000:0; existing sampler handles wrap.
    # Cubic bezier [0.362,0.241,0.638,0.759] over period.
    angle = sky_timeline_angle(tick)
    return -math.sin(math.radians(angle)), math.sin(math.radians(angle))


def sky_timeline_angle(tick):
    # official cubic-bezier easing used by sky_timeline_angle; keyframes decode
    # to start tick 6000 and base angle. For test ticks we can derive using
    # existing sky timeline: at 6000 angle 0, linear-ish curve by easing.
    x1, y1, x2, y2 = 0.362, 0.241, 0.638, 0.759
    t = tick % PERIOD
    x = ((t - 6000) % PERIOD) / 24000.0
    # Newton/bisect invert cubic-bezier x(t)=x
    def bez(a, b, u):
        return 3 * a * u * (1 - u) ** 2 + 3 * b * u * u * (1 - u) + u ** 3
    lo, hi = 0.0, 1.0
    for _ in range(80):
        mid = (lo + hi) / 2
        if bez(x1, x2, mid) < x:
            lo = mid
        else:
            hi = mid
    u = (lo + hi) / 2
    y = bez(y1, y2, u)
    return (y * 360.0) % 360.0


def atmospheric_color(tick, rain, thunder, render_chunks, forward_x):
    c = list(fog_color(tick, rain, thunder))
    if render_chunks >= 4:
        sx, sin_a = sun_dir_x(tick)
        sun_x = -1.0 if sin_a > 0 else 1.0
        looking = forward_x * sun_x
        if looking > 0:
            alpha, srgb = sunrise_argb(tick, rain, thunder)
            sa = alpha / 255.0
            if sa > 0:
                fac = looking * sa
                c = [c[i] + (srgb[i] - c[i]) * fac for i in range(3)]
    sc = sky_color(tick, rain, thunder)
    sky_fog_end = min(render_chunks, 32)
    mix = clamp(sky_fog_end / 32.0, 0.0, 1.0)
    mix = 0.25 + (1.0 - 0.25) * mix
    mix = 1.0 - math.sqrt(math.sqrt(mix))
    c = [c[i] + (sc[i] / 255.0 - c[i]) * mix for i in range(3)]
    return c


def pack_round(c):
    out = 0
    for x in c:
        b = int(clamp(x, 0.0, 1.0) * 255.0 + 0.5)
        out = (out << 8) | (b & 255)
    return out


def setup(cam, p):
    """cam dict x,y,z, forward_x (world), fluid etc in p; returns FogData dict."""
    rc = p.get("render_chunks", 2)
    fluid = p.get("fluid", 0)
    flags = p.get("flags", 0)
    render_blocks = float(rc * 16)
    if fluid == 0:
        color = atmospheric_color(p.get("tick", 6000), p.get("rain", 0.0), p.get("thunder", 0.0), rc, cam.get("forward_x", 0.0))
    elif fluid == 1:
        color = [5 / 255.0, 5 / 255.0, 51 / 255.0]
    elif fluid == 2:
        color = [153 / 255.0, 25 / 255.0, 0.0]
    else:
        color = [159 / 255.0, 187 / 255.0, 204 / 255.0]
    void_range = p.get("void_range", 32.0)
    if void_range <= 0:
        void_range = 32.0
    darkness = clamp((void_range + p.get("min_y", -64) - cam.get("y", 0.0)) / void_range, 0.0, 1.0)
    env_start = env_end = sky_end = cloud_end = 0.0
    if flags & 4:  # blindness
        dur = p.get("blind_dur", 0.0)
        if dur < 0:
            dist = 5.0
            darkness = 1.0
        else:
            t = clamp(dur / 20.0, 0.0, 1.0)
            dist = render_blocks + (5.0 - render_blocks) * t
            if dur < 20.0:
                darkness = max(dur / 20.0, darkness)
            else:
                darkness = 1.0
        env_start, env_end = dist * 0.25, dist
        sky_end = cloud_end = dist * 0.8
    elif flags & 8:  # darkness
        blend = clamp(p.get("dark_blend", 0.0), 0.0, 1.0)
        dist = render_blocks + (15.0 - render_blocks) * blend
        env_start, env_end, sky_end, cloud_end = dist * 0.75, dist, dist, dist
        darkness = max(blend, darkness)
    elif fluid == 0:
        sky_mul = clamp((p.get("skylight", 15) - 8.0) / 7.0, 0.0, 1.0)
        mult = clamp(p.get("rain", 0.0), 0.0, 1.0) * sky_mul
        if flags & 32:
            mult *= 0.5
        env_start = -160.0 * mult
        env_end = max(min(96.0, 1024.0), 1024.0 - 256.0 * mult)
        sky_end = min(render_blocks, 512.0)
        cc = p.get("cloud_chunks", 32)
        if cc <= 0:
            cc = 32
        cloud_end = min(cc * 16.0, 2048.0)
    elif fluid == 1:
        wv = max(0.25, p.get("water_vision", 0.0))
        env_start = -8.0
        env_end = 96.0 * wv
        sky_end = cloud_end = env_end
    elif fluid == 2:
        if flags & 1:
            env_start, env_end = -8.0, render_blocks * 0.5
        elif flags & 2:
            env_start, env_end = 0.0, 5.0
        else:
            env_start, env_end = 0.25, 1.0
        sky_end = cloud_end = env_end
    else:
        if flags & 1:
            env_start, env_end = -8.0, render_blocks * 0.5
        else:
            env_start, env_end = 0.0, 2.0
        sky_end = cloud_end = env_end
    if darkness > 0 and fluid not in (2, 3):
        b = (1.0 - darkness) ** 2
        color = [x * b for x in color]
    dw = p.get("darken", 0.0)
    if dw > 0:
        color = [color[0] + (color[0] * 0.7 - color[0]) * dw,
                 color[1] + (color[1] * 0.6 - color[1]) * dw,
                 color[2] + (color[2] * 0.6 - color[2]) * dw]
    if fluid == 1:
        bv = clamp(p.get("water_vision", 0.0), 0.0, 1.0)
    elif (flags & 16) and not (flags & 8):
        bv = clamp(p.get("nv_scale", 0.0), 0.0, 1.0)
    else:
        bv = 0.0
    if all(x != 0 for x in color):
        m = max(color)
        scale = 1.0 / m
        color = [x + (x * scale - x) * bv for x in color]
    span = clamp(render_blocks / 10.0, 4.0, 64.0)
    return {
        "color": color, "env_start": env_start, "env_end": env_end,
        "ren_start": render_blocks - span, "ren_end": render_blocks,
        "sky_end": sky_end, "cloud_end": cloud_end,
    }


def linear(d, start, end):
    if d <= start:
        return 0.0
    if d >= end:
        return 1.0
    return (d - start) / (end - start)


def apply_color(src, color, fv):
    fv = clamp(fv, 0.0, 1.0) * color[3]
    fv = clamp(fv, 0.0, 1.0)
    out = 0
    for i, shift in enumerate((16, 8, 0)):
        c = (src >> shift) & 255
        f = color[i] * 255.0
        v = c + (f - c) * fv
        v = clamp(v, 0.0, 255.0)
        out = (out << 8) | (int(v + 0.5) & 255)
    return out


if __name__ == "__main__":
    if len(sys.argv) >= 2 and sys.argv[1] == "setup":
        import ast
        cam, p = ast.literal_eval(sys.argv[2]), ast.literal_eval(sys.argv[3])
        print(setup(cam, p))
    elif len(sys.argv) >= 2 and sys.argv[1] == "pixel":
        src = int(sys.argv[2], 0)
        col = [float(sys.argv[i]) for i in (3, 4, 5, 6)]
        fv = float(sys.argv[7])
        print(f"{apply_color(src, col, fv):06x}")
    else:
        for tick, rain, th, rc, fx in [(6000, 0, 0, 2, 0), (6000, 0, 0, 32, 0),
                                        (12841, 0, 0, 32, -1), (18000, 0, 0, 12, 0),
                                        (13000, 0.5, 0.5, 8, 0)]:
            c = atmospheric_color(tick, rain, th, rc, fx)
            print(tick, rain, th, rc, fx, f"{pack_round(c):06x}", [f"{x:.9f}" for x in c])