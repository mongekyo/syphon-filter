$ErrorActionPreference='Stop'
$base=Join-Path ([Environment]::GetFolderPath('Desktop')) 'syphon filter'
$root=Join-Path $base 'SF1_Rojo'
if (!(Test-Path "$root\src\shared\SceneData.lua")) { $root=$base }
if (!(Test-Path "$root\default.project.json")) { throw "Existing SF1 Rojo project not found: $root" }
& (Join-Path $PSScriptRoot 'updates\v0.0.12.ps1') -Root $root
Set-Location -LiteralPath $root
if (!(Get-Process rojo -ErrorAction SilentlyContinue)) { rojo serve }
