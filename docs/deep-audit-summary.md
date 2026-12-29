# Deep audit summary

Scope: every ELF `FUNC` symbol in `build/mc-asm-slice48`, CFG-sensitive control-flow / stack / ABI-reachability check, plus source-level unreachable-line scan and export-vs-selftest token coverage.

## Machine-code audit

- FUNC symbols analyzed: 17310
- reachable machine instructions: 1387154
- hard issues: 0
- warnings: 0
- source instructions after unconditional transfer (before next label): 0
- selftest mains defined/called: 133/132; missing: []
- selftest text unreferenced production globals: 413 (entry_point=1, orphan=210, same_file_only=120, cross_module=82); token-level only, CSV attached
- inline data slots (NOTYPE/OBJECT in `.text` between FUNC boundaries, excluded from code analysis): 1007 slots in 13 functions
- SysV 16-byte call-alignment deviation: 296551/397958 direct calls across 527 functions; intentional under project ABI (no aligned SSE, no external C linkage; see docs/ARCHITECTURE.md); treat as portability caveat, not a fault

## Checks

- per-FUNC CFG reachability and state merge conflicts
- push/pop and frame stack depth, ret/tail-jump balance
- callee-saved save/restore discipline (rbx, rbp, r12-r15) with stack-slot symbolic tracking
- direct call/jmp target resolution (FUNC entry, local helper, inline data)
- privileged/trap instruction scan
- source unreachable-line scan and selftest main inventory
- exported-global token coverage classification

## Selftest coverage note

`selftest.asm` calls every other `selftest*_main` (132/132); `selftest_main` is the top-level entry and is invoked by `_start`. The 413 unreferenced production globals above are token-level gaps, not proof of runtime failure; 210 are orphan exports, 120 are referenced only inside their own module, 82 are referenced by other production modules but not directly by selftests, and 1 is `_start`.

## Issues

- (none)

## Warnings

- (none)

## Unreachable source

- (none)
