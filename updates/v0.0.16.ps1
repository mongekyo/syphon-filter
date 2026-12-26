param([Parameter(Mandatory=$true)][string]$Root)
$ErrorActionPreference='Stop'
$Root=(Resolve-Path -LiteralPath $Root).Path
$main=Join-Path $Root 'src/client/Main.client.lua'
$version=[IO.File]::ReadAllText($main)
$files=@{}
if ($version.Contains('SF1 v0.0.15 / STARTING')) {
 $replacements=@{
 'src/client/Main.client.lua'=@('SF1 v0.0.15','SF1 v0.0.16')
 'src/client/PortDiagnostics.client.lua'=@('SF1 PATCH 0.0.15','SF1 PATCH 0.0.16')
 }
 foreach ($relative in $replacements.Keys) {
  $target=Join-Path $Root $relative
  $old=$replacements[$relative][0];$new=$replacements[$relative][1]
  $source=[IO.File]::ReadAllText($target)
  if (!$source.Contains($old)) { throw "Version marker mismatch: $relative" }
  $files[$target]=$source.Replace($old,$new).Replace('[SF1 0.0.15] mission pause and restart running','[SF1 0.0.16] retail ACD running')
 }
 $moduleDir=Join-Path (Split-Path $PSScriptRoot -Parent) 'modules/v016'
 foreach ($pair in @(
  @{File='Acd.lua';Target='src/shared/Acd.lua'},
  @{File='PauseArt.lua';Target='src/shared/PauseArt.lua'},
  @{File='PauseMenu.client.lua';Target='src/client/PauseMenu.client.lua'}
 )) {
  $target=Join-Path $Root $pair.Target
  if ($pair.File -ne 'PauseMenu.client.lua' -and (Test-Path -LiteralPath $target)) { throw "Unexpected existing module: $target" }
  if ($pair.File -eq 'PauseMenu.client.lua' -and !(Test-Path -LiteralPath $target)) { throw 'Missing v0.0.15 pause menu' }
  $files[$target]=[IO.File]::ReadAllText((Join-Path $moduleDir $pair.File))
 }
} elseif (!$version.Contains('SF1 v0.0.16 / STARTING')) {
 throw 'v0.0.16 requires v0.0.15'
}
$asset=Get-ChildItem "$env:USERPROFILE\Downloads" -Filter 'SF1_Menu_Artwork_v0.0.16*.zip' -File -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1
$artIndex=Join-Path $Root 'src/shared/MenuArt/Index.lua'
if ($asset -and !(Test-Path -LiteralPath $artIndex)) {
 if ((Get-FileHash -LiteralPath $asset.FullName -Algorithm SHA256).Hash -ne 'AE6D8153151DAB14BE7DC322787C9CC4A2DA8A9CCCDDF27741AEB29B618819CE') { throw 'Menu artwork checksum mismatch.' }
 Add-Type -AssemblyName System.IO.Compression.FileSystem
 $z=[IO.Compression.ZipFile]::OpenRead($asset.FullName)
 try {
  $entries=@($z.Entries | Where-Object { $_.FullName -match '^src/shared/MenuArt/(Index|A[0-9a-f]{20})\.lua$' })
  if ($entries.Count -ne 155 -or !$z.GetEntry('src/shared/MenuArt/Index.lua')) { throw 'Invalid artwork archive.' }
  foreach ($e in $entries) {
   $r=[IO.StreamReader]::new($e.Open())
   try { $files[(Join-Path $Root $e.FullName)]=$r.ReadToEnd() } finally { $r.Dispose() }
  }
 } finally { $z.Dispose() }
}
$backup=Join-Path $Root ('_sf1_backup\v016_'+(Get-Date -Format yyyyMMdd-HHmmss))
foreach ($file in $files.Keys) {
 if (Test-Path -LiteralPath $file) {
  $old=Join-Path $backup ($file.Substring($Root.Length+1))
  New-Item -ItemType Directory -Force -Path (Split-Path $old) | Out-Null
  Copy-Item -LiteralPath $file -Destination $old
 }
}
# Write new dependency modules before client entrypoint; update the version marker last.
foreach ($file in @($files.Keys | Where-Object { $_ -ne $main -and $_ -notlike '*PauseMenu.client.lua' })) {
 New-Item -ItemType Directory -Force -Path (Split-Path $file) | Out-Null
 [IO.File]::WriteAllText($file,$files[$file])
}
foreach ($relative in @('src/client/PauseMenu.client.lua','src/client/Main.client.lua')) {
 $file=Join-Path $Root $relative
 if ($files.ContainsKey($file)) { [IO.File]::WriteAllText($file,$files[$file]) }
}
Write-Host "SF1 v0.0.16 installed: $($files.Count) files." -ForegroundColor Green
if (Test-Path -LiteralPath $artIndex) { Write-Host 'Original menu artwork available.' -ForegroundColor Green }
else { Write-Host 'Menu uses the local bitmap font and room-map fallback; artwork ZIP is optional.' }
