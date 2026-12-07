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

## Install and run the Windows Ghidra workflow

The requirements manifest is [`requirements.windows.json`](requirements.windows.json). The installer downloads pinned Node.js and Ghidra archives and the current Eclipse Temurin JDK 25 archive into a local `.tools` directory, verifies SHA-256 checksums, extracts them, then restores the Windows native-control artifact only when the pinned published-package commit matches the REA checkout and npm registry integrity metadata verifies the archive, verifies that artifact, builds REA, and runs the Windows checks. Nothing is installed system-wide; Ghidra, Node, and the JDK remain under `.tools`. The archives are large (Ghidra is about 570 MB), so allow several GB of free disk space for downloads, extraction, and REA build artifacts.

Prerequisite: Git for Windows with SSH access to GitHub configured. Check with `ssh -T git@github.com`. Clone and run from PowerShell:

```powershell
git clone https://github.com/nharikrishnan1611/REinWindows.git
cd REinWindows
.\scripts\Install-Requirements.ps1
```

To also run REA's real Windows Ghidra fixture verification:

```powershell
.\scripts\Install-Requirements.ps1 -RunRealVerification
```

Expected output stages include downloading/verifying the official Node and Ghidra archives, resolving the current Temurin 25 archive and checksum from Adoptium, then printing the local Node/Java/Ghidra paths. The script next clones the pinned REA commit over SSH, runs `npm ci`, builds REA, and runs `doctor`, provider inventory, and Windows capability checks. With `-RunRealVerification`, it additionally runs `npm run verify:ghidra:windows`.

If a checksum fails, the bad archive is deleted and setup stops. If GitHub is unreachable, REA cannot be cloned. The first run needs internet access, current Windows `curl.exe`, and enough disk space. Interrupted downloads resume when you rerun the same command; complete archives are checksum-verified before extraction. Downloaded tools are local to this checkout and are ignored by Git. The script does not install Git or grant extra permissions. The source checkout omits its native Windows artifact; the bootstrap fetches the matching npm tarball only after exact gitHead comparison and runs the REA artifact verifier before using it. If versions do not match, setup stops rather than mixing artifacts. Review upstream licensing and tool requirements before use.
## Implementation plan

1. Pin an upstream REA commit and reproduce the documented Windows checks.
2. Record each capability as supported, experimental, unavailable, not installed, or not verified, with command output and environment details.
3. Run the real Windows Ghidra verification lane on a Windows host with the supported toolchain.
4. Fix reproducible upstream Windows defects through isolated provider changes and focused verification.
5. Expand target types and provider coverage in separate changes; preserve the boundary between Ghidra, .NET, Electron, and other analysis paths.
6. Report measured coverage from actual capability checks rather than a guessed percentage.

## Verification status`r`n`r`nVerified on the Windows laptop on 2026-12-07 with Node 24.22.1, Temurin JDK 25.0.5.1, Ghidra 12.2, and the matching REA 7.0.0 native artifact. `rea doctor --provider ghidra --json` reported the Ghidra, Java, Windows native authority, and headless checks healthy. The Windows capability probe reported Job Object ownership, protected DACL, and reparse-safe path admission available. The real `npm run verify:ghidra:windows` fixture completed successfully against a native x64 PE; 27 read-only operations were exercised and cleanup completed.`r`n`r`nThe pinned upstream fixture helper had two invalid `detail` fields for `procedure_references`; the bootstrap now applies a guarded local compatibility edit to that verifier only. No Ghidra provider implementation was changed. The broader doctor summary still marks the environment unhealthy because agent client registrations/skills are not configured; that is separate from Ghidra readiness.`r`n
