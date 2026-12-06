# Windows capability inventory

Run from the REA checkout after its documented install/build steps. Capture outputs with the pinned commit and environment metadata.

| Area | Current status | Verification source |
|---|---|---|
| Environment prerequisites | Reported by doctor | `rea doctor --json` |
| Provider availability | Reported by provider inventory | `rea providers --json` |
| Windows native capability gates | Probe script | `npm run probe:windows-capabilities` |
| Real Windows Ghidra workflow | Requires local supported Ghidra/JDK and fixtures | `npm run verify:ghidra:windows` |
| Packaged Windows artifact | Separate package verification | `npm run verify:ghidra:windows:package` |
| JavaScript/Electron | Static analysis provider | `rea analyze-javascript-application PATH --json` |
| .NET | Separate managed-code provider | Use the current upstream CLI/provider guide |

The dashboard must distinguish `supported`, `experimental`, `unavailable`, `not installed`, and `not verified`. A missing local Ghidra install is an environment prerequisite gap; it does not mean REA lacks the Windows provider. A passing static probe is not equivalent to a successful real-engine Ghidra run.
