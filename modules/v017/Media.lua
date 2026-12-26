-- Retail cue routing: BEEPSX bank 5, sound 2/1/0/4.
-- Asset IDs must refer to authorized uploads; no synthetic replacement.
local SoundService=game:GetService("SoundService")
local ContentProvider=game:GetService("ContentProvider")
local M={}
local ids={}
local config=script.Parent:FindFirstChild("MediaIds")
if config then local ok,v=pcall(require,config);if ok and type(v)=="table" then ids=v end end
local folder=Instance.new("Folder");folder.Name="SF1Media";folder.Parent=SoundService
local sound=Instance.new("Sound");sound.Name="RetailMenuCue";sound.Parent=folder
local volumes={effects=100,music=100,voice=100}
local voices={}
for _,name in ipairs({"navigate","confirm","cancel","voice_preview"}) do
 local id=ids[name];if type(id)=="number" and id>0 and id%1==0 then id="rbxassetid://"..string.format("%.0f",id) end
 if type(id)=="string" and id:match("^rbxassetid://%d+$") then
  local s=Instance.new("Sound");s.SoundId=id;s.Name=name;s.Parent=folder;voices[name]=s
 end
end
task.spawn(function()
 local preload={};for _,v in pairs(voices) do preload[#preload+1]=v end
 if #preload>0 then pcall(function() ContentProvider:PreloadAsync(preload) end) end
end)
local active
function M.play(name)
 local cue=voices[name];if not cue then return false end
 if active then active:Stop() end
 cue.Volume=(name=="voice_preview" and volumes.voice or volumes.effects)/100
 cue.TimePosition=0;cue:Play();active=cue;return true
end
function M.volume(category,value)
 if volumes[category]==nil then return nil end
 if value~=nil then volumes[category]=math.clamp(value,0,100) end
 return volumes[category]
end
function M.available(name) return voices[name]~=nil end
return M
