#!/usr/bin/env python3
"""Slice 39 - vanilla 26.3 sky asset bank generator (pure-asm data tables).

Reads official 26.3 client assets and data from ../mc-26.3-analysis and emits
src/vanilla_sky.asm containing:
  - vs_sun_data     : 32x32 RGB sun texture (24-bit 0x00RRGGBB, additive)
  - vs_moon_phases  : 8 moon phases (MoonPhase enum order), each 32x32 RGB
  - vs_cloud_mask   : 256x256 1-bit cloud occupancy mask (32 bytes/row)
  - vs_star_count / vs_stars : exact vanilla star field built by Java
    RandomSource(10842): 1500 attempts of 3 nextFloat + starSize nextFloat,
    filtered by 0.010000001 < lengthSq < 1.0 (780 accepted quads); each entry
    is (unit_x, unit_y, unit_z, starSize) as 4 doubles
  - vs_star_quads : Slice 41 official SkyRenderer.buildStars() quad geometry.
    Per accepted star the RNG's extra nextDouble() supplies zRot; JOML
    Matrix3f.rotateTowards(-center, up).rotateZ(-zRot) gives the tangent
    basis.  Each row is 9 doubles: center_xyz (length 100), U_xyz, V_xyz,
    where the official four corners are center +/- U +/- V:
      (s,-s,0) -> center + U - V   (s,s,0) -> center + U + V
      (-s,s,0) -> center - U + V  (-s,-s,0) -> center - U - V
  - timeline track keyframes parsed from data/minecraft/timeline/day.json:
      sky_color, cloud_color, star_brightness, sunrise_sunset_color,
      fog_color, sky_light_color, sky_light_factor, sky_light_level,
      bees_stay_in_hive (Slice 43), cubic-bezier controls and base angles

Usage: python3 tools/gen_vanilla_sky.py [--check]
"""
import json
import math
import os
import struct
import sys
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ANALYSIS = os.path.join(os.path.dirname(ROOT), "mc-26.3-analysis")
ASSETS = os.path.join(ANALYSIS, "src", "assets", "minecraft", "textures")
TIMELINE_DAY = os.path.join(ANALYSIS, "src", "data", "minecraft", "timeline", "day.json")
OUT = os.path.join(ROOT, "src", "vanilla_sky.asm")
MOON_PHASES = [
    "full_moon", "waning_gibbous", "third_quarter", "waning_crescent",
    "new_moon", "waxing_crescent", "first_quarter", "waxing_gibbous",
]
STAR_ATTEMPTS = 1500
JAVA_LCG_MULT = 25214903917
JAVA_LCG_ADD = 11
JAVA_LCG_MASK = (1 << 48) - 1


def f32(v):
    return struct.unpack("<f", struct.pack("<f", v))[0]


class LegacyRandomSource:
    """Bit-exact Java LegacyRandomSource used by RandomSource.createThreadLocalInstance."""

    def __init__(self, seed):
        self.seed = (seed ^ JAVA_LCG_MULT) & JAVA_LCG_MASK

    def next_bits(self, bits):
        self.seed = (self.seed * JAVA_LCG_MULT + JAVA_LCG_ADD) & JAVA_LCG_MASK
        return self.seed >> (48 - bits)

    def next_float(self):
        return f32(self.next_bits(24) * 5.9604645e-8)

    def next_double(self):
        # Java RandomSource.nextDouble() returns a double; buildStars keeps it
        # in double precision until the final (float) cast of zRot.
        upper = self.next_bits(26)
        lower = self.next_bits(27)
        combined = (upper << 27) + lower
        return combined * 1.1102230246251565e-16


def _fm(a, b):
    return f32(a * b)


def _fa(a, b):
    return f32(a + b)


def _fs(a, b):
    return f32(a - b)


def _invsqrt(x):
    return f32(1.0 / math.sqrt(x))


def build_stars():
    """Rebuild RandomSource(10842) star field and official quad basis.

    Mirrors SkyRenderer.buildStars() (26.3) float-by-float:
      Vector3f(starCenter).normalize(100.0F)
      new Matrix3f().rotateTowards(-starCenter, (0,1,0)).rotateZ(-zRot)
      corner = Vector3f(sx, sy, 0).mul(rotation).add(starCenter)
    The four local corners are symmetric, so the world-space quad can be
    stored compactly as center, U (local +x, len starSize) and V (local +y).
    """
    rnd = LegacyRandomSource(10842)
    stars = []
    quads = []
    for _ in range(STAR_ATTEMPTS):
        x = f32(rnd.next_float() * 2.0 - 1.0)
        y = f32(rnd.next_float() * 2.0 - 1.0)
        z = f32(rnd.next_float() * 2.0 - 1.0)
        star_size = f32(0.15 + rnd.next_float() * 0.1)
        length_sq = f32(f32(f32(x * x) + f32(y * y)) + f32(z * z))
        if length_sq <= f32(0.010000001) or length_sq >= 1.0:
            continue
        # float zRot = (float)(random.nextDouble() * (float)Math.PI * 2.0)
        zrot = f32(f32(rnd.next_double() * f32(math.pi)) * 2.0)
        # Vector3f.normalize(100.0F)
        inv = _invsqrt(length_sq)
        scale = f32(inv * 100.0)
        cx, cy, cz = f32(x * scale), f32(y * scale), f32(z * scale)
        stars.append((cx / 100.0, cy / 100.0, cz / 100.0, star_size))

        # Matrix3f.rotationTowards(-center, up=(0,1,0))
        dx, dy, dz = -cx, -cy, -cz
        inv_dir = _invsqrt(f32(f32(_fm(dx, dx) + _fm(dy, dy)) + _fm(dz, dz)))
        nx, ny, nz = _fm(dx, inv_dir), _fm(dy, inv_dir), _fm(dz, inv_dir)
        # left = normalize(up x ndir) = normalize((ndir.z, 0, -ndir.x))
        lx, ly, lz = nz, 0.0, -nx
        inv_left = _invsqrt(f32(f32(lx * lx) + f32(lz * lz)))
        lx, lz = _fm(lx, inv_left), _fm(lz, inv_left)
        # upn = ndir x left
        ux = _fs(_fm(ny, lz), _fm(nz, ly))
        uy = _fs(_fm(nz, lx), _fm(nx, lz))
        uz = _fs(_fm(nx, ly), _fm(ny, lx))

        # rotateZ(-zRot): local +x / +y axes in world space
        c, s = f32(math.cos(zrot)), f32(math.sin(zrot))
        ax = f32(_fs(_fm(lx, c), _fm(ux, s)))
        ay = f32(_fs(_fm(ly, c), _fm(uy, s)))
        az = f32(_fs(_fm(lz, c), _fm(uz, s)))
        bx = f32(_fa(_fm(lx, s), _fm(ux, c)))
        by = f32(_fa(_fm(ly, s), _fm(uy, c)))
        bz = f32(_fa(_fm(lz, s), _fm(uz, c)))
        # Multiply local axes by starSize (Vector3f.mul(float))
        quads.append((
            cx, cy, cz,
            _fm(ax, star_size), _fm(ay, star_size), _fm(az, star_size),
            _fm(bx, star_size), _fm(by, star_size), _fm(bz, star_size),
        ))
    return stars, quads


def rgb24(path):
    im = Image.open(path).convert("RGBA")
    if im.size != (32, 32):
        raise SystemExit(f"unexpected texture size {im.size}: {path}")
    px = list(im.getdata())
    return [((r & 255) << 16) | ((g & 255) << 8) | (b & 255) for r, g, b, a in px]


def emit_words(out, words, per_line=8):
    for i in range(0, len(words), per_line):
        chunk = words[i:i + per_line]
        out.append("    .long " + ", ".join(f"0x{w:06x}" for w in chunk))


def parse_rgb(text):
    s = text.lstrip("#")
    if len(s) == 6:
        return int(s, 16)
    raise SystemExit(f"expected #RRGGBB, got {text}")


def parse_argb(text):
    s = text.lstrip("#")
    if len(s) == 8:
        return int(s, 16)
    raise SystemExit(f"expected #AARRGGBB, got {text}")


def emit_long_track(out, name, ticks, vals, fmt="0x{:06x}"):
    out.append(f".global vs_tl_{name}_ticks")
    out.append(f".type vs_tl_{name}_ticks, @object")
    out.append(f"vs_tl_{name}_ticks:")
    for i in range(0, len(ticks), 8):
        out.append("    .long " + ", ".join(str(t) for t in ticks[i:i + 8]))
    out.append(f".global vs_tl_{name}_vals")
    out.append(f".type vs_tl_{name}_vals, @object")
    out.append(f"vs_tl_{name}_vals:")
    for i in range(0, len(vals), 8):
        out.append("    .long " + ", ".join(fmt.format(v) for v in vals[i:i + 8]))
    out.append(f".global vs_tl_{name}_n")
    out.append(f"vs_tl_{name}_n:\n    .quad {len(ticks)}")


def emit_double_track(out, name, ticks, vals):
    out.append(f".global vs_tl_{name}_ticks")
    out.append(f".type vs_tl_{name}_ticks, @object")
    out.append(f"vs_tl_{name}_ticks:")
    for i in range(0, len(ticks), 8):
        out.append("    .long " + ", ".join(str(t) for t in ticks[i:i + 8]))
    out.append(f".global vs_tl_{name}_vals")
    out.append(f".type vs_tl_{name}_vals, @object")
    out.append(f"vs_tl_{name}_vals:")
    for i in range(0, len(vals), 4):
        out.append("    .double " + ", ".join(repr(v) for v in vals[i:i + 4]))
    out.append(f".global vs_tl_{name}_n")
    out.append(f"vs_tl_{name}_n:\n    .quad {len(ticks)}")


def emit_vec3_track(out, name, ticks, vals):
    out.append(f".global vs_tl_{name}_ticks")
    out.append(f".type vs_tl_{name}_ticks, @object")
    out.append(f"vs_tl_{name}_ticks:")
    for i in range(0, len(ticks), 8):
        out.append("    .long " + ", ".join(str(t) for t in ticks[i:i + 8]))
    for ch, suffix in ((0, "r"), (1, "g"), (2, "b")):
        out.append(f".global vs_tl_{name}_{suffix}_vals")
        out.append(f".type vs_tl_{name}_{suffix}_vals, @object")
        out.append(f"vs_tl_{name}_{suffix}_vals:")
        col = [v[ch] for v in vals]
        for i in range(0, len(col), 4):
            out.append("    .double " + ", ".join(repr(c) for c in col[i:i + 4]))
    out.append(f".global vs_tl_{name}_n")
    out.append(f"vs_tl_{name}_n:\n    .quad {len(ticks)}")


def emit_bool_track(out, name, ticks, vals):
    out.append(f".global vs_tl_{name}_ticks")
    out.append(f".type vs_tl_{name}_ticks, @object")
    out.append(f"vs_tl_{name}_ticks:")
    for i in range(0, len(ticks), 8):
        out.append("    .long " + ", ".join(str(t) for t in ticks[i:i + 8]))
    out.append(f".global vs_tl_{name}_vals")
    out.append(f".type vs_tl_{name}_vals, @object")
    out.append(f"vs_tl_{name}_vals:")
    for i in range(0, len(vals), 8):
        out.append("    .long " + ", ".join("1" if v else "0" for v in vals[i:i + 8]))
    out.append(f".global vs_tl_{name}_n")
    out.append(f"vs_tl_{name}_n:\n    .quad {len(ticks)}")


def rgb_hex_f32(text):
    v = parse_rgb(text)
    return (f32(((v >> 16) & 255) / 255.0), f32(((v >> 8) & 255) / 255.0), f32((v & 255) / 255.0))


def load_timeline():
    with open(TIMELINE_DAY, "r", encoding="utf-8") as f:
        day = json.load(f)
    tracks = day["tracks"]
    out = {}
    sky = tracks["minecraft:visual/sky_color"]
    assert sky.get("modifier") == "multiply"
    out["sky"] = ([k["ticks"] for k in sky["keyframes"]],
                  [parse_rgb(k["value"]) for k in sky["keyframes"]])
    cloud = tracks["minecraft:visual/cloud_color"]
    assert cloud.get("modifier") == "multiply"
    out["cloud"] = ([k["ticks"] for k in cloud["keyframes"]],
                    [parse_argb(k["value"]) for k in cloud["keyframes"]])
    bright = tracks["minecraft:visual/star_brightness"]
    assert bright.get("modifier") == "maximum"
    out["star_bright"] = ([k["ticks"] for k in bright["keyframes"]],
                          [float(k["value"]) for k in bright["keyframes"]])
    sunset = tracks["minecraft:visual/sunrise_sunset_color"]
    out["sunset"] = ([k["ticks"] for k in sunset["keyframes"]],
                     [parse_argb(k["value"]) for k in sunset["keyframes"]])
    # Slice 43: remaining 26.3 environment attribute tracks (exact float32 values)
    fog = tracks["minecraft:visual/fog_color"]
    assert fog.get("modifier") == "multiply"
    out["fog"] = ([k["ticks"] for k in fog["keyframes"]],
                  [rgb_hex_f32(k["value"]) for k in fog["keyframes"]])
    slc = tracks["minecraft:visual/sky_light_color"]
    assert slc.get("modifier") == "multiply"
    out["skylight_color"] = ([k["ticks"] for k in slc["keyframes"]],
                             [rgb_hex_f32(k["value"]) for k in slc["keyframes"]])
    slf = tracks["minecraft:visual/sky_light_factor"]
    assert slf.get("modifier") == "multiply"
    out["skylight_factor"] = ([k["ticks"] for k in slf["keyframes"]],
                              [f32(float(k["value"])) for k in slf["keyframes"]])
    sll = tracks["minecraft:gameplay/sky_light_level"]
    assert sll.get("modifier") == "multiply"
    out["skylight_level"] = ([k["ticks"] for k in sll["keyframes"]],
                             [f32(float(k["value"])) for k in sll["keyframes"]])
    bees = tracks["minecraft:gameplay/bees_stay_in_hive"]
    assert bees.get("modifier") == "or"
    out["bees"] = ([k["ticks"] for k in bees["keyframes"]],
                   [bool(k["value"]) for k in bees["keyframes"]])
    bez = None
    bases = []
    for name in ("sun_angle", "moon_angle", "star_angle"):
        tr = tracks[f"minecraft:visual/{name}"]
        ease = tr["ease"]["cubic_bezier"]
        if bez is None:
            bez = ease
        elif ease != bez:
            raise SystemExit("angle cubic bezier mismatch")
        kf = tr["keyframes"]
        assert len(kf) == 2 and kf[0]["ticks"] == kf[1]["ticks"]
        bases.append((kf[-1]["ticks"], float(kf[-1]["value"])))
    out["bezier"] = bez
    out["angle_start"] = bases[0][0]
    out["angle_bases"] = [b[1] for b in bases]
    out["period"] = int(day["period_ticks"])
    return out


def generate():
    sun = rgb24(os.path.join(ASSETS, "environment", "celestial", "sun.png"))
    moons = [
        rgb24(os.path.join(ASSETS, "environment", "celestial", "moon", f"{p}.png"))
        for p in MOON_PHASES
    ]

    clouds = Image.open(os.path.join(ASSETS, "environment", "clouds.png")).convert("RGBA")
    if clouds.size != (256, 256):
        raise SystemExit(f"unexpected clouds size {clouds.size}")
    cpx = clouds.load()
    mask_rows = []
    opaque = 0
    for y in range(256):
        row = bytearray(32)
        for x in range(256):
            if cpx[x, y][3] >= 128:
                row[x >> 3] |= 1 << (x & 7)
                opaque += 1
        mask_rows.append(bytes(row))

    stars, star_quads = build_stars()
    tl = load_timeline()

    out = []
    out.append(".intel_syntax noprefix")
    out.append("")
    out.append("# ===========================================================================")
    out.append("# Slice 39 - vanilla Minecraft Java 26.3 sky asset + timeline bank")
    out.append("# GENERATED, DO NOT EDIT.  tools/gen_vanilla_sky.py")
    out.append("# Official 26.3 sources:")
    out.append("#   environment/celestial/sun.png         32x32 additive RGB")
    out.append("#   environment/celestial/moon/*.png      8 phases, 32x32 additive RGB")
    out.append("#   environment/clouds.png                256x256 1-bit occupancy mask")
    out.append(f"#   RandomSource(10842) star field         {STAR_ATTEMPTS} attempts -> {len(stars)} accepted")
    out.append("#   vs_star_quads: center(100),U,V from rotateTowards(-center,up).rotateZ(-zRot)")
    out.append("#   data/minecraft/timeline/day.json      environment timeline tracks")
    out.append("# ===========================================================================")
    out.append("")
    out.append(".section .rodata")
    out.append(".align 8")
    out.append(".global vs_sun_data")
    out.append(".type vs_sun_data, @object")
    out.append("vs_sun_data:")
    emit_words(out, sun)
    out.append("")
    out.append(".global vs_moon_phases")
    out.append(".type vs_moon_phases, @object")
    out.append("vs_moon_phases:")
    for m in moons:
        emit_words(out, m)
    out.append("")
    out.append(".global vs_cloud_mask")
    out.append(".type vs_cloud_mask, @object")
    out.append("vs_cloud_mask:")
    for row in mask_rows:
        out.append("    .byte " + ", ".join(f"0x{b:02x}" for b in row))
    out.append("")
    out.append(".align 8")
    out.append(".global vs_star_count")
    out.append(".type vs_star_count, @object")
    out.append(f"vs_star_count:\n    .quad {len(stars)}")
    out.append("")
    out.append(".global vs_stars")
    out.append(".type vs_stars, @object")
    out.append("vs_stars:")
    for x, y, z, size in stars:
        out.append(f"    .double {x:.12f}, {y:.12f}, {z:.12f}, {size:.9f}")
    out.append("")
    out.append(".global vs_star_quads")
    out.append(".type vs_star_quads, @object")
    out.append("vs_star_quads:")
    for q in star_quads:
        out.append("    .double " + ", ".join(f"{v:.9f}" for v in q))
    out.append("")
    out.append("# ---- day.json environment timeline keyframes ----")
    emit_long_track(out, "sky", *tl["sky"])
    out.append("")
    emit_long_track(out, "cloud", *tl["cloud"], fmt="0x{:08x}")
    out.append("")
    emit_double_track(out, "star_bright", *tl["star_bright"])
    out.append("")
    emit_long_track(out, "sunset", *tl["sunset"], fmt="0x{:08x}")
    out.append("")
    emit_vec3_track(out, "fog", *tl["fog"])
    out.append("")
    emit_vec3_track(out, "skylight_color", *tl["skylight_color"])
    out.append("")
    emit_double_track(out, "skylight_factor", *tl["skylight_factor"])
    out.append("")
    emit_double_track(out, "skylight_level", *tl["skylight_level"])
    out.append("")
    emit_bool_track(out, "bees", *tl["bees"])
    out.append("")
    out.append(".global vs_tl_angle_period")
    out.append(f"vs_tl_angle_period:\n    .quad {tl['period']}")
    out.append(".global vs_tl_angle_start")
    out.append(f"vs_tl_angle_start:\n    .quad {tl['angle_start']}")
    out.append(".global vs_tl_angle_bases")
    out.append(".type vs_tl_angle_bases, @object")
    out.append("vs_tl_angle_bases:")
    out.append("    .double " + ", ".join(repr(v) for v in tl["angle_bases"]))
    out.append(".global vs_tl_bezier")
    out.append(".type vs_tl_bezier, @object")
    out.append("vs_tl_bezier:")
    out.append("    .double " + ", ".join(repr(float(v)) for v in tl["bezier"]))
    out.append("")
    out.append('.section .note.GNU-stack,"",@progbits')
    out.append("")
    return "\n".join(out), opaque, sum(moons[0]), len(stars), len(star_quads), tl


def main():
    text, opaque, moon_sum, nstars, nquads, tl = generate()
    if "--check" in sys.argv:
        if not os.path.exists(OUT):
            print("gen_vanilla_sky: missing", OUT)
            return 1
        cur = open(OUT, "r", encoding="utf-8").read()
        if cur != text:
            print("gen_vanilla_sky: STALE", OUT)
            return 1
        print(
            f"gen_vanilla_sky: OK sun=1024 moon=8x1024 cloud_opaque={opaque} "
            f"stars={nstars}/{STAR_ATTEMPTS} star_quads={nquads} sky_keys={len(tl['sky'][0])} "
            f"cloud_keys={len(tl['cloud'][0])} star_bright_keys={len(tl['star_bright'][0])} "
            f"sunset_keys={len(tl['sunset'][0])} fog_keys={len(tl['fog'][0])} "
            f"sky_light_color_keys={len(tl['skylight_color'][0])} "
            f"sky_light_factor_keys={len(tl['skylight_factor'][0])} "
            f"sky_light_level_keys={len(tl['skylight_level'][0])} "
            f"bees_keys={len(tl['bees'][0])} bezier={tl['bezier']}"
        )
        return 0
    with open(OUT, "w", encoding="utf-8") as f:
        f.write(text)
    print(
        f"wrote {OUT}: {len(text.splitlines())} lines, {len(text.encode())} bytes, "
        f"cloud_opaque={opaque}, full_moon_sum={moon_sum}, stars={nstars}/{STAR_ATTEMPTS}, "
        f"star_quads={nquads}"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
