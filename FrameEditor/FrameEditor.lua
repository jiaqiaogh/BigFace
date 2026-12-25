local E = CreateFrame("Frame","FrameEditorWindow",UIParent)
E:SetWidth(540); E:SetHeight(761); E:SetPoint("CENTER",UIParent,"CENTER",0,0)
E:SetFrameStrata("DIALOG"); E:EnableMouse(1); E:SetMovable(1)
E:RegisterForDrag("LeftButton")
E:SetScript("OnDragStart",function() E:StartMoving() end)
E:SetScript("OnDragStop",function() E:StopMovingOrSizing() end)
E:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",edgeFile="Interface\\DialogFrame\\UI-DialogBox-Border",tile=true,tileSize=32,edgeSize=32,insets={left=8,right=8,top=8,bottom=8}})
local function label(x,y,s)
 local f=E:CreateFontString(nil,"OVERLAY","GameFontNormal")
 f:SetPoint("TOPLEFT",E,"TOPLEFT",x,y); f:SetText(s); return f
end
local function button(name,x,y,w,h,s,fn)
 local b=CreateFrame("Button","FrameEditor"..name,E,"UIPanelButtonTemplate")
 b:SetWidth(w); b:SetHeight(h); b:SetPoint("TOPLEFT",E,"TOPLEFT",x,y)
 b:SetText(s); b:SetScript("OnClick",fn); return b
end
local function edit(name,x,y,w,h,plain)
 local template
 if not plain then template="InputBoxTemplate" end
 local b=CreateFrame("EditBox","FrameEditor"..name,E,template)
 b:SetWidth(w); b:SetHeight(h); b:SetPoint("TOPLEFT",E,"TOPLEFT",x,y)
 b:SetAutoFocus(false); b:SetFontObject(ChatFontNormal)
 b:SetScript("OnEscapePressed",function() this:ClearFocus() end)
 return b
end
label(20,-18,"框体调试器  |  0.1 步进")
local close=CreateFrame("Button","FrameEditorClose",E,"UIPanelCloseButton")
close:SetPoint("TOPRIGHT",E,"TOPRIGHT",-5,-5)
close:SetScript("OnClick",function() E:Hide() end)
local input=edit("Input",22,-47,260,28)
input:SetMaxLetters(0)
local info=label(20,-84,"输入控件名称后读取")
info:SetWidth(500); info:SetJustifyH("LEFT")
local output=edit("Output",22,-601,495,130,true)
output:SetMultiLine(true); output:SetMaxLetters(0)
local anchors={}
local anchorLabels={"自身锚点","相对控件","相对锚点"}
local anchorX={22,142,397}
local anchorWidth={110,245,118}
for i=1,3 do
 label(anchorX[i],-319,anchorLabels[i])
 anchors[i]=edit("AnchorField"..i,anchorX[i],-338,anchorWidth[i],26)
end
local fields={}
local fieldLabels={"X","Y","X %","Y %"}
for i=1,4 do
 local x=22+(i-1)*125
 label(x,-375,fieldLabels[i])
 fields[i]=edit("Coordinate"..i,x,-394,110,26)
end
local dimensions={}
for i=1,2 do
 local x=22+(i-1)*250
 label(x,-431,i==1 and "宽度 (Width)" or "高度 (Height)")
 dimensions[i]=edit("Dimension"..i,x,-450,235,26)
end
local target,index,mode=nil,1,"位置"
local originals,changed={},{}
local held,elapsed=nil,0
local function name(o)
 if not o then return "nil" end
 return o:GetName() or ("<匿名 "..o:GetObjectType()..">")
end
local function points(o)
 local p={}
 for i=1,o:GetNumPoints() do
  local a,b,c,x,y=o:GetPoint(i)
  p[i]={a,b,c,x or 0,y or 0}
 end
 return p
end
local function snapshot(o)
 return {p=points(o),w=o:GetWidth(),h=o:GetHeight()}
end
local function restore(o,p)
 o:ClearAllPoints()
 for i=1,table.getn(p) do local a=p[i]; o:SetPoint(a[1],a[2],a[3],a[4],a[5]) end
end
local function number(n) return string.format("%.2f",n) end
local function describe(p)
 return p[1]..", "..name(p[2])..", "..tostring(p[3])..", "..number(p[4])..", "..number(p[5])
end
local function scale(o,method)
 local k=o
 while k do
  if k[method] then return k[method](k) end
  k=k:GetParent()
 end
 return 1
end
local function pct(v,d)
 if not v or not d or d==0 then return "N/A" end
 return number(v/d*100).."%"
end
local function coordinateFactor(o,p,axis)
 local ref=p[2] or o:GetParent()
 if type(ref)=="string" then ref=getglobal(ref) end
 if not ref then return nil end
 local dimension=axis==1 and ref:GetWidth() or ref:GetHeight()
 local es=scale(o,"GetEffectiveScale")
 if not dimension or dimension<=0 or es<=0 then return nil end
 local factor=dimension*scale(ref,"GetEffectiveScale")/es
 if factor<=0 then return nil end
 return factor
end
local function details(o,p)
 local parent=o:GetParent()
 local ref=p and p[2] or parent
 if type(ref)=="string" then ref=getglobal(ref) end
 local es=scale(o,"GetEffectiveScale")
 local lines={}
 local resolutions=GetScreenResolutions and {GetScreenResolutions()} or {}
 local resolution=GetCurrentResolution and resolutions[GetCurrentResolution() or 0]
 table.insert(lines,"分辨率: "..(resolution or "未知").."  UI: "..number(UIParent:GetWidth()).." x "..number(UIParent:GetHeight()))
 table.insert(lines,"Scale: "..number(scale(o,"GetScale")).."  EffectiveScale: "..number(es))
 if ref and p then
  local rw,rh=ref:GetWidth(),ref:GetHeight()
  local rs=scale(ref,"GetEffectiveScale")
  table.insert(lines,"相对框体: "..name(ref).."  "..number(rw).." x "..number(rh))
  table.insert(lines,"锚点偏移比例 X: "..pct(p[4]*es,rw*rs).."  Y: "..pct(p[5]*es,rh*rs))
 end
 local l,r,t,b=o:GetLeft(),o:GetRight(),o:GetTop(),o:GetBottom()
 if l and r and t and b then
  table.insert(lines,"逻辑边界 L/R/T/B: "..number(l).."/"..number(r).."/"..number(t).."/"..number(b))
  if parent then
   local ps=scale(parent,"GetEffectiveScale")
   local pl,pt=parent:GetLeft(),parent:GetTop()
   if pl and pt then
    table.insert(lines,"父级位置(左上起) X: "..pct(l*es-pl*ps,parent:GetWidth()*ps).."  Y: "..pct(pt*ps-t*es,parent:GetHeight()*ps))
   end
  end
 end
 return table.concat(lines,"\n")
end
local refreshingDimensions=false
local function refresh(activeDimension)
 if not target then return end
 info:SetText("")
 output:SetText("")
 local p=points(target); local n=table.getn(p)
 index=math.max(1,math.min(index,n))
 local current=p[index]
 anchors[1]:SetText(current and current[1] or "")
 anchors[2]:SetText(current and name(current[2]) or "")
 anchors[3]:SetText(current and current[3] or "")
 for i=1,4 do
  local value=""
  if current then
   local axis=math.mod(i-1,2)+1
   local v=current[axis+3]
   if i<=2 then value=number(v)
   else
    local factor=coordinateFactor(target,current,axis)
    if factor then value=number(v/factor*100) else value="N/A" end
   end
  end
  fields[i]:SetText(value)
 end
 refreshingDimensions=true
 if activeDimension~=1 then dimensions[1]:SetText(number(target:GetWidth())) end
 if activeDimension~=2 then dimensions[2]:SetText(number(target:GetHeight())) end
 refreshingDimensions=false
 local parent=target:GetParent()
 local hierarchy=name(target); local k=parent; local depth=0
 while k and depth<12 do hierarchy=name(k).." > "..hierarchy; k=k:GetParent(); depth=depth+1 end
 local layer=""
 if target.GetFrameStrata then layer=target:GetFrameStrata().." / "..target:GetFrameLevel()
 elseif target.GetDrawLayer then layer=target:GetDrawLayer() end
 info:SetText(name(target).."  ["..target:GetObjectType().."]\n父级: "..name(parent).."  层级: "..layer.."\n锚点 "..index.."/"..n..": "..(p[index] and describe(p[index]) or "无").."\n宽: "..number(target:GetWidth()).."  高: "..number(target:GetHeight()).."\n"..hierarchy.."\n"..details(target,p[index]))
 local lines={}
 if changed[target] then
  local o=target
  local old=originals[o]; local now=points(o)
  table.insert(lines,name(o))
  for i=1,table.getn(old.p) do table.insert(lines,"原 SetPoint: "..describe(old.p[i])) end
  for i=1,table.getn(now) do table.insert(lines,"现 SetPoint: "..describe(now[i])) end
  table.insert(lines,"尺寸: "..number(old.w)..","..number(old.h).." -> "..number(o:GetWidth())..","..number(o:GetHeight()))
 end
 if table.getn(lines)==0 then
  for i=1,n do table.insert(lines,"SetPoint: "..describe(p[i])) end
 end
 table.insert(lines,"当前控件: "..name(target))
 table.insert(lines,details(target,p[index]))
 output:SetText(table.concat(lines,"\n"))
end
local validAnchor={TOPLEFT=true,TOP=true,TOPRIGHT=true,LEFT=true,CENTER=true,RIGHT=true,BOTTOMLEFT=true,BOTTOM=true,BOTTOMRIGHT=true}
for i=1,3 do
 anchors[i]:SetScript("OnEnterPressed",function()
  held=nil
  this:ClearFocus()
  if not target then return end
  local p=points(target)
  local current=p[index]
  if not current then refresh(); return end
  local first=string.upper(string.gsub(anchors[1]:GetText(),"%s+",""))
  local last=string.upper(string.gsub(anchors[3]:GetText(),"%s+",""))
  local relativeName=string.gsub(anchors[2]:GetText(),"^%s*(.-)%s*$","%1")
  local relative
  if relativeName==name(current[2]) then relative=current[2]
  else relative=getglobal(relativeName) end
  if not validAnchor[first] or not validAnchor[last] or not relative or relative==target or not relative.GetWidth or not relative.GetLeft then refresh(); return end
  local k=relative
  while k do
   if k==target then refresh(); return end
   k=k:GetParent()
  end
  for j=1,table.getn(p) do
   if j~=index and p[j][1]==first then refresh(); return end
  end
  local previous=points(target)
  current[1],current[2],current[3]=first,relative,last
  local ok=pcall(restore,target,p)
  if not ok then
   restore(target,previous)
   refresh()
   return
  end
  changed[target]=true
  refresh()
 end)
 anchors[i]:SetScript("OnEscapePressed",function() this:ClearFocus(); refresh() end)
end
for i=1,4 do
 local fieldIndex=i
 fields[i]:SetScript("OnEnterPressed",function()
  held=nil
  local raw=string.gsub(this:GetText(),"%%","")
  local v=tonumber(raw)
  this:ClearFocus()
  if not target then return end
  local p=points(target)
  local current=p[index]
  if not current or not v or v~=v or math.abs(v)>1000000 then refresh(); return end
  local axis=math.mod(fieldIndex-1,2)+1
  if fieldIndex>2 then
   local factor=coordinateFactor(target,current,axis)
   if not factor then refresh(); return end
   v=v*factor/100
  end
  local delta=v-current[axis+3]
  for j=1,table.getn(p) do p[j][axis+3]=p[j][axis+3]+delta end
  restore(target,p)
  changed[target]=true
  refresh()
 end)
 fields[i]:SetScript("OnEscapePressed",function() this:ClearFocus(); refresh() end)
end
local function anchorFraction(point,axis)
 if axis==1 then
  if string.find(point,"LEFT",1,true) then return 0 end
  if string.find(point,"RIGHT",1,true) then return 1 end
 else
  if string.find(point,"BOTTOM",1,true) then return 0 end
  if string.find(point,"TOP",1,true) then return 1 end
 end
 return 0.5
end
local function resizeDimension(axis,v)
 if not target or not v or v~=v or v<=0 or v>1000000 then return false end
 local setter=axis==1 and target.SetWidth or target.SetHeight
 if not setter then return false end
 local old=axis==1 and target:GetWidth() or target:GetHeight()
 local p=points(target)
 local fixed=p[index] or p[1]
 local delta=v-old
 if delta==0 then return true end
 if fixed then
  local origin=anchorFraction(fixed[1],axis)
  local adjusted=false
  for j=1,table.getn(p) do
   local shift=(anchorFraction(p[j][1],axis)-origin)*delta
   if shift~=0 then
    p[j][axis+3]=p[j][axis+3]+shift
    adjusted=true
   end
  end
  if adjusted then restore(target,p) end
 end
 setter(target,v)
 changed[target]=true
 return true
end
for i=1,2 do
 local axis=i
 dimensions[i]:SetScript("OnEnterPressed",function()
  held=nil
  resizeDimension(axis,tonumber(this:GetText()))
  this:ClearFocus()
  refresh()
 end)
 dimensions[i]:SetScript("OnEditFocusLost",function() if not refreshingDimensions then refresh() end end)
 dimensions[i]:SetScript("OnEscapePressed",function() this:ClearFocus(); refresh() end)
end
local function selectObject(o)
 held=nil
 target=nil
 index=1
 info:SetText("")
 output:ClearFocus()
 output:SetText("")
 for _,group in ipairs({anchors,fields,dimensions}) do
  for _,field in ipairs(group) do
   field:ClearFocus()
   field:SetText("")
  end
 end
 if not o or not o.GetNumPoints or not o.SetPoint or not o.GetWidth then info:SetText("未找到可调整的控件"); return end
 if o==E or o==UIParent then info:SetText("不调整调试器或 UIParent"); return end
 local k=o
 while k do if k==E then info:SetText("不能调整调试器自身"); return end; k=k:GetParent() end
 target=o; index=1
 if not originals[o] then originals[o]=snapshot(o) end
 input:SetText("")
 input:SetText(o:GetName() or "")
 if input.SetCursorPosition then input:SetCursorPosition(0) end
 refresh()
end
local function lookup()
 input:ClearFocus()
 selectObject(getglobal(input:GetText()))
end
input:SetScript("OnEnterPressed",lookup)
input:SetScript("OnEditFocusGained",function() this:HighlightText() end)
button("Read",290,-47,90,28,"读取",lookup)
local picker=CreateFrame("Frame","FrameEditorPicker",UIParent)
picker:SetAllPoints(UIParent)
picker:SetFrameStrata("TOOLTIP")
picker:SetFrameLevel(100)
picker:EnableMouse(1)
picker:EnableKeyboard(1)
picker:Hide()
local hint=picker:CreateFontString(nil,"OVERLAY","GameFontNormal")
hint:SetPoint("TOP",UIParent,"TOP",0,-40)
local outline=CreateFrame("Frame",nil,picker)
outline:SetBackdrop({edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=12})
outline:SetBackdropBorderColor(0,1,0,1)
outline:Hide()
local strata={BACKGROUND=1,LOW=2,MEDIUM=3,HIGH=4,DIALOG=5,FULLSCREEN=6,FULLSCREEN_DIALOG=7,TOOLTIP=8}
local layers={BACKGROUND=1,BORDER=2,ARTWORK=3,OVERLAY=4,HIGHLIGHT=5}
local precise=false
local candidates={}
local choice=1
local function pickAtCursor()
 local cx,cy=GetCursorPosition()
 local best,rank,area
 local hits={}
 local function consider(o,f,layer)
  if not o.GetName or (not precise and not o:GetName()) or not o.GetNumPoints or not o.SetPoint or not o.GetWidth or not o.GetLeft then return end
  if type(o.IsVisible)=="function" and not o:IsVisible() then return end
  if type(o.IsVisible)~="function" and type(o.IsShown)=="function" and not o:IsShown() then return end
  if o.GetAlpha and o:GetAlpha()==0 then return end
  local l,r,t,b=o:GetLeft(),o:GetRight(),o:GetTop(),o:GetBottom()
  if not l or not r or not t or not b then return end
  local s=scale(o,"GetEffectiveScale")
  if s<=0 then return end
  if cx<l*s or cx>r*s or cy<b*s or cy>t*s then return end
  local z=(strata[f:GetFrameStrata()] or 0)*1000000+f:GetFrameLevel()*10+layer
  local size=(r-l)*(t-b)*s*s
  table.insert(hits,{o=o,z=z,size=size})
  if not rank or z>rank or (z==rank and size<area) then best,rank,area=o,z,size end
 end
 local f=EnumerateFrames()
 while f do
  if f~=UIParent and f~=WorldFrame and type(f.IsVisible)=="function" and f:IsVisible() then
   local p=f
   local excluded=false
   while p do
    if p==E or p==picker then excluded=true; break end
    p=p:GetParent()
   end
   if not excluded then
    consider(f,f,0)
    if f.GetRegions then
     for _,o in ipairs({f:GetRegions()}) do
      consider(o,f,o.GetDrawLayer and (layers[o:GetDrawLayer()] or 1) or 1)
     end
    end
   end
  end
  f=EnumerateFrames(f)
 end
 if precise then
  table.sort(hits,function(a,b) if a.z==b.z then return a.size<b.size end return a.z>b.z end)
  candidates=hits
  if choice>table.getn(hits) then choice=1 end
  return hits[choice] and hits[choice].o
 end
 return best
end
local function stopPicking()
 picker:Hide()
 outline:Hide()
 precise=false
 choice=1
end
local delay=0
picker:SetScript("OnUpdate",function()
 delay=delay+arg1
 if delay<0.05 then return end
 delay=0
 local o=pickAtCursor()
 if o then
  hint:SetText("获取指针控件: "..name(o).."  |  ESC 取消")
  outline:ClearAllPoints()
  outline:SetPoint("TOPLEFT",o,"TOPLEFT",-2,2)
  outline:SetPoint("BOTTOMRIGHT",o,"BOTTOMRIGHT",2,-2)
  outline:Show()
 else
  hint:SetText("等待获取指针控件：点击控件，ESC 取消")
  outline:Hide()
 end
end)
picker:SetScript("OnKeyDown",function() if arg1=="ESCAPE" then stopPicking() end end)
picker:SetScript("OnMouseUp",function()
 if arg1=="RightButton" then stopPicking(); return end
 if arg1~="LeftButton" then return end
 local o=pickAtCursor()
 if o then stopPicking(); selectObject(o) end
end)
button("Pick",385,-47,130,28,"获取指针控件",function()
 input:ClearFocus()
 held=nil
 delay=0
 precise=false; outline:SetBackdropBorderColor(0,1,0,1)
 hint:SetText("等待获取指针控件：点击控件，ESC 取消")
 picker:Show()
end)
picker:EnableMouseWheel(1)
picker:SetScript("OnMouseWheel",function()
 if precise and table.getn(candidates)>0 then choice=math.mod(choice-1+(arg1>0 and 1 or table.getn(candidates)-1),table.getn(candidates))+1 end
end)
button("Precise",190,-580,125,22,"精确拾取",function()
 input:ClearFocus(); held=nil; precise=true; choice=1; delay=0
 outline:SetBackdropBorderColor(1,0,0,1); picker:Show()
end)
button("Macro",325,-580,190,22,"宏获取",function()
 input:ClearFocus(); held=nil
 ChatFrame_OpenChat("/run DEFAULT_CHAT_FRAME:AddMessage(GetMouseFocus():GetName())")
end)
button("Parent",20,-485,85,26,"父级",function() if target then selectObject(target:GetParent()) end end)
local children={}
local childIndex=0
button("Child",110,-485,85,26,"子级",function()
 if not target then return end
 local list={}
 if target.GetChildren then for _,v in ipairs({target:GetChildren()}) do table.insert(list,v) end end
 if target.GetRegions then for _,v in ipairs({target:GetRegions()}) do table.insert(list,v) end end
 if list[1] then children=list; childIndex=1; selectObject(list[1]) end
end)
button("Sibling",200,-485,85,26,"下一子级",function()
 if table.getn(children)>0 then childIndex=math.mod(childIndex,table.getn(children))+1; selectObject(children[childIndex]) end
end)
button("Anchor",290,-485,100,26,"下一锚点",function()
 if target and target:GetNumPoints()>0 then index=math.mod(index,target:GetNumPoints())+1; refresh() end
end)
local modeButton
modeButton=button("Mode",395,-485,120,26,"位置模式",function()
 if mode=="位置" then mode="尺寸" else mode="位置" end
 modeButton:SetText(mode.."模式")
end)
local function move(dx,dy)
 if not target then return end
 if mode=="位置" then
  local p=points(target); if not p[index] then return end
  for j=1,table.getn(p) do
   p[j][4]=p[j][4]+dx*0.1; p[j][5]=p[j][5]+dy*0.1
  end
  restore(target,p)
 else
  if dx~=0 then resizeDimension(1,math.max(0.1,target:GetWidth()+dx*0.1)) end
  if dy~=0 then resizeDimension(2,math.max(0.1,target:GetHeight()+dy*0.1)) end
 end
 changed[target]=true; refresh()
end
local function arrow(id,x,y,s,dx,dy)
 local b=button(id,x,y,45,30,s,nil)
 b:SetScript("OnMouseDown",function()
  if arg1~="LeftButton" then return end
  move(dx,dy); held={dx,dy}; elapsed=-0.30
 end)
 b:SetScript("OnMouseUp",function() held=nil end)
 b:SetScript("OnLeave",function() held=nil end)
 b:SetScript("OnHide",function() held=nil end)
end
arrow("Up",70,-516,"↑",0,1)
arrow("Left",20,-548,"←",-1,0)
arrow("Down",70,-548,"↓",0,-1)
arrow("Right",120,-548,"→",1,0)
button("Reset",190,-525,125,26,"恢复原值",function()
 if not target then return end
 local old=originals[target]; restore(target,old.p); target:SetWidth(old.w); target:SetHeight(old.h)
 changed[target]=nil; refresh()
end)
button("Copy",325,-525,190,26,"选中记录 (Ctrl+C)",function() output:SetFocus(); output:HighlightText() end)
label(190,-559,"按住方向键持续调整，松开停止")
E:SetScript("OnUpdate",function()
 if not held then return end
 elapsed=elapsed+arg1
 while elapsed>=0.05 and held do elapsed=elapsed-0.05; move(held[1],held[2]) end
end)
E:SetScript("OnHide",function() held=nil; stopPicking() end)
E:Hide()
local function toggle() if E:IsShown() then E:Hide() else E:Show(); refresh() end end
local init=CreateFrame("Frame")
init:RegisterEvent("PLAYER_LOGIN")
init:SetScript("OnEvent",function()
 FrameEditorDB=FrameEditorDB or {}
 local texture="Interface\\Icons\\INV_Misc_Spyglass_03"
 local icon=LittleFeature_CreateMapButton("FrameEditor",texture,"框体调试器")
 LittleFeature_EnableMapPosition(icon,FrameEditorDB,225)
 icon:SetScript("OnClick",toggle)
end)
