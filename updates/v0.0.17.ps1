param([Parameter(Mandatory=$true)][string]$Root)
$ErrorActionPreference='Stop'
$Root=(Resolve-Path -LiteralPath $Root).Path
$main=Join-Path $Root 'src/client/Main.client.lua'
$version=[IO.File]::ReadAllText($main)
$files=@{}
function Patch([string]$Path,[string]$Old,[string]$New) {
 $full=Join-Path $Root $Path
 if (!$files.ContainsKey($full)) { $files[$full]=[IO.File]::ReadAllText($full).Replace("`r`n","`n") }
 $Old=$Old.Replace("`r`n","`n");$New=$New.Replace("`r`n","`n")
 $s=$files[$full]
 if (!$s.Contains($Old) -or $s.IndexOf($Old) -ne $s.LastIndexOf($Old)) { throw "Source mismatch: $Path. No v0.0.17 files written." }
 $files[$full]=$s.Replace($Old,$New)
}
if ($version.Contains('SF1 v0.0.16 / STARTING')) {
$old=@'
function C.rollDuration(crouched,id) return crouched and ((id==1 or id==14) and 1 or 1.1) or 1 end
'@
$new=@'
-- combat.cpp weaponStance; HMD roll lengths: 20/25 standing, 22/20/23 kneeling.
local sidearm={[1]=true,[2]=true,[4]=true,[5]=true,[14]=true,[18]=true,[19]=true,[20]=true,[21]=true}
local longgun={[6]=true,[7]=true,[8]=true,[9]=true,[10]=true,[11]=true,[12]=true,[13]=true,[15]=true,[16]=true,[17]=true,[22]=true}
function C.stance(id) return longgun[id] and 2 or sidearm[id] and 1 or 0 end
function C.rollDuration(crouched,id)
 local stance=C.stance(id)
 return (crouched and (stance==2 and 23 or stance==1 and 20 or 22) or (stance==2 and 25 or 20))/20
end
C.MotionSpeed.turn_left=0;C.MotionSpeed.turn_right=0
'@
Patch 'src/shared/Config.lua' $old $new
$old=@'
function C.rollSpeed(crouched,id) return crouched and ((id==1 or id==14) and 3.2 or 2.954545) or 3.67 end
'@
$new=@'
-- Mean forward PCHAN displacement at 20 Hz; collision is still native Roblox.
function C.rollSpeed(crouched,id)
 local stance=C.stance(id)
 return crouched and (stance==2 and 3.5304347826 or stance==1 and 3.2 or 2.9545454545) or (stance==2 and 2.816 or 3.67)
end
'@
Patch 'src/shared/Config.lua' $old $new
$old=@'
local Pose=require(shared.ActorPose);local Codec=require(shared.SceneCodec);local data=shared.ActorData
'@
$new=@'
local Pose=require(shared.ActorPose);local Codec=require(shared.SceneCodec);local data=shared.ActorData
local Config=require(shared.Config)
'@
Patch 'src/client/Actors.client.lua' $old $new
$old=@'
strafe_left="STEPL0.LWR",strafe_right="STEPR0.LWR"}
'@
$new=@'
strafe_left="STEPL0.LWR",strafe_right="STEPR0.LWR",turn_left="TURNL0.LWR",turn_right="TURNR0.LWR"}
'@
Patch 'src/client/Actors.client.lua' $old $new
$old=@'
        if motion=="roll" then lower=clip("STROL0.HAN")
        elseif motion=="kneel_roll" then local id=player:GetAttribute("Weapon");lower=clip((id==1 or id==14) and "KNROL1.HAN" or "KNROL0.HAN")
'@
$new=@'
        local weapon=mine and player:GetAttribute("Weapon") or proxy:GetAttribute("SF1Weapon")
        local stance=Config.stance(weapon)
        if motion=="roll" then lower=clip(stance==2 and "STROL2.HAN" or "STROL0.HAN")
        elseif motion=="kneel_roll" then lower=clip(stance==2 and "KNROL2.HAN" or stance==1 and "KNROL1.HAN" or "KNROL0.HAN")
'@
Patch 'src/client/Actors.client.lua' $old $new
$old=@'
            local weapon=mine and player:GetAttribute("Weapon") or proxy:GetAttribute("SF1Weapon")
            local rifle=weapon and ((weapon>=6 and weapon<=13) or weapon==16 or weapon==17)
'@
$new=@'
            local rifle=stance==2
'@
Patch 'src/client/Actors.client.lua' $old $new
$old=@'
            if action=="fire" and rifle and u=="idle" then requested="ST2FIRE.UPR" end
            upper=clip(requested) or clip(upperNames[u] or "ST02.UPR")
'@
$new=@'
            if stance==0 then requested=nil end
            if action=="fire" and rifle and u=="idle" then requested="ST2FIRE.UPR" end
            if action=="fire" and rifle and u=="kneel" then requested="KN2FIRE.UPR" end
            local neutral=upperNames[u] or "ST02.UPR"
            if rifle then
             neutral=({walk="WK2.UPR",run="RN2.UPR",crouch_walk="CW2.UPR",kneel="STKN2.HAN"})[u] or neutral
            end
            upper=clip(requested) or clip(neutral)
'@
Patch 'src/client/Actors.client.lua' $old $new
$old=@'
    if motion~=lastMotion then lastMotion=motion;remote:FireServer("motion",motion) end
'@
$new=@'
    if motion=="idle" and not manual then
        if keys[Enum.KeyCode.A] and not keys[Enum.KeyCode.D] then motion="turn_left"
        elseif keys[Enum.KeyCode.D] and not keys[Enum.KeyCode.A] then motion="turn_right" end
    end
    if motion~=lastMotion then lastMotion=motion;remote:FireServer("motion",motion) end
'@
Patch 'src/client/Main.client.lua' $old $new
$old=@'
SF1 v0.0.16 / STARTING
'@
$new=@'
SF1 v0.0.17 / STARTING
'@
Patch 'src/client/Main.client.lua' $old $new
$old=@'
SF1 v0.0.16 / RENDERER 
'@
$new=@'
SF1 v0.0.17 / RENDERER 
'@
Patch 'src/client/Main.client.lua' $old $new
$old=@'
SF1 PATCH 0.0.16 | RENDERER 
'@
$new=@'
SF1 PATCH 0.0.17 | RENDERER 
'@
Patch 'src/client/PortDiagnostics.client.lua' $old $new

 $moduleDir=Join-Path (Split-Path $PSScriptRoot -Parent) 'modules/v017'
 foreach ($pair in @(
  @{File='Media.lua';Target='src/shared/Media.lua'},
  @{File='Campaign.lua';Target='src/shared/Campaign.lua'},
  @{File='PauseMenu.client.lua';Target='src/client/PauseMenu.client.lua'}
 )) {
  $target=Join-Path $Root $pair.Target
  if ($pair.File -ne 'PauseMenu.client.lua' -and (Test-Path -LiteralPath $target)) { throw "Unexpected module: $target" }
  $files[$target]=[IO.File]::ReadAllText((Join-Path $moduleDir $pair.File))
 }
} elseif (!$version.Contains('SF1 v0.0.17 / STARTING') -and !$version.Contains('SF1 v0.0.18 / STARTING')) { throw 'v0.0.17 requires v0.0.16' }
$asset=Get-ChildItem "$env:USERPROFILE\Downloads" -Filter 'SF1_Presentation_Media_v0.0.17*.zip' -File -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1
$brief=Join-Path $Root 'src/shared/BriefingData.lua'
if ($asset -and !(Test-Path -LiteralPath $brief)) {
 if ((Get-FileHash -LiteralPath $asset.FullName -Algorithm SHA256).Hash -ne '2521DD5315FD728A3D571864FE879005E2C88623859A320A9B08CAA15EF748E9') { throw 'Presentation media checksum mismatch.' }
 Add-Type -AssemblyName System.IO.Compression.FileSystem
 $z=[IO.Compression.ZipFile]::OpenRead($asset.FullName)
 try {
  $e=$z.GetEntry('src/shared/BriefingData.lua')
  if (!$e) { throw 'Missing briefing module.' }
  $r=[IO.StreamReader]::new($e.Open())
  try { $files[$brief]=$r.ReadToEnd() } finally { $r.Dispose() }
 } finally { $z.Dispose() }
}
$backup=Join-Path $Root ('_sf1_backup\v017_'+(Get-Date -Format yyyyMMdd-HHmmss))
foreach ($file in $files.Keys) {
 if (Test-Path -LiteralPath $file) {
  $old=Join-Path $backup ($file.Substring($Root.Length+1))
  New-Item -ItemType Directory -Force -Path (Split-Path $old) | Out-Null
  Copy-Item -LiteralPath $file -Destination $old
 }
}
foreach ($file in @($files.Keys | Where-Object { $_ -ne $main })) {
 New-Item -ItemType Directory -Force -Path (Split-Path $file) | Out-Null
 [IO.File]::WriteAllText($file,$files[$file])
}
if ($files.ContainsKey($main)) { [IO.File]::WriteAllText($main,$files[$main]) }
Write-Host "SF1 v0.0.17 installed: $($files.Count) files." -ForegroundColor Green
if (Test-Path -LiteralPath $brief) { Write-Host 'Original briefings installed.' }
Write-Host 'Original menu sound playback requires authorized MediaIds.lua asset mappings.'
