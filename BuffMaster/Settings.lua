-- Shared settings and optional BigFace registration.
local options = {}
function BuffMaster_RegisterMod(mod, texture, title, description, callback) end
function BuffMaster_RegisterCheckBox(mod, caption, tooltip, key, default, callback)
    table.insert(options, {caption=caption, key=key, default=default, callback=callback})
end
local function apply(option, value)
    BuffMasterSettings[option.key] = value
    option.callback(value)
end
local function openDebuffs()
    if BuffMaster_OpenDebuffOptions then BuffMaster_OpenDebuffOptions() end
end
local function registerSettings()
    local db=BuffMasterSettings
    local texture="Interface\\Icons\\Spell_Nature_BloodLust"
    if ModManagement_RegisterMod and ModManagement_RegisterCheckBox and ModManagement_RegisterButton and BigFace_SetModVariable and BigFace_Config then
        ModManagement_RegisterMod("BuffMaster",texture,"CD显示","",nil)
        for _,opt in ipairs(options) do
            local option=opt
            ModManagement_RegisterCheckBox("BuffMaster",option.caption,nil,option.key,db[option.key],function(v) apply(option,v) end)
            BigFace_SetModVariable("BuffMaster",option.key,db[option.key])
            apply(option,db[option.key])
        end
        ModManagement_RegisterButton("BuffMaster","DEBUFF 设置",openDebuffs)
    else
        local icon=LittleFeature_CreateMapButton("BuffMaster",texture,"CD显示")
        LittleFeature_EnableMapPosition(icon,db,225)
        local checks={}
        local box,add=LittleFeature_CreateMenu("BuffMaster",icon,"CD显示",checks,92+29*table.getn(options))
        box:SetWidth(360)
        for i,opt in ipairs(options) do
            local option=opt
            apply(option,db[option.key])
            checks[option.key]=db[option.key]==1
            add(option.key,option.caption,-43-(i-1)*29,function(v) apply(option,v and 1 or 0) end)
        end
        local advanced=CreateFrame("Button","BuffMasterAdvanced",box,"UIPanelButtonTemplate")
        advanced:SetWidth(206); advanced:SetHeight(25)
        advanced:SetPoint("BOTTOM",box,"BOTTOM",0,14)
        advanced:SetText("DEBUFF 设置")
        advanced:SetScript("OnClick",function() box:Hide(); openDebuffs() end)
        icon:SetScript("OnClick",function()
            GameTooltip:Hide()
            if box:IsShown() then box:Hide() else box:Show() end
        end)
    end
end
local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function()
    BuffMasterSettings = BuffMasterSettings or {}
    BuffMaster_RegisterCheckBox("BuffMaster","显示目标DEBUFF时间",nil,"EnableTargetDebuffTime",1,function(v)
        if BuffMaster_RefreshDebuffDisplay then BuffMaster_RefreshDebuffDisplay() end
    end)
    BuffMaster_RegisterCheckBox("BuffMaster","显示技能冷却时间",nil,"EnableCooldownCount",1,function(v)
        if BuffMaster_SetSkillCooldown then BuffMaster_SetSkillCooldown(v) end
    end)
    
    for i, option in ipairs(options) do
        if BuffMasterSettings[option.key] == nil then BuffMasterSettings[option.key] = option.default end
    end
    registerSettings()
end)
