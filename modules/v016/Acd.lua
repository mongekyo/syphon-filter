-- MENU.OVL / SyphonFilterPC ACD geometry adapter.
-- Geometry and palette derived from MIT-licensed SF PC port, see THIRD_PARTY.md.
local Data=require(script.Parent.HudPixels)
local A={}
A.normal=Color3.fromRGB(110,130,200);A.selected=Color3.fromRGB(180,180,240)
A.muted=Color3.fromRGB(60,90,60);A.complete=Color3.fromRGB(140,240,140)
A.failed=Color3.fromRGB(240,140,140);A.warning=Color3.fromRGB(240,92,92)
local outline=Color3.fromRGB(90,100,180);local grid=Color3.fromRGB(35,30,70);local strip=Color3.fromRGB(30,35,80)
function A.rect(parent,x,y,w,h,c)
 local f=Instance.new("Frame");f.BorderSizePixel=0;f.Position=UDim2.fromOffset(x,y);f.Size=UDim2.fromOffset(w,h);f.BackgroundColor3=c or Color3.new();f.BackgroundTransparency=c and 0 or 1;f.Parent=parent;return f
end
function A.line(parent,x,y,u,v,c)
 local dx,dy=u-x,v-y;local f=A.rect(parent,(x+u)/2,(y+v)/2,math.max(1,math.sqrt(dx*dx+dy*dy)),1,c);f.AnchorPoint=Vector2.new(.5,.5);f.Rotation=math.deg(math.atan2(dy,dx));return f
end
function A.box(parent,x,y,w,h,c)
 A.line(parent,x,y,x+w,y,c);A.line(parent,x+w,y,x+w,y+h,c);A.line(parent,x+w,y+h,x,y+h,c);A.line(parent,x,y+h,x,y,c)
end
local sections={{231,30,227,34},{220,19,217,24},{29,19,42,24},{17,31,35,31},{17,84,35,96},{29,96,44,105},{29,165,44,175},{17,177,44,183},{17,204,44,203},{27,214,50,209},{134,214,137,209},{143,223,154,209},{217,223,219,209},{233,207,227,201},{233,142,227,140},{233,108,227,110},{233,40,227,34},{239,34,231,30},{307,34,301,30},{322,34,309,22},{344,34,343,22},{349,39,355,34},{349,75,355,71},{349,83,367,83},{349,108,367,116},{341,116,355,128},{313,116,311,128},{303,116,303,120},{258,116,255,120},{241,116,241,134},{233,108,233,142}}
local horizontal={{36,31,223,31},{36,41,226,41},{36,51,226,51},{36,61,226,61},{36,71,226,71},{36,81,226,81},{36,91,226,91},{41,101,226,101},{45,111,226,111},{45,121,226,121},{45,131,226,131},{45,141,226,141},{45,151,226,151},{45,161,226,161},{45,171,226,171},{45,181,226,181},{45,191,226,191},{45,201,226,201},{235,110,346,110},{234,100,348,100},{234,90,348,90},{234,80,348,80},{234,70,348,70},{234,60,348,60},{234,50,348,50},{235,40,348,40}}
local vertical={{41,100,41,26},{53,208,53,25},{65,208,65,25},{77,208,77,25},{89,208,89,25},{101,208,101,25},{113,208,113,25},{125,208,125,25},{137,208,137,25},{149,208,149,25},{161,208,161,25},{173,208,173,25},{185,208,185,25},{197,208,197,25},{209,208,209,25},{221,206,221,29},{233,110,233,38},{245,115,245,35},{260,115,260,35},{272,115,272,35},{284,115,284,35},{296,115,296,35},{308,115,308,35},{320,115,320,35},{332,115,332,35},{344,111,344,36}}
local finish={{307,124,251,124},{227,26,305,26},{138,218,23,218},{23,210,23,218},{23,171,23,90}}
local function poly(parent,pts)
 local lo,hi=240,0;for _,p in ipairs(pts) do lo=math.min(lo,p[2]);hi=math.max(hi,p[2]) end
 for y=math.floor(lo),math.ceil(hi)-1 do
  local xs={};local py=y+.5
  for i,p in ipairs(pts) do local q=pts[i%#pts+1]
   if (p[2]<=py and q[2]>py) or (q[2]<=py and p[2]>py) then xs[#xs+1]=p[1]+(q[1]-p[1])*(py-p[2])/(q[2]-p[2]) end
  end
  table.sort(xs)
  for i=1,#xs-1,2 do A.rect(parent,xs[i],y,xs[i+1]-xs[i],1,strip) end
 end
end
function A.frame(parent)
 local bands,lines={},{}
 for i=1,30 do
  local a,b=sections[i],sections[i+1];local f=A.rect(parent,0,0,384,240);f.Visible=false
  poly(f,{{a[1],a[2]},{a[3],a[4]},{b[3],b[4]},{b[1],b[2]}})
  if i~=15 then A.line(f,a[1],a[2],b[1],b[2],outline) end
  if i~=17 then A.line(f,a[3],a[4],b[3],b[4],outline) end
  bands[i]=f
 end
 for i=1,26 do local f=A.rect(parent,0,0,384,240);f.Visible=false
  for _,r in ipairs({horizontal[i],vertical[i]}) do A.line(f,r[1],r[2],r[3],r[4],grid) end;lines[i]=f
 end
 local last=A.rect(parent,0,0,384,240);for _,r in ipairs(finish) do A.line(last,r[1],r[2],r[3],r[4],outline) end;last.Visible=false
 return function(t)
  for i,f in ipairs(bands) do f.Visible=i<=math.floor(30*t/12) end
  for i,f in ipairs(lines) do f.Visible=i<=math.floor(26*t/12) end
  last.Visible=t>=12
 end
end
local function glyph(c) return Data.glyphs[c] or Data.glyphs["?"] end
function A.width(s)
 local n=0;for i=1,#s do local c=s:sub(i,i);local g=glyph(c);n=n+(c==" " and 4 or g and g.advance or 4) end;return n
end
function A.text(parent,s,x,y,w,c,center)
 s=tostring(s or "");local width=A.width(s);local dx=center and math.max(0,(w-width)/2) or 0
 local f=A.rect(parent,x,y,w,8);f.ClipsDescendants=true
 for i=1,#s do local ch=s:sub(i,i);local g=glyph(ch)
  if ch==" " then dx+=4 elseif g then
   for _,r in ipairs(g.runs) do local bright=math.max(r[4],r[5],r[6])/255;A.rect(f,dx+r[1],r[2],r[3],1,Color3.new(c.R*bright,c.G*bright,c.B*bright)) end;dx+=g.advance
  end
  if dx>=w then break end
 end
 return f
end
function A.wrap(s,w)
 local out={}
 for raw in (tostring(s or "").."\n"):gmatch("(.-)\n") do
  local line=""
  for word in raw:gmatch("%S+") do
   if line~="" and A.width(line.." "..word)>w then out[#out+1]=line;line="" end
   if line=="" then
    while A.width(word)>w and #word>1 do local n=1;while n<#word and A.width(word:sub(1,n+1))<=w do n+=1 end;out[#out+1]=word:sub(1,n);word=word:sub(n+1) end
    line=word
   else line=line.." "..word end
  end
  out[#out+1]=line
 end
 return out
end
function A.paragraph(parent,s,x,y,w,h,c,offset)
 local lines=A.wrap(s,w);local first=offset or 1;local count=math.floor(h/10)
 for i=first,math.min(#lines,first+count-1) do A.text(parent,lines[i],x,y+(i-first)*10,w,c,false) end
 return #lines,count
end
return A
