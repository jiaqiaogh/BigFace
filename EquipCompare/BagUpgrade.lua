-- Bag equipment score indicators; no changes to bag or tooltip hooks.
local marks,cache,painted={},{},{}
local schedule
local tip=CreateFrame("GameTooltip","EquipCompareBagUpgradeScan",UIParent,"GameTooltipTemplate")
local function itemScore(link)
    return ShaguScore:ItemScore(link)
end
function EquipCompare_InvalidateBagScores() cache={} if schedule then schedule() end end
local function usable(bag,slot)
    tip:SetOwner(UIParent,"ANCHOR_NONE")
    tip:ClearLines()
    tip:SetBagItem(bag,slot)
    local ok=true
    for i=2,tip:NumLines() do
        for _,side in ipairs({"Left","Right"}) do
            local line=getglobal("EquipCompareBagUpgradeScanText"..side..i)
            if line and line:GetText() and line:IsShown() then
                local r,g,b=line:GetTextColor()
                local text=line:GetText()
                if r>=0.8 and g<=0.4 and b<=0.4 and not string.find(text,"耐久") and not string.find(text,"Durability") then ok=false end
            end
        end
    end
    tip:Hide()
    return ok
end
local function equipped(id)
    return itemScore(GetInventoryItemLink("player",id))
end
local function compare(bag,slot,link)
    local score,kind=itemScore(link)
    if not score or not kind or kind=="INVTYPE_BODY" or kind=="INVTYPE_TABARD" then return end
    local label=getglobal(kind)
    local id=label and EquipCompare_ItemTypes[label]
    if not id or id==0 or not usable(bag,slot) then return end
    local current,oldKind=equipped(id)
    if current==nil then return end
    if kind=="INVTYPE_FINGER" or kind=="INVTYPE_TRINKET" then
        local second=equipped(id+1)
        if second==nil then return end
        current=math.min(current,second)
    elseif kind=="INVTYPE_2HWEAPON" then
        local second=equipped(17)
        if second==nil then return end
        current=current+second
    elseif id==17 then
        local _,mainKind=equipped(16)
        if mainKind=="INVTYPE_2HWEAPON" then return end
    end
    if score>current then return 1 elseif score<current then return -1 else return 0 end
end
local function paint(button,bag,slot)
    if not button then return end
    local mark=marks[button]
    local link=GetContainerItemLink(bag,slot)
    local delta
    if link then
        local key=bag..":"..slot
        local record=cache[key]
        if not record or record.link~=link then
            record={link=link,delta=compare(bag,slot,link)}
            cache[key]=record
        end
        delta=record.delta
    end
    local previous=painted[button]
    if previous and previous.delta==delta then return end
    painted[button]={delta=delta}
    if delta==nil then if mark then mark:Hide() end return end
    if not mark then
        mark=button:CreateTexture(nil,"OVERLAY")
        mark:SetPoint("BOTTOMRIGHT",button,"BOTTOMRIGHT",-1,1)
        marks[button]=mark
    end
    mark:SetWidth(16)
    if delta==0 then
        mark:SetTexture("Interface\\PvPRankBadges\\PvPRank04")
        mark:SetTexCoord(0.15,0.85,0.72,0.86)
        mark:SetHeight(4)
        mark:SetVertexColor(1,0.82,0)
    else
        mark:SetTexture("Interface\\PvPRankBadges\\PvPRank03")
        mark:SetHeight(16)
        if delta>0 then mark:SetTexCoord(0,1,1,0) mark:SetVertexColor(0,1,0)
        else mark:SetTexCoord(0,1,0,1) mark:SetVertexColor(1,0,0) end
    end
    mark:Show()
end
local function refresh()
    if not EquipCompare_Enabled then
        for button,mark in pairs(marks) do mark:Hide(); painted[button]=nil end
        return
    end
    for i=1,NUM_CONTAINER_FRAMES or 12 do
        local frame=getglobal("ContainerFrame"..i)
        if frame and frame:IsVisible() then
            local bag=frame:GetID()
            if bag>=0 and bag<=4 then
                for slot=1,GetContainerNumSlots(bag) do
                    local button=getglobal(frame:GetName().."Item"..slot)
                    if button then paint(button,bag,button:GetID()) end
                end
            end
        end
    end
    if OneBag and OneBag.frame and OneBag.frame:IsVisible() and OneBag.frame.bags then
        for bag,slots in pairs(OneBag.frame.bags) do
            if type(bag)=="number" and bag>=0 and bag<=4 then
                for slot=1,GetContainerNumSlots(bag) do paint(slots[slot],bag,slot) end
            end
        end
    end
end
local watcher=CreateFrame("Frame")
watcher:Hide()
schedule=function() watcher:Show() end
watcher:SetScript("OnUpdate",function() watcher:Hide(); refresh() end)
local hooked={}
local function hookShow(frame)
    if not frame or hooked[frame] then return end
    hooked[frame]=true
    local original=frame:GetScript("OnShow")
    frame:SetScript("OnShow",function()
        if original then original() end
        schedule()
    end)
end
local function install()
    for i=1,NUM_CONTAINER_FRAMES or 12 do hookShow(getglobal("ContainerFrame"..i)) end
    if OneBag then hookShow(OneBag.frame) end
end
local original=ContainerFrame_Update
if original then
    ContainerFrame_Update=function(frame)
        original(frame)
        schedule()
    end
end
for _,name in ipairs({"PLAYER_LOGIN","PLAYER_ENTERING_WORLD","ADDON_LOADED","BAG_UPDATE","UNIT_INVENTORY_CHANGED","PLAYER_LEVEL_UP","SKILL_LINES_CHANGED"}) do watcher:RegisterEvent(name) end
watcher:SetScript("OnEvent",function()
    if event=="PLAYER_LOGIN" or event=="PLAYER_ENTERING_WORLD" or event=="ADDON_LOADED" then install() end
    if event=="UNIT_INVENTORY_CHANGED" and arg1=="player" or event=="PLAYER_LEVEL_UP" or event=="SKILL_LINES_CHANGED" or event=="PLAYER_ENTERING_WORLD" then cache={} end
    schedule()
end)
install()
schedule()
