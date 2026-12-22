function SmartLoot_RegisterSettings()
    local db=SmartLoot.db.profile
    local title="拾取增强"
    local texture="Interface\\Icons\\INV_Misc_Bag_08"
    local function apply(v)
        db.enabled=(v==1 or v==true)
        if db.enabled then SmartLoot:OnEnable() else SmartLoot:OnDisable() end
    end
    local function preview()
        SmartLoot:TestLootDisplay()
    end
    if ModManagement_RegisterMod and ModManagement_RegisterCheckBox and ModManagement_RegisterButton and BigFace_SetModVariable then
        ModManagement_RegisterMod("SmartLoot",texture,title,"",nil)
        ModManagement_RegisterCheckBox("SmartLoot",title,nil,"Enabled",1,apply)
        BigFace_SetModVariable("SmartLoot","Enabled",db.enabled and 1 or 0)
        ModManagement_RegisterButton("SmartLoot","显示模拟窗口",preview)
    else
        local icon=LittleFeature_CreateMapButton("SmartLoot",texture,title)
        LittleFeature_EnableMapPosition(icon,db,225)
        local checks={Enabled=db.enabled}
        local box,add=LittleFeature_CreateMenu("SmartLoot",icon,title,checks,120)
        add("Enabled",title,-43,apply)
        local button=CreateFrame("Button","SmartLootPreviewButton",box,"UIPanelButtonTemplate")
        button:SetWidth(206)
        button:SetHeight(25)
        button:SetPoint("BOTTOM",box,"BOTTOM",0,14)
        button:SetText("显示模拟窗口")
        button:SetScript("OnClick",function() box:Hide(); preview() end)
        icon:SetScript("OnClick",function()
            GameTooltip:Hide()
            if box:IsShown() then box:Hide() else box:Show() end
        end)
    end
    apply(db.enabled)
end
