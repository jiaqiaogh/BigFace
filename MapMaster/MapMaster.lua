-- MapMaster entry points. Reuses the public BigFace InfoBar and settings API.
local done=false
local watcher=CreateFrame("Frame")
watcher:RegisterEvent("PLAYER_ENTERING_WORLD")
watcher:SetScript("OnEvent",function()
    if done then return end
    done=true
    -- Atlas remains the sole minimap entry, with or without BigFace.
    if AtlasButtonFrame then
        if AtlasOptions then AtlasOptions.AtlasButtonShown=true end
        AtlasButtonFrame:Show()
    end
    if AtlasLootMinimapButtonFrame then AtlasLootMinimapButtonFrame:Hide() end
    if IsAddOnLoaded("BigFace") and BigFace_InfoBar_Register then
        local button=CreateFrame("Button","MapMasterInfoBarButton",UIParent)
        button:SetWidth(18) button:SetHeight(22)
        button:RegisterForClicks("LeftButtonUp")
        local label=button:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
        label:SetPoint("CENTER",button,"CENTER",0,0)
        label:SetText("传")
        button:SetWidth(math.max(18,label:GetStringWidth()))
        local function syncState()
            if BossTeleportFrame and BossTeleportFrame:IsShown() then
                label:SetTextColor(1,1,1)
            else
                label:SetTextColor(0.5,0.5,0.5)
            end
        end
        button:SetScript("OnEnter",function()
            label:SetTextColor(1,1,0.5)
            GameTooltip:SetOwner(button,"ANCHOR_BOTTOM")
            GameTooltip:SetText("快速传送",0,1,0)
            GameTooltip:AddLine("左键打开或关闭传送列表",1,1,1)
            GameTooltip:Show()
        end)
        button:SetScript("OnLeave",function()
            syncState()
            GameTooltip:Hide()
        end)
        button:SetScript("OnClick",function() MapMaster_ToggleTeleportList() end)
        if BossTeleportFrame then
            local originalShow=BossTeleportFrame:GetScript("OnShow")
            local originalHide=BossTeleportFrame:GetScript("OnHide")
            BossTeleportFrame:SetScript("OnShow",function()
                if originalShow then originalShow() end
                syncState()
            end)
            BossTeleportFrame:SetScript("OnHide",function()
                if originalHide then originalHide() end
                syncState()
            end)
        end
        syncState()
        BigFace_InfoBar_Register("地图传送","RIGHT",button)
        if ModManagement_RegisterMod and ModManagement_RegisterButton then
            ModManagement_RegisterMod("地图大师","Interface\\Icons\\INV_Misc_Map_01","地图大师","",nil)
            ModManagement_RegisterButton("地图大师","世界地图",function() ToggleWorldMap() end)
            ModManagement_RegisterButton("地图大师","副本地图",function() Atlas_Toggle() end)
            ModManagement_RegisterButton("地图大师","快速传送",function() MapMaster_ToggleTeleportList() end)
            ModManagement_RegisterButton("地图大师","插件设置",function() AtlasOptions_Toggle() end)
        end
    end
end)
