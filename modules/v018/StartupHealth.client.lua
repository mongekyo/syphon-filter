-- Independent startup health display; hidden after successful initialization.
local Players=game:GetService("Players")
local LogService=game:GetService("LogService")
local player=Players.LocalPlayer
local errors={}
local conn=LogService.MessageOut:Connect(function(message,kind)
 if kind==Enum.MessageType.MessageError then
  errors[#errors+1]=string.sub(tostring(message),1,400)
  if #errors>5 then table.remove(errors,1) end
 end
end)
local gui=Instance.new("ScreenGui")
gui.Name="SF1StartupHealth";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=true;gui.DisplayOrder=1100
local label=Instance.new("TextLabel")
label.Position=UDim2.fromScale(.03,.06);label.Size=UDim2.new(.94,0,0,112)
label.BackgroundColor3=Color3.fromRGB(12,14,20);label.BackgroundTransparency=.1
label.TextColor3=Color3.fromRGB(230,230,230);label.Font=Enum.Font.Code;label.TextSize=14;label.TextWrapped=true
label.TextXAlignment=Enum.TextXAlignment.Left;label.TextYAlignment=Enum.TextYAlignment.Top
label.Parent=gui;gui.Parent=player:WaitForChild("PlayerGui")
local start=os.clock()
while gui.Parent do
 local pg=gui.Parent
 local map=workspace:FindFirstChild("SF1_TestMap")
 local hud=pg:FindFirstChild("SF1HUD")
 local render=player:GetAttribute("SF1RendererBuild")
 local actor=player:GetAttribute("SF1ActorRenderer")
 local custom=player.Character and player.Character:GetAttribute("SF1CustomVisual")
 local elapsed=os.clock()-start
 local retail=map and map:GetAttribute("RetailPreview")
 local ready=map and hud and player:GetAttribute("SF1ClientReady")==true and (not retail or (render and custom))
 gui.Enabled=not ready and elapsed>=10
 if gui.Enabled then
  local message="SF1 STARTUP 0.0.18 | "..math.floor(elapsed).."s\n"
  message=message.."Map: "..(map and "READY" or "WAITING").." | HUD: "..(hud and "READY" or "MISSING").." | Renderer: "..tostring(render or "NOT STARTED").." | Actor: "..tostring(actor or "WAITING")
  if #errors>0 then message=message.."\n"..errors[#errors] end
  label.Text=message
 end
 task.wait(.5)
end
conn:Disconnect()
