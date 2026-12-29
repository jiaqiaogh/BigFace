-- WorldMap persistent markers; world-map-only adaptation of the existing marker module.
local orig = {click=WorldMapButton_OnClick, update=WorldMapFrame_Update}
local pins, pendingClicks = {}, {}
local focus, drag, lastTime, lastX, lastY, lastZone
local function zone() return GetMapInfo() or 'World' end

local function db()
    return MapMasterDB.world
end
local function position()
    local f=WorldMapDetailFrame
    local x,y=GetCursorPosition()
    local s=f:GetEffectiveScale()
    return (x/s-f:GetLeft())/f:GetWidth(),(f:GetTop()-y/s)/f:GetHeight()
end
local editor=CreateFrame('Frame','WorldMapPinEditor',WorldMapFrame)
editor:SetWidth(250) editor:SetHeight(251)
editor:SetFrameStrata('TOOLTIP') editor:EnableMouse(true)
editor:SetBackdrop({bgFile='Interface\\DialogFrame\\UI-DialogBox-Background',edgeFile='Interface\\DialogFrame\\UI-DialogBox-Border',tile=true,tileSize=32,edgeSize=24,insets={left=6,right=6,top=6,bottom=6}})
local title=editor:CreateFontString(nil,'OVERLAY','GameFontNormal')
title:SetPoint('TOP',editor,'TOP',0,-15) title:SetText('地图标记')
local fields={}
for i,label in ipairs({'名称','坐标1','坐标2','坐标3'}) do
    local t=editor:CreateFontString(nil,'OVERLAY','GameFontNormal')
    t:SetPoint('TOPLEFT',editor,'TOPLEFT',18,-35-(i-1)*29-(i>1 and 29 or 0)) t:SetText(label)
    local e=CreateFrame('EditBox','WorldMapPinField'..i,editor,'InputBoxTemplate')
    e:SetWidth(155) e:SetHeight(23) e:SetPoint('LEFT',t,'RIGHT',12,0)
    e:SetAutoFocus(false) e:SetMaxLetters(128)
    e:SetScript('OnEscapePressed',function() editor:Hide() end)
    fields[i]=e
end
local pasteBox=MapMaster_CreateCoordinatePaste(editor,fields,'WorldMapPinPaste',-64)
local refresh
local editorSession=0
local function open(p)
    editorSession=editorSession+1
    focus=p
    editor:ClearAllPoints() editor:SetPoint('CENTER',WorldMapFrame,'CENTER',0,0)
    pasteBox:SetText('')
    for i=1,4 do fields[i]:SetText(p[i] or '') end
    if not p.saved and not p[1] then fields[1]:SetText(MapMaster_GetMarkerMapName()) end
    editor:Show() pasteBox:SetFocus()
end
local function save()
    if not focus then return end
    if fields[1]:GetText()=='' then fields[1]:SetFocus() return end
    for i=1,4 do focus[i]=fields[i]:GetText() end
    if not focus.saved then
        local data=db() data[focus.zone]=data[focus.zone] or {}
        table.insert(data[focus.zone],focus) focus.saved=true
    end
    editor:Hide() refresh() if MapMaster_RefreshTeleportList then MapMaster_RefreshTeleportList() end
end
local function button(name,text,x,fn)
    local b=CreateFrame('Button',name,editor,'UIPanelButtonTemplate')
    b:SetWidth(85) b:SetHeight(24) b:SetPoint('BOTTOM',editor,'BOTTOM',x,12)
    b:SetText(text) b:SetScript('OnClick',fn)
end
button('WorldMapPinSave','保存',-48,save)
local capture=CreateFrame('Button','WorldMapPinCapture',editor,'UIPanelButtonTemplate')
capture:SetWidth(108) capture:SetHeight(24)
capture:SetPoint('BOTTOM',editor,'BOTTOM',-57,43)
capture:SetText('获取当前坐标')
capture:SetScript('OnClick',function()
    local session=editorSession
    MapMaster_RequestCurrentCoordinates(function(x,y,z)
        if editorSession~=session or not editor:IsVisible() then return end
        fields[2]:SetText(x) fields[3]:SetText(y) fields[4]:SetText(z)
    end)
end)
MapMaster_CreateExistingCoordinatePicker(editor,fields,'WorldMapPinExisting',function() return 'world',GetCurrentMapContinent() end)
MapMaster_BindMarkerEnter(fields,pasteBox,WorldMapPinSave)
button('WorldMapPinCancel','取消',48,function() editor:Hide() end)
editor:SetScript('OnHide',function() editorSession=editorSession+1 focus=nil end) editor:Hide()
local teleport=MapMaster_Teleport
local function create(i)
    -- Keep the hit surface above the map detail and mouse layers at any map scale.
    local p=CreateFrame('Button','WorldMapPin'..i,WorldMapFrame)
    p:EnableMouse(true)
    if p.SetHitRectInsets then p:SetHitRectInsets(0,0,0,0) end
    p:SetWidth(32) p:SetHeight(32)
    p:RegisterForClicks('LeftButtonUp','RightButtonUp')
    local t=p:CreateTexture(nil,'ARTWORK')
    t:SetTexture('Interface\\TaxiFrame\\UI-Taxi-Icon-Highlight')
    t:SetTexCoord(0,1,0,1)
    t:SetAllPoints(p)
    p.icon=t
    local function press(down)
        local offset=down and 1 or 0
        local shade=down and 0.75 or 1
        t:ClearAllPoints()
        t:SetPoint('TOPLEFT',p,'TOPLEFT',offset,-offset)
        t:SetPoint('BOTTOMRIGHT',p,'BOTTOMRIGHT',offset,-offset)
        local r,g,b=MapMaster_CoordinateColor(p.record,db()[zone()])
        t:SetVertexColor(r*shade,g*shade,b*shade)
    end
    p:SetScript('OnMouseDown',function()
        if arg1~='LeftButton' or not p.record or IsControlKeyDown() then return end
        press(true) p.suppressClick=nil
        local x,y=GetCursorPosition()
        local cx,cy=position()
        drag={pin=p,record=p.record,x=x,y=y,dx=p.record.x-cx,dy=p.record.y-cy}
    end)
    p:SetScript('OnMouseUp',function()
        press(false)
        if drag and drag.pin==p then
            if drag.moved then p.suppressClick=true pendingClicks[p]=nil end
            drag=nil
        end
    end)
    p:SetScript('OnClick',function()
        local r=p.record
        if not r then return end
        if p.suppressClick then p.suppressClick=nil return end
        if arg1=='RightButton' then open(r) return end
        if IsControlKeyDown() then
            pendingClicks[p]=nil
            local list=db()[r.zone] or {}
            for j,v in ipairs(list) do if v==r then table.remove(list,j) break end end
            if focus==r then editor:Hide() end
            GameTooltip:Hide() refresh() if MapMaster_RefreshTeleportList then MapMaster_RefreshTeleportList() end return
        end
        teleport(r)
    end)
    p:SetScript('OnEnter',function()
        if not p.record then return end
        GameTooltip:SetOwner(p,'ANCHOR_RIGHT')
        GameTooltip:AddLine(p.record[1] or '')
        GameTooltip:AddLine('双击地图空白处增加传送点')
        GameTooltip:AddLine('右键编辑')
        GameTooltip:AddLine('CTRL + 左键删除')
        GameTooltip:Show()
    end)
    p:SetScript('OnLeave',function() press(false) GameTooltip:Hide() end)
    p:SetScript('OnHide',function() press(false) pendingClicks[p]=nil end)
    return p
end
refresh=function()
    local f=WorldMapDetailFrame
    local list=db()[zone()] or {}
    for i,r in ipairs(list) do
        local p=pins[i]
        if not p then p=create(i) pins[i]=p end
        if p.record~=r then pendingClicks[p]=nil end
        p.record=r
        p.icon:SetVertexColor(MapMaster_CoordinateColor(r,list))
        p:SetFrameLevel(math.max(WorldMapButton:GetFrameLevel(),f:GetFrameLevel(),WorldMapFrame:GetFrameLevel())+20)
        p:ClearAllPoints() p:SetPoint('CENTER',f,'TOPLEFT',r.x*f:GetWidth(),-r.y*f:GetHeight()) p:Show()
    end
    for i=table.getn(list)+1,table.getn(pins) do pins[i]:Hide() pins[i].record=nil end
end
local watcher=CreateFrame('Frame',nil,WorldMapFrame)
watcher:SetScript('OnUpdate',function()
    if drag then
        local d=drag
        if d.record.zone~=zone() or d.pin.record~=d.record then drag=nil
        else
            local x,y=GetCursorPosition()
            if d.moved or math.abs(x-d.x)+math.abs(y-d.y)>=5 then
                d.moved=true pendingClicks[d.pin]=nil
                local px,py=position()
                d.record.x=math.max(0,math.min(1,px+d.dx))
                d.record.y=math.max(0,math.min(1,py+d.dy))
                refresh()
            end
        end
    end

end)
watcher:SetScript('OnHide',function() drag=nil pendingClicks={} lastTime=nil editor:Hide() end)
function WorldMapButton_OnClick(mouseButton,button)
    if mouseButton=='LeftButton' then
        local x,y=position()
        local z,now=zone(),GetTime()
        if x>=0 and x<=1 and y>=0 and y<=1 then
            if lastTime and now-lastTime<=0.35 and lastZone==z and math.abs(x-lastX)<0.012 and math.abs(y-lastY)<0.012 then
                lastTime=nil open({zone=z,x=x,y=y}) return
            end
            lastTime,lastX,lastY,lastZone=now,x,y,z
        end
    else lastTime=nil end
    return orig.click(mouseButton,button)
end
function WorldMapFrame_Update()
    orig.update()
    if focus and focus.zone~=zone() then editor:Hide() end
    refresh()
end

-- Save a pin from a fresh XYZ response using the current WorldMap position.
function MapMaster_SaveCurrentWorldPosition(worldX, worldY, worldZ)
    SetMapToCurrentZone()
    local x, y = GetPlayerMapPosition("player")
    if not x or not y or (x == 0 and y == 0) or x < 0 or x > 1 or y < 0 or y > 1 then
        DEFAULT_CHAT_FRAME:AddMessage("地图大师：当前地图没有可用的标记位置。")
        return
    end
    local mapKey = zone()
    local name = GetSubZoneText() or ""
    if name == "" then name = MapMaster_GetMarkerMapName() end
    if name == "" then name = GetRealZoneText() or "" end
    if name == "" then name = "当前坐标" end
    local data = db()
    data[mapKey] = data[mapKey] or {}
    table.insert(data[mapKey], {name, worldX, worldY, worldZ, zone=mapKey, x=x, y=y, saved=true})
    refresh()
    if MapMaster_RefreshTeleportList then MapMaster_RefreshTeleportList() end
end
