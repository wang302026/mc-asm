#!/usr/bin/env bash
# Build experimental Android APK (minSdk 21, targetSdk 28):
#   lib/x86_64/libmcasm_game.so    <- Linux x86_64 static ELF build (direct on x86_64)
#   lib/arm64-v8a/libqemu_x86_64.so <- static qemu-x86_64 for arm64 (from Ubuntu qemu-user-static:arm64)
#   lib/arm64-v8a/libmcasm_game.so  <- same x86_64 game ELF payload for qemu
# Slice 65: full-screen touch client (joystick, look drag, buttons, hotbar,
# menu/command overlays) over a persistent `--mobile` 320x180 REPL process.
# Every displayed frame is decoded from the real P6 PPM written by the game.
set -euo pipefail
cd "$(dirname "$0")/.."
BT=${BT:-/home/user/android-sdk/build-tools/35.0.0}
PLATFORM=${PLATFORM:-/home/user/android-sdk/platforms/android-36/android.jar}
QEMU_ARM64=${QEMU_ARM64:-/tmp/qemu-arm64/usr/bin/qemu-x86_64-static}
GAME=${GAME:-build/mc-asm-slice55}
[ -f "$QEMU_ARM64" ] || { echo "missing $QEMU_ARM64"; exit 1; }
[ -f "$GAME" ] || { echo "missing $GAME"; exit 1; }
rm -rf build/apk && mkdir -p build/apk/classes build/apk/dex build/apk/stage/lib/x86_64 build/apk/stage/lib/arm64-v8a

javac -encoding UTF-8 -source 8 -target 8 -Xlint:-options -bootclasspath "$PLATFORM" \
    -d build/apk/classes \
    platform/android/src/org/mcasm/launcher/*.java
"$BT/d8" --min-api 21 --lib "$PLATFORM" --output build/apk/dex build/apk/classes/org/mcasm/launcher/*.class

cp "$GAME" build/apk/stage/lib/x86_64/libmcasm_game.so
cp "$GAME" build/apk/stage/lib/arm64-v8a/libmcasm_game.so
cp "$QEMU_ARM64" build/apk/stage/lib/arm64-v8a/libqemu_x86_64.so
cp -r build/apk/dex/classes.dex build/apk/stage/classes.dex

"$BT/aapt" package -f -M platform/android/AndroidManifest.xml \
    -I "$PLATFORM" -F build/apk/unsigned.apk
(cd build/apk/stage && zip -q -r ../unsigned.apk classes.dex lib)

if [ ! -f platform/android/debug.keystore ]; then
  keytool -genkeypair -keystore platform/android/debug.keystore -storepass android \
    -alias androiddebugkey -keypass android -keyalg RSA -keysize 2048 -validity 10000 \
    -dname "CN=mc-asm Debug,O=mc-asm,C=CN" >/dev/null 2>&1
fi
"$BT/zipalign" -f 4 build/apk/unsigned.apk build/apk/aligned.apk
"$BT/apksigner" sign --ks platform/android/debug.keystore --ks-pass pass:android \
    --key-pass pass:android --ks-key-alias androiddebugkey \
    --out dist/mc-asm-android.apk build/apk/aligned.apk
"$BT/apksigner" verify --verbose dist/mc-asm-android.apk
ls -lh dist/mc-asm-android.apk
"$BT/aapt" dump badging dist/mc-asm-android.apk | head -12
