-- SmartLoot 通报模块
SmartLootAnnounce = {}

function SmartLootAnnounce:new(parent)
    local obj = {}
    setmetatable(obj, self)
    self.__index = self
    
    obj.parent = parent
    obj:Initialize()
    return obj
end

function SmartLootAnnounce:Initialize()
    -- 通报频道配置
    -- pos 参数说明: {"锚点", X坐标, Y坐标}
    -- X坐标: 数字越大按钮越靠右
    -- Y坐标: 数字越大按钮越靠上
    self.announceChannels = {
        {name = "SAY", display = "说", tooltipName = "说", color = {1, 1, 1, 0.7}, pos = {"TOPLEFT", 20, 0}},
        {name = "PARTY", display = "队", tooltipName = "队伍", color = {0.1, 0.5, 0.7, 0.7}, pos = {"TOPLEFT", 52, 0}},
        {name = "GUILD", display = "公", tooltipName = "公会", color = {0, 0.8, 0, 0.7}, pos = {"TOPLEFT", 84, 0}},
        {name = "RAID", display = "团", tooltipName = "团队", color = {0.85, 0.2, 0.1, 0.7}, pos = {"TOPLEFT", 116, 0}}
    }
    
    self.configPanelCreated = false
    self.buttonsCreated = false
    self.eventFrame = CreateFrame("Frame")
end

function SmartLootAnnounce:Enable()
    self:CreateAnnounceButtons()
    self:CreateConfigPanel()
    self:RegisterEvents()
    
    -- 添加右键菜单选项
    self:AddRightClickMenu()
end

function SmartLootAnnounce:Disable()
    self:UnregisterEvents()
    if self.configPanel and self.configPanel:IsShown() then
        self.configPanel:Hide()
    end
end

function SmartLootAnnounce:RegisterEvents()
    self.eventFrame:RegisterEvent("LOOT_OPENED")
    self.eventFrame:RegisterEvent("LOOT_SLOT_CLEARED")
    self.eventFrame:SetScript("OnEvent", function()
        if event == "LOOT_OPENED" then
            self:OnLootOpened()
        elseif event == "LOOT_SLOT_CLEARED" then
            self:OnLootSlotCleared()
        end
    end)
end

function SmartLootAnnounce:UnregisterEvents()
    self.eventFrame:UnregisterAllEvents()
    self.eventFrame:SetScript("OnEvent", nil)
end

function SmartLootAnnounce:OnLootOpened()
    -- 拾取打开时的处理
    if not self.buttonsCreated then
        self:CreateAnnounceButtons()
    end
    
    -- 确保通报按钮显示
    if self.parent.announceFrame then
        self.parent.announceFrame:Show()
    end
end

function SmartLootAnnounce:OnLootSlotCleared()
    -- 拾取槽清除后的处理
    if GetNumLootItems() == 0 then
        self:HideAnnounceButtons()
    end
end

function SmartLootAnnounce:HideAnnounceButtons()
    -- 隐藏通报按钮
    if self.parent.announceFrame then
        self.parent.announceFrame:Hide()
    end
end

function SmartLootAnnounce:CreateAnnounceButtons()
    if self.buttonsCreated or not self.parent.announceFrame then
        return
    end
    
    -- ==================== 整体位置调整 ====================
    -- 调整整个通报框架的位置，相对于拾取窗口
    -- 参数说明: ("锚点", 父框架, "父框架锚点", X偏移, Y偏移)
    -- X偏移: 正数向右移动，负数向左移动
    -- Y偏移: 正数向上移动，负数向下移动
    self.parent.announceFrame:ClearAllPoints()
    self.parent.announceFrame:SetPoint("TOP", self.parent.frame, "TOP", 5, -42)  -- 整体位置
    
    -- 调整通报框架的整体大小
    self.parent.announceFrame:SetWidth(140)  -- 整体宽度，根据按钮数量和间距调整
    self.parent.announceFrame:SetHeight(25)  -- 整体高度，根据按钮高度调整
    
    for i, channel in ipairs(self.announceChannels) do
        self:CreateAnnounceButton(i, channel)
    end
    
    self.buttonsCreated = true
    self.parent.announceFrame:Show()
end

function SmartLootAnnounce:CreateAnnounceButton(index, channel)
    local button = CreateFrame("Button", "SmartLootAnnounceButton" .. index, self.parent.announceFrame)
    
    button:SetWidth(32)
    button:SetHeight(24)
    button:SetPoint("TOPLEFT", self.parent.announceFrame, "TOPLEFT", channel.pos[2], channel.pos[3])
    
    button:SetBackdrop({
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, 
        tileSize = 16, 
        edgeSize = 16,
        insets = {left = 4, right = 4, top = 4, bottom = 4}
    })
    button:SetBackdropBorderColor(0, 0, 0, 1)
    button:SetBackdropColor(unpack(channel.color))
    
    -- ==================== 按钮文字调整 ====================
    local buttonText = button:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    buttonText:SetText(channel.display)
    
    -- ==================== 文字位置设置 ====================
    -- 参数说明: ("锚点", 参考框架, "参考锚点", X偏移, Y偏移)
    buttonText:SetPoint("CENTER", button, "CENTER", -1, 0)  -- 文字相对于按钮中心的位置
    
    -- ==================== 文字大小设置 ====================
    local fontName, fontHeight, fontFlags = buttonText:GetFont()
    buttonText:SetFont(fontName, 15, fontFlags)  -- 字体大小
    
    buttonText:SetTextColor(1, 1, 1)

    local textOffsetX, textOffsetY = 0, 0

    if channel.name == "SAY" then
        textOffsetX, textOffsetY = -1, 0      -- 说按钮文字向上1像素
    elseif channel.name == "PARTY" then
        textOffsetX, textOffsetY = 0, 0      -- 队按钮文字居中
    elseif channel.name == "GUILD" then
        textOffsetX, textOffsetY = -1, 0     -- 公按钮文字向下1像素
    elseif channel.name == "RAID" then
        textOffsetX, textOffsetY = -1, 0      -- 团按钮文字向右1像素
    end

buttonText:SetPoint("CENTER", button, "CENTER", textOffsetX, textOffsetY)
    
    button:SetScript("OnEnter", function()
        button:SetBackdropColor(
            math.min(channel.color[1] * 1.3, 1),
            math.min(channel.color[2] * 1.3, 1),
            math.min(channel.color[3] * 1.3, 1),
            channel.color[4]
        )
        GameTooltip:SetOwner(button, "ANCHOR_TOP", 0, 2)
        GameTooltip:SetText("点击通报到 " .. channel.tooltipName .. " 频道")
        GameTooltip:Show()
    end)
    
    button:SetScript("OnLeave", function()
        button:SetBackdropColor(unpack(channel.color))
        GameTooltip:Hide()
    end)
    
    button:SetScript("OnClick", function()
        self:AnnounceLoot(channel.name)
    end)
    
    return button
end

-- 如果要整体调整按钮间距，可以修改 Initialize() 函数中的 pos 参数：
-- 示例：更紧凑的布局
-- self.announceChannels = {
--     {name = "SAY", display = "说", tooltipName = "说", color = {1, 1, 1, 0.7}, pos = {"TOPLEFT", 15, 0}},
--     {name = "PARTY", display = "队", tooltipName = "队伍", color = {0.1, 0.5, 0.7, 0.7}, pos = {"TOPLEFT", 40, 0}},
--     {name = "GUILD", display = "公", tooltipName = "公会", color = {0, 0.8, 0, 0.7}, pos = {"TOPLEFT", 65, 0}},
--     {name = "RAID", display = "团", tooltipName = "团队", color = {0.85, 0.2, 0.1, 0.7}, pos = {"TOPLEFT", 90, 0}}
-- }

function SmartLootAnnounce:AnnounceLoot(channelName)
    if self.parent.preview then return end
    local unitClassification = UnitClassification("target")
    local is_worldboss = (unitClassification == "worldboss")    
    local targetName = UnitName("target")
    local targetIsDead = UnitIsDead("target")
    local chest_or_other = not targetIsDead
    
    -- 检查频道是否可用
    if channelName == "PARTY" and GetNumPartyMembers() == 0 then
        self.parent:Print("|cFFFF0000错误：|r 你不在一个队伍中。")
        return
    elseif channelName == "RAID" and GetNumRaidMembers() == 0 then
        self.parent:Print("|cFFFF0000错误：|r 你不在一个团队中。")
        return
    elseif channelName == "GUILD" and not IsInGuild() then
        self.parent:Print("|cFFFF0000错误：|r 你不在一个公会中。")
        return
    end

    -- 获取掉落物品（过滤品质）
    local items = {}
    local qualityThreshold = self.parent.db.profile.announceQualityThreshold or 1
    
    for i = 1, GetNumLootItems() do
        local texture, item, quantity, quality = GetLootSlotInfo(i)
        local link = GetLootSlotLink(i)
        
        -- 检查物品品质是否达到阈值
        if link and quality and quality >= qualityThreshold then
            table.insert(items, {
                link = link,
                quality = quality,
                name = item,
                quantity = quantity
            })
        end
    end

    if table.getn(items) == 0 then
        local qualityNames = {"灰色", "白色", "绿色", "蓝色", "紫色", "橙色"}
        local currentThreshold = qualityNames[qualityThreshold + 1] or "未知"
        self.parent:Print("|cFFFFFF00提示：|r 没有" .. currentThreshold .. "及以上品质的物品可通报。")
        return
    end
    
    -- 构建前缀
    local prefix
    if targetIsDead and is_worldboss then
        prefix = ">>BOSS-" .. (targetName or "未知") .. "<<掉落："
    elseif chest_or_other then
        prefix = ">>宝箱或其他<<掉落："
    else
        prefix = ">>小怪-" .. (targetName or "未知") .. "<<掉落："
    end
    
    -- 发送消息
    local success = true
    if self.parent.db.profile.mergeItems then
        local merged = {}
        for i, itemData in ipairs(items) do
            if self.parent.db.profile.showItemNumbers then
                table.insert(merged, string.format("%d.%s", i, itemData.link))
            else
                table.insert(merged, itemData.link)
            end
        end
        local message = prefix .. table.concat(merged, " ")
        if string.len(message) > 255 then
            -- 消息过长，分割发送
            SendChatMessage(prefix, channelName)
            for i, item in ipairs(merged) do
                SendChatMessage(item, channelName)
            end
        else
            SendChatMessage(message, channelName)
        end
    else
        SendChatMessage(prefix, channelName)
        for i, itemData in ipairs(items) do
            if self.parent.db.profile.showItemNumbers then
                SendChatMessage("掉落("..i.."):"..itemData.link, channelName)
            else
                SendChatMessage("- "..itemData.link, channelName)
            end
        end
    end
    
    if success then
        local qualityNames = {"灰色", "白色", "绿色", "蓝色", "紫色", "橙色"}
        local currentThreshold = qualityNames[qualityThreshold + 1] or "未知"
        self.parent:Print("|cFF00FF00成功：|r " .. currentThreshold .. "及以上品质战利品已通报到 " .. channelName .. " 频道")
    end
end

function SmartLootAnnounce:CreateConfigPanel()
    if self.configPanelCreated then
        return
    end
    
    self.configPanel = CreateFrame("Frame", "SmartLootConfigPanel", UIParent)
    local panel = self.configPanel
    
    -- 增加面板高度以容纳新控件
    panel:SetWidth(320)
    panel:SetHeight(200)  -- 从180增加到220
    panel:SetPoint("CENTER", UIParent, "CENTER")
    panel:SetBackdrop({
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile = true, tileSize = 32, edgeSize = 32,
        insets = {left = 11, right = 12, top = 12, bottom = 11}
    })
    panel:SetFrameStrata("DIALOG")
    panel:Hide()

    local header = panel:CreateTexture(nil, "ARTWORK")
    header:SetTexture("Interface\\DialogFrame\\UI-DialogBox-Header")
    header:SetWidth(320)
    header:SetHeight(64)
    header:SetPoint("TOP", panel, 0, 12)
    
    local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOP", header, "TOP", 0, -14)
    title:SetText("SmartLoot 设置")

    panel:EnableMouse(true)
    panel:SetMovable(true)
    panel:RegisterForDrag("LeftButton")

    panel:SetScript("OnDragStart", function()
        panel:StartMoving()
    end)

    panel:SetScript("OnDragStop", function()
        panel:StopMovingOrSizing()
    end)

    -- 合并物品选项
    local mergeCheckbox = CreateFrame("CheckButton", "SmartLootMergeCheckbox", panel, "OptionsCheckButtonTemplate")
    mergeCheckbox:SetPoint("TOPLEFT", 30, -30)
    mergeCheckbox:SetChecked(self.parent.db.profile.mergeItems)
    getglobal(mergeCheckbox:GetName().."Text"):SetText("合并所有物品到一行")
    mergeCheckbox:SetScript("OnClick", function()
        self.parent.db.profile.mergeItems = mergeCheckbox:GetChecked()
        self.parent:Print("|cFF00FF00设置已更新：|r 合并物品 - " .. (mergeCheckbox:GetChecked() and "开启" or "关闭"))
    end)
    
    -- 显示序号选项
    local numbersCheckbox = CreateFrame("CheckButton", "SmartLootNumbersCheckbox", panel, "OptionsCheckButtonTemplate")
    numbersCheckbox:SetPoint("TOPLEFT", 30, -60)
    numbersCheckbox:SetChecked(self.parent.db.profile.showItemNumbers)
    getglobal(numbersCheckbox:GetName().."Text"):SetText("显示物品序号")
    numbersCheckbox:SetScript("OnClick", function()
        self.parent.db.profile.showItemNumbers = numbersCheckbox:GetChecked()
        self.parent:Print("|cFF00FF00设置已更新：|r 显示序号 - " .. (numbersCheckbox:GetChecked() and "开启" or "关闭"))
    end)
    
    -- ==================== 新增：品质阈值滑块 ====================
    local qualityLabel = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    qualityLabel:SetPoint("TOPLEFT", 30, -100)
    qualityLabel:SetText("通报品质阈值：")
    
    -- 品质阈值滑块 - 调整到与文字同一行
    local slider = CreateFrame("Slider", "SmartLootQualitySlider", panel, "OptionsSliderTemplate")
    slider:SetPoint("LEFT", qualityLabel, "RIGHT", 10, 0)  -- 在文字右边10像素
    slider:SetWidth(150)  -- 稍微减小宽度以适应一行
    slider:SetHeight(17)
    slider:SetMinMaxValues(0, 5)  -- 0=灰色, 1=白色, 2=绿色, 3=蓝色, 4=紫色, 5=橙色
    slider:SetValueStep(1)
    slider:SetValue(self.parent.db.profile.announceQualityThreshold or 1)
    
    -- 滑块文字
    getglobal(slider:GetName().."Low"):SetText("|cFF808080灰色|r")
    getglobal(slider:GetName().."High"):SetText("|cFFFF8000橙色|r")
    
    -- 当前值显示
    local valueText = slider:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    valueText:SetPoint("TOP", slider, "BOTTOM", 0, -5)
    
    -- 更新滑块显示
    local function UpdateSliderDisplay()
        local value = slider:GetValue()
        local qualityNames = {
            [0] = "|cFF808080灰色及以上|r",
            [1] = "|cFFFFFFFF白色及以上|r", 
            [2] = "|cFF00FF00绿色及以上|r",
            [3] = "|cFF0070DD蓝色及以上|r",
            [4] = "|cFFA335EE紫色及以上|r",
            [5] = "|cFFFF8000橙色|r"
        }
        valueText:SetText(qualityNames[value] or "未知")
        self.parent.db.profile.announceQualityThreshold = value
    end
    
    slider:SetScript("OnValueChanged", function()
        UpdateSliderDisplay()
    end)
    
    slider:SetScript("OnMouseUp", function()
        self.parent:Print("|cFF00FF00设置已更新：|r 通报品质阈值 - " .. valueText:GetText())
    end)
    
    -- 初始化显示
    UpdateSliderDisplay()
    
    -- 关闭按钮
    local closeButton = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    closeButton:SetWidth(100)
    closeButton:SetHeight(22)
    closeButton:SetPoint("BOTTOM", 0, 20)
    closeButton:SetText("关闭")
    closeButton:SetScript("OnClick", function() 
        panel:Hide() 
    end)
    
    self.configPanelCreated = true
end

function SmartLootAnnounce:ToggleConfigPanel()
    if not self.configPanelCreated then
        self:CreateConfigPanel()
    end
    
    if self.configPanel:IsShown() then
        self.configPanel:Hide()
    else
        self.configPanel:Show()
    end
end

function SmartLootAnnounce:AddRightClickMenu()
    -- 确保 UnitPopupButtons 表存在
    if not UnitPopupButtons then
        UnitPopupButtons = {}
    end
    
    -- 添加自定义菜单项
    UnitPopupButtons["SMARTLOOT_CONFIG"] = {
        text = "SmartLoot 设置",
        dist = 0,
    }
    
    -- 添加到玩家菜单
    if not UnitPopupMenus then
        UnitPopupMenus = {}
    end
    
    if not UnitPopupMenus["SELF"] then
        UnitPopupMenus["SELF"] = {}
    end
    
    -- 检查是否已经添加过
    local alreadyAdded = false
    for _, value in ipairs(UnitPopupMenus["SELF"]) do
        if value == "SMARTLOOT_CONFIG" then
            alreadyAdded = true
            break
        end
    end
    
    if not alreadyAdded then
        table.insert(UnitPopupMenus["SELF"], "SMARTLOOT_CONFIG")
    end
    
    -- Hook UnitPopup_OnClick 函数
    if not self.unitPopupHooked then
        local orig_UnitPopup_OnClick = UnitPopup_OnClick
        UnitPopup_OnClick = function()
            local dropdownFrame = getglobal(UIDROPDOWNMENU_INIT_MENU)
            local button = this.value
            
            if button == "SMARTLOOT_CONFIG" then
                self:ToggleConfigPanel()
                return
            end
            
            if orig_UnitPopup_OnClick then
                orig_UnitPopup_OnClick()
            end
        end
        self.unitPopupHooked = true
    end
end