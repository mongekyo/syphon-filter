param([ValidateRange(0,20)][int]$Mission=0)
$ErrorActionPreference='Stop'
$base=Join-Path ([Environment]::GetFolderPath('Desktop')) 'syphon filter'
$root=Join-Path $base 'SF1_Rojo'
if (!(Test-Path "$root\src\shared\SceneData.lua")) { $root=$base }
if (!(Test-Path "$root\default.project.json") -or !(Test-Path "$root\src\shared\SceneData.lua")) { throw "Existing SF1 Rojo project not found: $root" }
$installed=[IO.File]::ReadAllText((Join-Path $root 'src/client/Main.client.lua'))
if ($installed -notmatch 'SF1 v0\.0\.(\d+) / STARTING') { throw 'Unrecognized SF1 baseline.' }
$build=[int]$Matches[1]
if ($build -lt 11 -or $build -gt 18) { throw "Unsupported baseline: $build" }
# v0.0.17 and v0.0.18 are withdrawn following a client initialization regression.
# Preserve them in local backups and keep the verified v0.0.16 baseline.
if ($build -le 16) {
 & (Join-Path $PSScriptRoot 'updates\v0.0.12.ps1') -Root $root
 & (Join-Path $PSScriptRoot 'updates\v0.0.13.ps1') -Root $root
 & (Join-Path $PSScriptRoot 'updates\v0.0.14.ps1') -Root $root
 & (Join-Path $PSScriptRoot 'updates\v0.0.15.ps1') -Root $root
 & (Join-Path $PSScriptRoot 'updates\v0.0.16.ps1') -Root $root
}
& (Join-Path $PSScriptRoot 'updates\Recover-v016.ps1') -Root $root
if ($Mission -gt 0) {
 if ($Mission -gt 1) {
  $map=Join-Path $root ('src\shared\Campaign\M{0:D2}\Scene.lua' -f $Mission)
  if (!(Test-Path $map)) {
   $zip=Get-ChildItem "$env:USERPROFILE\Downloads" -Filter 'SF1_Campaign_Maps_v0.0.5*.zip' -File -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1
   if (!$zip) { throw 'Campaign maps are not installed. Place the previously provided campaign map ZIP in Downloads, or use -Mission 1.' }
   if ((Get-FileHash -LiteralPath $zip.FullName -Algorithm SHA256).Hash -ne 'B14BE6ECED844BFFEA73489D5BAFD05843822B9F8FC6E7FBD96F1E75FCEF06A8') { throw 'Campaign archive checksum mismatch.' }
   Add-Type -AssemblyName System.IO.Compression.FileSystem
   $z=[IO.Compression.ZipFile]::OpenRead($zip.FullName)
   try {
    foreach ($e in $z.Entries) {
     if ($e.FullName -notmatch '^src/shared/Campaign/M(0[2-9]|1[0-9]|20)/(Scene\.lua|Rooms/R[0-9]+\.lua|Pages/P[0-9]+\.lua)$') { continue }
     $target=Join-Path $root $e.FullName
     if (Test-Path -LiteralPath $target) { continue }
     New-Item -ItemType Directory -Force -Path (Split-Path $target) | Out-Null
     [IO.Compression.ZipFileExtensions]::ExtractToFile($e,$target,$false)
    }
   } finally { $z.Dispose() }
  }
  if (!(Test-Path $map)) { throw "Selected mission data not found: $Mission" }
 }
 $selection=Join-Path $root 'src\shared\MissionSelection.lua'
 $selectionBackup=Join-Path $root ('_sf1_backup\mission_'+(Get-Date -Format yyyyMMdd-HHmmss))
 New-Item -ItemType Directory -Force -Path $selectionBackup | Out-Null
 Copy-Item -LiteralPath $selection -Destination (Join-Path $selectionBackup 'MissionSelection.lua') -Force
 [IO.File]::WriteAllText($selection,("return "+$Mission))
 Write-Host "Selected mission $Mission for the next playtest." -ForegroundColor Cyan
}
Set-Location -LiteralPath $root
Write-Host 'Stop and restart Studio Play to load updated modules.' -ForegroundColor Cyan
if (!(Get-Process rojo -ErrorAction SilentlyContinue)) { rojo serve }
