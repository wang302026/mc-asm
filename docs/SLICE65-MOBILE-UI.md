# Slice 65 — Android 触控交互客户端（全屏 UI、摇杆/视角、热栏、菜单/指令栏）

日期：2027-01-01　工程：`/home/user/Doubao/chats/38461992984745474/mc-asm`

## 1. 本轮目标

用户要求 APK 的界面与 Rust 版 MC 安卓客户端“一样好用”，功能更多、界面更好用；同时立即交付 APK。Slice 64 的 APK 只是启动日志 + 单帧 PPM 查看器，不符合交互要求。本轮把 Android 层重写为完整的触控交互客户端，并为游戏内核增加面向触控的 `--mobile` 模式。

## 2. 内核改动（纯汇编，A 手写）

- `src/boot.asm`：识别新命令行参数 `--mobile` 并进入 `game_main`（不再落入 selftest）。
- `src/game_main.asm`：
  - 新增 `--mobile [out_dir]` 分支与 `gm_repl_main_mode(out_dir, width, height, radius)` 入口；
  - 移动模式固定 **320×180、视距 1 区块**：相比默认 640×360/半径 3，每帧方块面数从 ~69,000 降到 ~29,000–30,000，主机 x86_64 上从 ~1.4 s/刻降到 ~0.14–0.16 s/刻；
  - 仍使用同一套 REPL 指令（`+w/-w/+a/-a/+d/-d/+space/-space/+shift/-shift/+ctrl/-ctrl`、`mouse DX DY`、`hotbar N`、`mine`、`place_hotbar`、`inventory`、`time`、`weather`、`dimension`、`clouds`、`fog`、`offhand`、`mainarm`、`save`、`stats` 等），每次普通指令推进 1 个固定刻并写出真实 P6 PPM 帧。
- 默认 `--play` / `--repl` / `--menu` 行为不变；全量自测 269,552 条仍全部通过。

## 3. Android 客户端（Java 平台壳，仅 UI/进程桥接，不替代游戏核心）

### 3.1 `GameEngine.java`（新增）

- 启动持久化内核进程：`libmcasm_game.so --mobile <files>/mobile_out`；arm64 经 `libqemu_x86_64.so` 并注入 `GLIBC_TUNABLES=glibc.pthread.rseq=0`（保留 Slice 64 rseq 修复）；x86_64 直接执行。
- 单在途命令队列：最多 1 条指令等待内核回帧，回帧后自动发送下一条；视角增量 `pendingLook` 合并并按每条 ±90 限幅，避免拖拽产生指令积压。
- 自动维持按住按键的 `step 1`，松手后发送 `-key`；空闲时每 1.2 秒推进 1 刻；`mine` 按住时约每 220 ms 重复。
- 逐行解析内核输出：`frame=N ... ticks=... quads=...` → 解码 `frameN.ppm` → `Bitmap`；`repl: saved regions=` / `repl: command failed` 也会清除在途状态，避免卡死；记录延迟与平滑 FPS。
- `readPpm` 直接解析真实 P6 帧；没有任何图片生成/编辑逻辑或伪造帧。

### 3.2 `GameView.java`（新增，自绘全屏 HUD）

- 画面：把真实 PPM 帧（320×180）等比铺满屏幕（最近邻过滤保持像素风），顶部加渐变提升文字可读性。
- 左侧浮动虚拟摇杆：按下位置为圆心、可按斜向，死区 0.26；映射 `+w/+s/+a/+d`。
- 右侧拖动视角：映射 `mouse dx dy`，带灵敏度设置（默认 1.0×，0.3–3.0，SharedPreferences 持久化）。
- 右侧圆形按键：**挖**（按住连续 `mine`）、**放**（`place_hotbar`）、**跳**（按住 `+space`）、**蹲**（切换 `+shift/-shift`）、**跑**（切换 `+ctrl/-ctrl`）、**包**（`inventory`）；带按下/激活高亮与触觉反馈。
- 底部 9 格快捷栏：像素色块图标 + 数字 1–9，点按发 `hotbar delta` 并高亮当前格。
- 顶部状态胶囊：`MC·ASM 26.3 · 320×180 · N FPS`；右上 **指令**、**菜单** 两个胶囊按钮。
- 首次进入显示 6.5 秒操作提示；操作反馈 toast；支持多点触控（摇杆与视角同时操作，或摇杆+跳/挖）。

### 3.3 `MainActivity.java`（重写）

- 强制横屏 `sensorLandscape`、沉浸式全屏、常亮、深色主题、不依赖 XML 布局资源。
- 启动页：深色渐变 + “MC·ASM 26.3 / 纯汇编 Minecraft 移动端交互版” + 进度圈 + 启动状态/精简日志；启动失败显示退出码、最后日志与“重试启动”按钮。
- 菜单面板（双列可滚动，每个按钮都发送真实内核指令）：
  - 时间：日出 `time 0` / 正午 `time 6000` / 黄昏 `time 12000` / 午夜 `time 18000`
  - 天气：晴 `weather clear` / 雨 `weather rain` / 雷暴 `weather thunder`
  - 维度：主世界 / 下界 / 末地 `dimension ...`
  - 云/雾：`clouds off|fast|fancy`、`fog on|off`
  - 双持/主手：`mainarm left|right`、`offhand give|place|swap`
  - 快捷：`inventory`、`mine`、`place_hotbar`、`save`、`stats`
  - 触控：灵敏度 -/+、操作说明弹窗、退出游戏（确认后发送 `quit` 自动保存）
- 指令栏：顶部位置显示（避免横屏软键盘遮住输入框），支持手动输入任意上述 REPL 指令并发送；`help` 显示本地帮助弹窗，`quit/exit` 被拦截以防误退。
- 生命周期：`onPause` 释放所有按键、停止发送；`onResume` 恢复；`onDestroy` 发送 `quit` 并等待/销毁子进程；返回键逐级关闭指令栏/菜单/打开菜单。
- 菜单打开时禁用触控输入并释放按键；视角灵敏度持久化。

### 3.4 构建与清单

- `platform/android/AndroidManifest.xml`：`versionCode=2`、`versionName=slice65-mobile-ui-1`、`sensorLandscape`、`configChanges`、`adjustResize|stateHidden`、`Theme.Material.NoActionBar`。
- `tools/build_android.sh`：`javac` 编译 `platform/android/src/org/mcasm/launcher/*.java`（含 `GameEngine.java`、`GameView.java`、`MainActivity.java`）；其余继续用 SDK 35 `d8`/`aapt`/`zipalign`/`apksigner`。
- 构建命令（本机 QEMU 取自已安装 APK）：
  ```bash
  unzip -p dist/mc-asm-android.apk lib/arm64-v8a/libqemu_x86_64.so > /tmp/apkqemu/libqemu_x86_64.so
  QEMU_ARM64=/tmp/apkqemu/libqemu_x86_64.so JAVA_HOME=/home/user/tools/jdk25 \
    PATH=/home/user/tools/jdk25/bin:$PATH ./tools/build_android.sh
  ```

## 4. 验证与结果

| 检查 | 结果 |
|---|---|
| `./build.sh` | 成功；`build/mc-asm-slice55` = **30,068,760 字节**，SHA-256 `42e48a0827bcd29b4f2c3318d9c53d3ce45ef352a17e295c074f0f8825c137d7` |
| 全量自测 | **269,552 passed / 0 failed**（`docs/slice65-test.log`、`docs/slice65-selftest-full.log`） |
| `tools/verify.sh` | **7/7 PASS**（`docs/slice65-verify.log`；clean build / selftest / purity / determinism / bench / audit） |
| `--mobile` 实跑 | 320×180、半径 1；`frame1.ppm` P6 头 `P6 320 180 255`；命令序列 36 条全部回帧/确认，无失败（`tools/test_mobile_bridge.py`） |
| 持久化桥接时延（主机 x86_64） | 35 条回包：平均 **140.4 ms**，最小 0.1 ms（`save`），最大 **297.2 ms**；34 帧 PPM 均存在（对应约 7 FPS 上限，不含手机 QEMU 开销） |
| APK | `dist/mc-asm-android.apk` = **13,193,881 字节**，SHA-256 `7e75b53222794511ba67bce3dd7913df72209d104aec2559bfc88bad8c26a59a` |
| APK 签名 | `apksigner verify`：v1/v2/v3 均 true，1 signer（`docs/slice65-apk.log`） |
| APK 内容 | `classes.dex` 53,416 字节（含 `GameEngine`/`GameView`/`MainActivity` 及内部类）；双 ABI `libmcasm_game.so` SHA-256 均等于最终二进制 `42e48a...`；arm64 `libqemu_x86_64.so` 3,913,536 字节 |
| 清单 | versionCode 2 / versionName `slice65-mobile-ui-1`，launchable-activity `org.mcasm.launcher.MainActivity`，强制横屏 |
| 真实帧 | `--mobile` 生成的 320×180 P6 PPM 解码正常；**未使用图片生成/编辑** |

## 5. 与“Rust 版 MC 安卓界面一样好用 / 更好用”的差距（诚实记录）

1. **未在 Android 真机/模拟器上运行验证**：当前执行环境只有 x86_64 Linux 控制台，没有 adb 设备或 Android 模拟器；`exit=159` rseq 修复与 Slice 65 新 UI 均只完成编译、签名、APK 内容核验与主机侧协议/帧验证，未得到真机运行画面或帧率实测。
2. **arm64 仍是 QEMU 用户态转译**：真实 ARM64 手机通过 `qemu-x86_64` 执行 x86-64 静态 ELF，而非原生 ARM64 汇编后端；主机侧 140 ms/帧的时延在手机上会因翻译进一步放大，无法承诺与 Rust 原生客户端同等流畅度。
3. **320×180 / 1 区块视距**：为把每刻渲染压到可交互范围，移动模式降低了分辨率与视距；画面清晰度与视距明显低于完整 Bedrock/Rust 客户端。可在后续版本中做自适应分辨率/视距开关与网格缓存。
4. **UI 为 Java Canvas 自绘平台壳**：游戏核心仍是纯汇编；触控、菜单、指令栏、热栏、设置等交互已实现并可驱动真实内核命令，但“界面比 Rust 版更好用”是主观体验目标，需要真机长时间试玩、对比才能评估，不能凭静态代码宣称已达成。
5. **尚未实现的 Rust 级体验项**：鼠标键盘/手柄映射、可自定义按键布局、渲染分辨率与视距设置面板、音效/震动事件、触控长按挖掘进度动画、原生 ARM64 后端等，均未在本轮完成。

## 6. 复现与交付

- APK：`dist/mc-asm-android.apk`（SHA-256 `7e75b53222794511ba67bce3dd7913df72209d104aec2559bfc88bad8c26a59a`）
- 构建日志：`docs/slice65-apk.log`
- 验证日志：`docs/slice65-verify.log`、`docs/slice65-test.log`、`docs/slice65-build.log`、`docs/slice65-bench.log`、`docs/slice65-audit.log`
- 移动模式冒烟/协议测试：`tools/test_mobile_bridge.py`
- 手写内核改动：`src/boot.asm`、`src/game_main.asm`
- Android 源码：`platform/android/src/org/mcasm/launcher/{MainActivity,GameView,GameEngine}.java`
- 构建脚本：`tools/build_android.sh`
