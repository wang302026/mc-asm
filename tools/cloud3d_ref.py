#!/usr/bin/env python3
"""Independent reference for official 26.3 CloudRenderer mesh generation.

Port of:
  net/minecraft/client/renderer/CloudRenderer.java
  net/minecraft/client/renderer/CloudRenderer.TextureData (cells)
  net/minecraft/client/renderer/CloudRenderer.buildMesh / buildExtrudedCell
  net/minecraft/client/renderer/CloudRenderer.prepare (offset/wrap/relative pos)

Source texture: 26.3 assets/minecraft/textures/environment/clouds.png.
Only alpha >= 10 cells are non-empty (CloudRenderer.isCellEmpty).
Output face record matches src/cloud3d.asm: <hhI (relX, relZ, dirAndFlags)
and FNV-1a 64 is computed over the little-endian 8-byte records in emit order.
"""
import math
import os
import struct
import sys
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ANALYSIS = os.path.join(os.path.dirname(ROOT), "mc-26.3-analysis")
CLOUDS = os.path.join(ANALYSIS, "src/assets/minecraft/textures/environment/clouds.png")

FLAG_MASK_DIR = 7
FLAG_INSIDE = 16
FLAG_USE_TOP = 32
DOWN, UP, NORTH, SOUTH, WEST, EAST = range(6)
ABOVE, INSIDE, BELOW = range(3)

_im = Image.open(CLOUDS).convert("RGBA")
_w, _h = _im.size
_px = _im.load()
MASK = [[1 if _px[x, y][3] >= 10 else 0 for x in range(_w)] for y in range(_h)]


def empty(cx, cz):
    return MASK[cz & 255][cx & 255] == 0


def build_mesh(center_x, center_z, radius, relpos, extrude):
    faces = []

    def emit(x, z, df):
        faces.append((x, z, df & 0xffffffff))

    def try_cell(x, z):
        if empty(center_x + x, center_z + z):
            return
        if not extrude:
            emit(x, z, DOWN | FLAG_USE_TOP)
            return
        if relpos != BELOW:
            emit(x, z, UP)
        if relpos != ABOVE:
            emit(x, z, DOWN)
        if empty(center_x + x, center_z + z - 1) and z > 0:
            emit(x, z, NORTH)
        if empty(center_x + x, center_z + z + 1) and z < 0:
            emit(x, z, SOUTH)
        if empty(center_x + x - 1, center_z + z) and x > 0:
            emit(x, z, WEST)
        if empty(center_x + x + 1, center_z + z) and x < 0:
            emit(x, z, EAST)
        if abs(x) <= 1 and abs(z) <= 1:
            for d in range(6):
                emit(x, z, d | FLAG_INSIDE)

    for ring in range(0, 2 * radius + 1):
        for rx in range(-ring, ring + 1):
            rz = ring - abs(rx)
            if rz < 0 or rz > radius:
                continue
            if rx * rx + rz * rz > radius * radius:
                continue
            if rz != 0:
                try_cell(rx, -rz)
            try_cell(rx, rz)
    return faces


def mesh_hash(faces):
    h = 0xcbf29ce484222325
    for f in faces:
        for b in struct.pack("<hhI", *f):
            h ^= b
            h = (h * 1099511628211) & 0xffffffffffffffff
    return h


def _floor(v):
    return math.floor(v)


def prepare(camx, camy, camz, game_time, range_chunks):
    # CloudRenderer.prepare uses double for cloudX/cloudZ, float for cell size
    # constants.  Match the double preparation math.
    cloud_offset = (game_time % (256 * 400)) + 0.0
    cloud_x = camx + cloud_offset * 0.030000001
    cloud_z = camz + 3.96
    tex_blocks = 256 * 12.0
    cloud_x -= _floor(cloud_x / tex_blocks) * tex_blocks
    cloud_z -= _floor(cloud_z / tex_blocks) * tex_blocks
    cell_x = _floor(cloud_x / 12.0)
    cell_z = _floor(cloud_z / 12.0)
    x_in = cloud_x - cell_x * 12.0
    z_in = cloud_z - cell_z * 12.0
    bottom = 192.33
    rel_bottom = bottom - camy
    top = rel_bottom + 4.0
    if top < 0.0:
        relpos = ABOVE
    elif rel_bottom > 0.0:
        relpos = BELOW
    else:
        relpos = INSIDE
    radius = (range_chunks * 16 + 11) // 12
    fog_end = min(float(range_chunks * 16), 2048.0)
    return {
        "center_x": cell_x, "center_z": cell_z, "radius": radius,
        "relpos": relpos, "x_in": x_in, "z_in": z_in,
        "bottom": bottom, "fog_end": fog_end, "offset": cloud_offset,
    }


def main():
    args = sys.argv[1:]
    if args and args[0] == "mesh":
        cx, cz, r, rp, ex = map(int, args[1:6])
        faces = build_mesh(cx, cz, r, rp, ex)
        print(f"faces={len(faces)} fnv=0x{mesh_hash(faces):016x}")
        if faces:
            print("first=" + ",".join(f"({x},{z},0x{df:x})" for x, z, df in faces[:6]))
        return
    if args and args[0] == "prep":
        cx, cy, cz = map(float, args[1:4])
        gt, rg = int(args[4]), int(args[5])
        p = prepare(cx, cy, cz, gt, rg)
        for k, v in p.items():
            print(f"{k}={v!r}")
        return
    cases = [
        (0, 0, 8, BELOW, 1), (0, 0, 16, BELOW, 1), (0, 0, 32, BELOW, 1),
        (0, 0, 16, ABOVE, 1), (0, 0, 16, INSIDE, 1),
        (0, 0, 16, BELOW, 0), (255, 255, 16, BELOW, 1), (-1, -1, 16, BELOW, 1),
        (17, 42, 22, BELOW, 1), (17, 42, 22, BELOW, 0),
    ]
    for c in cases:
        f = build_mesh(*c)
        print(c, len(f), f"0x{mesh_hash(f):016x}", (f[0] if f else None))
    for cp in [(8.5, 64.0, -3.25, 12345, 16), (0.0, 70.0, 0.0, 0, 32),
               (-100.5, 64.0, 50.25, -250, 128), (1.0, 190.0, 2.0, 18000, 2),
               (1.0, 194.0, 2.0, 12542, 16)]:
        print(cp, prepare(*cp))


if __name__ == "__main__":
    main()