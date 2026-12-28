# 来源与使用声明 / NOTICE

## 项目性质

MC-ASM 是 **clean-room 行为重写** 项目：依据公开协议、数据格式、行为语义与本地反编译源码的“理解”，用纯 x86-64 GAS Intel syntax 汇编重新实现 Minecraft Java 26.3 客户端行为。本仓库与归档不包含、不复制、不逐行翻译 Mojang 官方 Java 源码；本地分析目录（`mc-26.3-analysis`）不随仓库发布。

## 官方派生数据

`src/*_data.asm`、`src/class_index.asm`、`src/vanilla_textures.asm`、`src/vanilla_gui.asm`、`src/vanilla_sky.asm` 等 B2 数据表由本地 Minecraft Java 26.3 资源或源码分析结果派生（配方、战利品、成就、世界生成、标签、交易、类索引、纹理/GUI/字体/天空数据等），仅用于互操作性与格式研究。它们不是 Mojang 官方源码，也不代表 Mojang 的认可。

## 商标与权利

Minecraft 是 Mojang Studios / Microsoft 的商标与作品。本项目与 Mojang Studios、Microsoft 无任何关联，未获其赞助或背书。所有第三方名称、商标与资源归其各自权利人所有。

## 许可证状态

本仓库当前未声明开源许可证；除非另有书面许可，保留所有权利。如后续添加许可证，以仓库根目录的 `LICENSE` 文件为准，且不覆盖前述第三方权利。

## 状态与可靠性

本项目为开发中 WIP（截至 Slice 45），**不是完整原版 Minecraft 客户端**。测试与验证结果仅对应当前提交和归档中的构建产物；请以 `docs/` 下的切片报告、验证日志与来源标注为准。
