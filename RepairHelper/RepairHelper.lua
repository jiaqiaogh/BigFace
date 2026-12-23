local enabled, damaged
local originalClick, originalCost
local slots = {"HeadSlot","ShoulderSlot","ChestSlot","WaistSlot","LegsSlot","FeetSlot","WristSlot","HandsSlot","MainHandSlot","SecondaryHandSlot","RangedSlot"}
local locale = GetLocale()
local weapon, armor, parts
if locale == "zhCN" then
    weapon, armor, parts = "武器", "护甲", {"头部","肩部","胸部","手腕","手","腰部","腿部","脚"}
elseif locale == "zhTW" then
    weapon, armor, parts = "武器", "護甲", {"頭部","肩部","胸部","手腕","手","腰部","腿部","腳"}
else
    weapon, armor, parts = "Weapon", "Armor", {"Head","Shoulder","Chest","Wrist","Hands","Waist","Legs","Feet"}
end
local armorParts = {}
for _, part in ipairs(parts) do armorParts[part] = true end

local function report(cost)
    if not cost or cost <= 0 then return end
    local gold = math.floor(cost/10000)
    local silver = math.floor(math.mod(cost,10000)/100)
    local copper = math.mod(cost,100)
    local message
    if gold > 0 then message = string.format("你在修理上面花费了%d金币%d银币%d铜币。",gold,silver,copper)
    elseif silver > 0 then message = string.format("你在修理上面花费了%d银币%d铜币。",silver,copper)
    else message = string.format("你在修理上面花费了%d铜币。",copper) end
    ChatFrame1:AddMessage(message,1,1,0)
end

local function scan()
    damaged = {}
    for slot in pairs(INVENTORY_ALERT_STATUS_SLOTS) do
        if INVENTORY_ALERT_COLORS[GetInventoryAlertStatus(slot)] then
            table.insert(damaged,slot)
        end
    end
end

local function repairBags()
    if not MerchantFrame:IsVisible() then return end
    if not InRepairMode() then ShowRepairCursor() end
    for bag=0,NUM_BAG_FRAMES do
        for slot=GetContainerNumSlots(bag),1,-1 do
            local link = GetContainerItemLink(bag,slot)
            if link then
                local _,_,id = string.find(link,"|Hitem:(%d+):")
                if id then
                    local _,_,quality,_,_,kind,subtype = GetItemInfo(tonumber(id))
                    if quality and quality >= 2 and (kind == weapon or (kind == armor and armorParts[subtype])) and InRepairMode() then
                        UseContainerItem(bag,slot)
                    end
                end
            end
        end
    end
    HideRepairCursor()
end

StaticPopupDialogs["REPAIR_CONFIRM"] = {
    text = "你可以选择仅仅修理背包里的装备或者身上的装备。你想修理哪一部分装备？",
    button1 = "修理背包装备",
    button2 = "修理身上装备",
    OnAccept = repairBags,
    OnCancel = function()
        local _,canRepair = originalCost()
        if canRepair then RepairAllItems(); PlaySound("ITEM_REPAIR") end
    end,
    OnShow = function()
        local _,canRepair = originalCost()
        local button = getglobal(this:GetName().."Button2")
        if canRepair then button:Enable() else button:Disable() end
    end,
    OnHide = function() getglobal(this:GetName().."Button2"):Enable() end,
    timeout = 0, whileDead = 1, hideOnEscape = 1
}

local function showConfirm() StaticPopup_Show("REPAIR_CONFIRM") end
local function repairCost()
    local cost = originalCost()
    return cost,1
end

local function apply()
    if RepairHelper_Config.EnableRepairHelper and not enabled then
        RepairHelperFrame:RegisterEvent("UPDATE_INVENTORY_ALERTS")
        RepairHelperFrame:RegisterEvent("MERCHANT_SHOW")
        RepairHelperFrame:RegisterEvent("MERCHANT_CLOSED")
        scan()
        originalClick = MerchantRepairAllButton:GetScript("OnClick")
        MerchantRepairAllButton:SetScript("OnClick",showConfirm)
        originalCost = GetRepairAllCost
        GetRepairAllCost = repairCost
        enabled = true
    elseif not RepairHelper_Config.EnableRepairHelper and enabled then
        RepairHelperFrame:UnregisterEvent("UPDATE_INVENTORY_ALERTS")
        RepairHelperFrame:UnregisterEvent("MERCHANT_SHOW")
        RepairHelperFrame:UnregisterEvent("MERCHANT_CLOSED")
        MerchantRepairAllButton:SetScript("OnClick",originalClick)
        GetRepairAllCost = originalCost
        originalClick,originalCost,enabled = nil,nil,nil
    end
end

function RepairHelper_OnEvent(event)
    if event == "UPDATE_INVENTORY_ALERTS" then scan()
    elseif event == "MERCHANT_CLOSED" then StaticPopup_Hide("REPAIR_CONFIRM")
    elseif event == "MERCHANT_SHOW" and enabled and CanMerchantRepair() then
        if RepairHelper_Config.RepairHelper_RepairAll then
            local cost = GetRepairAllCost()
            if cost then RepairAllItems(); report(cost) end
        elseif RepairHelper_Config.AutoRepairDurability then
            local total = 0
            for _,index in ipairs(damaged or {}) do
                if slots[index] then
                    local slot = GetInventorySlotInfo(slots[index])
                    local found,_,cost = RepairHelperTooltip:SetInventoryItem("player",slot)
                    if found and cost then
                        ShowRepairCursor()
                        PickupInventoryItem(slot)
                        total = total + cost
                    end
                end
            end
            HideRepairCursor()
            report(total)
            damaged = {}
        end
    end
end

local options = {
    {"EnableRepairHelper","开启修理助手"},
    {"AutoRepairDurability","自动修理身上破损的装备"},
    {"RepairHelper_RepairAll","自动修理身上所有的装备"}
}

function RepairHelper_ShowOptions()
    if RepairHelperOptionFrame:GetParent() == ModManagementFrame then
        RepairHelperOptionFrame:ClearAllPoints()
        RepairHelperOptionFrame:SetPoint("TOPLEFT",ModManagementFrame,"TOPLEFT",300,-70)
        RepairHelperOptionFrame:SetFrameStrata("TOOLTIP")
        RepairHelperOptionFrame:SetFrameLevel(100)
    end
    for i,option in ipairs(options) do
        getglobal("RepairHelperOption"..i):SetChecked(RepairHelper_Config[option[1]])
    end
end

local function registerSettings()
    local texture = "Interface\\Icons\\Racial_Dwarf_FindTreasure"
    for i,option in ipairs(options) do
        local button = CreateFrame("CheckButton","RepairHelperOption"..i,RepairHelperOptionFrame,"RepairHelperOptionCheckButtonTemplate")
        button:SetPoint("TOPLEFT",RepairHelperOptionFrame,"TOPLEFT",3,-(i-1)*30)
        getglobal(button:GetName().."Text"):SetText(option[2])
        button.key = option[1]
        button:SetScript("OnClick",function()
            RepairHelper_Config[this.key] = this:GetChecked() and 1 or nil
            apply()
        end)
    end
    if ModManagement_RegisterMod and ModManagementFrame then
        ModManagement_RegisterMod("RepairHelper",texture,"修理助手","",nil,"RepairHelperOptionFrame")
    else
        local panel=CreateFrame("Frame","RepairHelperStandaloneSettings",UIParent)
        panel:SetWidth(300); panel:SetHeight(150)
        panel:SetPoint("CENTER",UIParent,"CENTER",0,0)
        panel:SetFrameStrata("DIALOG"); panel:EnableMouse(1)
        panel:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",edgeFile="Interface\\DialogFrame\\UI-DialogBox-Border",tile=true,tileSize=32,edgeSize=32,insets={left=8,right=8,top=8,bottom=8}})
        local close=CreateFrame("Button","RepairHelperStandaloneClose",panel,"UIPanelCloseButton")
        close:SetPoint("TOPRIGHT",panel,"TOPRIGHT",-5,-5)
        close:SetScript("OnClick",function() panel:Hide() end)
        RepairHelperOptionFrame:SetParent(panel)
        RepairHelperOptionFrame:ClearAllPoints()
        RepairHelperOptionFrame:SetPoint("TOPLEFT",panel,"TOPLEFT",15,-25)
        panel:Hide()
        RepairHelperOptionFrame:Show()
        local icon=RepairHelper_CreateMapButton("RepairHelper",texture,"修理助手")
        RepairHelper_EnableMapPosition(icon,RepairHelper_Config,225)
        icon:SetScript("OnClick",function() if panel:IsShown() then panel:Hide() else panel:Show() end end)
    end
end

local init=CreateFrame("Frame")
init:RegisterEvent("PLAYER_LOGIN")
init:SetScript("OnEvent",function()
    init:UnregisterEvent("PLAYER_LOGIN")
    RepairHelper_Config = RepairHelper_Config or {}
    apply()
    registerSettings()
end)
