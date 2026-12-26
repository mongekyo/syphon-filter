param([Parameter(Mandatory=$true)][string]$Root)
$ErrorActionPreference='Stop'
$Root=(Resolve-Path -LiteralPath $Root).Path
$main=Join-Path $Root 'src/client/Main.client.lua'
$version=[IO.File]::ReadAllText($main)
if ($version.Contains('SF1 v0.0.18 / STARTING')) { Write-Host 'v0.0.18 already installed';return }
if (!$version.Contains('SF1 v0.0.17 / STARTING')) { throw 'v0.0.18 requires v0.0.17' }
$files=@{}
function Patch([string]$Path,[string]$Old,[string]$New) {
 $full=Join-Path $Root $Path
 if (!$files.ContainsKey($full)) { $files[$full]=[IO.File]::ReadAllText($full).Replace("`r`n","`n") }
 $Old=$Old.Replace("`r`n","`n");$New=$New.Replace("`r`n","`n")
 $s=$files[$full]
 if (!$s.Contains($Old) -or $s.IndexOf($Old) -ne $s.LastIndexOf($Old)) { throw "Source mismatch: $Path. No v0.0.18 files written." }
 $files[$full]=$s.Replace($Old,$New)
}
$old=@'
local p=Players.LocalPlayer; local shared=RS:WaitForChild("SF1"); local C=require(shared.Config); local Rules=require(shared.Rules)
'@
$new=@'
local p=Players.LocalPlayer; local shared=RS:WaitForChild("SF1"); local C=require(shared:WaitForChild("Config")); local Rules=require(shared:WaitForChild("Rules"))
'@
Patch 'src/client/Main.client.lua' $old $new
$old=@'
local Source=require(shared.SceneSource)
'@
$new=@'
local Source=require(shared:WaitForChild("SceneSource"))
'@
Patch 'src/client/Main.client.lua' $old $new
$old=@'
local retail=workspace:FindFirstChild("SF1GeorgiaPreview")~=nil;local scale=retail and .55 or 1
'@
$new=@'
local startupMap=assert(workspace:WaitForChild("SF1_TestMap",60),"SF1 server did not create the map");local retail=startupMap:GetAttribute("RetailPreview")==true;local scale=retail and .55 or 1
'@
Patch 'src/client/Main.client.lua' $old $new
$old=@'
require(shared.RetailHud).new(gui)
'@
$new=@'
require(shared:WaitForChild("RetailHud")).new(gui)
'@
Patch 'src/client/Main.client.lua' $old $new
$old=@'
require(shared.RetailCamera)
'@
$new=@'
require(shared:WaitForChild("RetailCamera"))
'@
Patch 'src/client/Main.client.lua' $old $new
$old=@'
buildLabel.Text="SF1 v0.0.17 / RENDERER "
'@
$new=@'
if not p:GetAttribute("SF1ClientReady") then p:SetAttribute("SF1ClientReady",true) end
    buildLabel.Text="SF1 v0.0.18 / RENDERER "
'@
Patch 'src/client/Main.client.lua' $old $new
$old=@'
SF1 v0.0.17 / STARTING
'@
$new=@'
SF1 v0.0.18 / STARTING
'@
Patch 'src/client/Main.client.lua' $old $new
$old=@'
local Shared=RS:WaitForChild("SF1");local Source=require(Shared.SceneSource);local Scene=Source.data;local Codec=require(Shared.SceneCodec)
if not workspace:FindFirstChild("SF1GeorgiaPreview") then return end
local player=game:GetService("Players").LocalPlayer
local map=workspace:WaitForChild("SF1_TestMap");local rooms=map:WaitForChild("Rooms")
'@
$new=@'
local Shared=RS:WaitForChild("SF1");local Source=require(Shared:WaitForChild("SceneSource"));local Scene=Source.data;local Codec=require(Shared:WaitForChild("SceneCodec"))
local player=game:GetService("Players").LocalPlayer
local map=assert(workspace:WaitForChild("SF1_TestMap",60),"SF1 renderer: map unavailable")
if not map:GetAttribute("RetailPreview") then return end
local rooms=map:WaitForChild("Rooms")
'@
Patch 'src/client/Renderer.client.lua' $old $new
$old=@'
local player=Players.LocalPlayer;local shared=RS:WaitForChild("SF1");local source=require(shared.SceneSource)
if not workspace:FindFirstChild("SF1GeorgiaPreview") then return end
local Pose=require(shared.ActorPose);local Codec=require(shared.SceneCodec);local data=shared.ActorData
local Config=require(shared.Config)
local map=workspace:WaitForChild("SF1_TestMap");local enemies=map:WaitForChild("SF1_Enemies")
'@
$new=@'
local player=Players.LocalPlayer;local shared=RS:WaitForChild("SF1");local source=require(shared:WaitForChild("SceneSource"))
local map=assert(workspace:WaitForChild("SF1_TestMap",60),"SF1 actors: map unavailable")
if not map:GetAttribute("RetailPreview") then return end
local Pose=require(shared:WaitForChild("ActorPose"));local Codec=require(shared:WaitForChild("SceneCodec"));local data=shared:WaitForChild("ActorData")
local Config=require(shared:WaitForChild("Config"))
local enemies=map:WaitForChild("SF1_Enemies")
'@
Patch 'src/client/Actors.client.lua' $old $new
$old=@'
local Prop=require(shared.PropVisual)
'@
$new=@'
local Prop=require(shared:WaitForChild("PropVisual"))
'@
Patch 'src/client/Actors.client.lua' $old $new
$old=@'
local player=Players.LocalPlayer;local shared=RS:WaitForChild("SF1");local source=require(shared.SceneSource)
if source.index~=1 or not workspace:FindFirstChild("SF1GeorgiaPreview") then return end
local V=require(shared.PropVisual);local Codec=require(shared.SceneCodec)
local map=workspace:WaitForChild("SF1_TestMap");local rooms=map:WaitForChild("Rooms")
'@
$new=@'
local player=Players.LocalPlayer;local shared=RS:WaitForChild("SF1");local source=require(shared:WaitForChild("SceneSource"))
local map=assert(workspace:WaitForChild("SF1_TestMap",60),"SF1 props: map unavailable")
if source.index~=1 or not map:GetAttribute("RetailPreview") then return end
local V=require(shared:WaitForChild("PropVisual"));local Codec=require(shared:WaitForChild("SceneCodec"))
local rooms=map:WaitForChild("Rooms")
'@
Patch 'src/client/Props.client.lua' $old $new
$old=@'
require(script.Parent.Retail)
'@
$new=@'
require(script.Parent:WaitForChild("Retail"))
'@
Patch 'src/shared/Config.lua' $old $new
$old=@'
require(script.Parent.Retail)
'@
$new=@'
require(script.Parent:WaitForChild("Retail"))
'@
Patch 'src/shared/Rules.lua' $old $new
$old=@'
require(script.Parent.SceneSource)
'@
$new=@'
require(script.Parent:WaitForChild("SceneSource"))
'@
Patch 'src/shared/SceneCodec.lua' $old $new
$old=@'
local Catalog=require(Shared.CampaignManifest)
local index=require(Shared.MissionSelection)
'@
$new=@'
local Catalog=require(Shared:WaitForChild("CampaignManifest"))
local index=require(Shared:WaitForChild("MissionSelection"))
'@
Patch 'src/shared/SceneSource.lua' $old $new
$old=@'
local scene=require(index==1 and Shared.SceneData or container.Scene)
'@
$new=@'
local scene=require(index==1 and Shared:WaitForChild("SceneData") or container:WaitForChild("Scene"))
'@
Patch 'src/shared/SceneSource.lua' $old $new
$old=@'
rooms=container.Rooms,pages=container.Pages
'@
$new=@'
rooms=container:WaitForChild("Rooms"),pages=container:WaitForChild("Pages")
'@
Patch 'src/shared/SceneSource.lua' $old $new
$old=@'
require(script.Parent.HudPixels)
'@
$new=@'
require(script.Parent:WaitForChild("HudPixels"))
'@
Patch 'src/shared/RetailHud.lua' $old $new
$old=@'
local Codec=require(script.Parent.SceneCodec)
local Static=require(script.Parent.StaticContent)
local data=script.Parent.PropData
local manifest=require(data.Manifest)
'@
$new=@'
local Codec=require(script.Parent:WaitForChild("SceneCodec"))
local Static=require(script.Parent:WaitForChild("StaticContent"))
local data=script.Parent:WaitForChild("PropData")
local manifest=require(data:WaitForChild("Manifest"))
'@
Patch 'src/shared/PropVisual.lua' $old $new
$old=@'
SF1 PATCH 0.0.17
'@
$new=@'
SF1 PATCH 0.0.18
'@
Patch 'src/client/PortDiagnostics.client.lua' $old $new
$target=Join-Path $Root 'src/client/StartupHealth.client.lua'
if (Test-Path -LiteralPath $target) { throw 'StartupHealth already exists.' }
$files[$target]=[IO.File]::ReadAllText((Join-Path (Split-Path $PSScriptRoot -Parent) 'modules/v018/StartupHealth.client.lua'))
$backup=Join-Path $Root ('_sf1_backup\v018_'+(Get-Date -Format yyyyMMdd-HHmmss))
foreach ($file in $files.Keys) {
 if (Test-Path -LiteralPath $file) {
  $old=Join-Path $backup ($file.Substring($Root.Length+1))
  New-Item -ItemType Directory -Force -Path (Split-Path $old) | Out-Null
  Copy-Item -LiteralPath $file -Destination $old
 }
}
foreach ($file in @($files.Keys | Where-Object { $_ -ne $main })) { [IO.File]::WriteAllText($file,$files[$file]) }
[IO.File]::WriteAllText($main,$files[$main])
Write-Host 'SF1 v0.0.18 startup recovery installed. Stop and restart Play.' -ForegroundColor Green
