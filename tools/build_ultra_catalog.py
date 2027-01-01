#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Minecraft Java 26.3 ULTRA catalog builder.

Builds on the already validated 200,017-row catalog and appends:
  - official 26.3 changelog / new-feature / fixed-bug bullets (from minecraft.net article)
  - source-verified technical mechanics, dupe/exploit catalogue, farms, rules
  - block / item / entity profiles parsed from 26.3 decompiled source
  - leaf-level expansion of every data & asset JSON file
  - structure-template palette composition (NBT)
  - PNG texture metadata
Inputs: ../mc-26.3-analysis (official client 26.3)
Outputs: docs/vanilla-26.3-ULTRA-CATALOG.md / .csv
"""
import os, re, json, csv, sys, time, struct, math
from pathlib import Path
from collections import defaultdict, Counter, OrderedDict

MC = Path('/home/user/Doubao/chats/38461992984745474/mc-asm')
ROOT = Path('/home/user/Doubao/chats/38461992984745474/mc-26.3-analysis')
SRC = ROOT / 'src'
DATA = SRC / 'data/minecraft'
ASSETS = SRC / 'assets/minecraft'
DOCS = MC / 'docs'
SRCS = MC / 'tools/catalog_sources'
BASE_CSV = DOCS / 'vanilla-26.3-feature-catalog.csv'

D_OFF = '16 26.3 官方公告逐条（新特性/改动/技术变更）'
D_BUG = '17 26.3 官方修复 Bug 全表（MC-ID）'
D_TECH = '18 技术机制/Bug/复制漏洞/生电全景'
D_BLK = '19 方块行为档案（26.3 源码）'
D_ITEM = '20 物品行为档案（26.3 源码）'
D_ENT = '21 实体类型档案（26.3 源码）'
D_JSON = '22 JSON 数据/资源逐键配置全展开'
D_NBT = '23 结构模板方块构成（NBT）'
D_TEX = '24 纹理元数据（PNG）'

DOMAIN_ORDER = [D_OFF, D_BUG, D_TECH, D_BLK, D_ITEM, D_ENT, D_JSON, D_NBT, D_TEX]

atoms = []  # (domain, category, name, detail, source)

def clean(s, n=None):
    s = re.sub(r'\s+', ' ', str(s)).strip()
    if n and len(s) > n:
        return s[:n-1] + '…'
    return s

def add(dom, cat, name, detail, src=''):
    atoms.append((dom, clean(cat), clean(name), clean(detail), clean(src)))


def load_base():
    print('[base] loading', BASE_CSV, flush=True)
    rows = []
    with open(BASE_CSV, encoding='utf-8-sig', newline='') as f:
        r = csv.reader(f)
        hdr = next(r)
        for row in r:
            rows.append((row[1], row[2], row[3], row[4], row[5]))
    print('[base] rows', len(rows), flush=True)
    return rows


# =====================================================================
# 16 / 17: official 26.3 article
# =====================================================================
def add_official():
    items = json.load(open(SRCS / 'mc263_article_items.json', encoding='utf-8'))
    url = 'https://www.minecraft.net/en-us/article/minecraft-java-edition-26-3'
    stack = []
    n_off = n_bug = 0
    for x in items:
        tag, text = x['tag'], x['text']
        if tag in ('h1', 'h2', 'h3', 'h4', 'h5'):
            lvl = int(tag[1])
            stack = stack[:lvl-1] + [text]
            continue
        if tag not in ('li', 'p') or not text:
            continue
        secpath = ' / '.join(stack[1:]) if len(stack) > 1 else (stack[0] if stack else '')
        if 'Fixed bugs' in ' / '.join(stack):
            m = re.match(r'(MC-\d+) - (.+)$', text)
            if m:
                add(D_BUG, stack[-1] if stack else 'Fixed bugs', m.group(1), m.group(2), url)
                n_bug += 1
            continue
        mcid = re.search(r'\bMC-\d+\b', text)
        nm = re.sub(r'\bMC-\d+\b', '', text)
        nm = clean(nm, 120) or clean(text, 120)
        cat = stack[-1] if stack else 'Minecraft Java 26.3'
        detail = text
        if mcid:
            detail += f'（引用 {mcid.group(0)}）'
        add(D_OFF, cat, nm, detail, url + '#content')
        n_off += 1
    print('[official] changes', n_off, 'bugs', n_bug, flush=True)


# =====================================================================
# helpers to parse Java registration calls
# =====================================================================
def find_matching(s, start, open_ch='(', close_ch=')'):
    depth = 0; instr = None; esc = False
    for i in range(start, len(s)):
        c = s[i]
        if instr:
            if esc: esc = False
            elif c == '\\': esc = True
            elif c == instr: instr = None
        else:
            if c in '"\'': instr = c
            elif c == open_ch: depth += 1
            elif c == close_ch:
                depth -= 1
                if depth == 0: return i
    return -1


def split_args(x):
    out = []; depth = 0; cur = []; instr = None; esc = False
    for c in x:
        if instr:
            cur.append(c)
            if esc: esc = False
            elif c == '\\': esc = True
            elif c == instr: instr = None
        elif c in '"\'': instr = c; cur.append(c)
        elif c in '([{': depth += 1; cur.append(c)
        elif c in ')]}': depth -= 1; cur.append(c)
        elif c == ',' and depth == 0:
            out.append(''.join(cur).strip()); cur = []
        else: cur.append(c)
    if ''.join(cur).strip(): out.append(''.join(cur).strip())
    return out


def registrations(path, kind):
    """Return list of dicts for `public static final <kind> NAME = fn(...)`."""
    s = open(path, encoding='utf-8').read()
    pat = re.compile(r'public static final ' + re.escape(kind) + r'(?:<[^;=]+>)? (\w+) = (\w+)\(')
    out = []
    lines = s[:0]
    for m in pat.finditer(s):
        op = s.index('(', m.end() - 1)
        end = find_matching(s, op)
        if end < 0: continue
        body = s[op+1:end]
        line = s.count('\n', 0, m.start()) + 1
        out.append({'name': m.group(1), 'fn': m.group(2), 'args': split_args(body), 'body': body, 'line': line})
    return s, out


def prop_call(expr, name):
    """Return first `.<name>(...)` balanced argument text, else None."""
    m = re.search(r'\.' + re.escape(name) + r'\(', expr)
    if not m: return None
    op = m.end() - 1
    end = find_matching(expr, op)
    if end < 0: return ''
    return expr[op+1:end].strip()


def has_call(expr, name):
    return ('.' + name + '(') in expr


# =====================================================================
# 19: block profiles
# =====================================================================
def add_blocks():
    blocks_java = SRC / 'net/minecraft/world/level/block/Blocks.java'
    s, regs = registrations(blocks_java, 'Block')
    byname = {}
    for r in regs:
        byname.setdefault(r['name'].lower(), r)
    bsdir = ASSETS / 'blockstates'
    bs_files = sorted(bsdir.glob('*.json'))
    matched_files = set()

    def parse_blockstate(stem):
        p = bsdir / (stem + '.json')
        if not p.exists(): return None
        try: j = json.load(open(p, encoding='utf-8'))
        except Exception: return {'error': 'invalid json'}
        variants = j.get('variants', {})
        props = {}
        state_keys = list(variants.keys()) if isinstance(variants, dict) else []
        for k in state_keys:
            if k:
                for part in k.split(','):
                    if '=' in part:
                        a, b = part.split('=', 1)
                        props.setdefault(a, set()).add(b)
        mp = j.get('multipart', [])
        mp_conditions = 0
        for part in mp if isinstance(mp, list) else []:
            when = part.get('when')
            if isinstance(when, dict): mp_conditions += 1
            elif isinstance(when, list): mp_conditions += len(when)
        return {'variants': len(state_keys), 'props': {k: sorted(v) for k, v in props.items()},
                'multipart_parts': len(mp) if isinstance(mp, list) else 0, 'multipart_conditions': mp_conditions}

    def describe(r, stem):
        expr = ' '.join(r['args']) if r['args'] else r['body']
        fn = r['fn']
        line = r['line']
        # class / factory
        cls = ''
        if fn == 'register':
            if len(r['args']) >= 3:
                ctor = r['args'][1]
                m = re.search(r'new\s+(\w+)\s*\(', ctor)
                if m: cls = m.group(1)
                elif '::new' in ctor: cls = ctor.split('::new')[0].strip()
                props = r['args'][2]
            elif len(r['args']) == 2:
                props = r['args'][1]
            else:
                props = ''
            # identifiers
            idm = re.search(r'(?:BlockItemIds|BlockIds)\.(\w+)', r['args'][0]) if r['args'] else None
            ident = idm.group(1).lower() if idm else stem
        else:
            props = expr
            ident = stem
            cls = f'helper:{fn}'
        # strength
        st = prop_call(props, 'strength')
        destroy = resist = None
        if has_call(props, 'instabreak'):
            destroy = 0.0; resist = 0.0
        elif st is not None:
            nums = re.findall(r'-?\d+(?:\.\d+)?[FfDd]?', st)
            if nums:
                destroy = float(nums[0].rstrip('FfDd'))
                resist = float(nums[1].rstrip('FfDd')) if len(nums) > 1 else destroy
        if destroy is None:
            # helpers like copyPropertiesOf -> unknown; infer default 1.5? don't guess
            destroy_txt = '未直接写出（由 helper/默认构造决定）'
        else:
            destroy_txt = f'destroyTime={destroy:g}s, explosionResistance={resist:g}'
        flags = []
        for f in ['requiresCorrectToolForDrops','randomTicks','noCollision','noOcclusion','dynamicShape','replaceable','ignitedByLava','instabreak','noLootTable','forceSolidOn','air','liquid','fireResistant','isViewBlocking','isSuffocating','isRedstoneConductor','isValidSpawn','hasPostProcess','emissiveRendering','offsetType','entityInside','useWithoutItem','useItemOn','bounceRestitution','fallingBlock','onPlace','neighborChanged','updateShape','tick','randomTick','getShadeBrightness','propagatesSkylightDown']:
            if has_call(props, f) or ('.' + f + '()') in props:
                flags.append(f)
        # extract key() payloads
        kv = {}
        for k in ['mapColor','instrument','sound','friction','speedFactor','jumpFactor','pushReaction','lightLevel','offsetType','bounceRestitution','requiresCorrectToolForDrops']:
            v = prop_call(props, k)
            if v is not None:
                kv[k] = clean(v, 160)
        push = kv.get('pushReaction', 'default（多数方块 NORMAL；具体类可覆盖 getPistonPushReaction）')
        return ident, cls, destroy_txt, kv, push, flags, fn, line

    made = 0
    for stem_file in bs_files:
        stem = stem_file.stem
        r = byname.get(stem)
        bs = parse_blockstate(stem)
        if r:
            matched_files.add(stem)
            ident, cls, dtxt, kv, push, flags, fn, line = describe(r, stem)
            src = f'net/minecraft/world/level/block/Blocks.java:{line}; assets/minecraft/blockstates/{stem}.json'
            add(D_BLK, '方块基础属性', f'{stem}（{ident}）',
                f'实现类={cls or "（lambda/默认）"}; 硬度/抗爆={dtxt}; 声音={kv.get("sound","?")}; 地图色={kv.get("mapColor","?")}; 音阶方块乐器={kv.get("instrument","?")}; 摩擦={kv.get("friction","默认0.6")}; 速度系数={kv.get("speedFactor","默认1.0")}; 跳跃系数={kv.get("jumpFactor","默认1.0")}; 活塞反应={push}',
                src)
            add(D_BLK, '方块交互与渲染标记', f'{stem} 标记',
                f'类={cls or "?"}; 标记/覆盖方法={", ".join(dict.fromkeys(flags)) or "（无显式链式标记）"}; 实际行为还受类 override 与 BlockBehaviour 默认值影响; 注册方式={fn}',
                src)
            if bs and 'variants' in bs:
                pv = '; '.join(f'{k}[{",".join(v)}]' for k, v in bs['props'].items()) or '无状态属性'
                add(D_BLK, '方块状态与变体', f'{stem} 状态',
                    f'variants={bs["variants"]}; multipart部件={bs["multipart_parts"]}; multipart条件数={bs["multipart_conditions"]}; 属性={pv}',
                    f'assets/minecraft/blockstates/{stem}.json')
            add(D_BLK, '方块源码位置', f'{stem} 注册',
                f'Blocks.java 常量 {r["name"]}（第 {line} 行），调用 {fn}；help/args={clean(" | ".join(a[:160] for a in r["args"]), 500)}',
                f'net/minecraft/world/level/block/Blocks.java:{line}')
        else:
            # colored/helper block not directly a Blocks.java constant
            if bs and 'variants' in bs:
                pv = '; '.join(f'{k}[{",".join(v)}]' for k, v in bs['props'].items()) or '无状态属性'
                add(D_BLK, '方块状态与变体', f'{stem} 状态',
                    f'无独立 Blocks.java 常量（属于 ColorCollection/WeatheringCopperCollection/辅助注册或变体方块）; variants={bs["variants"]}; 属性={pv}',
                    f'assets/minecraft/blockstates/{stem}.json')
                add(D_BLK, '方块源码位置', f'{stem} 注册（辅助）',
                    '由 Blocks.java 中的集合辅助方法批量注册（如 ColorCollection.registerBlocks / WeatheringCopperCollection.registerBlocks / registerWall 等），逐个属性见状态行。',
                    'net/minecraft/world/level/block/Blocks.java')
        made += 1
    # constants that have no same-named blockstate (e.g. wall variants)
    extras = 0
    for nm, r in byname.items():
        if nm in matched_files: continue
        ident, cls, dtxt, kv, push, flags, fn, line = describe(r, nm)
        add(D_BLK, '方块基础属性', f'{nm}（{ident}，无同名 blockstate）',
            f'实现类={cls or "?"}; 硬度/抗爆={dtxt}; 声音={kv.get("sound","?")}; 活塞反应={push}; 注册方式={fn}',
            f'net/minecraft/world/level/block/Blocks.java:{line}')
        extras += 1
    print('[blocks] blockstate files', len(bs_files), 'constants matched', len(matched_files), 'extra constants', extras, 'rows', len(atoms), flush=True)


# =====================================================================
# 20: item profiles
# =====================================================================
def add_items():
    items_java = SRC / 'net/minecraft/world/item/Items.java'
    s, regs = registrations(items_java, 'Item')
    byname = {r['name'].lower(): r for r in regs}
    itemdir = ASSETS / 'items'
    files = sorted(itemdir.glob('*.json'))
    seen = set()
    for f in files:
        stem = f.stem
        seen.add(stem)
        try:
            j = json.load(open(f, encoding='utf-8'))
        except Exception:
            j = {}
        jtxt = clean(json.dumps(j, ensure_ascii=False, separators=(',', ':')), 220)
        r = byname.get(stem)
        src = f'assets/minecraft/items/{stem}.json'
        if r:
            body = ' '.join(r['args'])
            cls = ''
            m = re.search(r'new\s+(\w+Item)\s*\(', body)
            if m: cls = m.group(1)
            elif '::new' in body:
                m2 = re.search(r'(\w+)::new', body)
                if m2: cls = m2.group(1)
            attrs = []
            for k in ['stacksTo','durability','fireResistant','rarity','food','component','useBlockDescriptionPrefix','useItemDescriptionPrefix','setNoRepair','repairable','useCooldown','equippedBy','useItemDescriptionPrefix']:
                v = prop_call(body, k)
                if v is not None:
                    attrs.append(f'{k}({clean(v, 120)})')
            fn = r['fn']
            src2 = f'net/minecraft/world/item/Items.java:{r["line"]}'
            add(D_ITEM, '物品注册属性', stem,
                f'注册函数={fn}; 实现类={cls or ("BlockItem/方块物品（registerBlock）" if fn=="registerBlock" else "默认 Item/辅助工厂")}; 属性调用={"; ".join(attrs) or "（使用默认 Item.Properties）"}; 资源定义={jtxt}',
                f'{src}; {src2}')
        else:
            add(D_ITEM, '物品资源定义（无 Items.java 同名常量）', stem,
                f'由辅助/数据驱动或其他注册入口生成; assets items 定义={jtxt}',
                src)
    # constants not present in assets/items
    extra = 0
    for nm, r in byname.items():
        if nm in seen: continue
        body = ' '.join(r['args'])
        cls = ''
        m = re.search(r'new\s+(\w+Item)\s*\(', body)
        if m: cls = m.group(1)
        attrs = []
        for k in ['stacksTo','durability','fireResistant','rarity','food','component']:
            v = prop_call(body, k)
            if v is not None: attrs.append(f'{k}({clean(v, 120)})')
        add(D_ITEM, '物品注册属性（无同名 assets/items 文件）', nm, f'注册函数={r["fn"]}; 类={cls or "?"}; 属性={"; ".join(attrs) or "默认"}; 表达式={clean(body, 320)}', f'net/minecraft/world/item/Items.java:{r["line"]}')
        extra += 1
    print('[items] assets files', len(files), 'constants', len(regs), 'extra', extra, 'rows', len(atoms), flush=True)


# =====================================================================
# 21: entity type profiles
# =====================================================================
def add_entities():
    et_java = SRC / 'net/minecraft/world/entity/EntityTypes.java'
    s, regs = registrations(et_java, 'EntityType')
    for r in regs:
        body = ' '.join(r['args'])
        cat = ''
        m = re.search(r'MobCategory\.(\w+)', body)
        if m: cat = m.group(1)
        cls = ''
        m = re.search(r'(\w+)::new', body)
        if m: cls = m.group(1)
        else:
            m = re.search(r'of\((\w+Factory|\(\)\s*->[^,]+)', body)
            if m: cls = m.group(1)[:60]
        sized = prop_call(body, 'sized')
        eye = prop_call(body, 'eyeHeight')
        track = prop_call(body, 'clientTrackingRange')
        upd = prop_call(body, 'updateInterval')
        flags = [f for f in ['fireImmune','noLootTable','noSave','noSummon','dontTrackDeltas','noUpdateInterval','canSpawnFarFromPlayer','allowPeaceful'] if has_call(body, f)]
        # mobCategory builder calls in 26.3 may include .notInPeaceful etc
        line = r['line']
        add(D_ENT, '实体注册属性', r['name'].lower(),
            f'类别={cat or "?"}; 工厂/类={cls or "?"}; 碰撞箱={sized or "?"}; 眼高={eye or "?"}; 客户端追踪范围={track or "?"} 区块; 更新间隔={upd or "默认1 tick"}; 标记={", ".join(flags) or "无"}; 注册条目={clean(body, 420)}',
            f'net/minecraft/world/entity/EntityTypes.java:{line}')
        if sized:
            nums = re.findall(r'-?\d+(?:\.\d+)?[FfDd]?', sized)
            if len(nums) >= 2:
                w = float(nums[0].rstrip('FfDd')); h = float(nums[1].rstrip('FfDd'))
                add(D_ENT, '实体碰撞箱/追踪', r['name'].lower() + ' 尺寸',
                    f'宽={w:g}格, 高={h:g}格, 眼高={eye or "?"}, 追踪范围={track or "?"}区块, 更新间隔={upd or "默认"}, 类别={cat}',
                    f'net/minecraft/world/entity/EntityTypes.java:{line}')
    print('[entities] constants', len(regs), 'rows', len(atoms), flush=True)


# =====================================================================
# 18: technical domain helpers
# =====================================================================
def add_curated_tech():
    sys.path.insert(0, str(SRCS))
    import mechanics_26_3 as M
    for cat, name, detail, src in M.ENTRIES:
        add(D_TECH, cat, name, detail, src)
    print('[tech] curated', len(M.ENTRIES), flush=True)


def add_gamerules():
    gj = SRC / 'net/minecraft/world/level/gamerules/GameRules.java'
    txt = open(gj, encoding='utf-8').read()
    lang = json.load(open(ASSETS / 'lang/en_us.json', encoding='utf-8'))
    pat = re.compile(r'(?:registerBoolean|registerInteger|registerDouble|registerEnum)\s*\(\s*"([a-z0-9_]+)"\s*,\s*GameRuleCategory\.(\w+)\s*,([^;]+?)\);', re.S)
    # safer: split per statement starting with 'public static final GameRule'
    n = 0
    for m in re.finditer(r'public static final GameRule<[^>]+> (\w+) =\s*(register\w+)\((.*?)\);', txt, re.S):
        const, fn, args = m.group(1), m.group(2), m.group(3)
        parts = [clean(x) for x in split_args(args)]
        if len(parts) < 3: continue
        key = parts[0].strip('"')
        cat = parts[1].replace('GameRuleCategory.', '')
        rest = ', '.join(parts[2:])
        camel = re.sub(r'_([a-z])', lambda mo: mo.group(1).upper(), key)
        en = lang.get('gamerule.' + camel) or lang.get('gamerule.' + camel.replace('_', '')) or ''
        desc = lang.get('gamerule.' + camel + '.description') or ''
        # Some 26.3 renamed keys may still use camel in lang; fallback search by fuzzy
        add(D_TECH, 'Gamerule 游戏规则 26.3', key,
            f'类型={fn.replace("register","")}; 分类={cat}; 默认/参数={rest}; 英文名={en or "（未找到lang键）"}; 描述={desc or "（无描述）"}',
            'net/minecraft/world/level/gamerules/GameRules.java:'
            + str(txt.count('\n', 0, m.start()) + 1))
        n += 1
    print('[tech] gamerules', n, flush=True)


def add_server_props():
    p = SRC / 'net/minecraft/server/dedicated/DedicatedServerProperties.java'
    txt = open(p, encoding='utf-8').read()
    n = 0
    for m in re.finditer(r'public final (?:Settings<\w+>\.MutableValue<\w+>|[A-Za-z0-9_<>\[\].]+) (\w+) = this\.(get|getMutable)\("([^"]+)",\s*([^;]+?)\);', txt):
        field, fn, key, default = m.groups()
        add(D_TECH, 'server.properties 服务端配置 26.3', key,
            f'Java 字段={field}; 类型/读取={fn}; 默认值={clean(default, 200)}; 行号={txt.count(chr(10),0,m.start())+1}',
            f'net/minecraft/server/dedicated/DedicatedServerProperties.java:{txt.count(chr(10),0,m.start())+1}')
        n += 1
    print('[tech] server.properties', n, flush=True)


def add_carpet_fixes():
    wp = SRCS / 'carpet_fixes_wiki.md'
    txt = open(wp, encoding='utf-8').read()
    parts = re.split(r'^## ', txt, flags=re.M)[1:]
    n = 0
    for part in parts:
        lines = part.splitlines()
        if not lines: continue
        name = lines[0].strip()
        body = '\n'.join(lines[1:]).strip()
        cats = re.findall(r'Categories:\s*(.+)', body)
        catstr = cats[-1].strip() if cats else ''
        catset = set(re.findall(r'`([^`]+)`', catstr))
        desc_lines = []
        for ln in body.splitlines():
            if ln.startswith('* '): break
            if ln.strip(): desc_lines.append(ln.strip())
        desc = ' '.join(desc_lines)
        mcids = sorted(set(re.findall(r'MC-\d+', body)))
        typ = re.search(r'Type:\s*`([^`]+)`', body)
        default = re.search(r'Default value:\s*`([^`]*)`', body)
        category = 'Carpet Fixes 原版Bug规则：DUPE 复制类' if 'DUPE' in catset else ('Carpet Fixes 原版Bug规则：BUGFIX 修复类' if 'BUGFIX' in catset else 'Carpet Fixes 原版Bug规则：其他')
        add(D_TECH, category, name,
            f'{desc}; 规则类型={typ.group(1) if typ else "?"}; 默认={default.group(1) if default else "?"}; 分类={",".join(sorted(catset)) or "?"}; 关联MC={", ".join(mcids) or "无"}; 说明：这是 Carpet Fixes 列出的原版行为/修复开关，开启该规则即修复描述中的原版行为（多数 bug 在 26.x 仍存在，具体按 26.3 源码/实测）。',
            'https://github.com/fxmorin/carpet-fixes/wiki/Available-Settings#' + name.lower())
        n += 1
    print('[tech] carpet fixes', n, flush=True)


def add_farm_tables():
    from bs4 import BeautifulSoup
    s = open(SRCS / 'technical_farms_26.2.html', encoding='utf-8', errors='ignore').read()
    soup = BeautifulSoup(s, 'lxml')
    art = soup.find('article') or soup
    url = 'https://blog.disappear.website/posts/minecraft/minecraft-technical-farms-research/'
    heads = []
    n = 0
    h2 = h3 = ''
    for el in art.find_all(['h2', 'h3', 'table']):
        if el.name == 'h2':
            h2 = clean(el.get_text(' ', strip=True)); h3 = ''
        elif el.name == 'h3':
            h3 = clean(el.get_text(' ', strip=True))
        else:
            rows = el.find_all('tr')
            if len(rows) < 2: continue
            hdr = [clean(c.get_text(' ', strip=True)) for c in rows[0].find_all(['th', 'td'])]
            # skip legend tables
            if hdr[:2] in (['标记', '含义'], ['版本', '对生电设计的主要影响']): continue
            heading = (h2 + (' / ' + h3 if h3 else '')).strip(' /')
            if not heading: continue
            for tr in rows[1:]:
                cells = [clean(c.get_text(' ', strip=True)) for c in tr.find_all(['th', 'td'])]
                if not any(cells): continue
                nm = cells[0]
                kv = []
                for i in range(1, min(len(cells), len(hdr))):
                    kv.append(f'{hdr[i]}={cells[i]}')
                add(D_TECH, '生电机器与产物全景（截至26.2调研，26.3对照）', nm,
                    f'[{heading}] ' + '; '.join(kv) + '; 注：该调研截止 26.2，若涉及 26.3 改动（坐垫/硫磺/朱砂/末地传送门变更等）请结合域16/17/18的 26.3 条目核对。',
                    url + '#%E8%B0%83%E7%A0%94%E5%8F%A3%E5%BE%84%E4%B8%8E%E5%9B%BE%E4%BE%8B')
                n += 1
    print('[tech] farm table rows', n, flush=True)


# =====================================================================
# 22: JSON leaf expansion
# =====================================================================
def json_leaves(o, path=''):
    if isinstance(o, dict):
        if not o:
            yield path or '/', 'object', '{}'
        else:
            for k, v in o.items():
                yield from json_leaves(v, path + '/' + str(k))
    elif isinstance(o, list):
        if not o:
            yield path or '/', 'array', '[]'
        else:
            for i, v in enumerate(o):
                yield from json_leaves(v, path + '/' + str(i))
    else:
        if o is None: t = 'null'; v = 'null'
        elif isinstance(o, bool): t = 'bool'; v = 'true' if o else 'false'
        elif isinstance(o, (int, float)): t = 'number'; v = repr(o)
        else: t = 'string'; v = str(o)
        yield path or '/', t, v


def add_json_leaves():
    total = 0
    for base, sub in ((DATA, 'data/minecraft'), (ASSETS, 'assets/minecraft')):
        files = sorted(base.rglob('*.json'))
        for f in files:
            rel = str(f.relative_to(SRC)).replace('\\', '/')
            if rel.endswith('/lang/en_us.json'):
                continue
            try:
                j = json.load(open(f, encoding='utf-8'))
            except Exception as e:
                add(D_JSON, 'JSON 解析失败', rel, f'无法解析：{e}', rel)
                total += 1
                continue
            parts = rel.split('/')
            if rel.startswith('data/'):
                cat = 'JSON配置: ' + '/'.join(parts[2:4])
            else:
                cat = 'JSON资源: ' + '/'.join(parts[2:3])
            for lp, t, v in json_leaves(j):
                name = rel + ' § ' + (lp if lp else '/')
                add(D_JSON, cat, name, f'类型={t}; 值={v}', f'src/{rel}:{lp or "/"}')
                total += 1
    print('[json] leaves', total, flush=True)


# =====================================================================
# 23: NBT structure templates
# =====================================================================
def add_structures():
    import nbtlib
    base = DATA / 'structure'
    files = sorted(base.rglob('*.nbt'))
    nsum = nstate = 0
    for f in files:
        rel = str(f.relative_to(base)).replace('\\', '/')
        src = 'src/data/minecraft/structure/' + rel
        try:
            n = nbtlib.load(str(f))
        except Exception as e:
            add(D_NBT, 'NBT 解析失败', rel, f'无法解析：{e}', src); continue
        size = list(n.get('size', []))
        blocks = n.get('blocks', [])
        ents = n.get('entities', [])
        pals = n.get('palette')
        palettes = n.get('palettes')
        multiple = False
        if pals is None and palettes is not None:
            multiple = True
            try:
                pals = palettes[0]
            except Exception:
                pals = []
        if pals is None: pals = []
        # count state indices
        cnt = Counter()
        for b in blocks:
            try: cnt[int(b.get('state', -1))] += 1
            except Exception: pass
        add(D_NBT, '结构模板摘要', rel,
            f'size={size}; 调色板块数={len(pals)}; blocks={len(blocks)}; entities={len(ents)}; 多调色板列表={multiple}（{len(palettes) if palettes is not None else 0} 套）; DataVersion={n.get("DataVersion")}',
            src)
        nsum += 1
        for i, p in enumerate(pals):
            try:
                pid = str(p.get('id', p.get('Name', '?')))
                props = p.get('properties', p.get('Properties'))
                if props is not None:
                    pv = ', '.join(f'{k}={props[k]}' for k in sorted(props.keys()))
                else:
                    pv = ''
            except Exception:
                pid = '?'; pv = ''
            add(D_NBT, '结构模板方块构成', f'{rel} #{i} {pid}',
                f'方块={pid}; 状态属性=[{pv}]; 调色板索引={i}; 该模板中放置次数={cnt.get(i, 0)}; 占本模板blocks比例={cnt.get(i,0)/max(1,len(blocks)):.1%}',
                f'{src}#palette/{i}')
            nstate += 1
    print('[nbt] templates', nsum, 'palette states', nstate, flush=True)


# =====================================================================
# 24: PNG texture metadata
# =====================================================================
def add_textures():
    from PIL import Image
    base = ASSETS / 'textures'
    files = sorted(base.rglob('*.png'))
    n = 0
    for f in files:
        rel = str(f.relative_to(base)).replace('\\', '/')
        src = 'src/assets/minecraft/textures/' + rel
        cat = '纹理: ' + rel.split('/')[0]
        try:
            im = Image.open(f)
            w, h = im.size
            mode = im.mode
            try:
                alpha = 'A' in mode or (mode == 'P' and 'transparency' in im.info)
                if alpha:
                    rgba = im.convert('RGBA')
                    a = rgba.getchannel('A')
                    amin, amax = a.getextrema()
                    bbox = a.getbbox()
                    ainfo = f'alpha范围={amin}..{amax}; 非透明bbox={bbox}'
                else:
                    ainfo = '无透明通道'
            except Exception:
                ainfo = 'alpha读取失败'
            mcmeta = '有动画/附加mcmeta' if (f.parent / (f.name + '.mcmeta')).exists() else '无mcmeta'
            add(D_TEX, cat, rel,
                f'{w}x{h}px; mode={mode}; 文件大小={f.stat().st_size}B; {ainfo}; {mcmeta}',
                src)
            n += 1
        except Exception as e:
            add(D_TEX, '纹理读取失败', rel, f'PIL 读取失败: {e}', src)
    # orphan mcmeta
    for f in sorted(base.rglob('*.png.mcmeta')):
        rel = str(f.relative_to(base)).replace('\\', '/')
        try: j = json.load(open(f, encoding='utf-8'))
        except Exception: j = {}
        add(D_TEX, '纹理动画mcmeta', rel, 'mcmeta=' + clean(json.dumps(j, ensure_ascii=False, separators=(',', ':')), 360), 'src/assets/minecraft/textures/' + rel)
    print('[tex] png', n, flush=True)


# =====================================================================
# output
# =====================================================================
def write_outputs(all_rows):
    csv_out = DOCS / 'vanilla-26.3-ultra-catalog.csv'
    md_out = DOCS / 'VANILLA-26.3-ULTRA-CATALOG.md'
    total = len(all_rows)
    ids = [f'MC26.3-{i:07d}' for i in range(1, total + 1)]
    dom_counts = Counter(r[0] for r in all_rows)
    dom_cat = OrderedDict()
    for d in list(dom_counts.keys()):
        dom_cat.setdefault(d, OrderedDict())
    for r in all_rows:
        dom_cat[r[0]].setdefault(r[1], 0)
        dom_cat[r[0]][r[1]] += 1
    # CSV
    t0 = time.time()
    with open(csv_out, 'w', encoding='utf-8-sig', newline='') as f:
        w = csv.writer(f, quoting=csv.QUOTE_MINIMAL)
        w.writerow(['编号', '域名', '类别', '名称', '详情', '来源'])
        for i, r in enumerate(all_rows):
            w.writerow([ids[i], r[0], r[1], r[2], r[3], r[4]])
    print('[out] csv', csv_out, csv_out.stat().st_size, 'in', round(time.time()-t0, 1), 's', flush=True)
    # MD
    t0 = time.time()
    with open(md_out, 'w', encoding='utf-8') as f:
        f.write('# Minecraft Java 26.3 ULTRA 全特性 / 机制 / Bug 级目录\n\n')
        f.write(f'- 生成日期：2026-12-31\n- 总条目：**{total:,}**（原 200,017 条基础目录 + {total-200017:,} 条扩展）\n')
        f.write('- 数据源：本地官方 `client-26.3.jar` 解包分析源 `mc-26.3-analysis`（源码/数据/资源）+ minecraft.net 26.3 官方公告 + Mojira 26.3 问题 + Carpet Fixes/Paper 文档 + 生电机器调研（截至26.2）。\n')
        f.write('- 编号格式 `MC26.3-0000001` 起连续；CSV 同名字段：编号,域名,类别,名称,详情,来源。\n\n')
        f.write('## 域统计\n\n| 域 | 条目 | 类别数 |\n|---|---:|---:|\n')
        for d, c in dom_counts.items():
            f.write(f'| {d} | {c:,} | {len(dom_cat[d]):,} |\n')
        f.write(f'| **合计** | **{total:,}** | **{sum(len(v) for v in dom_cat.values()):,}** |\n\n')
        f.write('> 26.3 口径提醒：官方修复 bug 全部来自 26.3 正式版发布公告；26.3 后（26.4 Snapshot）修复的 26.3 漏洞单列在域18“26.3 Bug 级特性”；源码级条目直接标注 `net/minecraft/...` 与行号/路径。\n\n')
        curd = None; curc = None
        for i, r in enumerate(all_rows):
            d, c, name, detail, src = r
            if d != curd:
                f.write(f'\n# {d}\n\n'); curd = d; curc = None
            if c != curc:
                f.write(f'\n## {c}\n\n'); curc = c
            f.write(f'- `{ids[i]}` **{name}** — {detail} ｜ 来源：{src}\n')
    print('[out] md', md_out, md_out.stat().st_size, 'in', round(time.time()-t0, 1), 's', flush=True)
    return dom_counts


def main():
    t0 = time.time()
    base = load_base()
    add_official()
    add_curated_tech()
    add_gamerules()
    add_server_props()
    add_carpet_fixes()
    add_farm_tables()
    add_blocks()
    add_items()
    add_entities()
    add_json_leaves()
    add_structures()
    add_textures()
    print('[all] base', len(base), 'atoms', len(atoms), 'total', len(base) + len(atoms), flush=True)
    all_rows = base + atoms
    dom_counts = write_outputs(all_rows)
    print('[done]', round(time.time()-t0, 1), 's', flush=True)
    for k, v in dom_counts.items():
        print(f'  {k}: {v}', flush=True)


if __name__ == '__main__':
    main()
