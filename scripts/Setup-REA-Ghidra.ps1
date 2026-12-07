[CmdletBinding()]
param(
  [string]$GhidraInstallDir = $env:GHIDRA_INSTALL_DIR,
  [string]$JavaHome = $env:JAVA_HOME,
  [switch]$RunRealVerification
)
$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$reaDir = Join-Path $repoRoot 'upstream\rea'
$requiredNode = '22.23.4+, 24.22.1+, or 26.12.1+'
function Need($name, $hint) { Write-Host "MISSING: $name. $hint" -ForegroundColor Yellow }
$missing = $false
foreach ($tool in @('git','node','npm')) {
  if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) { Need $tool "Install it, then reopen PowerShell."; $missing = $true }
}
if ($missing) { Write-Host "REA currently requires Node.js $requiredNode. No tools were installed."; exit 2 }
if (-not $GhidraInstallDir) { Need 'GHIDRA_INSTALL_DIR' 'Set it to the extracted Ghidra 12.2+ directory.'; $missing = $true }
if (-not $JavaHome) { Need 'JAVA_HOME' 'Set it to a 64-bit full JDK 25+ directory (Ghidra 12.2 requirement).'; $missing = $true }
if ($GhidraInstallDir -and -not (Test-Path (Join-Path $GhidraInstallDir 'support\analyzeHeadless.bat'))) { Need 'Ghidra headless launcher' 'GHIDRA_INSTALL_DIR must point to the extracted Ghidra root.'; $missing = $true }
if ($JavaHome -and (-not (Test-Path (Join-Path $JavaHome 'bin\java.exe')) -or -not (Test-Path (Join-Path $JavaHome 'bin\javac.exe')))) { Need 'Full JDK' 'JAVA_HOME must contain bin\java.exe and bin\javac.exe.'; $missing = $true }
if ($missing) { Write-Host 'Prerequisites are missing or incomplete. Install the supported tools, set the paths, then rerun.'; exit 2 }
$env:GHIDRA_INSTALL_DIR = (Resolve-Path $GhidraInstallDir).Path
$env:JAVA_HOME = (Resolve-Path $JavaHome).Path
$env:Path = "$env:JAVA_HOME\bin;$env:Path"
if (-not (Test-Path (Join-Path $reaDir '.git'))) {
  Write-Host 'Cloning canonical REA source over HTTPS...'
  git clone https://github.com/morluto/rea.git $reaDir
  if ($LASTEXITCODE -ne 0) { throw 'Git clone failed. Check network access to GitHub.' }
  git -C $reaDir checkout 72322f9dfe14c7499c9eb255e3a1b3b860840677
  if ($LASTEXITCODE -ne 0) { throw 'Could not check out the audited REA commit.' }
}
Push-Location $reaDir
try {
  Write-Host 'Installing locked REA dependencies...'; npm ci; if ($LASTEXITCODE -ne 0) { throw 'npm ci failed.' }
  Write-Host 'Building REA...'; npm run build; if ($LASTEXITCODE -ne 0) { throw 'REA build failed.' }
  Write-Host 'Checking Ghidra/JDK and provider readiness...'; node scripts/rea.mjs doctor --provider ghidra --json; if ($LASTEXITCODE -ne 0) { throw 'REA doctor reported a failure.' }
  node scripts/rea.mjs providers --json; if ($LASTEXITCODE -ne 0) { throw 'REA provider inventory failed.' }
  Write-Host 'Checking Windows capability gates...'; npm run probe:windows-capabilities; if ($LASTEXITCODE -ne 0) { throw 'Windows capability probe failed.' }
  if ($RunRealVerification) {
    Write-Host 'Running real Windows Ghidra verification...'; npm run verify:ghidra:windows; if ($LASTEXITCODE -ne 0) { throw 'Real Ghidra verification failed.' }
  } else { Write-Host 'Prerequisite/probe stage complete. Add -RunRealVerification to run the real Ghidra fixture lane.' }
} finally { Pop-Location }
