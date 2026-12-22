local E = CreateFrame("Frame","FrameEditorWindow",UIParent)
E:SetWidth(540); E:SetHeight(460); E:SetPoint("CENTER",UIParent,"CENTER",0,0)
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
local function edit(name,x,y,w,h)
 local b=CreateFrame("EditBox","FrameEditor"..name,E,"InputBoxTemplate")
 b:SetWidth(w); b:SetHeight(h); b:SetPoint("TOPLEFT",E,"TOPLEFT",x,y)
 b:SetAutoFocus(false); b:SetFontObject(ChatFontNormal)
 b:SetScript("OnEscapePressed",function() this:ClearFocus() end)
 return b
end
label(20,-18,"框体调试器  |  0.1 步进")
local close=CreateFrame("Button","FrameEditorClose",E,"UIPanelCloseButton")
close:SetPoint("TOPRIGHT",E,"TOPRIGHT",-5,-5)
close:SetScript("OnClick",function() E:Hide() end)
local input=edit("Input",22,-47,380,28)
local info=label(20,-84,"输入控件名称后读取")
info:SetWidth(500); info:SetJustifyH("LEFT")
local output=edit("Output",22,-300,495,130)
output:SetMultiLine(true); output:SetMaxLetters(0)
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
local function number(n) return string.format("%.10g",n) end
local function describe(p)
 return p[1]..", "..name(p[2])..", "..tostring(p[3])..", "..number(p[4])..", "..number(p[5])
end
local function refresh()
 if not target then return end
 local p=points(target); local n=table.getn(p)
 index=math.max(1,math.min(index,n))
 local parent=target:GetParent()
 local hierarchy=name(target); local k=parent; local depth=0
 while k and depth<12 do hierarchy=name(k).." > "..hierarchy; k=k:GetParent(); depth=depth+1 end
 local layer=""
 if target.GetFrameStrata then layer=target:GetFrameStrata().." / "..target:GetFrameLevel()
 elseif target.GetDrawLayer then layer=target:GetDrawLayer() end
 info:SetText(name(target).."  ["..target:GetObjectType().."]\n父级: "..name(parent).."  层级: "..layer.."\n锚点 "..index.."/"..n..": "..(p[index] and describe(p[index]) or "无").."\n宽: "..number(target:GetWidth()).."  高: "..number(target:GetHeight()).."\n"..hierarchy)
 local lines={}
 for o,_ in pairs(changed) do
  local old=originals[o]; local now=points(o)
  table.insert(lines,name(o))
  for i=1,table.getn(old.p) do table.insert(lines,"原 SetPoint: "..describe(old.p[i])) end
  for i=1,table.getn(now) do table.insert(lines,"现 SetPoint: "..describe(now[i])) end
  table.insert(lines,"尺寸: "..number(old.w)..","..number(old.h).." -> "..number(o:GetWidth())..","..number(o:GetHeight()))
 end
 if table.getn(lines)==0 then
  for i=1,n do table.insert(lines,"SetPoint: "..describe(p[i])) end
 end
 output:SetText(table.concat(lines,"\n"))
end
local function selectObject(o)
 held=nil
 if not o or not o.GetNumPoints or not o.SetPoint or not o.GetWidth then info:SetText("未找到可调整的控件"); return end
 if o==E or o==UIParent then info:SetText("不调整调试器或 UIParent"); return end
 local k=o
 while k do if k==E then info:SetText("不能调整调试器自身"); return end; k=k:GetParent() end
 target=o; index=1
 if not originals[o] then originals[o]=snapshot(o) end
 input:SetText(o:GetName() or "")
 refresh()
end
local function lookup()
 input:ClearFocus()
 selectObject(getglobal(input:GetText()))
end
input:SetScript("OnEnterPressed",lookup)
button("Read",410,-47,105,28,"读取",lookup)
button("Parent",20,-184,85,26,"父级",function() if target then selectObject(target:GetParent()) end end)
local children={}
local childIndex=0
button("Child",110,-184,85,26,"子级",function()
 if not target then return end
 local list={}
 if target.GetChildren then for _,v in ipairs({target:GetChildren()}) do table.insert(list,v) end end
 if target.GetRegions then for _,v in ipairs({target:GetRegions()}) do table.insert(list,v) end end
 if list[1] then children=list; childIndex=1; selectObject(list[1]) end
end)
button("Sibling",200,-184,85,26,"下一子级",function()
 if table.getn(children)>0 then childIndex=math.mod(childIndex,table.getn(children))+1; selectObject(children[childIndex]) end
end)
button("Anchor",290,-184,100,26,"下一锚点",function()
 if target and target:GetNumPoints()>0 then index=math.mod(index,target:GetNumPoints())+1; refresh() end
end)
local modeButton
modeButton=button("Mode",395,-184,120,26,"位置模式",function()
 if mode=="位置" then mode="尺寸" else mode="位置" end
 modeButton:SetText(mode.."模式")
end)
local function move(dx,dy)
 if not target then return end
 if mode=="位置" then
  local p=points(target); if not p[index] then return end
  p[index][4]=p[index][4]+dx*0.1; p[index][5]=p[index][5]+dy*0.1
  restore(target,p)
 else
  target:SetWidth(math.max(0.1,target:GetWidth()+dx*0.1))
  target:SetHeight(math.max(0.1,target:GetHeight()+dy*0.1))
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
arrow("Up",70,-215,"↑",0,1)
arrow("Left",20,-247,"←",-1,0)
arrow("Down",70,-247,"↓",0,-1)
arrow("Right",120,-247,"→",1,0)
button("Reset",190,-224,125,26,"恢复原值",function()
 if not target then return end
 local old=originals[target]; restore(target,old.p); target:SetWidth(old.w); target:SetHeight(old.h)
 changed[target]=nil; refresh()
end)
button("Copy",325,-224,190,26,"选中记录 (Ctrl+C)",function() output:SetFocus(); output:HighlightText() end)
label(190,-258,"按住方向键持续调整，松开停止")
E:SetScript("OnUpdate",function()
 if not held then return end
 elapsed=elapsed+arg1
 while elapsed>=0.05 and held do elapsed=elapsed-0.05; move(held[1],held[2]) end
end)
E:SetScript("OnHide",function() held=nil end)
E:Hide()
local function toggle() if E:IsShown() then E:Hide() else E:Show(); refresh() end end
local init=CreateFrame("Frame")
init:RegisterEvent("PLAYER_LOGIN")
init:SetScript("OnEvent",function()
 FrameEditorDB=FrameEditorDB or {}
 local texture="Interface\\Icons\\INV_Misc_Spyglass_03"
 if ModManagement_RegisterMod and ModManagement_RegisterButton then
  ModManagement_RegisterMod("FrameEditor",texture,"框体调试器","",nil)
  ModManagement_RegisterButton("FrameEditor","打开框体调试器",toggle)
 else
  local icon=LittleFeature_CreateMapButton("FrameEditor",texture,"框体调试器")
  LittleFeature_EnableMapPosition(icon,FrameEditorDB,225)
  icon:SetScript("OnClick",toggle)
 end
end)
