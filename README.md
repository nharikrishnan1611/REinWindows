# REinWindows

A Windows-focused engineering effort to audit and close reverse-engineering capability gaps in [REA](https://github.com/morluto/rea). This repository tracks the verified Windows support boundary, reproduction steps, and implementation work. It does not include a web dashboard.

## Upstream baseline

Audited against canonical upstream [`morluto/rea`](https://github.com/morluto/rea), package version 7.0.0, source commit `72322f9dfe14c7499c9eb255e3a1b3b860840677` (checked 2026-12-06). REA is MIT licensed and uses TypeScript, Node.js, and MCP.

REA analyzes supported targets and returns evidence. It cannot promise to recover an application's complete original source code, especially for compiled native software or server-side services.

## Verified Windows support

Windows Ghidra support is **experimental and bounded**, not wholly unavailable. The current upstream boundary documents:

- Windows 10+ x64, fixed local NTFS/ReFS target and temporary volumes.
- Node.js 22.23.4+, 24.22.1+, or 26.12.1+.
- Operator-installed Ghidra 12.2+ and 64-bit full JDK 25+ (per the audited upstream installation guide).
- Selected native PE targets, DOS MZ, and raw NMOS 6502 inputs.
- 27 read-only Ghidra inventory, memory, and function-analysis operations.
- Native process, filesystem, and DACL controls supplied by the Windows package.

## Windows gaps and boundaries

- The Windows Ghidra route is experimental and must be verified with the actual local Windows, Ghidra, and JDK setup.
- Ghidra GUI state is outside the Windows provider boundary.
- Database mutations such as annotations and address naming are unavailable in Windows P0.
- Broader formats and architectures are outside that Ghidra boundary.
- Hopper-only operations are not available through Windows Ghidra.
- General Windows feature parity is not established; audit each provider and capability separately.
- .NET analysis is provided separately and should not be routed through native Ghidra.

Check current upstream docs because capabilities can change: [Windows Ghidra P0](https://github.com/morluto/rea/blob/main/docs/providers/windows-ghidra-p0.md), [supported targets](https://github.com/morluto/rea/blob/main/docs/reference/supported-targets.md).

## Verification commands

The repository now includes a PowerShell bootstrap that checks prerequisites, clones the audited canonical REA commit over SSH, builds it, and runs doctor/provider/capability checks:

```powershell
rea doctor --json
rea providers --json
npm run probe:windows-capabilities
npm run verify:ghidra:windows
npm run verify:ghidra:windows:package
```

The script does not download or install Node, Ghidra, or Java. It stops with setup guidance when prerequisites are missing. Add `-RunRealVerification` to run the actual Windows Ghidra fixture lane after the readiness checks. A passing capability probe alone is not proof that a real Ghidra analysis succeeds.

## Implementation plan

1. Pin an upstream REA commit and reproduce the documented Windows checks.
2. Record each capability as supported, experimental, unavailable, not installed, or not verified, with command output and environment details.
3. Run the real Windows Ghidra verification lane on a Windows host with the supported toolchain.
4. Fix reproducible upstream Windows defects through isolated provider changes and focused verification.
5. Expand target types and provider coverage in separate changes; preserve the boundary between Ghidra, .NET, Electron, and other analysis paths.
6. Report measured coverage from actual capability checks rather than a guessed percentage.

## Status

The repository now contains a Ghidra-aware Windows bootstrap and the audit plan. This machine does not currently have Node.js, Java, or Ghidra on PATH / in the standard install directories, so I could not run or claim a successful real Ghidra analysis here. The script requires operator-installed tools. No upstream Windows capability fix is claimed as complete until verified against the real workflow.

