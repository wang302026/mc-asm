# Deep audit summary

Scope: every ELF `FUNC` symbol in `build/mc-asm-slice54`, CFG-sensitive control-flow / stack / ABI-reachability check, plus source-level unreachable-line scan and export-vs-selftest token coverage.

## Machine-code audit

- FUNC symbols analyzed: 17589
- reachable machine instructions: 1405178
- hard issues: 0
- warnings: 0
- source instructions after unconditional transfer (before next label): 0
- selftest mains defined/called: 140/139; missing: []
- selftest text unreferenced production globals: 495 (entry_point=1, orphan=224, same_file_only=146, cross_module=124); token-level only, CSV attached
- inline data slots (NOTYPE/OBJECT in `.text` between FUNC boundaries, excluded from code analysis): 1012 slots in 14 functions
- SysV 16-byte call-alignment deviation: 296643/400425 direct calls across 544 functions; intentional under project ABI (no aligned SSE, no external C linkage; see docs/ARCHITECTURE.md); treat as portability caveat, not a fault

## Checks

- per-FUNC CFG reachability and state merge conflicts
- push/pop and frame stack depth, ret/tail-jump balance
- callee-saved save/restore discipline (rbx, rbp, r12-r15) with stack-slot symbolic tracking
- direct call/jmp target resolution (FUNC entry, local helper, inline data)
- privileged/trap instruction scan
- source unreachable-line scan and selftest main inventory
- exported-global token coverage classification

## Selftest coverage note

`selftest.asm` calls every other `selftest*_main` (139/139); `selftest_main` is the top-level entry and is invoked by `_start`. The 495 unreferenced production globals above are token-level gaps, not proof of runtime failure; 224 are orphan exports, 146 are referenced only inside their own module, 124 are referenced by other production modules but not directly by selftests, and 1 is `_start`.

## Issues

- (none)

## Warnings

- (none)

## Unreachable source

- (none)
