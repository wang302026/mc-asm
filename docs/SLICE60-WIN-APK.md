# Slice 60 — Windows PE 与 Android APK 打包说明

日期：2027-01-01（Asia/Shanghai）

## 产物

| 文件 | 平台 | 说明 |
|---|---|---|
| `dist/mc-asm-win64.exe` | Windows x86-64 | PE32+ 控制台可执行文件；不依赖 libc/CRT/msvcrt；仅导入 `KERNEL32.dll` |
| `dist/mc-asm-android.apk` | Android（x86_64 直接执行；arm64 经随包 QEMU user-mode 翻译） | minSdk 21 / targetSdk 28；debug 签名；Activity 运行 `--play` 并显示真实 PPM 帧 |

## Windows `.exe` 实现

- 复用全部 380 个生产汇编模块（A 手写 339、B1 规则 27、B2 数据 15 中除 `boot.asm` 外全部），不引入 C/C++/Rust/libc。
- `tools/prepare_win_sources.py`：从 `build.sh` 解析生产模块清单，复制到 `build/win_src/` 并把裸 `syscall` 行改写为 `call win_syscall`（本次 77 处）。
- `platform/win/win_syscall.asm`：保持 Linux syscall 寄存器 ABI（`rax` 号，`rdi/rsi/rdx/r10/r8/r9` 参数，仅 `rax` 返回），把以下调用映射为 Win32：
  - `read(0)` / `write(1)` / `close(3)`：`GetStdHandle`、`ReadFile`、`WriteFile`、`CloseHandle`，fd 0/1/2 映射标准句柄，3..63 用静态 fd 表保存 `HANDLE`。
  - `openat(257)` / `mkdir(83)` / `lseek(8)`：`CreateFileA`（映射读/写、`O_CREAT`、`O_TRUNC`、`O_EXCL`、`O_DIRECTORY`）、`CreateDirectoryA`、`SetFilePointerEx`。
  - `clock_gettime(228)`：`QueryPerformanceCounter`/`QueryPerformanceFrequency` 换算 `timespec`。
  - `time(201)`：`GetSystemTimeAsFileTime` 减 1601→1970 偏移。
  - `exit(60)`：`ExitProcess`；`poll(7)`、`getdents64(217)` 为最小桩（`--play` 不依赖）；其余返回 `-ENOSYS`。
- `platform/win/win_entry.asm`：PE 入口 `_start`，调用 `rt_arena_init`，以固定参数 `--play play_out 9` 调用 `game_main`，再 `ExitProcess`。双击默认在 exe 所在工作目录生成 `play_out/frame0.ppm`..`frame8.ppm` 与 `play_out/world/*.mca`。
- 链接：`as --64` 生成 COFF/ELF64 对象后，用 GNU `ld -m i386pep --subsystem console --image-base 0x400000 -e _start` 直接链接为 PE32+；`--image-base 0x400000` 规避 `R_X86_64_32S` 重定位截断。
- 导入库由 `x86_64-w64-mingw32-dlltool` 按 `platform/win/kernel32.def` 生成。

### Windows 验证

- 构建：`bash tools/build_win.sh`。
- Wine 实跑：
  ```
  cd /tmp/wintest
  WINEDEBUG=-all WINEDLLOVERRIDES='mscoree,mshtml=' wine64 dist/mc-asm-win64.exe
  play: frames=9 ticks=9 chunks=49 trees=660 quads=98856 tris=197718 saved_regions=4
  ```
- 输出文件：`play_out/frame0.ppm`..`frame8.ppm`、`play_out/world/r.-1.-1.mca`、`r.-1.0.mca`、`r.0.-1.mca`、`r.0.0.mca`。
- 与 Linux 静态构建同样 `--play out 9` 逐字节对比：
  - `frame0.ppm` SHA-256 相同：`144867435c1b7c27fda52f2a75fb8717a2e46938cec82856547940281f3130d5`
  - `frame8.ppm` SHA-256 相同：`26a8ed15464781a0d4f8932570d712a567ac389617863586df412e346fed4f46`
  - 四个 `.mca` 文件大小相同，差异仅为 region 时间戳 4 字节字段（由 `time()` 当前时间造成）。
- 局限：当前是 headless 控制台程序，不含 Windows 窗口渲染层；输出帧/世界文件在 `play_out/`。

## Android `.apk` 实现

- 工具链：`javac`（JDK 17，`-source 8 -target 8`，`-bootclasspath android-23/android.jar`）、`dx`（build-tools 29.0.3）、`aapt`、`zipalign`、`apksigner`、`keytool`。
- 工程源码：`platform/android/AndroidManifest.xml`、`platform/android/src/org/mcasm/launcher/MainActivity.java`；构建脚本 `tools/build_android.sh`。
- APK 内容：
  - `classes.dex`（MainActivity）
  - `lib/x86_64/libmcasm_game.so`：`build/mc-asm-slice55` 静态 x86-64 Linux ELF
  - `lib/arm64-v8a/libmcasm_game.so`：同一 ELF 副本（QEMU 负载）
  - `lib/arm64-v8a/libqemu_x86_64.so`：Ubuntu 22.04 `qemu-user-static:arm64` 6.2 中的 `/usr/bin/qemu-x86_64-static`（aarch64 静态 ELF，3.8 MB）。来源：https://ports.ubuntu.com/ubuntu-ports/pool/universe/q/qemu/qemu-user-static_6.2%2Bdfsg-2ubuntu6.32_arm64.deb （GPLv2；源码见 Ubuntu ports 对应 qemu 源码包）。
- Activity 逻辑：读取 `Build.SUPPORTED_ABIS[0]`；x86_64 直接执行 `nativeLibraryDir/libmcasm_game.so --play <files>/play_out 9`；arm64 执行 `nativeLibraryDir/libqemu_x86_64.so <nativeLibraryDir/libmcasm_game.so> --play <files>/play_out 3`；读取 stdout，解析最后一个 `frameN.ppm`（P6），转 ARGB_8888 Bitmap 显示在 ImageView，并在下方滚动 TextView 显示运行输出。
- 目标 SDK 28、min SDK 21，`android:extractNativeLibs="true"`，native 库由系统解压到 `nativeLibraryDir`；debug keystore 位于 `platform/android/debug.keystore`（仅用于测试签名，口令公开为 `android`）。

### Android 验证

- `apksigner verify --verbose`：`Verifies`；v1/v2/v3 均 true；一个签名者。
- `aapt dump badging`：`package: name='org.mcasm.launcher' versionCode='1'`；`sdkVersion:'21'`；`targetSdkVersion:'28'`；`launchable-activity: name='org.mcasm.launcher.MainActivity'`。
- 二进制验证：`file libqemu_x86_64.so` 为 `ELF 64-bit LSB executable, ARM aarch64, statically linked`；`file libmcasm_game.so` 为 `ELF 64-bit LSB executable, x86-64, statically linked`。
- 交叉验证 ARM64 QEMU 路径：在宿主上用 `qemu-aarch64-static` 运行 ARM64 版 `qemu-x86_64-static`，再用它运行 Linux 版游戏 `--play /tmp/qtest/out 1`，实际退出码 0，输出：
  `play: frames=1 ticks=1 chunks=49 trees=660 quads=69074 tris=138164 saved_regions=4`，生成 `frame0.ppm` 与 `world/`。
- 局限：**未在真实 Android 手机或 Android 模拟器上安装运行验证**；ARM64 手机路径依赖 QEMU 翻译 x86-64 ELF，性能会低于原生，且 Android 10+ 的 SELinux/W^X 是否允许直接执行 `nativeLibraryDir` 中文件需真机确认；当前工程尚无原生 ARM64 汇编后端。x86_64 Android 设备/模拟器可直接执行原生 ELF（仍需确认执行权限）。

## 构建命令

```
cd mc-asm
bash build.sh                         # Linux 静态 ELF + 全量自测
bash tools/build_win.sh               # dist/mc-asm-win64.exe
# 下载 qemu arm64 deb 并解压到 /tmp/qemu-arm64（脚本默认路径，可用 QEMU_ARM64= 覆盖）
bash tools/build_android.sh           # dist/mc-asm-android.apk
```
