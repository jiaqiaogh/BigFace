-- Atlas map markers, migrated from WorldMap's MapPins interaction.
local data=MapMaster_AtlasData
local surface,key,focus,editor,fields,pasteBox
local editorSession=0
local pins,pending={},{}
local currentRecords={}
local drag,lastTime,lastX,lastY,lastKey
local function db()
 return MapMasterDB.atlas
end
local function position()
 local x,y=GetCursorPosition() local s=surface:GetEffectiveScale()
 return (x/s-surface:GetLeft())/surface:GetWidth(),(surface:GetTop()-y/s)/surface:GetHeight()
end
local teleport=MapMaster_Teleport
local function open(record)
 editorSession=editorSession+1
 focus=record
 pasteBox:SetText('')
 for i=1,4 do fields[i]:SetText(record[i] or '') end
 if not record.saved and not record.fixed and not record[1] then fields[1]:SetText(MapMaster_GetMarkerMapName(record.zone or key)) end
 editor:Show()
 pasteBox:SetFocus()
end
local function activate(record)
 if MapMaster_HasCoordinates(record) then teleport(record) else open(record) end
end
local function place(p)
 p:ClearAllPoints() p:SetPoint('CENTER',surface,'TOPLEFT',p.record.x*512,-p.record.y*512)
end
function AtlasPins_HighlightRecords(records)
 for _,p in ipairs(pins) do
  local active=false
  for _,r in ipairs(records or {}) do if p.record==r then active=true break end end
  p.icon:SetVertexColor(MapMaster_CoordinateColor(p.record,currentRecords,active))
 end
end
-- Vanilla-compatible solid line segments, pooled below the marker buttons.
local lineTextures={}
local function refreshDuplicateLines()
 local used=0
 local function segment(x,y,w,h)
  used=used+1
  local t=lineTextures[used]
  if not t then
   t=surface:CreateTexture(nil,'ARTWORK')
   t:SetTexture(0,1,0,1)
   lineTextures[used]=t
  end
  t:ClearAllPoints()
  t:SetPoint('CENTER',surface,'TOPLEFT',x,-y)
  t:SetWidth(w) t:SetHeight(h) t:Show()
 end
 for i,r in ipairs(currentRecords) do
  for j=i+1,table.getn(currentRecords) do
   local v=currentRecords[j]
   local red,green,blue=MapMaster_CoordinateColor(r,{v})
   if red==0 and green==1 and blue==0 then
    local x,y=r.x*512,r.y*512
    local dx,dy=v.x*512-x,v.y*512-y
    local steps=math.ceil(math.max(math.abs(dx),math.abs(dy))/2)
    if steps>0 then
     for k=0,steps do
      segment(x+dx*k/steps,y+dy*k/steps,2,2)
     end
    end
   end
  end
 end
 for i=used+1,table.getn(lineTextures) do lineTextures[i]:Hide() end
end
local function create(i)
 local p=CreateFrame('Button','AtlasMapPin'..i,surface)
 p:SetWidth(32) p:SetHeight(32) p:SetFrameLevel(surface:GetFrameLevel()+1)
 p:RegisterForClicks('LeftButtonUp','RightButtonUp')
 local t=p:CreateTexture(nil,'ARTWORK') t:SetAllPoints(p) p.icon=t
 p:SetScript('OnEnter',function()
  local record=p.record
  if not record then return end
  GameTooltip:SetOwner(p,'ANCHOR_RIGHT')
  GameTooltip:AddLine(record[1] or '')
  GameTooltip:AddLine('双击地图空白处增加传送点')
  GameTooltip:AddLine('右键编辑')
  if not record.fixed then GameTooltip:AddLine('CTRL + 左键删除') end
  GameTooltip:Show()
 end)
 p:SetScript('OnLeave',function() GameTooltip:Hide() end)
 p:SetScript('OnMouseDown',function() if arg1=='LeftButton' and not IsControlKeyDown() then local x,y=position() drag={pin=p,x=x,y=y,dx=p.record.x-x,dy=p.record.y-y} p.suppress=nil t:SetVertexColor(.75,.75,.75) end end)
 p:SetScript('OnMouseUp',function() t:SetVertexColor(MapMaster_CoordinateColor(p.record,currentRecords)) if drag and drag.pin==p then p.suppress=drag.moved drag=nil end end)
 p:SetScript('OnClick',function()
  if p.suppress then p.suppress=nil return end
  local r=p.record if not r then return end
  if arg1=='RightButton' then open(r) return end
  if IsControlKeyDown() then
   if r.fixed then
    r[2],r[3],r[4]='','',''
   else
    local list=db().custom[key] or {} for j,v in ipairs(list) do if v==r then table.remove(list,j) break end end
   end
   AtlasPins_Refresh(key) if MapMaster_RefreshTeleportList then MapMaster_RefreshTeleportList() end return
  end
  activate(r)
 end)
 return p
end
local function setup()
 surface=CreateFrame('Button','AtlasPinSurface',AtlasFrame)
 surface:SetWidth(512) surface:SetHeight(512) surface:SetPoint('TOPLEFT',AtlasFrame,'TOPLEFT',18,-84)
 surface:SetFrameLevel(AtlasFrame:GetFrameLevel()+2) surface:RegisterForClicks('LeftButtonUp','RightButtonUp')
 surface:SetScript('OnClick',function()
  if arg1=='RightButton' then Atlas_OnClick() return end
  local x,y=position() local now=GetTime()
  if lastTime and now-lastTime<=.35 and key==lastKey and math.abs(x-lastX)<.012 and math.abs(y-lastY)<.012 then lastTime=nil open({x=x,y=y,zone=key}) else lastTime,lastX,lastY,lastKey=now,x,y,key end
 end)
 surface:SetScript('OnUpdate',function()
  if drag then local x,y=position() if drag.moved or math.abs(x-drag.x)+math.abs(y-drag.y)>.01 then drag.moved=true pending[drag.pin]=nil local r=drag.pin.record r.x=math.max(0,math.min(1,x+drag.dx)) r.y=math.max(0,math.min(1,y+drag.dy)) place(drag.pin) refreshDuplicateLines() end end
  
 end)
 surface:SetScript('OnHide',function() pending={} drag=nil lastTime=nil if editor then editor:Hide() end end)
 editor=CreateFrame('Frame','AtlasPinEditor',AtlasFrame) editor:SetWidth(250) editor:SetHeight(251) editor:SetPoint('CENTER',AtlasFrame,'CENTER',0,0) editor:SetFrameStrata('DIALOG') editor:EnableMouse(true)
 editor:SetScript('OnHide',function() editorSession=editorSession+1 end)
 editor:SetBackdrop({bgFile='Interface\\DialogFrame\\UI-DialogBox-Background',edgeFile='Interface\\DialogFrame\\UI-DialogBox-Border',tile=true,tileSize=32,edgeSize=24,insets={left=6,right=6,top=6,bottom=6}})
 fields={}
 for i,label in ipairs({'名称','坐标1','坐标2','坐标3'}) do local t=editor:CreateFontString(nil,'OVERLAY','GameFontNormal') t:SetPoint('TOPLEFT',editor,'TOPLEFT',18,-20-(i-1)*29-(i>1 and 29 or 0)) t:SetText(label) local e=CreateFrame('EditBox','AtlasPinField'..i,editor,'InputBoxTemplate') e:SetWidth(155) e:SetHeight(23) e:SetPoint('LEFT',t,'RIGHT',12,0) e:SetAutoFocus(false) e:SetScript('OnEscapePressed',function() editor:Hide() end) if i>1 then MapMaster_BindCoordinateInput(e) end fields[i]=e end
 pasteBox=MapMaster_CreateCoordinatePaste(editor,fields,'AtlasPinPaste',-49)
 local function button(name,label,x,fn) local b=CreateFrame('Button',name,editor,'UIPanelButtonTemplate') b:SetWidth(85) b:SetHeight(24) b:SetPoint('BOTTOM',editor,'BOTTOM',x,12) b:SetText(label) b:SetScript('OnClick',fn) end
 button('AtlasPinSave','保存',-48,function() if not focus or fields[1]:GetText()=='' then return end for i=1,4 do if i~=1 or not focus.fixed then if i==1 then focus[i]=fields[i]:GetText() else focus[i]=MapMaster_FormatCoordinate(fields[i]:GetText()) end end end if not focus.saved then local d=db() d.custom[key]=d.custom[key] or {} table.insert(d.custom[key],focus) focus.saved=true end editor:Hide() AtlasPins_Refresh(key) if AtlasPins_UpdateListIcons then AtlasPins_UpdateListIcons() end if MapMaster_RefreshTeleportList then MapMaster_RefreshTeleportList() end end)
 local capture=CreateFrame('Button','AtlasPinCapture',editor,'UIPanelButtonTemplate')
 capture:SetWidth(126) capture:SetHeight(24)
 capture:SetPoint('BOTTOM',editor,'BOTTOM',0,43)
 capture:SetText('记录当前坐标')
 capture:SetScript('OnClick',function()
  local session=editorSession
  MapMaster_RequestCurrentCoordinates(function(x,y,z)
   if editorSession~=session or not editor:IsVisible() then return end
   fields[2]:SetText(x) fields[3]:SetText(y) fields[4]:SetText(z)
   AtlasPinSave:Click()
  end)
 end)
 MapMaster_BindMarkerEnter(fields,pasteBox,AtlasPinSave)
 button('AtlasPinCancel','取消',48,function() editor:Hide() end) editor:Hide()
end
function AtlasPins_Refresh(zone)
 if not zone then return end
 if not surface then setup() end
 if key~=zone then editor:Hide() end
 key=zone pending={} drag=nil lastTime=nil
 AtlasPins_HighlightRecords(nil)
 local list=MapMaster_GetAtlasZone(key)
 currentRecords=list
 for i,r in ipairs(list) do local p=pins[i] or create(i) pins[i]=p p.record=r p.icon:SetTexCoord(0,1,0,1) if r.fixed then p.icon:SetTexture('Interface\\TutorialFrame\\TutorialFrame-QuestionMark') else p.icon:SetTexture('Interface\\TaxiFrame\\UI-Taxi-Icon-Highlight') end place(p) p:Show() end
 for i=table.getn(list)+1,table.getn(pins) do pins[i]:Hide() pins[i].record=nil end
 AtlasPins_HighlightRecords(nil)
 refreshDuplicateLines()
 if AtlasPins_UpdateListIcons then AtlasPins_UpdateListIcons() end
end

-- List shortcuts use the same fixed records as the map pins.
local listButtons={}
local hasCoordinates=MapMaster_HasCoordinates
local function updateListIcon(b)
 local ready=false
 for _,r in ipairs(b.records or {}) do if hasCoordinates(r) then ready=true break end end
 b:SetNormalTexture("Interface\\TaxiFrame\\UI-Taxi-Icon-"..(ready and "Highlight" or "Gray"))
 local icon=b:GetNormalTexture()
 icon:ClearAllPoints() icon:SetPoint("CENTER",b,"CENTER",0,0)
 local size=ready and 24 or 16
 icon:SetWidth(size) icon:SetHeight(size)
 local r=b.records and b.records[1]
 for _,v in ipairs(b.records or {}) do
  if hasCoordinates(v) then r=v local red,green,blue=MapMaster_CoordinateColor(v,currentRecords) if red==0 and green==1 then break end end
 end
 icon:SetVertexColor(MapMaster_CoordinateColor(r,currentRecords))
end
function AtlasPins_UpdateListIcons()
 for _,b in pairs(listButtons) do updateListIcon(b) end
end
function AtlasPins_RefreshList(zone,rows)
 local fixed=db().fixed[zone] or {}
 for i=1,27 do
  local b=listButtons[i]
  local label=rows[i]
  local records={}
  if label and data[zone] then
   local clean=string.gsub(label,"|c%x%x%x%x%x%x%x%x","")
   clean=string.gsub(clean,"|r","")
   local _,_,number,title=string.find(clean,"^%s*([%w]+['']?)%)%s*(.+)$")
   if number and title then
    for j,row in ipairs(data[zone]) do
     local n=row[3]
     if n==title or n==title.." "..number or string.find(n,title.."、",1,true)==1 or string.find(n,title.."，",1,true)==1 then
      if fixed[j] then table.insert(records,fixed[j]) end
     end
    end
    -- East entrance labels share the same text but have distinct letters.
    if zone=="DireMaulEast" and title=="入口" then
     records={}
     for j,row in ipairs(data[zone]) do if row[3]==title.." "..number and fixed[j] then table.insert(records,fixed[j]) end end
    end
   end
  end
  if table.getn(records)>0 then
   if not b then
    b=CreateFrame("Button","AtlasListPin"..i,AtlasFrame)
    b:SetWidth(24) b:SetHeight(24)
    b:SetPoint("RIGHT",getglobal("AtlasText_"..i),"LEFT",-2,0)
    b:SetFrameLevel(AtlasFrame:GetFrameLevel()+10)
    b:SetNormalTexture("Interface\\TaxiFrame\\UI-Taxi-Icon-Highlight")
    b:RegisterForClicks("LeftButtonUp","RightButtonUp")
    b:SetScript("OnMouseDown",function() this:GetNormalTexture():SetVertexColor(.75,.75,.75) end)
    b:SetScript("OnMouseUp",function() updateListIcon(this) end)
    b:SetScript("OnEnter",function() AtlasPins_HighlightRecords(this.records) end)
    b:SetScript("OnLeave",function() AtlasPins_HighlightRecords(nil) end)
    b:SetScript("OnHide",function() AtlasPins_HighlightRecords(nil) end)
    b:SetScript("OnClick",function()
     local r=this.records[1]
     if not r then return end
     for _,v in ipairs(this.records) do if hasCoordinates(v) then r=v break end end
     if arg1=="RightButton" then open(r) elseif not IsControlKeyDown() then activate(r) end
    end)
    listButtons[i]=b
   end
   b.records=records updateListIcon(b) b:Show()
  elseif b then b.records={} b:Hide() end
 end
end
