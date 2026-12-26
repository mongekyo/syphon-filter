-- Retail mission catalog and campaign carry/save state, adapted from
-- mission.cpp, campaign.cpp, campaign_state.hpp and title.hpp (MIT).
-- One-based mission indices. No scene loading or persistence side effects.
local C={}
local rows={
{"Georgia Street","SUBWAY","SUBWAY","SOL/SUBWAY.STR","EOL/SUBWAY.STR",{"SOL/INTRO.STR"}},
{"Destroyed subway","SUBWAY2","SUBWAY2","","EOL/SUBWAY2.STR"},
{"Main subway line","SUBWAY3","SUBWAY3","","EOL/SUBWAY3.STR"},
{"Washington Park","PARK","PARK","SOL/PARK.STR",""},
{"Freedom Memorial","PARK2","PARK2","SOL/PARK2.STR","EOL/PARK2.STR"},
{"Expo Center Reception","MUSEUM","MUSEUM","SOL/MUSEUM.STR","EOL/MUSEUM.STR",{"CUT/MUSEUM.STR"}},
{"Expo Center Dinorama","MUSEUM2","MUSEUM2","","",{"CUT/MUSEUM2.STR"}},
{"Rhoemer's Base","BASEEXT","BASEEXT","SOL/BASEEXT.STR",""},
{"Base Bunker","BUNKER","BASEEXT","",""},
{"Base Tower","CHOPPER","CHOPPER","SOL/CHOPPER.STR","EOL/CHOPPER.STR"},
{"Base Escape","BASEEXT2","BASEEXT","","EOL/BASEEXT2.STR"},
{"Rhoemer's Stronghold","CHURCH","LEVSPEC","SOL/CHURCH.STR","EOL/CHURCH.STR"},
{"Stronghold lower level","CHURCH2","LEVSPEC","","",{"CUT/CHURCH2.STR"}},
{"Stronghold catacombs","CATACOMB","CATACOMB","SOL/CATACOMB.STR","EOL/CATACOMB.STR",{"CUT/CATACOMB.STR","CUT/CAT2.STR"}},
{"PHARCOM warehouses","WHOUSE","WHOUSE","SOL/WHOUSE.STR","",{"CUT/WHOUSE.STR"}},
{"PHARCOM elite guards","WHOUSE2","WHOUSE","SOL/WHOUSE2.STR","EOL/WHOUSE2.STR"},
{"Warehouse 76","INWHOUSE","WHOUSE","","EOL/INWHOUSE.STR"},
{"Silo access tunnels","CAVE","CAVE","","EOL/CAVE.STR"},
{"Tunnel blackout","CAVE2","WHOUSE","","EOL/CAVE2.STR"},
{"Missile Silo","SILO","WHOUSE","","EOL/SILO.STR",{"CUT/SILO.STR","CUT/SILO2.STR"}}
}
C.missions={}
for i,r in ipairs(rows) do C.missions[i]={index=i,title=r[1],resource=r[2],overlay=r[3]..".OVL",opening=r[4],ending=r[5],scripted=r[6] or {}} end
C.titleMovies={"SOL/989LOGO.STR","SOL/EIDETIC.STR","SOL/INTRO.STR","SOL/TITLE.STR","SOL/TRAINING.STR"}
C.slotCount=5
C.difficulties={"original","hard_mode","agent"}
local groups={1,1,1,1,1,2,2,3,3,3,3,4,4,4,5,5,5,5,5,5}
local function integer(v,lo,hi) return type(v)=="number" and v%1==0 and v>=lo and v<=hi end
local function copy(t) local r={};for k,v in pairs(t) do r[k]=type(v)=="table" and copy(v) or v end;return r end
function C.group(i) return groups[i] end
function C.shareCarry(a,b) return groups[a]~=nil and b==a+1 and groups[a]==groups[b] end
function C.carry(weapon,inventory,health,armor)
 if type(inventory)~="table" or not integer(health,0,32767) or not integer(armor,0,32767) then return nil end
 local inv={}
 for i=0,21 do
  local a=inventory[i]
  if a then
   if type(a)~="table" or not integer(a.clip,0,65535) or not integer(a.reserve,0,65535) then return nil end
   inv[i]={clip=a.clip,reserve=a.reserve}
  end
 end
 if not integer(weapon,0,21) or not inv[weapon] then
  weapon=nil;for i=0,21 do if inv[i] then weapon=i;break end end
 end
 if weapon==nil then return nil end
 return {weapon=weapon,weapons=inv,health=health,armor=armor}
end
function C.new(i,difficulty)
 i=i or 1;difficulty=difficulty or "original"
 if not integer(i,1,20) or (difficulty~="original" and difficulty~="hard_mode" and difficulty~="agent") then return nil end
 return {mission=i,unlocked=i,difficulty=difficulty,active=true,openingHandled=false}
end
function C.stage(state,carry)
 if not state.active or state.pending then return false end
 if C.shareCarry(state.mission,state.mission+1) and carry then
  local v=C.carry(carry.weapon,carry.weapons,carry.health,carry.armor)
  if not v then return false end
  state.carry=v
 else state.carry=nil end
 state.pending=state.mission;state.openingHandled=true;return true
end
function C.finish(state)
 if not state.active or state.pending~=state.mission then return nil end
 local old=state.mission;state.pending=nil
 if old==20 then state.active=false;state.carry=nil;return "complete" end
 state.mission=old+1;state.unlocked=math.max(state.unlocked,state.mission);state.openingHandled=false
 if not C.shareCarry(old,state.mission) then state.carry=nil end
 return "next",state.mission
end
function C.select(state,i)
 if not state.active or state.pending or not integer(i,1,state.unlocked) then return false end
 state.mission=i;state.carry=nil;state.openingHandled=false;return true
end
function C.snapshot(state) return copy(state) end
return C
