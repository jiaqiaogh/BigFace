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
    if event=="SPELLS_CHANGED" and previous and SpellHelperSettings and SpellHelperSettings.enabled==1 then
        for name,spell in pairs(current) do
            if previous[name] and spell.rank>previous[name].rank then upgrade(name,spell) end
        end
    end
    previous=current
    if event=="PLAYER_LOGIN" then
        SpellHelperSettings=SpellHelperSettings or {}
        LittleFeature_RegisterOptions("LittleFeatureSpellHelper","法术助手",SpellHelperSettings,{
            {"enabled","自动升级法术",1,function() end}
        })
    end
end)
