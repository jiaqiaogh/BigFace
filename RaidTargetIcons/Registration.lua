local loader=CreateFrame("Frame")
loader:RegisterEvent("PLAYER_LOGIN")
loader:SetScript("OnEvent",function()
    RaidTargetIconsSettings=RaidTargetIconsSettings or {}
    local title="队长标记"
    local description="组队模式下双击目标进行标记"
    local texture="Interface\\Icons\\Ability_Hunter_MarkedForDeath"
    if ModManagement_RegisterMod and ModManagement_RegisterStatic then
        ModManagement_RegisterMod("RaidTargetIcons",texture,title,"",nil)
        ModManagement_RegisterStatic("RaidTargetIcons",description)
    else
        local icon=LittleFeature_CreateMapButton("RaidTargetIcons",texture,title)
        LittleFeature_EnableMapPosition(icon,RaidTargetIconsSettings,225)
        icon:SetScript("OnEnter",function()
            GameTooltip:SetOwner(icon,"ANCHOR_LEFT")
            GameTooltip:SetText(title)
            GameTooltip:AddLine(description,1,1,1)
            GameTooltip:Show()
        end)
    end
end)
