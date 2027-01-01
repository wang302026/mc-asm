#!/usr/bin/env bash
# Build Windows x86-64 PE executable (console) from the pure-asm mc-asm sources.
# Uses GNU as (ELF64 objects) + GNU ld -m i386pep + a Win32 syscall shim
# (platform/win/win_syscall.asm) + Win32 PE entry (platform/win/win_entry.asm).
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build/obj_win dist
python3 tools/prepare_win_sources.py

DLLTOOL=${DLLTOOL:-x86_64-w64-mingw32-dlltool}
LIBK32=/tmp/libkernel32.a
$DLLTOOL -d platform/win/kernel32.def -l "$LIBK32" -k

OBJS=()
while IFS= read -r src; do
  [ -z "$src" ] && continue
  base=$(basename "$src" .asm)
  obj="build/obj_win/${base}.o"
  as --64 -o "$obj" "$src"
  OBJS+=("$obj")
done < build/win_src_manifest.txt

as --64 -o build/obj_win/win_entry.o platform/win/win_entry.asm
as --64 -o build/obj_win/win_syscall.o platform/win/win_syscall.asm
OBJS+=(build/obj_win/win_entry.o build/obj_win/win_syscall.o)

ld -m i386pep --subsystem console --image-base 0x400000 -e _start \
   -o dist/mc-asm-win64.exe "${OBJS[@]}" "$LIBK32"

ls -l dist/mc-asm-win64.exe
file dist/mc-asm-win64.exe || true
