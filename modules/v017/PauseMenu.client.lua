-- Retail 384x240 ACD pause screen. See THIRD_PARTY.md.
local RS=game:GetService("ReplicatedStorage")
local Players=game:GetService("Players")
local CAS=game:GetService("ContextActionService")
local Tween=game:GetService("TweenService")
local Lighting=game:GetService("Lighting")
local p=Players.LocalPlayer
local shared=RS:WaitForChild("SF1")
local remote=shared:WaitForChild("Action")
local source=require(shared.SceneSource)
local config=require(shared.Config)
local A=require(shared.Acd)
local Art=require(shared.PauseArt)
local data=require(shared.HudPixels)
local Media=require(shared.Media)
local Campaign=require(shared.Campaign)
local briefingModule=shared:FindFirstChild("BriefingData")
local briefing=briefingModule and require(briefingModule)[tostring(source.index)]
local gui=Instance.new("ScreenGui");gui.Name="SF1Pause";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=true;gui.DisplayOrder=900;gui.Enabled=false;gui.Parent=p:WaitForChild("PlayerGui")
local black=Instance.new("Frame");black.Size=UDim2.fromScale(1,1);black.BackgroundColor3=Color3.new();black.BorderSizePixel=0;black.Parent=gui
local canvas=A.rect(black,0,0,384,240);canvas.AnchorPoint=Vector2.new(.5,.5);canvas.Position=UDim2.fromScale(.5,.5)
local scale=Instance.new("UIScale");scale.Parent=canvas
local function resize() local sz=black.AbsoluteSize;scale.Scale=math.max(.01,math.min(sz.X/384,sz.Y/240)) end
black:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize);resize()
local frame=A.rect(canvas,0,0,384,240);local reveal=A.frame(frame)
local content=A.rect(canvas,0,0,384,240)
local rail=A.rect(content,0,0,384,240)
local left=A.rect(content,0,0,384,240)
local info=A.rect(content,0,0,384,240)
local hints=A.rect(content,0,0,384,240)
local selector=A.rect(content,0,0,100,11);selector.ZIndex=3
A.box(selector,0,0,100,11,A.selected)
local rootLabels={"Map","Objectives","Parameters","Briefing","Weapons","Options"}
local optionLabels={"Restart Mission","Restart At Last Checkpoint","Quit Game","Select Mission","Sound","Game Brightness","Screen Centering","Controller","Cheats"}
local weaponArt={[1]="GLOKSIL",[2]="GLOKSIL",[4]="COLT45",[5]="GLOCK18",[6]="BERELLI",[7]="ITHICA37",[8]="AK102",[9]="M16",[10]="BIZON2",[11]="MP5",[12]="DRAGSVD",[13]="SUPERG",[14]="TASER",[16]="GRENLAUN",[17]="G3",[18]="VIRLSCAN",[19]="GRENADE",[20]="GASGREN",[21]="FLASHLT",[23]="KCARD",[24]="C4",[25]="ANTIGEN"}
local section,detail,item,scroll,mapPage=1,false,1,1,1
local confirm=nil;local serial=0;local inputAt=0;local ready=false
local soundPage=false;local soundIndex=1
local soundCategories={"effects","music","voice"}
local soundLabels={"Sound FX","Music","Voice-over"}
local function stateKey()
 return table.concat({section,tostring(detail),item,scroll,mapPage,tostring(confirm),tostring(soundPage),soundIndex,Media.volume("effects"),Media.volume("music"),Media.volume("voice")},":")
end
local currentTween
local brightness=50
local correction=Lighting:FindFirstChild("SF1MenuBrightness")
local noRecon={[9]=true,[14]=true,[18]=true,[19]=true}
local function infoText(t,c) A.paragraph(info,t,236,40,109,70,c or A.normal) end
local function paragraph(t,c) return A.paragraph(left,t,60,52,153,130,c or A.normal,scroll) end
local function hint(t) A.text(hints,t,52,200,165,A.normal,true) end
local function actor()
 local ch=p.Character;return ch and ch:FindFirstChild("HumanoidRootPart")
end
-- High word of signed multiplication recovered from MENU.OVL. Coordinates
-- are original world units; the Roblox proxy foot offset remains approximate.
local function mul(v,m) if m>=2147483648 then m=m-4294967296 end;return math.floor(v*m/4294967296) end
local function shr(v,b) return math.floor(v/2^b) end
local function sign(v) return v<0 and -1 or 0 end
local function projection()
 local r=actor();if not r then return nil end
 local sp=source.data.spawn.position
 local x,y,z=math.round(r.Position.X*100+sp[1]),math.round((r.Position.Y-1.35)*100+sp[2]),math.round(r.Position.Z*100+sp[3])
 local sx,sy,sz=sign(x),sign(y),sign(z);local m=source.index
 if m==1 or m==2 then
  if y>=0x79f and x>=-0xb21 then return 1,shr(mul(z,0x939a85c5)+z,6)-sz-61,shr(mul(x,0x939a85c5)+x,6)-sx-53 end
  if y<0x407 then
   if y>0 then return 2,shr(mul(x,0x094f2095),2)-sx-23,sz-shr(mul(z,0x76b981db),6)-4 end
   return 2,shr(mul(x,0x22b63cbf),4)-sx+31,sz-shr(mul(z,0xea0ea0eb)+z,7)-6
  end
  if y-0x407<0x398 then return 3,shr(mul(x,0x3e0f83e1),3)-sx-37,sz-shr(mul(z,0x78787879),4)+107 end
 elseif m==3 then return 1,shr(mul(x,0x3e007c01),8)-sx+12,sz-shr(mul(z,0x3be7a9e3),8)+37
 elseif m==4 or m==5 then return 1,shr(mul(x,0x75ded953),7)-sx-4,sz-shr(mul(z,0x76b981db),7)-3
 elseif m==6 then return 1,shr(mul(x,0xac769185)+x,6)-sx+69,sz-shr(mul(z,0xac769185)+z,6)-18
 elseif m==7 then return 1,shr(mul(x,0x6bca1af3),5)-sx+28,sz-shr(mul(z,0x3531dec1),4)-168
 elseif m==8 or m==11 then if y>=-179 then return 1,shr(mul(x,0x939a85c5)+x,6)-sx-12,sz-shr(mul(z,0x4bda12f7),5)-40 end
 elseif m==10 then return 1,shr(mul(x,0x2fa0be83),4)-sx-7,sz-shr(mul(z,0xb81702e1)+z,6)-17
 elseif m==12 then return 1,shr(mul(z,0x38e38e39),5)-sz+27,shr(mul(x,0x88888889)+x,6)-sx-11
 elseif m==13 then return 1,shr(mul(z,0x78787879),6)-sz+64,shr(mul(x,0xf2b9d649)+x,7)-sx+37
 elseif m==15 or m==16 then if y>=0x175 then return 1,shr(mul(x,0x214d0215),4)-sx-2,sz-shr(mul(z,0x1b4e81b5),4)+14 end
 elseif m==17 then return 1,shr(mul(x,0x67b23a55),5)-sx-25,sz-shr(mul(z,0xac769185)+z,6)+47
 elseif m==20 then
  if x>=0x1349 then return 1,shr(mul(x,0x8d3dcb09)+x,4)-sx-244,sy-shr(mul(y,0x8d3dcb09)+y,4)+41 end
  return 2,sz-shr(mul(z,0x30c30c31),4)-124,shr(mul(x,0x3159721f),4)-sx-19
 end
 return nil
end
local function roomPreview()
 local rooms=source.data.rooms;local x0,z0,x1,z1=math.huge,math.huge,-math.huge,-math.huge
 for _,r in ipairs(rooms) do local b=r.bounds;x0=math.min(x0,b[1]);z0=math.min(z0,b[3]);x1=math.max(x1,b[4]);z1=math.max(z1,b[6]) end
 local sc=math.min(145/math.max(.1,x1-x0),140/math.max(.1,z1-z0));local ox=134-(x1-x0)*sc/2;local oz=115-(z1-z0)*sc/2
 local r=actor();local floor=r and r.Position.Y-1.35 or 0
 for _,room in ipairs(rooms) do local b=room.bounds
  if b[2]<=floor+3 and b[5]>=floor-3 then A.box(left,ox+(b[1]-x0)*sc,oz+(b[3]-z0)*sc,math.max(1,(b[4]-b[1])*sc),math.max(1,(b[6]-b[3])*sc),A.normal) end
 end
 if r then A.rect(left,ox+(r.Position.X-x0)*sc-1,oz+(r.Position.Z-z0)*sc-1,3,3,A.selected) end
end
local function drawMap()
 if noRecon[source.index] then A.text(left,"No Reconnaissance",56,96,157,A.warning,true);return end
 local image=Art.show(left,source.index,"MAP"..mapPage..".TIM",76,28,118,174)
 if image then
  local page,x,y=projection()
  if page==mapPage then
   local px=135+x*image.scale;local py=115+y*image.scale
   if px>=52 and px<=218 and py>=25 and py<=205 then A.box(left,px-2,py-2,4,4,A.selected);A.line(left,px-3,py,px+3,py,A.selected);A.line(left,px,py-3,px,py+3,A.selected) end
  end
  infoText(source.title.."\nMap "..mapPage)
 else
  roomPreview();infoText(source.title.."\nRoom bounds preview\nOriginal map art unavailable")
 end
end
local function drawWeapon()
 local id=p:GetAttribute("Weapon") or 0;local def=config.Weapons[id]
 if detail then
  A.text(left,"Weapons",56,36,157,A.normal);paragraph(p:GetAttribute("SF1InventoryText") or "")
 else
  local name=weaponArt[id]
  local image=name and Art.show(left,source.index,name..".TIM",60,52,145,112)
  if not image then
   local icon=data.icons[tostring(id)]
   if icon then for _,r in ipairs(icon.runs) do A.rect(left,135-icon.width+r[1]*2,108-icon.height+r[2]*2,r[3]*2,2,Color3.fromRGB(r[4],r[5],r[6])) end end
  end
 end
 infoText("Equipped\n"..(def and def.name or "None").."\nAmmo: "..tostring(p:GetAttribute("Ammo") or 0).."/"..tostring(p:GetAttribute("Reserve") or 0))
end
local function drawOptions()
 A.text(left,"Options",56,36,157,A.normal)
 if not detail then paragraph("Sound\nGame Brightness\nScreen Centering\nController");infoText("Configuration");return end
 if soundPage then
  for i,name in ipairs(soundLabels) do
   local y=62+(i-1)*32;local v=Media.volume(soundCategories[i])
   A.text(left,name,60,y,140,i==soundIndex and A.selected or A.normal)
   A.box(left,60,y+11,150,9,i==soundIndex and A.selected or A.normal)
   A.rect(left,62,y+13,146*v/100,5,A.selected)
  end
  infoText("Sound\nConfiguration"..(Media.available("navigate") and "" or "\nAudio asset IDs not set"))
  return
 end
 for i,name in ipairs(optionLabels) do
  local y=51+(i-1)*14
  if i==item then A.box(left,56,y-2,158,12,A.selected) end
  A.text(left,name,60,y,151,i==item and A.selected or A.normal)
 end
 if confirm then infoText("Confirm\n"..optionLabels[item].."\nEnter: Yes\nBack: No")
 elseif item==2 then infoText((p:GetAttribute("SF1Checkpoint") or 0)>0 and "Restore checkpoint" or "No checkpoint")
 elseif item==6 then infoText("Game Brightness\n"..brightness.."%\nLeft / Right");A.box(info,237,92,100,6,A.normal);A.rect(info,239,94,96*brightness/100,2,A.selected)
 elseif item==8 then infoText("P: Pause\nW/S: Move\nF: Aim\nG: Use\nSpace: Roll")
 elseif item==1 then infoText("Restart Mission")
 else infoText("Not implemented yet",A.muted) end
end
local draw
local function accept()
 if not detail then
  if section==1 or section==4 or section==5 or section==6 then detail=true;item=1;scroll=1 end
 elseif section==6 and not soundPage and item==5 then
  soundPage=true;soundIndex=1
 elseif section==6 and (item==1 or item==2) and not soundPage then
  if item==2 and (p:GetAttribute("SF1Checkpoint") or 0)==0 then return end
  if confirm then remote:FireServer("menuRestart",item==2);confirm=nil else confirm=true end
 end
end
local function setSection(i)
 section=i;detail=false;item=1;scroll=1;confirm=nil;soundPage=false;soundIndex=1
 if section==1 then mapPage=projection() or 1 end
end
draw=function()
 rail:ClearAllChildren();left:ClearAllChildren();info:ClearAllChildren();hints:ClearAllChildren()
 for i,name in ipairs(rootLabels) do
  local y=132+(i-1)*16
  A.box(rail,252,y,100,11,A.normal);A.text(rail,name,252,y+2,100,i==section and A.selected or A.normal,true)
  local b=Instance.new("TextButton");b.BackgroundTransparency=1;b.Text="";b.AutoButtonColor=false;b.Position=UDim2.fromOffset(252,y);b.Size=UDim2.fromOffset(100,12);b.ZIndex=4;b.Parent=rail
  b.Activated:Connect(function()
   if not ready or os.clock()<inputAt then return end;inputAt=os.clock()+.5
   local before=stateKey()
   if section==i then accept() else setSection(i) end
   if before~=stateKey() then Media.play(section==i and detail and "confirm" or "navigate") end
   draw()
  end)
 end
 if currentTween then currentTween:Cancel() end
 currentTween=Tween:Create(selector,TweenInfo.new(.2,Enum.EasingStyle.Linear),{Position=UDim2.fromOffset(252,132+(section-1)*16)});currentTween:Play()
 if section==1 then drawMap()
 elseif section==2 then
  A.text(left,"Objectives",56,36,157,A.normal)
  local objectives=p:GetAttribute("SF1Objectives") or "";local lines=A.wrap(objectives,153)
  for i=scroll,math.min(#lines,scroll+12) do local line=lines[i];local c=line:find("DONE",1,true) and A.complete or line:find("FAILED",1,true) and A.failed or A.normal;A.text(left,line,60,52+(i-scroll)*10,153,c) end
  infoText("Mission Objectives\n"..source.title)
 elseif section==3 then
  A.text(left,"Parameters",56,36,157,A.normal);local ch=p.Character;local hum=ch and ch:FindFirstChildOfClass("Humanoid")
  paragraph("Health: "..tostring(hum and math.floor(hum.Health) or 0).."\nArmor: "..tostring(p:GetAttribute("Armor") or 0).."\nState: "..tostring(p:GetAttribute("MissionState") or "ACTIVE"))
  infoText("Mission "..source.index.."/20\nCarry group "..tostring(Campaign.group(source.index) or "-"))
 elseif section==4 then
  A.text(left,"Briefing",56,36,157,A.normal)
  if briefing then
   paragraph(briefing.location..": "..briefing.title.."\n"..briefing.date.."\n\n"..briefing.directive.."\n\n"..briefing.additional)
   infoText(briefing.date.."\n"..briefing.location)
  else paragraph("Local original briefing data not installed",A.muted);infoText(source.title) end
 elseif section==5 then drawWeapon()
 else drawOptions() end
 hint(detail and "Enter: Select  Back: Return" or "Enter: Select  P: Resume")
end
local function change()
 serial+=1;local token=serial;gui.Enabled=p:GetAttribute("SF1Paused")==true
 if not gui.Enabled then ready=false;content.Visible=false;left:ClearAllChildren();return end
 setSection(1);ready=false;content.Visible=false;reveal(0);Media.play("navigate")
 task.spawn(function()
  local start=os.clock()
  local Run=game:GetService("RunService")
  local prior=0
  while prior<12 do
   Run.RenderStepped:Wait();if token~=serial then return end
   local tick=math.min(12,math.floor((os.clock()-start)*20))
   if tick~=prior then reveal(tick);prior=tick end
  end
  if token~=serial then return end;content.Visible=true;ready=true;inputAt=os.clock();draw()
 end)
end
p:GetAttributeChangedSignal("SF1Paused"):Connect(change)
local function input(_,state,obj)
 if state~=Enum.UserInputState.Begin then return gui.Enabled and Enum.ContextActionResult.Sink or Enum.ContextActionResult.Pass end
 local k=obj.KeyCode
 if k==Enum.KeyCode.P or k==Enum.KeyCode.ButtonStart then if gui.Enabled then Media.play("cancel") end;remote:FireServer("pause",not gui.Enabled);return Enum.ContextActionResult.Sink end
 if not gui.Enabled then return Enum.ContextActionResult.Pass end
 if not ready or os.clock()<inputAt then return Enum.ContextActionResult.Sink end
 local before=stateKey();local oldBrightness=brightness
 local preview=false
 local delta=(k==Enum.KeyCode.Up or k==Enum.KeyCode.DPadUp or k==Enum.KeyCode.Left or k==Enum.KeyCode.DPadLeft) and -1 or 1
 if k==Enum.KeyCode.Up or k==Enum.KeyCode.Down or k==Enum.KeyCode.DPadUp or k==Enum.KeyCode.DPadDown then
  if detail and section==6 and soundPage then soundIndex=(soundIndex-1+delta)%3+1
  elseif detail and section==6 then item=(item-1+delta)%#optionLabels+1;confirm=nil
  elseif detail and section==4 and briefing then
   local n=#A.wrap(briefing.location..": "..briefing.title.."\n"..briefing.date.."\n\n"..briefing.directive.."\n\n"..briefing.additional,153)
   scroll=math.clamp(scroll+delta,1,math.max(1,n-12))
  elseif detail and section==5 then local n=#A.wrap(p:GetAttribute("SF1InventoryText") or "",153);scroll=math.clamp(scroll+delta,1,math.max(1,n-12))
  else setSection((section-1+delta)%#rootLabels+1);inputAt=os.clock()+.5 end
 elseif k==Enum.KeyCode.Left or k==Enum.KeyCode.Right or k==Enum.KeyCode.DPadLeft or k==Enum.KeyCode.DPadRight then
  if detail and section==1 then local n=1;while Art.available(source.index,"MAP"..(n+1)..".TIM") do n+=1 end;mapPage=(mapPage-1+delta)%n+1
  elseif detail and section==6 and soundPage then
   local cat=soundCategories[soundIndex];Media.volume(cat,Media.volume(cat)+delta*5)
   if cat=="voice" then Media.play("voice_preview");preview=true end
  elseif detail and section==6 and item==6 then
   brightness=math.clamp(brightness+delta*5,0,100)
   if not correction then correction=Instance.new("ColorCorrectionEffect");correction.Name="SF1MenuBrightness";correction.Parent=Lighting end
   correction.Brightness=(brightness-50)/100
  elseif section==2 then local n=#A.wrap(p:GetAttribute("SF1Objectives") or "",153);scroll=math.clamp(scroll+delta,1,math.max(1,n-12)) end
 elseif k==Enum.KeyCode.Return or k==Enum.KeyCode.KeypadEnter or k==Enum.KeyCode.ButtonA then accept()
 elseif k==Enum.KeyCode.Backspace or k==Enum.KeyCode.ButtonB then
  if confirm then confirm=nil elseif soundPage then soundPage=false elseif detail then detail=false;scroll=1 else remote:FireServer("pause",false);Media.play("cancel");preview=true end
 end
 if not preview and (before~=stateKey() or oldBrightness~=brightness) then
  local back=k==Enum.KeyCode.Backspace or k==Enum.KeyCode.ButtonB
  local enter=k==Enum.KeyCode.Return or k==Enum.KeyCode.KeypadEnter or k==Enum.KeyCode.ButtonA
  Media.play(back and "cancel" or enter and "confirm" or "navigate")
 end
 draw();return Enum.ContextActionResult.Sink
end
CAS:BindActionAtPriority("SF1PauseKeys",input,false,4000,Enum.KeyCode.P,Enum.KeyCode.Up,Enum.KeyCode.Down,Enum.KeyCode.Left,Enum.KeyCode.Right,Enum.KeyCode.Return,Enum.KeyCode.KeypadEnter,Enum.KeyCode.Backspace,Enum.KeyCode.ButtonStart,Enum.KeyCode.DPadUp,Enum.KeyCode.DPadDown,Enum.KeyCode.DPadLeft,Enum.KeyCode.DPadRight,Enum.KeyCode.ButtonA,Enum.KeyCode.ButtonB)
change()
