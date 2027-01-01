#!/usr/bin/env python3
"""Slice 64 B2 generator: official 26.3 structure NBT templates -> mc-asm data table.

Reads the local client-26.3.jar, decodes selected data/minecraft/structure/**/*.nbt
templates (single-chunk-sized pieces, 13 structure sets), maps official block ids
to mc-asm block-state ids (0..15 base / 300..335 legacy / 336..397 Slice 64
texture states = texture_id+304), and emits src/structure_template_data.asm plus
docs/structure-templates.csv. Runtime stays pure x86-64 assembly.

Usage:
  python3 tools/gen_structure_templates.py            # rewrite asm + csv
  python3 tools/gen_structure_templates.py --check    # exit 1 if asm is stale
"""
import argparse, csv, gzip, io, os, struct, sys, zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
JAR = os.path.normpath(os.path.join(ROOT, "..", "mc-26.3-analysis", "client-26.3.jar"))
OUT_ASM = os.path.join(ROOT, "src", "structure_template_data.asm")
OUT_CSV = os.path.join(ROOT, "docs", "structure-templates.csv")
sys.path.insert(0, os.path.join(ROOT, "tools"))
from gen_vanilla_textures import TEXTURES as ALL_TEXTURES

TEX_ID = {name: i for i, (name, _rel, _tint) in enumerate(ALL_TEXTURES)}
# Official block-id suffix -> new texture name (state = 304 + TEX_ID[name]).
# All names here exist in EXTRA_TEXTURES (ids 32..93).
DIRECT = {
    "oak_planks": "oak_planks", "birch_planks": "birch_planks",
    "spruce_planks": "spruce_planks", "dark_oak_planks": "dark_oak_planks",
    "cobblestone": "cobblestone", "mossy_cobblestone": "mossy_cobblestone",
    "stone_bricks": "stone_bricks", "mossy_stone_bricks": "mossy_stone_bricks",
    "cracked_stone_bricks": "cracked_stone_bricks", "chiseled_stone_bricks": "chiseled_stone_bricks",
    "deepslate_bricks": "deepslate_bricks", "cobbled_deepslate": "cobbled_deepslate",
    "deepslate_tiles": "deepslate_tiles", "chiseled_deepslate": "chiseled_deepslate",
    "tuff_bricks": "tuff_bricks", "polished_tuff": "polished_tuff",
    "chiseled_tuff": "chiseled_tuff", "chiseled_tuff_bricks": "chiseled_tuff_bricks",
    "mud_bricks": "mud_bricks", "purpur_block": "purpur_block", "purpur_pillar": "purpur_pillar",
    "end_stone_bricks": "end_stone_bricks", "chest": "chest", "spawner": "spawner",
    "crafting_table": "crafting_table", "furnace": "furnace", "barrel": "barrel",
    "ice": "ice", "packed_ice": "packed_ice", "blue_ice": "blue_ice",
    "bone_block": "bone_block", "gold_block": "gold_block", "sea_lantern": "sea_lantern",
    "magma_block": "magma", "blue_terracotta": "blue_terracotta", "terracotta": "terracotta",
    "red_terracotta": "red_terracotta", "yellow_glazed_terracotta": "yellow_glazed_terracotta",
    "sandstone": "sandstone", "cut_sandstone": "cut_sandstone",
    "copper_block": "copper_block", "oxidized_copper": "oxidized_copper",
    "chiseled_copper": "chiseled_copper", "copper_bulb": "copper_bulb",
    "waxed_copper_block": "copper_block", "waxed_oxidized_copper": "oxidized_copper",
    "waxed_chiseled_copper": "chiseled_copper", "waxed_copper_bulb": "copper_bulb",
    "copper_grate": "copper_grate", "waxed_copper_grate": "copper_grate",
    "cherry_planks": "oak_planks", "bamboo_planks": "oak_planks", "jungle_planks": "oak_planks",
    "acacia_planks": "oak_planks", "mangrove_planks": "oak_planks", "crimson_planks": "oak_planks",
    "warped_planks": "oak_planks", "pale_oak_planks": "oak_planks",
    "dark_oak_log": "dark_oak_log",
    "cobweb": "cobweb", "torch": "torch", "wall_torch": "torch", "ladder": "ladder",
    "brewing_stand": "brewing_stand", "campfire": "campfire", "end_rod": "end_rod",
    "iron_bars": "iron_bars", "polished_andesite": "polished_andesite",
    "white_wool": "white_wool", "magenta_wool": "magenta_wool",
    "light_gray_wool": "light_gray_wool", "red_wool": "red_wool",
    "dirt_path": "dirt_path", "trial_spawner": "trial_spawner", "vault": "vault",
    "cauldron": "cauldron", "water_cauldron": "cauldron",
    "oxidized_copper_golem_statue": "oxidized_copper", "copper_golem_statue": "copper_block",
    "waxed_oxidized_copper_golem_statue": "oxidized_copper",
    "waxed_copper_golem_statue": "copper_block",
    "redstone_torch": "torch", "wall_redstone_torch": "torch", "soul_torch": "torch",
    "soul_wall_torch": "torch", "soul_campfire": "campfire",
    "lantern": "torch", "soul_lantern": "torch", "chain": "iron_bars",
    "flower_pot": "cauldron", "potted_poppy": "cauldron", "potted_fern": "cauldron",
    "potted_dandelion": "cauldron", "potted_oak_sapling": "cauldron",
    "redstone_wire": "cobweb", "lever": "torch", "tripwire": "cobweb",
    "tripwire_hook": "iron_bars", "stone_pressure_plate": "cobblestone",
    "oak_pressure_plate": "oak_planks", "spruce_pressure_plate": "spruce_planks",
    "red_bed": "red_wool", "white_bed": "white_wool", "blue_bed": "blue_terracotta",
    "yellow_bed": "yellow_glazed_terracotta", "cyan_bed": "blue_terracotta",
    "lime_bed": "white_wool", "orange_bed": "red_terracotta",
    "white_carpet": "white_wool", "magenta_carpet": "magenta_wool",
    "light_gray_carpet": "light_gray_wool", "red_carpet": "red_wool",
    "blue_carpet": "blue_terracotta", "red_banner": "red_wool", "yellow_banner": "yellow_glazed_terracotta",
    "white_banner": "white_wool", "magenta_banner": "magenta_wool", "blue_banner": "blue_terracotta",
    "oak_door": "oak_planks", "spruce_door": "spruce_planks", "dark_oak_door": "dark_oak_planks",
    "oak_trapdoor": "oak_planks", "spruce_trapdoor": "spruce_planks",
    "dark_oak_trapdoor": "dark_oak_planks", "oak_fence": "oak_planks",
    "oak_fence_gate": "oak_planks", "spruce_fence": "spruce_planks",
    "dark_oak_fence": "dark_oak_planks", "birch_fence": "birch_planks",
    "oak_sign": "oak_planks", "oak_wall_sign": "oak_planks",
    "spruce_sign": "spruce_planks", "spruce_wall_sign": "spruce_planks",
    "stone_brick_stairs": "stone_bricks", "stone_brick_slab": "stone_bricks",
    "mossy_stone_brick_stairs": "mossy_stone_bricks", "mossy_stone_brick_slab": "mossy_stone_bricks",
    "mossy_stone_brick_wall": "mossy_stone_bricks", "stone_brick_wall": "stone_bricks",
    "cobblestone_stairs": "cobblestone", "cobblestone_slab": "cobblestone",
    "cobblestone_wall": "cobblestone", "mossy_cobblestone_stairs": "mossy_cobblestone",
    "mossy_cobblestone_wall": "mossy_cobblestone", "mossy_cobblestone_slab": "mossy_cobblestone",
    "deepslate_brick_stairs": "deepslate_bricks", "deepslate_brick_slab": "deepslate_bricks",
    "deepslate_brick_wall": "deepslate_bricks", "deepslate_tile_stairs": "deepslate_tiles",
    "deepslate_tile_slab": "deepslate_tiles", "deepslate_tile_wall": "deepslate_tiles",
    "cobbled_deepslate_stairs": "cobbled_deepslate", "cobbled_deepslate_slab": "cobbled_deepslate",
    "cobbled_deepslate_wall": "cobbled_deepslate", "chiseled_deepslate": "chiseled_deepslate",
    "tuff_brick_stairs": "tuff_bricks", "tuff_brick_slab": "tuff_bricks", "tuff_brick_wall": "tuff_bricks",
    "polished_tuff_stairs": "polished_tuff", "polished_tuff_slab": "polished_tuff",
    "polished_tuff_wall": "polished_tuff", "tuff_stairs": "polished_tuff", "tuff_slab": "polished_tuff",
    "tuff_wall": "polished_tuff", "chiseled_tuff_bricks": "chiseled_tuff_bricks",
    "mud_brick_stairs": "mud_bricks", "mud_brick_slab": "mud_bricks", "mud_brick_wall": "mud_bricks",
    "purpur_stairs": "purpur_block", "purpur_slab": "purpur_block", "purpur_pillar": "purpur_pillar",
    "end_stone_brick_stairs": "end_stone_bricks", "end_stone_brick_slab": "end_stone_bricks",
    "end_stone_brick_wall": "end_stone_bricks", "sandstone_stairs": "sandstone",
    "sandstone_slab": "sandstone", "sandstone_wall": "sandstone", "cut_sandstone_slab": "cut_sandstone",
    "smooth_sandstone": "cut_sandstone", "smooth_sandstone_stairs": "cut_sandstone",
    "smooth_sandstone_slab": "cut_sandstone", "chiseled_sandstone": "sandstone",
    "red_sandstone": "sandstone", "red_sandstone_stairs": "sandstone",
    "red_sandstone_slab": "sandstone", "cut_red_sandstone": "cut_sandstone",
    "smooth_red_sandstone": "cut_sandstone", "terracotta": "terracotta",
    "white_terracotta": "terracotta", "orange_terracotta": "terracotta",
    "yellow_terracotta": "yellow_glazed_terracotta", "brown_terracotta": "terracotta",
    "light_gray_terracotta": "terracotta", "cyan_terracotta": "blue_terracotta",
    "black_terracotta": "terracotta", "gray_terracotta": "terracotta",
    "green_terracotta": "terracotta", "lime_terracotta": "terracotta",
    "pink_terracotta": "terracotta", "magenta_terracotta": "magenta_wool",
    "purple_terracotta": "terracotta", "blue_terracotta": "blue_terracotta",
    "light_blue_terracotta": "blue_terracotta", "red_terracotta": "red_terracotta",
    "copper_stairs": "copper_block", "copper_slab": "copper_block",
    "cut_copper": "copper_block", "cut_copper_stairs": "copper_block", "cut_copper_slab": "copper_block",
    "exposed_copper": "copper_block", "weathered_copper": "copper_block",
    "waxed_exposed_copper": "copper_block", "waxed_weathered_copper": "copper_block",
    "waxed_cut_copper": "copper_block", "waxed_cut_copper_stairs": "copper_block",
    "waxed_cut_copper_slab": "copper_block", "waxed_oxidized_cut_copper": "oxidized_copper",
    "waxed_oxidized_cut_copper_stairs": "oxidized_copper", "waxed_oxidized_cut_copper_slab": "oxidized_copper",
    "oxidized_cut_copper": "oxidized_copper", "oxidized_cut_copper_stairs": "oxidized_copper",
    "oxidized_cut_copper_slab": "oxidized_copper", "exposed_cut_copper": "copper_block",
    "exposed_cut_copper_stairs": "copper_block", "exposed_cut_copper_slab": "copper_block",
    "weathered_cut_copper": "copper_block", "weathered_cut_copper_stairs": "copper_block",
    "weathered_cut_copper_slab": "copper_block", "waxed_exposed_cut_copper": "copper_block",
    "waxed_weathered_cut_copper": "copper_block", "waxed_exposed_chiseled_copper": "chiseled_copper",
    "waxed_weathered_chiseled_copper": "chiseled_copper", "waxed_oxidized_chiseled_copper": "chiseled_copper",
    "exposed_chiseled_copper": "chiseled_copper", "weathered_chiseled_copper": "chiseled_copper",
    "oxidized_chiseled_copper": "chiseled_copper", "waxed_copper_grate": "copper_grate",
    "waxed_oxidized_copper_grate": "copper_grate", "oxidized_copper_grate": "copper_grate",
    "waxed_exposed_copper_grate": "copper_grate", "waxed_weathered_copper_grate": "copper_grate",
    "waxed_copper_bulb": "copper_bulb", "waxed_oxidized_copper_bulb": "copper_bulb",
    "oxidized_copper_bulb": "copper_bulb", "exposed_copper_bulb": "copper_bulb",
    "weathered_copper_bulb": "copper_bulb", "copper_door": "copper_block",
    "copper_trapdoor": "copper_block", "waxed_copper_door": "copper_block",
    "copper_lantern": "torch", "copper_chain": "iron_bars", "copper_bars": "iron_bars",
    "oxidized_copper_bars": "iron_bars", "weathered_copper_bars": "iron_bars",
    "exposed_copper_bars": "iron_bars", "waxed_copper_bars": "iron_bars",
    "glass": "glass", "glass_pane": "glass", "white_stained_glass": "glass",
    "white_stained_glass_pane": "glass", "light_gray_stained_glass": "glass",
    "brown_stained_glass": "glass", "brown_stained_glass_pane": "glass",
    "yellow_stained_glass": "glass", "red_stained_glass": "glass",
    "blue_stained_glass": "glass", "orange_stained_glass": "glass",
    "cyan_stained_glass": "glass", "magenta_stained_glass": "glass",
    "black_stained_glass": "glass", "gray_stained_glass": "glass",
    "lime_stained_glass": "glass", "pink_stained_glass": "glass",
    "purple_stained_glass": "glass", "green_stained_glass": "glass",
    "light_blue_stained_glass": "glass",
}
# Wood-family fallback: stairs/slabs/fences/walls/pressure plates map to planks.
WOOD_TO_PLANKS = {
    "oak": "oak_planks", "birch": "birch_planks", "spruce": "spruce_planks",
    "dark_oak": "dark_oak_planks", "cherry": "oak_planks", "bamboo": "oak_planks",
    "jungle": "oak_planks", "acacia": "oak_planks", "mangrove": "oak_planks",
    "crimson": "oak_planks", "warped": "oak_planks", "pale_oak": "oak_planks",
}
# Direct legacy/base states (not texture-id+304).
LEGACY = {
    "air": 0, "cave_air": 0, "void_air": 0, "structure_void": 0,
    "jigsaw": 0, "light": 0, "barrier": 0, "water": 3, "lava": 323,
    "grass_block": 6, "dirt": 310, "coarse_dirt": 310, "rooted_dirt": 310, "farmland": 310,
    "mud": 310, "soul_sand": 321, "soul_soil": 321, "sand": 4, "red_sand": 4,
    "gravel": 313, "snow_block": 314, "snow": 314, "powder_snow": 314,
    "stone": 1, "stone_slab": 1, "smooth_stone": 1, "smooth_stone_slab": 1, "stone_stairs": 1, "cobblestone": 337, "granite": 315, "andesite": 316, "diorite": 317,
    "clay": 318, "netherrack": 320, "nether_bricks": 322, "red_nether_bricks": 322,
    "cracked_nether_bricks": 322, "chiseled_nether_bricks": 322,
    "end_stone": 324, "obsidian": 325, "crying_obsidian": 325,
    "beacon": 326, "coal_ore": 327, "iron_ore": 328, "gold_ore": 329,
    "diamond_ore": 330, "deepslate_coal_ore": 327, "deepslate_iron_ore": 328,
    "deepslate_gold_ore": 329, "deepslate_diamond_ore": 330,
    "nether_portal": 331, "glass": 332, "glowstone": 333, "quartz_block": 334,
    "quartz_bricks": 334, "quartz_pillar": 334, "smooth_quartz": 334,
    "quartz_stairs": 334, "quartz_slab": 334, "end_portal_frame": 335,
    "oak_log": 300, "spruce_log": 300, "birch_log": 300, "jungle_log": 300,
    "acacia_log": 300, "cherry_log": 300, "mangrove_log": 300, "pale_oak_log": 300,
    "oak_wood": 300, "spruce_wood": 300, "dark_oak_wood": 300, "stripped_oak_log": 300,
    "stripped_spruce_log": 300, "stripped_dark_oak_log": 300, "stripped_birch_log": 300,
    "oak_leaves": 301, "spruce_leaves": 301, "birch_leaves": 301, "dark_oak_leaves": 301,
    "azalea_leaves": 301, "flowering_azalea_leaves": 301,
    "bedrock": 0xFFFF, "structure_block": 334, "command_block": 333,
    "barrier_block": 0, "dirt_path": 362,  # overwritten below by DIRECT texture whenever present
}

CONTENT_STATES_NAMES = ("chest", "spawner", "trial_spawner", "barrel", "furnace")

def map_block(raw_id):
    """official block id -> mc-asm state (0 = skip/air)."""
    name = raw_id.split(":")[-1]
    if name in ("air", "cave_air", "void_air", "structure_void", "jigsaw", "light", "barrier"):
        return 0
    if name in DIRECT:
        tex = DIRECT[name]
        if tex in TEX_ID:
            return 304 + TEX_ID[tex]
    if name in WOOD_TO_PLANKS:
        tex = WOOD_TO_PLANKS[name]
        return 304 + TEX_ID[tex]
    # generic wood family rules
    for wood, planks in WOOD_TO_PLANKS.items():
        if name.startswith(wood + "_"):
            return 304 + TEX_ID[planks]
    if name.endswith("_planks"):
        return 304 + TEX_ID["oak_planks"]
    if name.endswith("_log") or name.endswith("_wood"):
        return 300
    if name.endswith("_leaves"):
        return 301
    if "terracotta" in name:
        if name.startswith("red_") or name.startswith("brown_") or name.startswith("orange_"):
            return 304 + TEX_ID["red_terracotta"]
        if "yellow" in name:
            return 304 + TEX_ID["yellow_glazed_terracotta"]
        if "blue" in name:
            return 304 + TEX_ID["blue_terracotta"]
        return 304 + TEX_ID["terracotta"]
    if name.endswith("_wool") or name.endswith("_carpet") or name.endswith("_bed"):
        if "magenta" in name or "purple" in name or "pink" in name:
            return 304 + TEX_ID["magenta_wool"]
        if "light_gray" in name or "white" in name or "cyan" in name or "lime" in name:
            return 304 + TEX_ID["white_wool"]
        if "blue" in name or "black" in name:
            return 304 + TEX_ID["blue_terracotta"]
        if "red" in name or "orange" in name:
            return 304 + TEX_ID["red_wool"]
        return 304 + TEX_ID["light_gray_wool"]
    if name.endswith("_banner") or name.endswith("_wall_banner"):
        if "white" in name: return 304 + TEX_ID["white_wool"]
        if "red" in name: return 304 + TEX_ID["red_wool"]
        if "blue" in name: return 304 + TEX_ID["blue_terracotta"]
        return 304 + TEX_ID["magenta_wool"]
    if name.endswith("_candle") or name.endswith("_candle_cake") or name.startswith("candle"):
        return 304 + TEX_ID["torch"]
    if name.startswith("potted_"):
        return 304 + TEX_ID["cauldron"]
    if "infested_" in name:
        # infested stone family keeps the host block's look
        base = name.replace("infested_", "")
        return map_block("minecraft:" + base)
    if name in LEGACY:
        return LEGACY[name]
    raise ValueError("unmapped block: " + raw_id)


def parse_nbt(data):
    f = io.BytesIO(data)
    def u8(): return f.read(1)[0]
    def i16(): return struct.unpack(">h", f.read(2))[0]
    def u16(): return struct.unpack(">H", f.read(2))[0]
    def i32(): return struct.unpack(">i", f.read(4))[0]
    def i64(): return struct.unpack(">q", f.read(8))[0]
    def f32(): return struct.unpack(">f", f.read(4))[0]
    def f64(): return struct.unpack(">d", f.read(8))[0]
    def s(): n = u16(); return f.read(n).decode("utf-8", "replace")
    def P(t):
        if t == 1: return struct.unpack(">b", f.read(1))[0]
        if t == 2: return i16()
        if t == 3: return i32()
        if t == 4: return i64()
        if t == 5: return f32()
        if t == 6: return f64()
        if t == 7: n = i32(); return f.read(n)
        if t == 8: return s()
        if t == 9:
            et = u8(); n = i32(); return [P(et) for _ in range(n)]
        if t == 10:
            d = {}
            while True:
                tt = u8()
                if tt == 0: break
                nm = s(); d[nm] = P(tt)
            return d
        if t == 11: n = i32(); return [i32() for _ in range(n)]
        if t == 12: n = i32(); return [i64() for _ in range(n)]
        raise ValueError(f"nbt tag {t}")
    t = u8(); s(); return P(t)


# set index -> [(nbt path, (ox, oy, oz)), ...]
SPECS = {
    0:  [("abandoned_camp/camp/default/campsite_default_special_2.nbt", (0, 0, 0))],
    1:  [("ancient_city/structures/chamber_2.nbt", (0, 0, 0))],
    4:  [("end_city/tower_base.nbt", (1, 0, 1)),
         ("end_city/tower_piece.nbt", (1, 7, 1)),
         ("end_city/tower_top.nbt", (0, 11, 0))],
    5:  [("igloo/bottom.nbt", (0, 0, 0)), ("igloo/top.nbt", (0, 6, 0))],
    9:  [("nether_fossils/fossil_14.nbt", (0, 0, 0))],
    11: [("underwater_ruin/brick_1.nbt", (0, 0, 0))],
    12: [("pillager_outpost/watchtower.nbt", (0, 0, 0))],
    13: [("ruined_portal/portal_5.nbt", (0, 0, 0))],
    14: [("shipwreck/rightsideup_backhalf.nbt", (0, 0, 0))],
    17: [("trail_ruins/tower/hall_1.nbt", (0, 0, 0))],
    18: [("trial_chambers/hallway/cache_1.nbt", (0, 0, 0)),
         ("trial_chambers/spawner/melee/zombie.nbt", (8, 0, 6))],
    19: [("village/plains/houses/plains_big_house_1.nbt", (0, 0, 0))],
    20: [("woodland_mansion/2x2_b1.nbt", (0, 0, 0))],
}
SET_NAMES = {
    0: "abandoned_camps", 1: "ancient_cities", 4: "end_cities", 5: "igloos",
    9: "nether_fossils", 11: "ocean_ruins", 12: "pillager_outposts",
    13: "ruined_portals", 14: "shipwrecks", 17: "trail_ruins",
    18: "trial_chambers", 19: "villages", 20: "woodland_mansions",
}


def load_templates():
    zf = zipfile.ZipFile(JAR)
    templates = {}
    unmapped = set()
    for set_idx in sorted(SPECS):
        blocks = {}
        max_x = max_y = max_z = 0
        sources = []
        for path, (ox, oy, oz) in SPECS[set_idx]:
            raw = gzip.decompress(zf.read("data/minecraft/structure/" + path))
            d = parse_nbt(raw)
            size = d["size"]
            pal_raw = d.get("palette") or d.get("palettes")[0]
            pal_ids = [p.get("id", "minecraft:air") for p in pal_raw]
            sources.append(path)
            for b in d.get("blocks", []):
                x, y, z = b["pos"]
                raw_id = pal_ids[b.get("state", 0)]
                try:
                    st = map_block(raw_id)
                except ValueError:
                    unmapped.add(raw_id)
                    continue
                if st == 0:
                    continue
                px, py, pz = x + ox, y + oy, z + oz
                blocks[(px, py, pz)] = st
                max_x = max(max_x, px + 1); max_y = max(max_y, py + 1); max_z = max(max_z, pz + 1)
        if not blocks:
            raise ValueError(f"set {set_idx}: empty template")
        templates[set_idx] = {
            "blocks": sorted((x, y, z, st) for (x, y, z), st in blocks.items()),
            "w": max_x, "h": max_y, "d": max_z, "sources": sources,
        }
    if unmapped:
        raise ValueError("unmapped blocks: " + ", ".join(sorted(unmapped)))
    return templates


def emit_asm(templates):
    L = []
    L.append(".intel_syntax noprefix")
    L.append("# Generated by tools/gen_structure_templates.py from official 26.3 client-26.3.jar")
    L.append("# data/minecraft/structure/**/*.nbt (13 structure-set templates, combined pieces merged).")
    L.append("# B2 data table: each block record is 16 bytes {.long x,y,z,state}.")
    L.append("# Table entry (32 bytes): ptr, w, h, d, count, content_count, content_ptr, pad.")
    L.append(".section .rodata")
    L.append(".align 8")
    content_states = {304 + TEX_ID[n] for n in CONTENT_STATES_NAMES if n in TEX_ID}
    for set_idx in sorted(templates):
        t = templates[set_idx]
        L.append(f"st_tpl_{set_idx}:")
        for (x, y, z, st) in t["blocks"]:
            L.append(f"    .long {x}, {y}, {z}, {st}")
        content = [(x, y, z, st) for (x, y, z, st) in t["blocks"] if st in content_states]
        if content:
            L.append(f"st_cnt_{set_idx}:")
            for (x, y, z, st) in content:
                L.append(f"    .long {x}, {y}, {z}, {st}")
    L.append("")
    L.append(".align 8")
    L.append(".global st_template_table")
    L.append(".type st_template_table, @object")
    L.append("st_template_table:")
    for set_idx in range(21):
        if set_idx in templates:
            t = templates[set_idx]
            content = sum(1 for (_, _, _, st) in t["blocks"] if st in content_states)
            cptr = f"st_cnt_{set_idx}" if content else "0"
            L.append(f"    .quad st_tpl_{set_idx}")
            L.append(f"    .long {t['w']}, {t['h']}, {t['d']}, {len(t['blocks'])}, {content}, 0")
            L.append(f"    .quad {cptr}")
        else:
            L.append("    .quad 0")
            L.append("    .long 0, 0, 0, 0, 0, 0")
            L.append("    .quad 0")
    L.append(".size st_template_table, . - st_template_table")
    L.append(".global st_template_count")
    L.append(".type st_template_count, @object")
    L.append("st_template_count:")
    L.append("    .long 21")
    L.append("    .long 0")
    L.append("")
    L.append(".section .note.GNU-stack,\"\",@progbits")
    L.append("")
    return "\n".join(L)


def emit_csv(templates):
    rows = []
    for set_idx in sorted(templates):
        t = templates[set_idx]
        content = [(x, y, z, st) for (x, y, z, st) in t["blocks"]
                   if st in {304 + TEX_ID[n] for n in CONTENT_STATES_NAMES if n in TEX_ID}]
        rows.append({
            "set_index": set_idx, "set_name": SET_NAMES[set_idx],
            "sources": ";".join(t["sources"]), "width": t["w"], "height": t["h"], "depth": t["d"],
            "blocks": len(t["blocks"]), "content_blocks": len(content),
            "unique_states": len({st for _, _, _, st in t["blocks"]}),
        })
    return rows


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--check", action="store_true")
    args = ap.parse_args()
    templates = load_templates()
    text = emit_asm(templates)
    rows = emit_csv(templates)
    if args.check:
        if not os.path.exists(OUT_ASM) or open(OUT_ASM, encoding="utf-8").read() != text:
            print(f"{OUT_ASM} is stale; rerun tools/gen_structure_templates.py", file=sys.stderr)
            return 1
        print(f"OK: {OUT_ASM} matches official 26.3 templates ({len(templates)} templates, {sum(len(t['blocks']) for t in templates.values())} blocks)")
        return 0
    with open(OUT_ASM, "w", encoding="utf-8") as f:
        f.write(text)
    os.makedirs(os.path.dirname(OUT_CSV), exist_ok=True)
    with open(OUT_CSV, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
        w.writeheader(); w.writerows(rows)
    total = sum(len(t["blocks"]) for t in templates.values())
    print(f"wrote {OUT_ASM} ({len(text.splitlines())} lines, {len(templates)} templates, {total} blocks)")
    for r in rows:
        print(f"  set{r['set_index']:2d} {r['set_name']:20s} {r['width']}x{r['height']}x{r['depth']} blocks={r['blocks']} content={r['content_blocks']}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
