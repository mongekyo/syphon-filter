-- Local MENU.HOG TIM reader. Original disc images are not in GitHub.
local AssetService=game:GetService("AssetService")
local Encoding=game:GetService("EncodingService")
local A={}
local bank=script.Parent:FindFirstChild("MenuArt")
local index=bank and require(bank.Index) or {}
function A.available(mission,name)
 return index[tostring(mission)] and index[tostring(mission)][name]~=nil
end
function A.show(parent,mission,name,x,y,w,h)
 local key=index[tostring(mission)] and index[tostring(mission)][name]
 if not key then return nil end
 local mod=bank:FindFirstChild("A"..key);if not mod then return nil end
 local image
 local ok,result=pcall(function()
  local b=Encoding:Base64Decode(buffer.fromstring(require(mod)))
  assert(buffer.readu32(b,0)==16,"TIM signature")
  local mode=buffer.readu32(b,4);assert(mode==8 or mode==9,"TIM mode")
  local paletteSize=buffer.readu32(b,8);local pos=8+paletteSize
  local words,height=buffer.readu16(b,pos+8),buffer.readu16(b,pos+10)
  local width=words*(mode==8 and 4 or 2);assert(width<=512 and height<=512 and width>0 and height>0)
  local out=buffer.create(width*height*4);local start=pos+12
  for i=0,width*height-1 do
   local value=buffer.readu8(b,start+math.floor(i/(mode==8 and 2 or 1)))
   if mode==8 then value=math.floor(value/(i%2==0 and 1 or 16))%16 end
   local rgb=buffer.readu16(b,20+value*2);local off=i*4
   buffer.writeu8(out,off,math.floor((rgb%32)*255/31))
   buffer.writeu8(out,off+1,math.floor((math.floor(rgb/32)%32)*255/31))
   buffer.writeu8(out,off+2,math.floor((math.floor(rgb/1024)%32)*255/31))
   buffer.writeu8(out,off+3,rgb==0 and 0 or 255)
  end
  image=assert(AssetService:CreateEditableImage({Size=Vector2.new(width,height)}),"menu image budget")
  image:WritePixelsBuffer(Vector2.zero,Vector2.new(width,height),out)
  local scale=math.min(w/width,h/height)
  local dw,dh=math.floor(width*scale+.5),math.floor(height*scale+.5)
  local label=Instance.new("ImageLabel");label.BackgroundTransparency=1;label.BorderSizePixel=0
  label.Position=UDim2.fromOffset(x+(w-dw)/2,y+(h-dh)/2);label.Size=UDim2.fromOffset(dw,dh)
  label.ResampleMode=Enum.ResamplerMode.Pixelated;label.ImageContent=Content.fromObject(image);label.Parent=parent
  label.Destroying:Connect(function() if image then image:Destroy();image=nil end end)
  return {label=label,width=width,height=height,scale=scale,drawWidth=dw,drawHeight=dh}
 end)
 if not ok then if image then image:Destroy() end;warn("[SF1 MENU]",result);return nil end
 return result
end
return A
