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
    local entries={}
    for i,opt in ipairs(options) do
        local option=opt
        table.insert(entries,{option.key,option.caption,option.default,function(v) apply(option,v) end})
    end
    LittleFeature_OpenSettings(entries,openDebuffs)
end
local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function()
    BuffMasterSettings = BuffMasterSettings or {}
    for i, option in ipairs(options) do
        if BuffMasterSettings[option.key] == nil then BuffMasterSettings[option.key] = option.default end
    end
    registerSettings()
end)
