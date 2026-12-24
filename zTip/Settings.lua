local loader=CreateFrame("Frame")
loader:RegisterEvent("PLAYER_LOGIN")
loader:SetScript("OnEvent",function()
    zTipSettings=zTipSettings or {}
    local db=zTipSettings
    if db.UseDefault==nil then db.UseDefault=0 end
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
        if BigFace_RegisterTooltipEnhancement then BigFace_RegisterTooltipEnhancement() end
    else
        local icon=LittleFeature_CreateMapButton("zTip",texture,title)
        LittleFeature_EnableMapPosition(icon,db,225)
        local checks={UseDefault=db.UseDefault==1}
        local box,add=LittleFeature_CreateMenu("zTip",icon,title,checks,86)
        add("UseDefault",caption,-43,apply)
        icon:SetScript("OnClick",function()
            GameTooltip:Hide()
            if box:IsShown() then box:Hide() else box:Show() end
        end)
    end
end)
