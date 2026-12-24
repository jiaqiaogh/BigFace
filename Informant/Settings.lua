local loader=CreateFrame("Frame")
loader:RegisterEvent("PLAYER_LOGIN")
loader:SetScript("OnEvent",function()
    InformantConfig.menu=InformantConfig.menu or {}
    local db=InformantConfig.menu
    local options={{"all","启用物品信息"},{"show-icon","显示物品图标"},{"show-id","显示物品ID"},{"show-stack","显示堆叠数量"},{"show-usage","显示材料用途"},{"show-vendor","显示商店价格"},{"show-vendor-buy","显示购买价格"},{"show-vendor-sell","显示出售价格"},{"embed","嵌入原生提示框"},{"ILENABLED","聊天物品链接着色"},{"MLENABLED","聊天金钱着色"},{"show-inventory","显示库存数量"}}
    local texture="Interface\\Icons\\INV_Misc_Book_09"
    local big=ModManagement_RegisterMod and ModManagement_RegisterCheckBox and BigFace_SetModVariable and BigFace_Config
    local box,option
    if big then ModManagement_RegisterMod("Informant",texture,"物品数据库","",nil)
    else
        local icon=LittleFeature_CreateMapButton("Informant",texture,"物品数据库")
        LittleFeature_EnableMapPosition(icon,db,225)
        box,option=LittleFeature_CreateMenu("Informant",icon,"物品数据库",db,440)
        icon:SetScript("OnClick",function() GameTooltip:Hide(); if box:IsShown() then box:Hide() else box:Show() end end)
    end
    for i,row in ipairs(options) do
        local key,label=row[1],row[2]
        local chat=key=="ILENABLED" or key=="MLENABLED"
        local enabled
        if chat then enabled=ItemLinkRecolor[key] and ItemLinkRecolor.ENABLED else enabled=Informant.GetFilter(key) end
        local function change(v)
            local on=v==true or v==1
            if chat then ItemLinkRecolor.ENABLED=true; ItemLinkRecolorSavedVars.ENABLED=true; ItemLinkRecolor[key]=on; ItemLinkRecolorSavedVars[key]=on else Informant.SetFilter(key,on) end
        end
        if big then
            ModManagement_RegisterCheckBox("Informant",label,nil,key,enabled and 1 or 0,change)
            BigFace_SetModVariable("Informant",key,enabled and 1 or 0)
        else db[key]=enabled; option(key,label,-43-(i-1)*30,change) end
    end
end)
