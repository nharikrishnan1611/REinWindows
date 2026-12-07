[CmdletBinding()]
param([switch]$RunRealVerification)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$manifest = Get-Content (Join-Path $root 'requirements.windows.json') -Raw | ConvertFrom-Json
$tools = Join-Path $root '.tools'
$cache = Join-Path $tools 'downloads'
$nodeDir = Join-Path $tools "node-$($manifest.node.version)-win-x64"
$ghidraDir = Join-Path $tools "ghidra-$($manifest.ghidra.version)"
$jdkDir = Join-Path $tools 'temurin-jdk-25'
New-Item -ItemType Directory -Force -Path $cache,$tools | Out-Null
function Remove-InstallerTemp([string]$Path) {
  $full = [System.IO.Path]::GetFullPath($Path)
  $base = [System.IO.Path]::GetFullPath($tools) + [System.IO.Path]::DirectorySeparatorChar
  if (-not $full.StartsWith($base,[System.StringComparison]::OrdinalIgnoreCase)) { throw "Refusing to remove a path outside .tools: $full" }
  if (Test-Path -LiteralPath $full) { Remove-Item -LiteralPath $full -Recurse -Force }
}
function Get-VerifiedZip([string]$Url,[string]$Name,[string]$ExpectedHash) {
  $file = Join-Path $cache $Name
  if (-not (Test-Path $file)) { New-Item -ItemType File -Path $file | Out-Null }
  $actual = (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLowerInvariant()
  if ($actual -ne $ExpectedHash.ToLowerInvariant()) {
    Write-Host "Downloading or resuming $Name (existing partial file is kept)."
    $curl = Get-Command curl.exe -ErrorAction SilentlyContinue
    if (-not $curl) { throw 'curl.exe is required for retryable/resumable downloads. Use current Windows 10/11 or install curl.' }
    & $curl.Source --location --fail --retry 10 --retry-delay 3 --retry-all-errors --connect-timeout 30 --continue-at '-' --output $file $Url
    if ($LASTEXITCODE -ne 0) { throw "Download failed for $Name (curl exit $LASTEXITCODE). Run this script again to resume." }
  }
  $actual = (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLowerInvariant()
  if ($actual -ne $ExpectedHash.ToLowerInvariant()) { Remove-Item -LiteralPath $file -Force; throw "SHA-256 mismatch for $Name; deleted the invalid archive. Rerun the script to download it again." }
  return $file
}
if (-not (Test-Path (Join-Path $nodeDir 'node.exe'))) {
  $checks = (Invoke-WebRequest -Uri $manifest.node.checksumsUrl).Content
  $line = ($checks -split "`n" | Where-Object { $_ -match "\s$([regex]::Escape($manifest.node.archive))\s*$" } | Select-Object -First 1)
  if (-not $line) { throw 'Official Node checksum was not found.' }
  $hash = ($line -split '\s+')[0]
  $zip = Get-VerifiedZip $manifest.node.url $manifest.node.archive $hash
  Expand-Archive -LiteralPath $zip -DestinationPath $tools -Force
}
if (-not (Test-Path (Join-Path $jdkDir 'bin\javac.exe'))) {
  $release = (Invoke-RestMethod -Uri $manifest.temurin.metadataUrl | Select-Object -First 1)
  $binary = $release.binary.package
  if (-not $binary.link -or -not $binary.checksum) { throw 'Adoptium API did not return a JDK archive and checksum.' }
  $zip = Get-VerifiedZip $binary.link $binary.name $binary.checksum
  $temp = Join-Path $tools 'jdk-extract'
  Remove-InstallerTemp $temp
  Expand-Archive -LiteralPath $zip -DestinationPath $temp -Force
  $jdkRoot = Get-ChildItem -LiteralPath $temp -Directory | Select-Object -First 1
  if (-not $jdkRoot) { throw 'Could not locate extracted Temurin JDK.' }
  Move-Item -LiteralPath $jdkRoot.FullName -Destination $jdkDir
  Remove-InstallerTemp $temp
}
if (-not (Test-Path (Join-Path $ghidraDir 'support\analyzeHeadless.bat'))) {
  $zip = Get-VerifiedZip $manifest.ghidra.url $manifest.ghidra.archive $manifest.ghidra.sha256
  $temp = Join-Path $tools 'ghidra-extract'
  Remove-InstallerTemp $temp
  Expand-Archive -LiteralPath $zip -DestinationPath $temp -Force
  $ghidraRoot = Get-ChildItem -LiteralPath $temp -Directory | Select-Object -First 1
  if (-not $ghidraRoot) { throw 'Could not locate extracted Ghidra.' }
  Move-Item -LiteralPath $ghidraRoot.FullName -Destination $ghidraDir
  Remove-InstallerTemp $temp
}
$nodeBin = Join-Path $nodeDir 'node.exe'
$npmCmd = Join-Path $nodeDir 'npm.cmd'
$env:PATH = "$nodeDir;$jdkDir\bin;$env:PATH"
$env:JAVA_HOME = $jdkDir
$env:GHIDRA_INSTALL_DIR = $ghidraDir
$nodeVersion = & $nodeBin --version
$javaExe = Join-Path $jdkDir 'bin\java.exe'
$javaVersion = & $javaExe -version 2>&1 | Select-Object -First 1
Write-Host "Node: $nodeVersion"
Write-Host "Java: $javaVersion"
Write-Host "Ghidra: $ghidraDir"
$setupArgs = @('-NoProfile','-ExecutionPolicy','Bypass','-File',(Join-Path $PSScriptRoot 'Setup-REA-Ghidra.ps1'),'-GhidraInstallDir',$ghidraDir,'-JavaHome',$jdkDir)
if ($RunRealVerification) { $setupArgs += '-RunRealVerification' }
& powershell.exe @setupArgs
if ($LASTEXITCODE -ne 0) { throw "REA setup failed with exit code $LASTEXITCODE" }
