-- 基于 XLoot 的智能拾取框架，集成通报功能
SmartLoot = { hooks = {} }

SmartLoot.revision = tonumber((string.gsub("$Revision: 1 $", "^%$Revision: (%d+) %$$", "%1")))


local _G = getfenv(0)

SmartLoot.compat = string.find(GetBuildInfo(), "^2%.")

function SmartLoot:OnInitialize()
    SmartLootDB = SmartLootDB or {}
    SmartLootDB.profiles = SmartLootDB.profiles or {}
    local key = SmartLootDB.profileKeys and SmartLootDB.profileKeys[UnitName("player").." - "..GetRealmName()] or "Default"
    SmartLootDB.profiles[key] = SmartLootDB.profiles[key] or SmartLootDB.profile or {}
    self.db = { profile = SmartLootDB.profiles[key] }
    
    self.overflowWarning = false
    
    self.dbDefaults = {
        scale = 1,
        cursor = true,
        debug = false,
        smartsnap = true,
        snapoffset = 0,
        collapse = true,
        lootexpand = false,
        texcolor = true,
        lootqualityborder = true,
        loothighlightframe = true,
        loothighlightthreshold = 1,
        lock = false,
        pos = { x = (UIParent:GetWidth()/2), y = (UIParent:GetHeight()/2) },
        forcecompat = false,
        autoclosedelay = 0,
        -- SmartLoot 新增配置
        mergeItems = false,
        showItemNumbers = true,
        announceQualityThreshold = 1,  -- 新增：品质阈值 (0=灰色, 1=白色, 2=绿色, 3=蓝色, 4=紫色, 5=橙色)
    };
    local function defaults(db, values)
        for k,v in pairs(values) do
            if type(v)=="table" then
                if type(db[k])~="table" then db[k]={} end
                defaults(db[k],v)
            elseif db[k]==nil then db[k]=v end
        end
    end
    defaults(self.db.profile,self.dbDefaults)
    -- Restore native scale for profiles using the previous default.
    if self.db.profile.scale == 0.9 then self.db.profile.scale = 1 end
    self.compat = self.db.profile.forcecompat == true and true or self.compat
    
    self.numButtons = 0
    self.buttons = {}
    self.frames = {}
    self.currentloot = {}
    self.visible = false
    self.loothasbeenexpanded = false
    self:SetupFrames()
    
    self:LoadAnnounceModule()
    if self.db.profile.enabled == nil then self.db.profile.enabled = true end

end

function SmartLoot:LoadAnnounceModule()
    if not self.announceModule then
        self.announceModule = SmartLootAnnounce:new(self)
    end
end

function SmartLoot:OnEnable()
    if self.enabled then return end
    self.enabled = true
    self.hooks.CloseWindows = CloseWindows
        CloseWindows = function(ignoreCenter) return SmartLoot:CloseWindows(ignoreCenter) end
    self.hooks.LootFrame_OnEvent = LootFrame_OnEvent
        LootFrame_OnEvent = function(event) return SmartLoot:LootFrame_OnEvent(event or arg1 or _G.event) end
    self.hooks.LootFrame_OnShow = LootFrame_OnShow
        LootFrame_OnShow = function() return SmartLoot:LootFrame_OnShow() end
    self.hooks.LootFrame_OnHide = LootFrame_OnHide
        LootFrame_OnHide = function() return SmartLoot:LootFrame_OnHide() end
    self.hooks.LootFrame_Update = LootFrame_Update
        LootFrame_Update = function() return SmartLoot:LootFrame_Update() end
    if self.compat then
        self.hooks.LootButton_OnClick = LootButton_OnClick
        LootButton_OnClick = function(button) return SmartLoot:OnButtonClick(button or arg1) end
        self.hooks.LootButton_OnModifiedClick = LootButton_OnModifiedClick
        LootButton_OnModifiedClick = function(button) return SmartLoot:OnModifiedButtonClick(button or arg1) end
    else
        self.hooks.LootFrameItem_OnClick = LootFrameItem_OnClick
        LootFrameItem_OnClick = function(button) return SmartLoot:OnClick(button or arg1) end
    end
    self.eventFrame = self.eventFrame or CreateFrame("Frame")
    self.eventFrame:RegisterEvent("LOOT_OPENED")
    self.eventFrame:RegisterEvent("LOOT_SLOT_CLEARED")
    self.eventFrame:RegisterEvent("LOOT_CLOSED")
    self.eventFrame:SetScript("OnEvent",function()
        if event=="LOOT_OPENED" then SmartLoot:OnOpen()
        elseif event=="LOOT_SLOT_CLEARED" then SmartLoot:OnClear()
        elseif event=="LOOT_CLOSED" then SmartLoot:OnClose() end
    end)
    
    -- 启用通报模块
    if self.announceModule then
        self.announceModule:Enable()
    end
end

function SmartLoot:OnDisable()
    if not self.enabled then return end
    self.enabled = false
    if self.frame:IsShown() then self:AutoClose(true) end
    if self.eventFrame then self.eventFrame:UnregisterAllEvents() end
    for name, original in pairs(self.hooks) do _G[name]=original end
    self.hooks={}
    if self.announceModule then
        self.announceModule:Disable()
    end
end

do
    if SmartLoot.compat then
        function SmartLoot:ItemInfo(num)
            local itemName, itemLink, itemRarity, itemLevel, itemMinLevel, itemType, itemSubType, itemStackCount, itemEquipLoc, invTexture = GetItemInfo(num)
            return itemName, itemLink, itemRarity, itemMinLevel, itemType, itemSubType, itemStackCount, itemEquipLoc, invTexture, itemLevel
        end
    else
        function SmartLoot:ItemInfo(num)
            return GetItemInfo(num)
        end
    end
end

function SmartLoot:CloseWindows(ignoreCenter) 
    local hookedresult = self.hooks.CloseWindows(ignoreCenter)
    if self.frame and self.frame:IsShown() then 
        self:AutoClose(true)
        return true
    end
    return hookedresult
end

function SmartLoot:OnOpen()
    self.preview = nil
    -- 通知通报模块
    if self.announceModule then
        self.announceModule:OnLootOpened()
    end
end

function SmartLoot:OnClear()
    self.refreshing = true
    self:Clear()
    self:Update()
end

function SmartLoot:OnClose()
    self:Clear()
    
    if self.autoCloseTimer then
        self.autoCloseTimer:Cancel()
        self.autoCloseTimer = nil
    end
end

function SmartLoot:OnHide()
    if not self.refreshing then
        self:AutoClose(true)
    else 
        self.refreshing = false
    end
end

function SmartLoot:OnClick(button)
    if self.preview then return end
    self.hooks.LootFrameItem_OnClick(button)
end

function SmartLoot:OnButtonClick(button)
    if self.preview then return end
    self.hooks.LootButton_OnClick(button)
end

function SmartLoot:OnModifiedButtonClick(button)
    if self.preview then return end
    self.hooks.LootButton_OnModifiedClick(button)
end

function SmartLoot:LootFrame_OnEvent(event)
    if event ~= "LOOT_SLOT_CLEARED" then
        self.hooks.LootFrame_OnEvent(event)
    end
    if event == "LOOT_OPENED" then
        HideUIPanel(LootFrame);
    end
end

function SmartLoot:LootFrame_OnShow()
    self.preview = nil
    self.listBar:SetValue(0)
    self:msg("LootFrame_OnShow()")
    
    if self.autoCloseTimer then
        self.autoCloseTimer:Cancel()
        self.autoCloseTimer = nil
    end
    
    if self:AutoClose() == nil then
        self:Clear()
        self:Update()
    end
end

function SmartLoot:LootFrame_OnHide()
end

function SmartLoot:LootFrame_Update()
    if not self:AutoClose() then
        self:Update()
    end
end

function SmartLoot:AutoClose(force)
    if self.preview then
        self.preview = nil
        self.refreshing = true
        self:Clear()
        self.refreshing = false
        self.visible = false
        return 1
    end
    if (GetNumLootItems() == 0) or force then 
        if not force and self.db.profile.autoclosedelay > 0 then
            if not self.autoCloseTimer then
                self.autoCloseTimer = self:StartCloseTimer(self.db.profile.autoclosedelay, function()
                    if GetNumLootItems() == 0 then
                        self:Clear()
                        HideUIPanel(LootFrame)
                        CloseLoot()
                        self:msg("延迟自动关闭 ("..GetNumLootItems() ..")")
                    end
                    self.autoCloseTimer = nil
                end)
            end
            return nil
        else
            self:Clear()
            HideUIPanel(LootFrame)
            CloseLoot()
            self:msg("立即自动关闭 ("..GetNumLootItems() ..")"..(force and " 强制关闭!" or ""))
            return 1
        end
    end
    self:msg("自动关闭检查通过")
    return nil
end

function SmartLoot:Update()
    local db = self.db.profile
    self.currentloot = nilTable(self.currentloot)
    local numLoot = GetNumLootItems()
    
    local actualNumLoot = numLoot
    
    if (actualNumLoot > self.numButtons) then
        for i = (self.numButtons + 1), actualNumLoot do
            self:msg("添加所需框架["..(i).."], 当前按钮数 = "..SmartLoot.numButtons.." & 物品数 = "..numLoot)
            self:AddLootFrame(i)
        end
    end
    
    local curslot, button, frame, texture, item, quantity, quality, color, textobj
    local curshift, qualityTower, framewidth  = 0, 0, 0
    for slot = 1, actualNumLoot do
        texture, item, quantity, quality = GetLootSlotInfo(slot)
        if (texture) then
            curshift = curshift +1
            if db.collapse then
                button = self.buttons[curshift]
                frame = self.frames[curshift]
                curslot = curshift
            else
                button = self.buttons[slot]
                frame = self.frames[slot]
                curslot = slot
            end
            if not self.compat then
                button:SetSlot(slot)
            end
            button:SetID(slot)
            button.slot = slot
            self:msg("附加物品["..slot.."] ["..item.."] 到槽位 ["..curslot.."], 按钮槽位 = "..button.slot);
            color = ITEM_QUALITY_COLORS[quality]
            qualityTower = max(qualityTower, quality)
            SetItemButtonTexture(button, texture)
            textobj = _G["SmartLootButton"..curslot.."Text"]
            
            if LootSlotIsCoin(slot) then
                item = string.gsub(item, "\n", " ", 1, true);
            end
            
            local linkitem = GetLootSlotLink(slot)
            if not linkitem then
                linkitem = item
            end
            table.insert(self.currentloot, { texture = texture, item = item, quantity = quantity, quality = quality, link = linkitem })
            
            if db.lootexpand then
                textobj:SetWidth(700)
            else
                textobj:SetWidth(155)
            end
            textobj:SetVertexColor(color.r, color.g, color.b);
            textobj:SetText(item);
            
            textobj:ClearAllPoints()
            textobj:SetPoint("LEFT", button, "RIGHT", 8, 0)
            textobj:SetHeight(38)
            
            if db.lootqualityborder then
                frame:SetBackdropBorderColor(color.r, color.g, color.b, 1)
                button.wrapper:SetBackdropBorderColor(color.r, color.g, color.b, 1)          
            end
            
            if LootSlotIsItem(slot) and quality >= db.loothighlightthreshold then
                local r, g, b, hex = GetItemQualityColor(quality)
                if db.texcolor then
                    button.border:SetVertexColor(r, g, b)
                    button.border:Show()
                else button.border:Hide() end
                if db.loothighlightframe then
                    frame.border:SetVertexColor(r, g, b)
                    frame.border:Show()
                else  frame.border:Hide() end
            else
                button.border:Hide()
                frame.border:Hide()
            end
            
            if db.lootexpand then 
                framewidth = max(framewidth, textobj:GetStringWidth())
            end
            
            SetItemButtonCount(button, quantity)
            button.quality = quality
            button:Show()
            frame:Show()
            
        elseif not db.collapse then
            curshift = curshift + 1
            self.buttons[slot]:Hide()
            self:msg("隐藏槽位 "..slot..", 当前位移: "..curshift)
        end
    end
    
    SmartLootFrame:SetScale(db.scale)
    local color = ITEM_QUALITY_COLORS[qualityTower]
        
    self:LayoutLootList(curshift)
    
    if db.lootexpand then
        self.loothasbeenexpanded = true
        local fwidth, bwidth = (self.buttons[1]:GetWidth() + framewidth + 21), -(framewidth + 16)
        if fwidth<208 then 
        bwidth = -(208-self.buttons[1]:GetWidth() -5)
        fwidth = 208 end
        self:UpdateWidths(curshift, fwidth, bwidth, fwidth+32)
    else
        self.loothasbeenexpanded = false
        self:UpdateWidths(table.getn(self.frames), 208, -171, 240)
    end
        
    
    if db.cursor then
        self:PositionAtCursor()
    end
    
    self.frame:Show()
    
    self.overflowText:Hide()
    
    self:msg("显示位置: "..SmartLootFrame:GetLeft().." "..SmartLootFrame:GetTop());
    self.visible = true
    
    if self:AutoClose() then
        self:msg("可能的挂起框架。正在关闭.. "..numLoot..", "..curshift)
    end

    self:UpdateFrameBorders()

end

 function SmartLoot:UpdateWidths(framenum, fwidth, bwidth, ofwidth)
    for i = 1, framenum do
        self.frames[i]:SetWidth(fwidth)
        self.buttons[i]:SetHitRectInsets(0, bwidth, 0, -1)
        self:QualityBorderResize(self.frames[i], 1, 1, 0, 0)
    end
    self.listContent:SetWidth(fwidth + 8)
    local width = ofwidth + (self.listOverflow and 22 or 0)
    self.frame:SetWidth(width)
    self:ResizeNativePanel()
end

function SmartLoot:LayoutLootList(count)
    local stride = self.frames[1]:GetHeight() + 4
    local extra = self.preview and 32 or 0
    local top = 80 + extra
    local bottom = 14
    local contentHeight = math.max(1, count * stride + 8)
    local limit = math.max(1, math.floor((UIParent:GetHeight() * 0.7 / self.db.profile.scale - top - bottom - 8) / stride))
    local height = math.max(1, math.min(count, limit) * stride + 8)
    self.listOverflow = contentHeight > height
    self.frame:SetHeight(top + bottom + height)
    self:ResizeNativePanel()
    self.listScroll:ClearAllPoints()
    self.listScroll:SetPoint("TOPLEFT", self.frame, "TOPLEFT", 12, -top)
    self.listScroll:SetPoint("TOPRIGHT", self.frame, "TOPRIGHT", self.listOverflow and -34 or -12, -top)
    self.listScroll:SetHeight(height)
    if self.preview then self.previewSlider:Show() else self.previewSlider:Hide() end
    self.listContent:SetHeight(contentHeight)
    self.listScroll:UpdateScrollChildRect()
    local range = math.max(0, contentHeight - height)
    local value = math.min(self.listBar:GetValue(), range)
    self.listBar:SetValueStep(1)
    self.listTarget = nil
    self.listBar:SetMinMaxValues(0, range)
    self.listBar:SetValue(value)
    self.listScroll:SetVerticalScroll(value)
    if self.listOverflow then self.listBar:Show() else self.listBar:Hide() end
end

function SmartLoot:SetupLootList()
    local scroll = CreateFrame("ScrollFrame", "SmartLootListScroll", self.frame)
    scroll:SetPoint("TOPLEFT", self.frame, "TOPLEFT", 12, -77)
    scroll:SetPoint("BOTTOMRIGHT", self.frame, "BOTTOMRIGHT", -12, 6)
    local content = CreateFrame("Frame", "SmartLootListContent", scroll)
    content:SetWidth(208)
    content:SetHeight(1)
    scroll:SetScrollChild(content)
    self.listScroll = scroll
    self.listContent = content
    local bar = CreateFrame("Slider", "SmartLootListBar", self.frame)
    bar:SetOrientation("VERTICAL")
    bar:SetWidth(16)
    bar:SetPoint("TOPLEFT", scroll, "TOPRIGHT", 4, -3)
    bar:SetPoint("BOTTOMLEFT", scroll, "BOTTOMRIGHT", 4, 3)
    bar:SetMinMaxValues(0, 0)
    bar:SetValueStep(1)
    bar:SetBackdrop({bgFile="Interface\\ChatFrame\\ChatFrameBackground", edgeFile="Interface\\Tooltips\\UI-Tooltip-Border", edgeSize=8, insets={left=2,right=2,top=2,bottom=2}})
    bar:SetBackdropColor(0,0,0,0.8)
    bar:SetThumbTexture("Interface\\Buttons\\UI-ScrollBar-Knob")
    bar:GetThumbTexture():SetWidth(16)
    bar:GetThumbTexture():SetHeight(24)
    bar:SetScript("OnValueChanged", function() scroll:SetVerticalScroll(arg1) end)
    self.listBar = bar
    bar:Hide()
    bar:SetScript("OnMouseDown", function() self.listTarget = nil end)
    scroll:SetScript("OnUpdate", function()
        if not self.listTarget then return end
        local current = bar:GetValue()
        local delta = self.listTarget - current
        if math.abs(delta) <= 1 then
            bar:SetValue(self.listTarget)
            self.listTarget = nil
        else
            local step = math.max(1, math.abs(delta) * math.min(1, arg1 * 18))
            if delta < 0 then step = -step end
            bar:SetValue(current + step)
        end
    end)
    local function wheel()
        local low, high = bar:GetMinMaxValues()
        self.listTarget = math.max(low, math.min(high, (self.listTarget or bar:GetValue()) - arg1 * (self.frames[1]:GetHeight()+4)*3))
    end
    scroll:EnableMouseWheel(1)
    scroll:SetScript("OnMouseWheel", wheel)
    self.frame:EnableMouseWheel(1)
    self.frame:SetScript("OnMouseWheel", wheel)
    self.listWheel = wheel
    local slider = CreateFrame("Slider", "SmartLootPreviewCount", self.frame, "OptionsSliderTemplate")
    slider:SetWidth(174)
    slider:SetHeight(16)
    slider:SetPoint("TOP", self.frame, "TOP", 0, -88)
    slider:SetMinMaxValues(1, 4)
    slider:SetValueStep(1)
    local counts = {1, 5, 10, 30}
    local label = getglobal("SmartLootPreviewCountText")
    getglobal("SmartLootPreviewCountLow"):SetText("1")
    getglobal("SmartLootPreviewCountHigh"):SetText("30")
    slider:SetValue(4)
    label:SetText("模拟物品：30")
    slider:SetScript("OnValueChanged", function()
        local index = math.floor(arg1 + 0.5)
        label:SetText("模拟物品："..counts[index])
        if self.preview then self:TestLootDisplay(counts[index]) end
    end)
    slider:Hide()
    self.previewSlider = slider
end

function SmartLoot:ResizeNativePanel()
    local widths = {80, math.max(1,self.frame:GetWidth()-112),32}
    local heights = {76,math.max(1,self.frame:GetHeight()-116),40}
    local y = 0
    for row = 1,3 do
        local x = 0
        for col = 1,3 do
            local tex = self.panelSlices[row][col]
            tex:ClearAllPoints()
            tex:SetPoint("TOPLEFT",self.frame,"TOPLEFT",x,-y)
            tex:SetWidth(widths[col])
            tex:SetHeight(heights[row])
            x = x + widths[col]
        end
        y = y + heights[row]
    end
end

function SmartLoot:UpdateFrameBorders()
    local frameWidth = self.frame:GetWidth()
    local frameHeight = self.frame:GetHeight()
    
    -- Native 1.12.1 LootFrame header: preserve portrait and close-button ends.
    self:ResizeNativePanel()
    
    if IsFishingLoot() then
        TB:SetTexture("Interface\\LootFrame\\FishingLoot-Icon")
    else
        TB:SetTexture("Interface\\TargetingFrame\\TargetDead")
    end
end 

function SmartLoot:PositionAtCursor()
    x, y = GetCursorPosition()
    local s = SmartLootFrame:GetEffectiveScale()
    x = (x / s) - 30
    y = (y / s) + 30
    local screenWidth = GetScreenWidth()
    if (UIParent:GetWidth() > screenWidth) then screenWidth = UIParent:GetWidth() end
    local screenHeight = GetScreenHeight()
    local windowWidth = SmartLootFrame:GetWidth()
    local windowHeight = SmartLootFrame:GetHeight()
    if (x + windowWidth) > screenWidth then x = screenWidth - windowWidth end
    if y > screenHeight then y = screenHeight end
    if x < 0 then x = 0 end
    if (y - windowHeight) < 0 then y = windowHeight end
    LootFrame:ClearAllPoints()
    if (self.db.profile.smartsnap and self.visible) then
        x = SmartLootFrame:GetLeft();
    else 
        x = x + self.db.profile.snapoffset
    end
    SmartLootFrame:ClearAllPoints()
    SmartLootFrame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x, y);
end

function SmartLoot:AddLootFrame(id)
    local frame = CreateFrame("Frame", "SmartLootButtonFrame"..id, self.listContent)
    local button = CreateFrame(LootButton1:GetObjectType(), "SmartLootButton"..id, frame, "LootButtonTemplate")
    local buttontext = _G["SmartLootButton"..id.."Text"]
    buttontext:SetFontObject(GameFontNormal)
    buttontext:SetDrawLayer("OVERLAY")
    buttontext:SetHeight(38)
    buttontext:ClearAllPoints()
    buttontext:SetPoint("LEFT", button, "RIGHT", 8, 0)
    button:SetHitRectInsets(0, -165, 0, -1)
    local border = self:QualityBorder(button)
    border:SetWidth(button:GetWidth()+6)
    border:SetHeight(button:GetHeight()+6)
    local fborder = self:QualityBorder(frame)
    button.wrapper = self:ItemButtonWrapper(button, 6, 6)
    fborder:SetHeight(fborder:GetHeight() -3)
    fborder:SetPoint("CENTER", frame, "CENTER", 4, .5)
    fborder:SetAlpha(0.3)
    frame:SetWidth(200)
    frame:SetHeight(button:GetHeight()+1)
    button:ClearAllPoints()
    frame:ClearAllPoints()
    if (id == 1) then 
        frame:SetPoint("TOPLEFT", self.listContent, "TOPLEFT", 4, -4)
    else
        frame:SetPoint("TOPLEFT", self.frames[id-1], "BOTTOMLEFT", 0, -4)
    end
    button:SetPoint("LEFT", frame, "LEFT")
    button:RegisterForDrag("LeftButton")
    button:SetScript("OnDragStart", function() self:DragStart() end)
    button:SetScript("OnDragStop", function() self:DragStop() end)
    local originalClick = button:GetScript("OnClick")
    button:SetScript("OnClick", function() if not self.preview and originalClick then originalClick() end end)
    button:SetScript("OnEnter",     function() if self.preview then return end; local slot = this:GetID(); if ( LootSlotIsItem(slot) ) then   GameTooltip:SetOwner(this, "ANCHOR_RIGHT"); GameTooltip:SetLootItem(slot); CursorUpdate(); end end )
    self.buttons[id] = button
    self.buttons[id].border = border
    self.frames[id] = frame
    self.frames[id].border = fborder
    self:msg("创建: self.buttons["..id.."] = ".. button:GetName())
    button:EnableMouseWheel(1)
    button:SetScript("OnMouseWheel", self.listWheel)

    self:Skin(frame)
    frame:SetBackdropColor(0,0,0,0)
    
    -- Keep the native LootButtonTemplate artwork enabled.
    button:Hide()
    frame:Hide()
    self.numButtons = self.numButtons +1
end

function SmartLoot:DragStart() 
    if not self.db.profile.lock then 
        SmartLootFrame:StartMoving() 
    end
end

function SmartLoot:DragStop()
    if not self.db.profile.lock then 
        SmartLootFrame:StopMovingOrSizing()
        self.db.profile.pos.x = SmartLootFrame:GetLeft()
        self.db.profile.pos.y = SmartLootFrame:GetTop()
        SmartLoot:msg("设置位置: "..self.db.profile.pos.x.." "..self.db.profile.pos.y) 
    end
end 

function SmartLoot:SetupFrames()
    self.frame = CreateFrame("Frame", "SmartLootFrame", UIParent)
    self.frame:SetFrameStrata("DIALOG")
    self.frame:SetFrameLevel(5)
    self.frame:SetWidth(240)
    self.frame:SetHeight(160)
    self.frame:SetMovable(1)
    if not self.db.profile.lock then
        self.frame:EnableMouse(1)
    else
        self.frame:EnableMouse(0)
    end
    self.frame:RegisterForDrag("LeftButton")
    self.frame:SetScript("OnDragStart", function() SmartLoot:DragStart() end)
    self.frame:SetScript("OnDragStop", function() SmartLoot:DragStop() end)
    self.frame:SetScript("OnHide", function() SmartLoot:OnHide() end) 

    self.frame:ClearAllPoints()
    if not self.db.profile.cursor then
        self.frame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", self.db.profile.pos.x, self.db.profile.pos.y)
    end

    -- Native LootFrame atlas, cropped to its visible panel (191 of 256 pixels).
    TB = self.frame:CreateTexture(nil,"BORDER")
    TB:SetWidth(58)
    TB:SetHeight(58)
    TB:SetPoint("TOPLEFT", self.frame, "TOPLEFT", 10, -8)
    TB:SetTexture("Interface\\TargetingFrame\\TargetDead")

    -- Extend the native panel itself, never overlay a different dialog border.
    local xs = {0,80,159,191}
    local ys = {0,76,216,256}
    self.panelSlices = {}
    for row = 1,3 do
        self.panelSlices[row] = {}
        for col = 1,3 do
            local tex = self.frame:CreateTexture(nil, row == 1 and "ARTWORK" or "BACKGROUND")
            tex:SetTexture("Interface\\LootFrame\\UI-LootPanel")
            tex:SetTexCoord(xs[col]/256,xs[col+1]/256,ys[row]/256,ys[row+1]/256)
            self.panelSlices[row][col] = tex
        end
    end

    WPM = self.frame:CreateFontString(nil,"OVERLAY","GameFontNormal")
    WPM:SetPoint("CENTER",self.frame,"TOP",20.5,-26)
    WPM:SetText("物品")

    self.overflowText = self.frame:CreateFontString(nil, "OVERLAY", "GameFontRedSmall")
    self.overflowText:SetPoint("TOP", self.frame, "TOP", 0, -78)
    self.overflowText:SetWidth(200)
    self.overflowText:SetJustifyH("CENTER")
    self.overflowText:SetJustifyV("TOP")
    self.overflowText:Hide()
   
   self.frame:SetScale(self.db.profile.scale)
    
    self.closebutton = CreateFrame("Button", "SmartLootCloseButton", SmartLootFrame)
    self.closebutton:SetScript("OnClick", function() 
        SmartLoot:AutoClose(true)
    end)
    self.closebutton:SetFrameLevel(8)
    self.closebutton:SetWidth(32)
    self.closebutton:SetHeight(32)
    self.closebutton:SetNormalTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Up")
    self.closebutton:SetPushedTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Down")
    self.closebutton:SetHighlightTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Highlight")
    self.closebutton:ClearAllPoints()
    self.closebutton:SetPoint("CENTER", SmartLootFrame, "TOPRIGHT", -16, -26)
    self.closebutton:SetHitRectInsets(5, 5, 5, 5)
    self.closebutton:Show()
    
    self:ResizeNativePanel()
    self:SetupLootList()
    self:AddLootFrame(1)
    self.frame:Hide()
    
    -- 创建通报按钮区域
    self:CreateAnnounceArea()
end 

function SmartLoot:CreateAnnounceArea()
    -- 通报按钮将在 SmartLootAnnounce.lua 中创建
    -- 这里预留位置
    self.announceFrame = CreateFrame("Frame", "SmartLootAnnounceFrame", self.frame)
    self.announceFrame:SetWidth(180)
    self.announceFrame:SetHeight(30)
    self.announceFrame:SetPoint("TOP", self.frame, "TOP", 20.5, -42)
end

function SmartLoot:msg( text )
    if self.db.profile.debug then 
        DEFAULT_CHAT_FRAME:AddMessage("|cff7fff7fSmartLoot|r: "..text);
    end
end

function SmartLoot:Clear()
    for slot, button in pairs(self.buttons) do
        SetItemButtonCount(button, 0)
        button:Hide()
        self.frames[slot]:Hide()
    end
    if GetNumLootItems() < 1 then
        self.visible = false
    end
    SmartLootFrame:Hide()
end

function SmartLoot:TestLootDisplay(count)
    if GetNumLootItems() > 0 then return end
    self.preview = true
    self.refreshing = true
    self:Clear()
    self.refreshing = false
    self.currentloot = {}
    if self.announceModule then self.announceModule:CreateAnnounceButtons() end
    if self.announceFrame then self.announceFrame:Show() end
    
    self.listBar:SetValue(0)
    local counts = {1, 5, 10, 30}
    local testItemCount = count or counts[math.floor(self.previewSlider:GetValue()+0.5)]
    local itemQualities = {0, 1, 2, 2, 3, 3, 3, 4}
    local itemNames = {
        "灰色测试物品",
        "白色测试物品", 
        "绿色测试物品",
        "蓝色测试物品",
        "紫色测试物品"
    }
    
    local displayCount = testItemCount
    if displayCount > self.numButtons then
        for i = (self.numButtons + 1), displayCount do
            self:AddLootFrame(i)
        end
    end
    
    local framewidth = 0
    for i = 1, displayCount do
        local qualityIndex = math.random(1, table.getn(itemQualities))
        local quality = itemQualities[qualityIndex]
        local itemName = itemNames[min(quality + 1, table.getn(itemNames))]
        local fullName = itemName.." x"..i
        
        local tempFontString = UIParent:CreateFontString()
        tempFontString:SetFontObject(GameFontNormal)
        tempFontString:SetText(fullName)
        local textWidth = tempFontString:GetStringWidth()
        tempFontString:Hide()
        
        framewidth = math.max(framewidth, textWidth)
    end
    
    local db = self.db.profile
    local fwidth, bwidth, ofwidth
    
    if db.lootexpand then
        fwidth = (self.buttons[1]:GetWidth() + framewidth + 21)
        bwidth = -(framewidth + 16)
        if fwidth < 208 then 
            bwidth = -(208 - self.buttons[1]:GetWidth() - 5)
            fwidth = 208 
        end
        ofwidth = fwidth + 32
    else
        fwidth = 208
        bwidth = -171
        ofwidth = 240
    end
    
    for i = 1, displayCount do
        local qualityIndex = math.random(1, table.getn(itemQualities))
        local quality = itemQualities[qualityIndex]
        local itemName = itemNames[min(quality + 1, table.getn(itemNames))]
        local button = self.buttons[i]
        local frame = self.frames[i]
        local color = ITEM_QUALITY_COLORS[quality]
        
        SetItemButtonTexture(button, "Interface\\Icons\\INV_Misc_QuestionMark")
        local textobj = _G["SmartLootButton"..i.."Text"]
        textobj:SetText(itemName.." x"..i)
        textobj:SetVertexColor(color.r, color.g, color.b)
        
        if db.lootexpand then
            textobj:SetWidth(700)
        else
            textobj:SetWidth(155)
        end
        
        SetItemButtonCount(button, math.random(1, 5))
        
        if db.lootqualityborder then
            frame:SetBackdropBorderColor(color.r, color.g, color.b, 1)
            button.wrapper:SetBackdropBorderColor(color.r, color.g, color.b, 1)
        end
        
        button:Show()
        frame:Show()
        
        table.insert(self.currentloot, {
            texture = "Interface\\Icons\\INV_Misc_QuestionMark",
            item = itemName.." x"..i,
            quantity = math.random(1, 5),
            quality = quality,
            link = "|cFF"..string.format("%02x%02x%02x", color.r*255, color.g*255, color.b*255)..itemName.." x"..i.."|r"
        })
    end
    
    self:LayoutLootList(displayCount)
    
    self:UpdateWidths(displayCount, fwidth, bwidth, ofwidth)
    
    self:UpdateFrameBorders()
    
    self.overflowText:Hide()
    
    self.frame:Show()
    self.visible = true
    
    SmartLootFrame:ClearAllPoints()
    SmartLootFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    
    self:Print(" ")
    self:Print("|cFF00FF00测试显示已创建："..testItemCount.."个物品。|r")
    self:Print("框架宽度: |cFFFFFF00"..ofwidth.."|r 像素")
    self:Print("物品框架宽度: |cFFFFFF00"..fwidth.."|r 像素")
    self:Print("提示: 点击关闭按钮结束模拟")
end

---- Utility Functions ----

---- nilTable(table tableToNil) returns empty tableToNil
if SmartLoot.compat then
    tsetn = function() end
else
    tsetn = table.setn
end
function nilTable(tableToNil)
    if (not (type(tableToNil) == "table")) then
        return tableToNil;
    end

    for key, value in pairs(tableToNil) do
        if type(value) == "table" then
            nilTable(value)
        end
        tableToNil[key] = nil;
    end

    tsetn(tableToNil, 0);
    return tableToNil;
end
function SmartLoot:Print(text)
    DEFAULT_CHAT_FRAME:AddMessage(text)
end

function SmartLoot:StartCloseTimer(delay, callback)
    local timer=CreateFrame("Frame")
    local expires=GetTime()+delay
    timer.Cancel=function(frame) frame:SetScript("OnUpdate",nil); frame:Hide() end
    timer:SetScript("OnUpdate",function()
        if GetTime()>=expires then timer:Cancel(); callback() end
    end)
    return timer
end

local loader=CreateFrame("Frame")
loader:RegisterEvent("PLAYER_LOGIN")
loader:SetScript("OnEvent",function()
    loader:UnregisterEvent("PLAYER_LOGIN")
    SmartLoot:OnInitialize()
    SmartLoot_RegisterSettings()
end)
