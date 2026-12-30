# Deep audit summary

Scope: every ELF `FUNC` symbol in `build/mc-asm-slice52`, CFG-sensitive control-flow / stack / ABI-reachability check, plus source-level unreachable-line scan and export-vs-selftest token coverage.

## Machine-code audit

- FUNC symbols analyzed: 17505
- reachable machine instructions: 1399162
- hard issues: 0
- warnings: 0
- source instructions after unconditional transfer (before next label): 0
- selftest mains defined/called: 137/137; missing: []
- selftest text unreferenced production globals: 487 (entry_point=1, orphan=223, same_file_only=148, cross_module=115); token-level only, CSV attached
- inline data slots (NOTYPE/OBJECT in `.text` between FUNC boundaries, excluded from code analysis): 1012 slots in 14 functions
- SysV 16-byte call-alignment deviation: 296610/399360 direct calls across 541 functions; intentional under project ABI (no aligned SSE, no external C linkage; see docs/ARCHITECTURE.md); treat as portability caveat, not a fault

## Checks

- per-FUNC CFG reachability and state merge conflicts
- push/pop and frame stack depth, ret/tail-jump balance
- callee-saved save/restore discipline (rbx, rbp, r12-r15) with stack-slot symbolic tracking
- direct call/jmp target resolution (FUNC entry, local helper, inline data)
- privileged/trap instruction scan
- source unreachable-line scan and selftest main inventory
- exported-global token coverage classification

## Selftest coverage note

`selftest.asm` calls every other `selftest*_main` (136/136); `selftest_main` is the top-level entry and is invoked by `_start`. The 487 unreferenced production globals above are token-level gaps, not proof of runtime failure; 223 are orphan exports, 148 are referenced only inside their own module, 115 are referenced by other production modules but not directly by selftests, and 1 is `_start`.
