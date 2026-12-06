# REinWindows

A local Windows workbench for auditing and running REA workflows. The dashboard presents repository retrieval, environment checks, analysis, and evidence paths as separate stages. It does not claim to reconstruct an application's complete original source code.

## Current REA Windows support

Audited against canonical upstream [`morluto/rea`](https://github.com/morluto/rea), package version 7.0.0, source commit `72322f9dfe14c7499c9eb255e3a1b3b860840677` (checked 2026-12-06). REA is MIT licensed and uses TypeScript, Node.js, and MCP.

Windows Ghidra support is experimental and bounded; it is not wholly unavailable. Current documented scope:

- Windows 10+ x64, fixed local NTFS/ReFS target and temporary volumes.
- Supported Node.js 22.23.4+, 24.22.1+, or 26.12.1+.
- Operator-installed compatible Ghidra and 64-bit full JDK.
- Selected native PE formats, DOS MZ, and raw NMOS 6502 inputs.
- 27 read-only Ghidra inventory, memory, and function-analysis operations.
- Native process, filesystem, and DACL controls are required by the Windows package.

### Windows gaps / boundaries

- Experimental status means the bounded path needs verification on the user's own Windows/Ghidra/JDK installation.
- Ghidra GUI state is outside the Windows provider boundary.
- Database mutations, including annotations and address naming, are unavailable on Windows P0.
- Broader file formats and architectures are not admitted by that Windows Ghidra boundary.
- Hopper-only operations are unavailable through Windows Ghidra.
- General Windows feature parity is not established; each provider/capability must be inventoried separately.
- .NET is handled by a distinct execution-free provider, not by routing it through native Ghidra.
- REA inspects supported evidence. It cannot promise complete original source recovery, especially for native compiled apps or server-side code.

Use current upstream docs as the authority because support can change: [Windows Ghidra P0](https://github.com/morluto/rea/blob/main/docs/providers/windows-ghidra-p0.md), [supported targets](https://github.com/morluto/rea/blob/main/docs/reference/supported-targets.md).

## Workflow and architecture

1. **Retrieve:** clone the canonical REA repository over SSH into `upstream/rea`.
2. **Prepare:** check Node/npm, install dependencies, build the checkout, and run `rea doctor` / provider inventory.
3. **Verify:** run the Windows capability probe and, when Ghidra/JDK and the fixture prerequisites exist, the real Ghidra verification lane.
4. **Analyze:** select a local target and run an appropriate REA provider without launching the target by default.
5. **Publish evidence:** save structured reports and command logs under `results/<run-id>`; the dashboard shows the exact path.

The UI, coordinator, upstream REA checkout, and provider results remain separate modules. The coordinator reports each step and its evidence rather than merging everything into an opaque report.

## Implementation plan

- [x] Create dashboard and local workflow coordinator prototype.
- [x] Record the verified Windows support boundary and gaps.
- [ ] Make source retrieval/build/doctor/provider checks robust and resumable.
- [ ] Add actual capability-probe and Ghidra-verification buttons with prerequisite status.
- [ ] Support target-type selection and route to the matching REA provider (JavaScript/Electron, .NET, Ghidra native, etc.).
- [ ] Normalize command output into per-capability evidence records and persist run history.
- [ ] Verify on a real Windows host with operator-installed Ghidra/JDK; only then claim those paths work.

## Run

Requires Node.js and Git. From PowerShell:

```powershell
npm start
```

Open <http://127.0.0.1:5173>. The SSH retrieval action requires GitHub SSH access to `git@github.com:morluto/rea.git`.

## Important limitation

This is a local dashboard/coordinator, not a replacement decompiler and not a universal app decoder. Analysis coverage depends on the input and provider. Results are findings/evidence, not a promise of recovered full source.
