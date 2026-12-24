-- MapPins: native persistent map markers (original MODUI map hook).
local orig = {click=WorldMapButton_OnClick, update=WorldMapFrame_Update}
local S_MapPins = {}
local pinTooltip = CreateFrame('Frame','WorldMapPinNameFrame',WorldMapFrame)
pinTooltip:SetFrameStrata('TOOLTIP')
pinTooltip:SetBackdrop({bgFile='Interface\\Tooltips\\UI-Tooltip-Background',edgeFile='Interface\\Tooltips\\UI-Tooltip-Border',tile=true,tileSize=16,edgeSize=12,insets={left=3,right=3,top=3,bottom=3}})
pinTooltip:SetBackdropColor(0,0,0,0.9)
local pinName=pinTooltip:CreateFontString('WorldMapPinNameText','OVERLAY','GameFontNormal')
pinName:SetPoint('CENTER',pinTooltip,'CENTER',0,0)
pinTooltip:Hide()
local hoveredPin
local function hidePinName(p)
    if hoveredPin == p then hoveredPin=nil pinTooltip:Hide() end
end
local function showPinName(p)
    hoveredPin=p
    pinName:SetText(p.record[1] or '')
    pinTooltip:SetWidth(math.max(24,pinName:GetStringWidth()+16))
    pinTooltip:SetHeight(28)
    pinTooltip:ClearAllPoints()
    pinTooltip:SetPoint('BOTTOMLEFT',p,'TOPRIGHT',4,0)
    if GameTooltip:IsShown() then GameTooltip:Hide() end
    pinTooltip:Show()
end
pinTooltip:SetScript('OnUpdate',function()
    if GameTooltip:IsShown() then GameTooltip:Hide() end
end)
local focus, lastTime, lastX, lastY, lastZone
local function surface()
    local f,z=WorldMap_GetInstancePinSurface()
    return f or WorldMapDetailFrame,z or GetMapInfo() or 'World'
end
local function zone() local f,z=surface() return z end
local function db()
    WorldMapPinsDB = WorldMapPinsDB or {}
    if not WorldMapPinsDB.ElwynnDefaultImported then
        local list=WorldMapPinsDB.Elwynn or {}
        WorldMapPinsDB.Elwynn=list
        local found
        for _,record in ipairs(list) do
            if record[1]=="艾尔文森林" then found=true break end
        end
        if not found then
            table.insert(list,{"艾尔文森林","-8992.53","-78.4254","86.18961",x=0.5009981165541504,y=0.4275561071949606,zone="Elwynn",saved=true})
        end
        WorldMapPinsDB.ElwynnDefaultImported=true
    end
    return WorldMapPinsDB
end
local function position()
    local f=surface()
    local x,y=GetCursorPosition()
    local s=f:GetEffectiveScale()
    return (x/s-f:GetLeft())/f:GetWidth(), (f:GetTop()-y/s)/f:GetHeight()
end
local editor=CreateFrame('Frame','WorldMapPinEditor',WorldMapFrame)
editor:SetWidth(250) editor:SetHeight(190)
editor:SetFrameStrata('TOOLTIP')
editor:EnableMouse(true)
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
local function refresh() end
local function open(p)
    focus=p
    editor:ClearAllPoints()
    editor:SetPoint('CENTER',WorldMapFrame,'CENTER',0,0)
    for i=1,4 do fields[i]:SetText(p[i] or '') end
    editor:Show()
    if p.fixed then fields[2]:SetFocus() else fields[1]:SetFocus() end
end
local function save()
    if not focus then return end
    local name=fields[1]:GetText()
    if not name or name=='' then fields[1]:SetFocus() return end
    for i=1,4 do
        if i~=1 or not focus.fixed then focus[i]=fields[i]:GetText() end
    end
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
editor:SetScript('OnHide',function() focus=nil end)
editor:Hide()
function WorldMap_BindPinFeedback(p,t)
    local function press(down)
        local offset=down and 1 or 0
        local shade=down and 0.75 or 1
        t:ClearAllPoints()
        t:SetPoint('CENTER',p,'CENTER',offset,-offset)
        t:SetVertexColor(shade,shade,shade)
    end
    local function release() press(false) end
    release()
    p:SetScript('OnMouseDown',function()
        if arg1=='LeftButton' then press(true) end
    end)
    p:SetScript('OnMouseUp',release)
    p:SetScript('OnHide',function() release() hidePinName(p) end)
    return release
end
local pendingClicks={}
local drag
local function bindInstanceDrag(p,release)
    local down=p:GetScript('OnMouseDown')
    p:SetScript('OnMouseDown',function()
        if down then down() end
        if arg1~='LeftButton' or not p.record then return end
        p.suppressClick=nil
        local f,key=surface()
        if not f or key~=p.record.zone then return end
        local x,y=GetCursorPosition()
        local scale=f:GetEffectiveScale()
        drag={pin=p,record=p.record,surface=f,x=x,y=y}
        local cx,cy=p:GetCenter()
        drag.dx=cx*p:GetEffectiveScale()/scale-x/scale
        drag.dy=cy*p:GetEffectiveScale()/scale-y/scale
        p.suppressClick=nil
    end)
    p:SetScript('OnMouseUp',function()
        release()
        if drag and drag.pin==p then
            if drag.moved then p.suppressClick=true pendingClicks[p]=nil end
            drag=nil
        end
    end)
end
local dragWatcher=CreateFrame('Frame',nil,WorldMapFrame)
dragWatcher:SetScript('OnUpdate',function()
    if not drag then return end
    local d=drag
    local f,key=surface()
    if f~=d.surface or d.pin.record~=d.record or key~=d.record.zone then drag=nil return end
    local x,y=GetCursorPosition()
    if not d.moved and math.abs(x-d.x)+math.abs(y-d.y)<5 then return end
    d.moved=true
    pendingClicks[d.pin]=nil
    local scale=f:GetEffectiveScale()
    d.record.x=math.max(0,math.min(1,(x/scale+d.dx-f:GetLeft())/f:GetWidth()))
    d.record.y=math.max(0,math.min(1,(f:GetTop()-y/scale-d.dy)/f:GetHeight()))
    d.pin:ClearAllPoints()
    d.pin:SetPoint('CENTER',f,'TOPLEFT',d.record.x*f:GetWidth(),-d.record.y*f:GetHeight())
end)
dragWatcher:SetScript('OnHide',function() drag=nil end)
local function teleport(record)
    local x,y,z=record[2],record[3],record[4]
    if not tonumber(x) or not tonumber(y) or not tonumber(z) then return end
    local body="/run 传送:"..x..","..y..","..z
    local index=GetMacroIndexByName("传送")
    if not index or index==0 then
        CreateMacro("传送",234,body,nil)
    else
        EditMacro(index,"传送",234,body,nil)
    end
    index=GetMacroIndexByName("传送")
    if not index or index==0 then return end
    local name,icon,savedBody=GetMacroInfo(index)
    if savedBody~=body then return end
    PickupMacro(index)
    PlaceAction(36)
    ClearCursor()
    MultiBarRightButton12:Click()
end
local function clickPin(p)
    if p.suppressClick then p.suppressClick=nil return end
    local record=p.record
    if not record then return end
    local now=GetTime()
    local pending=pendingClicks[p]
    if pending and pending.record==record and now-pending.time<=0.35 then
        pendingClicks[p]=nil
        open(record)
    else
        pendingClicks[p]={record=record,time=now}
    end
end
local clickWatcher=CreateFrame('Frame',nil,WorldMapFrame)
clickWatcher:SetScript('OnUpdate',function()
    local now=GetTime()
    for p,pending in pairs(pendingClicks) do
        if p.record~=pending.record or not p:IsVisible() or pending.record.zone~=zone() then
            pendingClicks[p]=nil
        elseif (not drag or drag.pin~=p) and now-pending.time>0.35 then
            pendingClicks[p]=nil
            teleport(pending.record)
        end
    end
end)
clickWatcher:SetScript('OnHide',function() pendingClicks={} end)
function WorldMap_BindFixedPin(p,t)
    local release=WorldMap_BindPinFeedback(p,t)
    p:RegisterForClicks('LeftButtonUp')
    bindInstanceDrag(p,release)
    p:SetScript('OnLeave',function() release() hidePinName(p) end)
    p:SetScript('OnClick',function()
        clickPin(p)
    end)
end
local fixedDefaults={
    ["Instance:TheStockade"]={
        [1]={"入口","53.38873","0.299509","-18.0311"},
        [2]={"可怕的塔格尔 (多个位置)","159.4301","0.399883","-25.6062"},
        [3]={"可怕的塔格尔 (多个位置)","105.5541","75.09801","-34.8561"},
        [4]={"可怕的塔格尔 (多个位置)","107.3581","28.36721","-26.5229"},
        [5]={"可怕的塔格尔 (多个位置)","166.9103","1.179166","-25.6062"},
        [6]={"卡姆·深怒","139.1141","-69.9743","-34.8561"},
        [7]={"哈姆霍克","104.4721","-104.311","-35.1895"},
        [8]={"巴吉尔·特雷德","90.84871","-132.627","-33.9396"},
        [9]={"迪克斯特·瓦德","167.3951","135.0421","-33.9396"},
        [10]={"Bruegal Ironknuckle (稀有)","105.5541","75.09801","-34.8561"},
    },
    ["Instance:TheDeadmines"]={
        [1]={"入口","-15.2531","-385.9763","62.65745"},
        [3]={"拉克佐","-203.071","-429.943","54.45141"},
        [4]={"矿工约翰森 (稀有)","-154.7291","-515.6732","52.51346"},
        [5]={"斯尼德","-295.6353","-484.654","58.23411"},
    },
    ["Instance:BlackwingLair"]={
        [3]={"勒什雷尔","-7509.80","-1097.51","476.5551",x=0.7658554745230579,y=0.3845615820810296},
    },
    ["Instance:RagefireChasm"]={
        [1]={"入口","0.232543","-19.1114","-19.2518"},
        [2]={"玛尔·恐怖图腾","-217.649","-17.5357","-48.0281"},
        [3]={"饥饿者塔拉加曼","-252.977","127.1453","-20.0765"},
        [4]={"祈求者耶戈什","-366.733","230.9895","-17.1607"},
        [5]={"巴扎兰","-393.2779","175.1227","16.83261"},
    },
}
function WorldMap_GetFixedPinRecord(key,id,name)
    local data=db()
    data.FixedAtlasPins=data.FixedAtlasPins or {}
    local records=data.FixedAtlasPins
    records[key]=records[key] or {}
    local record=records[key][id] or {}
    records[key][id]=record
    local default=fixedDefaults[key] and fixedDefaults[key][id]
    if default and default[1]==name then
        for i=2,4 do
            if record[i]==nil then record[i]=default[i] end
        end
        if record.x==nil then record.x=default.x end
        if record.y==nil then record.y=default.y end
    end
    record[1]=name
    record.zone=key record.fixed=true record.saved=true
    return record
end
local function create()
    local name='WorldMapPin'..(table.getn(S_MapPins)+1)
    local p=CreateFrame('Button',name,WorldMapButton)
    p:SetWidth(24) p:SetHeight(72)
    p:SetFrameLevel(WorldMapButton:GetFrameLevel()+5)
    p:RegisterForClicks('LeftButtonUp','RightButtonUp')
    local t=p:CreateTexture(name..'Icon','ARTWORK')
    t:SetTexture('Interface\\TutorialFrame\\TutorialFrameAlert')
    t:SetTexCoord(0,0.5,0,1)
    t:SetWidth(24) t:SetHeight(72)
    local release=WorldMap_BindPinFeedback(p,t)
    bindInstanceDrag(p,release)
    p:SetScript('OnClick',function()
        local record=p.record
        if not record then return end
        if arg1=='RightButton' then
            pendingClicks[p]=nil
            if record.fixed then return end
            local list=db()[record.zone]
            for i,v in ipairs(list) do if v==record then table.remove(list,i) break end end
            if focus==record then editor:Hide() end
            hidePinName(p) refresh()
        else
            clickPin(p)
        end
    end)
    p:SetScript('OnEnter',function()
        if not p.record then return end
        showPinName(p)
    end)
    p:SetScript('OnLeave',function() release() hidePinName(p) end)
    return p
end
refresh=function()
    local f,z=surface()
    local list=db()[z] or {}
    local parent=f==WorldMapDetailFrame and WorldMapButton or f
    for i,record in ipairs(list) do
        local p=S_MapPins[i]
        if not p then p=create() S_MapPins[i]=p end
        if p.record~=record then
            hidePinName(p)
            p.last=nil
        end
        p.record=record
        if p:GetParent()~=parent then p:SetParent(parent) end
        p:SetFrameStrata(parent:GetFrameStrata())
        p:SetFrameLevel(parent:GetFrameLevel()+5)
        p:ClearAllPoints()
        p:SetPoint('CENTER',f,'TOPLEFT',record.x*f:GetWidth(),-record.y*f:GetHeight())
        if not p:IsShown() then p:Show() end
    end
    for i=table.getn(list)+1,table.getn(S_MapPins) do
        local p=S_MapPins[i]
        hidePinName(p)
        p:Hide() p.record=nil p.last=nil
    end
end
local hoverWatcher=CreateFrame('Frame',nil,WorldMapFrame)
hoverWatcher:SetScript('OnUpdate',function()
    if focus and focus.zone~=zone() then editor:Hide() end
    refresh()
    local mouse=GetMouseFocus()
    local found
    for i,p in ipairs(S_MapPins) do
        if mouse==p and p.record and p:IsVisible() then found=p break end
    end
    if not found and mouse and mouse.worldMapBossPin and mouse:IsVisible() then found=mouse end
    if found then
        if hoveredPin~=found or not pinTooltip:IsShown() then showPinName(found) end
    elseif hoveredPin then
        hidePinName(hoveredPin)
    end
end)
hoverWatcher:SetScript('OnHide',function()
    if hoveredPin then hidePinName(hoveredPin) end
end)
local function handleClick(mouseButton)
    if mouseButton=='LeftButton' then
        local x,y=position()
        local z,now=zone(),GetTime()
        if x>=0 and x<=1 and y>=0 and y<=1 then
            if lastTime and now-lastTime<=0.35 and lastZone==z and math.abs(x-lastX)<0.012 and math.abs(y-lastY)<0.012 then
                lastTime=nil open({zone=z,x=x,y=y}) return true
            end
            lastTime,lastX,lastY,lastZone=now,x,y,z
        end
    else lastTime=nil end
end
function WorldMapButton_OnClick(mouseButton,button)
    if handleClick(mouseButton) then return end
    if WorldMap_GetInstancePinSurface() then return end
    return orig.click(mouseButton,button)
end
function WorldMapFrame_Update()
    orig.update()
    if focus and focus.zone~=zone() then editor:Hide() end
    refresh()
end
