#!/usr/bin/env python3
"""Generate src/vanilla_gui.asm from the local Minecraft 26.3 GUI/font assets.

Authoring-time generator (runtime stays pure x86-64 assembly):
  * official HUD sprites: hotbar (182x22), hotbar_selection (24x23),
    crosshair (15x15), inventory panel (176x166 cropped from inventory.png),
    offhand left/right slots (29x24 each, Slice 53 dual-wield HUD);
  * official font/ascii.png glyph coverage (128x48 crop, rows 2..7) and
    per-character advances computed like BitmapProvider.getActualGlyphWidth;
  * official Steve front paper doll (32x64) for the inventory player preview;
  * 16 isometric 16x16 block inventory icons (vanilla 3-face cube: top 1.0,
    left 0.8, right 0.6 shading) built from the same official 16x16 block
    textures and plains biome tints as gen_vanilla_textures.py;
  * a 512-byte block-state -> icon-id table.

Usage:
  python3 tools/gen_vanilla_gui.py            # rewrite src/vanilla_gui.asm
  python3 tools/gen_vanilla_gui.py --check    # exit 1 if output differs
"""
import argparse
import os
import sys
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DEFAULT_ASSETS = os.path.normpath(os.path.join(ROOT, "..", "mc-26.3-analysis", "src", "assets", "minecraft", "textures"))
OUT_PATH = os.path.join(ROOT, "src", "vanilla_gui.asm")

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gen_vanilla_textures import TEXTURES, WATER_COLOR, colormap_color, load_texture

# state -> icon id (same state semantics as world_shader.asm)
STATE_ICONS = {
    6: 0,        # grass block
    310: 2,      # dirt
    1: 3, 311: 3,  # stone / deep stone variant
    0xFFFF: 4,   # bedrock
    4: 5,        # sand
    3: 6,        # water
    300: 9,      # oak log
    301: 10,     # oak leaves
    313: 11,     # gravel
    314: 7,      # snow
    315: 12,     # granite
    316: 13,     # andesite
    317: 14,     # diorite
    318: 15,     # clay
}

# icon id -> (top texture id, side texture id)
ICON_FACES = [
    (0, 1),   # 0 grass block: tinted grass top + baked grass side
    (0, 1),   # 1 grass side alias
    (2, 2),   # 2 dirt
    (3, 3),   # 3 stone
    (4, 4),   # 4 bedrock
    (5, 5),   # 5 sand
    (6, 6),   # 6 water
    (7, 7),   # 7 snow
    (8, 8),   # 8 oak log top alias
    (8, 9),   # 9 oak log
    (10, 10), # 10 oak leaves
    (11, 11), # 11 gravel
    (12, 12), # 12 granite
    (13, 13), # 13 andesite
    (14, 14), # 14 diorite
    (15, 15), # 15 clay
]


def texel(grid, u, png_y):
    """Sample a bottom-up texel grid at PNG top-down coordinates."""
    u = max(0, min(15, u))
    png_y = max(0, min(15, png_y))
    return grid[(15 - png_y) * 16 + u]


def shade_pixel(argb, percent):
    if ((argb >> 24) & 255) < 128:
        return 0
    r = ((argb >> 16) & 255) * percent // 100
    g = ((argb >> 8) & 255) * percent // 100
    b = (argb & 255) * percent // 100
    return 0xFF000000 | (r << 16) | (g << 8) | b


def build_icon(top_grid, side_grid):
    """Build a 16x16 top-down isometric cube icon (vanilla-like item model)."""
    out = []
    for py in range(16):
        for px in range(16):
            cx = px + 0.5
            cy = py + 0.5
            color = 0
            # top diamond: (0,4)-(7.5,0)-(15,4)-(7.5,8)
            dy = cy - 4.0
            a = cx / 7.5
            b = dy / 4.0
            s = (a - b) / 2.0
            t = (a + b) / 2.0
            if -0.04 <= s <= 1.04 and -0.04 <= t <= 1.04:
                u = int(s * 16)
                v = int(t * 16)
                color = shade_pixel(texel(top_grid, u, v), 100)
            else:
                # left face: (0,4)-(7.5,8)-(7.5,16)-(0,12)
                if cx <= 7.5:
                    s = cx / 7.5
                    t = (cy - 4.0 - 4.0 * s) / 8.0
                    if 0.0 <= s <= 1.0 and 0.0 <= t <= 1.0:
                        u = int(s * 16)
                        v = int(t * 16)
                        color = shade_pixel(texel(side_grid, u, v), 80)
                else:
                    # right face: (7.5,8)-(15,4)-(15,12)-(7.5,16)
                    s = (cx - 7.5) / 7.5
                    t = (cy - 8.0 + 4.0 * s) / 8.0
                    if 0.0 <= s <= 1.0 and 0.0 <= t <= 1.0:
                        u = int(s * 16)
                        v = int(t * 16)
                        color = shade_pixel(texel(side_grid, u, v), 60)
            out.append(color)
    return out


def emit_longs(lines, label, data, width):
    lines.append(f".global {label}")
    lines.append(f".type {label}, @object")
    lines.append(f"{label}:")
    per = 8
    for i in range(0, len(data), per):
        chunk = data[i:i + per]
        lines.append("    .long " + ", ".join(f"0x{x:08X}" for x in chunk))
    lines.append(f".size {label}, . - {label}")
    lines.append("")


def load_sprite(path, crop=None):
    im = Image.open(path).convert("RGBA")
    if crop is not None:
        im = im.crop(crop)
    # top-down row-major RGBA
    return [((a << 24) | (r << 16) | (g << 8) | b)
            for (r, g, b, a) in im.getdata()]


def build_ascii(path):
    im = Image.open(path).convert("RGBA")
    # ASCII 32..126 is in grid rows 2..7 (16 cols x 6 rows, cells 8x8) -> y 16..63
    crop = im.crop((0, 16, 128, 64))
    alpha = []
    for (r, g, b, a) in crop.getdata():
        alpha.append(1 if a >= 128 else 0)
    widths = []
    for code in range(32, 127):
        idx = code - 32
        cell_x = (idx % 16) * 8
        cell_y = (idx // 16) * 8
        actual = 0
        for col in range(7, -1, -1):
            hit = False
            for row in range(8):
                if alpha[(cell_y + row) * 128 + cell_x + col]:
                    hit = True
                    break
            if hit:
                actual = col + 1
                break
        advance = actual + 1 if actual > 0 else 1
        if code == 32:
            advance = 4  # include/space.json: space advances 4 pixels
        widths.append(advance)
    return alpha, widths


def build_player_sprite(skin_path):
    """Front-facing official Steve paper doll (16x32) scaled 2x -> 32x64."""
    im = Image.open(skin_path).convert("RGBA")
    doll = Image.new("RGBA", (16, 32), (0, 0, 0, 0))
    doll.paste(im.crop((8, 8, 16, 16)), (4, 0))     # head front
    doll.paste(im.crop((20, 20, 28, 32)), (4, 8))   # body front
    doll.paste(im.crop((44, 20, 48, 32)), (0, 8))   # right arm front
    doll.paste(im.crop((36, 52, 40, 64)), (12, 8))  # left arm front
    doll.paste(im.crop((4, 20, 8, 32)), (4, 20))    # right leg front
    doll.paste(im.crop((20, 52, 24, 64)), (8, 20))  # left leg front
    big = doll.resize((32, 64), Image.NEAREST)
    return [((a << 24) | (r << 16) | (g << 8) | b)
            for (r, g, b, a) in big.getdata()]


def build_asm(assets_dir):
    grass_col = colormap_color(os.path.join(assets_dir, "colormap", "grass.png"), 0.8, 0.4)
    foliage_col = colormap_color(os.path.join(assets_dir, "colormap", "foliage.png"), 0.8, 0.4)
    colors = {"grass": grass_col, "foliage": foliage_col}
    grids = [load_texture(os.path.join(assets_dir, rel), tint, colors) for _, rel, tint in TEXTURES]

    icons = []
    for top_id, side_id in ICON_FACES:
        icons.extend(build_icon(grids[top_id], grids[side_id]))

    state_icons = [255] * 512
    for state, icon in STATE_ICONS.items():
        if 0 <= state < 512:
            state_icons[state] = icon

    hotbar = load_sprite(os.path.join(assets_dir, "gui", "sprites", "hud", "hotbar.png"))
    hotsel = load_sprite(os.path.join(assets_dir, "gui", "sprites", "hud", "hotbar_selection.png"))
    crosshair = load_sprite(os.path.join(assets_dir, "gui", "sprites", "hud", "crosshair.png"))
    offhand_l = load_sprite(os.path.join(assets_dir, "gui", "sprites", "hud", "hotbar_offhand_left.png"))
    offhand_r = load_sprite(os.path.join(assets_dir, "gui", "sprites", "hud", "hotbar_offhand_right.png"))
    inventory = load_sprite(os.path.join(assets_dir, "gui", "container", "inventory.png"), (0, 0, 176, 166))
    ascii_alpha, ascii_widths = build_ascii(os.path.join(assets_dir, "font", "ascii.png"))
    player = build_player_sprite(os.path.join(assets_dir, "entity", "player", "wide", "steve.png"))

    lines = []
    lines.append(".intel_syntax noprefix")
    lines.append("")
    lines.append("# ---------------------------------------------------------------------------")
    lines.append("# Slice 37 - Official Minecraft 26.3 GUI sprites, ASCII font and isometric icons")
    lines.append("# Generated by tools/gen_vanilla_gui.py from the local 26.3 assets.")
    lines.append("# Do not edit by hand; rerun the generator (verify.sh checks freshness).")
    lines.append("# ---------------------------------------------------------------------------")
    lines.append("")
    lines.append(".section .rodata")
    lines.append("")

    emit_longs(lines, "vg_hotbar_data", hotbar, 182)
    emit_longs(lines, "vg_hotbar_sel_data", hotsel, 24)
    emit_longs(lines, "vg_crosshair_data", crosshair, 15)
    emit_longs(lines, "vg_hotbar_offhand_left_data", offhand_l, 29)
    emit_longs(lines, "vg_hotbar_offhand_right_data", offhand_r, 29)
    emit_longs(lines, "vg_inventory_data", inventory, 176)
    emit_longs(lines, "vg_icon_bank", icons, 16)
    emit_longs(lines, "vg_player_sprite_data", player, 32)

    lines.append("# ASCII font coverage: 128x48 crop (rows 2..7 of font/ascii.png);")
    lines.append("# indexed as ((cell_row*8 + py) * 128) + (cell_col*8 + px).")
    lines.append(".global vg_ascii_alpha_data")
    lines.append(".type vg_ascii_alpha_data, @object")
    lines.append("vg_ascii_alpha_data:")
    for i in range(0, len(ascii_alpha), 32):
        lines.append("    .byte " + ", ".join(str(x) for x in ascii_alpha[i:i + 32]))
    lines.append(".size vg_ascii_alpha_data, . - vg_ascii_alpha_data")
    lines.append("")

    lines.append("# ASCII glyph advance width (pixels) for chars 32..126.")
    lines.append(".global vg_ascii_widths")
    lines.append(".type vg_ascii_widths, @object")
    lines.append("vg_ascii_widths:")
    for i in range(0, len(ascii_widths), 16):
        lines.append("    .byte " + ", ".join(str(x) for x in ascii_widths[i:i + 16]))
    lines.append(".size vg_ascii_widths, . - vg_ascii_widths")
    lines.append("")

    lines.append("# Block state -> isometric icon id; 255 means unknown (no icon).")
    lines.append(".global vg_state_icon_table")
    lines.append(".type vg_state_icon_table, @object")
    lines.append("vg_state_icon_table:")
    for i in range(0, len(state_icons), 16):
        lines.append("    .byte " + ", ".join(str(x) for x in state_icons[i:i + 16]))
    lines.append(".size vg_state_icon_table, . - vg_state_icon_table")
    lines.append("")

    lines.append(".section .text")
    lines.append("")
    lines.append("# vg_icon_for_state(edi=state) -> eax icon id 0..15 or 255")
    lines.append(".global vg_icon_for_state")
    lines.append(".type vg_icon_for_state, @function")
    lines.append("vg_icon_for_state:")
    lines.append("    cmp     edi, 512")
    lines.append("    jae     .Lvgis_unknown")
    lines.append("    lea     rax, [rip + vg_state_icon_table]")
    lines.append("    movzx   eax, byte ptr [rax + rdi]")
    lines.append("    ret")
    lines.append(".Lvgis_unknown:")
    lines.append("    mov     eax, 255")
    lines.append("    ret")
    lines.append(".size vg_icon_for_state, . - vg_icon_for_state")
    lines.append("")
    lines.append("# vg_ascii_width(edi=char) -> eax advance pixels (4 for space, 6 for '?')")
    lines.append(".global vg_ascii_width")
    lines.append(".type vg_ascii_width, @function")
    lines.append("vg_ascii_width:")
    lines.append("    cmp     edi, 32")
    lines.append("    jb      .Lvgaw_q")
    lines.append("    cmp     edi, 126")
    lines.append("    ja      .Lvgaw_q")
    lines.append("    jmp     .Lvgaw_ok")
    lines.append(".Lvgaw_q:")
    lines.append("    mov     edi, 63")
    lines.append(".Lvgaw_ok:")
    lines.append("    sub     edi, 32")
    lines.append("    lea     rax, [rip + vg_ascii_widths]")
    lines.append("    movzx   eax, byte ptr [rax + rdi]")
    lines.append("    ret")
    lines.append(".size vg_ascii_width, . - vg_ascii_width")
    lines.append("")
    lines.append(".section .note.GNU-stack,\"\",@progbits")
    lines.append("")
    return "\n".join(lines)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--assets", default=DEFAULT_ASSETS)
    ap.add_argument("--out", default=OUT_PATH)
    ap.add_argument("--check", action="store_true")
    args = ap.parse_args()
    asm = build_asm(args.assets)
    if args.check:
        try:
            old = open(args.out, encoding="utf-8").read()
        except FileNotFoundError:
            old = ""
        if old != asm:
            print(f"OUTDATED: {args.out} differs from generator output", file=sys.stderr)
            sys.exit(1)
        print(f"OK: {args.out} matches official 26.3 GUI/font assets")
        return
    with open(args.out, "w", encoding="utf-8") as fh:
        fh.write(asm)
    lines = asm.count("\n")
    print(f"wrote {args.out} ({lines} lines; 16 iso icons, 5 GUI sprites, ascii 95 glyphs)")


if __name__ == "__main__":
    main()
