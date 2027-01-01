local function aNewFrame(framename, parent, width, height, point, relativeTo, relativePoint, xOffset, yOffset, r, g, b, a)
    local frame = CreateFrame("Frame", framename, UIParent)
    frame:SetWidth(width)
    frame:SetHeight(height)
    frame:SetPoint(point, relativeTo, relativePoint, xOffset, yOffset)
    frame:SetBackdrop({
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true,
        tileSize = 16,
        edgeSize = 16,
        insets = { left = 4, right = 4, top = 4, bottom = 4 }
    })
    frame:SetBackdropColor(r, g, b, a)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", function() frame:StartMoving() end)
    frame:SetScript("OnDragStop", function() frame:StopMovingOrSizing() end)
    return frame
end


local function aNewButton2(buttonname, parentframe, width, height, point, relativeTo, relativePoint, xOffset, yOffset, text, tooltip, bgr, bgg, bgb, bga)

    local button = CreateFrame("Button", buttonname, parentframe)
    button:SetWidth(width)
    button:SetHeight(height)
    button:SetPoint(point, relativeTo, relativePoint, xOffset, yOffset)
    
    local buttonText = button:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    buttonText:SetPoint("CENTER", button, "CENTER", 0, 0)
    buttonText:SetText(text)
    buttonText:SetTextColor(1, 1, 1)

    local buttonBg = button:CreateTexture(nil, "BACKGROUND")
    buttonBg:SetAllPoints()
    buttonBg:SetTexture(bgr, bgg, bgb, bga)

    button:SetScript("OnEnter", function()
        GameTooltip:SetOwner(this, "ANCHOR_LEFT")
        GameTooltip:SetText(tooltip)
        GameTooltip:Show()
        buttonBg:SetTexture(bgr + 0.2, bgg + 0.2, bgb + 0.2 , bga + 0.2)
    end)
    button:SetScript("OnLeave", function()
        buttonBg:SetTexture(bgr, bgg, bgb, bga)
        GameTooltip:Hide()
    end)
    return button
end
-- ========== 创建主框架 ==========
local frame1 = aNewFrame("BossTeleportFrame", UIParent, 185, 120, "CENTER", UIParent, "CENTER", 0, 0, 0, 0, 0, 0.8)

-- ========== 获取数据 ==========
-- Coordinate data is read directly from MapMasterDB at refresh time.

-- ========== 创建列表框架 ==========
local listFrame = CreateFrame("Frame", nil, BossTeleportFrame)
listFrame:SetPoint("TOP", BossTeleportFrame, "TOP", 0, -5)
listFrame:SetPoint("BOTTOM", BossTeleportFrame, "BOTTOM", 0, 5)
listFrame:SetWidth(180)

-- ========== 重置副本按钮 ==========
local button1 = aNewButton2("刷新按钮", frame1, 16, 16, "TOPLEFT", frame1, "TOPLEFT", 5, -5, "R", "重置副本", 0.2, 0.8, 0.2, 0.8)
button1:SetScript("OnClick", function()
    ResetInstances()
end)

-- ========== 自动点击按钮 ==========
local autoButton = aNewButton2("自动点击按钮", frame1, 16, 16, "LEFT", button1, "RIGHT", 4, 0, "A", "自动按顺序瞬移", 0.8, 0.8, 0.2, 0.8)

local addPositionButton = aNewButton2("MapMasterAddCurrentPosition", frame1, 16, 16, "LEFT", autoButton, "RIGHT", 4, 0, "+", "添加当前坐标", 128/255, 85/255, 176/255, 0.8)
local positionRequest
local positionListener = CreateFrame("Frame")
positionListener:Hide()

local function stopPositionListener()
    local request = positionRequest
    positionRequest = nil
    positionListener:Hide()
    if request and ChatFrame1.AddMessage == request.listener then
        ChatFrame1.AddMessage = request.original
    end
end

positionListener:SetScript("OnUpdate", function()
    if positionRequest and GetTime() > positionRequest.deadline then
        stopPositionListener()
    end
end)

function MapMaster_RequestCurrentCoordinates(callback)
    if positionRequest and GetTime() <= positionRequest.deadline then return end
    stopPositionListener()

    local request = {deadline=GetTime()+3,original=ChatFrame1.AddMessage}
    request.listener = function(frame, message, ...)
        request.original(frame, message, unpack(arg, 1, arg.n))
        if positionRequest ~= request or GetTime() > request.deadline or type(message) ~= "string" then return end
        local _, _, x, y, z = string.find(message,
            "^%s*获取>>[Xx]:%s*([+-]?%d+%.?%d*)%s*,%s*[Yy]:%s*([+-]?%d+%.?%d*)%s*,%s*[Zz]:%s*([+-]?%d+%.?%d*)%s*$")
        if not x or x == "12345678" or y == "12345678" or z == "12345678" then return end
        stopPositionListener()
        callback(x, y, z)
    end
    positionRequest = request
    ChatFrame1.AddMessage = request.listener
    positionListener:Show()
    ChatFrame1:AddMessage("获取>>".."X:12345678,Y:12345678,Z:12345678")
end
addPositionButton:SetScript("OnClick", function()
    MapMaster_RequestCurrentCoordinates(MapMaster_SaveCurrentWorldPosition)
end)

-- ========== 隐藏按钮 ==========
local hideButton = aNewButton2("隐藏按钮", frame1, 16, 16, "TOPRIGHT", frame1, "TOPRIGHT", -5, -5, "H", "隐藏界面", 0.8, 0.2, 0.2, 0.8)
hideButton:SetScript("OnClick", function()
        frame1:Hide()
end)

local otherRegionButton = aNewButton2("MapMasterOtherRegion", frame1, 16, 16, "RIGHT", hideButton, "LEFT", -4, 0, "O", "传送到其它地区", 0.8, 0.2, 0.2, 0.8)
MapMaster_CreateExistingCoordinatePicker(frame1,nil,nil,function() return "player" end,otherRegionButton)

-- Unified entry points (BigFace information bar or standalone minimap menu).
function MapMaster_ToggleTeleportList()
    if frame1:IsShown() then
        frame1:Hide()
    else
        frame1:Show()
        UpdateBossList()
    end
end
function MapMaster_RefreshTeleportList()
    if frame1:IsShown() then UpdateBossList() end
end

-- ========== 当前区域显示 ==========
local zoneText = listFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
zoneText:SetPoint("TOP", listFrame, "TOP", 0, 0)
zoneText:SetText("")

-- ========== 按钮池 ==========
local buttonPool = {}
local buttons = {}
buttonCount = 0

-- 自动点击控制
local autoClickIndex = 0
local autoClickRunning = false
local autoClickTimer = 0

-- ========== 自动点击所有Boss按钮 ==========
autoButton:SetScript("OnClick", function()
    if autoClickRunning then
        -- STOP
        autoClickRunning = false
        DEFAULT_CHAT_FRAME:AddMessage("|cFFFF0000自动传送停止|r")
    else
        -- START
        if buttonCount == 0 then
            DEFAULT_CHAT_FRAME:AddMessage("|cFFFF0000没有地点可以传送|r")
            return
        end
        autoClickIndex = 1
        autoClickRunning = true
        autoClickTimer = GetTime()
        DEFAULT_CHAT_FRAME:AddMessage(
            "|cFF00FF00开始自动传送，共 "..buttonCount.." 个地点|r"
        )
    end
end)

-- ========== 延迟刷新 ==========
local delayFrame = CreateFrame("Frame")
local delayFunc = nil
local delayStart = 0
delayFrame:SetScript("OnUpdate", function()
    if delayFunc and GetTime() - delayStart >= 0.5 then
        delayFunc()
        delayFunc = nil
    end
end)
local autoClickFrame = CreateFrame("Frame")
local function SimpleDelay(func)
    delayFunc = func
    delayStart = GetTime()
end

autoClickFrame:SetScript("OnUpdate", function()
    if autoClickRunning then
        if GetTime()-autoClickTimer >= 2 then
            if autoClickIndex <= buttonCount then
                buttons[autoClickIndex]:Click()
                autoClickIndex = autoClickIndex + 1
                autoClickTimer = GetTime()
            else
                autoClickRunning=false
                DEFAULT_CHAT_FRAME:AddMessage("|cFF00FF00自动传送完成|r")
            end
        end
    end
end)

-- ========== 点击Boss ==========
local function OnBossClick(boss)
    if not boss then return end
    MapMaster_Teleport(boss)
end

-- Saved single selection per instance; display only.
local function selectionZone(record)
    if not record or not record.zone or not MapMaster_AtlasData[record.zone] then return end
    return (Atlas_GetFixedZoneText and Atlas_GetFixedZoneText()) or GetRealZoneText()
end
local function selectionKey(record)
    return table.concat({record.zone,record[1],record[2],record[3],record[4]},"|")
end
local function isSelected(record)
    local zone=selectionZone(record)
    return zone and MapMasterDB.DefaultInstancePoint and MapMasterDB.DefaultInstancePoint[zone]==selectionKey(record)
end
local function paintRow(btn,hover)
    if isSelected(btn.record) then
        btn.bg:SetTexture(0.13,0.52,0.13)
    elseif hover then
        btn.bg:SetTexture(0.3,0.3,0.5)
    else
        btn.bg:SetTexture(0.2,0.2,0.3)
    end
end
local function toggleSelection(record)
    local zone=selectionZone(record)
    if not zone then return end
    MapMasterDB.DefaultInstancePoint=MapMasterDB.DefaultInstancePoint or {}
    if isSelected(record) then
        MapMasterDB.DefaultInstancePoint[zone]=nil
    else
        MapMasterDB.DefaultInstancePoint[zone]=selectionKey(record)
    end
    UpdateBossList()
end

-- ========== 获取按钮 ==========
local function GetButton()
    local btn = table.remove(buttonPool)
    if not btn then
        btn = CreateFrame("Button", nil, listFrame)
        btn:SetHeight(18)
        btn:SetWidth(100)
        local bg = btn:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetTexture(0.2, 0.2, 0.3)
        btn.bg = bg
        local text = btn:CreateFontString( nil, "OVERLAY", "GameFontWhite" )
        text:SetPoint("LEFT", btn, "LEFT", 5, 0)
        text:SetFontObject(GameFontNormalSmall)
        btn.text = text
        btn:SetScript("OnEnter", function()
            paintRow(btn,true)
            if btn.record then
                GameTooltip:SetOwner(btn, "ANCHOR_LEFT")
                GameTooltip:SetText(btn.record[1] or "")
                GameTooltip:AddLine("左键: 传送至此",1,1,1)
                if selectionZone(btn.record) then
                    GameTooltip:AddLine("右键: 进入副本自动传送到此处",1,1,1)
                end
                GameTooltip:Show()
            end
            if AtlasPins_HighlightRecords then AtlasPins_HighlightRecords({btn.record}) end
        end)
        btn:SetScript( "OnLeave", function()
            paintRow(btn,false)
            GameTooltip:Hide()
            if AtlasPins_HighlightRecords then AtlasPins_HighlightRecords(nil) end
        end)
    end
    return btn
end

-- ========== 回收按钮 ==========
local function RecycleButton(btn)
    if AtlasPins_HighlightRecords then AtlasPins_HighlightRecords(nil) end
    btn.record=nil
    btn:SetScript("OnClick", nil)
    btn:Hide()
    table.insert(buttonPool, btn)
end

-- ========== 刷新列表 ==========
function UpdateBossList()
    local zone = GetRealZoneText() or ""
    local instanceZone = (Atlas_GetFixedZoneText and Atlas_GetFixedZoneText()) or zone
    local inInstance = false
    for _, maps in ipairs({AtlasEK or {}, AtlasKalimdor or {}}) do
        for _, info in pairs(maps) do
            if info.ZoneName == instanceZone then
                inInstance = true
                break
            end
        end
        if inInstance then break end
    end
    if inInstance then
        addPositionButton:Hide()
        addPositionButton:Disable()
    else
        addPositionButton:Enable()
        addPositionButton:Show()
    end
    zoneText:SetText("|cFFFFFF00" .. zone .. "|r")
    -- 清理旧按钮
    for i = 1, buttonCount do
        RecycleButton(buttons[i])
        buttons[i] = nil
    end
    buttonCount = 0
    local displayData = MapMaster_ListCurrent()
    if table.getn(displayData)==0 then
        BossTeleportFrame:SetHeight(50)
        return
    end
    local y = -20
    local index = 1
    -- 最小宽度
    local maxWidth = 120
    while true do
        local boss = displayData[index]
        if not boss then
            break
        end
        local btn = GetButton()
        btn.record=boss
        paintRow(btn,false)
        btn:RegisterForClicks("LeftButtonUp","RightButtonUp")
        btn:SetParent(listFrame)
        btn:SetPoint("TOP", listFrame, "TOP", 0, y)
        btn.text:SetText(boss[1] or "")
        btn.text:SetTextColor(MapMaster_CoordinateColor(boss,displayData))
        btn.text:ClearAllPoints()
        btn.text:SetPoint("CENTER", btn, "CENTER", 0, 0)
        --========================
        -- 自动计算文字宽度
        --========================
        local textWidth = btn.text:GetStringWidth() + 10
        if textWidth > maxWidth then
            maxWidth = textWidth
        end
        btn:SetScript("OnClick", function()
            if arg1=="RightButton" then
                toggleSelection(boss)
            else
                OnBossClick(boss)
            end
        end)
        btn:Show()
        buttonCount = buttonCount + 1
        buttons[buttonCount] = btn
        y = y - 19
        index = index + 1
    end
    --=========================
    -- 限制窗口最大宽度
    --=========================
    if maxWidth < 200 then
        maxWidth = 200
    end
    BossTeleportFrame:SetWidth(maxWidth + 10)
    listFrame:SetWidth(maxWidth)
    for i = 1, buttonCount do
        buttons[i]:SetWidth(maxWidth)
    end
    --=========================
    -- 高度自动调整
    --=========================
    local totalHeight = 30 + (buttonCount * 19)
    if totalHeight < 50 then
        totalHeight = 50
    end
    BossTeleportFrame:SetHeight(totalHeight)
    listFrame:SetHeight(totalHeight - 10)
end

-- ========== 地图变化刷新 ==========
BossTeleportFrame:RegisterEvent("ZONE_CHANGED")
BossTeleportFrame:RegisterEvent("ZONE_CHANGED_INDOORS")
BossTeleportFrame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
BossTeleportFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
local visibilityRestored=false
local lastAutoInstanceZone
BossTeleportFrame:SetScript(
"OnEvent", function()
    if event=="PLAYER_ENTERING_WORLD" and not visibilityRestored then
        visibilityRestored=true
        if MapMasterDB.TeleportListShown then frame1:Show() else frame1:Hide() end
    end
    SimpleDelay(function()
        if BossTeleportFrame:IsVisible() then UpdateBossList() end
        local zone=(Atlas_GetFixedZoneText and Atlas_GetFixedZoneText()) or GetRealZoneText()
        if not zone or zone=="" then return end
        if zone==lastAutoInstanceZone then return end
        lastAutoInstanceZone=zone
        if not MapMasterDB.DefaultInstancePoint or not MapMasterDB.DefaultInstancePoint[zone] then return end
        for _,record in ipairs(MapMaster_ListCurrent()) do
            if isSelected(record) then
                OnBossClick(record)
                break
            end
        end
    end)
end)

-- 初始化：等待保存变量加载后恢复上次开关状态。
UpdateBossList()
frame1:Hide()
frame1:SetScript("OnShow",function()
    if visibilityRestored then MapMasterDB.TeleportListShown=true end
end)
frame1:SetScript("OnHide",function()
    if AtlasPins_HighlightRecords then AtlasPins_HighlightRecords(nil) end
    if visibilityRestored then MapMasterDB.TeleportListShown=false end
end)