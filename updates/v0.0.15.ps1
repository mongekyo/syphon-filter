param([Parameter(Mandatory=$true)][string]$Root)
$ErrorActionPreference='Stop'
$Root=(Resolve-Path -LiteralPath $Root).Path
$version=[IO.File]::ReadAllText("$Root\src\client\Main.client.lua")
if ($version.Contains('SF1 v0.0.15 / STARTING') -or $version.Contains('SF1 v0.0.16 / STARTING')) { Write-Host 'v0.0.15 already installed';return }
if (!$version.Contains('SF1 v0.0.14 / STARTING')) { throw 'v0.0.15 requires v0.0.14' }
$files=@{}
function Patch([string]$Path,[string]$Old,[string]$New) {
 $full=Join-Path $Root $Path
 if (!$files.ContainsKey($full)) { $files[$full]=[IO.File]::ReadAllText($full).Replace("`r`n","`n") }
 $Old=$Old.Replace("`r`n","`n");$New=$New.Replace("`r`n","`n")
 $s=$files[$full]
 if (!$s.Contains($Old) -or $s.IndexOf($Old) -ne $s.LastIndexOf($Old)) { throw "Source mismatch: $Path. No v0.0.15 files written." }
 $files[$full]=$s.Replace($Old,$New)
}
$old=@'
local Drops=require(script.Parent.Drops)
'@
$new=@'
local Drops=require(script.Parent.Drops)
local Clock=require(script.Parent.MissionClock)
'@
Patch 'src/server/Main.server.lua' $old $new
$old=@'
local function attrs(p,s)
'@
$new=@'
local pauseOwner,pauseRoot,pauseWasAnchored
local function resumePause()
 if pauseRoot and pauseRoot.Parent then pauseRoot.Anchored=pauseWasAnchored end
 if pauseOwner and pauseOwner.Parent then pauseOwner:SetAttribute("SF1Paused",false) end
 pauseOwner,pauseRoot,pauseWasAnchored=nil,nil,nil
 Clock.setPaused(false)
end
local function attrs(p,s)
'@
Patch 'src/server/Main.server.lua' $old $new
$old=@'
    p:SetAttribute("Weapon",s.weapon); p:SetAttribute("Ammo",w.clip); p:SetAttribute("Reserve",w.reserve)
'@
$new=@'
    p:SetAttribute("Weapon",s.weapon); p:SetAttribute("Ammo",w.clip); p:SetAttribute("Reserve",w.reserve)
    local list={}
    for id=1,25 do
        local a=s.weapons[id];local def=C.Weapons[id]
        if a and def then list[#list+1]=(id==s.weapon and "> " or "  ")..def.name..(def.showsAmmo and "   "..Rules.ammoText(def,a.clip,a.reserve) or "") end
    end
    local inventoryText=table.concat(list,"\n")
    if p:GetAttribute("SF1InventoryText")~=inventoryText then p:SetAttribute("SF1InventoryText",inventoryText) end
'@
Patch 'src/server/Main.server.lua' $old $new
$old=@'
    local s={weapon=C.WeaponOrder[1],weapons=Rules.startInventory()
'@
$new=@'
    p:SetAttribute("SF1Paused",false)
    p:SetAttribute("SF1Checkpoint",restore and checkpointKey or 0)
    local s={weapon=C.WeaponOrder[1],weapons=Rules.startInventory()
'@
Patch 'src/server/Main.server.lua' $old $new
$old=@'
    if not s or not root or not hum or hum.Health<=0 or s.complete or (mission and progress.failed) then return end
'@
$new=@'
    if action=="pause" then
        if arg==false and pauseOwner==p then resumePause()
        elseif arg==true and retail and #Players:GetPlayers()==1 and not resetPending and not Clock.paused() and s and root and hum and hum.Health>0 and not s.complete and not (mission and progress.failed) and Clock.now()>=s.rollUntil then
            pauseOwner,pauseRoot,pauseWasAnchored=p,root,root.Anchored
            root.AssemblyLinearVelocity=Vector3.zero;root.Anchored=true
            Clock.setPaused(true);p:SetAttribute("SF1Paused",true)
        end
        return
    elseif action=="menuRestart" then
        if pauseOwner==p and s and hum and hum.Health>0 and type(arg)=="boolean" then
            if arg and (not checkpoint or checkpoint.owner~=p.UserId) then return end
            if not arg then checkpoint=nil;checkpointKey=0;p:SetAttribute("SF1Checkpoint",0) end
            resumePause();hum.Health=0
        end
        return
    end
    if Clock.paused() or not s or not root or not hum or hum.Health<=0 or s.complete or (mission and progress.failed) then return end
'@
Patch 'src/server/Main.server.lua' $old $new
$old=@'
local function joined(p) newState(p) end
'@
$new=@'
local function joined(p) if Clock.paused() then resumePause() end;newState(p) end
'@
Patch 'src/server/Main.server.lua' $old $new
$old=@'
Players.PlayerRemoving:Connect(function(p) states[p]=nil;
'@
$new=@'
Players.PlayerRemoving:Connect(function(p) if pauseOwner==p then resumePause() end;states[p]=nil;
'@
Patch 'src/server/Main.server.lua' $old $new
$old=@'
Run.Heartbeat:Connect(function(dt)
    accumulator=
'@
$new=@'
Run.Heartbeat:Connect(function(dt)
    if Clock.paused() then
        if not pauseOwner or not pauseRoot or not pauseRoot.Parent or #Players:GetPlayers()~=1 then resumePause() end
        return
    end
    accumulator=
'@
Patch 'src/server/Main.server.lua' $old $new
$old=@'
    keys[code]=down
'@
$new=@'
    if p:GetAttribute("SF1Paused") then return Enum.ContextActionResult.Sink end
    keys[code]=down
'@
Patch 'src/client/Main.client.lua' $old $new
$old=@'
    if processed then return end
'@
$new=@'
    if processed or p:GetAttribute("SF1Paused") then return end
'@
Patch 'src/client/Main.client.lua' $old $new
$old=@'
    if manual and i.UserInputType==Enum.UserInputType.MouseMovement then
'@
$new=@'
    if not p:GetAttribute("SF1Paused") and manual and i.UserInputType==Enum.UserInputType.MouseMovement then
'@
Patch 'src/client/Main.client.lua' $old $new
$old=@'
    local camera=workspace.CurrentCamera; camera.CameraType=
'@
$new=@'
    if p:GetAttribute("SF1Paused") then
        keys={};fire=false;lock=false;selected=nil
        manual=false;bodyYaw=nil;lastMotion=nil;pitch=0
        UIS.MouseBehavior=Enum.MouseBehavior.Default
        hum:Move(Vector3.zero,false)
        return
    end
    local camera=workspace.CurrentCamera; camera.CameraType=
'@
Patch 'src/client/Main.client.lua' $old $new
$old=@'
    acc=math.min(acc+dt,.1);local animate=acc>=.05;
'@
$new=@'
    if player:GetAttribute("SF1Paused") then return end
    acc=math.min(acc+dt,.1);local animate=acc>=.05;
'@
Patch 'src/client/Actors.client.lua' $old $new
$old=@'
local G={};G.__index=G
'@
$new=@'
local Clock=require(script.Parent.MissionClock)
local G={};G.__index=G
'@
Patch 'src/server/Georgia.lua' $old $new
$old=@'
local S={}; S.__index=S
'@
$new=@'
local Clock=require(script.Parent.MissionClock)
local S={}; S.__index=S
'@
Patch 'src/server/Subway2.lua' $old $new
$old=@'
SF1 v0.0.14 / STARTING
'@
$new=@'
SF1 v0.0.15 / STARTING
'@
Patch 'src/client/Main.client.lua' $old $new
$old=@'
SF1 v0.0.14 / RENDERER 
'@
$new=@'
SF1 v0.0.15 / RENDERER 
'@
Patch 'src/client/Main.client.lua' $old $new
$old=@'
SF1 PATCH 0.0.14 | RENDERER 
'@
$new=@'
SF1 PATCH 0.0.15 | RENDERER 
'@
Patch 'src/client/PortDiagnostics.client.lua' $old $new
$old=@'
[SF1 0.0.14] inventory and dropped pickups running
'@
$new=@'
[SF1 0.0.15] mission pause and restart running
'@
Patch 'src/client/PortDiagnostics.client.lua' $old $new
foreach ($relative in @('src/server/Main.server.lua','src/server/Georgia.lua','src/server/Subway2.lua')) {
 $full=Join-Path $Root $relative
 if (!$files.ContainsKey($full) -or !$files[$full].Contains('os.clock()')) { throw "Missing simulation clock references: $relative" }
 $files[$full]=$files[$full].Replace('os.clock()','Clock.now()')
}
$target=Join-Path $Root 'src/server/MissionClock.lua'
if (Test-Path -LiteralPath $target) { throw 'New module already exists: src/server/MissionClock.lua' }
$files[$target]=@'
-- Single-player mission time; excludes intervals spent in the pause menu.
-- Roblox adapter for the original paused simulation, not wall clock time.
local C={}
local stoppedAt=nil
local elapsedPause=0
function C.now()
 return (stoppedAt or os.clock())-elapsedPause
end
function C.paused() return stoppedAt~=nil end
function C.setPaused(on)
 if on and not stoppedAt then stoppedAt=os.clock()
 elseif not on and stoppedAt then elapsedPause=elapsedPause+os.clock()-stoppedAt;stoppedAt=nil end
end
return C
'@
$target=Join-Path $Root 'src/client/PauseMenu.client.lua'
if (Test-Path -LiteralPath $target) { throw 'New module already exists: src/client/PauseMenu.client.lua' }
$files[$target]=@'
-- MENU.OVL root order from pause_menu.cpp (MIT).
-- Native UI; original textured pause map and briefing assets not yet imported.
local RS=game:GetService("ReplicatedStorage")
local Players=game:GetService("Players")
local CAS=game:GetService("ContextActionService")
local p=Players.LocalPlayer
local shared=RS:WaitForChild("SF1")
local remote=shared:WaitForChild("Action")
local source=require(shared.SceneSource)
local gui=Instance.new("ScreenGui");gui.Name="SF1Pause";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=true;gui.DisplayOrder=900;gui.Enabled=false;gui.Parent=p:WaitForChild("PlayerGui")
local bg=Instance.new("Frame");bg.Size=UDim2.fromScale(1,1);bg.BackgroundColor3=Color3.fromRGB(7,10,22);bg.BackgroundTransparency=.08;bg.BorderSizePixel=0;bg.Parent=gui
local function text(parent,x,y,w,h,value,size)
 local t=Instance.new("TextLabel");t.Position=UDim2.fromScale(x,y);t.Size=UDim2.fromScale(w,h);t.BackgroundTransparency=1;t.Font=Enum.Font.Code;t.TextColor3=Color3.fromRGB(174,183,235);t.TextSize=size;t.Text=value;t.TextWrapped=true;t.TextXAlignment=Enum.TextXAlignment.Left;t.TextYAlignment=Enum.TextYAlignment.Top;t.Parent=parent;return t
end
text(bg,.055,.055,.90,.08,"SYPHON FILTER  /  "..string.upper(source.title),28)
text(bg,.055,.91,.90,.07,"P  RESUME     UP/DOWN  SELECT     ENTER  CONFIRM     BACKSPACE  BACK",16)
local nav=Instance.new("Frame");nav.BackgroundTransparency=1;nav.Position=UDim2.fromScale(.055,.18);nav.Size=UDim2.fromScale(.29,.68);nav.Parent=bg
local detail=Instance.new("Frame");detail.BackgroundColor3=Color3.fromRGB(16,21,40);detail.BorderSizePixel=1;detail.BorderColor3=Color3.fromRGB(93,103,160);detail.Position=UDim2.fromScale(.36,.18);detail.Size=UDim2.fromScale(.58,.68);detail.Parent=bg
local body=text(detail,.035,.035,.93,.92,"",20)
local map=Instance.new("Frame");map.BackgroundTransparency=1;map.Position=UDim2.fromScale(.04,.12);map.Size=UDim2.fromScale(.92,.80);map.ClipsDescendants=true;map.Parent=detail
local rootLabels={"Map","Objectives","Parameters","Briefing","Weapons","Options"}
local optionLabels={"Restart Mission","Restart At Last Checkpoint","Quit Game","Select Mission","Sound","Game Brightness","Screen Centering","Controller","Cheats"}
local page="root";local selected=1;local option=1;local confirm=nil;local buttons={}
local function mapDraw()
 map:ClearAllChildren()
 local rooms=source.data.rooms
 local minX,minZ,maxX,maxZ=math.huge,math.huge,-math.huge,-math.huge
 for _,r in ipairs(rooms) do local b=r.bounds;minX=math.min(minX,b[1]);minZ=math.min(minZ,b[3]);maxX=math.max(maxX,b[4]);maxZ=math.max(maxZ,b[6]) end
 local width=math.max(maxX-minX,.1);local depth=math.max(maxZ-minZ,.1)
 local aspect=map.AbsoluteSize
 if aspect.X<1 or aspect.Y<1 then return end
 local scale=math.min(aspect.X/width,aspect.Y/depth)
 local ox=(aspect.X-width*scale)/2;local oz=(aspect.Y-depth*scale)/2
 local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
 local floor=root and root.Position.Y-1.35 or 0
 local function rect(x,z,w,h,color)
  local f=Instance.new("Frame");f.Position=UDim2.fromOffset(ox+(x-minX)*scale,oz+(z-minZ)*scale);f.Size=UDim2.fromOffset(math.max(2,w*scale),math.max(2,h*scale));f.BackgroundColor3=color;f.BorderSizePixel=1;f.BorderColor3=Color3.fromRGB(45,53,84);f.Parent=map;return f
 end
 for _,r in ipairs(rooms) do local b=r.bounds;if b[2]<=floor+3 and b[5]>=floor-3 then rect(b[1],b[3],b[4]-b[1],b[6]-b[3],Color3.fromRGB(74,86,133)) end end
 if root then
  local dot=rect(root.Position.X,root.Position.Z,0,0,Color3.fromRGB(247,218,105));dot.AnchorPoint=Vector2.new(.5,.5);dot.Size=UDim2.fromOffset(8,8);dot.ZIndex=3
 end
end
local function refreshDetail()
 map.Visible=false
 if page=="options" then
  if confirm then body.Text="CONFIRM\n\n"..optionLabels[confirm].." ?\n\nENTER: YES\nBACKSPACE: NO"
  elseif option==1 then body.Text="Restart this mission from its original spawn. Current checkpoint and inventory changes are cleared."
  elseif option==2 then body.Text=(p:GetAttribute("SF1Checkpoint") or 0)>0 and "Restore the last captured checkpoint." or "No checkpoint recorded."
  elseif option==4 then body.Text="Mission selection is available through the Rojo updater. Automatic in-game transitions are not implemented yet."
  elseif option==8 then body.Text="W/S Move  A/D Turn\nQ/E Strafe  F Manual aim\nRMB Lock  LMB Fire\nC Kneel  Space Roll\nG Interact  Z/X Weapon cycle\nV Quick turn  P Pause"
  else body.Text="This original menu entry is not implemented yet." end
 elseif selected==1 then body.Text="MAP  /  ROOM BOUNDS PREVIEW";map.Visible=true;mapDraw()
 elseif selected==2 then body.Text=p:GetAttribute("SF1Objectives") or "Objectives not available."
 elseif selected==3 then body.Text="MISSION PARAMETERS\n\nHealth: "..tostring(p.Character and p.Character:FindFirstChildOfClass("Humanoid") and math.floor(p.Character:FindFirstChildOfClass("Humanoid").Health) or 0).."\nArmor: "..tostring(p:GetAttribute("Armor") or 0).."\nCheckpoint: "..tostring(p:GetAttribute("SF1Checkpoint") or 0).."\nState: "..tostring(p:GetAttribute("MissionState") or "ACTIVE")
 elseif selected==4 then body.Text="BRIEFING\n\n"..source.title.."\n\nOriginal briefing presentation pending."
 elseif selected==5 then body.Text="WEAPONS\n\n"..(p:GetAttribute("SF1InventoryText") or "")
 else body.Text="OPTIONS\n\nENTER to open." end
end
local draw,accept
draw=function()
 for _,b in ipairs(buttons) do b:Destroy() end;buttons={}
 local list=page=="root" and rootLabels or optionLabels
 local index=page=="root" and selected or option
 for i,name in ipairs(list) do
  local b=Instance.new("TextButton");b.Size=UDim2.new(1,0,1/#list,-3);b.Position=UDim2.fromScale(0,(i-1)/#list);b.BackgroundColor3=i==index and Color3.fromRGB(60,73,125) or Color3.fromRGB(21,26,47);b.BorderSizePixel=0;b.TextColor3=Color3.fromRGB(223,226,255);b.TextXAlignment=Enum.TextXAlignment.Left;b.Font=Enum.Font.Code;b.TextSize=19;b.Text="  "..name;b.Parent=nav
  b.Activated:Connect(function() if page=="root" then selected=i else option=i end;accept();draw() end)
  buttons[#buttons+1]=b
 end
 refreshDetail()
end
accept=function()
 if page=="root" then if selected==6 then page="options";option=1;confirm=nil end
 elseif option==1 or option==2 then
  if option==2 and (p:GetAttribute("SF1Checkpoint") or 0)==0 then return end
  if confirm==option then remote:FireServer("menuRestart",option==2);confirm=nil
  else confirm=option end
 end
end
local function changed()
 gui.Enabled=p:GetAttribute("SF1Paused")==true
 if gui.Enabled then page="root";selected=1;confirm=nil;draw();task.defer(function() if gui.Enabled then refreshDetail() end end) end
end
p:GetAttributeChangedSignal("SF1Paused"):Connect(changed)
local function input(_,state,obj)
 if state~=Enum.UserInputState.Begin then return gui.Enabled and Enum.ContextActionResult.Sink or Enum.ContextActionResult.Pass end
 local code=obj.KeyCode
 if code==Enum.KeyCode.P then remote:FireServer("pause",not gui.Enabled);return Enum.ContextActionResult.Sink end
 if not gui.Enabled then return Enum.ContextActionResult.Pass end
 if code==Enum.KeyCode.Up or code==Enum.KeyCode.Down then
  local n=code==Enum.KeyCode.Up and -1 or 1;confirm=nil
  if page=="root" then selected=(selected-1+n)%#rootLabels+1 else option=(option-1+n)%#optionLabels+1 end
 elseif code==Enum.KeyCode.Return or code==Enum.KeyCode.KeypadEnter then accept()
 elseif code==Enum.KeyCode.Backspace then
  if confirm then confirm=nil elseif page=="options" then page="root" else remote:FireServer("pause",false) end
 end
 draw();return Enum.ContextActionResult.Sink
end
CAS:BindActionAtPriority("SF1PauseKeys",input,false,4000,Enum.KeyCode.P,Enum.KeyCode.Up,Enum.KeyCode.Down,Enum.KeyCode.Return,Enum.KeyCode.KeypadEnter,Enum.KeyCode.Backspace)
changed()
'@
$backup=Join-Path $Root ('_sf1_backup\v015_'+(Get-Date -Format yyyyMMdd-HHmmss))
foreach ($file in $files.Keys) {
 if (Test-Path -LiteralPath $file) {
  $old=Join-Path $backup ($file.Substring($Root.Length+1))
  New-Item -ItemType Directory -Force -Path (Split-Path $old) | Out-Null
  Copy-Item -LiteralPath $file -Destination $old
 }
}
foreach ($file in $files.Keys) { [IO.File]::WriteAllText($file,$files[$file]) }
Write-Host "SF1 v0.0.15 installed: $($files.Count) files. Renderer preserved." -ForegroundColor Green
