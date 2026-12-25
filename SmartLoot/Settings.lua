local function SmartLoot_CreatePreviewSlider(parent)
    local self = SmartLoot
    local slider = CreateFrame("Slider", "SmartLootPreviewCount", parent, "OptionsSliderTemplate")
    slider:SetWidth(174)
    slider:SetHeight(16)
    slider:SetPoint("TOP", parent, "TOP", 0, -18)
    slider:SetMinMaxValues(1, 4)
    slider:SetValueStep(1)
    local counts = {1, 5, 10, 30}
    local label = getglobal("SmartLootPreviewCountText")
    getglobal("SmartLootPreviewCountLow"):SetText("1")
    getglobal("SmartLootPreviewCountHigh"):SetText("30")
    slider:SetValue(4)
    label:SetText("模拟物品：30")
    slider:SetScript("OnValueChanged", function()
        local index = math.floor(arg1 + 0.5)
        label:SetText("模拟物品："..counts[index])
        self.previewCount = counts[index]
        if self.preview and self.frame:IsShown() then self:TestLootDisplay(counts[index]) end
    end)
end

function SmartLoot_RegisterSettings()
    local db=SmartLoot.db.profile
    local title="拾取增强"
    local texture="Interface\\Icons\\INV_Misc_Bag_08"
    local icon=LittleFeature_CreateMapButton("SmartLoot",texture,title)
    LittleFeature_EnableMapPosition(icon,db,225)
    icon:RegisterForClicks("LeftButtonUp","RightButtonUp")
    local menu
    icon:SetScript("OnClick",function()
        GameTooltip:Hide()
        if arg1=="RightButton" and menu then
            if menu:IsShown() then menu:Hide() else menu:Show() end
        elseif SmartLoot.announceModule then
            SmartLoot.announceModule:ToggleConfigPanel()
        end
    end)
    local function apply(v)
        db.enabled=(v==1 or v==true)
        if db.enabled then SmartLoot:OnEnable() else SmartLoot:OnDisable() end
    end
    local function preview()
        SmartLoot:TestLootDisplay()
    end
    if ModManagement_RegisterMod and ModManagement_RegisterCheckBox and ModManagement_RegisterButton and BigFace_SetModVariable then
        local panel = CreateFrame("Frame","SmartLootPreviewSettings",UIParent)
        panel:SetWidth(206); panel:SetHeight(55); panel:Hide()
        SmartLoot_CreatePreviewSlider(panel)
        panel:SetScript("OnShow", function()
            panel:SetFrameStrata(ModManagementFrame:GetFrameStrata())
            panel:SetFrameLevel(ModManagementFrame:GetFrameLevel()+10)
        end)
        panel:SetScript("OnUpdate", function()
            local button = getglobal("ModOptionCommandButton1")
            if button and button.mod == "SmartLoot" and button:IsVisible() then
                panel:ClearAllPoints()
                panel:SetPoint("TOPLEFT",button,"BOTTOMLEFT",0,-6)
                local slider = getglobal("SmartLootPreviewCount")
                slider:ClearAllPoints()
                slider:SetPoint("TOPLEFT",panel,"TOPLEFT",0,-18)
                slider:SetFrameLevel(panel:GetFrameLevel()+1)
                slider:Show()
            end
        end)
        ModManagement_RegisterMod("SmartLoot",texture,title,"",nil,{frame="SmartLootPreviewSettings",offsetx=300,offsety=-140})
        ModManagement_RegisterCheckBox("SmartLoot",title,nil,"Enabled",1,apply)
        BigFace_SetModVariable("SmartLoot","Enabled",db.enabled and 1 or 0)
        ModManagement_RegisterButton("SmartLoot","显示模拟窗口",preview)
    else
        local checks={Enabled=db.enabled}
        local box,add=LittleFeature_CreateMenu("SmartLoot",icon,title,checks,175)
        menu=box
        add("Enabled",title,-43,apply)
        local button=CreateFrame("Button","SmartLootPreviewButton",box,"UIPanelButtonTemplate")
        button:SetWidth(206)
        button:SetHeight(25)
        button:SetPoint("TOP",box,"TOP",0,-75)
        local panel = CreateFrame("Frame",nil,box)
        panel:SetWidth(206); panel:SetHeight(55)
        panel:SetPoint("TOP",button,"BOTTOM",0,-4)
        SmartLoot_CreatePreviewSlider(panel)
        button:SetText("显示模拟窗口")
        button:SetScript("OnClick",function() preview() end)
    end
    apply(db.enabled)
end
