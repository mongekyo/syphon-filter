param([Parameter(Mandatory=$true)][string]$Root)
$ErrorActionPreference='Stop'
$Root=(Resolve-Path -LiteralPath $Root).Path
$main="$Root\src\client\Main.client.lua"
$version=[IO.File]::ReadAllText($main)
if ($version.Contains('SF1 v0.0.14 / STARTING') -or $version.Contains('SF1 v0.0.15 / STARTING') -or $version.Contains('SF1 v0.0.16 / STARTING')) { Write-Host 'v0.0.14 already installed';return }
if (!$version.Contains('SF1 v0.0.13 / STARTING')) { throw 'v0.0.14 requires v0.0.13' }
$files=@{}
function Patch([string]$Path,[string]$Old,[string]$New) {
 $full=Join-Path $Root $Path
 if (!$files.ContainsKey($full)) { $files[$full]=[IO.File]::ReadAllText($full).Replace("`r`n","`n") }
 $Old=$Old.Replace("`r`n","`n");$New=$New.Replace("`r`n","`n")
 $s=$files[$full]
 if (!$s.Contains($Old) -or $s.IndexOf($Old) -ne $s.LastIndexOf($Old)) { throw "Source mismatch: $Path. No v0.0.14 files written." }
 $files[$full]=$s.Replace($Old,$New)
}
$old=@'
local World=require(script.Parent.World)
'@
$new=@'
local World=require(script.Parent.World)
local Inventory=require(Shared.Inventory)
local Drops=require(script.Parent.Drops)
'@
Patch 'src/server/Main.server.lua' $old $new
$old=@'
local patrols={};local dead={};local live={};local retired={}
'@
$new=@'
local patrols={};local dead={};local live={};local retired={}
local drops=Drops.new(map,actors,C.Weapons)
local function notify(p,id,added,armor)
    local w=C.Weapons[id];local msg={}
    if id>0 and w then msg[#msg+1]=w.name..(added>0 and " +"..added or " acquired") end
    if armor>0 then msg[#msg+1]="Armor +"..armor end
    p:SetAttribute("SF1PickupMessage",table.concat(msg," / "))
    p:SetAttribute("SF1PickupSerial",(p:GetAttribute("SF1PickupSerial") or 0)+1)
end
'@
Patch 'src/server/Main.server.lua' $old $new
$old=@'
local function killed(id)
    if mission then mission:killed(id) end
'@
$new=@'
local function killed(id)
    if retail and live[id] and not live[id]:GetAttribute("SF1Friendly") then drops:fromActor(live[id],records[id]) end
    if mission then mission:killed(id) end
'@
Patch 'src/server/Main.server.lua' $old $new
$old=@'
    actors:ClearAllChildren()
    patrols={};dead={};live={};retired={};resetProgress()
'@
$new=@'
    actors:ClearAllChildren();drops:reset()
    patrols={};dead={};live={};retired={};resetProgress()
'@
Patch 'src/server/Main.server.lua' $old $new
$old=@'
mission:interact(ch,root,function(item)
            if bit32.band(item,0x4000)~=0 then s.armor=C.MaxArmor;return true end
            if bit32.band(item,0x1000)~=0 then
                local ammo=s.weapons[s.weapon];local w=C.Weapons[s.weapon]
                if not w.usesAmmo then return false end
                ammo.reserve=math.min(999,ammo.reserve+w.clip*2);return true
            end
            local id=bit32.band(item,255);local w=C.Weapons[id];if not w or id==0 then return false end
            local ammo=s.weapons[id];if ammo then ammo.reserve=math.min(999,ammo.reserve+w.clip*2) else s.weapons[id]={clip=w.clip,reserve=w.clip*2} end
            return true
        end)
'@
$new=@'
mission:interact(ch,root,function(item,amount,remove)
            local id,vest=Inventory.decode(item)
            if remove then
                if not s.weapons[id] then return false end
                if s.weapon==id then s.weapon=Rules.linkedAvailable(id,s.weapons,false);if s.weapon==id then s.weapon=0 end end
                s.weapons[id]=nil;s.reloadAt=0
                return true
            end
            local got,actual,n,armor=Inventory.take(s,id,vest,"crate",amount)
            if got then notify(p,actual,n,armor) end
            return got
        end)
'@
Patch 'src/server/Main.server.lua' $old $new
$old=@'
elseif action=="equip" and type(arg)=="number" and s.weapons[arg]  then s.weapon=arg; s.reloadAt=0
'@
$new=@'
elseif action=="equip" and type(arg)=="number" and s.weapons[arg] then s.weapon=arg; s.reloadAt=0;Rules.reload(C.Weapons[arg],s.weapons[arg])
'@
Patch 'src/server/Main.server.lua' $old $new
$old=@'
elseif action=="cycle" and type(arg)=="boolean" then s.weapon=Rules.linkedAvailable(s.weapon,s.weapons,arg); s.reloadAt=0
'@
$new=@'
elseif action=="cycle" and type(arg)=="boolean" then s.weapon=Rules.linkedAvailable(s.weapon,s.weapons,arg); s.reloadAt=0;Rules.reload(C.Weapons[s.weapon],s.weapons[s.weapon])
'@
Patch 'src/server/Main.server.lua' $old $new
$old=@'
retired=saved,player={weapon=s.weapon
'@
$new=@'
retired=saved,drops=drops:snapshot(),player={weapon=s.weapon
'@
Patch 'src/server/Main.server.lua' $old $new
$old=@'
dead=copy(saved.dead);retired=copy(saved.retired)
'@
$new=@'
dead=copy(saved.dead);retired=copy(saved.retired);drops:restore(saved.drops)
'@
Patch 'src/server/Main.server.lua' $old $new
$old=@'
if mission and progress.failed then hum.Health=0 elseif mission and #Players:GetPlayers()==1 then capture(p,s,root,hum) end
'@
$new=@'
if mission and progress.failed then hum.Health=0
                    else
                        drops:collect(p,s,root,map.Rooms,Scene,Codec,notify)
                        if mission and #Players:GetPlayers()==1 then capture(p,s,root,hum) end
                    end
'@
Patch 'src/server/Main.server.lua' $old $new
$old=@'
if not s.charge and near("charge") then s.charge=true;self:remove("charge");return end
'@
$new=@'
if not s.charge and near("charge") and grant and grant(24,1) then s.charge=true;self:remove("charge");return end
'@
Patch 'src/server/Subway2.lua' $old $new
$old=@'
if s.charge and not s.passageOpen and s.deadline==0 and near("device") then s.deadline=os.clock()+5;return end
'@
$new=@'
if s.charge and not s.passageOpen and s.deadline==0 and near("device") and grant and grant(24,0,true) then s.deadline=os.clock()+5;return end
'@
Patch 'src/server/Subway2.lua' $old $new
$old=@'
 if part==self.parts.device and s.deadline>0 then s.deadline=os.clock();self:advance(part.Position) end
'@
$new=@'
 if part==self.parts.bomb then
  local hp=part:GetAttribute("HP") or self.records[self.ids.bomb].health
  hp=math.max(0,hp-damage);part:SetAttribute("HP",hp)
  if hp<=0 then s.failed=true;s.reason="Bomb destroyed" end
 elseif part==self.parts.device and s.deadline>0 then s.deadline=os.clock();self:advance(part.Position) end
'@
Patch 'src/server/Subway2.lua' $old $new
$old=@'
if id==self.ids.agent then self.progress.agentLost=true end
'@
$new=@'
if id==self.ids.agent then self.progress.agentLost=true;self.progress.failed=true;self.progress.reason="Agent lost" end
'@
Patch 'src/server/Subway2.lua' $old $new
$old=@'
..(s.agentLost and "\nAgent lost" or "")
'@
$new=@'
..(s.failed and "\nMISSION FAILED: "..(s.reason or "") or "")
'@
Patch 'src/server/Subway2.lua' $old $new
$old=@'
SF1 v0.0.13 / STARTING
'@
$new=@'
SF1 v0.0.14 / STARTING
'@
Patch 'src/client/Main.client.lua' $old $new
$old=@'
SF1 v0.0.13 / RENDERER 
'@
$new=@'
SF1 v0.0.14 / RENDERER 
'@
Patch 'src/client/Main.client.lua' $old $new
$old=@'
SF1 PATCH 0.0.13 | RENDERER 
'@
$new=@'
SF1 PATCH 0.0.14 | RENDERER 
'@
Patch 'src/client/PortDiagnostics.client.lua' $old $new
$old=@'
[SF1 0.0.13] shared campaign combat update running
'@
$new=@'
[SF1 0.0.14] inventory and dropped pickups running
'@
Patch 'src/client/PortDiagnostics.client.lua' $old $new
$target=Join-Path $Root 'src/shared/Inventory.lua'
if (Test-Path -LiteralPath $target) { throw 'New module already exists: src/shared/Inventory.lua' }
$files[$target]=@'
-- Verified retail SCUS-942.40 executable, gWeaponInfo (32-byte entries).
-- WeaponIsFull, WeaponAddAmmo, PickupGetData, PickupObjectAddUseMsgs,
-- PickupObjectTake. Luau inventory adapter; no Roblox dependencies.
local I={}
local clips={0,15,15,0,10,33,30,25,30,30,66,32,10,10,1,90,15,20,0,10,10,0,90,0,0,0}
local extras={0,5,5,0,5,5,0,0,5,5,5,5,2,2,0,5,0,5,0,0,0,0,5,0,0,0}
local drops={0,5,10,0,10,33,5,5,10,15,66,8,10,10,0,90,1,20,0,1,1,0,90,0,0,0}
local specialCrates={[16]=5,[19]=5,[20]=5}
function I.clip(id) return clips[id+1] or 0 end
function I.extra(id) return extras[id+1] or 0 end
function I.decode(attributes)
 local id=attributes%256
 local kind=math.floor(attributes/4096)%4
 if id==0 then id=kind==1 and 19 or kind==2 and 20 or 0 end
 return id%64,math.floor(attributes/16384)%2==1
end
function I.full(id,a)
 local clip,extra=I.clip(id),I.extra(id)
 return clip>0 and (extra>0 and a.clip+a.reserve>=clip*(extra+1) or extra==0 and a.clip>=clip)
end
function I.addAmmo(id,a,amount)
 local clip,extra=I.clip(id),I.extra(id)
 amount=math.max(0,math.floor(amount))
 if clip==0 then a.clip=a.clip+amount;return amount end
 local before=a.clip+a.reserve
 if extra>0 then
  local max=clip*extra
  if a.reserve>=clip*(extra+1) then return 0 end
  local reserve=a.reserve+amount
  if reserve>max then a.clip=math.min(clip,a.clip+reserve-max);reserve=max end
  a.reserve=reserve
  if a.clip==0 then local n=math.min(clip,a.reserve);a.clip=n;a.reserve=a.reserve-n end
 else a.clip=math.min(clip,a.clip+amount) end
 return math.max(0,a.clip+a.reserve-before)
end
function I.take(state,id,vest,kind,amount)
 local original=id
 if id==2 then id=1 end
 local got,added=false,0
 if id>0 and id<26 and not (kind=="drop" and original==15) then
  if amount==nil then
   amount=kind=="drop" and drops[original+1] or specialCrates[original] or I.clip(original)*(I.extra(original)+1)
  end
  local a=state.weapons[id]
  if not a then a={clip=0,reserve=0};state.weapons[id]=a;got=true end
  if not I.full(id,a) then added=I.addAmmo(id,a,amount);got=got or added>0 end
 end
 local armor=0
 if vest and state.armor<600 then
  local before=state.armor
  state.armor=kind=="drop" and math.min(600,before+250) or 600
  armor=state.armor-before;got=true
 end
 return got,id,added,armor
end
return I
'@
$target=Join-Path $Root 'src/server/Drops.lua'
if (Test-Path -LiteralPath $target) { throw 'New module already exists: src/server/Drops.lua' }
$files[$target]=@'
-- Native equivalent of the 30-entry retail dropped-pickup list.
local RS=game:GetService("ReplicatedStorage")
local Inventory=require(RS:WaitForChild("SF1").Inventory)
local D={};D.__index=D
function D.new(map,actors,weapons)
 local folder=Instance.new("Folder");folder.Name="SF1_DroppedItems";folder.Parent=map
 return setmetatable({folder=folder,actors=actors,weapons=weapons,entries={},serial=0},D)
end
function D:remove(index)
 local e=self.entries[index];if e then e.part:Destroy();table.remove(self.entries,index) end
end
function D:add(id,vest,position)
 if #self.entries>=30 then self:remove(1) end
 self.serial=self.serial+1
 local w=self.weapons[id];local name=vest and "VEST" or (w and w.model or "")
 local p=Instance.new("Part");p.Name="Pickup_"..self.serial
 p.Size=vest and Vector3.new(.55,.15,.6) or Vector3.new(.17,.1,.42)
 p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false
 p.Color=Color3.fromRGB(65,65,61);p.Position=position
 p:SetAttribute("SF1DropModel",name);p:SetAttribute("SF1DropID",id);p.Parent=self.folder
 self.entries[#self.entries+1]={part=p,id=id,vest=vest,position=position}
end
function D:fromActor(m,o)
 if not m or not m.PrimaryPart or not o then return end
 local id,vest=Inventory.decode(o.attributes)
 local origin=m.PrimaryPart.Position
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
 local ignore={self.actors,self.folder}
 for _,p in ipairs(game:GetService("Players"):GetPlayers()) do if p.Character then ignore[#ignore+1]=p.Character end end
 params.FilterDescendantsInstances=ignore
 local hit=workspace:Raycast(origin+Vector3.new(0,.25,0),Vector3.new(0,-5,0),params)
 if not hit then return end
 local pos=hit.Position+Vector3.new(0,.08,0)
 local w=self.weapons[id]
 if id>0 and id~=15 and w and w.model~="" then self:add(id,false,pos) end
 if vest and (m:GetAttribute("Armor") or 0)>0 then self:add(0,true,pos+Vector3.new(.35,0,0)) end
end
function D:collect(player,state,root,rooms,scene,codec,notify)
 local foot=root.Position-Vector3.new(0,1.35,0)
 for i=#self.entries,1,-1 do
  local e=self.entries[i]
  if (foot-e.position).Magnitude<1.92 then
   local resident=false
   for _,r in ipairs(scene.rooms) do
    if rooms:FindFirstChild(string.format("R%02d",r.id)) and codec.distance(r.bounds,e.position)<1.92 then resident=true;break end
   end
   if resident then
    local got,id,n,armor=Inventory.take(state,e.id,e.vest,"drop")
    if got then self:remove(i);notify(player,id,n,armor) end
   end
  end
 end
end
function D:snapshot()
 local list={};for _,e in ipairs(self.entries) do list[#list+1]={id=e.id,vest=e.vest,position=e.position} end
 return list
end
function D:reset()
 self.folder:ClearAllChildren();self.entries={};self.serial=0
end
function D:restore(list)
 self:reset();for _,e in ipairs(list or {}) do self:add(e.id,e.vest,e.position) end
end
return D
'@
$target=Join-Path $Root 'src/client/DroppedItems.client.lua'
if (Test-Path -LiteralPath $target) { throw 'New module already exists: src/client/DroppedItems.client.lua' }
$files[$target]=@'
local RS=game:GetService("ReplicatedStorage")
local player=game:GetService("Players").LocalPlayer
local shared=RS:WaitForChild("SF1")
local map=workspace:WaitForChild("SF1_TestMap")
if not map:GetAttribute("RetailPreview") then return end
local drops=map:WaitForChild("SF1_DroppedItems",20)
if not drops then return end
local V=require(shared.PropVisual)
local folder=Instance.new("Folder");folder.Name="SF1_DroppedVisuals";folder.Parent=workspace
local active,retry={},{}
local function clear(p)
 if active[p] then V.destroy(active[p]);active[p]=nil end
 if p.Parent then p.LocalTransparencyModifier=0 end
end
while map.Parent do
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 for p in pairs(active) do if not p.Parent or not root or (root.Position-p.Position).Magnitude>24 then clear(p) end end
 if root then
  for _,p in ipairs(drops:GetChildren()) do
   local name=p:GetAttribute("SF1DropModel")
   if name and V.manifest.models[name.."_0"] and not active[p] and (not retry[p] or os.clock()>retry[p]) and (root.Position-p.Position).Magnitude<20 then
    local ok,v=pcall(V.create,name,0,folder)
    if ok and v and p.Parent then V.place(v,p.CFrame);active[p]=v;p.LocalTransparencyModifier=1
    elseif v and ok then V.destroy(v)
    else retry[p]=os.clock()+20 end
    break
   end
  end
 end
 for p in pairs(retry) do if not p.Parent then retry[p]=nil end end
 task.wait(.15)
end
for p in pairs(active) do clear(p) end;folder:Destroy()
'@
$target=Join-Path $Root 'src/client/PickupNotice.client.lua'
if (Test-Path -LiteralPath $target) { throw 'New module already exists: src/client/PickupNotice.client.lua' }
$files[$target]=@'
local p=game:GetService("Players").LocalPlayer
local gui=Instance.new("ScreenGui");gui.Name="SF1PickupNotice";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=true;gui.Parent=p:WaitForChild("PlayerGui")
local label=Instance.new("TextLabel");label.Size=UDim2.fromScale(.7,.06);label.Position=UDim2.fromScale(.15,.78);label.BackgroundTransparency=1;label.TextColor3=Color3.fromRGB(192,194,255);label.TextStrokeTransparency=.3;label.Font=Enum.Font.Code;label.TextScaled=true;label.Visible=false;label.Parent=gui
local serial=0
p:GetAttributeChangedSignal("SF1PickupSerial"):Connect(function()
 serial=serial+1;local token=serial;label.Text=p:GetAttribute("SF1PickupMessage") or "";label.Visible=label.Text~=""
 task.delay(2.5,function() if serial==token then label.Visible=false end end)
end)
'@
$backup=Join-Path $Root ('_sf1_backup\v014_'+(Get-Date -Format yyyyMMdd-HHmmss))
foreach ($file in $files.Keys) {
 if (Test-Path -LiteralPath $file) {
  $old=Join-Path $backup ($file.Substring($Root.Length+1))
  New-Item -ItemType Directory -Force -Path (Split-Path $old) | Out-Null
  Copy-Item -LiteralPath $file -Destination $old
 }
}
foreach ($file in $files.Keys) { [IO.File]::WriteAllText($file,$files[$file]) }
Write-Host "SF1 v0.0.14 installed: $($files.Count) files. Renderer preserved." -ForegroundColor Green
