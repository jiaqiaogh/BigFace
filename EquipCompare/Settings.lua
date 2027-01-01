local loader=CreateFrame("Frame")
loader:RegisterEvent("PLAYER_LOGIN")
loader:SetScript("OnEvent",function()
    EquipCompareSettings=EquipCompareSettings or {}
    local db=EquipCompareSettings
    if db.statDifference==nil then db.statDifference=true end
    local function changeDifference(v)
        db.statDifference=(v==1 or v==true)
        EquipCompare_Recheck=true
    end
    if EquipCompare_Enabled==nil then EquipCompare_Enabled=true end
    if EquipCompare_Enabled==0 then EquipCompare_Enabled=false end
    EquipCompare_Toggle(EquipCompare_Enabled)
    local function change(v)
        EquipCompare_Toggle(v==1 or v==true)
        EquipCompare_InvalidateBagScores()
    end
    local function changePanel(v)
        STATCOMPARE_Toggle(v==1 or v==true)
    end
    if db.attributeScore==nil then db.attributeScore=true end
    local function changeScore(v)
        db.attributeScore=(v==1 or v==true)
        ShaguScore:RefreshScores()
    end
    if db.classIcon==nil then db.classIcon=false end
    local function changeClassIcon(v)
        db.classIcon=(v==1 or v==true)
        EquipCompare_RefreshClassMarks()
    end
    local panelEnabled=StatCompare_enable==1
    local texture="Interface\\Icons\\INV_Chest_Chain_04"
    if ModManagement_RegisterMod and ModManagement_RegisterCheckBox and BigFace_SetModVariable and BigFace_Config then
        local enabled=EquipCompare_Enabled and 1 or 0
        ModManagement_RegisterMod("EquipCompare",texture,"装备对比","",nil)
        ModManagement_RegisterCheckBox("EquipCompare","自动比较装备",nil,"enabled",enabled,change)
        BigFace_SetModVariable("EquipCompare","enabled",enabled)
        ModManagement_RegisterCheckBox("EquipCompare","显示属性差值",nil,"statDifference",db.statDifference and 1 or 0,changeDifference)
        BigFace_SetModVariable("EquipCompare","statDifference",db.statDifference and 1 or 0)
        ModManagement_RegisterCheckBox("EquipCompare","显示装备统计面板",nil,"statPanel",panelEnabled and 1 or 0,changePanel)
        BigFace_SetModVariable("EquipCompare","statPanel",panelEnabled and 1 or 0)
        ModManagement_RegisterCheckBox("EquipCompare","职业属性评分",nil,"attributeScore",db.attributeScore and 1 or 0,changeScore)
        BigFace_SetModVariable("EquipCompare","attributeScore",db.attributeScore and 1 or 0)
        ModManagement_RegisterCheckBox("EquipCompare","使用原生职业图标","关闭时使用职业色圆形X","classIcon",db.classIcon and 1 or 0,changeClassIcon)
        BigFace_SetModVariable("EquipCompare","classIcon",db.classIcon and 1 or 0)
        ModManagement_RegisterButton("EquipCompare","切换评分定位",function() ShaguScore:CycleRole(); GameTooltip:SetOwner(UIParent,"ANCHOR_CURSOR"); GameTooltip:SetText("评分定位："..ShaguScore:RoleName()); GameTooltip:Show() end)
    else
        local icon=LittleFeature_CreateMapButton("EquipCompare",texture,"装备对比")
        LittleFeature_EnableMapPosition(icon,db,225)
        local checks={enabled=EquipCompare_Enabled and true or false,statDifference=db.statDifference,statPanel=panelEnabled,attributeScore=db.attributeScore,classIcon=db.classIcon}
        local box,option=LittleFeature_CreateMenu("EquipCompare",icon,"装备对比",checks,235)
        option("enabled","自动比较装备",-43,function(v) change(v) end)
        option("statDifference","显示属性差值",-73,changeDifference)
        option("statPanel","显示装备统计面板",-103,changePanel)
        option("attributeScore","职业属性评分",-133,changeScore)
        option("classIcon","使用原生职业图标",-163,changeClassIcon)
        local role=CreateFrame("Button",nil,box,"UIPanelButtonTemplate")
        role:SetWidth(240); role:SetHeight(24); role:SetPoint("TOPLEFT",box,"TOPLEFT",18,-196)
        role:SetText("评分定位："..ShaguScore:RoleName())
        role:SetScript("OnClick",function() ShaguScore:CycleRole(); role:SetText("评分定位："..ShaguScore:RoleName()) end)
        icon:SetScript("OnClick",function()
            GameTooltip:Hide()
            if box:IsShown() then box:Hide() else box:Show() end
        end)
    end
end)
