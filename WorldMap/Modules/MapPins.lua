-- WorldMap persistent markers; world-map-only adaptation of the existing marker module.
local orig = {click=WorldMapButton_OnClick, update=WorldMapFrame_Update}
local pins, pendingClicks = {}, {}
local focus, drag, lastTime, lastX, lastY, lastZone
local function zone() return GetMapInfo() or 'World' end
local defaults={
    {"艾尔文森林","-8992.53","-78.4254","86.18961",x=0.4896430973029653,y=0.4942671383897592,zone='Elwynn',saved=true},
    {"暴风城门口","-9108.931","400.5551","92.60121",x=0.3372958066896024,y=0.5524617734849867,zone='Elwynn',saved=true},
    {"闪金镇","-9461.46","64.05331","55.90521",x=0.425297635614999,y=0.7426591928254086,zone='Elwynn',saved=true},
    {"水晶湖","-9461.58","-155.204","59.13951",x=0.5246544397168412,y=0.7085940712118607,zone='Elwynn',saved=true},
    {"林边空地","-9461.58","-155.204","59.13951",x=0.2956606038777045,y=0.8604679890806605,zone='Elwynn',saved=true},
    {"斯通菲尔德农场","-9856.37","358.9031","56.45601",x=0.3486509581650062,y=0.9144046244624178,zone='Elwynn',saved=true},
    {"法戈第矿洞","-9813.86","119.6861","3.687691",x=0.4111037183081132,y=0.8831781913618849,zone='Elwynn',saved=true},
}
local function db()
    WorldMapPinsDB=WorldMapPinsDB or {}
    if not WorldMapPinsDB.ElwynnDefaultImported then
        local list=WorldMapPinsDB.Elwynn or {}
        WorldMapPinsDB.Elwynn=list
        for _,r in ipairs(defaults) do
            local found=false
            for _,v in ipairs(list) do if v[1]==r[1] then found=true break end end
            if not found then table.insert(list,r) end
        end
        WorldMapPinsDB.ElwynnDefaultImported=true
    end
    return WorldMapPinsDB
end
local function position()
    local f=WorldMapDetailFrame
    local x,y=GetCursorPosition()
    local s=f:GetEffectiveScale()
    return (x/s-f:GetLeft())/f:GetWidth(),(f:GetTop()-y/s)/f:GetHeight()
end
local editor=CreateFrame('Frame','WorldMapPinEditor',WorldMapFrame)
editor:SetWidth(250) editor:SetHeight(190)
editor:SetFrameStrata('TOOLTIP') editor:EnableMouse(true)
editor:SetBackdrop({bgFile='Interface\\DialogFrame\\UI-DialogBox-Background',edgeFile='Interface\\DialogFrame\\UI-DialogBox-Border',tile=true,tileSize=32,edgeSize=24,insets={left=6,right=6,top=6,bottom=6}})
local title=editor:CreateFontString(nil,'OVERLAY','GameFontNormal')
title:SetPoint('TOP',editor,'TOP',0,-15) title:SetText('地图标记')
local fields={}
for i,label in ipairs({'名称','坐标1','坐标2','坐标3'}) do
    local t=editor:CreateFontString(nil,'OVERLAY','GameFontNormal')
    t:SetPoint('TOPLEFT',editor,'TOPLEFT',18,-35-(i-1)*29) t:SetText(label)
    local e=CreateFrame('EditBox','WorldMapPinField'..i,editor,'InputBoxTemplate')
    e:SetWidth(155) e:SetHeight(23) e:SetPoint('LEFT',t,'RIGHT',12,0)
    e:SetAutoFocus(false) e:SetMaxLetters(128)
    e:SetScript('OnEscapePressed',function() editor:Hide() end)
    fields[i]=e
end
local refresh
local function open(p)
    focus=p
    editor:ClearAllPoints() editor:SetPoint('CENTER',WorldMapFrame,'CENTER',0,0)
    for i=1,4 do fields[i]:SetText(p[i] or '') end
    editor:Show() fields[1]:SetFocus()
end
local function save()
    if not focus then return end
    if fields[1]:GetText()=='' then fields[1]:SetFocus() return end
    for i=1,4 do focus[i]=fields[i]:GetText() end
    if not focus.saved then
        local data=db() data[focus.zone]=data[focus.zone] or {}
        table.insert(data[focus.zone],focus) focus.saved=true
    end
    editor:Hide() refresh()
end
local function button(name,text,x,fn)
    local b=CreateFrame('Button',name,editor,'UIPanelButtonTemplate')
    b:SetWidth(85) b:SetHeight(24) b:SetPoint('BOTTOM',editor,'BOTTOM',x,12)
    b:SetText(text) b:SetScript('OnClick',fn)
end
button('WorldMapPinSave','保存',-48,save)
button('WorldMapPinCancel','取消',48,function() editor:Hide() end)
editor:SetScript('OnHide',function() focus=nil end) editor:Hide()
local function teleport(record)
    local x,y,z=record[2],record[3],record[4]
    if not tonumber(x) or not tonumber(y) or not tonumber(z) then return end
    local body='/run 传送:'..x..','..y..','..z
    local index=GetMacroIndexByName('传送')
    if not index or index==0 then CreateMacro('传送',234,body,nil)
    else EditMacro(index,'传送',234,body,nil) end
    index=GetMacroIndexByName('传送')
    if not index or index==0 then return end
    local name,icon,savedBody=GetMacroInfo(index)
    if savedBody~=body then return end
    PickupMacro(index) PlaceAction(36) ClearCursor()
    MultiBarRightButton12:Click()
end
local function create(i)
    -- Keep the hit surface above the map detail and mouse layers at any map scale.
    local p=CreateFrame('Button','WorldMapPin'..i,WorldMapFrame)
    p:EnableMouse(true)
    if p.SetHitRectInsets then p:SetHitRectInsets(0,0,0,0) end
    p:SetWidth(24) p:SetHeight(64)
    p:RegisterForClicks('LeftButtonUp','RightButtonUp')
    local t=p:CreateTexture(nil,'ARTWORK')
    t:SetTexture('Interface\\TutorialFrame\\TutorialFrameAlert')
    t:SetTexCoord(0,0.5,0,1)
    t:SetAllPoints(p)
    local function press(down)
        local offset=down and 1 or 0
        local shade=down and 0.75 or 1
        t:ClearAllPoints()
        t:SetPoint('TOPLEFT',p,'TOPLEFT',offset,-offset)
        t:SetPoint('BOTTOMRIGHT',p,'BOTTOMRIGHT',offset,-offset)
        t:SetVertexColor(shade,shade,shade)
    end
    p:SetScript('OnMouseDown',function()
        if arg1~='LeftButton' or not p.record then return end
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
        if arg1=='RightButton' then
            pendingClicks[p]=nil
            local list=db()[r.zone] or {}
            for j,v in ipairs(list) do if v==r then table.remove(list,j) break end end
            if focus==r then editor:Hide() end
            GameTooltip:Hide() refresh() return
        end
        if p.suppressClick then p.suppressClick=nil return end
        local now=GetTime()
        local pending=pendingClicks[p]
        if pending and pending.record==r and now-pending.time<=0.35 then
            pendingClicks[p]=nil open(r)
        else pendingClicks[p]={record=r,time=now} end
    end)
    p:SetScript('OnEnter',function()
        if not p.record then return end
        GameTooltip:SetOwner(p,'ANCHOR_RIGHT') GameTooltip:AddLine(p.record[1] or '') GameTooltip:Show()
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
    local now=GetTime()
    for p,pending in pairs(pendingClicks) do
        if p.record~=pending.record or not p:IsVisible() or pending.record.zone~=zone() then pendingClicks[p]=nil
        elseif (not drag or drag.pin~=p) and now-pending.time>0.35 then
            pendingClicks[p]=nil teleport(pending.record)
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
