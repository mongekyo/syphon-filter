param([Parameter(Mandatory=$true)][string]$Root)
$ErrorActionPreference='Stop'
$Root=(Resolve-Path -LiteralPath $Root).Path
$main="$Root\src\client\Main.client.lua"
$version=[IO.File]::ReadAllText($main)
if ($version.Contains('SF1 v0.0.13 / STARTING') -or $version.Contains('SF1 v0.0.14 / STARTING') -or $version.Contains('SF1 v0.0.15 / STARTING') -or $version.Contains('SF1 v0.0.16 / STARTING')) { Write-Host 'v0.0.13 already installed';return }
if (!$version.Contains('SF1 v0.0.12 / STARTING')) { throw 'v0.0.13 requires v0.0.12' }
$files=@{}
function Patch([string]$Path,[string]$Old,[string]$New) {
 $full=Join-Path $Root $Path
 if (!$files.ContainsKey($full)) { $files[$full]=[IO.File]::ReadAllText($full).Replace("`r`n","`n") }
 $Old=$Old.Replace("`r`n","`n");$New=$New.Replace("`r`n","`n")
 $s=$files[$full]
 if (!$s.Contains($Old) -or $s.IndexOf($Old) -ne $s.LastIndexOf($Old)) { throw "Source mismatch: $Path. No v0.0.13 files written." }
 $files[$full]=$s.Replace($Old,$New)
}
$old=@'
local mission=firstMission and Georgia.new(Scene,Codec,map,World) or nil
'@
$new=@'
local secondMission=retail and Source.index==2
local Subway2=require(script.Parent.Subway2)
local mission=firstMission and Georgia.new(Scene,Codec,map,World) or secondMission and Subway2.new(Scene,Codec,map,World) or nil
'@
Patch 'src/server/Main.server.lua' $old $new
$old=@'
    if mission then mission:killed(id) end
'@
$new=@'
    if mission then mission:killed(id) end
    local o=records[id]
    if firstMission and id~=175 and o and o.class==1 and o.ai==1 then
        progress.reinforcements=progress.reinforcements or {}
        progress.reinforcements[id]=os.clock()+1.5
    end
'@
Patch 'src/server/Main.server.lua' $old $new
$old=@'
local function objectiveText() return mission and mission:text() or "Exploration" end
'@
$new=@'
local function objectiveText() return mission and mission:text() or (Source.title.."\nCombat exploration: original overlay not yet ported") end
'@
Patch 'src/server/Main.server.lua' $old $new
$old=@'
        if progress.bankNext>0 and os.clock()>=progress.bankNext then
'@
$new=@'
        if firstMission and progress.bankNext>0 and os.clock()>=progress.bankNext then
'@
Patch 'src/server/Main.server.lua' $old $new
$old=@'
    local rooms=map:FindFirstChild("Rooms")
    for _,o in ipairs(Scene.objects) do if ((o.class==1 and o.primary=="TERRO.HMD") or (firstMission and o.class==53 and o.primary=="CHEMO.HMD")) and not dead[o.index] and (not firstMission or o.index~=175 or progress.bankActive) then
'@
$new=@'
    local rooms=map:FindFirstChild("Rooms")
    -- 30-update delay, 7-update spacing, 6 active hostiles, 1200-unit hidden distance.
    if firstMission and progress.reinforcements and os.clock()>=(progress.nextReinforcement or 0) then
        local hostiles=0
        for _,m in pairs(live) do if not m:GetAttribute("SF1Friendly") then hostiles=hostiles+1 end end
        if hostiles<6 then
            for id,due in pairs(progress.reinforcements) do
                local o=records[id]; local point=Codec.position(o.position)+Vector3.new(0,1.1,0)
                local activeRoom=false
                for _,room in ipairs(o.rooms) do if rooms:FindFirstChild(string.format("R%02d",room)) then activeRoom=true;break end end
                local hidden=activeRoom and os.clock()>=due
                for _,pos in ipairs(positions) do
                    local delta=point-pos
                    if delta.Magnitude<12 then hidden=false;break end
                    local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
                    local ignore={actors}
                    for p in pairs(states) do if p.Character then table.insert(ignore,p.Character) end end
                    params.FilterDescendantsInstances=ignore
                    if not workspace:Raycast(pos,delta,params) then hidden=false;break end
                end
                if hidden then dead[id]=nil;retired[id]=nil;progress.reinforcements[id]=nil;progress.nextReinforcement=os.clock()+.35;break end
            end
        end
    end
    for _,o in ipairs(Scene.objects) do if (o.class==1 or o.class==53) and string.sub(o.primary,-4)==".HMD" and not dead[o.index] and (not firstMission or o.index~=175 or progress.bankActive) and (not secondMission or o.index~=209 or progress.passageOpen) then
'@
Patch 'src/server/Main.server.lua' $old $new
$old=@'
(o.index==174 and 250 or bit32.band(o.attributes,0x4000)~=0 and 100 or 0)
'@
$new=@'
(firstMission and o.index==174 and 250 or bit32.band(o.attributes,0x4000)~=0 and 100 or 0)
'@
Patch 'src/server/Main.server.lua' $old $new
$old=@'
m:SetAttribute("SF1Friendly",o.class==53);m:SetAttribute("SF1Weapon",bit32.band(o.attributes,255))
'@
$new=@'
m:SetAttribute("SF1Friendly",o.class==53);m:SetAttribute("SF1Weapon",bit32.band(o.attributes,255));m:SetAttribute("SF1Model",(string.gsub(o.primary,"%.HMD$","")))
'@
Patch 'src/server/Main.server.lua' $old $new
$old=@'
if mission and o.index==173 and not progress.bankActive
'@
$new=@'
if firstMission and o.index==173 and not progress.bankActive
'@
Patch 'src/server/Main.server.lua' $old $new
$old=@'
if mission and o.index==173 and progress.bankActive
'@
$new=@'
if firstMission and o.index==173 and progress.bankActive
'@
Patch 'src/server/Main.server.lua' $old $new
$old=@'
(o.index==173 and 3 or 1.908)
'@
$new=@'
(firstMission and o.index==173 and 3 or 1.908)
'@
Patch 'src/server/Main.server.lua' $old $new
$old=@'
if firstMission then p:SetAttribute("SF1Objectives",objectiveText()) end
'@
$new=@'
if retail then p:SetAttribute("SF1Objectives",objectiveText()) end
'@
Patch 'src/server/Main.server.lua' $old $new
$old=@'
firstMission and progress.failed and "FAILED"
'@
$new=@'
mission and progress.failed and "FAILED"
'@
Patch 'src/server/Main.server.lua' $old $new
$old=@'
if retail and Source.index==1 then npcAccumulator
'@
$new=@'
if retail then npcAccumulator
'@
Patch 'src/server/Main.server.lua' $old $new
$old=@'
if firstMission and not progress.failed then combatTick(now) end
'@
$new=@'
if retail and not (mission and progress.failed) then combatTick(now) end
'@
Patch 'src/server/Main.server.lua' $old $new
$old=@'
                if firstMission then
                    s.danger=math.max(s.npcDanger or 0,s.danger-192/4096)
                    if progress.failed then hum.Health=0 elseif #Players:GetPlayers()==1 then capture(p,s,root,hum) end
'@
$new=@'
                if retail then
                    s.danger=math.max(s.npcDanger or 0,s.danger-192/4096)
                    if mission and progress.failed then hum.Health=0 elseif mission and #Players:GetPlayers()==1 then capture(p,s,root,hum) end
'@
Patch 'src/server/Main.server.lua' $old $new
$old=@'
if self.progress.bankNext>0 then self.progress.bankNext=os.clock()+1.5 end
'@
$new=@'
if self.progress.bankNext>0 then self.progress.bankNext=os.clock()+1.5 end
 if self.progress.reinforcements then for id in pairs(self.progress.reinforcements) do self.progress.reinforcements[id]=os.clock()+1.5 end end
 self.progress.nextReinforcement=0
'@
Patch 'src/server/Georgia.lua' $old $new
$old=@'
if source.index==1 and myChar and myRoot then
'@
$new=@'
if myChar and myRoot then
'@
Patch 'src/client/Actors.client.lua' $old $new
$old=@'
    -- Georgia Street actor textures are level-specific. Other missions retain an avatar until their actor banks are integrated.
    if source.index==1 then
'@
$new=@'
    -- Existing Georgia Street HMD bank is reused only for matching model names.
    do
'@
Patch 'src/client/Actors.client.lua' $old $new
$old=@'
for _,m in ipairs(enemies:GetChildren()) do if rootOf(m) then local d=(rootOf(m).Position-pos).Magnitude;if d<24 then candidates[#candidates+1]={proxy=m,name=m:GetAttribute("SF1Friendly") and "CHEMO" or "TERRO",d=d} end end end
'@
$new=@'
for _,m in ipairs(enemies:GetChildren()) do
            local name=m:GetAttribute("SF1Model") or (source.index==1 and (m:GetAttribute("SF1Friendly") and "CHEMO" or "TERRO"))
            if rootOf(m) and (name=="TERRO" or name=="CHEMO") then
                local d=(rootOf(m).Position-pos).Magnitude;if d<24 then candidates[#candidates+1]={proxy=m,name=name,d=d} end
            end
        end
'@
Patch 'src/client/Actors.client.lua' $old $new
$old=@'
SF1 v0.0.12 / STARTING
'@
$new=@'
SF1 v0.0.13 / STARTING
'@
Patch 'src/client/Main.client.lua' $old $new
$old=@'
SF1 v0.0.12 / RENDERER 
'@
$new=@'
SF1 v0.0.13 / RENDERER 
'@
Patch 'src/client/Main.client.lua' $old $new
$old=@'
SF1 PATCH 0.0.12 | RENDERER 
'@
$new=@'
SF1 PATCH 0.0.13 | RENDERER 
'@
Patch 'src/client/PortDiagnostics.client.lua' $old $new
$old=@'
[SF1 0.0.12] vehicle and targeting update running
'@
$new=@'
[SF1 0.0.13] shared campaign combat update running
'@
Patch 'src/client/PortDiagnostics.client.lua' $old $new

$subway=Join-Path $Root 'src/server/Subway2.lua'
if (Test-Path -LiteralPath $subway) { throw 'Subway2.lua already exists; refusing to overwrite unknown work.' }
$files[$subway]=@'
-- SUBWAY2.OVL: Subway2BombPickup, Subway2FinishBombCountdown,
-- Subway2BombDisarm, iSubway2Init. Local Roblox adapters, not guest VM.
local S={}; S.__index=S
local function clone(t) local r={}; for k,v in pairs(t) do r[k]=type(v)=="table" and clone(v) or v end; return r end
function S.new(scene,codec,map,world)
 local self=setmetatable({codec=codec,map=map,world=world,records={},ids={}},S)
 local roles={[87]="charge",[88]="device",[118]="gate",[123]="pipe",[46]="bomb",[53]="agent"}
 for _,o in ipairs(scene.objects) do
  self.records[o.index]=o
  local role=roles[o.class]; if role then assert(self.ids[role]==nil,"Ambiguous SUBWAY2 role "..role); self.ids[role]=o.index end
 end
 for _,role in pairs(roles) do assert(self.ids[role]~=nil,"Missing SUBWAY2 role "..role) end
 return self
end
function S:pos(role) return self.codec.position(self.records[self.ids[role]].position) end
function S:remove(role) local p=self.parts[role]; if p then p:Destroy();self.parts[role]=nil end end
function S:reset()
 if self.folder then self.folder:Destroy() end
 self.folder=Instance.new("Folder");self.folder.Name="SF1_MissionObjects";self.folder.Parent=self.map
 self.progress={charge=false,passageOpen=false,pipe=false,deadline=0,failed=false}
 self.parts={}
 -- Temporary hit/interaction proxies until the SUBWAY2 object bank is imported.
 local sizes={charge=Vector3.new(.85,.55,.8),device=Vector3.new(.4,.65,.4),gate=Vector3.new(2.2,2.8,.2),pipe=Vector3.new(.5,.5,1),bomb=Vector3.new(.6,.8,.6)}
 for role,size in pairs(sizes) do
  local p=Instance.new("Part");p.Name="SUBWAY2_"..role;p.Size=size;p.Position=self:pos(role)+Vector3.new(0,size.Y/2,0);p.Anchored=true;p.CanCollide=role=="gate";p.CanTouch=false;p.Color=Color3.fromRGB(92,94,87);p:SetAttribute("SF1Source",self.ids[role]);p.Parent=self.folder;self.parts[role]=p
 end
end
function S:interact(ch,root,grant)
 local s=self.progress;if s.failed then return end
 local function near(role) return (root.Position-self:pos(role)).Magnitude<=4 end
 if not s.charge and near("charge") then s.charge=true;self:remove("charge");return end
 if s.charge and not s.passageOpen and s.deadline==0 and near("device") then s.deadline=os.clock()+5;return end
 if not s.pipe and near("pipe") then s.pipe=true;return end
end
function S:advance(pos)
 local s=self.progress;if s.failed then return end
 if s.deadline>0 and os.clock()>=s.deadline then s.deadline=0;s.passageOpen=true;self:remove("device");self:remove("gate") end
end
function S:hit(part,damage)
 local s=self.progress
 if part==self.parts.device and s.deadline>0 then s.deadline=os.clock();self:advance(part.Position) end
end
function S:killed(id)
 if id==self.ids.agent then self.progress.agentLost=true end
end
function S:checkpointKey()
 local s=self.progress
 if s.deadline>0 then return 0 end
 return (s.charge and 1 or 0)+(s.passageOpen and 2 or 0)+(s.pipe and 4 or 0)
end
function S:snapshot() return {progress=clone(self.progress)} end
function S:restore(snap)
 self:reset();self.progress=clone(snap.progress);self.progress.deadline=0;self.progress.failed=false
 if self.progress.charge then self:remove("charge") end
 if self.progress.passageOpen then self:remove("device");self:remove("gate") end
end
function S:text()
 local s=self.progress;local function mark(v) return v and "DONE" or "PENDING" end
 return "DESTROYED SUBWAY (PARTIAL OVERLAY)\nCollect charge: "..mark(s.charge).."\nOpen passage: "..mark(s.passageOpen).."\nGas pipe interaction: "..mark(s.pipe)..(s.deadline>0 and "\nCountdown: "..math.ceil(math.max(0,s.deadline-os.clock())) or "")..(s.agentLost and "\nAgent lost" or "").."\nRescue/exit callbacks not yet translated"
end
return S
'@

$backup=Join-Path $Root ('_sf1_backup\v013_'+(Get-Date -Format yyyyMMdd-HHmmss))
foreach ($file in $files.Keys) {
 if (Test-Path -LiteralPath $file) {
  $old=Join-Path $backup ($file.Substring($Root.Length+1))
  New-Item -ItemType Directory -Force -Path (Split-Path $old) | Out-Null
  Copy-Item -LiteralPath $file -Destination $old
 }
}
foreach ($file in $files.Keys) { [IO.File]::WriteAllText($file,$files[$file]) }
Write-Host "SF1 v0.0.13 installed: $($files.Count) files. Renderer preserved." -ForegroundColor Green
