local function protectedItemID(link)
    if not link then return end
    local _, _, id = string.find(link, "item:(%d+)")
    return id
end

local function isProtected(link)
    local db = SellerHelper_Config
    local id = protectedItemID(link)
    if not db or not db.EnableProtectedItems or not id then return end
    if db.ProtectedItems and db.ProtectedItems[id] then return true end
    local _, _, name = string.find(link, "|h%[(.-)%]|h")
    if not name then return end
    name = string.lower(name)
    for keyword in pairs(db.ProtectedKeywords or {}) do
        if string.find(name, keyword, 1, true) then return true end
    end
end

local function sellUnprotectedBagItem(bag, slot)
    local link = GetContainerItemLink(bag, slot)
    if link and not isProtected(link) then UseContainerItem(bag, slot) end
end

local SellerHelper_Apply
local protectedListPanel
local function createProtectedList(parent, standalone)
    if protectedListPanel then return protectedListPanel end
    local panel = CreateFrame("Frame", "SellerHelperProtectedList", parent)
    protectedListPanel = panel
    panel:SetWidth(256)
    local topInset = standalone and 0 or 25
    panel:SetHeight(246 + topInset)
    panel:Hide()
    if standalone then
        panel:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
        panel:SetFrameStrata("DIALOG")
        panel:EnableMouse(true)
        panel:SetBackdrop({
            bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",
            edgeFile="Interface\\Tooltips\\UI-Tooltip-Border", edgeSize=16,
            insets={left=4,right=4,top=4,bottom=4}
        })
        local close = CreateFrame("Button", nil, panel, "UIPanelCloseButton")
        close:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -2, -2)
        close:SetScript("OnClick", function() panel:Hide() end)
        table.insert(UISpecialFrames, "SellerHelperProtectedList")
    end

    local enabledCheck
    if not standalone then
        enabledCheck = CreateFrame("CheckButton", "SellerHelperPanelEnabled", panel, "UICheckButtonTemplate")
        enabledCheck:SetPoint("TOPLEFT", panel, "TOPLEFT", 3, -3)
        SellerHelperPanelEnabledText:SetText(SELLER_HELPER_ENABLE_TEXT)
        enabledCheck:SetScript("OnClick", function()
            local enabled = enabledCheck:GetChecked() and true or false
            SellerHelper_Config.EnableSellerHelper = enabled
            BigFace_SetModVariable("SellerHelper", "EnableSellerHelper", enabled and 1 or 0)
            SellerHelper_Apply()
        end)
    end
    local check = CreateFrame("CheckButton", "SellerHelperProtectedListEnabled", panel, "UICheckButtonTemplate")
    check:SetPoint("TOPLEFT", panel, "TOPLEFT", 3, -3-topInset)
    SellerHelperProtectedListEnabledText:SetText("启用不卖列表（物品关键词或全名）")
    check:SetScript("OnClick", function()
        SellerHelper_Config.EnableProtectedItems = check:GetChecked() and true or false
    end)
    local hint = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    hint:SetPoint("TOPLEFT", panel, "TOPLEFT", 10, -34-topInset)
    hint:SetText("Ctrl+Shift+右键背包物品添加")

    local scroll = CreateFrame("ScrollFrame", "SellerHelperProtectedScroll", panel, "FauxScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", panel, "TOPLEFT", 6, -53-topInset)
    scroll:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -25, 32)
    local rows, entries = {}, {}
    local selected
    local function action(label, x)
        local button = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        button:SetWidth(75)
        button:SetHeight(21)
        button:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", x, 7)
        button:SetText(label)
        return button
    end
    local add = action("增加", 9)
    local remove = action("删除", 88)
    local reset = action("重置", 167)

    local function refresh()
        local db = SellerHelper_Config
        entries = {}
        local hasSelection = false
        local function collect(kind, values)
            for key, label in pairs(values) do
                local id = kind .. key
                table.insert(entries, {id=id, key=key, kind=kind, label=label})
                if id == selected then hasSelection = true end
            end
        end
        collect("item:", db.ProtectedItems)
        collect("keyword:", db.ProtectedKeywords)
        table.sort(entries, function(a,b) return a.label < b.label end)
        if not hasSelection then selected = nil end
        local count = table.getn(entries)
        FauxScrollFrame_Update(scroll, count, 10, 16)
        local offset = FauxScrollFrame_GetOffset(scroll)
        for i, row in ipairs(rows) do
            local entry = entries[i + offset]
            row.entry = entry
            if entry then
                row.label:SetText(entry.label)
                if entry.id == selected then row:LockHighlight() else row:UnlockHighlight() end
                row:Show()
            else
                row:Hide()
            end
        end
        if selected then remove:Enable() else remove:Disable() end
        if count > 0 then reset:Enable() else reset:Disable() end
    end

    for i=1,10 do
        local row = CreateFrame("Button", nil, panel)
        row:SetWidth(222)
        row:SetHeight(16)
        row:SetPoint("TOPLEFT", panel, "TOPLEFT", 8, -54-topInset-(i-1)*16)
        row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
        row.label = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        row.label:SetPoint("LEFT", row, "LEFT", 3, 0)
        row:SetScript("OnClick", function() selected = row.entry and row.entry.id; refresh() end)
        row:SetScript("OnEnter", function()
            local entry = row.entry
            if not entry or entry.kind ~= "item:" then return end
            local _, _, item = string.find(entry.label, "(item:[^|]+)")
            if not item then return end
            GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
            GameTooltip:SetHyperlink(item)
            GameTooltip:Show()
        end)
        row:SetScript("OnLeave", function() if GameTooltip:IsOwned(row) then GameTooltip:Hide() end end)
        rows[i] = row
    end
    local popup = "SELLER_HELPER_ADD_PROTECTED_KEYWORD"
    local function saveKeyword(editBox)
        local text = string.gsub(editBox:GetText() or "", "^%s*(.-)%s*$", "%1")
        if text == "" then return end
        local key = string.lower(text)
        SellerHelper_Config.ProtectedKeywords[key] = text
        selected = "keyword:" .. key
        refresh()
    end
    StaticPopupDialogs[popup] = {
        text = "输入不卖物品的关键词或全名",
        button1 = ACCEPT,
        button2 = CANCEL,
        hasEditBox = 1,
        maxLetters = 128,
        timeout = 0,
        hideOnEscape = 1,
        whileDead = 1,
        OnShow = function()
            local editBox = getglobal(this:GetName().."EditBox")
            editBox:SetText("")
            editBox:SetFocus()
        end,
        OnAccept = function() saveKeyword(getglobal(this:GetParent():GetName().."EditBox")) end,
        EditBoxOnEnterPressed = function() saveKeyword(this); this:GetParent():Hide() end,
        EditBoxOnEscapePressed = function() this:GetParent():Hide() end
    }
    add:SetScript("OnClick", function() StaticPopup_Show(popup) end)
    remove:SetScript("OnClick", function()
        if not selected then return end
        for _, entry in ipairs(entries) do
            if entry.id == selected then
                local db = SellerHelper_Config
                local values = entry.kind == "item:" and db.ProtectedItems or db.ProtectedKeywords
                values[entry.key] = nil
                break
            end
        end
        selected = nil
        GameTooltip:Hide()
        refresh()
    end)
    reset:SetScript("OnClick", function()
        SellerHelper_Config.ProtectedItems = {}
        SellerHelper_Config.ProtectedKeywords = {}
        selected = nil
        GameTooltip:Hide()
        refresh()
    end)
    panel:SetScript("OnHide", function() StaticPopup_Hide(popup) end)
    scroll:SetScript("OnVerticalScroll", function() FauxScrollFrame_OnVerticalScroll(16, refresh) end)
    panel:SetScript("OnShow", function()
        if enabledCheck then enabledCheck:SetChecked(SellerHelper_Config.EnableSellerHelper) end
        check:SetChecked(SellerHelper_Config.EnableProtectedItems)
        refresh()
    end)
    panel.Refresh = refresh
    return panel
end

local function installProtectedItemClick()
    local original = ContainerFrameItemButton_OnClick
    ContainerFrameItemButton_OnClick = function(button, ignoreModifiers)
        if button == "RightButton" and not ignoreModifiers and IsControlKeyDown()
            and IsShiftKeyDown() and not IsAltKeyDown() and this then
            local bag = this:GetParent():GetID()
            if bag >= 0 and bag <= 4 then
                local link = GetContainerItemLink(bag, this:GetID())
                local id = protectedItemID(link)
                if id then
                    local items = SellerHelper_Config.ProtectedItems
                    if not items[id] then
                        items[id] = link
                        DEFAULT_CHAT_FRAME:AddMessage("已加入不卖列表：" .. link)
                        if protectedListPanel and protectedListPanel:IsVisible() then protectedListPanel.Refresh() end
                    else
                        DEFAULT_CHAT_FRAME:AddMessage("已在不卖列表：" .. link)
                    end
                end
                return
            end
        end
        return original(button, ignoreModifiers)
    end

    local originalEnter = ContainerFrameItemButton_OnEnter
    if not originalEnter then return end
    ContainerFrameItemButton_OnEnter = function(button)
        originalEnter(button)
        local item = button or this
        if not item or not GameTooltip:IsOwned(item) then return end
        local bag = item:GetParent():GetID()
        if bag < 0 or bag > 4 then return end
        local link = GetContainerItemLink(bag, item:GetID())
        local id = protectedItemID(link)
        if not id then return end
        if SellerHelper_Config.ProtectedItems[id] then
            GameTooltip:AddLine("已加入不卖列表", 0, 0.93, 0.93)
        else
            GameTooltip:AddLine("CTRL+SHIFT+右键：添加到不卖列表", 0, 0.93, 0.93)
        end
        GameTooltip:Show()
    end
end

local SellerHelper10001101010001101001011100010001 = {} local SellerHelper0111000100101100111111101011010111101 = {} local SellerHelper000100010001011010110110101 = {} SellerHelper_AutoSellList = {} local SellerHelper101111000000110111111011101110 = nil local SellerHelper00001110111101101101111 = nil if (GetLocale() == "zhCN") then SELLER_HELPER_TITLE = "售卖助手" SELLER_HELPER_HELP_TEXT = "点击物品图标可以将物品设置为自动出售物品。" SellerHelper10110011101110000001000 = 8 SellerHelper01101101101011101001010001111100 = 37 SellerHelper1110001010100101001001100111111 = -1 SellerHelper01100100011100010001110 = 6 SellerHelper00111001110001111101111101101000 = {} SellerHelper00111001110001111101111101101000[-1] = "粗糙物品" SellerHelper00111001110001111101111101101000[0] = "普通物品" SellerHelper00111001110001111101111101101000[1] = "优秀物品" SellerHelper00111001110001111101111101101000[2] = "稀有物品" SellerHelper00111001110001111101111101101000[3] = "史诗物品" SellerHelper00111001110001111101111101101000[4] = "质量4物品" SellerHelper00111001110001111101111101101000[5] = "质量5物品" SellerHelper00111001110001111101111101101000[6] = "质量6物品" SellerHelper100100110011110001011001110001000101 = "自动出售物品" SellerHelper0011110010011010110001101 = "你选择的物品将被从自动售卖列表中移除，你真的想这么做吗？" SELLER_HELPER_SHOW_TEXT = "售卖助手>>" SELLER_HELPER_HIDE_TEXT = "售卖助手<<" SELLER_HELPER_TITLE = "售卖助手" SELLER_HELPER_ENABLE_TEXT = "开启售卖助手" SELLER_HELPER_AUTO_SELL_POOR_TEXT = "自动售卖粗糙物品" SELLER_HELPER_COLLAPSE_ALL_TEXT = "开启售卖窗口时自动折叠所有类别" SELLER_HELPER_DIALOG_INFO1 = "你选择的这个物品将被设置为自动出售物品，你确定要这么做吗？" elseif (GetLocale() == "zhTW") then SELLER_HELPER_TITLE = "出售助手" SELLER_HELPER_HELP_TEXT = "點擊物品圖標可以將物品設置為自動出售物品。" SellerHelper10110011101110000001000 = 8 SellerHelper01101101101011101001010001111100 = 37 SellerHelper1110001010100101001001100111111 = -1 SellerHelper01100100011100010001110 = 6 SellerHelper00111001110001111101111101101000 = {} SellerHelper00111001110001111101111101101000[-1] = "粗糙物品" SellerHelper00111001110001111101111101101000[0] = "普通物品" SellerHelper00111001110001111101111101101000[1] = "優秀物品" SellerHelper00111001110001111101111101101000[2] = "稀有物品" SellerHelper00111001110001111101111101101000[3] = "史詩物品" SellerHelper00111001110001111101111101101000[4] = "質量4物品" SellerHelper00111001110001111101111101101000[5] = "質量5物品" SellerHelper00111001110001111101111101101000[6] = "質量6物品" SellerHelper100100110011110001011001110001000101 = "自動出售物品" SellerHelper0011110010011010110001101 = "你選擇的物品將被從自動出售列表中移除，你真的想這麼做嗎？" SELLER_HELPER_SHOW_TEXT = "出售助手>>" SELLER_HELPER_HIDE_TEXT = "出售助手<<" SELLER_HELPER_TITLE = "出售助手" SELLER_HELPER_ENABLE_TEXT = "開啟出售助手" SELLER_HELPER_AUTO_SELL_POOR_TEXT = "自動出售粗糙物品" SELLER_HELPER_COLLAPSE_ALL_TEXT = "開啟出售視窗時自動折疊所有類別" SELLER_HELPER_DIALOG_INFO1 = "你選擇的這個物品將被設置為自動出售物品，你確定要這麼做嗎？" else SELLER_HELPER_TITLE = "Sell Helper" SELLER_HELPER_HELP_TEXT = "Click item icon to set the item to auto-sell item." SellerHelper10110011101110000001000 = 8 SellerHelper01101101101011101001010001111100 = 37 SellerHelper1110001010100101001001100111111 = -1 SellerHelper01100100011100010001110 = 6 SellerHelper00111001110001111101111101101000 = {} SellerHelper00111001110001111101111101101000[-1] = "Poor" SellerHelper00111001110001111101111101101000[0] = "Common" SellerHelper00111001110001111101111101101000[1] = "Uncommon" SellerHelper00111001110001111101111101101000[2] = "Rare" SellerHelper00111001110001111101111101101000[3] = "Epic" SellerHelper00111001110001111101111101101000[4] = "Quality 4" SellerHelper00111001110001111101111101101000[5] = "Quality 5" SellerHelper00111001110001111101111101101000[6] = "Quality 6" SellerHelper100100110011110001011001110001000101 = "Auto Sell" SellerHelper0011110010011010110001101 = "The item you selected will be removed from auto-sell list, do you really want to do?" SELLER_HELPER_SHOW_TEXT = "Sell Helper>>" SELLER_HELPER_HIDE_TEXT = "Sell Helper<<" SELLER_HELPER_TITLE = "Seller Helper" SELLER_HELPER_ENABLE_TEXT = "Enable Seller Helper" SELLER_HELPER_AUTO_SELL_POOR_TEXT = "Auto sell all poor items" SELLER_HELPER_COLLAPSE_ALL_TEXT = "Collapse all items when showing" SELLER_HELPER_DIALOG_INFO1 = "The item you selected has been set to auto-sell item, do you really want to do?" end SellerHelper01111010001111011111000 = { ["ff9d9d9d"] = -1, ["ffffffff"] = 0, ["ff1eff00"] = 1, ["ff0070dd"] = 2, ["ffa335ee"] = 3 } SellerHelper0111110001000100100111100100110101110 = { [-1] = {r = 157, g = 157, b = 157}, [0] = {r = 255, g = 255, b = 255}, [1] = {r = 30, g = 255, b = 0}, [2] = {r = 0, g = 112, b = 221}, [3] = {r = 163, g = 53, b = 238} } StaticPopupDialogs["AUTOSELL_ADD_ITEM"] = { text = SELLER_HELPER_DIALOG_INFO1, button1 = TEXT(YES), button2 = TEXT(NO), OnShow = function() end, OnAccept = function() SellerHelper01000100101000100111110101001100100010() end, OnCancel = function(SellerHelper11100010101111101100001) end, showAlert = 1, timeout = 0 } StaticPopupDialogs["AUTOSELL_REMOVE_ITEM"] = { text = SellerHelper0011110010011010110001101, button1 = TEXT(YES), button2 = TEXT(NO), OnShow = function() end, OnAccept = function() SellerHelper0100001001111100011001011() end, OnCancel = function(SellerHelper11100010101111101100001) end, showAlert = 1, timeout = 0 } function SellerHelper111000011011100101101001101() SellerHelperTooltip:SetOwner(UIParent, "ANCHOR_NONE") SellerHelperTooltip:SetPoint("TOPLEFT", "UIParent", "BOTTOMRIGHT", 5, -5) SellerHelperTooltip:SetText("SellerHelperTooltip") SellerHelperTooltip:Show() end function SellerHelper1100001110000100101111010011110110010( SellerHelper10011000001111111110001100, SellerHelper111100110010011111111010110010010001) local SellerHelper1011101111000011001001100111110111 = getglobal( SellerHelperTooltip:GetName() .. "MoneyFrame") local SellerHelper1111100111011011001111000100 = getglobal( SellerHelper1011101111000011001001100111110111:GetName() .. "GoldButtonText") local SellerHelper101001111111110111001100101 = getglobal( SellerHelper1011101111000011001001100111110111:GetName() .. "SilverButtonText") local SellerHelper1101111100001011000100110110010 = getglobal( SellerHelper1011101111000011001001100111110111:GetName() .. "CopperButtonText") SellerHelper1111100111011011001111000100:SetText("") SellerHelper101001111111110111001100101:SetText("") SellerHelper1101111100001011000100110110010:SetText("") SellerHelper111000011011100101101001101() SellerHelperTooltip:SetBagItem(SellerHelper10011000001111111110001100, SellerHelper111100110010011111111010110010010001) local SellerHelper1000011001010101110110110 = SellerHelperTooltipTextLeft1:GetText() SellerHelperTooltip:Hide() if (SellerHelper1011101111000011001001100111110111) then if (SellerHelper1011101111000011001001100111110111 and SellerHelper1000011001010101110110110) then local SellerHelper01111010100110000011111010 = SellerHelper1111100111011011001111000100:GetText() local SellerHelper000000110001001111100011 = SellerHelper101001111111110111001100101:GetText() local SellerHelper001001010100001111100000 = SellerHelper1101111100001011000100110110010:GetText() local SellerHelper11111111110000111011110101 = 0 if (SellerHelper01111010100110000011111010 and SellerHelper01111010100110000011111010 ~= "") then SellerHelper11111111110000111011110101 = SellerHelper11111111110000111011110101 + SellerHelper01111010100110000011111010 * 10000 end if (SellerHelper000000110001001111100011 and SellerHelper000000110001001111100011 ~= "") then SellerHelper11111111110000111011110101 = SellerHelper11111111110000111011110101 + SellerHelper000000110001001111100011 * 100 end if (SellerHelper001001010100001111100000 and SellerHelper001001010100001111100000 ~= "") then SellerHelper11111111110000111011110101 = SellerHelper11111111110000111011110101 + SellerHelper001001010100001111100000 end if (SellerHelper11111111110000111011110101 == 0) then SellerHelper11111111110000111011110101 = nil end return SellerHelper1000011001010101110110110, SellerHelper11111111110000111011110101 end end end function SellerHelper001000110001100000110110000110( SellerHelper00110100100010001111001000001001110, SellerHelper1000011001010101110110110, SellerHelper1111000100100111010000111100100001010, SellerHelper1100101100110101000111000000011011001, SellerHelper11100101010100101110011111, SellerHelper111110110001110000011111100000) if (not SellerHelper00110100100010001111001000001001110[SellerHelper11100101010100101110011111]) then SellerHelper00110100100010001111001000001001110[SellerHelper11100101010100101110011111] = {} end if (not SellerHelper00110100100010001111001000001001110[SellerHelper11100101010100101110011111][SellerHelper1000011001010101110110110]) then SellerHelper00110100100010001111001000001001110[SellerHelper11100101010100101110011111][SellerHelper1000011001010101110110110] = {} SellerHelper00110100100010001111001000001001110[SellerHelper11100101010100101110011111][SellerHelper1000011001010101110110110]["count"] = 0 end SellerHelper00110100100010001111001000001001110[SellerHelper11100101010100101110011111][SellerHelper1000011001010101110110110]["icon"] = SellerHelper1111000100100111010000111100100001010 SellerHelper00110100100010001111001000001001110[SellerHelper11100101010100101110011111][SellerHelper1000011001010101110110110]["count"] = SellerHelper00110100100010001111001000001001110[SellerHelper11100101010100101110011111][SellerHelper1000011001010101110110110]["count"] + SellerHelper1100101100110101000111000000011011001 SellerHelper00110100100010001111001000001001110[SellerHelper11100101010100101110011111][SellerHelper1000011001010101110110110]["price"] = SellerHelper111110110001110000011111100000 end function SellerHelper00110111111010111110000() local SellerHelper01000011000101111000111001010 SellerHelper10001101010001101001011100010001 = {} for SellerHelper01000011000101111000111001010 = SellerHelper1110001010100101001001100111111, SellerHelper01100100011100010001110 do if (SellerHelper0111000100101100111111101011010111101[SellerHelper01000011000101111000111001010]) then table.sort( SellerHelper0111000100101100111111101011010111101[SellerHelper01000011000101111000111001010]) local SellerHelper100101001001101011000001 = {} SellerHelper100101001001101011000001["name"] = SellerHelper00111001110001111101111101101000[SellerHelper01000011000101111000111001010] SellerHelper100101001001101011000001["header"] = 1 SellerHelper100101001001101011000001["color"] = SellerHelper0111110001000100100111100100110101110[SellerHelper01000011000101111000111001010] if (not SellerHelper000100010001011010110110101[SellerHelper00111001110001111101111101101000[SellerHelper01000011000101111000111001010]]) then SellerHelper100101001001101011000001["expanded"] = 1 end table.insert(SellerHelper10001101010001101001011100010001, SellerHelper100101001001101011000001) if (not SellerHelper000100010001011010110110101[SellerHelper00111001110001111101111101101000[SellerHelper01000011000101111000111001010]]) then for SellerHelper1000011001010101110110110, SellerHelper01100110100010010010001 in SellerHelper0111000100101100111111101011010111101[SellerHelper01000011000101111000111001010] do SellerHelper100101001001101011000001 = {} SellerHelper100101001001101011000001["name"] = SellerHelper1000011001010101110110110 SellerHelper100101001001101011000001["icon"] = SellerHelper01100110100010010010001["icon"] SellerHelper100101001001101011000001["count"] = SellerHelper01100110100010010010001["count"] SellerHelper100101001001101011000001["price"] = SellerHelper01100110100010010010001["price"] SellerHelper100101001001101011000001["quality"] = SellerHelper01000011000101111000111001010 table.insert(SellerHelper10001101010001101001011100010001, SellerHelper100101001001101011000001) end end end end local SellerHelper10100000110110010111011110100010001010 = 0 for SellerHelper01000011000101111000111001010 in SellerHelper_AutoSellList do SellerHelper10100000110110010111011110100010001010 = SellerHelper10100000110110010111011110100010001010 + 1 end if (SellerHelper10100000110110010111011110100010001010 > 0) then local SellerHelper100101001001101011000001 = {} SellerHelper100101001001101011000001["name"] = SellerHelper100100110011110001011001110001000101 SellerHelper100101001001101011000001["header"] = 1 SellerHelper100101001001101011000001["color"] = { r = 255, g = 255, b = 0 } if (not SellerHelper000100010001011010110110101[SellerHelper100100110011110001011001110001000101]) then SellerHelper100101001001101011000001["expanded"] = 1 end table.insert(SellerHelper10001101010001101001011100010001, SellerHelper100101001001101011000001) if (not SellerHelper000100010001011010110110101[SellerHelper100100110011110001011001110001000101]) then for SellerHelper1000011001010101110110110, SellerHelper01100110100010010010001 in SellerHelper_AutoSellList do SellerHelper100101001001101011000001 = {} SellerHelper100101001001101011000001["name"] = SellerHelper1000011001010101110110110 SellerHelper100101001001101011000001["icon"] = SellerHelper01100110100010010010001["icon"] SellerHelper100101001001101011000001["count"] = SellerHelper01100110100010010010001["count"] SellerHelper100101001001101011000001["price"] = SellerHelper01100110100010010010001["price"] SellerHelper100101001001101011000001["quality"] = SellerHelper01100110100010010010001["quality"] table.insert(SellerHelper10001101010001101001011100010001, SellerHelper100101001001101011000001) end end end end function SellerHelper_CollapseHeader(SellerHelper0011101101110011011010011011000) if (SellerHelper0011101101110011011010011011000 == 0) then local SellerHelper01000011000101111000111001010 for SellerHelper01000011000101111000111001010 in SellerHelper10001101010001101001011100010001 do if (SellerHelper10001101010001101001011100010001[SellerHelper01000011000101111000111001010]["header"]) then local SellerHelper1000011001010101110110110 = SellerHelper01100001111001001011110001101010( SellerHelper01000011000101111000111001010) SellerHelper000100010001011010110110101[SellerHelper1000011001010101110110110] = 1 end end else local SellerHelper1000011001010101110110110, SellerHelper10000111111111100100010001110011000 = SellerHelper01100001111001001011110001101010( SellerHelper0011101101110011011010011011000) if (SellerHelper10000111111111100100010001110011000) then SellerHelper000100010001011010110110101[SellerHelper1000011001010101110110110] = 1 end end SellerHelper00110111111010111110000() end function SellerHelper_ExpandHeader(SellerHelper0011101101110011011010011011000) if (SellerHelper0011101101110011011010011011000 == 0) then SellerHelper000100010001011010110110101 = {} else local SellerHelper1000011001010101110110110, SellerHelper10000111111111100100010001110011000 = SellerHelper01100001111001001011110001101010( SellerHelper0011101101110011011010011011000) if (SellerHelper10000111111111100100010001110011000) then SellerHelper000100010001011010110110101[SellerHelper1000011001010101110110110] = nil end end SellerHelper00110111111010111110000() end function SellerHelper01000100000111001111011000010( SellerHelper00100101011100111011010) return SellerHelper01111010001111011111000[SellerHelper00100101011100111011010] end function SellerHelper00110010101101100011101010010010000() SellerHelper0111000100101100111111101011010111101 = {} SellerHelper10001101010001101001011100010001 = {} local SellerHelper101000000001101110110011001100010111010 = {} local SellerHelper111111110010110101101000101 SellerHelper111000011011100101101001101() for SellerHelper011110011011111101011010 = 0, NUM_BAG_FRAMES, 1 do local SellerHelper1001000010111111010110000101000000111 local SellerHelper111111110010110101101000101 local SellerHelper1010001100000111001101011000000101 = GetContainerNumSlots(SellerHelper011110011011111101011010) for SellerHelper1111000110011001010110101011010011 = 1, NUM_CONTAINER_FRAMES, 1 do local SellerHelper000010011000111111101011010000010001111 = getglobal("ContainerFrame" .. SellerHelper1111000110011001010110101011010011) local SellerHelper1110000001000010010101000101 = SellerHelper000010011000111111101011010000010001111:GetID() if (SellerHelper1110000001000010010101000101 == SellerHelper011110011011111101011010) then SellerHelper1001000010111111010110000101000000111 = SellerHelper000010011000111111101011010000010001111 break end if (not SellerHelper000010011000111111101011010000010001111:IsVisible()) then SellerHelper111111110010110101101000101 = SellerHelper000010011000111111101011010000010001111 end end if (not SellerHelper1001000010111111010110000101000000111 and SellerHelper111111110010110101101000101) then SellerHelper000010011000111111101011010000010001111 = SellerHelper111111110010110101101000101 SellerHelper000010011000111111101011010000010001111:SetID( SellerHelper011110011011111101011010) else SellerHelper000010011000111111101011010000010001111 = SellerHelper1001000010111111010110000101000000111 end local SellerHelper0110100000011011100011000100 = SellerHelper000010011000111111101011010000010001111:GetName() for SellerHelper1111000110011001010110101011010011 = SellerHelper1010001100000111001101011000000101, 1, -1 do local SellerHelper01100100111101100011000001000 = getglobal( SellerHelper0110100000011011100011000100 .. "Item" .. SellerHelper1111000110011001010110101011010011) local SellerHelper11100101010100101110011111 local SellerHelper1111000100100111010000111100100001010, SellerHelper1100101100110101000111000000011011001, SellerHelper100011001111011110111110110011 = GetContainerItemInfo(SellerHelper011110011011111101011010, SellerHelper1111000110011001010110101011010011) local SellerHelper1000011001010101110110110, SellerHelper111110110001110000011111100000 = SellerHelper1100001110000100101111010011110110010( SellerHelper011110011011111101011010, SellerHelper1111000110011001010110101011010011) local SellerHelper001110001101111100111010111000 = GetContainerItemLink(SellerHelper011110011011111101011010, SellerHelper1111000110011001010110101011010011) if (SellerHelper001110001101111100111010111000) then for SellerHelper00100101011100111011010, SellerHelper100101001001101011000001, SellerHelper0110100000011011100011000100 in string.gfind( SellerHelper001110001101111100111010111000, "|c(%x+)|Hitem:(%d+:%d+:%d+:%d+)|h%[(.-)%]|h|r") do if (SellerHelper00100101011100111011010 ~= nil and SellerHelper100101001001101011000001 ~= nil and SellerHelper0110100000011011100011000100 ~= nil) then SellerHelper11100101010100101110011111 = SellerHelper01000100000111001111011000010( SellerHelper00100101011100111011010) end end end if ((SellerHelper11100101010100101110011111 == -1 and SellerHelper101111000000110111111011101110) or SellerHelper_AutoSellList[SellerHelper1000011001010101110110110]) then if (MerchantFrame:IsVisible() and not SellerHelper100011001111011110111110110011) then sellUnprotectedBagItem(SellerHelper011110011011111101011010, SellerHelper1111000110011001010110101011010011) end else if (SellerHelper1000011001010101110110110 and SellerHelper1111000100100111010000111100100001010 and SellerHelper1100101100110101000111000000011011001 and SellerHelper11100101010100101110011111 and SellerHelper111110110001110000011111100000 and not SellerHelper100011001111011110111110110011) then SellerHelper111110110001110000011111100000 = SellerHelper111110110001110000011111100000 / SellerHelper1100101100110101000111000000011011001 SellerHelper001000110001100000110110000110( SellerHelper101000000001101110110011001100010111010, SellerHelper1000011001010101110110110, SellerHelper1111000100100111010000111100100001010, SellerHelper1100101100110101000111000000011011001, SellerHelper11100101010100101110011111, SellerHelper111110110001110000011111100000) end end end end SellerHelperTooltip:Hide() SellerHelper0111000100101100111111101011010111101 = SellerHelper101000000001101110110011001100010111010 SellerHelper00110111111010111110000() end function SellerHelper1010000001000110111101010111110() local SellerHelper01000011000101111000111001010 local SellerHelper10100000110110010111011110100010001010 = 0 for SellerHelper01000011000101111000111001010, SellerHelper01100110100010010010001 in SellerHelper10001101010001101001011100010001 do SellerHelper10100000110110010111011110100010001010 = SellerHelper10100000110110010111011110100010001010 + 1 end return SellerHelper10100000110110010111011110100010001010 end function SellerHelper01100001111001001011110001101010( SellerHelper01000011000101111000111001010) if (not SellerHelper10001101010001101001011100010001[SellerHelper01000011000101111000111001010]) then return end local SellerHelper1000011001010101110110110 local SellerHelper10000111111111100100010001110011000 local SellerHelper110101000100001101010110101010001111 local SellerHelper0111111010000010101001001101011000100 local SellerHelper10100000110110010111011110100010001010 local SellerHelper111110110001110000011111100000 local SellerHelper11100101010100101110011111 SellerHelper1000011001010101110110110 = SellerHelper10001101010001101001011100010001[SellerHelper01000011000101111000111001010]["name"] SellerHelper10000111111111100100010001110011000 = SellerHelper10001101010001101001011100010001[SellerHelper01000011000101111000111001010]["header"] SellerHelper00000101110011001100011010100000 = SellerHelper10001101010001101001011100010001[SellerHelper01000011000101111000111001010]["expanded"] SellerHelper0111111010000010101001001101011000100 = SellerHelper10001101010001101001011100010001[SellerHelper01000011000101111000111001010]["icon"] SellerHelper10100000110110010111011110100010001010 = SellerHelper10001101010001101001011100010001[SellerHelper01000011000101111000111001010]["count"] SellerHelper111110110001110000011111100000 = SellerHelper10001101010001101001011100010001[SellerHelper01000011000101111000111001010]["price"] if (SellerHelper10000111111111100100010001110011000) then SellerHelper11100101010100101110011111 = SellerHelper10001101010001101001011100010001[SellerHelper01000011000101111000111001010]["color"] else SellerHelper11100101010100101110011111 = SellerHelper10001101010001101001011100010001[SellerHelper01000011000101111000111001010]["quality"] end return SellerHelper1000011001010101110110110, SellerHelper10000111111111100100010001110011000, SellerHelper00000101110011001100011010100000, SellerHelper0111111010000010101001001101011000100, SellerHelper11100101010100101110011111, SellerHelper10100000110110010111011110100010001010, SellerHelper111110110001110000011111100000 end function SellerHelper_Update() local SellerHelper000111011111000100011000101101000110 = SellerHelper1010000001000110111101010111110() local SellerHelper11110001000010111111100 = FauxScrollFrame_GetOffset(SellerHelperListScrollFrame) + 1 local SellerHelper01000011000101111000111001010 = 1 for SellerHelper10000110000101001000111 = SellerHelper11110001000010111111100, SellerHelper11110001000010111111100 + SellerHelper10110011101110000001000 - 1 do if (SellerHelper10000110000101001000111 <= SellerHelper000111011111000100011000101101000110) then SellerHelper000111000101111100110001000111111( SellerHelper01000011000101111000111001010, SellerHelper10000110000101001000111, SellerHelper000111011111000100011000101101000110) else break end SellerHelper01000011000101111000111001010 = SellerHelper01000011000101111000111001010 + 1 end SellerHelperFrameCollapseAllButton.isExpanded = 1 SellerHelperFrameCollapseAllButton:SetNormalTexture( "Interface\\Buttons\\UI-MinusButton-Up") for SellerHelper10000110000101001000111 = 1, SellerHelper000111011111000100011000101101000110 do local SellerHelper1100001010110001111101111100, SellerHelper10000111111111100100010001110011000, SellerHelper100011000001100101000011001101100000010 = SellerHelper01100001111001001011110001101010( SellerHelper10000110000101001000111) if (SellerHelper10000111111111100100010001110011000) then if (not SellerHelper100011000001100101000011001101100000010) then SellerHelperFrameCollapseAllButton.isExpanded = nil SellerHelperFrameCollapseAllButton:SetNormalTexture( "Interface\\Buttons\\UI-PlusButton-Up") break end end end for SellerHelper10000110000101001000111 = SellerHelper01000011000101111000111001010, SellerHelper10110011101110000001000 do getglobal("SellerHelperItem" .. SellerHelper10000110000101001000111):Hide() getglobal("SellerHelperLabel" .. SellerHelper10000110000101001000111):Hide() end FauxScrollFrame_Update(SellerHelperListScrollFrame, SellerHelper000111011111000100011000101101000110, SellerHelper10110011101110000001000, SellerHelper01101101101011101001010001111100) end function SellerHelper000111000101111100110001000111111( SellerHelper011110001111010010001100100, SellerHelper0011101101110011011010011011000, SellerHelper100001100011011001110111001110010101) local SellerHelper1000011001010101110110110, SellerHelper10000111111111100100010001110011000, SellerHelper100011000001100101000011001101100000010, SellerHelper0111111010000010101001001101011000100, SellerHelper11100101010100101110011111, SellerHelper10100000110110010111011110100010001010, SellerHelper111110110001110000011111100000 = SellerHelper01100001111001001011110001101010( SellerHelper0011101101110011011010011011000) local SellerHelper0011001110000001000000000011101000101 = getglobal( "SellerHelperItem" .. SellerHelper011110001111010010001100100) local SellerHelper01000111100101100000011101111100010101 = getglobal( SellerHelper0011001110000001000000000011101000101:GetName() .. "ItemIconTexture") local SellerHelper01101000000010011101001011000110 = getglobal( SellerHelper0011001110000001000000000011101000101:GetName() .. "Name") local SellerHelper1100101100110101000111000000011011001 = getglobal( SellerHelper0011001110000001000000000011101000101:GetName() .. "ItemCount") local SellerHelper11100100100100110010101 = getglobal( SellerHelper0011001110000001000000000011101000101:GetName() .. "Money") local SellerHelper01011010111001101100110111010000101 = getglobal( "SellerHelperLabel" .. SellerHelper011110001111010010001100100) if (SellerHelper1000011001010101110110110 == "") then SellerHelper0011001110000001000000000011101000101:Hide() SellerHelper01011010111001101100110111010000101:Hide() end if (SellerHelper10000111111111100100010001110011000) then SellerHelper01011010111001101100110111010000101:Show() SellerHelper01011010111001101100110111010000101:SetText( SellerHelper1000011001010101110110110) SellerHelper01011010111001101100110111010000101:SetTextColor( SellerHelper11100101010100101110011111.r / 255, SellerHelper11100101010100101110011111.g / 255, SellerHelper11100101010100101110011111.b / 255) SellerHelper01011010111001101100110111010000101.itemIndex = SellerHelper0011101101110011011010011011000 SellerHelper0011001110000001000000000011101000101:Hide() local SellerHelper101111001011111001101000 = getglobal( "SellerHelperLabel" .. SellerHelper011110001111010010001100100 .. "NormalTexture") if (SellerHelper100011000001100101000011001101100000010) then SellerHelper01011010111001101100110111010000101:SetNormalTexture( "Interface\\Buttons\\UI-MinusButton-Up") SellerHelper01011010111001101100110111010000101.isExpanded = 1 else SellerHelper01011010111001101100110111010000101:SetNormalTexture( "Interface\\Buttons\\UI-PlusButton-Up") SellerHelper01011010111001101100110111010000101.isExpanded = nil end return else SellerHelper01011010111001101100110111010000101:Hide() SellerHelper0011001110000001000000000011101000101:Show() end SellerHelper0011001110000001000000000011101000101.itemIndex = SellerHelper0011101101110011011010011011000 SellerHelper01000111100101100000011101111100010101:SetTexture( SellerHelper0111111010000010101001001101011000100) SellerHelper01101000000010011101001011000110:SetText( SellerHelper1000011001010101110110110) SellerHelper01101000000010011101001011000110:SetTextColor( SellerHelper0111110001000100100111100100110101110[SellerHelper11100101010100101110011111] .r / 255, SellerHelper0111110001000100100111100100110101110[SellerHelper11100101010100101110011111] .g / 255, SellerHelper0111110001000100100111100100110101110[SellerHelper11100101010100101110011111] .b / 255) if (SellerHelper10100000110110010111011110100010001010 > 1) then SellerHelper1100101100110101000111000000011011001:SetText( SellerHelper10100000110110010111011110100010001010) else SellerHelper1100101100110101000111000000011011001:SetText("") end MoneyFrame_Update(SellerHelper11100100100100110010101:GetName(), SellerHelper111110110001110000011111100000 * SellerHelper10100000110110010111011110100010001010) end function SellerItemButton_OnClick() local SellerHelper0011101101110011011010011011000 = this.itemIndex local SellerHelper1000011001010101110110110 = SellerHelper01100001111001001011110001101010( SellerHelper0011101101110011011010011011000) SellerHelper000011011110000100111110111111111( SellerHelper1000011001010101110110110) SellerItemButton_OnEnter() end function SellerHelper000011011110000100111110111111111( SellerHelper01111001111111011111110111011111) local SellerHelper111111110010110101101000101 SellerHelper111000011011100101101001101() for SellerHelper011110011011111101011010 = 0, NUM_BAG_FRAMES, 1 do local SellerHelper1001000010111111010110000101000000111 local SellerHelper111111110010110101101000101 local SellerHelper1010001100000111001101011000000101 = GetContainerNumSlots(SellerHelper011110011011111101011010) for SellerHelper1111000110011001010110101011010011 = 1, NUM_CONTAINER_FRAMES, 1 do local SellerHelper000010011000111111101011010000010001111 = getglobal("ContainerFrame" .. SellerHelper1111000110011001010110101011010011) local SellerHelper1110000001000010010101000101 = SellerHelper000010011000111111101011010000010001111:GetID() if (SellerHelper1110000001000010010101000101 == SellerHelper011110011011111101011010) then SellerHelper1001000010111111010110000101000000111 = SellerHelper000010011000111111101011010000010001111 break end if (not SellerHelper000010011000111111101011010000010001111:IsVisible()) then SellerHelper111111110010110101101000101 = SellerHelper000010011000111111101011010000010001111 end end if (not SellerHelper1001000010111111010110000101000000111 and SellerHelper111111110010110101101000101) then SellerHelper000010011000111111101011010000010001111 = SellerHelper111111110010110101101000101 SellerHelper000010011000111111101011010000010001111:SetID( SellerHelper011110011011111101011010) else SellerHelper000010011000111111101011010000010001111 = SellerHelper1001000010111111010110000101000000111 end local SellerHelper0110100000011011100011000100 = SellerHelper000010011000111111101011010000010001111:GetName() for SellerHelper1111000110011001010110101011010011 = SellerHelper1010001100000111001101011000000101, 1, -1 do local SellerHelper01100100111101100011000001000 = getglobal( SellerHelper0110100000011011100011000100 .. "Item" .. SellerHelper1111000110011001010110101011010011) local SellerHelper1000011001010101110110110, SellerHelper111110110001110000011111100000 = SellerHelper1100001110000100101111010011110110010( SellerHelper011110011011111101011010, SellerHelper1111000110011001010110101011010011) if (SellerHelper1000011001010101110110110 == SellerHelper01111001111111011111110111011111) then if (MerchantFrame:IsVisible()) then sellUnprotectedBagItem(SellerHelper011110011011111101011010, SellerHelper1111000110011001010110101011010011) end end end end SellerHelperTooltip:Hide() end function SellerHelper10101110111101111110100110( SellerHelper1000011001010101110110110) local SellerHelper01000011000101111000111001010  for SellerHelper01000011000101111000111001010 = SellerHelper1110001010100101001001100111111, SellerHelper01100100011100010001110 do if (SellerHelper0111000100101100111111101011010111101[SellerHelper01000011000101111000111001010]) then if (SellerHelper0111000100101100111111101011010111101[SellerHelper01000011000101111000111001010][SellerHelper1000011001010101110110110]) then SellerHelper0111000100101100111111101011010111101[SellerHelper01000011000101111000111001010][SellerHelper1000011001010101110110110] = nil end end end SellerHelper00110111111010111110000() end function SellerHelperFrame_OnLoad()
    this:RegisterEvent("PLAYER_LOGIN")
end

SellerHelper_Apply = function()
    local db = SellerHelper_Config
    SellerHelper101111000000110111111011101110 = nil
    if SellerHelper_QuickSellSetEnabled then SellerHelper_QuickSellSetEnabled(true) end
    if db.EnableSellerHelper then
        SellHelper_Enable = 1
        SellerHelperFrame:RegisterEvent("MERCHANT_SHOW")
        SellerHelperFrame:RegisterEvent("MERCHANT_CLOSED")
        SellerHelperFrame:RegisterEvent("BAG_UPDATE")
        SellerHelperFrame:RegisterEvent("ITEM_LOCK_CHANGED")
        SellHelper_Button:Show()
    else
        SellHelper_Enable = nil
        SellerHelperFrame:UnregisterEvent("MERCHANT_SHOW")
        SellerHelperFrame:UnregisterEvent("MERCHANT_CLOSED")
        SellerHelperFrame:UnregisterEvent("BAG_UPDATE")
        SellerHelperFrame:UnregisterEvent("ITEM_LOCK_CHANGED")
        SellerHelperFrame:Hide()
        SellHelper_Button:Hide()
    end
end

local function SellerHelper_Init()
    SellerHelper_Config = SellerHelper_Config or {}
    local db = SellerHelper_Config
    if db.EnableSellerHelper == nil then db.EnableSellerHelper = false end
    db.AutoSellPoor = nil
    db.ProtectedItems = db.ProtectedItems or {}
    db.ProtectedKeywords = db.ProtectedKeywords or {}
    if not db.ClothProtectionImported20261227 then
        local cloth = {["2589"]="亚麻布",["2996"]="亚麻布卷",["2592"]="毛料",["2997"]="毛布卷",["4306"]="丝绸",["4305"]="丝绸卷",["4338"]="魔纹布",["4339"]="魔纹布卷",["14047"]="符文布",["14048"]="符文布卷",["14256"]="恶魔布",["14342"]="月布"}
        for id,name in pairs(cloth) do
            if not db.ProtectedItems[id] then
                db.ProtectedItems[id] = "|cffffffff|Hitem:"..id..":0:0:0|h["..name.."]|h|r"
            end
        end
        db.EnableProtectedItems = true
        db.ClothProtectionImported20261227 = true
    end
    if not db.LegacyProtectionExact20261228 then
        local tools = {["7005"]="剥皮小刀",["2901"]="矿工锄",["12709"]="芬克的剥皮刀",["5956"]="铁匠之锤",["6256"]="鱼竿"}
        for id,name in pairs(tools) do
            local key = string.lower(name)
            if not db.LegacyProtectionImported20261228 or db.ProtectedKeywords[key] then
                if not db.ProtectedItems[id] then
                    db.ProtectedItems[id] = "|cffffffff|Hitem:"..id..":0:0:0|h["..name.."]|h|r"
                end
            end
            db.ProtectedKeywords[key] = nil
        end
        local removed = {"Small Furry Paw","Torn Bear Pelt","Soft Bushy Tail","Vibrant Plume","Evil Bat Eye","Glowing Scorpid Blood"}
        for _,name in ipairs(removed) do db.ProtectedKeywords[string.lower(name)] = nil end
        if not db.LegacyProtectionImported20261228 then
            db.ProtectedKeywords["药水"] = "药水"
        end
        db.LegacyProtectionImported20261228 = true
        db.LegacyProtectionExact20261228 = true
    end
    if db.EnableProtectedItems == nil then db.EnableProtectedItems = true end
    installProtectedItemClick()
    local texture = "Interface\\Icons\\INV_Misc_Coin_02"
    local options = {{"EnableSellerHelper", SELLER_HELPER_ENABLE_TEXT}}
    if ModManagement_RegisterMod and ModManagement_RegisterCheckBox and BigFace_SetModVariable then
        local panel = createProtectedList(ModManagementFrame, false)
        ModManagement_RegisterMod("SellerHelper", texture, SELLER_HELPER_TITLE, "", nil, panel:GetName())
        for _, entry in ipairs(options) do
            local key = entry[1]
            local value = db[key] and 1 or 0
            ModManagement_RegisterCheckBox("SellerHelper", entry[2], nil, key, value, function(v)
                db[key] = v == 1
                SellerHelper_Apply()
            end)
            BigFace_SetModVariable("SellerHelper", key, value)
        end
    else
        local icon = SellerHelper_CreateMapButton("SellerHelper", texture, SELLER_HELPER_TITLE)
        SellerHelper_EnableMapPosition(icon, db, 225)
        local box, option = SellerHelper_CreateMenu("SellerHelper", icon, SELLER_HELPER_TITLE, db, 116)
        option("EnableSellerHelper", SELLER_HELPER_ENABLE_TEXT, -43, SellerHelper_Apply)
        local listButton = CreateFrame("Button", nil, box, "UIPanelButtonTemplate")
        listButton:SetWidth(100)
        listButton:SetHeight(21)
        listButton:SetPoint("TOPLEFT", box, "TOPLEFT", 17, -75)
        listButton:SetText("不卖列表")
        listButton:SetScript("OnClick", function() box:Hide(); createProtectedList(UIParent, true):Show() end)
    end
    SellerHelper_Apply()
end

local sellerScanning
function SellerHelperFrame_OnEvent(e)
    if e == "PLAYER_LOGIN" then
        SellerHelperFrame:UnregisterEvent("PLAYER_LOGIN")
        SellerHelper_Init()
    elseif e == "MERCHANT_CLOSED" then
        SellerHelperFrame:Hide()
    elseif MerchantFrame:IsVisible() and SellHelper_Enable and not sellerScanning then
        sellerScanning = true
        if e == "MERCHANT_SHOW" and SellerHelper_Config.keepShow then
            SellerHelperFrame_Show()
        elseif e == "MERCHANT_SHOW" or SellerHelperFrame:IsVisible() then
            SellerHelper00110010101101100011101010010010000()
            SellerHelper_Update()
        end
        sellerScanning = nil
    end
end

function SellerHelperFrame_Show() SellerHelperFrame:Show() SellHelper_Button:SetText(SELLER_HELPER_HIDE_TEXT) SellerHelper_Config.keepShow = 1 CloseAllBags() end function SellerHelperFrame_Hide() SellerHelperFrame:Hide() SellHelper_Button:SetText(SELLER_HELPER_SHOW_TEXT) SellerHelper_Config.keepShow = nil end function SellerHelperFrame_OnShow() SellerHelper00110010101101100011101010010010000() SellerHelper_Update() if (SellerHelper00001110111101101101111) then SellerHelper_CollapseHeader(0) end end function SellerHelperItem_ShowTooltip(SellerHelper100101001001101011000001) local SellerHelper111111110010110101101000101 for SellerHelper011110011011111101011010 = 0, NUM_BAG_FRAMES, 1 do local SellerHelper1001000010111111010110000101000000111 local SellerHelper111111110010110101101000101 local SellerHelper1010001100000111001101011000000101 = GetContainerNumSlots(SellerHelper011110011011111101011010) for SellerHelper1111000110011001010110101011010011 = 1, NUM_CONTAINER_FRAMES, 1 do local SellerHelper000010011000111111101011010000010001111 = getglobal("ContainerFrame" .. SellerHelper1111000110011001010110101011010011) local SellerHelper1110000001000010010101000101 = SellerHelper000010011000111111101011010000010001111:GetID() if (SellerHelper1110000001000010010101000101 == SellerHelper011110011011111101011010) then SellerHelper1001000010111111010110000101000000111 = SellerHelper000010011000111111101011010000010001111 break end if (not SellerHelper000010011000111111101011010000010001111:IsVisible()) then SellerHelper111111110010110101101000101 = SellerHelper000010011000111111101011010000010001111 end end if (not SellerHelper1001000010111111010110000101000000111 and SellerHelper111111110010110101101000101) then SellerHelper000010011000111111101011010000010001111 = SellerHelper111111110010110101101000101 SellerHelper000010011000111111101011010000010001111:SetID( SellerHelper011110011011111101011010) else SellerHelper000010011000111111101011010000010001111 = SellerHelper1001000010111111010110000101000000111 end local SellerHelper0110100000011011100011000100 = SellerHelper000010011000111111101011010000010001111:GetName() for SellerHelper1111000110011001010110101011010011 = SellerHelper1010001100000111001101011000000101, 1, -1 do local SellerHelper01100100111101100011000001000 = getglobal( SellerHelper0110100000011011100011000100 .. "Item" .. SellerHelper1111000110011001010110101011010011) local SellerHelper1111000100100111010000111100100001010, SellerHelper1100101100110101000111000000011011001, SellerHelper100011001111011110111110110011, SellerHelper11100101010100101110011111, SellerHelper011111010101000000010010 = GetContainerItemInfo(SellerHelper011110011011111101011010, SellerHelper1111000110011001010110101011010011) local SellerHelper1000011001010101110110110, SellerHelper111110110001110000011111100000 = SellerHelper1100001110000100101111010011110110010( SellerHelper011110011011111101011010, SellerHelper1111000110011001010110101011010011) local SellerHelper001110001101111100111010111000 = GetContainerItemLink(SellerHelper011110011011111101011010, SellerHelper1111000110011001010110101011010011) if (SellerHelper1000011001010101110110110 == SellerHelper100101001001101011000001) then GameTooltip:SetBagItem(SellerHelper011110011011111101011010, SellerHelper1111000110011001010110101011010011) GameTooltipMoneyFrame:Show() return end end end end function SellerItemButton_OnEnter() local SellerHelper100101001001101011000001 = getglobal(this:GetName() .. "Item") GameTooltip:SetOwner(SellerHelper100101001001101011000001, "ANCHOR_LEFT") local SellerHelper1000011001010101110110110, SellerHelper10000111111111100100010001110011000, SellerHelper100011000001100101000011001101100000010, SellerHelper0111111010000010101001001101011000100, SellerHelper11100101010100101110011111, SellerHelper10100000110110010111011110100010001010, SellerHelper111110110001110000011111100000 = SellerHelper01100001111001001011110001101010(this.itemIndex) if (SellerHelper1000011001010101110110110 and not SellerHelper10000111111111100100010001110011000) then SellerHelperItem_ShowTooltip(SellerHelper1000011001010101110110110) MoneyFrame_Update("GameTooltipMoneyFrame", SellerHelper111110110001110000011111100000 * SellerHelper10100000110110010111011110100010001010) GameTooltip:Show() end end function SellerHelperItem_OnEnter() GameTooltip:SetOwner(this, "ANCHOR_LEFT") local SellerHelper1000011001010101110110110, SellerHelper10000111111111100100010001110011000, SellerHelper100011000001100101000011001101100000010, SellerHelper0111111010000010101001001101011000100, SellerHelper11100101010100101110011111, SellerHelper10100000110110010111011110100010001010, SellerHelper111110110001110000011111100000 = SellerHelper01100001111001001011110001101010(this:GetParent().itemIndex) SellerHelperItem_ShowTooltip(SellerHelper1000011001010101110110110) MoneyFrame_Update("GameTooltipMoneyFrame", SellerHelper111110110001110000011111100000 * SellerHelper10100000110110010111011110100010001010) GameTooltip:Show() end function SellerHelperItem_OnLeave() GameTooltip:Hide() end function SellerHelperFrame_OnHide() end function SellerHelperItem_OnClick() local SellerHelper100101001001101011000001 = SellerHelper10001101010001101001011100010001[this:GetParent().itemIndex] if (SellerHelper_AutoSellList[SellerHelper100101001001101011000001["name"]]) then StaticPopupDialogs["AUTOSELL_REMOVE_ITEM"].context = SellerHelper100101001001101011000001 StaticPopup_Show("AUTOSELL_REMOVE_ITEM") else StaticPopupDialogs["AUTOSELL_ADD_ITEM"].context = SellerHelper100101001001101011000001 StaticPopup_Show("AUTOSELL_ADD_ITEM") end end function SellerHelper01000100101000100111110101001100100010() local SellerHelper100101001001101011000001 = StaticPopupDialogs["AUTOSELL_ADD_ITEM"].context SellerHelper_AutoSellList[SellerHelper100101001001101011000001["name"]] = SellerHelper100101001001101011000001 SellerHelper00110010101101100011101010010010000() SellerHelper_Update() end function SellerHelper0100001001111100011001011() local SellerHelper100101001001101011000001 = StaticPopupDialogs["AUTOSELL_REMOVE_ITEM"].context SellerHelper_AutoSellList[SellerHelper100101001001101011000001["name"]] = nil SellerHelper00110010101101100011101010010010000() SellerHelper_Update() end function SellerHelper_OnScroll() FauxScrollFrame_OnVerticalScroll( SellerHelper01101101101011101001010001111100, SellerHelper_Update) end function SellHelper_Button_OnClick() if (SellerHelperFrame:IsVisible()) then SellerHelperFrame_Hide() else SellerHelperFrame_Show() end end

-- AutoProfit 3.11: original quality filters, value calculation and delayed sale queue.
do
local autoProfitExceptions = {}
local totalProfit = 0
local quickTooltip = CreateFrame("GameTooltip", "SellerHelperQuickTooltip", UIParent, "GameTooltipTemplate")
local quick_SellJunk_purple, quick_SellJunk, quick_AutoProfit_Calculate, quick_AutoProfit_purple, quick_AutoProfit_AddCoin, quick_AutoSeller_ProcessLink_purple, quick_AutoSeller_ProcessLink
local autoSilent = 0
local sellTimer = CreateFrame("Frame") sellTimer.timeSinceLast = 0 sellTimer:Hide() sellTimer:SetScript( "OnUpdate", function() if not MerchantFrame:IsVisible() then sellTimer:Hide() return end sellTimer.timeSinceLast = sellTimer.timeSinceLast + arg1 if (sellTimer.timeSinceLast) > TOOLTIP_UPDATE_TIME then sellTimer.timeSinceLast = 0 local count = table.getn(sellTimer.junk) if count > 0 then local queued = sellTimer.junk[count] local bag, slot = queued[1], queued[2] local link = GetContainerItemLink(bag, slot) if not link or link ~= queued[3] or isProtected(link) then table.remove(sellTimer.junk, count) return end if CursorHasItem() or IsAltKeyDown() or IsShiftKeyDown() or IsControlKeyDown() then return end PickupContainerItem(bag, slot) if not CursorHasItem() then table.remove(sellTimer.junk, count) return end MerchantItemButton_OnClick("LeftButton") if (autoSilent == 0) then DEFAULT_CHAT_FRAME:AddMessage( "|c00bfffff快捷出售|r: 已卖 " .. GetContainerItemLink(bag, slot), 0.0, .8, 1 ) end table.remove(sellTimer.junk, count) else sellTimer:Hide() end end end ) function quick_SellJunk() sellTimer.junk = {} for bag = 0, 4 do if GetContainerNumSlots(bag) > 0 then for slot = 1, GetContainerNumSlots(bag) do local texture, itemCount, locked, quality = GetContainerItemInfo(bag, slot) if (quality == 0 or quality == 1 or quality == 2 or quality == 3 or quality == 4) then local result = quick_AutoSeller_ProcessLink(GetContainerItemLink(bag, slot)) if (result and result > 0) then table.insert(sellTimer.junk, {bag, slot, GetContainerItemLink(bag, slot)}) end end if (quality == -1) then local linkcolor = quick_AutoSeller_ProcessLink(GetContainerItemLink(bag, slot)) if (linkcolor == 1) then table.insert(sellTimer.junk, {bag, slot, GetContainerItemLink(bag, slot)}) end end end end end if table.getn(sellTimer.junk) > 0 then sellTimer:Show() end end function quick_SellJunk_purple() sellTimer.junk = {} for bag = 0, 4 do if GetContainerNumSlots(bag) > 0 then for slot = 1, GetContainerNumSlots(bag) do local texture, itemCount, locked, quality = GetContainerItemInfo(bag, slot) if quality == 4 then local result = quick_AutoSeller_ProcessLink_purple(GetContainerItemLink(bag, slot)) if (result and result > 0) then table.insert(sellTimer.junk, {bag, slot, GetContainerItemLink(bag, slot)}) end end end end end if table.getn(sellTimer.junk) > 0 then sellTimer:Show() end end function quick_AutoProfit_Calculate() for bag = 0, 4 do if GetContainerNumSlots(bag) > 0 then for slot = 1, GetContainerNumSlots(bag) do local texture, itemCount, locked, quality = GetContainerItemInfo(bag, slot) if (quality == 0 or quality == 1 or quality == 2 or quality == 3 or quality == 4) then local result = quick_AutoSeller_ProcessLink(GetContainerItemLink(bag, slot)) if (result and result > 0) then quickTooltip:SetBagItem(bag, slot) end end if (quality == -1) then local linkcolor = quick_AutoSeller_ProcessLink(GetContainerItemLink(bag, slot)) if (linkcolor == 1) then quickTooltip:SetBagItem(bag, slot) end end end end end end function quick_AutoProfit_purple() if SellerHelper_Config.HighQuality ~= 1 then return end for bag = 0, 4 do if GetContainerNumSlots(bag) > 0 then for slot = 1, GetContainerNumSlots(bag) do local texture, itemCount, locked, quality = GetContainerItemInfo(bag, slot) if quality == 4 then local result = quick_AutoSeller_ProcessLink_purple(GetContainerItemLink(bag, slot)) if (result and result > 0) then quickTooltip:SetBagItem(bag, slot) end end end end end end function quick_AutoProfit_AddCoin() if (arg1) then totalProfit = totalProfit + arg1 end end function quick_AutoSeller_ProcessLink(link) if isProtected(link) then return 0 end if not link then return 0 end local color local item local name for color, item, name in string.gfind(link, "|c(%x+)|Hitem:(%d+:%d+:%d+:%d+)|h%[(.-)%]|h|r") do if SellerHelper_Config.HighQuality == 1 then if (color == "ff9d9d9d" or color == "ffffffff" or color == "ff1eff00" or color == "ff0070dd") then for i = 1, table.getn(autoProfitExceptions) do if (link == autoProfitExceptions[i]) then return 0 end end return 1 end elseif SellerHelper_Config.HighQuality ~= 1 then if (color == "ff9d9d9d") then for i = 1, table.getn(autoProfitExceptions) do if (link == autoProfitExceptions[i]) then return 0 end end return 1 end end if (color == "ffffffff") then for i = 1, table.getn(autoProfitExceptions) do if (link == autoProfitExceptions[i]) then return 1 end end return 0 end return 0 end end function quick_AutoSeller_ProcessLink_purple(link) if isProtected(link) then return 0 end if not link then return 0 end local color local item local name for color, item, name in string.gfind(link, "|c(%x+)|Hitem:(%d+:%d+:%d+:%d+)|h%[(.-)%]|h|r") do if SellerHelper_Config.HighQuality ~= 1 then return end if (color == "ffa335ee") then for i = 1, table.getn(autoProfitExceptions) do if (link == autoProfitExceptions[i]) then return 0 end end return 1 end end end
quickTooltip:SetOwner(UIParent, "ANCHOR_NONE")
quickTooltip:SetScript("OnTooltipAddMoney", quick_AutoProfit_AddCoin)
local toggle = CreateFrame("Button", "SellerHelperHighQuality", MerchantBuyBackItem, "GameMenuButtonTemplate")
toggle:SetWidth(160); toggle:SetHeight(20)
toggle:SetPoint("RIGHT", MerchantBuyBackItem, "LEFT", -10, -35)
local function refresh()
    if not SellerHelper_Config then return end
    toggle:SetText(SellerHelper_Config.HighQuality == 1 and "出售高品质物品:开" or "出售高品质物品:关")
end
toggle:SetScript("OnShow", refresh)
toggle:SetScript("OnClick", function()
    sellTimer:Hide()
    SellerHelper_Config.HighQuality = SellerHelper_Config.HighQuality == 1 and 0 or 1
    refresh()
end)
toggle:SetScript( "OnEnter", function() GameTooltip:SetOwner(this, "ANCHOR_RIGHT") if (SellerHelper_Config.HighQuality == 1) then GameTooltip:SetText("当前状态:开") GameTooltip:AddLine( "可快捷出售:\n|Cff9d9d9d粗糙品质物品\n|Cffffffff普通品质物品\n|cff1eff00优秀品质物品\n|cff0070dd精良品质物品\n|cffa335ee史诗品质物品" ) else GameTooltip:SetText("当前状态:关") GameTooltip:AddLine( "开启后可快捷出售:\n|Cff9d9d9d粗糙品质物品\n|Cffffffff普通品质物品\n|cff1eff00优秀品质物品\n|cff0070dd精良品质物品\n|cffa335ee史诗品质物品" ) end GameTooltip:Show() end ) toggle:SetScript( "OnLeave", function() GameTooltip:Hide() end )
local rotation, rotrate = 0, 0
function SellerHelper_QuickModelReset()
    SellerHelperTreasureModel:SetModel("World/Generic/PassiveDoodads/TreasurePiles/GoldPileLarge01.m2")
    SellerHelperTreasureModel:SetScale(1)
    SellerHelperTreasureModel:SetPosition(-1, -.5, 0)
    rotation = 0
end
function SellerHelper_QuickModelRotate(elapsed)
    if rotrate > 0 then rotation = rotation + elapsed * rotrate end
    SellerHelperTreasureModel:SetRotation(rotation)
end
function SellerHelper_QuickEnter(isPurple)
    totalProfit = 0
    quickTooltip:SetOwner(UIParent, "ANCHOR_NONE")
    GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
    if isPurple then
        if SellerHelper_Config.HighQuality ~= 1 then
            GameTooltip:AddLine("出售|cffa335ee史诗品质物品|cffffffff:未开启")
            GameTooltip:AddLine("点击下方按钮可开启快捷出售高品质物品")
            GameTooltip:Show()
            return
        end
        quick_AutoProfit_purple()
        GameTooltip:AddLine("出售|cffa335ee史诗品质物品|cffffffff:已开启")
    else
        rotrate = .6
        quick_AutoProfit_Calculate()
        if SellerHelper_Config.HighQuality == 1 then
            GameTooltip:SetText("可快捷出售以下品质物品")
            GameTooltip:AddLine("|Cff9d9d9d粗糙品质物品\n|Cffffffff普通品质物品\n|cff1eff00优秀品质物品\n|cff0070dd精良品质物品")
        else
            GameTooltip:SetText("只出售粗糙品质物品")
            GameTooltip:AddLine("点击下方按钮可开启快捷出售高品质物品")
        end
    end
    if totalProfit > 0 then
        SetTooltipMoney(GameTooltip, totalProfit)
    else
        GameTooltip:AddLine("你的背包里没有可卖物品", 1.0, 1.0, 1.0, 1)
        if not isPurple then rotrate = 0 end
    end
    GameTooltip:Show()
end
function SellerHelper_QuickLeave(isPurple)
    GameTooltip:Hide()
    totalProfit = 0
    if not isPurple then rotrate = 0 end
end
function SellerHelper_QuickClick(isPurple)
    if totalProfit > 0 then GameTooltip:Hide() end
    if isPurple then
        if SellerHelper_Config.HighQuality == 1 then quick_SellJunk_purple() end
    else
        rotrate = 0
        quick_SellJunk()
    end
end
function SellerHelper_QuickLayout()
    MerchantRepairText:SetText("")
    MerchantRepairAllButton:SetPoint("BOTTOMRIGHT", MerchantFrame, "BOTTOMLEFT", 95, 91)
    SellerHelperPurpleSell:SetPoint("LEFT", MerchantRepairAllButton, "RIGHT", 2, 0)
    SellerHelperQuickSell:SetPoint("LEFT", SellerHelperPurpleSell, "RIGHT", 4, 0)
    SellerHelperTreasureModel:SetPoint("CENTER", SellerHelperQuickSell, "CENTER", 0, 0)
end
function SellerHelper_QuickSellSetEnabled(enabled)
    if enabled then
        SellerHelperPurpleSell:Show()
        SellerHelperQuickSell:Show()
        SellerHelperTreasureModel:Show()
        toggle:Show()
        refresh()
    else
        SellerHelperPurpleSell:Hide()
        SellerHelperQuickSell:Hide()
        SellerHelperTreasureModel:Hide()
        toggle:Hide()
        sellTimer:Hide()
    end
end
toggle:Hide()
end
