local loader=CreateFrame("Frame")
loader:RegisterEvent("PLAYER_LOGIN")
loader:SetScript("OnEvent",function()
    zTipSettings=zTipSettings or {}
    local db=zTipSettings
    if db.UseDefault==nil then db.UseDefault=0 end
    if db.TooltipEnhancement==nil then
        db.TooltipEnhancement=1
        if BigFace_GetModVariable then
            local saved=BigFace_GetModVariable("zTip","鼠标信息提示框美化")
            if saved==0 or saved==1 then db.TooltipEnhancement=saved end
        end
    end
    local function applyEnhancement(v)
        db.TooltipEnhancement=(v==1 or v==true) and 1 or 0
        if db.TooltipEnhancement==0 and BigFace_SetModVariable then BigFace_SetModVariable("zTip","鼠标信息提示框美化",0) end
        zTip_ApplyTooltipEnhancement(db.TooltipEnhancement)
    end
    local texture="Interface\\Icons\\INV_Misc_Note_01"
    local title="鼠标提示"
    local caption="使用默认鼠标提示"
    local function apply(v)
        db.UseDefault=(v==1 or v==true) and 1 or 0
        zTip_ApplyDefault()
    end
    if ModManagement_RegisterMod and ModManagement_RegisterCheckBox and BigFace_SetModVariable then
        ModManagement_RegisterMod("zTip",texture,title,"",nil)
        ModManagement_RegisterCheckBox("zTip",caption,nil,"UseDefault",0,apply)
        BigFace_SetModVariable("zTip","UseDefault",db.UseDefault)
        ModManagement_RegisterCheckBox("zTip","鼠标信息提示框美化",nil,"鼠标信息提示框美化",1,applyEnhancement)
        BigFace_SetModVariable("zTip","鼠标信息提示框美化",db.TooltipEnhancement)
    else
        local icon=LittleFeature_CreateMapButton("zTip",texture,title)
        LittleFeature_EnableMapPosition(icon,db,225)
        local checks={UseDefault=db.UseDefault==1,TooltipEnhancement=db.TooltipEnhancement==1}
        local box,add=LittleFeature_CreateMenu("zTip",icon,title,checks,112)
        add("UseDefault",caption,-43,apply)
        add("TooltipEnhancement","鼠标信息提示框美化",-69,applyEnhancement)
        icon:SetScript("OnClick",function()
            GameTooltip:Hide()
            if box:IsShown() then box:Hide() else box:Show() end
        end)
    end
    zTip_ApplyTooltipEnhancement(db.TooltipEnhancement)
end)
