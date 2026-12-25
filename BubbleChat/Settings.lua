local loader=CreateFrame("Frame")
loader:RegisterEvent("PLAYER_LOGIN")
loader:SetScript("OnEvent",function()
    BubbleChatDB=BubbleChatDB or {}
    local db=BubbleChatDB
    if db.enabled==nil then db.enabled=true end
    local function apply(v)
        db.enabled=(v==1 or v==true)
        BubbleChat_Toggle(db.enabled)
    end
    local title="组队聊天泡泡"
    local texture="Interface\\Icons\\INV_Letter_15"
    if ModManagement_RegisterMod and ModManagement_RegisterCheckBox and BigFace_SetModVariable then
        if not (ModManagement10110011101110000001000 and ModManagement10110011101110000001000["ChatMOD"]) then
            ModManagement_RegisterMod("ChatMOD",texture,"聊天框增强","",nil)
        end
        ModManagement_RegisterCheckBox("ChatMOD","显示组队聊天泡泡",nil,"BubbleChatEnabled",db.enabled and 1 or 0,apply)
        BigFace_SetModVariable("ChatMOD","BubbleChatEnabled",db.enabled and 1 or 0)
    else
        local icon=LittleFeature_CreateMapButton("BubbleChat",texture,title)
        LittleFeature_EnableMapPosition(icon,db,225)
        local checks={enabled=db.enabled}
        local box,option=LittleFeature_CreateMenu("BubbleChat",icon,title,checks,115)
        option("enabled","显示组队聊天泡泡",-43,apply)
        icon:SetScript("OnClick",function()
            GameTooltip:Hide()
            if box:IsShown() then box:Hide() else box:Show() end
        end)
    end
    apply(db.enabled)
end)
