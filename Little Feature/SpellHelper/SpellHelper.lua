-- Standalone adaptation of Lern2Spell (Tekkub Stoutwrithe).
-- Native WoW 1.12 spellbook and action tooltip APIs.
local frame=CreateFrame("Frame")
local tip=CreateFrame("GameTooltip","LittleFeatureSpellHelperTooltip",UIParent,"GameTooltipTemplate")
local previous
local function rankNumber(rank)
    local _,_,n=string.find(rank or "", "(%d+)")
    return tonumber(n) or 0
end
local function spellList()
    local list={}
    local i=1
    while true do
        local name,rank=GetSpellName(i,BOOKTYPE_SPELL)
        if not name then break end
        local n=rankNumber(rank)
        if not list[name] or n>list[name].rank then
            list[name]={rank=n,index=i}
        end
        i=i+1
    end
    return list
end
local queue, buttons = {}, {}
local function refreshIcons()
    for i=1,4 do
        local button=buttons[i]
        local entry=queue[i]
        button.entry=entry
        if entry then
            button.icon:SetTexture(entry.texture)
            button:Show()
        else button:Hide() end
    end
end
local function dismiss(button, pickup)
    local entry=button.entry
    if not entry then return end
    if pickup then
        local spell=spellList()[entry.name]
        if not spell or CursorHasItem() or CursorHasSpell() then return end
        PickupSpell(spell.index,BOOKTYPE_SPELL)
        if not CursorHasSpell() then return end
    end
    table.remove(queue,button:GetID())
    GameTooltip:Hide()
    refreshIcons()
end
local panel=CreateFrame("Frame","LittleFeatureSpellHelperIcons",UIParent)
panel:SetWidth(160); panel:SetHeight(40)
panel:SetPoint("CENTER",UIParent,"CENTER",0,-150)
panel:SetFrameStrata("LOW")
for i=1,4 do
    local button=CreateFrame("Button","LittleFeatureSpellHelperIcon"..i,panel)
    button:SetID(i); button:SetWidth(37); button:SetHeight(37)
    button:SetPoint("LEFT",panel,"LEFT",(i-1)*40,0)
    button.icon=button:CreateTexture(nil,"ARTWORK")
    button.icon:SetAllPoints(button)
    button:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square")
    button:RegisterForClicks("LeftButtonUp","RightButtonUp")
    button:RegisterForDrag("LeftButton")
    button:SetScript("OnClick",function() dismiss(this,arg1~="RightButton") end)
    button:SetScript("OnDragStart",function() dismiss(this,true) end)
    button:SetScript("OnEnter",function()
        local entry=this.entry
        if not entry then return end
        local spell=spellList()[entry.name]
        if spell then
            GameTooltip:SetOwner(this,"ANCHOR_RIGHT")
            GameTooltip:SetSpell(spell.index,BOOKTYPE_SPELL)
            GameTooltip:Show()
        end
    end)
    button:SetScript("OnLeave",function() GameTooltip:Hide() end)
    buttons[i]=button
    button:Hide()
end
local function notifySpell(name,spell)
    if IsSpellPassive and IsSpellPassive(spell.index,BOOKTYPE_SPELL) then return end
    for i=table.getn(queue),1,-1 do
        if queue[i].name==name then table.remove(queue,i) end
    end
    table.insert(queue,{name=name,texture=GetSpellTexture(spell.index,BOOKTYPE_SPELL)})
    refreshIcons()
end
local function upgrade(name,spell)
    if CursorHasItem() or CursorHasSpell() or (CursorHasMoney and CursorHasMoney()) then return end
    for slot=1,120 do
        if HasAction(slot) and not GetActionText(slot) then
            tip:SetOwner(UIParent,"ANCHOR_NONE")
            tip:ClearLines()
            tip:SetAction(slot)
            local left=getglobal("LittleFeatureSpellHelperTooltipTextLeft1")
            local right=getglobal("LittleFeatureSpellHelperTooltipTextRight1")
            local oldName=left and left:GetText()
            local oldRank=right and right:GetText()
            if oldName==name and oldRank and rankNumber(oldRank)>0 and rankNumber(oldRank)<spell.rank then
                PickupSpell(spell.index,BOOKTYPE_SPELL)
                if CursorHasSpell() then
                    PlaceAction(slot)
                    ClearCursor()
                    DEFAULT_CHAT_FRAME:AddMessage("升级按钮 #"..slot.." - "..name)
                end
            end
        end
    end
    tip:Hide()
end
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("SPELLS_CHANGED")
frame:SetScript("OnEvent",function()
    local current=spellList()
    if event=="SPELLS_CHANGED" and previous and SpellHelperSettings then
        for name,spell in pairs(current) do
            local old=previous[name]
            if not old or spell.rank>old.rank then
                if SpellHelperSettings.showIcons==1 then notifySpell(name,spell) end
                if old and SpellHelperSettings.enabled==1 then upgrade(name,spell) end
            end
        end
    end
    previous=current
    if event=="PLAYER_LOGIN" then
        SpellHelperSettings=SpellHelperSettings or {}
        LittleFeature_RegisterOptions("LittleFeatureSpellHelper","法术助手",SpellHelperSettings,{
            {"enabled","自动升级法术",1,function() end},
            {"showIcons","显示新学法术图标",1,function(value) if value~=1 then queue={}; refreshIcons() end end}
        })
    end
end)
