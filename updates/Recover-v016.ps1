param([Parameter(Mandatory=$true)][string]$Root)
$ErrorActionPreference='Stop'
$Root=(Resolve-Path -LiteralPath $Root).Path
$main=Join-Path $Root 'src/client/Main.client.lua'
$source=[IO.File]::ReadAllText($main)
if ($source -notmatch 'SF1 v0\.0\.(16|17|18) / STARTING') { throw 'Recovery requires v0.0.16, v0.0.17 or v0.0.18.' }
$build=[int]$Matches[1]
$backupRoot=Join-Path $Root '_sf1_backup'
$stages=@()
if ($build -ge 18) {
 $stages+=@{Version=18;Paths=@(
 'src/client/Main.client.lua','src/client/Renderer.client.lua','src/client/Actors.client.lua','src/client/Props.client.lua','src/client/PortDiagnostics.client.lua',
 'src/shared/Config.lua','src/shared/Rules.lua','src/shared/SceneCodec.lua','src/shared/SceneSource.lua','src/shared/RetailHud.lua','src/shared/PropVisual.lua')}
}
if ($build -ge 17) {
 $stages+=@{Version=17;Paths=@('src/client/Main.client.lua','src/client/Actors.client.lua','src/client/PortDiagnostics.client.lua','src/client/PauseMenu.client.lua','src/shared/Config.lua')}
}
$restore=@{}
# Preflight every backup before writing. Later iterations restore the older baseline.
foreach ($stage in $stages) {
 $v=$stage.Version
 $dir=Get-ChildItem -LiteralPath $backupRoot -Directory -Filter ('v0'+$v+'_*') -ErrorAction SilentlyContinue |
  Sort-Object Name -Descending | Where-Object {
   $d=$_.FullName
   $m=Join-Path $d 'src/client/Main.client.lua'
   (Test-Path -LiteralPath $m) -and [IO.File]::ReadAllText($m).Contains(('SF1 v0.0.'+($v-1)+' / STARTING'))
  } | Select-Object -First 1
 if (!$dir) { throw "Missing complete pre-v0.0.$v backup. No recovery changes made." }
 foreach ($path in $stage.Paths) {
  $old=Join-Path $dir.FullName $path
  if (!(Test-Path -LiteralPath $old -PathType Leaf)) { throw "Missing backup file: $old. No recovery changes made." }
  $restore[(Join-Path $Root $path)]=[IO.File]::ReadAllText($old)
 }
}
if ($build -gt 16 -and (!$restore.ContainsKey($main) -or !$restore[$main].Contains('SF1 v0.0.16 / STARTING'))) { throw 'Recovery did not resolve to v0.0.16.' }
# Only quarantine files introduced by the withdrawn updates. Do not touch the Campaign directory, BriefingData, MenuArt, or any asset bank.
$remove=@()
foreach ($path in @('src/client/StartupHealth.client.lua','src/shared/Campaign.lua','src/shared/Media.lua')) {
 $target=Join-Path $Root $path
 if (Test-Path -LiteralPath $target -PathType Leaf) { $remove+=$target }
}
$monitor=Join-Path $Root 'src/client/RecoveryHealth.client.lua'
$restore[$monitor]=[IO.File]::ReadAllText((Join-Path (Split-Path $PSScriptRoot -Parent) 'modules/recovery/RecoveryHealth.client.lua'))
$quarantine=Join-Path $backupRoot ('recovery_'+(Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
foreach ($file in @($restore.Keys)+$remove) {
 if (Test-Path -LiteralPath $file -PathType Leaf) {
  $old=Join-Path $quarantine ($file.Substring($Root.Length+1))
  New-Item -ItemType Directory -Force -Path (Split-Path $old) | Out-Null
  Copy-Item -LiteralPath $file -Destination $old
 }
}
foreach ($file in $remove) { Remove-Item -LiteralPath $file }
foreach ($file in @($restore.Keys | Where-Object { $_ -ne $main })) { [IO.File]::WriteAllText($file,$restore[$file]) }
if ($restore.ContainsKey($main)) { [IO.File]::WriteAllText($main,$restore[$main]) }
Write-Host 'SF1 RECOVERY COMPLETE: v0.0.16 baseline.' -ForegroundColor Green
Write-Host "Newer source preserved in $quarantine"
Write-Host 'Original asset banks and campaign maps untouched. Restart Studio Play.'
