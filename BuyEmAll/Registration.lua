local loader=CreateFrame("Frame")
loader:RegisterEvent("PLAYER_LOGIN")
loader:SetScript("OnEvent",function()
    BuyEmAllSettings=BuyEmAllSettings or {}
    local title="购买增强"
    local description="按住Shift键可批量购买物品"
    local texture="Interface\\Icons\\INV_Misc_Coin_01"
    if ModManagement_RegisterMod and ModManagement_RegisterStatic then
        ModManagement_RegisterMod("BuyEmAll",texture,title,"",description)
        ModManagement_RegisterStatic("BuyEmAll",description)
    else
        local icon=LittleFeature_CreateMapButton("BuyEmAll",texture,title)
        LittleFeature_EnableMapPosition(icon,BuyEmAllSettings,225)
        icon:SetScript("OnEnter",function()
            GameTooltip:SetOwner(icon,"ANCHOR_LEFT")
            GameTooltip:SetText(title)
            GameTooltip:AddLine(description,1,1,1)
            GameTooltip:Show()
        end)
    end
end)
