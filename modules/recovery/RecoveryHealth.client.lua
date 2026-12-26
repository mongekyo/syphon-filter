-- Separate recovery monitor. Does not require any SF1 gameplay module.
local Players=game:GetService("Players")
local Log=game:GetService("LogService")
local p=Players.LocalPlayer
local entries,seen={},{}
local function record(message,kind)
 if kind~=Enum.MessageType.MessageError then return end
 local s=tostring(message)
 if s:find("Requested module experienced an error while loading",1,true) then return end
 if seen[s] then return end
 seen[s]=true;entries[#entries+1]=s:sub(1,600)
 if #entries>6 then table.remove(entries,2) end -- retain the first error
end
Log.MessageOut:Connect(record)
local ok,history=pcall(function() return Log:GetLogHistory() end)
if ok then for _,e in ipairs(history) do record(e.message,e.messageType) end end
local gui=Instance.new("ScreenGui");gui.Name="SF1Recovery";gui.ResetOnSpawn=false;gui.DisplayOrder=1100;gui.IgnoreGuiInset=false;gui.Enabled=false
local box=Instance.new("TextLabel");box.Position=UDim2.fromScale(.02,.16);box.Size=UDim2.fromScale(.96,.46)
box.BackgroundColor3=Color3.fromRGB(16,18,24);box.BackgroundTransparency=.06;box.TextColor3=Color3.new(1,1,1);box.TextXAlignment=Enum.TextXAlignment.Left;box.TextYAlignment=Enum.TextYAlignment.Top
box.Font=Enum.Font.Code;box.TextSize=15;box.TextWrapped=true;box.Parent=gui;gui.Parent=p:WaitForChild("PlayerGui")
local start=os.clock()
local function report()
 local hud=gui.Parent:FindFirstChild("SF1HUD")
 local actor=p.Character and p.Character:GetAttribute("SF1CustomVisual")
 local render=p:GetAttribute("SF1RendererBuild")
 local map=workspace:FindFirstChild("SF1_TestMap")
 local healthy=map and hud and render and actor
 gui.Enabled=not healthy and os.clock()-start>=12
 if gui.Enabled then
  box.Text="SF1 RECOVERY / v0.0.16 baseline\nMap: "..tostring(map~=nil).." | HUD: "..tostring(hud~=nil).." | Renderer: "..tostring(render).." | Actor: "..tostring(actor).."\nFIRST SPECIFIC CLIENT ERRORS:\n"..(#entries>0 and table.concat(entries,"\n") or "(None captured. Check Studio Client Output.)")
 end
end
while gui.Parent do report();task.wait(.5) end
