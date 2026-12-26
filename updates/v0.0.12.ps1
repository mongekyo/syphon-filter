param([Parameter(Mandatory=$true)][string]$Root)
$ErrorActionPreference = 'Stop'
$Root = (Resolve-Path -LiteralPath $Root).Path
if (!(Test-Path "$Root\default.project.json") -or !(Test-Path "$Root\src\shared\SceneData.lua")) { throw "Not an SF1 Rojo project: $Root" }

$main = "$Root\src\client\Main.client.lua"
$version = [IO.File]::ReadAllText($main)
$files = @{}
function Patch([string]$Path,[string]$Old,[string]$New) {
    $full = Join-Path $Root $Path
    if (!$files.ContainsKey($full)) { $files[$full] = [IO.File]::ReadAllText($full).Replace("`r`n","`n") }
    $Old=$Old.Replace("`r`n","`n");$New=$New.Replace("`r`n","`n")
    $s = $files[$full]
    if (!$s.Contains($Old) -or $s.IndexOf($Old) -ne $s.LastIndexOf($Old)) { throw "Unexpected source in $Path; nothing written." }
    $files[$full] = $s.Replace($Old,$New)
}
if ($version.Contains('SF1 v0.0.11 / STARTING')) {
    Patch 'src/shared/PropVisual.lua' 'local V={manifest=manifest}' @'
local extra=data:FindFirstChild("VehicleData")
if extra and data:FindFirstChild("P24") then
 local v=require(extra)
 for key,model in pairs(v.models) do manifest.models[key]=model end
 for key,record in pairs(v.records) do manifest.records[key]=record end
 manifest.pages=v.pages
end
local V={manifest=manifest,vehicles=extra~=nil and data:FindFirstChild("P24")~=nil}
'@
    Patch 'src/client/Props.client.lua' '  if loaded and dist<38 and (not d.proxy or proxy) then' @'
  local vehicle=d.vehicle and proxies[d.vehicle]
  local attachedOK=not d.vehicle or (vehicle and not vehicle:GetAttribute("SF1Opened"))
  local orphanLight=id>=136 and id<=139 and not V.vehicles
  if loaded and dist<38 and (not d.proxy or proxy) and attachedOK and not orphanLight then
'@
    Patch 'src/server/Georgia.lua' 'local solid={[67]=true,[68]=true,[238]=true,[239]=true}' 'local solid={[54]=true,[55]=true,[56]=true,[57]=true,[67]=true,[68]=true,[238]=true,[239]=true}'
    Patch 'src/server/Georgia.lua' ' local allBounds=table.clone(bounds)' @'
 local allBounds=table.clone(bounds)
 local data=game:GetService("ReplicatedStorage"):WaitForChild("SF1"):FindFirstChild("PropData")
 if data and data:FindFirstChild("VehicleData") and data:FindFirstChild("P24") then
  for id=54,57 do allBounds[id]={-113,-89,-315,113,89,315} end
 end
'@
    Patch 'src/server/Georgia.lua' ' if id==30 then self.progress.failed=true;self.progress.reason="Final subway bomb damaged";return end' @'
 if id>=54 and id<=57 then
  if part:GetAttribute("SF1Opened") then return end
  local hp=math.max(0,(part:GetAttribute("HP") or 150)-damage)
  part:SetAttribute("HP",hp)
  if hp==0 then part:SetAttribute("SF1Opened",true) end
  return
 end
 if id==30 then self.progress.failed=true;self.progress.reason="Final subway bomb damaged";return end
'@
    Patch 'src/client/Main.client.lua' 'SF1 v0.0.11 / STARTING' 'SF1 v0.0.12 / STARTING'
    Patch 'src/client/Main.client.lua' 'SF1 v0.0.11 / RENDERER ' 'SF1 v0.0.12 / RENDERER '
    Patch 'src/client/Main.client.lua' '(selected.PrimaryPart.Position-origin).Magnitude>w.range) then' '(selected.PrimaryPart.Position-origin).Magnitude>w.range or selected:GetAttribute("SF1Friendly") or not sight(ch,origin,selected.PrimaryPart)) then'
    Patch 'src/client/Main.client.lua' 'if manual or p:GetAttribute("MissionState")=="COMPLETE" then move=Vector3.zero end' 'if manual or p:GetAttribute("MissionState")=="COMPLETE" or p:GetAttribute("MissionState")=="FAILED" then move=Vector3.zero end'
    Patch 'src/server/Main.server.lua' 'if not s or not root or not hum or hum.Health<=0 or s.complete then return end' 'if not s or not root or not hum or hum.Health<=0 or s.complete or (mission and progress.failed) then return end'
    Patch 'src/client/PortDiagnostics.client.lua' 'SF1 PATCH 0.0.11 | RENDERER ' 'SF1 PATCH 0.0.12 | RENDERER '
    Patch 'src/client/PortDiagnostics.client.lua' '[SF1 0.0.11] props and weapons update running' '[SF1 0.0.12] vehicle and targeting update running'
} elseif (!$version.Contains('SF1 v0.0.12 / STARTING') -and !$version.Contains('SF1 v0.0.13 / STARTING') -and !$version.Contains('SF1 v0.0.14 / STARTING') -and !$version.Contains('SF1 v0.0.15 / STARTING') -and !$version.Contains('SF1 v0.0.16 / STARTING')) {
    throw 'This update requires the v0.0.11 baseline. Earlier patches must be installed first.'
}
# Optional local disc-derived assets are not distributed by this public repo.
$asset = Get-ChildItem "$env:USERPROFILE\Downloads" -Filter 'SF1_Vehicle_Assets_v0.0.12*.zip' -File -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1
$vehiclePath = "$Root\src\shared\PropData\VehicleData.lua"
$pagePath = "$Root\src\shared\PropData\P24.lua"
if ($asset -and (!(Test-Path $vehiclePath) -or !(Test-Path $pagePath))) {
    if ((Get-FileHash -LiteralPath $asset.FullName -Algorithm SHA256).Hash -ne 'C68316AE40CE7EC7ECCAF9F9BC7B2BCD830175E146896DEC7DB8DEAFD8166F34') { throw 'Vehicle data checksum mismatch; nothing written.' }
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $z=[IO.Compression.ZipFile]::OpenRead($asset.FullName)
    try {
        foreach ($relative in @('src/shared/PropData/VehicleData.lua','src/shared/PropData/P24.lua')) {
            $e=$z.GetEntry($relative)
            if (!$e) { throw "Missing $relative in asset archive" }
            $reader=[IO.StreamReader]::new($e.Open())
            try { $files[(Join-Path $Root $relative)]=$reader.ReadToEnd() } finally { $reader.Dispose() }
        }
    } finally { $z.Dispose() }
}
$backup=Join-Path $Root ('_sf1_backup\v012_'+(Get-Date -Format yyyyMMdd-HHmmss))
foreach ($file in $files.Keys) {
    if (Test-Path -LiteralPath $file) {
        $old=Join-Path $backup ($file.Substring($Root.Length+1))
        New-Item -ItemType Directory -Force -Path (Split-Path $old) | Out-Null
        Copy-Item -LiteralPath $file -Destination $old
    }
}
foreach ($file in $files.Keys) { [IO.File]::WriteAllText($file,$files[$file]) }
Write-Host "SF1 v0.0.12 compatibility/vehicle pass: $($files.Count) files." -ForegroundColor Green
if ((Test-Path $vehiclePath) -and (Test-Path $pagePath)) { Write-Host 'Original vehicle assets installed.' -ForegroundColor Green }
else { Write-Host 'Vehicle asset pack not found; orphan lightbars disabled. Re-run after installing the local pack.' -ForegroundColor Yellow }
Write-Host 'Renderer 0.0.8 preserved. Return to Studio and Play.'
