.intel_syntax noprefix

# ---------------------------------------------------------------------------
# Slice 63 - Structure layout blueprints + chunk-grid placement
# (A handwritten pure x86-64 GAS Intel assembly)
#
# Connects the Slice 61/62 structure-set placement rules to concrete blocks in
# a LevelChunk ChunkGrid.  Layouts are hand-authored blueprint command lists
# stored in .rodata; one generic interpreter writes them through
# chunk_grid_set_block/chunk_grid_get_block, clipped to the 16x384x16 grid.
#
# Blueprint entry (9 dwords = 36 bytes):
#   +0  opcode: 0=end, 1=solid box, 2=hollow shell, 3=four corners
#   +4  x (signed, relative to anchor local x)
#   +8  z (signed, relative to anchor local z)
#   +12 w (width in x, >=1)
#   +16 d (depth in z, >=1)
#   +20 y (signed, relative to base_y)
#   +24 h (height in y, >=1)
#   +28 state (block-state id)
#   +32 flags: 0=overwrite, 1=only if air, 2=only if air or leaves (301)
#
# API:
#   sl_dim_allows(edi=set_index 0..20, esi=dim 0..2) -> eax 1/0
#   sl_biome_allows(edi=set_index, esi=biome_id 0..3) -> eax 1/0
#   sl_set_depth(edi=set_index) -> eax blocks below surface (0 surface)
#   sl_blueprint_ptr(edi=set_index) -> rax blueprint* or 0
#   sl_place_cell(rdi=grid, esi=x, edx=y, ecx=z, r8d=state, r9d=flags) -> eax
#   sl_exec_blueprint(rdi=grid, rsi=bp, edx=anchor_x, ecx=anchor_z,
#                     r8d=base_y) -> eax blocks placed
#   sl_place_blueprint_at(rdi=grid, esi=set_index, edx=anchor_x,
#                         ecx=anchor_z, r8d=base_y) -> eax placed or -1
#   sl_ground_y(rdi=grid, esi=lx, edx=lz) -> eax solid y or -1 (skips
#                         air/leaves/log/water; used for surface/seafloor)
#   sl_chunk_mask(rdi=seed, esi=cx, edx=cz, ecx=dim) -> eax 21-bit set mask
#   sl_place_dimension_structures(rdi=grid, rsi=seed, edx=cx, ecx=cz,
#                         r8d=dim, r9=gen or 0) -> eax blocks placed or -1
#
# Dimension sets:
#   overworld: all except end_cities(4), nether_complexes(8), nether_fossils(9)
#   nether:    nether_complexes(8), nether_fossils(9), ruined_portals(13)
#   end:       end_cities(4)
#
# Simplified 4-biome world uses proxy biome membership for structures whose
# vanilla biomes are absent (jungle_temples/swamp_huts/woodland_mansions use
# plains=1); this is documented in docs/SLICE63-STRUCTURE-LAYOUT.md and is not
# claimed to be the full vanilla biome-tag distribution.
# ---------------------------------------------------------------------------

.equ SLBP_OP, 0
.equ SLBP_X, 4
.equ SLBP_Z, 8
.equ SLBP_W, 12
.equ SLBP_D, 16
.equ SLBP_Y, 20
.equ SLBP_H, 24
.equ SLBP_STATE, 28
.equ SLBP_FLAGS, 32
.equ SLBP_SIZE, 36

.equ SL_NSETS, 21
.equ SL_ST_AIR, 0
.equ SL_ST_WATER, 3
.equ SL_ST_LOG, 300
.equ SL_ST_LEAVES, 301
.equ SL_ST_DIRT, 1
.equ SL_ST_STONE, 1
.equ SL_ST_SAND, 4
.equ SL_ST_GRAVEL, 313
.equ SL_ST_SNOW, 314
.equ SL_ST_DIORITE, 317
.equ SL_ST_CLAY, 318
.equ SL_ST_NETHER_BRICKS, 322
.equ SL_ST_END_STONE, 324
.equ SL_ST_OBSIDIAN, 325
.equ SL_ST_BEACON, 326
.equ SL_ST_IRON_ORE, 328
.equ SL_ST_GOLD_ORE, 329
.equ SL_ST_DIAMOND_ORE, 330
.equ SL_ST_NETHER_PORTAL, 331
.equ SL_ST_GLASS, 332
.equ SL_ST_GLOWSTONE, 333
.equ SL_ST_QUARTZ, 334
.equ SL_ST_END_FRAME, 335

.section .rodata
.align 4
# Dimension bitmasks in set-index order (bit i = structure set i allowed).
sl_dim_masks:
    .long 0x1ffcef          # overworld: 0..20 minus bits 4,8,9
    .long 0x00002300        # nether: sets 8, 9, 13
    .long 0x00000010        # end: set 4
sl_dim_mask_count:
    .long 3

# Biome bitmask: bit0 ocean, bit1 plains, bit2 desert, bit3 snowy_taiga.
sl_biome_masks:
    .long 14                # 0 abandoned_camp
    .long 14                # 1 ancient_cities
    .long 14                # 2 buried_treasures
    .long 4                 # 3 desert_pyramids
    .long 15                # 4 end_cities (end dimension)
    .long 8                 # 5 igloos
    .long 2                 # 6 jungle_temples (plains proxy)
    .long 14                # 7 mineshafts
    .long 15                # 8 nether_complexes (nether)
    .long 15                # 9 nether_fossils (nether)
    .long 1                 # 10 ocean_monuments
    .long 1                 # 11 ocean_ruins
    .long 14                # 12 pillager_outposts
    .long 14                # 13 ruined_portals
    .long 15                # 14 shipwrecks
    .long 14                # 15 strongholds
    .long 2                 # 16 swamp_huts (plains proxy)
    .long 14                # 17 trail_ruins
    .long 14                # 18 trial_chambers
    .long 14                # 19 villages
    .long 2                 # 20 woodland_mansions (plains proxy)

sl_depths:
    .long 0                 # 0 abandoned_camp
    .long 24                # 1 ancient_cities
    .long 8                 # 2 buried_treasures
    .long 0                 # 3 desert_pyramids
    .long 0                 # 4 end_cities
    .long 0                 # 5 igloos
    .long 0                 # 6 jungle_temples
    .long 14                # 7 mineshafts
    .long 0                 # 8 nether_complexes
    .long 0                 # 9 nether_fossils
    .long 0                 # 10 ocean_monuments
    .long 0                 # 11 ocean_ruins
    .long 0                 # 12 pillager_outposts
    .long 0                 # 13 ruined_portals
    .long 0                 # 14 shipwrecks
    .long 20                # 15 strongholds
    .long 0                 # 16 swamp_huts
    .long 0                 # 17 trail_ruins
    .long 20                # 18 trial_chambers
    .long 0                 # 19 villages
    .long 0                 # 20 woodland_mansions

.align 8
sl_blueprint_table:
    .quad sl_bp_0, sl_bp_1, sl_bp_2, sl_bp_3, sl_bp_4, sl_bp_5, sl_bp_6
    .quad sl_bp_7, sl_bp_8, sl_bp_9, sl_bp_10, sl_bp_11, sl_bp_12, sl_bp_13
    .quad sl_bp_14, sl_bp_15, sl_bp_16, sl_bp_17, sl_bp_18, sl_bp_19, sl_bp_20

# ---- Blueprint 0: abandoned_camp (26.3 new structure) ----
sl_bp_0:
    .long 1, -2, -2, 5, 5, 0, 1, 313, 0     # gravel camp floor
    .long 2, -2, -2, 5, 5, 1, 3, 301, 0     # leaf tent walls
    .long 3, -2, -2, 5, 5, 1, 4, 300, 0     # log corner posts
    .long 1, -2, -2, 5, 5, 4, 1, 301, 0     # leaf roof
    .long 1, 0, 0, 1, 1, 1, 1, 333, 0       # campfire glowstone
    .long 1, -1, 0, 1, 1, 1, 1, 300, 0      # supply log
    .long 0, 0, 0, 0, 0, 0, 0, 0, 0

# ---- Blueprint 1: ancient_cities ----
sl_bp_1:
    .long 1, -5, -5, 11, 11, 0, 1, 1, 0     # stone foundation
    .long 1, -4, -4, 9, 9, 1, 1, 317, 0     # diorite inner floor
    .long 2, -5, -5, 11, 11, 1, 5, 317, 0   # diorite hall walls
    .long 3, -5, -5, 11, 11, 1, 6, 334, 0   # quartz corner pillars
    .long 3, -2, -2, 5, 5, 1, 4, 334, 0     # inner quartz pillars
    .long 1, -5, -5, 11, 11, 6, 1, 1, 0     # stone roof
    .long 1, 0, 0, 1, 1, 1, 1, 326, 0       # central beacon
    .long 1, 0, 0, 1, 1, 5, 1, 333, 0       # ceiling lamp
    .long 1, 0, -5, 1, 1, 2, 2, 332, 0      # glass window north
    .long 1, 0, 4, 1, 1, 2, 2, 332, 0       # glass window south
    .long 1, -5, 0, 1, 1, 2, 2, 332, 0      # glass window west
    .long 1, 4, 0, 1, 1, 2, 2, 332, 0       # glass window east
    .long 0, 0, 0, 0, 0, 0, 0, 0, 0

# ---- Blueprint 2: buried_treasures ----
sl_bp_2:
    .long 1, -1, -1, 3, 3, 0, 1, 1, 0       # stone base
    .long 2, -1, -1, 3, 3, 1, 2, 1, 0       # stone chest walls
    .long 1, -1, -1, 3, 3, 3, 1, 334, 0     # quartz lid
    .long 1, 0, 0, 1, 1, 1, 1, 329, 0       # gold ore
    .long 1, -1, -1, 1, 1, 1, 1, 330, 0     # diamond ore
    .long 1, 1, 1, 1, 1, 1, 1, 328, 0       # iron ore
    .long 0, 0, 0, 0, 0, 0, 0, 0, 0

# ---- Blueprint 3: desert_pyramids ----
sl_bp_3:
    .long 1, -4, -4, 9, 9, 0, 2, 4, 0       # sand tier 0
    .long 1, -3, -3, 7, 7, 2, 2, 4, 0       # sand tier 1
    .long 1, -2, -2, 5, 5, 4, 2, 4, 0       # sand tier 2
    .long 1, -1, -1, 3, 3, 6, 2, 4, 0       # sand tier 3
    .long 1, 0, 0, 1, 1, 8, 1, 329, 0       # gold cap
    .long 1, -1, -1, 3, 3, 1, 3, 0, 0       # carve burial chamber
    .long 1, -1, -1, 3, 3, 1, 1, 334, 0     # quartz chamber floor
    .long 1, 0, 0, 1, 1, 2, 1, 329, 0       # gold treasure
    .long 1, -1, 1, 1, 1, 2, 1, 330, 0      # diamond ore
    .long 1, 1, -1, 1, 1, 2, 1, 328, 0      # iron ore
    .long 0, 0, 0, 0, 0, 0, 0, 0, 0

# ---- Blueprint 4: end_cities ----
sl_bp_4:
    .long 1, -3, -3, 7, 7, 0, 1, 324, 0     # end stone base
    .long 1, -3, -3, 7, 7, 1, 1, 334, 0     # quartz floor
    .long 2, -3, -3, 7, 7, 2, 5, 334, 0     # quartz tower shell
    .long 3, -3, -3, 7, 7, 2, 6, 325, 0     # obsidian corner pillars
    .long 1, -3, -3, 7, 7, 7, 1, 334, 0     # quartz roof
    .long 1, 0, 0, 1, 1, 8, 1, 326, 0       # beacon spire cap
    .long 1, 0, -3, 1, 1, 3, 2, 332, 0      # glass north
    .long 1, 0, 2, 1, 1, 3, 2, 332, 0       # glass south
    .long 1, -3, 0, 1, 1, 3, 2, 332, 0      # glass west
    .long 1, 2, 0, 1, 1, 3, 2, 332, 0       # glass east
    .long 0, 0, 0, 0, 0, 0, 0, 0, 0

# ---- Blueprint 5: igloos ----
sl_bp_5:
    .long 1, -2, -2, 5, 5, 0, 1, 314, 0     # snow floor
    .long 2, -2, -2, 5, 5, 1, 3, 314, 0     # snow walls
    .long 3, -2, -2, 5, 5, 1, 3, 300, 0     # corner posts
    .long 1, -2, -2, 5, 5, 4, 1, 314, 0     # snow roof
    .long 1, -1, -1, 3, 3, 5, 1, 314, 0     # snow dome cap
    .long 1, 0, 2, 1, 1, 1, 2, 0, 0         # carve doorway
    .long 1, 0, -1, 1, 1, 1, 1, 333, 0      # interior lamp
    .long 0, 0, 0, 0, 0, 0, 0, 0, 0

# ---- Blueprint 6: jungle_temples ----
sl_bp_6:
    .long 1, -3, -3, 7, 7, 0, 1, 1, 0       # stone floor
    .long 2, -3, -3, 7, 7, 1, 4, 317, 0     # diorite temple walls
    .long 3, -3, -3, 7, 7, 1, 5, 300, 0     # log pillars
    .long 1, -3, -3, 7, 7, 5, 1, 301, 0     # leaf canopy roof
    .long 1, 0, 0, 1, 1, 1, 1, 334, 0       # quartz altar
    .long 1, 0, -1, 1, 1, 1, 1, 329, 0      # gold offering
    .long 1, 0, 1, 1, 1, 1, 1, 330, 0       # diamond offering
    .long 0, 0, 0, 0, 0, 0, 0, 0, 0

# ---- Blueprint 7: mineshafts ----
sl_bp_7:
    .long 1, -5, -1, 11, 3, 0, 3, 0, 0      # carve horizontal tunnel
    .long 1, -5, -1, 11, 3, -1, 1, 1, 0     # stone floor
    .long 3, -5, -1, 11, 3, 0, 3, 300, 0    # timber supports
    .long 1, -5, 0, 11, 1, 2, 1, 300, 0     # roof beam
    .long 1, 3, -1, 1, 1, 1, 1, 329, 0      # gold ore
    .long 1, -3, -1, 1, 1, 1, 1, 330, 0     # diamond ore
    .long 1, 0, 1, 1, 1, 0, 1, 328, 0       # iron ore
    .long 1, 1, -1, 1, 1, 0, 1, 327, 0      # coal ore
    .long 0, 0, 0, 0, 0, 0, 0, 0, 0

# ---- Blueprint 8: nether_complexes ----
sl_bp_8:
    .long 1, -3, -3, 7, 7, 0, 1, 322, 0     # nether brick floor
    .long 2, -3, -3, 7, 7, 1, 5, 322, 0     # nether brick walls
    .long 3, -3, -3, 7, 7, 1, 6, 322, 0     # corner buttresses
    .long 1, -3, -3, 7, 7, 6, 1, 322, 0     # nether brick roof
    .long 1, -1, 0, 2, 1, 1, 3, 331, 0      # nether portal plane
    .long 1, 0, -3, 1, 1, 3, 1, 333, 0      # glowstone north lamp
    .long 1, 0, 2, 1, 1, 3, 1, 333, 0       # glowstone south lamp
    .long 1, 0, 0, 1, 1, 5, 1, 333, 0       # ceiling glowstone
    .long 0, 0, 0, 0, 0, 0, 0, 0, 0

# ---- Blueprint 9: nether_fossils ----
sl_bp_9:
    .long 1, -4, 0, 9, 1, 0, 1, 334, 0      # quartz spine
    .long 1, -3, 0, 1, 1, 1, 3, 334, 0      # rib 1
    .long 1, -1, 0, 1, 1, 1, 3, 334, 0      # rib 2
    .long 1, 1, 0, 1, 1, 1, 3, 334, 0       # rib 3
    .long 1, 3, 0, 1, 1, 1, 3, 334, 0       # rib 4
    .long 1, 4, -1, 2, 3, 0, 2, 334, 0      # skull block
    .long 1, 4, 0, 1, 1, 1, 1, 333, 0       # glowing eye socket
    .long 0, 0, 0, 0, 0, 0, 0, 0, 0

# ---- Blueprint 10: ocean_monuments ----
sl_bp_10:
    .long 1, -4, -4, 9, 9, 0, 1, 317, 0     # diorite seabed platform
    .long 2, -4, -4, 9, 9, 1, 5, 317, 0     # diorite monument walls
    .long 3, -4, -4, 9, 9, 1, 6, 334, 0     # quartz corner pillars
    .long 1, -4, -4, 9, 9, 6, 1, 334, 0     # quartz roof
    .long 1, 0, 0, 1, 1, 1, 1, 329, 0       # gold treasure core
    .long 1, 0, -4, 1, 1, 3, 1, 333, 0      # glowstone north
    .long 1, 0, 3, 1, 1, 3, 1, 333, 0       # glowstone south
    .long 1, -4, 0, 1, 1, 3, 1, 333, 0      # glowstone west
    .long 1, 3, 0, 1, 1, 3, 1, 333, 0       # glowstone east
    .long 0, 0, 0, 0, 0, 0, 0, 0, 0

# ---- Blueprint 11: ocean_ruins ----
sl_bp_11:
    .long 1, -2, -2, 5, 5, 0, 1, 313, 0     # gravel seabed
    .long 1, -2, -2, 5, 1, 1, 2, 317, 0     # partial back wall
    .long 1, -2, -2, 1, 2, 1, 1, 317, 0     # partial left wall
    .long 1, 2, 2, 1, 1, 1, 3, 334, 0       # quartz column
    .long 1, -2, 1, 1, 1, 1, 1, 318, 0      # clay block
    .long 1, 1, -1, 1, 1, 1, 1, 318, 0      # clay block
    .long 1, 0, 0, 1, 1, 1, 1, 329, 0       # treasure remnant
    .long 0, 0, 0, 0, 0, 0, 0, 0, 0

# ---- Blueprint 12: pillager_outposts ----
sl_bp_12:
    .long 1, -2, -2, 5, 5, 0, 1, 317, 0     # diorite base
    .long 2, -2, -2, 5, 5, 1, 4, 300, 0     # log tower walls
    .long 1, -2, -2, 5, 5, 5, 1, 334, 0     # quartz lookout floor
    .long 3, -2, -2, 5, 5, 5, 3, 300, 0     # upper corner posts
    .long 1, -2, -2, 5, 5, 8, 1, 301, 0     # leaf canopy roof
    .long 1, 0, 2, 1, 1, 1, 2, 0, 0         # carve doorway
    .long 1, 0, 0, 1, 1, 1, 1, 333, 0       # interior lamp
    .long 0, 0, 0, 0, 0, 0, 0, 0, 0

# ---- Blueprint 13: ruined_portals ----
sl_bp_13:
    .long 1, -2, -2, 5, 5, 0, 1, 313, 0     # gravel base
    .long 1, -2, 0, 4, 1, 1, 1, 325, 0      # obsidian bottom
    .long 1, -2, 0, 1, 1, 2, 4, 325, 0      # obsidian left pillar
    .long 1, 1, 0, 1, 1, 2, 4, 325, 0       # obsidian right pillar
    .long 1, -2, 0, 4, 1, 6, 1, 325, 0      # obsidian top beam
    .long 1, -1, 0, 2, 1, 2, 4, 331, 0      # nether portal interior
    .long 1, -2, 0, 1, 1, 7, 1, 333, 0      # glowstone top-left
    .long 1, 1, 0, 1, 1, 7, 1, 333, 0       # glowstone top-right
    .long 1, -2, -1, 1, 1, 1, 1, 329, 0     # gold block
    .long 1, 1, -1, 1, 1, 1, 1, 329, 0      # gold block
    .long 0, 0, 0, 0, 0, 0, 0, 0, 0

# ---- Blueprint 14: shipwrecks ----
sl_bp_14:
    .long 1, -3, -1, 7, 3, 0, 1, 300, 0     # log keel
    .long 2, -3, -1, 7, 3, 1, 2, 300, 0     # log hull sides
    .long 1, -3, -1, 7, 3, 2, 1, 334, 0     # quartz deck
    .long 1, 0, 0, 1, 1, 3, 4, 300, 0       # mast
    .long 1, -1, 0, 3, 1, 4, 2, 301, 0      # leaf sail
    .long 1, 2, 0, 1, 1, 1, 1, 329, 0       # gold ore cargo
    .long 1, -2, 0, 1, 1, 1, 1, 330, 0      # diamond ore cargo
    .long 0, 0, 0, 0, 0, 0, 0, 0, 0

# ---- Blueprint 15: strongholds ----
sl_bp_15:
    .long 1, -4, -4, 9, 9, 0, 1, 1, 0       # stone foundation
    .long 1, -3, -3, 7, 7, 1, 1, 317, 0     # diorite floor
    .long 2, -4, -4, 9, 9, 1, 5, 1, 0       # stone stronghold walls
    .long 3, -4, -4, 9, 9, 1, 6, 334, 0     # quartz pillars
    .long 1, -4, -4, 9, 9, 6, 1, 1, 0       # stone roof
    .long 2, -1, -1, 3, 3, 1, 1, 335, 0     # end portal frame ring
    .long 1, 0, 0, 1, 1, 1, 1, 331, 0       # end portal core surrogate
    .long 1, 0, 0, 1, 1, 5, 1, 333, 0       # ceiling lamp
    .long 0, 0, 0, 0, 0, 0, 0, 0, 0

# ---- Blueprint 16: swamp_huts ----
sl_bp_16:
    .long 3, -2, -2, 5, 5, 0, 3, 300, 0     # log stilts
    .long 1, -2, -2, 5, 5, 3, 1, 300, 0     # raised log floor
    .long 2, -2, -2, 5, 5, 4, 2, 322, 0     # dark brick walls
    .long 1, -2, -2, 5, 5, 6, 1, 301, 0     # leaf roof
    .long 1, 0, 0, 1, 1, 4, 1, 333, 0       # interior lamp
    .long 0, 0, 0, 0, 0, 0, 0, 0, 0

# ---- Blueprint 17: trail_ruins ----
sl_bp_17:
    .long 1, -3, -2, 7, 5, 0, 1, 313, 0     # gravel floor
    .long 2, -3, -2, 7, 5, 1, 1, 318, 0     # low clay wall
    .long 2, 1, -1, 3, 3, 1, 4, 317, 0      # diorite tower shell
    .long 3, 1, -1, 3, 3, 1, 5, 318, 0      # clay corner posts
    .long 1, 1, -1, 3, 3, 5, 1, 318, 0      # tower roof
    .long 1, -1, 0, 1, 1, 1, 1, 334, 0      # quartz fragment
    .long 1, 0, 0, 1, 1, 1, 1, 329, 0       # gold ore
    .long 1, 2, 0, 1, 1, 1, 1, 330, 0       # diamond ore
    .long 0, 0, 0, 0, 0, 0, 0, 0, 0

# ---- Blueprint 18: trial_chambers ----
sl_bp_18:
    .long 1, -4, -3, 9, 7, 0, 1, 317, 0     # diorite foundation
    .long 1, -3, -2, 7, 5, 1, 1, 334, 0     # quartz chamber floor
    .long 2, -4, -3, 9, 7, 1, 5, 317, 0     # diorite chamber shell
    .long 3, -4, -3, 9, 7, 1, 5, 334, 0     # quartz corner columns
    .long 1, -4, -3, 9, 7, 6, 1, 317, 0     # diorite roof
    .long 2, -1, -1, 3, 3, 1, 3, 332, 0     # glass trial cage
    .long 1, 0, 0, 1, 1, 2, 1, 333, 0       # glowing spawner core
    .long 1, -3, -3, 1, 1, 2, 1, 333, 0     # corner lamp
    .long 1, 3, 3, 1, 1, 2, 1, 333, 0       # corner lamp
    .long 0, 0, 0, 0, 0, 0, 0, 0, 0

# ---- Blueprint 19: villages ----
sl_bp_19:
    .long 1, -2, -2, 5, 5, 0, 1, 334, 0     # quartz house floor
    .long 3, -2, -2, 5, 5, 1, 4, 300, 0     # log corner pillars
    .long 1, -2, -2, 5, 5, 5, 1, 301, 0     # leaf roof
    .long 1, 0, 0, 1, 1, 2, 1, 326, 0       # beacon core
    .long 1, 3, -2, 3, 3, 0, 1, 1, 0        # farm dirt plot
    .long 1, 4, -1, 1, 1, 0, 1, 3, 0        # farm water channel
    .long 3, 3, -2, 3, 3, 1, 1, 300, 0      # farm corner posts
    .long 0, 0, 0, 0, 0, 0, 0, 0, 0

# ---- Blueprint 20: woodland_mansions ----
sl_bp_20:
    .long 1, -4, -4, 9, 9, 0, 1, 317, 0     # diorite foundation
    .long 1, -4, -4, 9, 9, 1, 1, 334, 0     # quartz ground floor
    .long 2, -4, -4, 9, 9, 2, 5, 317, 0     # mansion walls
    .long 3, -4, -4, 9, 9, 2, 7, 300, 0     # log corner towers
    .long 1, -4, -4, 9, 9, 7, 1, 301, 0     # leaf roof
    .long 1, -3, -3, 7, 7, 4, 1, 300, 0     # upper storey floor
    .long 1, 0, 0, 1, 1, 3, 1, 333, 0       # chandelier lamp
    .long 1, -2, -4, 2, 1, 3, 2, 332, 0     # glass north windows
    .long 1, 1, 3, 2, 1, 3, 2, 332, 0       # glass south windows
    .long 1, -4, -1, 1, 2, 3, 2, 332, 0     # glass west windows
    .long 1, 3, -1, 1, 2, 3, 2, 332, 0      # glass east windows
    .long 0, 0, 0, 0, 0, 0, 0, 0, 0

.section .text

# ---------------------------------------------------------------------------
# sl_dim_allows(edi=set_index, esi=dim) -> eax 1/0
# ---------------------------------------------------------------------------
.global sl_dim_allows
.type sl_dim_allows, @function
sl_dim_allows:
    xor     eax, eax
    cmp     edi, SL_NSETS
    jae     .Lsda_ret
    cmp     esi, 0
    jl      .Lsda_ret
    cmp     esi, 2
    jg      .Lsda_ret
    mov     ecx, esi
    lea     rdx, [rip + sl_dim_masks]
    mov     r8d, dword ptr [rdx + rcx * 4]
    mov     ecx, edi
    mov     eax, r8d
    shr     eax, cl
    and     eax, 1
.Lsda_ret:
    ret

# ---------------------------------------------------------------------------
# sl_biome_allows(edi=set_index, esi=biome_id 0..3) -> eax 1/0
# ---------------------------------------------------------------------------
.global sl_biome_allows
.type sl_biome_allows, @function
sl_biome_allows:
    xor     eax, eax
    cmp     edi, SL_NSETS
    jae     .Lsba_ret
    cmp     esi, 0
    jl      .Lsba_ret
    cmp     esi, 3
    jg      .Lsba_ret
    lea     rdx, [rip + sl_biome_masks]
    mov     r8d, dword ptr [rdx + rdi * 4]
    mov     ecx, esi
    mov     eax, r8d
    shr     eax, cl
    and     eax, 1
.Lsba_ret:
    ret

# ---------------------------------------------------------------------------
# sl_set_depth(edi=set_index) -> eax depth or -1
# ---------------------------------------------------------------------------
.global sl_set_depth
.type sl_set_depth, @function
sl_set_depth:
    cmp     edi, SL_NSETS
    jae     .Lssd_bad
    lea     rdx, [rip + sl_depths]
    mov     eax, dword ptr [rdx + rdi * 4]
    ret
.Lssd_bad:
    mov     eax, -1
    ret

# ---------------------------------------------------------------------------
# sl_blueprint_ptr(edi=set_index) -> rax pointer or 0
# ---------------------------------------------------------------------------
.global sl_blueprint_ptr
.type sl_blueprint_ptr, @function
sl_blueprint_ptr:
    cmp     edi, SL_NSETS
    jae     .Lsbp_bad
    lea     rdx, [rip + sl_blueprint_table]
    movsxd  rax, edi
    mov     rax, qword ptr [rdx + rax * 8]
    ret
.Lsbp_bad:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
# sl_place_cell(rdi=grid, esi=x, edx=y, ecx=z, r8d=state, r9d=flags) -> eax
# Clips to 16x384x16; flags 0 overwrite, 1 only if air, 2 only air/leaves(301).
# ---------------------------------------------------------------------------
.global sl_place_cell
.type sl_place_cell, @function
sl_place_cell:
    test    rdi, rdi
    jz      .Lspc_bad
    cmp     esi, 15
    ja      .Lspc_bad
    cmp     ecx, 15
    ja      .Lspc_bad
    lea     eax, [edx + 64]
    cmp     eax, 384
    jae     .Lspc_bad
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 8
    mov     rbx, rdi
    mov     r12d, esi
    mov     r13d, edx
    mov     r14d, ecx
    mov     r15d, r8d
    mov     ebp, r9d
    test    ebp, ebp
    jz      .Lspc_set
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     ecx, r14d
    call    chunk_grid_get_block
    test    eax, eax
    jz      .Lspc_set
    cmp     ebp, 2
    jne     .Lspc_no
    cmp     eax, 301
    jne     .Lspc_no
.Lspc_set:
    mov     rdi, rbx
    mov     esi, r12d
    mov     edx, r13d
    mov     ecx, r14d
    mov     r8d, r15d
    call    chunk_grid_set_block
    jmp     .Lspc_ret
.Lspc_no:
    xor     eax, eax
.Lspc_ret:
    add     rsp, 8
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret
.Lspc_bad:
    xor     eax, eax
    ret

# ---------------------------------------------------------------------------
# sl_exec_blueprint(rdi=grid, rsi=bp, edx=anchor_x, ecx=anchor_z,
#                   r8d=base_y) -> eax blocks placed
# ---------------------------------------------------------------------------
.global sl_exec_blueprint
.type sl_exec_blueprint, @function
sl_exec_blueprint:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 56
    test    rdi, rdi
    jz      .Lseb_zero
    test    rsi, rsi
    jz      .Lseb_zero
    mov     r12, rdi                    # grid
    mov     r13, rsi                    # bp cursor
    mov     r14d, edx                   # anchor x
    mov     r15d, ecx                   # anchor z
    mov     ebx, r8d                    # base y
    xor     ebp, ebp                    # placed count
    # stack: 0 op, 4 x0, 8 z0, 12 w, 16 d, 20 y0, 24 h, 28 state,
    #        32 flags, 36 xi, 40 zi, 44 yi, 48 corner k, 52 temp
.Lseb_entry:
    mov     eax, dword ptr [r13 + SLBP_OP]
    test    eax, eax
    jz      .Lseb_done
    cmp     eax, 3
    ja      .Lseb_next
    mov     dword ptr [rsp + 0], eax
    mov     eax, dword ptr [r13 + SLBP_X]
    mov     dword ptr [rsp + 4], eax
    mov     eax, dword ptr [r13 + SLBP_Z]
    mov     dword ptr [rsp + 8], eax
    mov     eax, dword ptr [r13 + SLBP_W]
    mov     dword ptr [rsp + 12], eax
    mov     eax, dword ptr [r13 + SLBP_D]
    mov     dword ptr [rsp + 16], eax
    mov     eax, dword ptr [r13 + SLBP_Y]
    mov     dword ptr [rsp + 20], eax
    mov     eax, dword ptr [r13 + SLBP_H]
    mov     dword ptr [rsp + 24], eax
    mov     eax, dword ptr [r13 + SLBP_STATE]
    mov     dword ptr [rsp + 28], eax
    mov     eax, dword ptr [r13 + SLBP_FLAGS]
    mov     dword ptr [rsp + 32], eax
    # validate w,d,h >= 1
    cmp     dword ptr [rsp + 12], 1
    jl      .Lseb_next
    cmp     dword ptr [rsp + 16], 1
    jl      .Lseb_next
    cmp     dword ptr [rsp + 24], 1
    jl      .Lseb_next
    mov     eax, dword ptr [rsp + 0]
    cmp     eax, 1
    je      .Lseb_op1
    cmp     eax, 2
    je      .Lseb_op2
    jmp     .Lseb_op3

# ---- op1 solid box ----
.Lseb_op1:
    mov     dword ptr [rsp + 44], 0     # yi
.Lseb_1_y:
    mov     eax, dword ptr [rsp + 44]
    cmp     eax, dword ptr [rsp + 24]
    jge     .Lseb_next
    mov     dword ptr [rsp + 40], 0     # zi
.Lseb_1_z:
    mov     eax, dword ptr [rsp + 40]
    cmp     eax, dword ptr [rsp + 16]
    jge     .Lseb_1_y_next
    mov     dword ptr [rsp + 36], 0     # xi
.Lseb_1_x:
    mov     eax, dword ptr [rsp + 36]
    cmp     eax, dword ptr [rsp + 12]
    jge     .Lseb_1_z_next
    call    .Lseb_emit_cell
    mov     dword ptr [rsp + 52], eax
    add     ebp, eax
    inc     dword ptr [rsp + 36]
    jmp     .Lseb_1_x
.Lseb_1_z_next:
    inc     dword ptr [rsp + 40]
    jmp     .Lseb_1_z
.Lseb_1_y_next:
    inc     dword ptr [rsp + 44]
    jmp     .Lseb_1_y

# ---- op2 hollow shell ----
.Lseb_op2:
    mov     dword ptr [rsp + 44], 0
.Lseb_2_y:
    mov     eax, dword ptr [rsp + 44]
    cmp     eax, dword ptr [rsp + 24]
    jge     .Lseb_next
    mov     dword ptr [rsp + 40], 0
.Lseb_2_z:
    mov     eax, dword ptr [rsp + 40]
    cmp     eax, dword ptr [rsp + 16]
    jge     .Lseb_2_y_next
    mov     dword ptr [rsp + 36], 0
.Lseb_2_x:
    mov     eax, dword ptr [rsp + 36]
    cmp     eax, dword ptr [rsp + 12]
    jge     .Lseb_2_z_next
    # skip interior cell if 0 < xi < w-1 AND 0 < zi < d-1
    cmp     dword ptr [rsp + 36], 0
    je      .Lseb_2_emit
    mov     eax, dword ptr [rsp + 12]
    dec     eax
    cmp     dword ptr [rsp + 36], eax
    jge     .Lseb_2_emit
    cmp     dword ptr [rsp + 40], 0
    je      .Lseb_2_emit
    mov     eax, dword ptr [rsp + 16]
    dec     eax
    cmp     dword ptr [rsp + 40], eax
    jge     .Lseb_2_emit
    jmp     .Lseb_2_x_next
.Lseb_2_emit:
    call    .Lseb_emit_cell
    add     ebp, eax
.Lseb_2_x_next:
    inc     dword ptr [rsp + 36]
    jmp     .Lseb_2_x
.Lseb_2_z_next:
    inc     dword ptr [rsp + 40]
    jmp     .Lseb_2_z
.Lseb_2_y_next:
    inc     dword ptr [rsp + 44]
    jmp     .Lseb_2_y

# ---- op3 four corners ----
.Lseb_op3:
    mov     dword ptr [rsp + 44], 0     # yi
.Lseb_3_y:
    mov     eax, dword ptr [rsp + 44]
    cmp     eax, dword ptr [rsp + 24]
    jge     .Lseb_next
    mov     dword ptr [rsp + 48], 0     # corner k
.Lseb_3_k:
    mov     eax, dword ptr [rsp + 48]
    cmp     eax, 4
    jge     .Lseb_3_y_next
    # xi = (k & 1) ? w-1 : 0 ; zi = (k & 2) ? d-1 : 0
    test    eax, 1
    jz      .Lseb_3_x0
    mov     edx, dword ptr [rsp + 12]
    dec     edx
    mov     dword ptr [rsp + 36], edx
    cmp     dword ptr [rsp + 12], 1
    je      .Lseb_3_k_next
    jmp     .Lseb_3_zsel
.Lseb_3_x0:
    mov     dword ptr [rsp + 36], 0
.Lseb_3_zsel:
    mov     eax, dword ptr [rsp + 48]
    test    eax, 2
    jz      .Lseb_3_z0
    mov     edx, dword ptr [rsp + 16]
    dec     edx
    mov     dword ptr [rsp + 40], edx
    cmp     dword ptr [rsp + 16], 1
    je      .Lseb_3_k_next
    jmp     .Lseb_3_emit
.Lseb_3_z0:
    mov     dword ptr [rsp + 40], 0
.Lseb_3_emit:
    call    .Lseb_emit_cell
    add     ebp, eax
.Lseb_3_k_next:
    inc     dword ptr [rsp + 48]
    jmp     .Lseb_3_k
.Lseb_3_y_next:
    inc     dword ptr [rsp + 44]
    jmp     .Lseb_3_y

.Lseb_next:
    add     r13, SLBP_SIZE
    jmp     .Lseb_entry
.Lseb_done:
    mov     eax, ebp
    jmp     .Lseb_ret
.Lseb_zero:
    xor     eax, eax
.Lseb_ret:
    add     rsp, 56
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# Internal call helper used only inside sl_exec_blueprint: emits current cell
# using stack locals (rsp layout is stable because call pushes return address;
# helper must read via rbp?  We use a fixed offset adjustment: inside helper
# rsp is 8 bytes lower than in sl_exec_blueprint, so all locals are +8.)
.type .Lseb_emit_cell, @function
.Lseb_emit_cell:
    sub     rsp, 8
    mov     rdi, r12
    mov     esi, dword ptr [rsp + 16 + 4]    # x0
    add     esi, r14d
    add     esi, dword ptr [rsp + 16 + 36]   # xi
    mov     edx, dword ptr [rsp + 16 + 20]   # y0
    add     edx, ebx
    add     edx, dword ptr [rsp + 16 + 44]   # yi
    mov     ecx, dword ptr [rsp + 16 + 8]    # z0
    add     ecx, r15d
    add     ecx, dword ptr [rsp + 16 + 40]   # zi
    mov     r8d, dword ptr [rsp + 16 + 28]   # state
    mov     r9d, dword ptr [rsp + 16 + 32]   # flags
    call    sl_place_cell
    add     rsp, 8
    ret

# ---------------------------------------------------------------------------
# sl_place_blueprint_at(rdi=grid, esi=set_index, edx=anchor_x, ecx=anchor_z,
#                       r8d=base_y) -> eax placed or -1
# ---------------------------------------------------------------------------
.global sl_place_blueprint_at
.type sl_place_blueprint_at, @function
sl_place_blueprint_at:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15
    test    rdi, rdi
    jz      .Lspba_bad
    mov     rbx, rdi
    mov     r12d, edx
    mov     r13d, ecx
    mov     r14d, r8d
    mov     edi, esi
    call    sl_blueprint_ptr
    test    rax, rax
    jz      .Lspba_bad
    mov     rdi, rbx
    mov     rsi, rax
    mov     edx, r12d
    mov     ecx, r13d
    mov     r8d, r14d
    call    sl_exec_blueprint
    jmp     .Lspba_ret
.Lspba_bad:
    mov     eax, -1
.Lspba_ret:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# sl_ground_y(rdi=grid, esi=lx, edx=lz) -> eax solid y or -1
# Skips air(0), log(300), leaves(301), water(3) so trees/water do not count
# as ground.
# ---------------------------------------------------------------------------
.global sl_ground_y
.type sl_ground_y, @function
sl_ground_y:
    test    rdi, rdi
    jz      .Lsgy_bad
    cmp     esi, 15
    ja      .Lsgy_bad
    cmp     edx, 15
    ja      .Lsgy_bad
    push    rbx
    push    r12
    push    r13
    push    r14
    sub     rsp, 8
    mov     r12, rdi
    mov     r13d, esi
    mov     r14d, edx
    call    chunk_grid_top_non_air_y
    test    eax, eax
    js      .Lsgy_none
    mov     ebx, eax
.Lsgy_loop:
    cmp     ebx, -64
    jl      .Lsgy_none
    mov     rdi, r12
    mov     esi, r13d
    mov     edx, ebx
    mov     ecx, r14d
    call    chunk_grid_get_block
    test    eax, eax
    jz      .Lsgy_next
    cmp     eax, 300
    je      .Lsgy_next
    cmp     eax, 301
    je      .Lsgy_next
    cmp     eax, 3
    je      .Lsgy_next
    mov     eax, ebx
    jmp     .Lsgy_ret
.Lsgy_next:
    dec     ebx
    jmp     .Lsgy_loop
.Lsgy_none:
    mov     eax, -1
    jmp     .Lsgy_ret
.Lsgy_bad:
    mov     eax, -1
    ret
.Lsgy_ret:
    add     rsp, 8
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# sl_chunk_mask(rdi=seed, esi=cx, edx=cz, ecx=dim) -> eax 21-bit mask
# Bit i is set when set i is dimension-allowed and sp_is_structure_chunk
# returns 1 for (cx,cz).  Strongholds require a valid ring cache for seed.
# ---------------------------------------------------------------------------
.global sl_chunk_mask
.type sl_chunk_mask, @function
sl_chunk_mask:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 8
    xor     ebp, ebp
    mov     r12, rdi
    mov     r13d, esi
    mov     r14d, edx
    mov     r15d, ecx
    test    r15d, r15d
    jl      .Lscm_done
    cmp     r15d, 2
    jg      .Lscm_done
    xor     ebx, ebx
.Lscm_loop:
    cmp     ebx, SL_NSETS
    jge     .Lscm_done
    mov     edi, ebx
    mov     esi, r15d
    call    sl_dim_allows
    test    eax, eax
    jz      .Lscm_next
    mov     edi, ebx
    call    ss_entry
    test    rax, rax
    jz      .Lscm_next
    mov     rdi, rax
    mov     rsi, r12
    mov     edx, r13d
    mov     ecx, r14d
    call    sp_is_structure_chunk
    test    eax, eax
    jz      .Lscm_next
    mov     ecx, ebx
    mov     eax, 1
    shl     eax, cl
    or      ebp, eax
.Lscm_next:
    inc     ebx
    jmp     .Lscm_loop
.Lscm_done:
    mov     eax, ebp
    add     rsp, 8
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

# ---------------------------------------------------------------------------
# sl_place_dimension_structures(rdi=grid, rsi=seed, edx=cx, ecx=cz,
#                               r8d=dim, r9=gen or 0) -> eax blocks or -1
# For every structure set triggered in this chunk (dimension+biome filtered),
# find ground at local anchor (8,8), apply set depth, and execute its
# blueprint.  When dim==0 and gen!=0, stronghold rings are lazily generated
# once per seed via sp_stronghold_rings_ready/generate_gen.
# ---------------------------------------------------------------------------
.global sl_place_dimension_structures
.type sl_place_dimension_structures, @function
sl_place_dimension_structures:
    push    rbx
    push    rbp
    push    r12
    push    r13
    push    r14
    push    r15
    sub     rsp, 88
    # 0 grid, 8 seed, 16 cx, 20 cz, 24 dim, 32 gen, 40 mask,
    # 44 set index, 48 total, 52 biome, 56 ground, 60 base_y, 64 depth, 68 tmp
    test    rdi, rdi
    jz      .Lspds_bad
    mov     qword ptr [rsp + 0], rdi
    mov     qword ptr [rsp + 8], rsi
    mov     dword ptr [rsp + 16], edx
    mov     dword ptr [rsp + 20], ecx
    mov     dword ptr [rsp + 24], r8d
    mov     qword ptr [rsp + 32], r9
    mov     r12, rdi                    # grid
    mov     r13, rsi                    # seed
    mov     r14d, edx                   # cx
    mov     r15d, ecx                   # cz
    mov     ebx, r8d                    # dim
    mov     rbp, r9                     # gen

    # lazily build stronghold ring cache for overworld when gen is supplied
    cmp     ebx, 0
    jne     .Lspds_mask
    test    rbp, rbp
    jz      .Lspds_mask
    mov     rdi, r13
    call    sp_stronghold_rings_ready
    test    eax, eax
    jnz     .Lspds_mask
    mov     rdi, rbp
    mov     rsi, r13
    call    sp_stronghold_rings_generate_gen
.Lspds_mask:
    mov     rdi, r13
    mov     esi, r14d
    mov     edx, r15d
    mov     ecx, ebx
    call    sl_chunk_mask
    mov     dword ptr [rsp + 40], eax
    test    eax, eax
    jz      .Lspds_zero
    mov     dword ptr [rsp + 48], 0     # total placed
    mov     dword ptr [rsp + 44], 0     # set index
.Lspds_loop:
    mov     eax, dword ptr [rsp + 44]
    cmp     eax, SL_NSETS
    jge     .Lspds_done
    mov     ecx, eax
    mov     edx, dword ptr [rsp + 40]
    shr     edx, cl
    test    edx, 1
    jz      .Lspds_next

    # biome filter with real generator (gen != 0)
    test    rbp, rbp
    jz      .Lspds_ground
    mov     esi, r14d
    shl     esi, 4
    add     esi, 8                      # worldX = (cx<<4)+8
    mov     edx, r15d
    shl     edx, 4
    add     edx, 8                      # worldZ = (cz<<4)+8
    mov     rdi, r13                    # seed
    call    cl_biome_at                 # Slice 64 climate biome source
    mov     edi, eax
    call    cl_structure_class
    mov     dword ptr [rsp + 52], eax
    mov     edi, dword ptr [rsp + 44]
    mov     esi, eax
    call    sl_biome_allows
    test    eax, eax
    jz      .Lspds_next

.Lspds_ground:
    mov     rdi, r12
    mov     esi, 8
    mov     edx, 8
    call    sl_ground_y
    test    eax, eax
    js      .Lspds_next
    mov     dword ptr [rsp + 56], eax
    mov     edi, dword ptr [rsp + 44]
    call    sl_set_depth
    test    eax, eax
    js      .Lspds_next
    mov     dword ptr [rsp + 64], eax
    mov     edx, dword ptr [rsp + 56]
    sub     edx, eax
    mov     dword ptr [rsp + 60], edx
    cmp     edx, -60
    jl      .Lspds_next
    cmp     edx, 315
    jg      .Lspds_next
    mov     rdi, r12
    mov     esi, dword ptr [rsp + 44]
    mov     edx, 8
    mov     ecx, 8
    mov     r8d, dword ptr [rsp + 60]
    call    st_place_set_at
    test    eax, eax
    jle     .Lspds_next
    add     dword ptr [rsp + 48], eax
.Lspds_next:
    inc     dword ptr [rsp + 44]
    jmp     .Lspds_loop
.Lspds_done:
    mov     eax, dword ptr [rsp + 48]
    jmp     .Lspds_ret
.Lspds_zero:
    xor     eax, eax
    jmp     .Lspds_ret
.Lspds_bad:
    mov     eax, -1
.Lspds_ret:
    add     rsp, 88
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

.section .note.GNU-stack,"",@progbits
