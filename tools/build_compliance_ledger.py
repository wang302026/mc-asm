#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Build a 1:1 acceptance ledger for every row of the 26.3 ULTRA catalog.

For every catalog item, records:
  priority, acceptance type, requirement, verification method,
  candidate asm modules, current status, gap/evidence.
Status is deliberately conservative: nothing is marked 已通过 without
executable evidence. This ledger is the single source of truth for the
catalog compliance gate (tools/verify_catalog_gate.py).
"""
import csv, re, sys
from pathlib import Path
from collections import Counter, OrderedDict

MC = Path('/home/user/Doubao/chats/38461992984745474/mc-asm')
DOCS = MC / 'docs'
CAT = DOCS / 'vanilla-26.3-ultra-catalog.csv'
OUT = DOCS / 'catalog-compliance-ledger.csv'
SRC = MC / 'src'

COLS = ['编号','域名','类别','名称','优先级','验收类型','验收要求','核验方式','候选模块','当前状态','证据或缺口']


def load_modules():
    return sorted(p.stem for p in SRC.glob('*.asm') if not p.stem.startswith('selftest'))


MODS = load_modules()
MODSET = set(MODS)


def pick(*names):
    out = []
    for n in names:
        if n in MODSET and n not in out:
            out.append(n)
    return out


# domain -> candidate modules
DOMAIN_MODS = {
    '01': ['options_ext','menu_render_ext','sky_environment','sky_weather','fog','physics','player_physics','minecart_velocity','hud_survival','game_input','chunk_stream','hud'],
    '02': ['blockbehavior','block_tick','block_link','content26_3','redstone','redstone_rules','piston_move','fluid'],
    '03': ['item','inventory','recipe','recipe_data','smelting_rules','brewing_rules','content26_3'],
    '04': ['entity','mob','entity_ai','content26_3'],
    '05': ['worldgen','chunk_stream','terrain_rules','structure_gen','noise','cave_gen','biome_rules'],
    '06': ['structure_gen','structure_rules','structure_data','chunk_stream'],
    '07': ['recipe','recipe_data','smelting_rules','brewing_rules','brewing'],
    '08': ['loot','loot_data','loot_rules'],
    '09': ['advancement','advancement_data','advancement_rules'],
    '10': ['tag_data'],
    '11': ['content26_3','enchant_rules','effect_rules','potion','brewing_rules','tag_data','dimension_env'],
    '12': ['particle','sky_weather','juxebox','jukebox'],
    '13': ['vanilla_textures','vanilla_gui','vanilla_title','vanilla_sky','vanilla_end_sky','vanilla_end_flash','vanilla_end_gateway_beam','world_shader','rasterizer','options_ext'],
    '14': ['vanilla_gui','font','menu_render','gui_draw'],
    '15': [],  # reference index
    '16': ['content26_3','chunk_stream','terrain_rules','structure_gen','options_ext','vanilla_textures','vanilla_gui','sky_environment','worldgen'],
    '17': ['piston_move','redstone','block_tick','chunk_stream','world_render','rasterizer','gui_draw','options_ext','mob','entity_ai'],
    '18': ['piston_move','piston_progress','redstone','redstone_rules','redstone_delay','block_tick','blockbehavior','tnt_primed','chunk_stream','sculk_catalyst','sculk_sensor','sculk_shrieker','wind_charge','totem','content26_3','fluid','explosion?'],
    '19': ['blockbehavior','block_tick','block_link','content26_3','world_shader','redstone','piston_move','fluid'],
    '20': ['item','inventory','content26_3','recipe_data','item_cooldown','durability'],
    '21': ['entity','mob','entity_ai','pathfind','spawn_rules','content26_3'],
    '22': ['datalayer','worldgen','noise','structure_gen','loot_data','recipe_data','advancement_data','tag_data','vanilla_textures','world_shader'],
    '23': ['structure_gen','structure_rules','chunk_stream'],
    '24': ['vanilla_textures','vanilla_gui','vanilla_title','vanilla_sky','vanilla_end_sky','world_shader'],
}

KW_MODS = [
    (['活塞','piston','piston_move','粘性','黏性','b36','复制','dupe','地毯','铁轨','tnt','更新抑制','quasi','准连接','bud'], ['piston_move','piston_progress','redstone','block_tick','tnt_primed','block_link']),
    (['红石','redstone','comparator','比较器','中继器','repeater','观察者','observer','侦测器','sculk','幽匿','标靶','target','避雷针','lightning','铜灯','copper_bulb'], ['redstone','redstone_rules','redstone_delay','comparator_mode','sculk_sensor','sculk_sensor_listener','target_block','lightning_rod','copper_bulb']),
    (['爆炸','tnt','creeper','苦力怕','凋灵','wither','末影水晶','end_crystal','雷','lightning'], ['tnt_primed','creeper_swell','end_crystal','combat','lightning_bolt']),
    (['流体','水','熔岩','lava','fluid','气泡柱','bubble','含水','waterlogged'], ['fluid','lava_decay','bubble_column']),
    (['船','boat','冰','ice','矿车','minecart','轨道','rail'], ['minecart_velocity','piston_move','physics']),
    (['区块','chunk','ticket','传送门','portal','末影珍珠','ender_pearl'], ['chunk_stream','portal','ender_pearl','portal_block','portal_cooldown','portal_wait']),
    (['实体','entity','mob','刷怪','spawn','生物','村民','villager','iron_golem','铁傀儡'], ['entity','mob','entity_ai','spawn_rules','pathfind','play_host']),
    (['附魔','enchant','酿造','brew','药水','potion'], ['enchant','enchant_rules','brewing','brewing_rules','potion']),
    (['熔炉','furnace','熔炼','smelt','配方','recipe'], ['furnace','smelting_rules','recipe','recipe_data']),
    (['战利品','loot'], ['loot','loot_data','loot_rules']),
    (['进度','advancement'], ['advancement','advancement_data','advancement_rules']),
    (['声音','sound','音效','audio'], []),
    (['纹理','texture','模型','model','gui','界面','字体','font','语言','lang'], ['vanilla_textures','vanilla_gui','vanilla_title','font','world_shader','gui_draw','menu_render']),
    (['天气','weather','雷暴','雨','雪'], ['sky_weather','weather','sky_environment']),
    (['坐垫','cushion','稻草床','straw','硫','sulfur','朱砂','cinnabar','杨树','poplar','架子蘑菇','shelf','红灌木','red_shrub','营地','camp','地图'], ['content26_3','chunk_stream','terrain_rules','structure_gen']),
]

CAT_MODS = [
    (['26.3 Bug 级特性','复制漏洞','活塞:复制漏洞','更新系统','红石:','爆炸','流体','区块与加载','实体与生物','世界边界'], ['piston_move','redstone','block_tick','chunk_stream','tnt_primed','content26_3','entity_ai','fluid']),
    (['Gamerule'], ['game_rules']),
    (['server.properties'], ['server','runtime']),
    (['生电机器'], ['ticket?']),
    (['Carpet Fixes'], ['piston_move','redstone','block_tick','tnt_primed','chunk_stream']),
]


def norm(s):
    return (s or '').lower()


def candidate_modules(dom, cat, name, detail):
    text = norm(name + ' ' + detail + ' ' + cat)
    mods = []
    # exact module stem appearing in name/category (e.g. copper_bulb)
    for m in MODS:
        if '_' in m and (m in text or m.replace('_', ' ') in text):
            if m not in mods: mods.append(m)
    for kws, ms in KW_MODS:
        if any(norm(k) in text for k in kws):
            for m in ms:
                if m not in mods: mods.append(m)
    for kws, ms in CAT_MODS:
        if any(norm(k) in norm(cat) for k in kws):
            for m in ms:
                if m not in mods: mods.append(m)
    for m in DOMAIN_MODS.get(dom, []):
        if m in MODSET and m not in mods: mods.append(m)
    mods = [m for m in mods if m in MODSET][:5]
    return mods


def priority_type(dom, cat, name, detail):
    # priorities: P0 core/behavior/bug; P1 data/gameplay; P2 breadth; REF reference index
    if dom == '15':
        return 'REF', '源码映射参考', '不单独作为玩家行为验收项；用于反查官方 26.3 类/方法/字段，映射到行为条目后进入自动断言。'
    if dom == '17':
        return 'P0', '行为回归（官方修复Bug）', '必须复现官方 26.3 修复后的行为（不得回归该 Bug）；建立复现步骤/输入状态与期望结果断言。'
    if dom == '18':
        if any(k in cat for k in ['活塞:复制漏洞','复制漏洞:历史','26.3 Bug 级特性','更新系统:链式上限与更新抑制','活塞:基础结构','红石:元件与特性','爆炸与伤害']):
            return 'P0', '行为测试', '按条目描述在纯汇编版本实现一致行为；建立可重复输入（方块/红石/实体/刻时序）与期望输出断言，涉及版本差异须标注 26.3 状态。'
        if 'Carpet Fixes' in cat and 'DUPE' in cat:
            return 'P0', '行为回归', '对应原版 Bug/复制行为：要么在 26.3 复刻中保留（vanilla 行为），要么明确列为“不修复/修复”一致性说明；有测试用例。'
        if 'Gamerule' in cat or 'server.properties' in cat:
            return 'P1', '配置/规则核对', '规则键名、默认值、范围/类型与 26.3 源码一致，并能通过规则 API/命令查询/修改。'
        if '生电机器' in cat:
            return 'P2', '系统集成/玩法', '按条目验证所需机制的组合可行性（机器族可由基础机制推导，不要求内置成品机器）。'
        return 'P1', '行为/规则测试', '按条目验收：实现 26.3 对应机制或原版 Bug 行为，并有断言/回放证据。'
    if dom == '16':
        if any(k in cat for k in ['Fixed bugs']):
            return 'P0', '行为回归', '官方修复项：与域17同口径。'
        if any(k in cat for k in ['Technical Changes','Data Pack','Resource Pack','Commands','World Generation','Network','Protocol','Shaders','Post']):
            return 'P1', '数据/协议/行为', '26.3 官方变更项：数据格式/资源格式/命令/协议/渲染行为按公告落地。'
        return 'P0', '行为/数据/资源', '26.3 官方新特性或改动：在复刻中可观察地实现，并附测试/渲染/数据证据。'
    if dom in ('22',):
        return 'P1', '数据等价', 'JSON 配置文件逐键一致（键路径、类型、值）或运行时通过数据包/资源包解析得到同一语义；按官方 26.3 数据核对。'
    if dom in ('23',):
        return 'P1', '数据等价', '结构模板 NBT 调色板/方块状态/放置次数与官方 26.3 完全一致；生成或加载后可复现。'
    if dom in ('24',):
        return 'P1', '资源等价', '像素尺寸/通道/mcmeta 动画与官方 26.3 PNG 一致；实际渲染采样一致。'
    if dom in ('19','20','21'):
        return 'P1', '数据+行为', '官方 26.3 注册属性/行为字段一致：数据表比对 + 关键行为断言。'
    if dom in ('01',):
        return 'P0', '系统/性能/行为', '视频/帧率/光照/载具等系统规则按 26.3 实现并可量化测试（数值/时序/画面）。'
    if dom in ('02','03','04','05','06','07','08','10','11'):
        return 'P1', '数据+行为', '官方 26.3 注册表/数据/行为一致：数据表比对 + 抽样或全量行为断言。'
    if dom in ('09','12','13','14'):
        return 'P2', '数据/资源', '官方 26.3 数据/资源/本地化一致：逐条比对或渲染/音频输出证据。'
    return 'P1', '核对', '按条目执行一致性核验。'


def verification_method(atype):
    if atype.startswith('源码映射'):
        return '源码索引对照：映射到对应行为条目后计分，不单独计通过。'
    if atype.startswith('数据等价'):
        return '自动校验器：逐条与官方 26.3 data/ 文件/JSON 比对（字段路径+类型+值/内容摘要）。'
    if atype.startswith('资源等价'):
        return '自动校验器：PNG 尺寸/mode/alpha/mcmeta/字节摘要 + 渲染采样。'
    if atype.startswith('行为回归'):
        return '行为回归测试：复现步骤→期望结果（纯汇编 selftest/脚本回放/实机运行）。'
    if atype.startswith('配置/规则'):
        return '自动校验器读取规则表：键名/默认值/范围/分类 + API 查询。'
    if atype.startswith('数据/协议') or atype.startswith('数据/资源'):
        return '自动校验器 + 协议/数据回放 + 渲染/资源对比。'
    if atype.startswith('系统') or atype.startswith('行为') or atype.startswith('系统集成'):
        return '独立行为断言 + 确定性脚本回放（20 TPS 固定刻）+ 必要截图/数值记录。'
    return '独立断言/数据比对 + 评审复核。'


def main():
    src_rows = list(csv.reader(open(CAT, encoding='utf-8-sig')))
    hdr = src_rows[0]
    data = src_rows[1:]
    print('[ledger] catalog rows', len(data), flush=True)
    stats = Counter(); pstats = Counter(); tstats = Counter(); unmapped = Counter()
    with open(OUT, 'w', encoding='utf-8-sig', newline='') as f:
        w = csv.writer(f)
        w.writerow(COLS)
        for i, r in enumerate(data):
            cid, dom_full, cat, name, detail, src = r
            dom = dom_full[:2]
            pri, atype, req = priority_type(dom, cat, name, detail)
            mods = candidate_modules(dom, cat, name, detail)
            method = verification_method(atype)
            if pri == 'REF':
                status = '参考索引（不单独计通过）'; ev = 'domain 15 源码索引；需映射到行为/数据条目。'
            elif mods:
                status = '候选模块存在（待逐条断言）'; ev = '候选：' + ','.join(mods) + '；尚无该条目的执行证据。'
            else:
                status = '未映射（待实现/待补测试）'; ev = '无候选模块；需新实现或新增测试。'
                unmapped[dom] += 1
            # requirement keeps the official catalog detail, capped for readability
            req_txt = (req + ' ‖ 目录原文：' + detail)[:700]
            w.writerow([cid, dom_full, cat, name, pri, atype, req_txt, method, ','.join(mods) or '无', status, ev])
            stats[status] += 1; pstats[pri] += 1; tstats[atype] += 1
    print('[ledger] written', OUT, OUT.stat().st_size, flush=True)
    for k, v in pstats.most_common(): print('  priority', k, v)
    for k, v in stats.most_common(): print('  status', k, v)
    print('  unmapped by domain', dict(sorted(unmapped.items())))
    for k, v in tstats.most_common(): print('  type', k, v)


if __name__ == '__main__':
    main()
