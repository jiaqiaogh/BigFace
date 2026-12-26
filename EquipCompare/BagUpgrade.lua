-- Bag equipment score indicators; no changes to bag or tooltip hooks.
local marks,cache={},{}
local tip=CreateFrame("GameTooltip","EquipCompareBagUpgradeScan",UIParent,"GameTooltipTemplate")
local function itemScore(link)
    if not link then return 0 end
    local _,_,id=string.find(link,"item:(%d+)")
    if not id then return end
    local _,_,itemLink=string.find(link,"(item:%d+:%d+:%d+:%d+)")
    local _,_,quality,_,_,_,_,slot=GetItemInfo(itemLink or tonumber(id))
    local level=ShaguScore.Database[tonumber(id)]
    if not quality or not slot or not level or level<=0 then return end
    return ShaguScore:Calculate(slot,quality,level),slot
end
local function usable(bag,slot)
    tip:SetOwner(UIParent,"ANCHOR_NONE")
    tip:ClearLines()
    tip:SetBagItem(bag,slot)
    local equipment,blocked=EquipCompare_GetUsability(tip)
    local id
    for i=2,tip:NumLines() do
        local line=getglobal(tip:GetName().."TextLeft"..i)
        local text=line and line:GetText()
        if text and EquipCompare_ItemTypes[text] then id=EquipCompare_ItemTypes[text] break end
    end
    tip:Hide()
    return equipment and not blocked,id
end
local function equipped(id)
    return itemScore(GetInventoryItemLink("player",id))
end
local function compare(bag,slot,link)
    local score,kind=itemScore(link)
    if not score or not kind or kind=="INVTYPE_BODY" or kind=="INVTYPE_TABARD" then return end
    local label=getglobal(kind)
    local allowed,tooltipSlot=usable(bag,slot)
    local id=(label and EquipCompare_ItemTypes[label]) or tooltipSlot
    if not allowed or not id or id==0 then return end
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
        if not record or record.link~=link or (record.delta==nil and GetTime()-record.checked>=2) then
            record={link=link,delta=compare(bag,slot,link),checked=GetTime()}
            cache[key]=record
        end
        delta=record.delta
    end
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
    for _,mark in pairs(marks) do mark:Hide() end
    if not EquipCompare_Enabled or not EquipCompare_GetUsability then return end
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
for _,name in ipairs({"PLAYER_ENTERING_WORLD","BAG_UPDATE","UNIT_INVENTORY_CHANGED","PLAYER_LEVEL_UP","SKILL_LINES_CHANGED"}) do watcher:RegisterEvent(name) end
watcher:SetScript("OnEvent",function() cache={} end)
local elapsed=0
watcher:SetScript("OnUpdate",function()
    elapsed=elapsed+arg1
    if elapsed<0.25 then return end
    elapsed=0
    refresh()
end)
