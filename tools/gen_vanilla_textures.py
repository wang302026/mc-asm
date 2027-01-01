#!/usr/bin/env python3
"""Generate src/vanilla_textures.asm from the local Minecraft 26.3 resource pack.

This is an authoring-time generator: it extracts the 32 official 16x16 block
textures used by the software renderer (grass top/side are pre-tinted with the
plains grass colormap; oak leaves are tinted with the plains foliage colormap
and keep their 84-pixel alpha cutout).  Runtime stays pure x86-64 assembly.

Usage:
  python3 tools/gen_vanilla_textures.py            # rewrite src/vanilla_textures.asm
  python3 tools/gen_vanilla_textures.py --check    # exit 1 if output differs
"""
import argparse
import os
import sys
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DEFAULT_ASSETS = os.path.normpath(os.path.join(ROOT, "..", "mc-26.3-analysis", "src", "assets", "minecraft", "textures"))

# Biome water_color for plains (data/minecraft/worldgen/biome/plains.json).
WATER_COLOR = (0x3F, 0x76, 0xE4)

# Texture id -> (asset path relative to textures/, tint mode)
# tint modes: none, grass, foliage, water
TEXTURES = [
    ("grass_top",      "block/grass_block_top.png",  "grass"),
    ("grass_side",     "block/grass_block_side.png", "none"),
    ("dirt",           "block/dirt.png",             "none"),
    ("stone",          "block/stone.png",            "none"),
    ("bedrock",        "block/bedrock.png",          "none"),
    ("sand",           "block/sand.png",             "none"),
    ("water_frame0",   "block/water_still.png",      "water"),
    ("snow",           "block/snow.png",             "none"),
    ("oak_log_top",    "block/oak_log_top.png",      "none"),
    ("oak_log_side",   "block/oak_log.png",          "none"),
    ("oak_leaves",     "block/oak_leaves.png",       "foliage"),
    ("gravel",         "block/gravel.png",           "none"),
    ("granite",        "block/granite.png",          "none"),
    ("andesite",       "block/andesite.png",         "none"),
    ("diorite",        "block/diorite.png",          "none"),
    ("clay",           "block/clay.png",             "none"),
    # Slice 55: 16 dimension / structure / ore block textures (ids 16..31)
    ("netherrack",     "block/netherrack.png",       "none"),
    ("soul_sand",      "block/soul_sand.png",        "none"),
    ("nether_bricks",  "block/nether_bricks.png",    "none"),
    ("lava_frame0",    "block/lava_still.png",       "none"),
    ("end_stone",      "block/end_stone.png",        "none"),
    ("obsidian",       "block/obsidian.png",         "none"),
    ("beacon",         "block/beacon.png",           "none"),
    ("coal_ore",       "block/coal_ore.png",         "none"),
    ("iron_ore",       "block/iron_ore.png",         "none"),
    ("gold_ore",       "block/gold_ore.png",         "none"),
    ("diamond_ore",    "block/diamond_ore.png",      "none"),
    ("nether_portal",  "block/nether_portal.png",    "none"),
    ("glass",          "block/glass.png",            "none"),
    ("glowstone",      "block/glowstone.png",        "none"),
    ("quartz_block",   "block/quartz_block_side.png","none"),
    ("end_frame_side", "block/end_portal_frame_side.png", "none"),
]

# Slice 64: official structure-template block textures (ids 32..93).
# Names match the official block id suffix used by tools/gen_structure_templates.py.
EXTRA_TEXTURES = [
    ("oak_planks",             "block/oak_planks.png",              "none"),
    ("birch_planks",           "block/birch_planks.png",            "none"),
    ("spruce_planks",          "block/spruce_planks.png",           "none"),
    ("dark_oak_planks",        "block/dark_oak_planks.png",         "none"),
    ("dark_oak_log",           "block/dark_oak_log.png",            "none"),
    ("cobblestone",            "block/cobblestone.png",             "none"),
    ("mossy_cobblestone",      "block/mossy_cobblestone.png",       "none"),
    ("stone_bricks",           "block/stone_bricks.png",            "none"),
    ("mossy_stone_bricks",     "block/mossy_stone_bricks.png",      "none"),
    ("cracked_stone_bricks",   "block/cracked_stone_bricks.png",    "none"),
    ("chiseled_stone_bricks",  "block/chiseled_stone_bricks.png",   "none"),
    ("deepslate_bricks",       "block/deepslate_bricks.png",        "none"),
    ("cobbled_deepslate",      "block/cobbled_deepslate.png",       "none"),
    ("deepslate_tiles",        "block/deepslate_tiles.png",         "none"),
    ("chiseled_deepslate",     "block/chiseled_deepslate.png",      "none"),
    ("tuff_bricks",            "block/tuff_bricks.png",             "none"),
    ("polished_tuff",          "block/polished_tuff.png",           "none"),
    ("chiseled_tuff",          "block/chiseled_tuff.png",           "none"),
    ("chiseled_tuff_bricks",   "block/chiseled_tuff_bricks.png",    "none"),
    ("mud_bricks",             "block/mud_bricks.png",              "none"),
    ("purpur_block",           "block/purpur_block.png",            "none"),
    ("purpur_pillar",          "block/purpur_pillar_side.png",      "none"),
    ("end_stone_bricks",       "block/end_stone_bricks.png",        "none"),
    ("chest",                  "entity/chest/normal.png",           "none"),
    ("spawner",                "block/spawner.png",                 "none"),
    ("crafting_table",         "block/crafting_table_front.png",    "none"),
    ("furnace",                "block/furnace_front.png",           "none"),
    ("barrel",                 "block/barrel_side.png",             "none"),
    ("ice",                    "block/ice.png",                     "none"),
    ("packed_ice",             "block/packed_ice.png",              "none"),
    ("blue_ice",               "block/blue_ice.png",                "none"),
    ("bone_block",             "block/bone_block_side.png",         "none"),
    ("gold_block",             "block/gold_block.png",              "none"),
    ("sea_lantern",            "block/sea_lantern.png",             "none"),
    ("magma",                  "block/magma.png",                   "none"),
    ("blue_terracotta",        "block/blue_terracotta.png",         "none"),
    ("terracotta",             "block/terracotta.png",              "none"),
    ("red_terracotta",         "block/red_terracotta.png",          "none"),
    ("yellow_glazed_terracotta","block/yellow_glazed_terracotta.png","none"),
    ("sandstone",              "block/sandstone.png",               "none"),
    ("cut_sandstone",          "block/cut_sandstone.png",           "none"),
    ("copper_block",           "block/copper_block.png",            "none"),
    ("oxidized_copper",        "block/oxidized_copper.png",         "none"),
    ("chiseled_copper",        "block/chiseled_copper.png",         "none"),
    ("copper_bulb",            "block/copper_bulb.png",             "none"),
    ("cobweb",                 "block/cobweb.png",                  "none"),
    ("torch",                  "block/torch.png",                   "none"),
    ("ladder",                 "block/ladder.png",                  "none"),
    ("brewing_stand",          "block/brewing_stand.png",           "none"),
    ("campfire",               "block/campfire_log.png",            "none"),
    ("end_rod",                "block/end_rod.png",                 "none"),
    ("iron_bars",              "block/iron_bars.png",               "none"),
    ("white_wool",             "block/white_wool.png",              "none"),
    ("magenta_wool",           "block/magenta_wool.png",            "none"),
    ("light_gray_wool",        "block/light_gray_wool.png",         "none"),
    ("red_wool",               "block/red_wool.png",                "none"),
    ("polished_andesite",      "block/polished_andesite.png",       "none"),
    ("dirt_path",              "block/dirt_path_top.png",           "none"),
    ("trial_spawner",          "block/trial_spawner_side_inactive.png", "none"),
    ("vault",                  "block/vault_front_off.png",         "none"),
    ("cauldron",               "block/cauldron_side.png",           "none"),
    ("copper_grate",           "block/copper_grate.png",            "none"),
]
TEXTURES = TEXTURES + EXTRA_TEXTURES


def colormap_color(path, temp, rain):
    """ColorMapColorUtil.get(temp, rain): x=(1-temp)*255, y=(1-rain*temp)*255."""
    im = Image.open(path).convert("RGB")
    x = int((1.0 - temp) * 255.0)
    y = int((1.0 - rain * temp) * 255.0)
    return im.getpixel((x, y))


def load_texture(path, tint_mode, colors):
    im = Image.open(path)
    if im.width < 16 or im.height < 16:
        raise ValueError(f"{path}: expected at least 16x16, got {im.size}")
    # water_still.png is a vertical animation strip; frame 0 is the top 16 rows.
    im = im.crop((0, 0, 16, 16)).convert("RGBA")
    texels = []  # table order: v*16+u with v=15 = PNG top row, v=0 = PNG bottom row
    for v in range(15, -1, -1):
        png_y = 15 - v
        for u in range(16):
            r, g, b, a = im.getpixel((u, png_y))
            if tint_mode == "grass":
                tr, tg, tb = colors["grass"]
                r = (r * tr + 127) // 255
                g = (g * tg + 127) // 255
                b = (b * tb + 127) // 255
            elif tint_mode == "water":
                tr, tg, tb = WATER_COLOR
                r = (r * tr + 127) // 255
                g = (g * tg + 127) // 255
                b = (b * tb + 127) // 255
            elif tint_mode == "foliage":
                tr, tg, tb = colors["foliage"]
                if a == 0:
                    # Keep a non-zero leaf shadow colour for RGB-only icon paths;
                    # alpha=0 still marks the texel as a cutout in the renderer.
                    r, g, b = ((120 * tr + 127) // 255,
                               (120 * tg + 127) // 255,
                               (120 * tb + 127) // 255)
                else:
                    r = (r * tr + 127) // 255
                    g = (g * tg + 127) // 255
                    b = (b * tb + 127) // 255
            texels.append((a << 24) | (r << 16) | (g << 8) | b)
    return texels


def downsample(grid, size):
    """Box downsample RGBA grid (top-down row-major) by 2; alpha=max (keep cutout)."""
    ns = size // 2
    out = []
    for r in range(ns):
        for c in range(ns):
            px = [grid[(2 * r + dr) * size + (2 * c + dc)] for dr in (0, 1) for dc in (0, 1)]
            a = max((p >> 24) & 255 for p in px)
            if a == 0:
                out.append(0)
                continue
            rr = sum((p >> 16) & 255 for p in px) // 4
            gg = sum((p >> 8) & 255 for p in px) // 4
            bb = sum(p & 255 for p in px) // 4
            out.append((a << 24) | (rr << 16) | (gg << 8) | bb)
    return out


def emit_rows(lines, grid, size):
    # Memory layout: address index = v*size + u; v=0 bottom row ... v=size-1 top row.
    for v in range(size):
        row_top = size - 1 - v
        row = grid[row_top * size:(row_top + 1) * size]
        hexes = ", ".join(f"0x{x:08X}" for x in row)
        lines.append(f"    .long {hexes}    # v={v}")


def build_asm(textures_dir):
    grass_col = colormap_color(os.path.join(textures_dir, "colormap", "grass.png"), 0.8, 0.4)
    foliage_col = colormap_color(os.path.join(textures_dir, "colormap", "foliage.png"), 0.8, 0.4)
    colors = {"grass": grass_col, "foliage": foliage_col}
    all_mips = []
    lines = []
    lines.append(".intel_syntax noprefix")
    lines.append("")
    lines.append("# ---------------------------------------------------------------------------")
    lines.append("# Slice 36 - Official Minecraft 26.3 16x16 block texture bank (generated)")
    lines.append("#")
    lines.append("# Generated by tools/gen_vanilla_textures.py from the local 26.3 assets.")
    lines.append("# Do not edit by hand; rerun the generator (verify.sh checks freshness).")
    lines.append("#")
    lines.append(f"# Plains tint: grass={grass_col} foliage={foliage_col} water={WATER_COLOR}")
    lines.append("# Bank layout: 95 textures x 256 texels x 4 bytes (0xAARRGGBB),")
    lines.append("# address index = texture_id*1024 + (v*16+u)*4; v=0 bottom, v=15 top.")
    lines.append("# ---------------------------------------------------------------------------")
    lines.append("")
    lines.append(".section .rodata")
    lines.append(".align 16")
    lines.append(".global vt_texture_bank")
    lines.append(".type vt_texture_bank, @object")
    lines.append("vt_texture_bank:")
    for tid, (name, rel, tint) in enumerate(TEXTURES):
        grid = load_texture(os.path.join(textures_dir, rel), tint, colors)
        assert len(grid) == 256
        mips = []
        cur = grid
        for _ in range(4):
            cur = downsample(cur, int(len(cur) ** 0.5))
            mips.append(cur)
        all_mips.append(mips)
        lines.append(f"    # tex {tid:2d} {name} ({rel}, tint={tint})")
        emit_rows(lines, grid, 16)
    lines.append(".size vt_texture_bank, . - vt_texture_bank")
    lines.append("")
    lines.append(".align 16")
    lines.append(".global vt_mip_bank")
    lines.append(".type vt_mip_bank, @object")
    lines.append("vt_mip_bank:")
    lines.append("# Per-texture 1024-byte mip slot: lod1 8x8@0, lod2 4x4@256,")
    lines.append("# lod3 2x2@320, lod4 1x1@336, remaining bytes zero padding.")
    for tid, (name, rel, tint) in enumerate(TEXTURES):
        lines.append(f"    # tex {tid:2d} mips: {name}")
        for mip_idx, mip in enumerate(all_mips[tid]):
            size = 16 >> (mip_idx + 1)
            emit_rows(lines, mip, size)
        lines.append("    .zero 684                      # pad slot to 1024 bytes")
    lines.append(".size vt_mip_bank, . - vt_mip_bank")
    lines.append("")
    lines.append(".section .rodata")
    lines.append(".align 4")
    lines.append("vt_lod_offsets:")
    lines.append("    .long 0, 0, 256, 320, 336")
    lines.append("")
    lines.append(".section .text")
    lines.append("# vt_texel_rgba(edi=tex_id 0..127, esi=u 0..15, edx=v 0..15) -> eax 0xAARRGGBB")
    lines.append(".global vt_texel_rgba")
    lines.append(".type vt_texel_rgba, @function")
    lines.append("vt_texel_rgba:")
    lines.append("    and     edi, 127")
    lines.append("    and     esi, 15")
    lines.append("    and     edx, 15")
    lines.append("    shl     edi, 10                 # tex_id * 1024")
    lines.append("    shl     edx, 6                  # v * 16 * 4")
    lines.append("    shl     esi, 2                  # u * 4")
    lines.append("    lea     rax, [rip + vt_texture_bank]")
    lines.append("    add     rax, rdi")
    lines.append("    add     edx, esi")
    lines.append("    mov     eax, dword ptr [rax + rdx]")
    lines.append("    ret")
    lines.append(".size vt_texel_rgba, . - vt_texel_rgba")
    lines.append("")
    lines.append("# vt_texel_rgba_lod(edi=tex_id, esi=u, edx=v, ecx=lod 0..4) -> eax 0xAARRGGBB")
    lines.append(".global vt_texel_rgba_lod")
    lines.append(".type vt_texel_rgba_lod, @function")
    lines.append("vt_texel_rgba_lod:")
    lines.append("    test    ecx, ecx")
    lines.append("    jle     vt_texel_rgba")
    lines.append("    cmp     ecx, 4")
    lines.append("    jle     .Lvtl_ok")
    lines.append("    mov     ecx, 4")
    lines.append(".Lvtl_ok:")
    lines.append("    mov     r8d, ecx")
    lines.append("    and     edi, 127")
    lines.append("    shr     esi, cl")
    lines.append("    shr     edx, cl")
    lines.append("    mov     eax, 16")
    lines.append("    shr     eax, cl                 # size = 16 >> lod")
    lines.append("    imul    edx, eax")
    lines.append("    add     edx, esi")
    lines.append("    shl     edx, 2")
    lines.append("    lea     rcx, [rip + vt_lod_offsets]")
    lines.append("    mov     ecx, dword ptr [rcx + r8*4]")
    lines.append("    add     edx, ecx")
    lines.append("    shl     edi, 10")
    lines.append("    add     edx, edi")
    lines.append("    lea     rax, [rip + vt_mip_bank]")
    lines.append("    mov     eax, dword ptr [rax + rdx]")
    lines.append("    ret")
    lines.append(".size vt_texel_rgba_lod, . - vt_texel_rgba_lod")
    lines.append("")
    lines.append(".section .note.GNU-stack,\"\",@progbits")
    lines.append("")
    return "\n".join(lines), colors


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--textures", default=os.environ.get("MC263_TEXTURES", DEFAULT_ASSETS))
    ap.add_argument("--out", default=os.path.join(ROOT, "src", "vanilla_textures.asm"))
    ap.add_argument("--check", action="store_true")
    args = ap.parse_args()
    text, colors = build_asm(args.textures)
    if args.check:
        if not os.path.exists(args.out):
            print(f"missing {args.out}", file=sys.stderr)
            return 1
        with open(args.out, "r", encoding="utf-8") as f:
            old = f.read()
        if old != text:
            print(f"{args.out} is stale; rerun tools/gen_vanilla_textures.py", file=sys.stderr)
            return 1
        print(f"OK: {args.out} matches official 26.3 textures (grass={colors['grass']} foliage={colors['foliage']})")
        return 0
    with open(args.out, "w", encoding="utf-8") as f:
        f.write(text)
    print(f"wrote {args.out} ({len(text.splitlines())} lines, {len(TEXTURES)} textures)")
    return 0


if __name__ == "__main__":
    sys.exit(main())