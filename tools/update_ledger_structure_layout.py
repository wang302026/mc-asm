#!/usr/bin/env python3
"""Update P0 MC26.3-0000097 (structure sets) evidence for Slice 63 + Slice 64.
Does NOT mark the row passed: 8 of 21 structure sets still use hand blueprints,
loot tables for template chests/spawners are not yet wired to container runtime,
the climate biome source is the deterministic terrain_rules noise + bio_select
approximation rather than the exact official 6-parameter multi-noise router,
and the rebuilt APK has not been re-verified on a physical arm64 device."""
import csv, hashlib, json, os
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LEDGER = ROOT / 'docs' / 'catalog-compliance-ledger.csv'
MANIFEST = ROOT / 'docs' / 'catalog-compliance-manifest.json'
ROW = 'MC26.3-0000097'
TEXT = (
    'Slice 63：新增 A 手写 structure_layout.asm，21套手写蓝图+3操作码解释器+维度/群系/深度过滤+'
    'sl_ground_y+21位sl_chunk_mask+sl_place_dimension_structures写入ChunkGrid，chunk_stream overworld装饰'
    '阶段真实放置，selftest63 289条断言。'
    'Slice 64：新增 A 手写 structure_template.asm(官方NBT模板装填器/template ptr/info/content/hash/'
    'st_exec_template/st_place_set_at，优先官方模板、无模板回退手写蓝图)、B2 structure_template_data.asm'
    '(从client-26.3.jar 13个structure_set官方NBT模板合并生成：13套模板/4475方块/10个内容物方块'
    'chest/spawner/trial_spawner/barrel/furnace，工具tools/gen_structure_templates.py，含残留校验)；'
    '新增A手写 biome_climate.asm(复用terrain_rules大陆性/侵蚀/峰谷/怪异度噪声+bio_select 30群系+4类'
    '结构群系代理映射，替换结构放置路径上的简化四群系gen_biome_id_at)；纹理bank扩到94张(official id '
    '32..93，world_shader状态336..397=tex+304)，覆盖木板/深板岩/凝灰岩/铜家族/紫珀/末地石砖/箱子/'
    '刷怪笼/试炼刷怪笼/保险库/岩浆块/海晶灯/羊毛/陶瓦等；chunk_stream在nether(dim1)与end(dim2)生成函数'
    '接入sl_place_dimension_structures；新增selftest64 137条断言(模板表13套尺寸/计数/哈希、内容物API、'
    '村庄/试炼模板真实落块与箱子/试炼刷怪笼坐标、回退蓝图、纹理映射、气候群系源、dim1/dim2放置)。'
    '全量自测269552 passed/0 failed；tools/verify.sh 7/7 PASS；tools/replay_20tps.sh 以+ w后20个'
    'step 1固定刻脚本回放两次，stdout/PPM帧哈希一致、世界区域文件集合与大小一致。'
    '缺口：其余8个无单区块官方NBT模板的结构集(buried_treasures/desert_pyramids/jungle_temples/'
    'mineshafts/nether_complexes/ocean_monuments/strongholds/swamp_huts)仍用手写蓝图；未实现原版完整'
    '6参数multi-noise router(当前为确定性terrain_rules噪声+bio_select 30群系近似，非逐位对齐原版'
    'Climate.ParameterList)；模板内的箱子/刷怪笼/试炼刷怪笼/熔炉/木桶只落方块状态并暴露内容物表，'
    '尚未接入战利品表/容器运行时的实际物品生成；APK已加GLIBC_TUNABLES=glibc.pthread.rseq=0并重打包'
    '但未在真机复验；故保持候选未标通过。'
)

def main():
    tmp = LEDGER.with_suffix('.csv.tmp')
    seen = False
    with open(LEDGER, encoding='utf-8-sig', newline='') as fin, \
         open(tmp, 'w', encoding='utf-8-sig', newline='') as fout:
        r = csv.reader(fin); w = csv.writer(fout)
        w.writerow(next(r))
        for row in r:
            if row and row[0] == ROW:
                row[8] = ('structure_set,structure_set_data,structure_placement,structure_layout,'
                          'structure_template,structure_template_data,biome_climate,structure_gen,structure_rules')
                row[9] = '候选模块存在（待逐条断言）'
                row[10] = TEXT
                seen = True
            w.writerow(row)
    if not seen:
        tmp.unlink()
        raise SystemExit(f'missing row {ROW}')
    os.replace(tmp, LEDGER)
    sha = hashlib.sha256(LEDGER.read_bytes()).hexdigest()
    m = json.load(open(MANIFEST, encoding='utf-8'))
    m['ledger_sha256'] = sha
    m['ledger_rows'] = 419565
    MANIFEST.write_text(json.dumps(m, ensure_ascii=False, indent=2), encoding='utf-8')
    print('structure_layout row updated (NOT passed)', ROW, 'ledger_sha256', sha)

if __name__ == '__main__':
    main()
