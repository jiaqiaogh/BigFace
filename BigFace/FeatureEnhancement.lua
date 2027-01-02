-- 功能目录：重置重载 2-24、119-122 行；BUFF判断 26-111、118 行；右键增强 127-182、114-117 行；NPC对话框居中 184-196 行；公共初始化 113-123、125-199 行；放弃任务免弹窗 202-205 行；附魔免弹窗&分解自动入包 207-210 行；界面设置优化 212-216 行；快捷键增强 218-221 行；社交增强 223-226 行；施法条倒计时 228-231 行；物品绑定&销毁免弹窗 233-236 行；自动摧毁 238-284、301-315 行；自动接受复活&灵魂医者免弹窗 286-289 行；自动接受术士召唤 291-294 行；自动下马 296-299 行；便捷穿戴 317-410 行；便捷卸装 412-549 行；便捷拾取 551-2716 行；任务相关 2718-2870 行；装备品质染色 2872-2969 行
local function BigFace_InitResetReload()
local button = CreateFrame("Button", nil, ChatFrame1)
button:SetWidth(35)
button:SetHeight(35)
button:SetPoint("TOPLEFT", ChatFrame1, "TOPRIGHT", 0, 0)
button:SetNormalTexture("Interface\\Glues\\CharacterCreate\\UI-RotationRight-Big-Up")
button:GetNormalTexture():SetTexCoord(.09, .91, .09, .91)
button:SetPushedTexture("Interface\\Glues\\CharacterCreate\\UI-RotationRight-Big-Down")
button:GetPushedTexture():SetTexCoord(.09, .91, .09, .91)
button:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
button:GetHighlightTexture():SetTexCoord(.09, .91, .09, .91)
button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
button:SetScript( "OnClick", function() if arg1 == "LeftButton" then ResetInstances() else ReloadUI() end end )

button:SetScript( "OnEnter", function() GameTooltip:SetOwner(this, "ANCHOR_RIGHT") GameTooltip:SetText("|CFF00EEEE左键重置副本") GameTooltip:AddLine("|CFF00FF66右键重载界面") GameTooltip:Show() end )

button:SetScript( "OnLeave", function() GameTooltip:Hide() end )

button:RegisterEvent("PLAYER_LOGIN")
button:SetScript( "OnEvent", function() if GetMacroIndexByName("重载界面") == 0 then CreateMacro("重载界面", 177, "/run ReloadUI()", nil) end if GetMacroIndexByName("副本重置") == 0 then CreateMacro("副本重置", 8, "/run ResetInstances()", nil) end end )


end

function IsBuffActive(buffname, unit)
	IsBuffActiveTooltip:SetOwner(UIParent, "ANCHOR_NONE");
	if (not buffname) then
		return;
	end;
	if (not unit) then
		unit="player";
	end;
	if string.lower(unit) == "mainhand" then
		IsBuffActiveTooltip:ClearLines();
		IsBuffActiveTooltip:SetInventoryItem("player",GetInventorySlotInfo("MainHandSlot"));
		for i = 1,IsBuffActiveTooltip:NumLines() do
			if string.find((getglobal("IsBuffActiveTooltipTextLeft"..i):GetText() or ""),buffname) then
				return true
			end;
		end
		return false
	end
	if string.lower(unit) == "offhand" then
		IsBuffActiveTooltip:ClearLines();
		IsBuffActiveTooltip:SetInventoryItem("player",GetInventorySlotInfo("SecondaryHandSlot"));
		for i=1,IsBuffActiveTooltip:NumLines() do
			if string.find((getglobal("IsBuffActiveTooltipTextLeft"..i):GetText() or ""),buffname) then
				return true
			end;
		end
		return false
	end
  local i = 1;
  while UnitBuff(unit, i) do
		IsBuffActiveTooltip:ClearLines();
		IsBuffActiveTooltip:SetUnitBuff(unit,i);
    if string.find(IsBuffActiveTooltipTextLeft1:GetText() or "", buffname) then
      return true, i
    end;
    i = i + 1;
  end;
  local i = 1;
  while UnitDebuff(unit, i) do
		IsBuffActiveTooltip:ClearLines();
		IsBuffActiveTooltip:SetUnitDebuff(unit,i);
    if string.find(IsBuffActiveTooltipTextLeft1:GetText() or "", buffname) then
      return true, i
    end;
    i = i + 1;
  end;
end

local function BigFace_CreateBuffQueryUI()
    local tooltip = CreateFrame("GameTooltip", "IsBuffActiveTooltip", UIParent, "GameTooltipTemplate")
    tooltip:SetFrameStrata("TOOLTIP")
    tooltip:Hide()
    tooltip:SetOwner(UIParent, "ANCHOR_NONE")

    local frame = CreateFrame("Frame", "BigFaceBuffQueryHelp", ModManagementFrame)
    frame:SetWidth(250)
    frame:SetHeight(270)
    frame:Hide()

    local function addText(name, value, y, height, size, r, g, b)
        local label = frame:CreateFontString("BigFaceBuffQueryHelp"..name, "OVERLAY", "ModOptionCheckBoxFont")
        local font, _, flags = label:GetFont()
        label:SetFont(font, size, flags)
        label:SetWidth(250)
        label:SetHeight(height)
        label:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, y)
        label:SetJustifyH("LEFT")
        label:SetJustifyV("TOP")
        label:SetTextColor(r, g, b)
        label:SetText(value)
    end
    addText("Label0", "自身增益：", 0, 15, 13, 1, 0.82, 0)
    addText("Command0", "IsBuffActive(\"奥术智慧\")", -15, 24, 12, 1, 1, 1)
    addText("Label1", "自身减益：", -39, 15, 13, 1, 0.82, 0)
    addText("Command1", "IsBuffActive(\"虚弱灵魂\",\"player\")", -54, 24, 12, 1, 1, 1)
    addText("Label2", "目标状态：", -78, 15, 13, 1, 0.82, 0)
    addText("Command2", "IsBuffActive(\"腐蚀术\",\"target\")", -93, 24, 12, 1, 1, 1)
    addText("Label3", "队友状态：", -117, 15, 13, 1, 0.82, 0)
    addText("Command3", "IsBuffActive(\"恢复\",\"party1\")", -132, 24, 12, 1, 1, 1)
    addText("Label4", "主手附魔：", -156, 15, 13, 1, 0.82, 0)
    addText("Command4", "IsBuffActive(\"速效毒药\",\"mainhand\")", -171, 24, 12, 1, 1, 1)
    addText("Label5", "副手附魔：", -195, 15, 13, 1, 0.82, 0)
    addText("Command5", "IsBuffActive(\"致命毒药\",\"offhand\")", -210, 24, 12, 1, 1, 1)
    addText("Found", "找到：true；单位查询另返回索引。", -235, 15, 12, 1, 1, 1)
    addText("Missing", "未找到：nil；武器查询为 false。", -251, 15, 12, 1, 1, 1)
end

local function BigFace_AutoResetEnabled()
    return BigFace_GetModVariable("ResetReload","AutoResetInstances")==1
end

local function BigFace_SetAutoResetInstances(value)
    BigFace_SetModVariable("ResetReload","AutoResetInstances",value)
    if BigFace_InfoBar_RefreshReset then BigFace_InfoBar_RefreshReset() end
end

local function BigFace_InitAutoResetInstances()
    local wasInInstance
    local watcher=CreateFrame("Frame")
    watcher:RegisterEvent("PLAYER_ENTERING_WORLD")
    watcher:SetScript("OnEvent",function()
        if not IsInInstance then return end
        local inside=IsInInstance()
        inside=inside==true or inside==1
        local leaving=wasInInstance and not inside
        wasInInstance=inside
        if leaving and BigFace_AutoResetEnabled() then ResetInstances() end
    end)
end

function BigFace_InitFeatureEnhancement()
ModManagement_RegisterMod("RightClickEnhance", "Interface\\Icons\\INV_Misc_Coin_01", "右键增强", "", nil)
ModManagement_RegisterCheckBox("RightClickEnhance", "邮件", nil, "Mail", 1, nil)
ModManagement_RegisterCheckBox("RightClickEnhance", "交易", nil, "Trade", 1, nil)
ModManagement_RegisterCheckBox("RightClickEnhance", "拍卖行", nil, "Auction", 1, nil)
ModManagement_RegisterMod("BuffQuery", "Interface\\Icons\\Spell_Holy_MagicalSentry", "BUFF判断", "", nil, "BigFaceBuffQueryHelp")
ModManagement_RegisterMod("ResetReload", "Interface\\Icons\\INV_Misc_Gear_01", "重置重载", "", nil)
ModManagement_RegisterButton("ResetReload", "重载界面", function() ReloadUI() end)
ModManagement_RegisterButton("ResetReload", "副本重置", function() ResetInstances() end)
ModManagement_RegisterCheckBox("ResetReload","自动重置副本",nil,"AutoResetInstances",0,BigFace_SetAutoResetInstances)
BigFace_InitAutoResetInstances()
BigFace_InitResetReload()
end

function BigFace_LoadFeatureEnhancement()
local originalUseContainerItem = UseContainerItem
local easyEquip

local function enabled(key)
    return BigFace_GetModVariable("RightClickEnhance", key) == 1
end

local function visible(frame)
    return frame and frame:IsVisible()
end

function BigFace_RightClickEnhance(bag, slot, onself)
    if IsShiftKeyDown() or IsControlKeyDown() or IsAltKeyDown() then
        return originalUseContainerItem(bag, slot, onself)
    end
    if visible(MailFrame) and enabled("Mail") then
        if not GetContainerItemLink(bag, slot) or CursorHasItem() then return end
        MailFrameTab_OnClick(2)
        if Mail and Mail.SendMail_SetAttachment then
            if not Mail.SendMail_Attached(bag, slot) then
                Mail.SendMail_SetAttachment({bag, slot})
            end
        elseif not GetSendMailItem() then
            PickupContainerItem(bag, slot)
            if CursorHasItem() then
                ClickSendMailItemButton()
                ClearCursor()
            end
        end
        return
    elseif visible(TradeFrame) and enabled("Trade") then
        if not GetContainerItemLink(bag, slot) or CursorHasItem() then return end
        for i = 1, 6 do
            if not GetTradePlayerItemLink(i) then
                PickupContainerItem(bag, slot)
                if CursorHasItem() then
                    ClickTradeButton(i)
                    ClearCursor()
                end
                return
            end
        end
        return
    elseif visible(AuctionFrame) and enabled("Auction") then
        if not GetContainerItemLink(bag, slot) or CursorHasItem() then return end
        if not visible(AuctionFrameAuctions) and AuctionFrameTab3 then
            AuctionFrameTab3:Click()
        end
        PickupContainerItem(bag, slot)
        ClickAuctionSellItemButton()
        return
    end
    if easyEquip and easyEquip(bag, slot) then return end
    return originalUseContainerItem(bag, slot, onself)
end

UseContainerItem = BigFace_RightClickEnhance

local function reset(f) f:SetMovable(true) f:SetScript( "OnMouseDown", function() if arg1 == "LeftButton" and not this.isMoving then this:StartMoving() this.isMoving = true end end ) f:SetScript( "OnMouseUp", function() if arg1 == "LeftButton" and this.isMoving then this:StopMovingOrSizing() this.isMoving = false end end ) local original = f:GetScript("OnShow") f:SetScript( "OnShow", function() if original then original(f) end f:ClearAllPoints() f:SetPoint("CENTER", UIParent, "CENTER") end ) end

local active = false
local trainerCentered
local function centerTrainer()
    if active and ClassTrainerFrame and not trainerCentered then
        reset(ClassTrainerFrame)
        trainerCentered = true
        if ClassTrainerFrame:IsShown() then
            ClassTrainerFrame:ClearAllPoints()
            ClassTrainerFrame:SetPoint("CENTER", UIParent, "CENTER")
        end
    end
end
local auctionCentered
local function centerAuction()
    if active and AuctionFrame and not auctionCentered then
        reset(AuctionFrame)
        auctionCentered = true
        if AuctionFrame:IsShown() then
            AuctionFrame:ClearAllPoints()
            AuctionFrame:SetPoint("CENTER", UIParent, "CENTER")
        end
    end
end
local mailCentered
local function centerMail()
    if active and MailFrame and not mailCentered then
        reset(MailFrame)
        mailCentered = true
        if MailFrame:IsShown() then
            MailFrame:ClearAllPoints()
            MailFrame:SetPoint("CENTER", UIParent, "CENTER")
        end
    end
end
local professionCentered = {}
local function centerProfession()
    if not active then return end
    for _, name in ipairs({"TradeSkillFrame", "CraftFrame"}) do
        local f = getglobal(name)
        if f and not professionCentered[f] then
            reset(f)
            professionCentered[f] = true
            if f:IsShown() then
                f:ClearAllPoints()
                f:SetPoint("CENTER", UIParent, "CENTER")
            end
        end
    end
end
local trainerWatcher = CreateFrame("Frame")
trainerWatcher:RegisterEvent("ADDON_LOADED")
trainerWatcher:RegisterEvent("TRAINER_SHOW")
trainerWatcher:RegisterEvent("AUCTION_HOUSE_SHOW")
trainerWatcher:RegisterEvent("MAIL_SHOW")
trainerWatcher:RegisterEvent("TRADE_SKILL_SHOW")
trainerWatcher:RegisterEvent("CRAFT_SHOW")
trainerWatcher:SetScript("OnEvent", function()
    centerTrainer()
    centerAuction()
    centerMail()
    centerProfession()
end)
ModManagement_RegisterCheckBox("InfoEnhancement", "NPC对话框居中", nil, "NPCCenter", 1, function(arg)
    if arg == 1 then
        if active then return end
        reset(FriendsFrame) reset(SpellBookFrame) reset(GossipFrame) reset(MerchantFrame) reset(QuestFrame) reset(QuestLogFrame) reset(TaxiFrame) reset(ItemTextFrame) reset(BattlefieldFrame) reset(CharacterFrame)
        active = true
        centerTrainer()
        centerAuction()
        centerMail()
        centerProfession()
    elseif active then
        BigFace_SetModVariable("InfoEnhancement", "NPCCenter", 0)
        ReloadUI()
    end
end)

BigFace_CreateBuffQueryUI()

ModManagement_RegisterMod("大脸增强", "Interface\\Icons\\INV_Misc_Gear_01", "大脸增强", "", nil)

-- 放弃任务免弹窗
do
local f3 = CreateFrame("frame") local function abandonquest() for i = 1, STATICPOPUP_NUMDIALOGS do local f = getglobal("StaticPopup" .. i) if f:IsShown() and f.which == "ABANDON_QUEST" then getglobal("StaticPopup" .. i .. "Button1"):Click() end end end ModManagement_RegisterCheckBox("大脸增强", "放弃任务免弹窗", nil, "放弃任务免弹窗", 1, function(arg) if arg == 1 then f3:SetScript("OnUpdate", abandonquest) else f3:SetScript("OnUpdate", nil) end end)
end

-- 附魔免弹窗&分解自动入包
do
local f1 = CreateFrame("Frame")
f1:Hide()

ModManagement_RegisterCheckBox("大脸增强", "附魔免弹窗&分解自动入包", nil, "附魔免弹窗&分解自动入包", 1, function(enabled)
    if enabled == 1 then
        f1:RegisterEvent("REPLACE_ENCHANT")
        f1:RegisterEvent("SPELLCAST_START")
    else
        f1:UnregisterEvent("REPLACE_ENCHANT")
        f1:UnregisterEvent("SPELLCAST_START")
        f1:UnregisterEvent("LOOT_OPENED")
        f1:Hide()
    end
end)

function f1:REPLACE_ENCHANT()
    for i = 1, STATICPOPUP_NUMDIALOGS do
        local popup = getglobal("StaticPopup" .. i)
        if popup:IsShown() and popup.which == "REPLACE_ENCHANT" then
            getglobal("StaticPopup" .. i .. "Button1"):Click()
        end
    end
end

function f1:SPELLCAST_START()
    if arg1 == "分解" then f1:RegisterEvent("LOOT_OPENED") end
end

function f1:LOOT_OPENED()
    f1:UnregisterEvent("LOOT_OPENED")
    f1:Show()
end

-- Close after the loot window has processed LOOT_OPENED.
f1:SetScript("OnUpdate", function()
    f1:Hide()
    if SmartLootFrame and SmartLootCloseButton and SmartLootFrame:IsShown() then
        SmartLootCloseButton:Click()
    elseif LootFrame and LootCloseButton and LootFrame:IsShown() then
        LootCloseButton:Click()
    end
end)

f1:SetScript("OnEvent", function()
    if f1[event] then f1[event]() end
end)
end

-- 界面设置优化
do
local function clamp(value, low, high) return math.max(low, math.min(high, value)) end
UIOptionsFrame:SetMovable(true) UIOptionsFrame:EnableMouse(true) UIOptionsFrame:ClearAllPoints() UIOptionsFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0) UIOptionsFrame:SetWidth(WorldMapButton:GetWidth() + 22) UIOptionsFrame:SetHeight(WorldMapButton:GetHeight() + 100) UIOptionsFrame:SetScript("OnShow", function() GameMenuFrame:Hide() UIOptionsFrame_Load() UIOptionsFrame:SetAlpha(0.75) UIOptionsFrame:SetScale(0.75) UIOptionsFrame:EnableMouseWheel(1) end) UIOptionsFrame:SetScript("OnMouseWheel", function() if IsShiftKeyDown() then alpha = clamp(this:GetAlpha() + arg1 / 10, 0.1, 1.0) this:SetAlpha(alpha) this.playerModel:SetAlpha(1) elseif IsControlKeyDown() then scale = clamp(this:GetScale() + arg1 / 10, 0.1, 1.0) this:SetScale(scale) end end) UIOptionsFrame:RegisterForDrag("LeftButton") UIOptionsFrame:SetScript("OnDragStart", function() this:StartMoving() end) UIOptionsFrame:SetScript("OnDragStop", function() this:StopMovingOrSizing() local x, y = this:GetCenter() local z = UIParent:GetEffectiveScale() / 2 / this:GetScale() x = x - GetScreenWidth() * z y = y - GetScreenHeight() * z this:ClearAllPoints() this:SetPoint("CENTER", "UIParent", "CENTER", x, y) end)
end

-- 快捷键增强
do
local switch ModManagement_RegisterCheckBox( "大脸增强", "快捷键增强|CFFFF0066(死亡无效)", "ALT+SHIF:邀请目标加入队伍(如无目标时按下退组)\nCTRL+ALT:和目标发起交易&确认交易\nCTRL+SHIFT:跟随目标\nCTRL+ALT+SHIFT:查看目标装备", "快捷键增强|CFFFF0066(死亡无效)", 1, function(arg) if arg == 1 then switch = 1 else switch = 0 end end ) local starttime local f1 = CreateFrame("frame") f1:SetScript( "OnUpdate", function() if (IsControlKeyDown() or IsAltKeyDown() or IsShiftKeyDown()) and switch == 1 then starttime = GetTime() this:Hide() end end ) local f2 = CreateFrame("frame") f2:SetScript( "OnUpdate", function() if not f1:IsShown() and switch == 1 then if IsControlKeyDown() or IsAltKeyDown() or IsShiftKeyDown() then if UnitIsDeadOrGhost("player") == 1 then UIErrorsFrame:AddMessage("\n\n\n\n\n\n\n\n\n\n|CFFFF0066人物死亡 >>>>>快捷键增强<<<<<无效") this:Hide() else if (GetTime() - starttime) > 0.3 then if IsControlKeyDown() and IsAltKeyDown() and IsShiftKeyDown() and UnitExists("target") then InspectUnit("target") elseif IsControlKeyDown() and IsAltKeyDown() and not IsShiftKeyDown() then if UnitExists("target") and not TradeFrame:IsVisible() then InitiateTrade("target") else AcceptTrade() end elseif IsControlKeyDown() and not IsAltKeyDown() and IsShiftKeyDown() and UnitExists("target") then FollowUnit("target") elseif not IsControlKeyDown() and IsAltKeyDown() and IsShiftKeyDown() then if UnitExists("target") then InviteToParty("target") else LeaveParty() end end this:Hide() end end end end end ) local f3 = CreateFrame("frame") f3:SetScript( "OnUpdate", function() if switch == 1 then if (not f1:IsShown() or not f2:IsShown()) and not IsControlKeyDown() and not IsAltKeyDown() and not IsShiftKeyDown() then f1:Show() f2:Show() end end end ) local f4 = CreateFrame("frame") local function dead() if UnitIsDeadOrGhost("player") == 1 then UIErrorsFrame:AddMessage("\n\n\n\n\n\n\n\n\n\n|CFFFF0066人物死亡 >>>>>快捷键增强<<<<<无效") this:Hide() end end f4:SetScript("OnUpdate", dead) local f5 = CreateFrame("frame") f5:SetScript( "OnUpdate", function() if UnitIsDeadOrGhost("player") == nil and not f4:IsShown() then UIErrorsFrame:AddMessage("\n\n\n\n\n\n\n\n\n\n|CFF00FF66人物复活 >>>>>快捷键增强<<<<<生效") f4:Show() end end )
end

-- 右键菜单快捷键提示（保持原有绑定）
do
    local hints={WHISPER="双击头像",INSPECT="CTRL+ALT+SHIFT",TRADE="CTRL+ALT",FOLLOW="CTRL+SHIFT",INVITE="ALT+SHIFT"}
    for key,hint in pairs(hints) do
        local entry=UnitPopupButtons and UnitPopupButtons[key]
        if entry and entry.text then entry.text=entry.text.." ("..hint..")" end
    end
end

-- 社交增强
do
BFSocial = BFSocial or {intext = "", intextslider = 0, acceptslider = 0, convertoraid = 0} FriendsFrameRemoveFriendButton:SetText("删除") FriendsFrameRemoveFriendButton:SetWidth(60) FriendsFrameRemoveFriendButton:SetPoint("TOP", FriendsFrameAddFriendButton, "BOTTOM", -32, -5) batchremove = CreateFrame("Button", nil, FriendsFrameRemoveFriendButton, "UIPanelButtonTemplate") batchremove:SetWidth(64) batchremove:SetHeight(21) batchremove:SetPoint("LEFT", FriendsFrameRemoveFriendButton, "RIGHT", 0, 0) batchremove:SetText("全删") batchremove:SetScript( "OnEnter", function() GameTooltip_AddNewbieTip("删除全部好友", 1.0, 1.0, 1.0) GameTooltip:Show() end ) batchremove:SetScript( "OnLeave", function() GameTooltip:Hide() end ) batchremove:SetScript( "OnUpdate", function() if GetNumFriends() < 1 then this:Disable() else this:Enable() end end ) batchremove:SetScript( "OnClick", function() for i = 1, GetNumFriends() do name = GetFriendInfo(i) RemoveFriend(name) end end ) FriendsFrameGroupInviteButton:SetText("邀请") FriendsFrameGroupInviteButton:SetWidth(60) FriendsFrameGroupInviteButton:SetPoint("TOP", FriendsFrameSendMessageButton, "BOTTOM", -32, -5) batchinvite = CreateFrame("Button", nil, FriendsFrameGroupInviteButton, "UIPanelButtonTemplate") batchinvite:SetWidth(64) batchinvite:SetHeight(21) batchinvite:SetPoint("LEFT", FriendsFrameGroupInviteButton, "RIGHT", 0, 0) batchinvite:SetText("全邀") batchinvite:SetScript( "OnEnter", function() GameTooltip_AddNewbieTip("邀请全部好友进组", 1.0, 1.0, 1.0) GameTooltip:Show() end ) batchinvite:SetScript( "OnLeave", function() GameTooltip:Hide() end ) batchinvite:SetScript( "OnUpdate", function() if GetNumFriends() < 1 then this:Disable() else this:Enable() end end ) batchinvite:SetScript( "OnClick", function() for i = 1, GetNumFriends() do name = GetFriendInfo(i) InviteByName(name) end end ) WhoFrameAddFriendButton:SetText("添加") WhoFrameAddFriendButton:SetWidth(60) WhoFrameAddFriendButton:SetPoint("RIGHT", WhoFrameGroupInviteButton, "LEFT", -59, 0) batchadd = CreateFrame("Button", nil, WhoFrameAddFriendButton, "UIPanelButtonTemplate") batchadd:SetWidth(60) batchadd:SetHeight(21) batchadd:SetPoint("LEFT", WhoFrameAddFriendButton, "RIGHT", 0, 0) batchadd:SetText("全加") batchadd:SetScript( "OnEnter", function() GameTooltip_AddNewbieTip("添加所有查询到的玩家为好友", 1.0, 1.0, 1.0) GameTooltip:Show() end ) batchadd:SetScript( "OnLeave", function() GameTooltip:Hide() end ) batchadd:SetScript( "OnUpdate", function() if GetNumWhoResults() < 1 then this:Disable() else this:Enable() end end ) batchadd:SetScript( "OnClick", function() for i = 1, GetNumWhoResults() do name = GetWhoInfo(i) AddFriend(name) end end ) WhoFrameGroupInviteButton:SetWidth(60) WhoFrameGroupInviteButton:SetText("邀请") WhoFrameGroupInviteButton:ClearAllPoints() WhoFrameGroupInviteButton:SetPoint("BOTTOMLEFT", WhoFrameGroupInviteButton:GetParent(), "BOTTOMLEFT", 220, 82) batchinvite2 = CreateFrame("Button", nil, WhoFrameGroupInviteButton, "UIPanelButtonTemplate") batchinvite2:SetWidth(64) batchinvite2:SetHeight(21) batchinvite2:SetPoint("LEFT", WhoFrameGroupInviteButton, "RIGHT", 0, 0) batchinvite2:SetText("全邀") batchinvite2:SetScript( "OnEnter", function() GameTooltip_AddNewbieTip("邀请所有查询到的玩家进组", 1.0, 1.0, 1.0) GameTooltip:Show() end ) batchinvite2:SetScript( "OnLeave", function() GameTooltip:Hide() end ) batchinvite2:SetScript( "OnUpdate", function() if GetNumWhoResults() < 1 then this:Disable() else this:Enable() end end ) batchinvite2:SetScript( "OnClick", function() for i = 1, GetNumWhoResults() do name = GetWhoInfo(i) InviteByName(name) end end ) for i = 1, 10 do getglobal("FriendsFrameFriendButton" .. i):SetScript( "OnDoubleClick", function() local name = GetFriendInfo(this:GetID()) if not IsControlKeyDown() and not IsAltKeyDown() then ChatFrame_SendTell(name) elseif IsControlKeyDown() and not IsAltKeyDown() then InviteByName(name) end end ) end for i = 1, 17 do getglobal("WhoFrameButton" .. i):SetScript( "OnDoubleClick", function() local name = getglobal("WhoFrameButton" .. this:GetID() .. "Name"):GetText() if not IsControlKeyDown() and not IsAltKeyDown() then ChatFrame_SendTell(name) elseif IsControlKeyDown() and not IsAltKeyDown() then InviteByName(name) elseif not IsControlKeyDown() and IsAltKeyDown() then AddFriend(name) end end ) end for i = 1, 13 do getglobal("GuildFrameButton" .. i):SetScript( "OnDoubleClick", function() name = getglobal("GuildFrameButton" .. this:GetID() .. "Name"):GetText() if not IsControlKeyDown() and not IsAltKeyDown() then ChatFrame_SendTell(name) elseif IsControlKeyDown() and not IsAltKeyDown() then InviteByName(name) elseif not IsControlKeyDown() and IsAltKeyDown() then AddFriend(name) end end ) end getglobal("TargetFrame"):SetScript( "OnDoubleClick", function() name = UnitName("target") if not IsControlKeyDown() and not IsAltKeyDown() then ChatFrame_SendTell(name) elseif IsControlKeyDown() and not IsAltKeyDown() then InviteByName(name) elseif not IsControlKeyDown() and IsAltKeyDown() then AddFriend(name) end end ) for i = 1, 10 do getglobal("FriendsFrameFriendButton" .. i):SetScript( "OnEnter", function() GameTooltip_AddNewbieTip("操作说明", 1.0, 1.0, 1.0, "双击左键私聊选中好友\nCtrl+双击左键邀请选中好友", 1) GameTooltip:Show() end ) end for i = 1, 10 do getglobal("FriendsFrameFriendButton" .. i):SetScript( "OnLeave", function() GameTooltip:Hide() end ) end for i = 1, 17 do getglobal("WhoFrameButton" .. i):SetScript( "OnEnter", function() GameTooltip_AddNewbieTip("操作说明", 1.0, 1.0, 1.0, "双击左键私聊选中玩家\nCtrl+双击左键邀请选中玩家\nAlt+左键双击将选中玩家加为好友", 1) GameTooltip:Show() end ) end for i = 1, 17 do getglobal("WhoFrameButton" .. i):SetScript( "OnLeave", function() GameTooltip:Hide() end ) end for i = 1, 13 do getglobal("GuildFrameButton" .. i):SetScript( "OnEnter", function() GameTooltip_AddNewbieTip("操作说明", 1.0, 1.0, 1.0, "双击左键私聊选中公会成员\nCtrl+双击左键邀请选中公会成员\nAlt+左键双击将选中公会玩家加为好友", 1) GameTooltip:Show() end ) end for i = 1, 13 do getglobal("GuildFrameButton" .. i):SetScript( "OnLeave", function() GameTooltip:Hide() end ) end StaticPopupDialogs["InviteText"] = { text = "编辑自动进组关键词", button1 = "保存", button2 = "取消", hasEditBox = 1, maxLetters = 12, OnAccept = function() local editBox = getglobal(this:GetParent():GetName() .. "EditBox") if editBox:GetText() ~= "" or not editBox:GetText() then BFSocial.intext = editBox:GetText() end end, OnShow = function() getglobal(this:GetName() .. "EditBox"):SetFocus() end, OnHide = function() getglobal(this:GetName() .. "EditBox"):SetText("") end, EditBoxOnEnterPressed = function() local editBox = getglobal(this:GetParent():GetName() .. "EditBox") if editBox:GetText() ~= "" or not editBox:GetText() then BFSocial.intext = editBox:GetText() end this:GetParent():Hide() end, EditBoxOnEscapePressed = function() this:GetParent():Hide() end, timeout = 0 } local f = CreateFrame("Frame", "InviteTextFrame", FriendsFrameAddFriendButton) f:SetWidth(250) f:SetHeight(280) f:SetBackdrop( { bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 16, insets = {left = 5, right = 5, top = 5, bottom = 5} } ) f:SetBackdropColor(.01, .01, .01, .91) f:EnableMouse(true) f:Hide() f:SetScript( "OnUpdate", function() if FriendsFrame:IsShown() then f:SetPoint("TOPRIGHT", FriendsFrame, "TOPRIGHT", 212, -12) else f:Hide() end end ) local f1 = CreateFrame("Frame", nil, f) f1:SetWidth(230) f1:SetHeight(25) f1:SetPoint("TOP", f, "TOP", 0, -10) f1:SetBackdrop( { bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 16, insets = {left = 5, right = 5, top = 5, bottom = 5} } ) f1:SetBackdropBorderColor(0.4, 0.4, 0.4) f1:SetBackdropColor(0.1, 0.1, 0.1) local font1 = f1:CreateFontString(nil, "OVERLAY") font1:SetFont(STANDARD_TEXT_FONT, 15, "NONE") font1:SetPoint("CENTER", f1, "CENTER", 0, 0) local button1 = CreateFrame("Button", nil, f1, "UIPanelButtonTemplate") button1:SetPoint("TOPLEFT", f1, "BOTTOMLEFT", 0, 0) button1:SetWidth(180) button1:SetHeight(25) button1:SetScript( "OnClick", function() StaticPopup_Show("InviteText") end ) local f2 = CreateFrame("Frame", nil, f) f2:SetWidth(230) f2:SetHeight(40) f2:SetPoint("TOPLEFT", button1, "BOTTOMLEFT", 0, 0) f2:SetBackdrop( { bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 16, insets = {left = 5, right = 5, top = 5, bottom = 5} } ) f2:SetBackdropBorderColor(0.4, 0.4, 0.4) f2:SetBackdropColor(0.5, 0.5, 0.5) local font2 = f2:CreateFontString(nil, "OVERLAY") font2:SetFont(STANDARD_TEXT_FONT, 15, "NONE") font2:SetPoint("CENTER", f2, "CENTER", 0, 0) local slider1 = CreateFrame("Slider", "inviteslider", f2, "OptionsSliderTemplate") slider1:SetMinMaxValues(0, 1) slider1:SetValueStep(1) slider1:SetWidth(150) slider1:SetHeight(20) slider1:SetPoint("TOP", f2, "BOTTOM", 0, 0) getglobal(slider1:GetName() .. "Low"):SetText("关闭") getglobal(slider1:GetName() .. "High"):SetText("开启") local function ValueChanged() BFSocial.intextslider = this:GetValue() end slider1:SetScript("OnValueChanged", ValueChanged) slider1:SetScript( "OnShow", function() if BFSocial.intextslider == 0 then slider1:SetValue(0) else slider1:SetValue(1) end end ) local button2 = CreateFrame("Button", nil, f, "UIPanelButtonTemplate") button2:SetPoint("LEFT", button1, "RIGHT", 0, 0) button2:SetWidth(50) button2:SetHeight(25) button2:SetText("清空") button2:SetScript( "OnClick", function() BFSocial.intext = "" slider1:SetValue(0) BFSocial.intextslider = 0 end ) f1:SetScript( "OnUpdate", function() if BFSocial.intext == "" or not BFSocial.intext then button1:SetText("添加自动进组关键词") font1:SetText("密语自动进组:当前不可用") slider1:Hide() else button1:SetText("编辑自动进组关键词") font1:SetText("密语自动进组") slider1:Show() end font2:SetText(BFSocial.intext) end ) local extendbutton = CreateFrame("Button", nil, FriendsFrameAddFriendButton, "UIPanelButtonTemplate") extendbutton:SetPoint("TOPRIGHT", FriendsFrame, "TOPRIGHT", -40, -40) extendbutton:SetWidth(100) extendbutton:SetHeight(30) extendbutton:SetText("功能扩展>>") extendbutton:SetScript( "OnClick", function() if f:IsShown() then f:Hide() extendbutton:SetText("功能扩展>>") else f:Show() extendbutton:SetText("功能扩展<<") end end ) local f3 = CreateFrame("Frame", nil, f) f3:SetWidth(230) f3:SetHeight(25) f3:SetPoint("TOP", slider1, "BOTTOM", 0, -20) f3:SetBackdrop( { bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 16, insets = {left = 5, right = 5, top = 5, bottom = 5} } ) f3:SetBackdropBorderColor(0.4, 0.4, 0.4) f3:SetBackdropColor(0.1, 0.1, 0.1) local font3 = f3:CreateFontString(nil, "OVERLAY") font3:SetFont(STANDARD_TEXT_FONT, 15, "NONE") font3:SetPoint("CENTER", f3, "CENTER", 0, 0) font3:SetText("自动接受组队邀请") local slider2 = CreateFrame("Slider", " acceptslider", f, "OptionsSliderTemplate") slider2:SetMinMaxValues(0, 1) slider2:SetValueStep(1) slider2:SetWidth(150) slider2:SetHeight(20) slider2:SetPoint("TOP", f3, "BOTTOM", 0, 0) getglobal(slider2:GetName() .. "Low"):SetText("关闭") getglobal(slider2:GetName() .. "High"):SetText("开启") local function acceptValueChanged() BFSocial.acceptslider = this:GetValue() end slider2:SetScript("OnValueChanged", acceptValueChanged) slider2:SetScript( "OnShow", function() if BFSocial.acceptslider == 0 then slider2:SetValue(0) else slider2:SetValue(1) end end ) f:RegisterEvent("CHAT_MSG_WHISPER") f:RegisterEvent("PARTY_INVITE_REQUEST") function f:CHAT_MSG_WHISPER() if BFSocial.intextslider == 1 and BFSocial.intext ~= "" and BFSocial.intext then if string.find(arg1, BFSocial.intext) then InviteByName(arg2) end end end function f:PARTY_INVITE_REQUEST() if BFSocial.acceptslider == 1 then if UnitIsDeadOrGhost("player") == 1 then UIErrorsFrame:AddMessage("|CFFFF0066人物死亡 >>>>>自动接受组队<<<<<无效") else for i = 1, STATICPOPUP_NUMDIALOGS do local f = getglobal("StaticPopup" .. i) if f:IsShown() and f.which == "PARTY_INVITE" then getglobal("StaticPopup" .. i .. "Button1"):Click() end end end end end local f4 = CreateFrame("Frame", nil, f) f4:SetWidth(230) f4:SetHeight(25) f4:SetPoint("TOP", slider2, "BOTTOM", 0, -20) f4:SetBackdrop( { bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 16, insets = {left = 5, right = 5, top = 5, bottom = 5} } ) f4:SetBackdropBorderColor(0.4, 0.4, 0.4) f4:SetBackdropColor(0.1, 0.1, 0.1) local font4 = f4:CreateFontString(nil, "OVERLAY") font4:SetFont(STANDARD_TEXT_FONT, 15, "NONE") font4:SetPoint("CENTER", f4, "CENTER", 0, 0) font4:SetText("小队满员时自动转化为团队") local slider3 = CreateFrame("Slider", "convertoraid", f, "OptionsSliderTemplate") slider3:SetMinMaxValues(0, 1) slider3:SetValueStep(1) slider3:SetWidth(150) slider3:SetHeight(20) slider3:SetPoint("TOP", f4, "BOTTOM", 0, 0) getglobal(slider3:GetName() .. "Low"):SetText("关闭") getglobal(slider3:GetName() .. "High"):SetText("开启") local function raidValueChanged() BFSocial.convertoraid = this:GetValue() end slider3:SetScript("OnValueChanged", raidValueChanged) slider3:SetScript( "OnShow", function() if BFSocial.convertoraid == 0 then slider3:SetValue(0) else slider3:SetValue(1) end end ) f:RegisterEvent("PARTY_MEMBERS_CHANGED") function f:PARTY_MEMBERS_CHANGED() if BFSocial.convertoraid == 1 then if UnitIsPartyLeader("player") and GetNumPartyMembers() == 4 and GetNumRaidMembers() == 0 then f:RegisterEvent("PARTY_LEADER_CHANGED") else f:UnregisterEvent("PARTY_LEADER_CHANGED") end end end function f:PARTY_LEADER_CHANGED() ConvertToRaid() end f:SetScript( "OnEvent", function() if f[event] then f[event]() end end )
end

-- 施法条倒计时
do
local function CastingBarTime_toString(end_time) return string.format(" (%.1fs)", end_time - GetTime()); end local f = CreateFrame("frame", "CastingBarTimeFrame", CastingBarFrame) f:RegisterEvent("SPELLCAST_START") f:RegisterEvent("SPELLCAST_CHANNEL_START") f.SpellName = ""; f:SetScript("OnEvent", function() if (event == "SPELLCAST_START") then f.SpellName = arg1; elseif (event == "SPELLCAST_CHANNEL_START") then f.SpellName = arg2; end end) local function CastingBarFrameOnUpdate() if (CastingBarFrame.casting) then CastingBarText:SetText(f.SpellName .. CastingBarTime_toString( CastingBarFrame.maxValue)); elseif (CastingBarFrame.channeling) then CastingBarText:SetText(f.SpellName .. CastingBarTime_toString( CastingBarFrame.endTime)); end end local fa = CreateFrame("frame") ModManagement_RegisterCheckBox("InfoEnhancement", "施法条倒计时", nil, "施法条倒计时", 1, function(arg) if arg == 1 then fa:SetScript("OnUpdate", CastingBarFrameOnUpdate) else fa:SetScript("OnUpdate", nil) end end)
end

-- 物品绑定&销毁免弹窗
do
local f1 = CreateFrame("frame") local function confirmbind() if UnitIsDeadOrGhost("player") == 1 then UIErrorsFrame:AddMessage("\n\n\n\n\n\n\n\n\n\n|CFFFF0066人物死亡 >>>>>物品绑定&销毁免弹窗<<<<<无效") f1:UnregisterEvent("LOOT_BIND_CONFIRM") f1:UnregisterEvent("EQUIP_BIND_CONFIRM") f1:UnregisterEvent("AUTOEQUIP_BIND_CONFIRM") f1:UnregisterEvent("USE_BIND_CONFIRM") f1:UnregisterEvent("DELETE_ITEM_CONFIRM") f1:UnregisterEvent("CONFIRM_LOOT_ROLL") this:Hide() end end ModManagement_RegisterCheckBox( "大脸增强", "物品绑定&销毁免弹窗|CFFFF0066(死亡无效)", nil, "物品绑定&销毁免弹窗|CFFFF0066(死亡无效)", 1, function(arg) if arg == 1 then f1:SetScript("OnUpdate", confirmbind) f1:RegisterEvent("LOOT_BIND_CONFIRM") f1:RegisterEvent("EQUIP_BIND_CONFIRM") f1:RegisterEvent("AUTOEQUIP_BIND_CONFIRM") f1:RegisterEvent("USE_BIND_CONFIRM") f1:RegisterEvent("DELETE_ITEM_CONFIRM") f1:RegisterEvent("CONFIRM_LOOT_ROLL") else f1:SetScript("OnUpdate", nil) f1:UnregisterEvent("LOOT_BIND_CONFIRM") f1:UnregisterEvent("EQUIP_BIND_CONFIRM") f1:UnregisterEvent("AUTOEQUIP_BIND_CONFIRM") f1:UnregisterEvent("USE_BIND_CONFIRM") f1:UnregisterEvent("DELETE_ITEM_CONFIRM") f1:UnregisterEvent("CONFIRM_LOOT_ROLL") end end ) function f1:DELETE_ITEM_CONFIRM() DeleteCursorItem() end function f1:LOOT_BIND_CONFIRM() for i = 1, STATICPOPUP_NUMDIALOGS do local f = getglobal("StaticPopup" .. i) if f:IsShown() and (f.which == "LOOT_BIND") then getglobal("StaticPopup" .. i .. "Button1"):Click() end end end function f1:EQUIP_BIND_CONFIRM() for i = 1, STATICPOPUP_NUMDIALOGS do local f = getglobal("StaticPopup" .. i) if f:IsShown() and (f.which == "EQUIP_BIND") then getglobal("StaticPopup" .. i .. "Button1"):Click() end end end function f1:AUTOEQUIP_BIND_CONFIRM() for i = 1, STATICPOPUP_NUMDIALOGS do local f = getglobal("StaticPopup" .. i) if f:IsShown() and (f.which == "AUTOEQUIP_BIND") then getglobal("StaticPopup" .. i .. "Button1"):Click() end end end function f1:USE_BIND_CONFIRM() for i = 1, STATICPOPUP_NUMDIALOGS do local f = getglobal("StaticPopup" .. i) if f:IsShown() and (f.which == "USE_BIND") then getglobal("StaticPopup" .. i .. "Button1"):Click() end end end function f1:CONFIRM_LOOT_ROLL() for i = 1, STATICPOPUP_NUMDIALOGS do local f = getglobal("StaticPopup" .. i) if f:IsShown() and (f.which == "CONFIRM_LOOT_ROLL") then getglobal("StaticPopup" .. i .. "Button1"):Click() end end end f1:SetScript( "OnEvent", function() if f1[event] then f1[event]() end end ) local f2 = CreateFrame("frame") f2:SetScript( "OnUpdate", function() if not f1:IsShown() and UnitIsDeadOrGhost("player") == nil then UIErrorsFrame:AddMessage("\n\n\n\n\n\n\n\n\n\n|CFF00FF66人物复活 >>>>>物品绑定&销毁免弹窗<<<<<生效") f1:RegisterEvent("LOOT_BIND_CONFIRM") f1:RegisterEvent("EQUIP_BIND_CONFIRM") f1:RegisterEvent("AUTOEQUIP_BIND_CONFIRM") f1:RegisterEvent("USE_BIND_CONFIRM") f1:RegisterEvent("DELETE_ITEM_CONFIRM") f1:RegisterEvent("CONFIRM_LOOT_ROLL") f1:Show() end end )
end

-- 自动摧毁
do
ChannelFilter100101001001101011000001 = nil if (GetLocale() == "zhCN") then CHANNEL_FILTER_MSG_ALREADY_EXIST = '|cff00adef[自动摧毁]|r 关键字"|cffff0000%s|r"已经存在于列表中。' CHANNEL_FILTER_MSG_ADDED = '|cff00adef[自动摧毁]|r 关键字"|cffff0000%s|r"已经被加入至列表中。' CHANNEL_FILTER_MSG_REMOVED = '|cff00adef[自动摧毁]|r 关键字"|cffff0000%s|r"已经从列表中删除。' CHANNEL_FILTER_MSG_KEY_NOT_FOUND = '|cff00adef[自动摧毁]|r 没有找到关键字"|cffff0000%s|r"。' CHANNEL_FILTER_MSG_OUT_OF_BOUND = "|cff00adef[自动摧毁]|r 列表中不存在该序号。" CHANNEL_FILTER_MSG_ALL_CLEAR = "|cff00adef[自动摧毁]|r 列表中的所有数据已经删除。" CHANNEL_FILTER_MSG_ENABLE = "|cff00adef[自动摧毁]|r 开启自动摧毁功能。" CHANNEL_FILTER_MSG_DISABLE = "|cff00adef[自动摧毁]|r 关闭自动摧毁功能。" CHANNEL_FILTER_MSG_RESET = "|cff00adef[自动摧毁]|r 列表已经被重置为缺省设置。" CHANNEL_FILTER_MSG_USAGE_PINGBI_FUNCTION = "\n功能：将某条文字加入到屏蔽文字列表中，凡是出现该文字字眼的频道消息将被自动屏蔽掉。" CHANNEL_FILTER_MSG_USAGE_PINGBI_USAGE = "使用格式：/guolv|cff00ff00[空格]|r+|cff00ff00[空格]|r<屏蔽文字>" CHANNEL_FILTER_MSG_USAGE_PINGBI_EXAMPLE = "样例：/guolv + 出售外挂" CHANNEL_FILTER_MSG_EMPTY_LIST = "|cffff0000不存在数据。|r" CHANNEL_FILTER_MSG_LIST_TITLE = "|cffffffff屏蔽文字列表中包括如下：|r" CHANNEL_FILTER_MSG_SELECT = '请输入"/guolv - <序号>"来删除列表中的屏蔽文字。' CHANNEL_HELP_TEXT1 = "\n|cffffffff自动摧毁命令使用帮助：|r" CHANNEL_HELP_TEXT2 = "/guolv + <过滤字眼> |cff00ff00增加过滤关键字|r" CHANNEL_HELP_TEXT3 = "/guolv - <序号> |cff00ff00删除列表中的关键字|r" CHANNEL_HELP_TEXT4 = "/guolv - * |cff00ff00删除列表中的所有关键字|r" CHANNEL_HELP_TEXT5 = "/guolv * |cff00ff00显示过滤列表中的关键字|r" CHANNEL_HELP_TEXT6 = "/guolv on |cff00ff00开启自动摧毁功能|r" CHANNEL_HELP_TEXT7 = "/guolv off |cff00ff00关闭自动摧毁功能|r" CHANNEL_FILTER_ENABLE_TEXT = "开启(|cffff0000添加物品关键字或全称|r)" CHANNEL_FILTER_TITLE = "自动摧毁" CHANNEL_FILTER_ADD_TEXT = "增加" CHANNEL_FILTER_REMOVE_TEXT = "删除" CHANNEL_FILTER_REST_TEXT = "重置" CHANNEL_FILTER_ADD_WORD_TEXT = "请输入你想要屏蔽的文字：" CHANNEL_FILTER_AUTO_IGNORE_TEXT = "自动屏蔽该玩家一段时间" CHANNEL_FILTER_AUTO_IGNORE_DESC = "当自动摧毁发现某个玩家发送了一段屏蔽的文字后，自动将该玩家以后一段时间内的所有消息屏蔽掉。" BFdestroy = {} BFdestroy.IgnoreWords = {n = 0} BFdestroy.IgnorePlayer = {} BFdestroy.AutoIgnorePlayer = 1 ChannelFilter_NewIgnoreWords_Default = {n = 0} end ChannelFilter000111000101111100110001000111111 = {} ChannelFilter01101101101011101001010001111100 = {} StaticPopupDialogs["CHANNEL_FILTER_ADD_WORD"] = { text = CHANNEL_FILTER_ADD_WORD_TEXT, button1 = TEXT(ACCEPT), button2 = TEXT(CANCEL), hasEditBox = 1, maxLetters = 12, OnAccept = function() local editBox = getglobal(this:GetParent():GetName() .. "EditBox") ChannelFilter01111010001111011111000(editBox:GetText()) ChannelFilterList_Update() end, OnShow = function() getglobal(this:GetName() .. "EditBox"):SetFocus() end, OnHide = function() if (ChatFrameEditBox:IsVisible()) then ChatFrameEditBox:SetFocus() end getglobal(this:GetName() .. "EditBox"):SetText("") end, EditBoxOnEnterPressed = function() local editBox = getglobal(this:GetParent():GetName() .. "EditBox") ChannelFilter01111010001111011111000(editBox:GetText()) ChannelFilterList_Update() this:GetParent():Hide() end, EditBoxOnEscapePressed = function() this:GetParent():Hide() end, timeout = 0, exclusive = 1, whileDead = 1, hideOnEscape = 1 } function ChannelFilter000100010001011010110110101(ChannelFilter011110011011111101011010) ChatFrame1:AddMessage(ChannelFilter011110011011111101011010, 1.0, 1.0, 0.0) end function ChannelFilter00110111111010111110000(ChannelFilter10101110111101111110100110) if (ChannelFilter10101110111101111110100110) then BFdestroy.Enabled = 1 else BFdestroy.Enabled = nil end end function ChannelFilter_OnEvent() local ChannelFilter10000110000101001000111, ChannelFilter11100100100100110010101 for ChannelFilter10000110000101001000111, ChannelFilter11100100100100110010101 in BFdestroy.IgnorePlayer do BFdestroy.IgnorePlayer[ChannelFilter10000110000101001000111] = ChannelFilter11100100100100110010101 + 1 if (BFdestroy.IgnorePlayer[ChannelFilter10000110000101001000111] > 10) then BFdestroy.IgnorePlayer[ChannelFilter10000110000101001000111] = nil end end end function ChannelFilter_OnLoad() ModManagement_RegisterMod( "自动摧毁", "Interface\\Icons\\Spell_Shadow_UnholyStrength", "自动摧毁", "", nil, "ChannelFilterOptionFrame" ) end function ChannelFilter_ReportStatus() if (BFdestroy.Enabled) then else end end function ChannelFilter_ChatFrame_DelayEvent( ChannelFilter1110000001000010010101000101, frame, ChannelFilter110101000100001101010110101010001111, ChannelFilter00110010101101100011101010010010000, ChannelFilter001000110001100000110110000110, ChannelFilter0111000100101100111111101011010111101, ChannelFilter10111110011000111010110010100100100, ChannelFilter10011000001111111110001100, ChannelFilter1001000010111111010110000101000000111, ChannelFilter00100101011100111011010, ChannelFilter1101111100001011000100110110010, ChannelFilter001001010100001111100000, ChannelFilter000011011110000100111110111111111) if (ChannelFilter110101000100001101010110101010001111) then local ChannelFilter10000111111111100100010001110011000 = ChannelFilter01101101101011101001010001111100[ChannelFilter001000110001100000110110000110] if (ChannelFilter10000111111111100100010001110011000 and ChannelFilter10000111111111100100010001110011000.ChannelFilter10100000110110010111011110100010001010 and ChannelFilter10000111111111100100010001110011000.ChannelFilter10100000110110010111011110100010001010 > 0) then ChannelFilter10000111111111100100010001110011000.ChannelFilter10100000110110010111011110100010001010 = ChannelFilter10000111111111100100010001110011000.ChannelFilter10100000110110010111011110100010001010 - 1 return end end this = frame arg1 = ChannelFilter00110010101101100011101010010010000 arg2 = ChannelFilter001000110001100000110110000110 arg3 = ChannelFilter0111000100101100111111101011010111101 arg4 = ChannelFilter10111110011000111010110010100100100 arg5 = ChannelFilter10011000001111111110001100 arg6 = ChannelFilter1001000010111111010110000101000000111 arg7 = ChannelFilter00100101011100111011010 arg8 = ChannelFilter1101111100001011000100110110010 arg9 = ChannelFilter001001010100001111100000 arg10 = ChannelFilter000011011110000100111110111111111 event = ChannelFilter1110000001000010010101000101 ChannelFilter100101001001101011000001(ChannelFilter1110000001000010010101000101) end function ChannelFilter_ChatFrame_OnEvent() if (BFdestroy.Enabled) then local ChannelFilter01000011000101111000111001010 = UnitName("player") if (event == "CHAT_MSG_CHANNEL" and arg2 ~= ChannelFilter01000011000101111000111001010) then local ChannelFilter110101000100001101010110101010001111 local found = 0 local channelLength = strlen(arg4) local info for index, value in this.channelList do if (channelLength > strlen(value)) then if (((arg7 > 0) and (this.zoneChannelList[index] == arg7)) or (strupper(value) == strupper(arg9))) then found = 1 info = ChatTypeInfo["CHANNEL" .. arg8] break end end end if ((found == 0) or not info) then return end ChannelFilter110101000100001101010110101010001111 = true if (type(arg2) == "string") then local ChannelFilter10000111111111100100010001110011000 = {} ChannelFilter10000111111111100100010001110011000.ChannelFilter0011101101110011011010011011000 = GetTime() ChannelFilter10000111111111100100010001110011000.ChannelFilter0111111010000010101001001101011000100 = arg1 if (ChannelFilter01101101101011101001010001111100[arg2] and GetTime() - ChannelFilter01101101101011101001010001111100[arg2].ChannelFilter0011101101110011011010011011000 < 0.5) then if (ChannelFilter01101101101011101001010001111100[arg2].ChannelFilter10100000110110010111011110100010001010) then ChannelFilter10000111111111100100010001110011000.ChannelFilter10100000110110010111011110100010001010 = ChannelFilter01101101101011101001010001111100[arg2].ChannelFilter10100000110110010111011110100010001010 + 1 else ChannelFilter10000111111111100100010001110011000.ChannelFilter10100000110110010111011110100010001010 = 2 end end ChannelFilter01101101101011101001010001111100[arg2] = ChannelFilter10000111111111100100010001110011000 end if (ChannelFilter111000011011100101101001101(arg2)) then return elseif (ChannelFilter100100110011110001011001110001000101(arg1)) then if (BFdestroy.AutoIgnorePlayer) then ChannelFilter10110011101110000001000(arg2) end return end BigFoot_DelayCall( ChannelFilter_ChatFrame_DelayEvent, 0.5, event, this, ChannelFilter110101000100001101010110101010001111, arg1, arg2, arg3, arg4, arg5, arg6, arg7, arg8, arg9, arg10 ) return end end ChannelFilter100101001001101011000001(event) end function ChannelFilter111000011011100101101001101(ChannelFilter0011001110000001000000000011101000101) for ChannelFilter01111010100110000011111010 in BFdestroy.IgnorePlayer do if (ChannelFilter0011001110000001000000000011101000101 == ChannelFilter01111010100110000011111010) then return 1 end end end function ChannelFilter10110011101110000001000(ChannelFilter0011001110000001000000000011101000101) if (ChannelFilter0011001110000001000000000011101000101) then if (not BFdestroy.IgnorePlayer[ChannelFilter0011001110000001000000000011101000101]) then BFdestroy.IgnorePlayer[ChannelFilter0011001110000001000000000011101000101] = 1 end end end function ChannelFilter100100110011110001011001110001000101(ChannelFilter0111111010000010101001001101011000100) local __index for __index = 1, table.getn(BFdestroy.IgnoreWords), 1 do if (string.find(ChannelFilter0111111010000010101001001101011000100, BFdestroy.IgnoreWords[__index])) then return 1 end end end function ChannelFilter0011110010011010110001101(ChannelFilter10101110111101111110100110) if (not ChannelFilter10101110111101111110100110 or ChannelFilter10101110111101111110100110 == "") then ChannelFilter1100001110000100101111010011110110010() return end local ChannelFilter011110001111010010001100100, ChannelFilter000010011000111111101011010000010001111, ChannelFilter01100100111101100011000001000, ChannelFilter01101000000010011101001011000110, ChannelFilter11111111110000111011110101 = string.find(ChannelFilter10101110111101111110100110, "([^%s]+)(%s*)(.*)") if (not ChannelFilter011110001111010010001100100) then ChannelFilter1100001110000100101111010011110110010() return end if (ChannelFilter01100100111101100011000001000 == "+" or ChannelFilter01100100111101100011000001000 == "add") then ChannelFilter01111010001111011111000(ChannelFilter11111111110000111011110101) elseif (ChannelFilter01100100111101100011000001000 == "-" or ChannelFilter01100100111101100011000001000 == "remove") then ChannelFilter101111000000110111111011101110(ChannelFilter11111111110000111011110101) elseif (ChannelFilter01100100111101100011000001000 == "*" or ChannelFilter01100100111101100011000001000 == "list") then ChannelFilter01000100101000100111110101001100100010() elseif (ChannelFilter01100100111101100011000001000 == "on") then ChannelFilter00110111111010111110000(1) elseif (ChannelFilter01100100111101100011000001000 == "off") then ChannelFilter00110111111010111110000() else ChannelFilter1100001110000100101111010011110110010() end end function ChannelFilter1100001110000100101111010011110110010() ChannelFilter000100010001011010110110101(CHANNEL_HELP_TEXT1) ChannelFilter000100010001011010110110101(CHANNEL_HELP_TEXT2) ChannelFilter000100010001011010110110101(CHANNEL_HELP_TEXT3) ChannelFilter000100010001011010110110101(CHANNEL_HELP_TEXT4) ChannelFilter000100010001011010110110101(CHANNEL_HELP_TEXT5) ChannelFilter000100010001011010110110101(CHANNEL_HELP_TEXT6) ChannelFilter000100010001011010110110101(CHANNEL_HELP_TEXT7) end function ChannelFilter01111010001111011111000(ChannelFilter10101110111101111110100110) if (not ChannelFilter10101110111101111110100110 or ChannelFilter10101110111101111110100110 == "") then ChannelFilter000100010001011010110110101(CHANNEL_FILTER_MSG_USAGE_PINGBI_FUNCTION) ChannelFilter000100010001011010110110101(CHANNEL_FILTER_MSG_USAGE_PINGBI_USAGE) ChannelFilter000100010001011010110110101(CHANNEL_FILTER_MSG_USAGE_PINGBI_EXAMPLE) return end local __index for __index = 1, table.getn(BFdestroy.IgnoreWords), 1 do if (BFdestroy.IgnoreWords[__index] == ChannelFilter10101110111101111110100110) then local ChannelFilter011110011011111101011010 = string.format(CHANNEL_FILTER_MSG_ALREADY_EXIST, ChannelFilter10101110111101111110100110) ChannelFilter000100010001011010110110101(ChannelFilter011110011011111101011010) return end end ChannelFilter0111110001000100100111100100110101110(ChannelFilter10101110111101111110100110) local ChannelFilter011110011011111101011010 = string.format(CHANNEL_FILTER_MSG_ADDED, ChannelFilter10101110111101111110100110) ChannelFilter000100010001011010110110101(ChannelFilter011110011011111101011010) end function ChannelFilter01100100011100010001110() return table.getn(BFdestroy.IgnoreWords) end function ChannelFilter01100001111001001011110001101010() BFdestroy.IgnoreWords = ChannelFilter_NewIgnoreWords_Default BFdestroy.IgnorePlayer = {} end function ChannelFilter101111000000110111111011101110(ChannelFilter10101110111101111110100110) if (not ChannelFilter10101110111101111110100110 or ChannelFilter10101110111101111110100110 == "") then ChannelFilter01000100101000100111110101001100100010() ChannelFilter000100010001011010110110101(CHANNEL_FILTER_MSG_SELECT) return end if (ChannelFilter10101110111101111110100110 == "*") then ChannelFilter0100001001111100011001011() ChannelFilter000100010001011010110110101(CHANNEL_FILTER_MSG_ALL_CLEAR) return end local __index = tonumber(ChannelFilter10101110111101111110100110) if (not __index) then if (not ChannelFilter00001110111101101101111(ChannelFilter10101110111101111110100110)) then local ChannelFilter011110011011111101011010 = string.format(CHANNEL_FILTER_MSG_KEY_NOT_FOUND, ChannelFilter10101110111101111110100110) ChannelFilter000100010001011010110110101(ChannelFilter011110011011111101011010) else local ChannelFilter011110011011111101011010 = string.format(CHANNEL_FILTER_MSG_REMOVED, ChannelFilter10101110111101111110100110) ChannelFilter000100010001011010110110101(ChannelFilter011110011011111101011010) end return end if (__index > table.getn(BFdestroy.IgnoreWords)) then ChannelFilter000100010001011010110110101(CHANNEL_FILTER_MSG_OUT_OF_BOUND) return end local ChannelFilter011110011011111101011010 = string.format(CHANNEL_FILTER_MSG_REMOVED, BFdestroy.IgnoreWords[__index]) ChannelFilter000100010001011010110110101(ChannelFilter011110011011111101011010) ChannelFilter10001101010001101001011100010001(__index) end function ChannelFilter01000100101000100111110101001100100010() local ChannelFilter00000101110011001100011010100000 = table.getn(BFdestroy.IgnoreWords) ChannelFilter000100010001011010110110101(CHANNEL_FILTER_MSG_LIST_TITLE) if (ChannelFilter00000101110011001100011010100000 == 0) then ChannelFilter000100010001011010110110101(CHANNEL_FILTER_MSG_EMPTY_LIST) return end local __index for __index = 1, ChannelFilter00000101110011001100011010100000, 1 do ChannelFilter000100010001011010110110101(__index .. ": |cffff0000" .. BFdestroy.IgnoreWords[__index] .. "|r") end return 1 end function ChannelFilter0111110001000100100111100100110101110(ChannelFilter10000110000101001000111) table.insert(BFdestroy.IgnoreWords, ChannelFilter10000110000101001000111) end function ChannelFilter10001101010001101001011100010001(__index) table.remove(BFdestroy.IgnoreWords, __index) end function ChannelFilter00001110111101101101111(ChannelFilter10000110000101001000111) local ChannelFilter00000101110011001100011010100000 = table.getn(BFdestroy.IgnoreWords) local __index for __index = 1, ChannelFilter00000101110011001100011010100000, 1 do if (ChannelFilter10000110000101001000111 == BFdestroy.IgnoreWords[__index]) then ChannelFilter10001101010001101001011100010001(__index) return 1 end end end function ChannelFilter00111001110001111101111101101000(__index) return BFdestroy.IgnoreWords[__index] end function ChannelFilter01000100000111001111011000010(__index) ChannelFilter1010000001000110111101010111110 = __index end function ChannelFilter1110001010100101001001100111111(__index) return ChannelFilter1010000001000110111101010111110 end function ChannelFilter0100001001111100011001011() BFdestroy.IgnoreWords = {n = 0} end function ChannelFilterWordButton_OnClick(ChannelFilter1001110010001111101101001010101011110) ChannelFilter01000100000111001111011000010(this:GetID()) ChannelFilterList_Update() end function ChannelFilterList_Update() local ChannelFilter100011000001100101000011001101100000010 = ChannelFilter01100100011100010001110() local ChannelFilter01011010111001101100110111010000101 = FauxScrollFrame_GetOffset(ChannelFilterScrollFrame) local ChannelFilter01000111100101100000011101111100010101 = ChannelFilter1110001010100101001001100111111() local ChannelFilter00110100100010001111001000001001110 if (ChannelFilter01000111100101100000011101111100010101 and BFdestroy.Enabled and ChannelFilter01000111100101100000011101111100010101 <= ChannelFilter01100100011100010001110()) then ChannelFilterRemoveButton:Enable() else ChannelFilterRemoveButton:Disable() end for ChannelFilter1111100111011011001111000100 = 1, 10, 1 do ChannelFilter00110100100010001111001000001001110 = ChannelFilter01011010111001101100110111010000101 + ChannelFilter1111100111011011001111000100 local ChannelFilter1100101100110101000111000000011011001 = ChannelFilter00111001110001111101111101101000(ChannelFilter00110100100010001111001000001001110) getglobal("ChannelFilterWordButton" .. ChannelFilter1111100111011011001111000100 .. "ButtonTextName"):SetText( ChannelFilter1100101100110101000111000000011011001 ) ChannelFilter1000011001010101110110110 = getglobal("ChannelFilterWordButton" .. ChannelFilter1111100111011011001111000100) ChannelFilter1000011001010101110110110:SetID(ChannelFilter00110100100010001111001000001001110) if (ChannelFilter00110100100010001111001000001001110 == ChannelFilter01000111100101100000011101111100010101 and BFdestroy.Enabled) then ChannelFilter1000011001010101110110110:LockHighlight() else ChannelFilter1000011001010101110110110:UnlockHighlight() end if (ChannelFilter00110100100010001111001000001001110 > ChannelFilter100011000001100101000011001101100000010) then ChannelFilter1000011001010101110110110:Hide() else ChannelFilter1000011001010101110110110:Show() end end if (BFdestroy.Enabled) then FauxScrollFrame_Update(ChannelFilterScrollFrame, ChannelFilter100011000001100101000011001101100000010, 10, 16) else FauxScrollFrame_Update(ChannelFilterScrollFrame, 1, 10, 16) end end function ChannelFilterOptionFrame_OnShow() ChannelFilterEnableText:SetText(CHANNEL_FILTER_ENABLE_TEXT) ChannelFilter_UpdateOption() ChannelFilterAutoIgnoreText:SetText(CHANNEL_FILTER_AUTO_IGNORE_TEXT) ChannelFilterAutoIgnore.tooltip = CHANNEL_FILTER_AUTO_IGNORE_DESC end function ChannelFilterAddButton_OnClick() StaticPopup_Show("CHANNEL_FILTER_ADD_WORD") end function ChannelFilterOptionFrame_OnHide() StaticPopup_Hide("CHANNEL_FILTER_ADD_WORD") end function ChannelFilterRemoveButton_OnClick() local __index = ChannelFilter1110001010100101001001100111111() ChannelFilter101111000000110111111011101110(__index) ChannelFilterList_Update() end function ChannelFilterResetButton_OnClick() ChannelFilter01100001111001001011110001101010() ChannelFilter000100010001011010110110101(CHANNEL_FILTER_MSG_RESET) ChannelFilterList_Update() end function ChannelFilter_UpdateOption() if (BFdestroy.Enabled) then ChannelFilterEnable:SetChecked(1) MobElement_Enable(ChannelFilterAutoIgnore) for i = 1, 10, 1 do local ChannelFilter1001110010001111101101001010101011110 = getglobal("ChannelFilterWordButton" .. i) local ChannelFilter1100101100110101000111000000011011001 = getglobal("ChannelFilterWordButton" .. i .. "ButtonTextName") ChannelFilter1001110010001111101101001010101011110:Enable() ChannelFilter1100101100110101000111000000011011001:SetTextColor(1.0, 0.82, 0) end ChannelFilterAddButton:Enable() if (ChannelFilter1110001010100101001001100111111()) then ChannelFilterRemoveButton:Enable() end ChannelFilterResetButton:Enable() else ChannelFilterEnable:SetChecked(0) MobElement_Disable(ChannelFilterAutoIgnore) for i = 1, 10, 1 do local ChannelFilter1001110010001111101101001010101011110 = getglobal("ChannelFilterWordButton" .. i) local ChannelFilter1100101100110101000111000000011011001 = getglobal("ChannelFilterWordButton" .. i .. "ButtonTextName") ChannelFilter1001110010001111101101001010101011110:Disable() ChannelFilter1100101100110101000111000000011011001:SetTextColor(0.5, 0.5, 0.5) end ChannelFilterAddButton:Disable() ChannelFilterRemoveButton:Disable() ChannelFilterResetButton:Disable() end ChannelFilterList_Update() if (BFdestroy.AutoIgnorePlayer) then ChannelFilterAutoIgnore:SetChecked(1) else ChannelFilterAutoIgnore:SetChecked(0) end end function ChannelFilterAutoIgnore_OnClick() if (BFdestroy.AutoIgnorePlayer) then BFdestroy.AutoIgnorePlayer = nil else BFdestroy.AutoIgnorePlayer = 1 end ChannelFilter_UpdateOption() end local f = CreateFrame("frame") function ChannelFilterEnable_OnClick() if (BFdestroy.Enabled) then BFdestroy.Enabled = nil f:UnregisterEvent("BAG_UPDATE") else BFdestroy.Enabled = 1 f:RegisterEvent("BAG_UPDATE") end ChannelFilter_UpdateOption() end f:RegisterEvent("PLAYER_LOGIN") f:SetScript( "OnEvent", function() if event == "PLAYER_LOGIN" then if BFdestroy.Enabled then f:RegisterEvent("BAG_UPDATE") end end if event == "BAG_UPDATE" then for bag = 0, 4 do if GetContainerNumSlots(bag) > 0 then for slot = 1, GetContainerNumSlots(bag) do local _, _, name = string.find(GetContainerItemLink(bag, slot) or "", "%[(.+)%]") if BFdestroy.IgnoreWords["n"] > 0 then for i = 1, getn(BFdestroy.IgnoreWords), 1 do local name2 = tostring(name) local name3 = tostring(BFdestroy.IgnoreWords[i]) if string.find(name2, name3) then local itemlink = GetContainerItemLink(bag, slot) PickupContainerItem(bag, slot) DeleteCursorItem() DEFAULT_CHAT_FRAME:AddMessage("|cffffffff已摧毁" .. itemlink) UIErrorsFrame:AddMessage("|cffffffff已摧毁" .. itemlink) end end end end end end end end ) local f = CreateFrame("frame") f:RegisterEvent("ADDON_LOADED") f:SetScript( "OnEvent", function() if event == "ADDON_LOADED" then local origPickupContainerItem = PickupContainerItem local origUseContainerItem = UseContainerItem function PickupContainerItem(bag, slot) if UnitIsDeadOrGhost("player") == 1 then UIErrorsFrame:AddMessage("\n\n\n\n\n\n\n\n\n\n|CFFFF0066人物死亡 >>>>>无法使用此功能<<<<<") return end if IsAltKeyDown() then origPickupContainerItem(bag, slot) local _, _, name = string.find(GetContainerItemLink(bag, slot) or "", "%[(.+)%]") local itemlink = GetContainerItemLink(bag, slot) if (CursorHasItem()) then DeleteCursorItem() DEFAULT_CHAT_FRAME:AddMessage("|cffffffff已摧毁" .. itemlink) UIErrorsFrame:AddMessage("|cffffffff已摧毁" .. itemlink) end else origPickupContainerItem(bag, slot) end end function UseContainerItem(bag, slot) if UnitIsDeadOrGhost("player") == 1 then UIErrorsFrame:AddMessage("\n\n\n\n\n\n\n\n\n\n|CFFFF0066人物死亡 >>>>>无法使用此功能<<<<<") return end if IsAltKeyDown() then if (MerchantFrame:IsShown() or TradeFrame:IsShown() or (AuctionFrame and AuctionFrame:IsShown())) then return end if GetSpellIndex("分解") then CastSpellByName("分解") origPickupContainerItem(bag, slot) else UIErrorsFrame:AddMessage("你不会附魔!!!", 1, 0, 0, 1.0) end elseif IsShiftKeyDown() then if (MerchantFrame:IsShown() or TradeFrame:IsShown() or (AuctionFrame and AuctionFrame:IsShown())) then return end local _, _, name = string.find(GetContainerItemLink(bag, slot) or "", "%[(.+)%]") table.insert(BFdestroy.IgnoreWords, name) else origUseContainerItem(bag, slot) end end end end )
-- 原 XML 界面等效创建
local root=CreateFrame("Frame","ChannelFilterFrame")
root:SetScript("OnEvent",ChannelFilter_OnEvent)
local panel=CreateFrame("Frame","ChannelFilterOptionFrame",UIParent)
panel:SetToplevel(true)
panel:SetWidth(256) panel:SetHeight(256) panel:Hide()
local enable=CreateFrame("CheckButton","ChannelFilterEnable",panel,"ModOptionCheckButtonTemplate")
enable:SetPoint("TOPLEFT",panel,"TOPLEFT",3,0)
enable:SetScript("OnClick",ChannelFilterEnable_OnClick)
local previous
for i=1,10 do
    local name="ChannelFilterWordButton"..i
    local b=CreateFrame("Button",name,panel)
    b:SetWidth(224) b:SetHeight(16)
    if previous then b:SetPoint("TOP",previous,"BOTTOM",0,0) else b:SetPoint("TOPLEFT",enable,"TOPLEFT",3,-30) end
    local labelFrame=CreateFrame("Frame",name.."ButtonText",b)
    labelFrame:SetAllPoints(b)
    local label=labelFrame:CreateFontString(name.."ButtonTextName","BORDER","GameFontNormal")
    label:SetPoint("TOPLEFT",labelFrame,"TOPLEFT",4,0)
    label:SetText("1")
    b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight","ADD")
    b:SetScript("OnClick",function() ChannelFilterWordButton_OnClick(arg1) PlaySound("igMainMenuOptionCheckBoxOn") end)
    previous=b
end
local scroll=CreateFrame("ScrollFrame","ChannelFilterScrollFrame",panel,"FauxScrollFrameTemplate")
scroll:SetWidth(32) scroll:SetHeight(160)
scroll:SetPoint("TOPRIGHT",panel,"TOPRIGHT",-30,-30)
scroll:SetScript("OnVerticalScroll",function() FauxScrollFrame_OnVerticalScroll(16,ChannelFilterList_Update) end)
local add=CreateFrame("Button","ChannelFilterAddButton",panel,"UIPanelButtonTemplate")
add:SetWidth(75) add:SetHeight(21) add:SetPoint("BOTTOMLEFT",panel,"BOTTOMLEFT",6,38)
add:SetText(CHANNEL_FILTER_ADD_TEXT) add:SetScript("OnClick",ChannelFilterAddButton_OnClick)
local remove=CreateFrame("Button","ChannelFilterRemoveButton",panel,"UIPanelButtonTemplate")
remove:SetWidth(75) remove:SetHeight(21) remove:SetPoint("LEFT",add,"RIGHT",3,0)
remove:SetText(CHANNEL_FILTER_REMOVE_TEXT) remove:SetScript("OnClick",ChannelFilterRemoveButton_OnClick)
local reset=CreateFrame("Button","ChannelFilterResetButton",panel,"UIPanelButtonTemplate")
reset:SetWidth(75) reset:SetHeight(21) reset:SetPoint("LEFT",remove,"RIGHT",3,0)
reset:SetText(CHANNEL_FILTER_REST_TEXT) reset:SetScript("OnClick",ChannelFilterResetButton_OnClick)
local ignore=CreateFrame("CheckButton","ChannelFilterAutoIgnore",panel,"ModOptionCheckButtonTemplate")
ignore:SetPoint("TOPLEFT",add,"BOTTOMLEFT",0,-20)
ignore:SetScript("OnClick",ChannelFilterAutoIgnore_OnClick) ignore:Hide()
panel:SetScript("OnShow",ChannelFilterOptionFrame_OnShow)
panel:SetScript("OnHide",ChannelFilterOptionFrame_OnHide)
ChannelFilter_OnLoad()
end

-- 自动接受复活&灵魂医者免弹窗
do
local f1 = CreateFrame("frame") ModManagement_RegisterCheckBox( "大脸增强", "自动接受复活&灵魂医者免弹窗", nil, "自动接受复活&灵魂医者免弹窗", 1, function(arg) if arg == 1 then f1:RegisterEvent("RESURRECT_REQUEST") f1:RegisterEvent("CONFIRM_XP_LOSS") f1:RegisterEvent("GOSSIP_SHOW") else f1:UnregisterEvent("RESURRECT_REQUEST") f1:UnregisterEvent("CONFIRM_XP_LOSS") f1:UnregisterEvent("GOSSIP_SHOW") end end ) function f1:RESURRECT_REQUEST() AcceptResurrect() for i = 1, STATICPOPUP_NUMDIALOGS do local f = getglobal("StaticPopup" .. i) if f:IsShown() and f.which == "RESURRECT_NO_TIMER" then getglobal("StaticPopup" .. i .. "Button1"):Click() end end UIErrorsFrame:AddMessage("\n\n\n\n\n\n\n\n\n\n|CFF00FF66>>>>>自动接受复活<<<<<") end function f1:CONFIRM_XP_LOSS() for i = 1, STATICPOPUP_NUMDIALOGS do local f = getglobal("StaticPopup" .. i) if f:IsShown() and f.which == "XP_LOSS" then AcceptXPLoss() StaticPopup_Hide("XP_LOSS") elseif f:IsShown() and f.which == "XP_LOSS_NO_SICKNESS" then AcceptXPLoss() StaticPopup_Hide("XP_LOSS_NO_SICKNESS") end end end function f1:GOSSIP_SHOW() if GossipTitleButton1:IsVisible() and string.find(GossipTitleButton1:GetText(), "复活") then GossipTitleButton1:Click() GossipFrame:Hide() end end f1:SetScript( "OnEvent", function() if f1[event] then f1[event]() end end )
end

-- 自动接受术士召唤
do
local f1 = CreateFrame("frame") ModManagement_RegisterCheckBox("大脸增强", "自动接受术士召唤", nil, "自动接受术士召唤", 1, function(arg) if arg == 1 then f1:RegisterEvent("CONFIRM_SUMMON") else f1:UnregisterEvent("CONFIRM_SUMMON") end end) function f1:CONFIRM_SUMMON() for i = 1, STATICPOPUP_NUMDIALOGS do local f = getglobal("StaticPopup" .. i) if f:IsShown() and f.which == "CONFIRM_SUMMON" then ConfirmSummon() StaticPopup_Hide("CONFIRM_SUMMON") end end end f1:SetScript("OnEvent", function() if f1[event] then f1[event]() end end)
end

-- 自动下马
do
local function AutoDismount() AutoDismountTooltip = CreateFrame("GameTooltip", "AutoDismountTooltip", nil, "GameTooltipTemplate") AutoDismountTooltip:SetOwner(UIParent, "ANCHOR_NONE") local counter = 0 local tooltipfind1 = "又慢又稳" local tooltipfind2 = "速度提高" while GetPlayerBuff(counter) >= 0 do local index, untilCancelled = GetPlayerBuff(counter) AutoDismountTooltip:SetPlayerBuff(index) local desc = AutoDismountTooltipTextLeft2:GetText() if desc then if string.find(desc, tooltipfind1) or string.find(desc, tooltipfind2) then CancelPlayerBuff(counter) return end end counter = counter + 1 end end local f = CreateFrame("frame") f:SetScript("OnEvent", function() if event == "UI_ERROR_MESSAGE" then if string.find(arg1, "骑乘状态") or string.find(arg1, "请先下来") then UIErrorsFrame:Clear() AutoDismount() end end end) ModManagement_RegisterCheckBox("大脸增强", "自动下马", nil, "自动下马", 1, function(arg) if arg == 1 then f:RegisterEvent("UI_ERROR_MESSAGE") else f:UnregisterEvent("UI_ERROR_MESSAGE") end end)
end

-- 自动摧毁：原始背包物品提示
do
local originalSetBagItem = GameTooltip.SetBagItem
local function appendDestroyHint(bag, slot, ...)
    if bag and bag >= 0 and bag <= 4 and slot and GetContainerItemLink(bag, slot) then
        GameTooltip:AddLine("SHIFT+右键:添加到自动销毁列表", 0, 0.93, 0.93)
        GameTooltip:AddLine("ALT+左键:销毁物品", 1, 179 / 255, 71 / 255)
        GameTooltip:Show()
    end
    return unpack(arg, 1, arg.n)
end
GameTooltip.SetBagItem = function(self, bag, slot)
    return appendDestroyHint(bag, slot, originalSetBagItem(self, bag, slot))
end
end

local applyUnequip
-- 便捷穿戴
do
local pending
local frame = CreateFrame("Frame", "BigFaceEquipChoice", UIParent)
frame:SetWidth(310)
frame:SetHeight(184)
frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
frame:SetFrameStrata("DIALOG")
frame:EnableMouse(true)
frame:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",edgeFile="Interface\\DialogFrame\\UI-DialogBox-Border",tile=true,tileSize=32,edgeSize=32,insets={left=8,right=8,top=8,bottom=8}})
frame:Hide()
local title = frame:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
title:SetPoint("TOP",frame,"TOP",0,-16)
title:SetText("便捷穿戴")
local item = frame:CreateFontString(nil,"OVERLAY","GameFontNormal")
item:SetPoint("TOP",title,"BOTTOM",0,-8)
local choices = {}
local function equip(bag, slot, link, target)
    if CursorHasItem() or UnitIsDeadOrGhost("player") or UnitAffectingCombat("player") then return end
    if GetContainerItemLink(bag,slot) ~= link then return end
    PickupContainerItem(bag,slot)
    if not CursorHasItem() then return end
    PickupInventoryItem(target)
    if CursorHasItem() then PickupContainerItem(bag,slot) end
    if CursorHasItem() then ClearCursor() end
end
for i=1,2 do
    local b=CreateFrame("Button",nil,frame,"UIPanelButtonTemplate")
    b:SetWidth(132) b:SetHeight(24)
    b:SetPoint("TOP",frame,"TOP",(i==1 and -72 or 72),-110)
    local icon=CreateFrame("Button",nil,frame)
    icon:SetWidth(40) icon:SetHeight(40)
    icon:SetPoint("BOTTOM",b,"TOP",0,6)
    icon:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square","ADD")
    icon:SetScript("OnEnter",function()
        if this.slot then
            GameTooltip:SetOwner(this,"ANCHOR_RIGHT")
            GameTooltip:SetInventoryItem("player",this.slot)
            GameTooltip:Show()
        end
    end)
    icon:SetScript("OnLeave",function() GameTooltip:Hide() end)
    b:SetScript("OnClick",function()
        local p=pending
        local target=this.slot
        frame:Hide()
        if p and target then
            if p.fromUpgrade and (SpellIsTargeting() or IsAltKeyDown() or IsShiftKeyDown() or IsControlKeyDown()) then return end
            equip(p.bag,p.slot,p.link,target)
        end
    end)
    choices[i]={button=b,icon=icon}
end
local cancel=CreateFrame("Button",nil,frame,"UIPanelButtonTemplate")
cancel:SetWidth(90) cancel:SetHeight(22)
cancel:SetPoint("BOTTOM",frame,"BOTTOM",0,15)
cancel:SetText("取消")
cancel:SetScript("OnClick",function() frame:Hide() end)
frame:SetScript("OnHide",function() pending=nil GameTooltip:Hide() end)
table.insert(UISpecialFrames,"BigFaceEquipChoice")
ModManagement_RegisterCheckBox("大脸增强","便捷穿戴",nil,"EasyEquip",1,function(v)
    if v~=1 then frame:Hide() end
    if applyUnequip then applyUnequip(v) end
end)
local function chooseSlot(bag,slot,link,first,caption,fromUpgrade)
    frame:Hide()
    if not GetInventoryItemLink("player",first) then equip(bag,slot,link,first) return true end
    if not GetInventoryItemLink("player",first+1) then equip(bag,slot,link,first+1) return true end
    pending={bag=bag,slot=slot,link=link,fromUpgrade=fromUpgrade}
    item:SetText(link)
    for i=1,2 do
        local target=first+i-1
        local choice=choices[i]
        choice.button.slot=target
        choice.button:SetText("穿戴到"..caption..i)
        choice.icon.slot=target
        choice.icon:SetNormalTexture(GetInventoryItemTexture("player",target))
    end
    frame:Show()
    return true
end

function BigFace_ChooseUpgradeRingSlot(bag,slot,link)
    if CursorHasItem() or SpellIsTargeting() or UnitIsDeadOrGhost("player") or UnitAffectingCombat("player")
        or IsAltKeyDown() or IsShiftKeyDown() or IsControlKeyDown() then return end
    if GetContainerItemLink(bag,slot)~=link then return end
    return chooseSlot(bag,slot,link,11,"手指",true)
end

easyEquip=function(bag,slot)
    if BigFace_GetModVariable("大脸增强","EasyEquip")~=1 then return end
    if CursorHasItem() or UnitIsDeadOrGhost("player") or UnitAffectingCombat("player") then return end
    if visible(MerchantFrame) or visible(MailFrame) or visible(TradeFrame) or visible(AuctionFrame) or visible(BankFrame) then return end
    local link=GetContainerItemLink(bag,slot)
    if not link then return end
    local _,_,id=string.find(link,"item:(%d+)")
    if not id then return end
    local info={GetItemInfo(tonumber(id))}
    local first,caption
    for _,value in pairs(info) do
        if value=="INVTYPE_FINGER" then first=11 caption="手指" break end
        if value=="INVTYPE_TRINKET" then first=13 caption="饰品" break end
    end
    if not first then return end
    return chooseSlot(bag,slot,link,first,caption)
end
end

-- 便捷卸装
do
local slots={"HeadSlot","NeckSlot","ShoulderSlot","BackSlot","ChestSlot","ShirtSlot","TabardSlot","WristSlot","HandsSlot","WaistSlot","LegsSlot","FeetSlot","Finger0Slot","Finger1Slot","Trinket0Slot","Trinket1Slot","MainHandSlot","SecondaryHandSlot","RangedSlot"}
local buttons={}
local unloading=false
local enabled=false
local function canUnequip()
    return enabled and not CursorHasItem() and not UnitIsDeadOrGhost("player") and not UnitAffectingCombat("player")
end
local function emptySlot()
    for bag=0,4 do
        local general=bag==0
        if bag>0 then
            local link=GetInventoryItemLink("player",19+bag)
            local _,_,id=string.find(link or "","item:(%d+)")
            if id then
                local info={GetItemInfo(tonumber(id))}
                for _,v in pairs(info) do
                    if v=="Bag" or v=="容器" or v=="背包" or v=="Container" then general=true end
                end
                local name=info[1] or ""
                if string.find(name,"箭袋") or string.find(name,"弹药") or string.find(name,"灵魂") or string.find(name,"草药") or string.find(name,"附魔") then general=false end
                -- Only accept the ordinary bag subtype.
                general=general and (info[5]=="Bag" or info[5]=="背包" or info[5]=="容器")
            end
        end
        if general then
            for slot=1,GetContainerNumSlots(bag) do
                local texture, count, locked = GetContainerItemInfo(bag,slot)
                if not locked and not texture and not GetContainerItemLink(bag,slot) then return bag,slot end
            end
        end
    end
end
local function unequip(id)
    if not canUnequip() then return false end
    if not GetInventoryItemLink("player",id) then return true end
    local bag,slot=emptySlot()
    if not bag then UIErrorsFrame:AddMessage("背包空间不足",1,0,0,1) return false end
    PickupInventoryItem(id)
    if not CursorHasItem() then return false end
    -- Avoid the automatic destroy modifier hook when depositing an item.
    if IsAltKeyDown() or IsShiftKeyDown() or IsControlKeyDown() then ClearCursor() return false end
    PickupContainerItem(bag,slot)
    if CursorHasItem() then ClearCursor() return false end
    return true,bag,slot
end
local function refresh()
    for _,b in ipairs(buttons) do
        if enabled and GetInventoryItemLink("player",b.slot) then b:Show() else b:Hide() end
    end
end
for _,name in ipairs(slots) do
    local parent=getglobal("Character"..name)
    if parent then
        local b=CreateFrame("Button",nil,parent)
        b.slot=GetInventorySlotInfo(name)
        b:SetWidth(22) b:SetHeight(22)
        b:SetPoint("BOTTOMRIGHT",parent,"BOTTOMRIGHT",0,0)
        b:SetFrameLevel(parent:GetFrameLevel()+2)
        b:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIcon-ScrollDown-Up")
        b:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIcon-ScrollDown-Down")
        b:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight","ADD")
        b:SetScript("OnClick",function() if unloading then return end unequip(this.slot) refresh() end)
        b:SetScript("OnEnter",function() GameTooltip:SetOwner(this,"ANCHOR_RIGHT") GameTooltip:SetText("卸下装备") GameTooltip:Show() GameTooltip:SetWidth(GameTooltipTextLeft1:GetStringWidth()+20) end)
        b:SetScript("OnLeave",function() GameTooltip:Hide() end)
        table.insert(buttons,b)
    end
end
local all=CreateFrame("Button",nil,PaperDollFrame,"UIPanelButtonTemplate")
all:SetWidth(76) all:SetHeight(22)
all:SetPoint("TOPRIGHT",PaperDollFrame,"TOPRIGHT",-44,-37)
all:SetText("一键卸装")
local timer=CreateFrame("Frame")
timer:Hide()
local queue,index,elapsed,waiting,waitTime
local function stop()
    timer:Hide()
    waiting=nil
    unloading=false
    all:Enable()
    refresh()
end
timer:SetScript("OnUpdate",function()
    if not canUnequip() or IsAltKeyDown() or IsShiftKeyDown() or IsControlKeyDown() then stop() return end
    elapsed=elapsed+arg1
    if waiting then
        waitTime=waitTime+arg1
        local _,_,locked=GetContainerItemInfo(waiting.bag,waiting.slot)
        if not GetInventoryItemLink("player",waiting.id) and GetContainerItemLink(waiting.bag,waiting.slot)==waiting.link and not locked then
            waiting=nil
            elapsed=0
            refresh()
        elseif waitTime>3 then
            UIErrorsFrame:AddMessage("卸装未确认，已停止",1,0,0,1)
            stop()
        end
        return
    end
    if elapsed<=TOOLTIP_UPDATE_TIME then return end
    elapsed=0
    local id=queue[index]
    if not id then stop() return end
    index=index+1
    local link=GetInventoryItemLink("player",id)
    if not link then return end
    local ok,bag,slot=unequip(id)
    if not ok or not bag then stop() return end
    waiting={id=id,bag=bag,slot=slot,link=link}
    waitTime=0
end)
all:SetScript("OnClick",function()
    if timer:IsShown() or not canUnequip() or IsAltKeyDown() or IsShiftKeyDown() or IsControlKeyDown() then return end
    queue={}
    for _,name in ipairs(slots) do
        local id=GetInventorySlotInfo(name)
        if GetInventoryItemLink("player",id) then table.insert(queue,id) end
    end
    if table.getn(queue)==0 then return end
    index=1
    elapsed=0
    waiting=nil
    unloading=true
    all:Disable()
    timer:Show()
end)
local events=CreateFrame("Frame")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("UNIT_INVENTORY_CHANGED")
events:SetScript("OnEvent",function() if event=="PLAYER_ENTERING_WORLD" or arg1=="player" then refresh() end end)
applyUnequip=function(v)
    enabled=v==1
    if not enabled then stop() GameTooltip:Hide() end
    if enabled then all:Show() else all:Hide() end
    refresh()
end
applyUnequip(BigFace_GetModVariable("大脸增强","EasyEquip"))
end

-- 便捷拾取
do
BFQuickLoot = { GreenSlider = 3, BlueSlider = 3, EpicSlider = 3, ClothSlider = 3, LeatherSlider = 3, PlateSlider = 3, MailSlider = 3, ScarabBoneSlider = 3, ScarabIvorySlider = 3, ScarabClaySlider = 3, ScarabStoneSlider = 3, ScarabBronzeSlider = 3, ScarabSilverSlider = 3, ScarabGoldSlider = 3, ScarabCrystalSlider = 3, ArmorKit11Slider = 3, Coin07Slider = 3, Coin09Slider = 3, Coin10Slider = 3, Coin11Slider = 3, Coin12Slider = 3, Coin13Slider = 3, Coin14Slider = 3, Coin15Slider = 3, BijouRedSlider = 3, BijouOrangeSlider = 3, BijouYellowSlider = 3, BijouGreenSlider = 3, BijouBronzeSlider = 3, BijouBlueSlider = 3, BijouPurpleSlider = 3, BijouSilverSlider = 3, BijouGoldSlider = 3, AQAzureSlider = 3, AQLambentSlider = 3, AQAmberSlider = 3, AQJasperSlider = 3, AQObsidianSlider = 3, AQVermillionSlider = 3, AQAlabasterSlider = 3, AQOnyxSlider = 3, AQLifeSlider = 3, AQSageSlider = 3, AQStrifeSlider = 3, AQWarSlider = 3, AQRebirthSlider = 3, AQDeathSlider = 3, AQNightSlider = 3, AQSunSlider = 3, AQCrystalSlider = 3, ElementiumSlider = 3, FierySlider = 3, LavaSlider = 3, AtieshSlider = 3, touhuanSlider = 3, toushiSlider = 3, toukuiSlider = 3, jiandianSlider = 3, jianshiSlider = 3, jiankaiSlider = 3, changpaoSlider = 3, waitaoSlider = 3, xiongjiaSlider = 3, wanlunSlider = 3, wanjiaSlider = 3, huwanSlider = 3, shoutaoSlider = 3, shoujiaSlider = 3, hushouSlider = 3, yaodaiSlider = 3, shudaiSlider = 3, huyaoSlider = 3, hutuiSlider = 3, tuijiaSlider = 3, tuikaiSlider = 3, bianxieSlider = 3, changxueSlider = 3, maxueSlider = 3, shuanghuoSlider = 3, jiushuSlider = 3, xinyangSlider = 3, gulianSlider = 3, wuweiSlider = 3, mengyouzheSlider = 3, suidizheSlider = 3, dixueSlider = 3, wenyiSlider = 3, aonitouSlider = 3, jijianSlider = 3, lianSlider = 3, tiedingSlider = 3, zhiyanSlider = 3, huoyanSlider = 3, naifaSlider = 3, kongqiSlider = 3, dadiSlider = 3, shengmingSlider = 3, silingSlider = 3, shuizhiSlider = 3, huozhiSlider = 3, hahubiSlider = 3, hahuwanSlider = 3, zhizhuSlider = 3, pijianSlider = 3, hayaodaiSlider = 3, hashudaiSlider = 3, zhidunSlider = 3, taosuoSlider = 3, huizhangSlider = 3, zhixinSlider = 3, jianciSlider = 3, zhuangshiSlider = 3, diwangSlider = 3, junyongSlider = 3, jianglingSlider = 3, dianliSlider = 3, wubatouSlider = 3, huijiSlider = 3, wuqiSlider = 3, tongyuSlider = 3, minglingSlider = 3, nilasiSlider = 3, luoerSlider = 3, aoluoSlider = 3, shachongSlider = 3, waiqiaoSlider = 3, jiaqiaoSlider = 3, kesuenSlider = 3, sujiadeSlider = 3, fengheSlider = 3 } function OptionSlider_OnChange(arg1, value) BFQuickLoot[arg1] = value end tinsert(UISpecialFrames, "QuickLootMainFrame") local function LootType(id, quality, type) rollreturn = function() local txt = "" if type == 0 then txt = "放弃" elseif type == 1 then txt = "需求" elseif type == 2 then txt = "贪婪" end return txt end RollOnLoot(id, type) local _, _, _, hex = GetItemQualityColor(quality) UIErrorsFrame:AddMessage("提示:" .. hex .. rollreturn() .. "|CFFFFFFFF Roll " .. GetLootRollItemLink(id)) DEFAULT_CHAT_FRAME:AddMessage("提示:" .. hex .. rollreturn() .. "|CFFFFFFFF Roll " .. GetLootRollItemLink(id)) end local function QuickLoot(id) local NameList = { "精致品质", "稀有品质", "史诗品质", "布衣碎片", "皮甲碎片", "板甲碎片", "锁甲碎片", "白骨甲虫", "象牙甲虫", "陶土甲虫", "岩石甲虫", "青铜甲虫", "银质甲虫", "黄金甲虫", "水晶甲虫", "祖利安硬币", "古拉巴什硬币", "哈卡莱硬币", "拉扎什硬币", "血顶硬币", "碎颅硬币", "邪枝硬币", "枯木硬币", "沙怒硬币", "红色哈卡莱宝石", "橙色哈卡莱宝石", "黄色哈卡莱宝石", "绿色哈卡莱宝石", "青铜哈卡莱宝石", "蓝色哈卡莱宝石", "紫色哈卡莱宝石", "银色哈卡莱宝石", "金色哈卡莱宝石", "碧蓝雕像", "柔光雕像", "琥珀雕像", "翠玉雕像", "黑曜石雕像", "朱红雕像", "雪白雕像", "玛瑙雕像", "生命塑像", "先知塑像", "征战塑像", "战争塑像", "复生塑像", "死亡塑像", "夜晚塑像", "太阳塑像", "共鸣水晶", "源质矿石", "炽热之核", "熔岩之核", "埃提耶什的碎片", "被玷污的头环", "被玷污的头饰", "被玷污的头盔", "被玷污的肩垫", "被玷污的肩饰", "被玷污的肩铠", "被玷污的长袍", "被玷污的外套", "被玷污的胸甲", "被玷污的腕轮", "被玷污的腕甲", "被玷污的护腕", "被玷污的手套", "被玷污的手甲", "被玷污的护手", "被玷污的腰带", "被玷污的束带", "被玷污的护腰", "被玷污的护腿", "被玷污的腿甲", "被玷污的腿铠", "被玷污的便鞋", "被玷污的长靴", "被玷污的马靴", "霜火之戒", "救赎之戒", "信仰之戒", "骨镰之戒", "无畏之戒", "梦游者之戒", "碎地者之戒", "地穴追猎者指环", "瘟疫之心指环", "奥尼克希亚的头颅", "成年黑龙的肌腱", "逐风者禁锢之颅", "萨弗隆铁锭", "萨弗拉斯之眼", "火焰之王的精华", "奈法利安的头颅", "空气精华", "大地精华", "生命精华", "死灵精华", "水之精华", "火之精华", "原始哈卡莱护臂", "原始哈卡莱护腕", "原始哈卡莱直柱", "原始哈卡莱披肩", "原始哈卡莱腰带", "原始哈卡莱束带", "原始哈卡莱之盾", "原始哈卡莱套索", "原始哈卡莱徽章", "哈卡之心", "其拉尖刺刀柄", "其拉装饰刀柄", "其拉帝王披风", "其拉军用披风", "其拉将领戒指", "其拉典礼戒指", "无疤者奥斯里安的头颅", "其拉帝王徽记", "其拉帝王武器", "其拉统御腕轮", "其拉命令腕轮", "维克尼拉斯的头饰", "维克洛尔的王冠", "奥罗的外皮", "巨型沙虫的皮", "上古之神的外鞘", "上古之神的甲壳", "克苏恩之眼", "克尔苏加德的护符匣", "磨损的憎恶缝合线" } local ConfigList = { BFQuickLoot.GreenSlider, BFQuickLoot.BlueSlider, BFQuickLoot.EpicSlider, BFQuickLoot.ClothSlider, BFQuickLoot.LeatherSlider, BFQuickLoot.PlateSlider, BFQuickLoot.MailSlider, BFQuickLoot.ScarabBoneSlider, BFQuickLoot.ScarabIvorySlider, BFQuickLoot.ScarabClaySlider, BFQuickLoot.ScarabStoneSlider, BFQuickLoot.ScarabBronzeSlider, BFQuickLoot.ScarabSilverSlider, BFQuickLoot.ScarabGoldSlider, BFQuickLoot.ScarabCrystalSlider, BFQuickLoot.ArmorKit11Slider, BFQuickLoot.Coin07Slider, BFQuickLoot.Coin09Slider, BFQuickLoot.Coin10Slider, BFQuickLoot.Coin11Slider, BFQuickLoot.Coin12Slider, BFQuickLoot.Coin13Slider, BFQuickLoot.Coin14Slider, BFQuickLoot.Coin15Slider, BFQuickLoot.BijouRedSlider, BFQuickLoot.BijouOrangeSlider, BFQuickLoot.BijouYellowSlider, BFQuickLoot.BijouGreenSlider, BFQuickLoot.BijouBronzeSlider, BFQuickLoot.BijouBlueSlider, BFQuickLoot.BijouPurpleSlider, BFQuickLoot.BijouSilverSlider, BFQuickLoot.BijouGoldSlider, BFQuickLoot.AQAzureSlider, BFQuickLoot.AQLambentSlider, BFQuickLoot.AQAmberSlider, BFQuickLoot.AQJasperSlider, BFQuickLoot.AQObsidianSlider, BFQuickLoot.AQVermillionSlider, BFQuickLoot.AQAlabasterSlider, BFQuickLoot.AQOnyxSlider, BFQuickLoot.AQLifeSlider, BFQuickLoot.AQSageSlider, BFQuickLoot.AQStrifeSlider, BFQuickLoot.AQWarSlider, BFQuickLoot.AQRebirthSlider, BFQuickLoot.AQDeathSlider, BFQuickLoot.AQNightSlider, BFQuickLoot.AQSunSlider, BFQuickLoot.AQCrystalSlider, BFQuickLoot.ElementiumSlider, BFQuickLoot.FierySlider, BFQuickLoot.LavaSlider, BFQuickLoot.AtieshSlider, BFQuickLoot.touhuanSlider, BFQuickLoot.toushiSlider, BFQuickLoot.toukuiSlider, BFQuickLoot.jiandianSlider, BFQuickLoot.jianshiSlider, BFQuickLoot.jiankaiSlider, BFQuickLoot.changpaoSlider, BFQuickLoot.waitaoSlider, BFQuickLoot.xiongjiaSlider, BFQuickLoot.wanlunSlider, BFQuickLoot.wanjiaSlider, BFQuickLoot.huwanSlider, BFQuickLoot.shoutaoSlider, BFQuickLoot.shoujiaSlider, BFQuickLoot.hushouSlider, BFQuickLoot.yaodaiSlider, BFQuickLoot.shudaiSlider, BFQuickLoot.huyaoSlider, BFQuickLoot.hutuiSlider, BFQuickLoot.tuijiaSlider, BFQuickLoot.tuikaiSlider, BFQuickLoot.bianxieSlider, BFQuickLoot.changxueSlider, BFQuickLoot.maxueSlider, BFQuickLoot.shuanghuoSlider, BFQuickLoot.jiushuSlider, BFQuickLoot.xinyangSlider, BFQuickLoot.gulianSlider, BFQuickLoot.wuweiSlider, BFQuickLoot.mengyouzheSlider, BFQuickLoot.suidizheSlider, BFQuickLoot.dixueSlider, BFQuickLoot.wenyiSlider, BFQuickLoot.aonitouSlider, BFQuickLoot.jijianSlider, BFQuickLoot.lianSlider, BFQuickLoot.tiedingSlider, BFQuickLoot.zhiyanSlider, BFQuickLoot.huoyanSlider, BFQuickLoot.naifaSlider, BFQuickLoot.kongqiSlider, BFQuickLoot.dadiSlider, BFQuickLoot.shengmingSlider, BFQuickLoot.silingSlider, BFQuickLoot.shuizhiSlider, BFQuickLoot.huozhiSlider, BFQuickLoot.hahubiSlider, BFQuickLoot.hahuwanSlider, BFQuickLoot.zhizhuSlider, BFQuickLoot.pijianSlider, BFQuickLoot.hayaodaiSlider, BFQuickLoot.hashudaiSlider, BFQuickLoot.zhidunSlider, BFQuickLoot.taosuoSlider, BFQuickLoot.huizhangSlider, BFQuickLoot.zhixinSlider, BFQuickLoot.jianciSlider, BFQuickLoot.zhuangshiSlider, BFQuickLoot.diwangSlider, BFQuickLoot.junyongSlider, BFQuickLoot.jianglingSlider, BFQuickLoot.dianliSlider, BFQuickLoot.wubatouSlider, BFQuickLoot.huijiSlider, BFQuickLoot.wuqiSlider, BFQuickLoot.tongyuSlider, BFQuickLoot.minglingSlider, BFQuickLoot.nilasiSlider, BFQuickLoot.luoerSlider, BFQuickLoot.aoluoSlider, BFQuickLoot.shachongSlider, BFQuickLoot.waiqiaoSlider, BFQuickLoot.jiaqiaoSlider, BFQuickLoot.kesuenSlider, BFQuickLoot.sujiadeSlider, BFQuickLoot.fengheSlider } local _, name, _, quality, bindOnPickUp = GetLootRollItemInfo(id) for i = 1, getn(NameList), 1 do if name == NameList[i] and ConfigList[i] < 3 then DEFAULT_CHAT_FRAME:AddMessage(i) LootType(arg1, quality, ConfigList[i]) break elseif i == getn(NameList) then if quality == 2 and BFQuickLoot.GreenSlider < 3 and not bindOnPickUp then LootType(arg1, quality, BFQuickLoot.GreenSlider) elseif quality == 3 and BFQuickLoot.BlueSlider < 3 and not bindOnPickUp then LootType(arg1, quality, BFQuickLoot.BlueSlider) elseif quality == 4 and BFQuickLoot.EpicSlider < 3 and not bindOnPickUp then LootType(arg1, quality, BFQuickLoot.EpicSlider) end end end end local startloot = CreateFrame("frame") startloot:RegisterEvent("START_LOOT_ROLL") startloot:SetScript( "OnEvent", function() if event == "START_LOOT_ROLL" then QuickLoot(arg1) end end )
-- 原 XML 界面等效转换
do
local f=CreateFrame("Frame","QuickLootMainFrame",getglobal("UIParent"))
f:Hide()
f:SetToplevel(true)
f:SetMovable(true)
f:EnableMouse(true)
f:SetClampedToScreen(true)
f:SetWidth(600) f:SetHeight(300)
f:SetPoint("CENTER",UIParent,"CENTER",0,0)
f:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",edgeFile="Interface\\DialogFrame\\UI-DialogBox-Border",tile=true,tileSize=32,edgeSize=32,insets={left=11,right=12,top=12,bottom=11}})
do
local r=f:CreateTexture("QuickLootMainFrameHeader","ARTWORK")
r:SetTexture("Interface\\DialogFrame\\UI-DialogBox-Header")
r:SetWidth(200) r:SetHeight(64)
r:SetPoint("TOP",getglobal("QuickLootMainFrame"),"TOP",0,12)
end
do
local r=f:CreateFontString(nil,"ARTWORK","GameFontNormal")
r:SetText("便捷拾取")
r:SetPoint("TOP",getglobal("QuickLootMainFrameHeader"),"TOP",0,-12)
end
do
local r=f:CreateFontString("QuickLootMainFrameCopyrights","ARTWORK","GameFontNormalSmall")
r:SetText("作者:家雀 QQ:183855152")
r:SetPoint("BOTTOMLEFT",getglobal("QuickLootMainFrame"),"BOTTOMLEFT",28,20)
r:SetTextColor(1,0.75,0,0.4)
end
do
local r=f:CreateFontString("QuickLootMainFrameAddonName","ARTWORK","GameFontNormalSmall")
r:SetPoint("BOTTOMLEFT",getglobal("QuickLootMainFrameCopyrights"),"BOTTOMLEFT",0,12)
r:SetTextColor(1,0.75,0,0.4)
end
do
local f=CreateFrame("Button","GeneralTab",getglobal("QuickLootMainFrame"),"UIPanelButtonGrayTemplate")
f:SetWidth(60) f:SetHeight(30)
f:SetPoint("TOPLEFT",getglobal("QuickLootMainFrame"),"TOPLEFT",20,-30)
f:SetText("常用")
f:SetScript("OnClick",function()
this:GetParent():SetWidth(1160)
						this:GetParent():SetHeight(380)
						GeneralTab:LockHighlight()
						GeneralPanel:Show()
						General2Panel:Show()
						General3Panel:Show()
						zugeTab:UnlockHighlight()
						CoinPanel:Hide()
						BijouPanel:Hide()
						zugePanel:Hide()
						AQLTab:UnlockHighlight()
						jiachongPanel:Hide()
						diaoxiangPanel:Hide()
						suxiangPanel:Hide()
						feixuPanel:Hide()
						shendianPanel:Hide()
						NAXXTab:UnlockHighlight()
						NAXX1Panel:Hide()
						NAXX2Panel:Hide()
						NAXX3Panel:Hide()
end)
end
do
local f=CreateFrame("Button","zugeTab",getglobal("QuickLootMainFrame"),"UIPanelButtonGrayTemplate")
f:SetWidth(100) f:SetHeight(30)
f:SetPoint("LEFT",getglobal("GeneralTab"),"RIGHT",10,0)
f:SetText("祖尔格拉布")
f:SetScript("OnClick",function()
this:GetParent():SetWidth(1160)
						this:GetParent():SetHeight(500)
						GeneralTab:UnlockHighlight()
						GeneralPanel:Hide()
						General2Panel:Hide()
						General3Panel:Hide()
						zugeTab:LockHighlight()
						CoinPanel:Show()
						BijouPanel:Show()
						zugePanel:Show()
						AQLTab:UnlockHighlight()
						jiachongPanel:Hide()
						diaoxiangPanel:Hide()
						suxiangPanel:Hide()
						feixuPanel:Hide()
						shendianPanel:Hide()
						NAXXTab:UnlockHighlight()
						NAXX1Panel:Hide()
						NAXX2Panel:Hide()
						NAXX3Panel:Hide()
end)
end
do
local f=CreateFrame("Button","AQLTab",getglobal("QuickLootMainFrame"),"UIPanelButtonGrayTemplate")
f:SetWidth(80) f:SetHeight(30)
f:SetPoint("LEFT",getglobal("zugeTab"),"RIGHT",10,0)
f:SetText("安其拉")
f:SetScript("OnClick",function()
this:GetParent():SetWidth(1160)
						this:GetParent():SetHeight(700)
						GeneralTab:UnlockHighlight()
						GeneralPanel:Hide()
						General2Panel:Hide()
						General3Panel:Hide()
						zugeTab:UnlockHighlight()
						CoinPanel:Hide()
						BijouPanel:Hide()
						zugePanel:Hide()
						AQLTab:LockHighlight()
						jiachongPanel:Show()
						diaoxiangPanel:Show()
						suxiangPanel:Show()
						feixuPanel:Show()
						shendianPanel:Show()
						NAXXTab:UnlockHighlight()
						NAXX1Panel:Hide()
						NAXX2Panel:Hide()
						NAXX3Panel:Hide()
end)
end
do
local f=CreateFrame("Button","NAXXTab",getglobal("QuickLootMainFrame"),"UIPanelButtonGrayTemplate")
f:SetWidth(100) f:SetHeight(30)
f:SetPoint("LEFT",getglobal("AQLTab"),"RIGHT",10,0)
f:SetText("纳克萨玛斯")
f:SetScript("OnClick",function()
this:GetParent():SetWidth(1160)
						this:GetParent():SetHeight(600)
						GeneralTab:UnlockHighlight()
						GeneralPanel:Hide()
						General2Panel:Hide()
						General3Panel:Hide()
						zugeTab:UnlockHighlight()
						CoinPanel:Hide()
						BijouPanel:Hide()
						zugePanel:Hide()
						AQLTab:UnlockHighlight()
						jiachongPanel:Hide()
						diaoxiangPanel:Hide()
						suxiangPanel:Hide()
						feixuPanel:Hide()
						shendianPanel:Hide()
						NAXXTab:LockHighlight()
						NAXX1Panel:Show()
						NAXX2Panel:Show()
						NAXX3Panel:Show()
end)
end
do
local f=CreateFrame("Frame","GeneralPanel",getglobal("QuickLootMainFrame"),"OptionFrameBoxTemplate")
f:SetWidth(560) f:SetHeight(80)
f:SetPoint("TOPLEFT",getglobal("GeneralTab"),"BOTTOMLEFT",0,0)
do
local f=CreateFrame("Slider","GreenSlider",getglobal("GeneralPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOPLEFT",getglobal("GeneralPanel"),"TOPLEFT",20,-30)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("|CFF00FF66精致品质")
								this:SetValue(BFQuickLoot.GreenSlider)
end)
end
do
local f=CreateFrame("Slider","BlueSlider",getglobal("GeneralPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("GreenSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("|CFF3366FF稀有品质")
								this:SetValue(BFQuickLoot.BlueSlider)
end)
end
do
local f=CreateFrame("Slider","EpicSlider",getglobal("GeneralPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("BlueSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("|CFF9933FF史诗品质")
								this:SetValue(BFQuickLoot.EpicSlider)
end)
end
do local savedThis=this; this=f
this:SetBackdropBorderColor(0.4, 0.4, 0.4)
						this:SetBackdropColor(0.1, 0.1, 0.1, 0.7)
this=savedThis end
end
do
local f=CreateFrame("Frame","General2Panel",getglobal("QuickLootMainFrame"),"OptionFrameBoxTemplate")
f:SetWidth(560) f:SetHeight(280)
f:SetPoint("TOPLEFT",getglobal("GeneralPanel"),"TOPRIGHT",0,0)
do
local f=CreateFrame("Slider","ElementiumSlider",getglobal("General2Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOPLEFT",getglobal("General2Panel"),"TOPLEFT",20,-30)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("源质矿石")
								this:SetValue(BFQuickLoot.ElementiumSlider)
end)
end
do
local f=CreateFrame("Slider","FierySlider",getglobal("General2Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("ElementiumSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("炽热之核")
								this:SetValue(BFQuickLoot.FierySlider)
end)
end
do
local f=CreateFrame("Slider","LavaSlider",getglobal("General2Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("FierySlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("熔岩之核")
								this:SetValue(BFQuickLoot.LavaSlider)
end)
end
do
local f=CreateFrame("Slider","kongqiSlider",getglobal("General2Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOP",getglobal("ElementiumSlider"),"BOTTOM",0,-40)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("空气精华")
								this:SetValue(BFQuickLoot.kongqiSlider)
end)
end
do
local f=CreateFrame("Slider","dadiSlider",getglobal("General2Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("kongqiSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("大地精华")
								this:SetValue(BFQuickLoot.dadiSlider)
end)
end
do
local f=CreateFrame("Slider","shengmingSlider",getglobal("General2Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("dadiSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("生命精华")
								this:SetValue(BFQuickLoot.shengmingSlider)
end)
end
do
local f=CreateFrame("Slider","silingSlider",getglobal("General2Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOP",getglobal("kongqiSlider"),"BOTTOM",0,-40)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("死灵精华")
								this:SetValue(BFQuickLoot.silingSlider)
end)
end
do
local f=CreateFrame("Slider","shuizhiSlider",getglobal("General2Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("silingSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("水之精华")
								this:SetValue(BFQuickLoot.shuizhiSlider)
end)
end
do
local f=CreateFrame("Slider","huozhiSlider",getglobal("General2Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("shuizhiSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("火之精华")
								this:SetValue(BFQuickLoot.huozhiSlider)
end)
end
do
local f=CreateFrame("Slider","fengheSlider",getglobal("General2Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOP",getglobal("silingSlider"),"BOTTOM",0,-40)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("磨损的憎恶缝合线")
								this:SetValue(BFQuickLoot.fengheSlider)
end)
end
do local savedThis=this; this=f
this:SetBackdropBorderColor(0.4, 0.4, 0.4)
						this:SetBackdropColor(0.1, 0.1, 0.1, 0.7)
this=savedThis end
end
do
local f=CreateFrame("Frame","General3Panel",getglobal("QuickLootMainFrame"),"OptionFrameBoxTemplate")
f:SetWidth(560) f:SetHeight(200)
f:SetPoint("TOP",getglobal("GeneralPanel"),"BOTTOM",0,0)
do
local f=CreateFrame("Slider","aonitouSlider",getglobal("General3Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOPLEFT",getglobal("General3Panel"),"TOPLEFT",20,-30)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("奥尼克希亚的头颅")
								this:SetValue(BFQuickLoot.aonitouSlider)
end)
end
do
local f=CreateFrame("Slider","jijianSlider",getglobal("General3Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("aonitouSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("成年黑龙的肌腱")
								this:SetValue(BFQuickLoot.jijianSlider)
end)
end
do
local f=CreateFrame("Slider","lianSlider",getglobal("General3Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("jijianSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("逐风者禁锢之颅")
								this:SetValue(BFQuickLoot.lianSlider)
end)
end
do
local f=CreateFrame("Slider","tiedingSlider",getglobal("General3Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOP",getglobal("aonitouSlider"),"BOTTOM",0,-40)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("萨弗隆铁锭")
								this:SetValue(BFQuickLoot.tiedingSlider)
end)
end
do
local f=CreateFrame("Slider","zhiyanSlider",getglobal("General3Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("tiedingSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("萨弗拉斯之眼")
								this:SetValue(BFQuickLoot.zhiyanSlider)
end)
end
do
local f=CreateFrame("Slider","huoyanSlider",getglobal("General3Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("zhiyanSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("火焰之王的精华")
								this:SetValue(BFQuickLoot.huoyanSlider)
end)
end
do
local f=CreateFrame("Slider","naifaSlider",getglobal("General3Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOP",getglobal("tiedingSlider"),"BOTTOM",0,-40)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("奈法利安的头颅")
								this:SetValue(BFQuickLoot.naifaSlider)
end)
end
do local savedThis=this; this=f
this:SetBackdropBorderColor(0.4, 0.4, 0.4)
						this:SetBackdropColor(0.1, 0.1, 0.1, 0.7)
this=savedThis end
end
do
local f=CreateFrame("Frame","CoinPanel",getglobal("QuickLootMainFrame"),"OptionFrameBoxTemplate")
f:SetWidth(560) f:SetHeight(200)
f:SetPoint("TOPLEFT",getglobal("GeneralTab"),"BOTTOMLEFT",0,0)
do
local f=CreateFrame("Slider","ArmorKit11Slider",getglobal("CoinPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOPLEFT",getglobal("CoinPanel"),"TOPLEFT",20,-30)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("祖利安硬币")
								this:SetValue(BFQuickLoot.ArmorKit11Slider)
end)
end
do
local f=CreateFrame("Slider","Coin10Slider",getglobal("CoinPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("ArmorKit11Slider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("拉扎什硬币")
								this:SetValue(BFQuickLoot.Coin10Slider)
end)
end
do
local f=CreateFrame("Slider","Coin09Slider",getglobal("CoinPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("Coin10Slider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("哈卡莱硬币")
								this:SetValue(BFQuickLoot.Coin09Slider)
end)
end
do
local f=CreateFrame("Slider","Coin07Slider",getglobal("CoinPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOP",getglobal("ArmorKit11Slider"),"BOTTOM",0,-40)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("古拉巴什硬币")
								this:SetValue(BFQuickLoot.Coin07Slider)
end)
end
do
local f=CreateFrame("Slider","Coin13Slider",getglobal("CoinPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("Coin07Slider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("邪枝硬币")
								this:SetValue(BFQuickLoot.Coin13Slider)
end)
end
do
local f=CreateFrame("Slider","Coin14Slider",getglobal("CoinPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("Coin13Slider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("枯木硬币")
								this:SetValue(BFQuickLoot.Coin14Slider)
end)
end
do
local f=CreateFrame("Slider","Coin15Slider",getglobal("CoinPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOP",getglobal("Coin07Slider"),"BOTTOM",0,-40)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("沙怒硬币")
								this:SetValue(BFQuickLoot.Coin15Slider)
end)
end
do
local f=CreateFrame("Slider","Coin12Slider",getglobal("CoinPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("Coin15Slider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("碎颅硬币")
								this:SetValue(BFQuickLoot.Coin12Slider)
end)
end
do
local f=CreateFrame("Slider","Coin11Slider",getglobal("CoinPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("Coin12Slider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("血顶硬币")
								this:SetValue(BFQuickLoot.Coin11Slider)
end)
end
do local savedThis=this; this=f
this:SetBackdropBorderColor(0.4, 0.4, 0.4)
						this:SetBackdropColor(0.1, 0.1, 0.1, 0.7)
this=savedThis end
end
do
local f=CreateFrame("Frame","BijouPanel",getglobal("QuickLootMainFrame"),"OptionFrameBoxTemplate")
f:SetWidth(560) f:SetHeight(200)
f:SetPoint("TOP",getglobal("CoinPanel"),"BOTTOM",0,0)
do
local f=CreateFrame("Slider","BijouRedSlider",getglobal("BijouPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOPLEFT",getglobal("BijouPanel"),"TOPLEFT",20,-30)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("红色哈卡莱宝石")
								this:SetValue(BFQuickLoot.BijouRedSlider)
end)
end
do
local f=CreateFrame("Slider","BijouOrangeSlider",getglobal("BijouPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("BijouRedSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("橙色哈卡莱宝石")
								this:SetValue(BFQuickLoot.BijouOrangeSlider)
end)
end
do
local f=CreateFrame("Slider","BijouYellowSlider",getglobal("BijouPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("BijouOrangeSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("黄色哈卡莱宝石")
								this:SetValue(BFQuickLoot.BijouYellowSlider)
end)
end
do
local f=CreateFrame("Slider","BijouGreenSlider",getglobal("BijouPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOP",getglobal("BijouRedSlider"),"BOTTOM",0,-40)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("绿色哈卡莱宝石")
								this:SetValue(BFQuickLoot.BijouGreenSlider)
end)
end
do
local f=CreateFrame("Slider","BijouBronzeSlider",getglobal("BijouPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("BijouGreenSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("青铜哈卡莱宝石")
								this:SetValue(BFQuickLoot.BijouBronzeSlider)
end)
end
do
local f=CreateFrame("Slider","BijouBlueSlider",getglobal("BijouPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("BijouBronzeSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("蓝色哈卡莱宝石")
								this:SetValue(BFQuickLoot.BijouBlueSlider)
end)
end
do
local f=CreateFrame("Slider","BijouPurpleSlider",getglobal("BijouPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOP",getglobal("BijouGreenSlider"),"BOTTOM",0,-40)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("紫色哈卡莱宝石")
								this:SetValue(BFQuickLoot.BijouPurpleSlider)
end)
end
do
local f=CreateFrame("Slider","BijouSilverSlider",getglobal("BijouPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("BijouPurpleSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("银色哈卡莱宝石")
								this:SetValue(BFQuickLoot.BijouSilverSlider)
end)
end
do
local f=CreateFrame("Slider","BijouGoldSlider",getglobal("BijouPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("BijouSilverSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("金色哈卡莱宝石")
								this:SetValue(BFQuickLoot.BijouGoldSlider)
end)
end
do local savedThis=this; this=f
this:SetBackdropBorderColor(0.4, 0.4, 0.4)
						this:SetBackdropColor(0.1, 0.1, 0.1, 0.7)
this=savedThis end
end
do
local f=CreateFrame("Frame","zugePanel",getglobal("QuickLootMainFrame"),"OptionFrameBoxTemplate")
f:SetWidth(560) f:SetHeight(400)
f:SetPoint("TOPLEFT",getglobal("CoinPanel"),"TOPRIGHT",0,0)
do
local f=CreateFrame("Slider","hahubiSlider",getglobal("zugePanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOPLEFT",getglobal("zugePanel"),"TOPLEFT",20,-30)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("原始哈卡莱护臂")
								this:SetValue(BFQuickLoot.hahubiSlider)
end)
end
do
local f=CreateFrame("Slider","hahuwanSlider",getglobal("zugePanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("hahubiSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("原始哈卡莱护腕")
								this:SetValue(BFQuickLoot.hahuwanSlider)
end)
end
do
local f=CreateFrame("Slider","zhizhuSlider",getglobal("zugePanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("hahuwanSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("原始哈卡莱直柱")
								this:SetValue(BFQuickLoot.zhizhuSlider)
end)
end
do
local f=CreateFrame("Slider","pijianSlider",getglobal("zugePanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOP",getglobal("hahubiSlider"),"BOTTOM",0,-40)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("原始哈卡莱披肩")
								this:SetValue(BFQuickLoot.pijianSlider)
end)
end
do
local f=CreateFrame("Slider","hayaodaiSlider",getglobal("zugePanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("pijianSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("原始哈卡莱腰带")
								this:SetValue(BFQuickLoot.hayaodaiSlider)
end)
end
do
local f=CreateFrame("Slider","hashudaiSlider",getglobal("zugePanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("hayaodaiSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("原始哈卡莱束带")
								this:SetValue(BFQuickLoot.hashudaiSlider)
end)
end
do
local f=CreateFrame("Slider","zhidunSlider",getglobal("zugePanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOP",getglobal("pijianSlider"),"BOTTOM",0,-40)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("原始哈卡莱之盾")
								this:SetValue(BFQuickLoot.zhidunSlider)
end)
end
do
local f=CreateFrame("Slider","taosuoSlider",getglobal("zugePanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("zhidunSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("原始哈卡莱套索")
								this:SetValue(BFQuickLoot.taosuoSlider)
end)
end
do
local f=CreateFrame("Slider","huizhangSlider",getglobal("zugePanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("taosuoSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("原始哈卡莱徽章")
								this:SetValue(BFQuickLoot.huizhangSlider)
end)
end
do
local f=CreateFrame("Slider","zhixinSlider",getglobal("zugePanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOP",getglobal("zhidunSlider"),"BOTTOM",0,-40)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("哈卡之心")
								this:SetValue(BFQuickLoot.zhixinSlider)
end)
end
do local savedThis=this; this=f
this:SetBackdropBorderColor(0.4, 0.4, 0.4)
						this:SetBackdropColor(0.1, 0.1, 0.1, 0.7)
this=savedThis end
end
do
local f=CreateFrame("Frame","jiachongPanel",getglobal("QuickLootMainFrame"),"OptionFrameBoxTemplate")
f:SetWidth(560) f:SetHeight(200)
f:SetPoint("TOPLEFT",getglobal("GeneralTab"),"BOTTOMLEFT",0,0)
do
local f=CreateFrame("Slider","ScarabBoneSlider",getglobal("jiachongPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOPLEFT",getglobal("jiachongPanel"),"TOPLEFT",20,-30)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("白骨甲虫")
								this:SetValue(BFQuickLoot.ScarabBoneSlider)
end)
end
do
local f=CreateFrame("Slider","ScarabIvorySlider",getglobal("jiachongPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("ScarabBoneSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("象牙甲虫")
								this:SetValue(BFQuickLoot.ScarabIvorySlider)
end)
end
do
local f=CreateFrame("Slider","ScarabClaySlider",getglobal("jiachongPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("ScarabIvorySlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("陶土甲虫")
								this:SetValue(BFQuickLoot.ScarabClaySlider)
end)
end
do
local f=CreateFrame("Slider","ScarabStoneSlider",getglobal("jiachongPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOP",getglobal("ScarabBoneSlider"),"BOTTOM",0,-40)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("岩石甲虫")
								this:SetValue(BFQuickLoot.ScarabStoneSlider)
end)
end
do
local f=CreateFrame("Slider","ScarabBronzeSlider",getglobal("jiachongPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("ScarabStoneSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("青铜甲虫")
								this:SetValue(BFQuickLoot.ScarabBronzeSlider)
end)
end
do
local f=CreateFrame("Slider","ScarabSilverSlider",getglobal("jiachongPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("ScarabBronzeSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("银质甲虫")
								this:SetValue(BFQuickLoot.ScarabSilverSlider)
end)
end
do
local f=CreateFrame("Slider","ScarabGoldSlider",getglobal("jiachongPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOP",getglobal("ScarabStoneSlider"),"BOTTOM",0,-40)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("黄金甲虫")
								this:SetValue(BFQuickLoot.ScarabGoldSlider)
end)
end
do
local f=CreateFrame("Slider","ScarabCrystalSlider",getglobal("jiachongPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("ScarabGoldSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("水晶甲虫")
								this:SetValue(BFQuickLoot.ScarabCrystalSlider)
end)
end
do local savedThis=this; this=f
this:SetBackdropBorderColor(0.4, 0.4, 0.4)
						this:SetBackdropColor(0.1, 0.1, 0.1, 0.7)
this=savedThis end
end
do
local f=CreateFrame("Frame","diaoxiangPanel",getglobal("QuickLootMainFrame"),"OptionFrameBoxTemplate")
f:SetWidth(560) f:SetHeight(200)
f:SetPoint("TOP",getglobal("jiachongPanel"),"BOTTOM",0,0)
do
local f=CreateFrame("Slider","AQAzureSlider",getglobal("diaoxiangPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOPLEFT",getglobal("diaoxiangPanel"),"TOPLEFT",20,-30)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("碧蓝雕像")
								this:SetValue(BFQuickLoot.AQAzureSlider)
end)
end
do
local f=CreateFrame("Slider","AQLambentSlider",getglobal("diaoxiangPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("AQAzureSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("柔光雕像")
								this:SetValue(BFQuickLoot.AQLambentSlider)
end)
end
do
local f=CreateFrame("Slider","AQAmberSlider",getglobal("diaoxiangPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("AQLambentSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("琥珀雕像")
								this:SetValue(BFQuickLoot.AQAmberSlider)
end)
end
do
local f=CreateFrame("Slider","AQJasperSlider",getglobal("diaoxiangPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOP",getglobal("AQAzureSlider"),"BOTTOM",0,-40)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("翠玉雕像")
								this:SetValue(BFQuickLoot.AQJasperSlider)
end)
end
do
local f=CreateFrame("Slider","AQObsidianSlider",getglobal("diaoxiangPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("AQJasperSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("黑曜石雕像")
								this:SetValue(BFQuickLoot.AQObsidianSlider)
end)
end
do
local f=CreateFrame("Slider","AQVermillionSlider",getglobal("diaoxiangPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("AQObsidianSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("朱红雕像")
								this:SetValue(BFQuickLoot.AQVermillionSlider)
end)
end
do
local f=CreateFrame("Slider","AQAlabasterSlider",getglobal("diaoxiangPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOP",getglobal("AQJasperSlider"),"BOTTOM",0,-40)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("雪白雕像")
								this:SetValue(BFQuickLoot.AQAlabasterSlider)
end)
end
do
local f=CreateFrame("Slider","AQOnyxSlider",getglobal("diaoxiangPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("AQAlabasterSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("玛瑙雕像")
								this:SetValue(BFQuickLoot.AQOnyxSlider)
end)
end
do local savedThis=this; this=f
this:SetBackdropBorderColor(0.4, 0.4, 0.4)
						this:SetBackdropColor(0.1, 0.1, 0.1, 0.7)
this=savedThis end
end
do
local f=CreateFrame("Frame","suxiangPanel",getglobal("QuickLootMainFrame"),"OptionFrameBoxTemplate")
f:SetWidth(560) f:SetHeight(200)
f:SetPoint("TOP",getglobal("diaoxiangPanel"),"BOTTOM",0,0)
do
local f=CreateFrame("Slider","AQLifeSlider",getglobal("suxiangPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOPLEFT",getglobal("suxiangPanel"),"TOPLEFT",20,-30)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("生命塑像")
								this:SetValue(BFQuickLoot.AQLifeSlider)
end)
end
do
local f=CreateFrame("Slider","AQSageSlider",getglobal("suxiangPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("AQLifeSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("先知塑像")
								this:SetValue(BFQuickLoot.AQSageSlider)
end)
end
do
local f=CreateFrame("Slider","AQStrifeSlider",getglobal("suxiangPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("AQSageSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("征战塑像")
								this:SetValue(BFQuickLoot.AQStrifeSlider)
end)
end
do
local f=CreateFrame("Slider","AQWarSlider",getglobal("suxiangPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOP",getglobal("AQLifeSlider"),"BOTTOM",0,-40)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("战争塑像")
								this:SetValue(BFQuickLoot.AQWarSlider)
end)
end
do
local f=CreateFrame("Slider","AQRebirthSlider",getglobal("suxiangPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("AQWarSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("复生塑像")
								this:SetValue(BFQuickLoot.AQRebirthSlider)
end)
end
do
local f=CreateFrame("Slider","AQDeathSlider",getglobal("suxiangPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("AQRebirthSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("死亡塑像")
								this:SetValue(BFQuickLoot.AQDeathSlider)
end)
end
do
local f=CreateFrame("Slider","AQNightSlider",getglobal("suxiangPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOP",getglobal("AQWarSlider"),"BOTTOM",0,-40)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("夜晚塑像")
								this:SetValue(BFQuickLoot.AQNightSlider)
end)
end
do
local f=CreateFrame("Slider","AQSunSlider",getglobal("suxiangPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("AQNightSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("太阳塑像")
								this:SetValue(BFQuickLoot.AQSunSlider)
end)
end
do
local f=CreateFrame("Slider","AQCrystalSlider",getglobal("suxiangPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("AQSunSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("安其拉共鸣水晶")
								this:SetValue(BFQuickLoot.AQCrystalSlider)
end)
end
do local savedThis=this; this=f
this:SetBackdropBorderColor(0.4, 0.4, 0.4)
						this:SetBackdropColor(0.1, 0.1, 0.1, 0.7)
this=savedThis end
end
do
local f=CreateFrame("Frame","feixuPanel",getglobal("QuickLootMainFrame"),"OptionFrameBoxTemplate")
f:SetWidth(560) f:SetHeight(250)
f:SetPoint("TOPLEFT",getglobal("jiachongPanel"),"TOPRIGHT",0,0)
do
local f=CreateFrame("Slider","jianciSlider",getglobal("feixuPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOPLEFT",getglobal("feixuPanel"),"TOPLEFT",20,-30)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("其拉尖刺刀柄")
								this:SetValue(BFQuickLoot.jianciSlider)
end)
end
do
local f=CreateFrame("Slider","zhuangshiSlider",getglobal("feixuPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("jianciSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("其拉装饰刀柄")
								this:SetValue(BFQuickLoot.zhuangshiSlider)
end)
end
do
local f=CreateFrame("Slider","diwangSlider",getglobal("feixuPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("zhuangshiSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("其拉帝王披风")
								this:SetValue(BFQuickLoot.diwangSlider)
end)
end
do
local f=CreateFrame("Slider","junyongSlider",getglobal("feixuPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOP",getglobal("jianciSlider"),"BOTTOM",0,-40)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("其拉军用披风")
								this:SetValue(BFQuickLoot.junyongSlider)
end)
end
do
local f=CreateFrame("Slider","jianglingSlider",getglobal("feixuPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("junyongSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("其拉将领戒指")
								this:SetValue(BFQuickLoot.jianglingSlider)
end)
end
do
local f=CreateFrame("Slider","dianliSlider",getglobal("feixuPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("jianglingSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("其拉典礼戒指")
								this:SetValue(BFQuickLoot.dianliSlider)
end)
end
do
local f=CreateFrame("Slider","wubatouSlider",getglobal("feixuPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOP",getglobal("junyongSlider"),"BOTTOM",0,-40)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("无疤者奥斯里安的头颅")
								this:SetValue(BFQuickLoot.wubatouSlider)
end)
end
do local savedThis=this; this=f
this:SetBackdropBorderColor(0.4, 0.4, 0.4)
						this:SetBackdropColor(0.1, 0.1, 0.1, 0.7)
this=savedThis end
end
do
local f=CreateFrame("Frame","shendianPanel",getglobal("QuickLootMainFrame"),"OptionFrameBoxTemplate")
f:SetWidth(560) f:SetHeight(350)
f:SetPoint("TOP",getglobal("feixuPanel"),"BOTTOM",0,0)
do
local f=CreateFrame("Slider","huijiSlider",getglobal("shendianPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOPLEFT",getglobal("shendianPanel"),"TOPLEFT",20,-30)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("其拉帝王徽记")
								this:SetValue(BFQuickLoot.huijiSlider)
end)
end
do
local f=CreateFrame("Slider","wuqiSlider",getglobal("shendianPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("huijiSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("其拉帝王武器")
								this:SetValue(BFQuickLoot.huijiSlider)
end)
end
do
local f=CreateFrame("Slider","tongyuSlider",getglobal("shendianPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("wuqiSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("其拉统御腕轮")
								this:SetValue(BFQuickLoot.tongyuSlider)
end)
end
do
local f=CreateFrame("Slider","minglingSlider",getglobal("shendianPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOP",getglobal("huijiSlider"),"BOTTOM",0,-40)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("其拉命令腕轮")
								this:SetValue(BFQuickLoot.minglingSlider)
end)
end
do
local f=CreateFrame("Slider","nilasiSlider",getglobal("shendianPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("minglingSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("维克尼拉斯的头饰")
								this:SetValue(BFQuickLoot.nilasiSlider)
end)
end
do
local f=CreateFrame("Slider","luoerSlider",getglobal("shendianPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("nilasiSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("维克洛尔的王冠")
								this:SetValue(BFQuickLoot.luoerSlider)
end)
end
do
local f=CreateFrame("Slider","aoluoSlider",getglobal("shendianPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOP",getglobal("minglingSlider"),"BOTTOM",0,-40)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("奥罗的外皮")
								this:SetValue(BFQuickLoot.aoluoSlider)
end)
end
do
local f=CreateFrame("Slider","shachongSlider",getglobal("shendianPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("aoluoSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("巨型沙虫的皮")
								this:SetValue(BFQuickLoot.shachongSlider)
end)
end
do
local f=CreateFrame("Slider","waiqiaoSlider",getglobal("shendianPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("shachongSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("上古之神的外鞘")
								this:SetValue(BFQuickLoot.waiqiaoSlider)
end)
end
do
local f=CreateFrame("Slider","jiaqiaoSlider",getglobal("shendianPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOP",getglobal("aoluoSlider"),"BOTTOM",0,-40)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("上古之神的甲壳")
								this:SetValue(BFQuickLoot.jiaqiaoSlider)
end)
end
do
local f=CreateFrame("Slider","kesuenSlider",getglobal("shendianPanel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("jiaqiaoSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("克苏恩之眼")
								this:SetValue(BFQuickLoot.kesuenSlider)
end)
end
do local savedThis=this; this=f
this:SetBackdropBorderColor(0.4, 0.4, 0.4)
						this:SetBackdropColor(0.1, 0.1, 0.1, 0.7)
this=savedThis end
end
do
local f=CreateFrame("Frame","NAXX1Panel",getglobal("QuickLootMainFrame"),"OptionFrameBoxTemplate")
f:SetWidth(560) f:SetHeight(500)
f:SetPoint("TOPLEFT",getglobal("GeneralTab"),"BOTTOMLEFT",0,0)
do
local f=CreateFrame("Slider","touhuanSlider",getglobal("NAXX1Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOPLEFT",getglobal("NAXX1Panel"),"TOPLEFT",20,-30)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("被玷污的头环")
								this:SetValue(BFQuickLoot.touhuanSlider)
end)
end
do
local f=CreateFrame("Slider","toushiSlider",getglobal("NAXX1Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("touhuanSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("被玷污的头饰")
								this:SetValue(BFQuickLoot.toushiSlider)
end)
end
do
local f=CreateFrame("Slider","toukuiSlider",getglobal("NAXX1Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("toushiSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("被玷污的头盔")
								this:SetValue(BFQuickLoot.toukuiSlider)
end)
end
do
local f=CreateFrame("Slider","jiandianSlider",getglobal("NAXX1Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOP",getglobal("touhuanSlider"),"BOTTOM",0,-40)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("被玷污的肩垫")
								this:SetValue(BFQuickLoot.jiandianSlider)
end)
end
do
local f=CreateFrame("Slider","jianshiSlider",getglobal("NAXX1Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("jiandianSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("被玷污的肩饰")
								this:SetValue(BFQuickLoot.jianshiSlider)
end)
end
do
local f=CreateFrame("Slider","jiankaiSlider",getglobal("NAXX1Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("jianshiSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("被玷污的肩铠")
								this:SetValue(BFQuickLoot.jiankaiSlider)
end)
end
do
local f=CreateFrame("Slider","changpaoSlider",getglobal("NAXX1Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOP",getglobal("jiandianSlider"),"BOTTOM",0,-40)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("被玷污的长袍")
								this:SetValue(BFQuickLoot.changpaoSlider)
end)
end
do
local f=CreateFrame("Slider","waitaoSlider",getglobal("NAXX1Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("changpaoSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("被玷污的外套")
								this:SetValue(BFQuickLoot.waitaoSlider)
end)
end
do
local f=CreateFrame("Slider","xiongjiaSlider",getglobal("NAXX1Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("waitaoSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("被玷污的胸甲")
								this:SetValue(BFQuickLoot.xiongjiaSlider)
end)
end
do
local f=CreateFrame("Slider","wanlunSlider",getglobal("NAXX1Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOP",getglobal("changpaoSlider"),"BOTTOM",0,-40)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("被玷污的腕轮")
								this:SetValue(BFQuickLoot.wanlunSlider)
end)
end
do
local f=CreateFrame("Slider","wanjiaSlider",getglobal("NAXX1Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("wanlunSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("被玷污的腕甲")
								this:SetValue(BFQuickLoot.wanjiaSlider)
end)
end
do
local f=CreateFrame("Slider","huwanSlider",getglobal("NAXX1Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("wanjiaSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("被玷污的护腕")
								this:SetValue(BFQuickLoot.huwanSlider)
end)
end
do
local f=CreateFrame("Slider","shoutaoSlider",getglobal("NAXX1Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOP",getglobal("wanlunSlider"),"BOTTOM",0,-40)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("被玷污的手套")
								this:SetValue(BFQuickLoot.shoutaoSlider)
end)
end
do
local f=CreateFrame("Slider","shoujiaSlider",getglobal("NAXX1Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("shoutaoSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("被玷污的手甲")
								this:SetValue(BFQuickLoot.shoujiaSlider)
end)
end
do
local f=CreateFrame("Slider","hushouSlider",getglobal("NAXX1Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("shoujiaSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("被玷污的护手")
								this:SetValue(BFQuickLoot.hushouSlider)
end)
end
do
local f=CreateFrame("Slider","yaodaiSlider",getglobal("NAXX1Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOP",getglobal("shoutaoSlider"),"BOTTOM",0,-40)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("被玷污的腰带")
								this:SetValue(BFQuickLoot.yaodaiSlider)
end)
end
do
local f=CreateFrame("Slider","shudaiSlider",getglobal("NAXX1Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("yaodaiSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("被玷污的束带")
								this:SetValue(BFQuickLoot.shudaiSlider)
end)
end
do
local f=CreateFrame("Slider","huyaoSlider",getglobal("NAXX1Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("shudaiSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("被玷污的护腰")
								this:SetValue(BFQuickLoot.huyaoSlider)
end)
end
do
local f=CreateFrame("Slider","hutuiSlider",getglobal("NAXX1Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOP",getglobal("yaodaiSlider"),"BOTTOM",0,-40)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("被玷污的护腿")
								this:SetValue(BFQuickLoot.hutuiSlider)
end)
end
do
local f=CreateFrame("Slider","tuijiaSlider",getglobal("NAXX1Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("hutuiSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("被玷污的腿甲")
								this:SetValue(BFQuickLoot.tuijiaSlider)
end)
end
do
local f=CreateFrame("Slider","tuikaiSlider",getglobal("NAXX1Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("tuijiaSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("被玷污的腿铠")
								this:SetValue(BFQuickLoot.tuikaiSlider)
end)
end
do
local f=CreateFrame("Slider","bianxieSlider",getglobal("NAXX1Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOP",getglobal("hutuiSlider"),"BOTTOM",0,-40)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("被玷污的便鞋")
								this:SetValue(BFQuickLoot.bianxieSlider)
end)
end
do
local f=CreateFrame("Slider","changxueSlider",getglobal("NAXX1Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("bianxieSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("被玷污的长靴")
								this:SetValue(BFQuickLoot.changxueSlider)
end)
end
do
local f=CreateFrame("Slider","maxueSlider",getglobal("NAXX1Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("changxueSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("被玷污的马靴")
								this:SetValue(BFQuickLoot.maxueSlider)
end)
end
do local savedThis=this; this=f
this:SetBackdropBorderColor(0.4, 0.4, 0.4)
						this:SetBackdropColor(0.1, 0.1, 0.1, 0.7)
this=savedThis end
end
do
local f=CreateFrame("Frame","NAXX2Panel",getglobal("QuickLootMainFrame"),"OptionFrameBoxTemplate")
f:SetWidth(560) f:SetHeight(200)
f:SetPoint("TOPLEFT",getglobal("NAXX1Panel"),"TOPRIGHT",0,0)
do
local f=CreateFrame("Slider","ClothSlider",getglobal("NAXX2Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOPLEFT",getglobal("NAXX2Panel"),"TOPLEFT",20,-30)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("布衣碎片")
								this:SetValue(BFQuickLoot.ClothSlider)
end)
end
do
local f=CreateFrame("Slider","LeatherSlider",getglobal("NAXX2Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("ClothSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("皮甲碎片")
								this:SetValue(BFQuickLoot.LeatherSlider)
end)
end
do
local f=CreateFrame("Slider","PlateSlider",getglobal("NAXX2Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("LeatherSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("板甲碎片")
								this:SetValue(BFQuickLoot.PlateSlider)
end)
end
do
local f=CreateFrame("Slider","MailSlider",getglobal("NAXX2Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOP",getglobal("ClothSlider"),"BOTTOM",0,-40)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("锁甲碎片")
								this:SetValue(BFQuickLoot.MailSlider)
end)
end
do
local f=CreateFrame("Slider","AtieshSlider",getglobal("NAXX2Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("MailSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("埃提耶什的碎片")
								this:SetValue(BFQuickLoot.AtieshSlider)
end)
end
do
local f=CreateFrame("Slider","sujiadeSlider",getglobal("NAXX2Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("AtieshSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("克尔苏加德的护符匣")
								this:SetValue(BFQuickLoot.sujiadeSlider)
end)
end
do local savedThis=this; this=f
this:SetBackdropBorderColor(0.4, 0.4, 0.4)
						this:SetBackdropColor(0.1, 0.1, 0.1, 0.7)
this=savedThis end
end
do
local f=CreateFrame("Frame","NAXX3Panel",getglobal("QuickLootMainFrame"),"OptionFrameBoxTemplate")
f:SetWidth(560) f:SetHeight(300)
f:SetPoint("TOPLEFT",getglobal("NAXX2Panel"),"BOTTOMLEFT",0,0)
do
local f=CreateFrame("Slider","shuanghuoSlider",getglobal("NAXX3Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOPLEFT",getglobal("NAXX3Panel"),"TOPLEFT",20,-30)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("霜火之戒")
								this:SetValue(BFQuickLoot.shuanghuoSlider)
end)
end
do
local f=CreateFrame("Slider","jiushuSlider",getglobal("NAXX3Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("shuanghuoSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("救赎之戒")
								this:SetValue(BFQuickLoot.jiushuSlider)
end)
end
do
local f=CreateFrame("Slider","xinyangSlider",getglobal("NAXX3Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("jiushuSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("信仰之戒")
								this:SetValue(BFQuickLoot.xinyangSlider)
end)
end
do
local f=CreateFrame("Slider","gulianSlider",getglobal("NAXX3Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOP",getglobal("shuanghuoSlider"),"BOTTOM",0,-40)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("骨镰之戒")
								this:SetValue(BFQuickLoot.gulianSlider)
end)
end
do
local f=CreateFrame("Slider","wuweiSlider",getglobal("NAXX3Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("gulianSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("无畏之戒")
								this:SetValue(BFQuickLoot.wuweiSlider)
end)
end
do
local f=CreateFrame("Slider","mengyouzheSlider",getglobal("NAXX3Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("wuweiSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("梦游者之戒")
								this:SetValue(BFQuickLoot.mengyouzheSlider)
end)
end
do
local f=CreateFrame("Slider","suidizheSlider",getglobal("NAXX3Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("TOP",getglobal("gulianSlider"),"BOTTOM",0,-40)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("碎地者之戒")
								this:SetValue(BFQuickLoot.suidizheSlider)
end)
end
do
local f=CreateFrame("Slider","dixueSlider",getglobal("NAXX3Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("suidizheSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("地穴追猎者指环")
								this:SetValue(BFQuickLoot.dixueSlider)
end)
end
do
local f=CreateFrame("Slider","wenyiSlider",getglobal("NAXX3Panel"),"OptionsSliderTemplate")
f:SetWidth(160) f:SetHeight(20)
f:SetPoint("LEFT",getglobal("dixueSlider"),"RIGHT",15,0)
getglobal(f:GetName().."Low"):SetText("放弃   需求")
getglobal(f:GetName().."High"):SetText("贪婪   手动")
f:SetMinMaxValues(0,3)
f:SetValueStep(1)
f:SetScript("OnValueChanged",function() OptionSlider_OnChange(this:GetName(), this:GetValue()) end)
f:SetScript("OnShow",function()
getglobal(this:GetName().."Text"):SetText("瘟疫之心指环")
								this:SetValue(BFQuickLoot.wenyiSlider)
end)
end
do local savedThis=this; this=f
this:SetBackdropBorderColor(0.4, 0.4, 0.4)
						this:SetBackdropColor(0.1, 0.1, 0.1, 0.7)
this=savedThis end
end
do
local f=CreateFrame("Button","QuickLootMainFrameCloseButton",getglobal("QuickLootMainFrame"),"UIPanelCloseButton")
f:SetPoint("TOPRIGHT",getglobal("QuickLootMainFrame"),"TOPRIGHT",-5,-5)
f:SetScript("OnClick",function()
this:GetParent():Hide()
end)
end
f:SetScript("OnMouseDown",function()
if ( arg1 == "LeftButton" ) then
					this:StartMoving()
				end
end)
f:SetScript("OnMouseUp",function()
if ( arg1 == "LeftButton" ) then
					this:StopMovingOrSizing()
				end
end)
f:SetScript("OnShow",function()
this:SetWidth(1160)
				this:SetHeight(380)
				GeneralTab:LockHighlight()
				GeneralPanel:Show()
				General2Panel:Show()
				General3Panel:Show()
				zugeTab:UnlockHighlight()
				CoinPanel:Hide()
				BijouPanel:Hide()
				zugePanel:Hide()
				AQLTab:UnlockHighlight()
				jiachongPanel:Hide()
				diaoxiangPanel:Hide()
				suxiangPanel:Hide()
				feixuPanel:Hide()
				shendianPanel:Hide()
				NAXXTab:UnlockHighlight()
				NAXX1Panel:Hide()
				NAXX2Panel:Hide()
				NAXX3Panel:Hide()
end)
end
local quickLootLoader=CreateFrame("Frame")
quickLootLoader:RegisterEvent("PLAYER_LOGIN")
quickLootLoader:SetScript("OnEvent",function()
if not IsAddOnLoaded("Ones") or not OneBagFrame or not OneBagFramelinebankbutton then return end
local f=CreateFrame("Button","quicklootbutton",OneBagFrame,"UIPanelCloseButton")
f:SetNormalTexture("Interface\\Icons\\INV_Misc_Gear_01")
f:SetPushedTexture("Interface\\Icons\\INV_Misc_Gear_01")
f:SetWidth(30) f:SetHeight(30)
f:SetPoint("LEFT",getglobal("OneBagFramelinebankbutton"),"RIGHT",0,-4)
do local savedThis=this; this=f
if IsAddOnLoaded("Ones") then
					this:SetParent("OneBagFrame")
					this:SetPoint("LEFT", OneBagFramelinebankbutton, "RIGHT", 0, -4)
				end
this=savedThis end
f:SetScript("OnEnter",function()
GameTooltip:SetOwner(this, "ANCHOR_TOPRIGHT")
				GameTooltip:SetText("|CFF00EEEE便捷拾取")
				GameTooltip:Show()
end)
f:SetScript("OnLeave",function()
GameTooltip:Hide()
end)
f:SetScript("OnClick",function()
if QuickLootMainFrame:IsShown() then
					QuickLootMainFrame:Hide()
				else
					QuickLootMainFrame:Show()
				end
end)
end)
end

-- 清空任务
do
    local button=CreateFrame("Button","BigFaceClearQuestButton",QuestLogFrame,"UIPanelButtonTemplate")
    button:SetWidth(80)
    button:SetHeight(20)
    button:SetPoint("TOPRIGHT",QuestLogFrame,"TOPRIGHT",-80,-14)
    button:SetText("清空任务")
    BigFaceClearQuestButtonText:SetWidth(64)
    BigFaceClearQuestButtonText:SetHeight(12)
    local function refresh()
        local _,count=GetNumQuestLogEntries()
        if count and count>0 then button:Enable() else button:Disable() end
    end
    StaticPopupDialogs["BIGFACE_CLEAR_ALL_QUESTS"]={
        text="确定放弃全部任务？",
        button1="确定",
        button2="取消",
        OnAccept=function()
            ExpandQuestHeader(0)
            for i=GetNumQuestLogEntries(),1,-1 do
                local title,_,_,header=GetQuestLogTitle(i)
                if title and not header then
                    SelectQuestLogEntry(i)
                    SetAbandonQuest()
                    AbandonQuest()
                end
            end
            refresh()
        end,
        timeout=0,
        whileDead=1,
        hideOnEscape=1
    }
    button:SetScript("OnClick",function() StaticPopup_Show("BIGFACE_CLEAR_ALL_QUESTS") end)
    button:SetScript("OnShow",refresh)
    button:SetScript("OnEvent",refresh)
    button:RegisterEvent("QUEST_LOG_UPDATE")
    button:RegisterEvent("PLAYER_ENTERING_WORLD")
    button:Disable()
end

-- 任务相关
do
local category="任务相关"
local addon=CreateFrame("Frame")
addon.completedQuests={}
addon.incompleteQuests={}
local singleDone=false
local singleProgress=false
local questNPC
local attemptedQuests={}
local function questAttemptKey(title,stage)
    return (UnitName("npc") or questNPC or "").."\001"..(title or "").."\001"..stage
end
local function claimQuestAttempt(title,stage)
    local key=questAttemptKey(title,stage)
    if attemptedQuests[key] then return false end
    attemptedQuests[key]=true
    return true
end
local function syncQuestNPC()
    local name=UnitName("npc")
    if name and name~=questNPC then
        questNPC=name
        singleDone=false
        singleProgress=false
    end
end
function addon:QUEST_FINISHED()
    singleDone=false
    singleProgress=false
end
addon.GOSSIP_CLOSED=addon.QUEST_FINISHED
function addon:stripText(text)
    if not text then return end
    text=string.gsub(text,'|c%x%x%x%x%x%x%x%x(.-)|r','%1')
    text=string.gsub(text,'%[.*%]%s*','')
    text=string.gsub(text,'(.+) %(.+%)','%1')
    return text
end
function addon:GOSSIP_SHOW()
    syncQuestNPC()
    for i=1,32 do
        local button=getglobal('GossipTitleButton'..i)
        if button and button:IsVisible() then
            local text=addon:stripText(button:GetText())
            if button.type=='Available' and claimQuestAttempt(text,'select') then button:Click()
            elseif button.type=='Active' and addon.completedQuests[text] and claimQuestAttempt(text,'select') then button:Click() end
        end
    end
end
function addon:QUEST_COMPLETE()
    syncQuestNPC()
    if GetNumQuestChoices()<=1 then
        if BigFace_GetModVariable(category,"AutoQuest")==1 then
            if singleDone then return end
            singleDone=true
        end
        if not claimQuestAttempt(GetTitleText(),'reward') then return end
        QuestFrameCompleteQuestButton:Click()
    end
end
function addon:QUEST_DETAIL()
    syncQuestNPC()
    if BigFace_GetModVariable(category,"AutoQuest")==1 then
        if singleDone or singleProgress then return end
        singleDone=true
    end
    if not claimQuestAttempt(GetTitleText(),'accept') then return end
    AcceptQuest()
end
function addon:QUEST_GREETING()
    syncQuestNPC()
    for i=1,32 do
        local button=getglobal('QuestTitleButton'..i)
        if button and button:IsVisible() then
            local text=addon:stripText(button:GetText())
            if (addon.completedQuests[text] or not addon.incompleteQuests[text]) and claimQuestAttempt(text,'select') then button:Click() end
        end
    end
end
function addon:QUEST_LOG_UPDATE()
    local startEntry=GetQuestLogSelection()
    local numEntries=GetNumQuestLogEntries()
    addon.completedQuests={}
    addon.incompleteQuests={}
    for i=1,numEntries do
        SelectQuestLogEntry(i)
        local title,_,_,_,_,_,isComplete=GetQuestLogTitle(i)
        if title then
            if isComplete==1 or isComplete==true then addon.completedQuests[title]=true
            else addon.incompleteQuests[title]=true end
        end
    end
    SelectQuestLogEntry(startEntry)
end
-- Completed quest row background, independent of automatic quest mode.
local questRowColors=CreateFrame("Frame")
local function refreshQuestRowColors()
    local completed={}
    for i=1,GetNumQuestLogEntries() do
        local title,_,_,header,_,_,isComplete=GetQuestLogTitle(i)
        if title and not header and (isComplete==1 or isComplete==true) then
            completed[title]=true
        end
    end
    for _,prefix in ipairs({"GossipTitleButton","QuestTitleButton"}) do
        for i=1,32 do
            local button=getglobal(prefix..i)
            if button then
                local title=button:GetText()
                if title then title=string.gsub(title,'|c%x%x%x%x%x%x%x%x(.-)|r','%1') end
                local done=button:IsVisible() and (prefix~="GossipTitleButton" or button.type=="Active") and title and completed[title]
                if done then
                    if not button.BigFaceCompletedBackground then
                        local bg=button:CreateTexture(nil,"BACKGROUND")
                        bg:SetAllPoints(button)
                        bg:SetTexture(0,0.65,0,0.40)
                        button.BigFaceCompletedBackground=bg
                    end
                    button.BigFaceCompletedBackground:Show()
                elseif button.BigFaceCompletedBackground then
                    button.BigFaceCompletedBackground:Hide()
                end
            end
        end
    end
end
questRowColors:RegisterEvent("GOSSIP_SHOW")
questRowColors:RegisterEvent("QUEST_GREETING")
questRowColors:RegisterEvent("QUEST_LOG_UPDATE")
questRowColors:RegisterEvent("GOSSIP_CLOSED")
questRowColors:RegisterEvent("QUEST_FINISHED")
questRowColors:SetScript("OnEvent",function()
    this:SetScript("OnUpdate",function()
        this:SetScript("OnUpdate",nil)
        refreshQuestRowColors()
    end)
end)

function addon:QUEST_PROGRESS()
    syncQuestNPC()
    if IsQuestCompletable() then
        if BigFace_GetModVariable(category,"AutoQuest")==1 then
            if singleDone or singleProgress then return end
            singleProgress=true
        end
        if not claimQuestAttempt(GetTitleText(),'progress') then return end
        CompleteQuest()
    end
end
addon:SetScript("OnEvent",function()
    local handler=addon[event]
    if handler then handler(addon,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9) end
end)
local appliedMode
local questWorldMouse=WorldFrame and WorldFrame:GetScript("OnMouseDown")
if WorldFrame then
    WorldFrame:SetScript("OnMouseDown",function()
        if arg1=="RightButton" then
            attemptedQuests={}
            singleDone=false
            singleProgress=false
        end
        if questWorldMouse then questWorldMouse() end
    end)
end
local function applyMode(mode)
    appliedMode=mode
    addon:UnregisterAllEvents()
    singleDone=false
    singleProgress=false
    questNPC=nil
    attemptedQuests={}
    if mode>=1 then
        addon:RegisterEvent("QUEST_FINISHED")
        addon:RegisterEvent("GOSSIP_CLOSED")
    end
    if mode>=1 then
        addon:RegisterEvent("QUEST_DETAIL")
        addon:RegisterEvent("QUEST_PROGRESS")
        addon:RegisterEvent("QUEST_COMPLETE")
    end
    if mode==2 then
        addon:RegisterEvent("GOSSIP_SHOW")
        addon:RegisterEvent("QUEST_GREETING")
        addon:RegisterEvent("QUEST_LOG_UPDATE")
        addon:QUEST_LOG_UPDATE()
    end
end
local patterns={}
if GetLocale()=="zhCN" then
    patterns={"^(.+): %s*[-%d]+%s*/%s*[-%d]+%s*$","^(.+)%(已完成%)%s$","^(.+)完成。$","^(.+)%(完成%)%s$","^接受任务：.+$","^获得经验值.+$","^发现.+$"}
end
local announcer={}
local events=CreateFrame("Frame")
function announcer:Print(msg) DEFAULT_CHAT_FRAME:AddMessage(msg) end
function announcer:CHAT_MSG_ADDON(prefix,message,mode,sender)
    if prefix=="QuestAnnouncer" and message~=nil and mode=="PARTY" and sender~=UnitName("player") then
        local display=self.db.profile.displayt
        if display=="ui" or display=="both" then UIErrorsFrame:AddMessage(sender..": "..message,0.75,1.0,0.5,1.0,UIERRORS_HOLD_TIME) end
        if display=="chat" or display=="both" then self:Print(sender..": "..message) end
    end
end
local function cleanAnnouncement(message)
    if type(message)~="string" then return end
    message=string.gsub(message,"|[cC]%x%x%x%x%x%x%x%x","")
    message=string.gsub(message,"|[rR]","")
    message=string.gsub(message,"[\r\n\t]"," ")
    message=string.gsub(message,"%c","")
    return message
end
function announcer:CHAT_MSG_SYSTEM(message)
    message=cleanAnnouncement(message)
    if not message then return end
    local chatType=GetNumPartyMembers()==0 and "SAY" or "PARTY"
    for _,value in ipairs(patterns) do
        if string.find(message,value) then SendChatMessage(message,chatType) break end
    end
end
function announcer:UI_INFO_MESSAGE(message)
    local chatType=GetNumPartyMembers()==0 and "SAY" or "PARTY"
    if self.db.profile.showDebug then self:Print(message) end
    local kind=self.db.profile.announcet
    if kind=="chat" or kind=="both" then
        message=cleanAnnouncement(message)
        if message then SendChatMessage(message,chatType) end
    end
end
QuestAnnouncerDB=QuestAnnouncerDB or {}
QuestAnnouncerDB.profile=QuestAnnouncerDB.profile or (QuestAnnouncerDB.profiles and QuestAnnouncerDB.profiles.Default) or {}
announcer.db=QuestAnnouncerDB
for k,v in pairs({showDebug=false,announcet="chat",displayt="chat"}) do
    if announcer.db.profile[k]==nil then announcer.db.profile[k]=v end
end
events:SetScript("OnEvent",function()
    if BigFace_GetModVariable(category,"QuestAnnouncer")==1 then announcer[event](announcer,arg1,arg2,arg3,arg4) end
end)
events:RegisterEvent("CHAT_MSG_ADDON")
events:RegisterEvent("UI_INFO_MESSAGE")
events:RegisterEvent("CHAT_MSG_SYSTEM")
local panel=CreateFrame("Frame","BigFaceQuestOptions",ModManagementFrame)
panel:SetWidth(280) panel:SetHeight(110)
panel:Hide()
local slider=CreateFrame("Slider","BigFaceQuestModeSlider",panel,"OptionsSliderTemplate")
slider:SetWidth(240) slider:SetHeight(16)
slider:SetPoint("TOPLEFT",panel,"TOPLEFT",10,-25)
slider:SetMinMaxValues(0,2)
slider:SetValueStep(1)
BigFaceQuestModeSliderLow:SetText("关闭")
BigFaceQuestModeSliderHigh:SetText("全部任务")
BigFaceQuestModeSliderLow:ClearAllPoints()
BigFaceQuestModeSliderLow:SetPoint("TOPLEFT",slider,"BOTTOMLEFT",0,-6)
BigFaceQuestModeSliderHigh:ClearAllPoints()
BigFaceQuestModeSliderHigh:SetPoint("TOPRIGHT",slider,"BOTTOMRIGHT",0,-6)
local middle=panel:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
middle:SetPoint("TOP",slider,"BOTTOM",-15,-6)
middle:SetTextColor(1,1,1)
middle:SetText("单个任务")
local labels={[0]="关闭",[1]="单个任务",[2]="全部任务"}
local mode=BigFace_GetModVariable(category,"AutoQuest")
if mode~=0 and mode~=1 and mode~=2 then mode=1 end
BigFace_SetModVariable(category,"AutoQuest",mode)
slider:SetValue(mode)
BigFaceQuestModeSliderText:SetText("自动交接任务")
function BigFace_SetAutoQuestMode(value)
    value=math.floor(value+0.5)
    if BigFace_GetModVariable(category,"AutoQuest")~=value then
        BigFace_SetModVariable(category,"AutoQuest",value)
    end
    if appliedMode~=value then applyMode(value) end
    if slider:GetValue()~=value then slider:SetValue(value) end
    if BigFace_InfoBar_RefreshQuest then BigFace_InfoBar_RefreshQuest() end
end
slider:SetScript("OnValueChanged",function()
    BigFace_SetAutoQuestMode(this:GetValue())
end)
local check=CreateFrame("CheckButton","BigFaceQuestAnnounceCheck",panel,"UICheckButtonTemplate")
check:SetPoint("TOPLEFT",panel,"TOPLEFT",0,-78)
BigFaceQuestAnnounceCheckText:SetText("通告任务进度")
local enabled=BigFace_GetModVariable(category,"QuestAnnouncer")
if enabled==nil then enabled=1 end
BigFace_SetModVariable(category,"QuestAnnouncer",enabled)
check:SetChecked(enabled==1)
function BigFace_SetQuestAnnouncer(value)
    BigFace_SetModVariable(category,"QuestAnnouncer",value)
    check:SetChecked(value==1)
    if BigFace_InfoBar_RefreshQuest then BigFace_InfoBar_RefreshQuest() end
end
check:SetScript("OnClick",function()
    BigFace_SetQuestAnnouncer(this:GetChecked() and 1 or 0)
end)
ModManagement_RegisterMod(category,"Interface\\Icons\\INV_Misc_Note_01",category,"",nil,"BigFaceQuestOptions")
applyMode(mode)
local loginSync=CreateFrame("Frame")
loginSync:RegisterEvent("PLAYER_LOGIN")
loginSync:RegisterEvent("PLAYER_ENTERING_WORLD")
loginSync:SetScript("OnEvent",function()
    local saved=tonumber(BigFace_GetModVariable(category,"AutoQuest"))
    if saved~=0 and saved~=1 and saved~=2 then saved=1 end
    BigFace_SetAutoQuestMode(saved)
    applyMode(saved)
    local announce=BigFace_GetModVariable(category,"QuestAnnouncer")
    if announce==nil then announce=1 end
    BigFace_SetQuestAnnouncer(tonumber(announce)==1 and 1 or 0)
end)
end

-- 装备品质染色
do
local borders={}
local painted={}
local enabled=false
local bankOpen=false
local function paint(button,quality)
    if not button then return end
    local edges=borders[button]
    local width,height=button:GetWidth(),button:GetHeight()
    local state=enabled and quality and quality>=2 and quality or 0
    local previous=painted[button]
    if previous and previous.quality==state and previous.width==width and previous.height==height then return end
    painted[button]={quality=state,width=width,height=height}
    if not enabled or not quality or quality<2 then
        if edges then for _,edge in ipairs(edges) do edge:Hide() end end
        return
    end
    local r,g,b=GetItemQualityColor(quality)
    if not r then painted[button]=nil return end
    if not edges then
        edges={}
        for i=1,4 do
            local edge=button:CreateTexture(nil,"OVERLAY")
            edge:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
            edge:SetBlendMode("ADD")
            edge:SetPoint("CENTER",button,"CENTER",0,1)
            edges[i]=edge
        end
        borders[button]=edges
    end
    local scales={1.9,1.65,1.4,1.15}
    local alphas={0.9,0.48,0.23,0.10}
    for i,edge in ipairs(edges) do
        edge:SetWidth(button:GetWidth()*scales[i])
        edge:SetHeight(button:GetHeight()*scales[i])
        edge:SetVertexColor(r,g,b)
        edge:SetAlpha(alphas[i])
        edge:Show()
    end
end
local qualityCache={}
local function quality(link)
    if not link then return end
    local _,_,id=string.find(link,"item:(%d+)")
    if id then
        if qualityCache[id]~=nil then return qualityCache[id] end
        local _,_,q=GetItemInfo(tonumber(id))
        if q~=nil then qualityCache[id]=q end
        return q
    end
end
local function bagButton(button,bag,slot)
    if button then paint(button,quality(GetContainerItemLink(bag,slot))) end
end
local equipment={"HeadSlot","NeckSlot","ShoulderSlot","BackSlot","ChestSlot","ShirtSlot","TabardSlot","WristSlot","HandsSlot","WaistSlot","LegsSlot","FeetSlot","Finger0Slot","Finger1Slot","Trinket0Slot","Trinket1Slot","MainHandSlot","SecondaryHandSlot","RangedSlot"}
-- Fizzle-style quality glow shared by visible item slots.
local function visible(name)
    local f=getglobal(name)
    return f and f:IsVisible()
end
local function linked(name,api,a,b)
    local button=getglobal(name)
    if button and button:IsVisible() and api then
        local link
        if b~=nil then link=api(a,b) else link=api(a) end
        paint(button,quality(link))
    end
end
local function preload(api,count,method,kind)
    if not api then return end
    for i=1,count or 0 do
        local link
        if kind then link=api(kind,i) else link=api(i) end
        if link then quality(link) end
    end
end
local function refreshMerchant()
    if visible("MerchantFrame") then
        preload(GetMerchantItemLink,GetMerchantNumItems(),"SetMerchantItem")
        if GetNumBuybackItems then preload(GetBuybackItemLink,GetNumBuybackItems(),"SetBuybackItem") end
        local page=MerchantFrame.page or 1
        for i=1,MERCHANT_ITEMS_PER_PAGE or 10 do
            if visible("MerchantFrameTab2") and MerchantFrame.selectedTab==2 then
                linked("MerchantItem"..i.."ItemButton",GetBuybackItemLink,i)
            else
                linked("MerchantItem"..i.."ItemButton",GetMerchantItemLink,(page-1)*(MERCHANT_ITEMS_PER_PAGE or 10)+i)
            end
        end
        if MerchantFrame.selectedTab~=2 then linked("MerchantBuyBackItemItemButton",GetBuybackItemLink,1) end
    end
end
local function refreshOther()
    if OneView and OneView.frame and OneView.frame:IsVisible() and OneView.frame.bags then
        for bag=-1,10 do
            local slots=OneView.frame.bags[bag]
            if slots then
                for slot=1,slots.size or 0 do
                    local button=slots[slot]
                    if button then paint(button,button.itemQuality) end
                end
            end
        end
    end
    if visible("InspectFrame") then
        for _,name in ipairs(equipment) do
            local id=GetInventorySlotInfo(name)
            linked("Inspect"..name,GetInventoryItemLink,"target",id)
        end
    end
    if visible("TradeFrame") then
        for i=1,7 do
            local player=getglobal("TradePlayerItem"..i.."ItemButton")
            local target=getglobal("TradeRecipientItem"..i.."ItemButton")
            local _,_,_,pq=GetTradePlayerItemInfo(i)
            local _,_,_,tq=GetTradeTargetItemInfo(i)
            if player then paint(player,pq or (GetTradePlayerItemLink and quality(GetTradePlayerItemLink(i)))) end
            if target then paint(target,tq or (GetTradeTargetItemLink and quality(GetTradeTargetItemLink(i)))) end
        end
    end
    if visible("AuctionFrame") then
        for _,kind in ipairs({"list","bidder","owner"}) do
            preload(GetAuctionItemLink,GetNumAuctionItems(kind),"SetAuctionItem",kind)
        end
        local lists={{"Browse","list",NUM_BROWSE_TO_DISPLAY or 8},{"Bid","bidder",NUM_BIDS_TO_DISPLAY or 8},{"Auctions","owner",NUM_AUCTIONS_TO_DISPLAY or 8}}
        for _,v in ipairs(lists) do
            local scroll=getglobal(v[1].."ScrollFrame")
            local offset=scroll and FauxScrollFrame_GetOffset(scroll) or 0
            for i=1,v[3] do
                local button=getglobal(v[1].."Button"..i.."Item")
                if button and button:IsVisible() then
                    local index=i+offset
                    local _,_,_,rarity=GetAuctionItemInfo(v[2],index)
                    local link=GetAuctionItemLink(v[2],index)
                    paint(button,quality(link) or (rarity and rarity>=0 and rarity))
                end
            end
        end
        linked("AuctionsItemButton",GetAuctionSellItemLink,1)
    end
    refreshMerchant()
    if visible("InboxFrame") then
        preload(GetInboxItemLink,GetInboxNumItems(),"SetInboxItem")
        for i=1,INBOXITEMS_TO_DISPLAY or 7 do
            local button=getglobal("MailItem"..i.."Button")
            if button and button:IsVisible() then
                local index=button.index or ((InboxFrame.pageNum or 1)-1)*(INBOXITEMS_TO_DISPLAY or 7)+i
                local _,_,_,rarity=GetInboxItem(index)
                paint(button,rarity)
            end
        end
    end
    if visible("OpenMailFrame") then
        local index=OpenMailFrame.openMailID or 1
        local _,_,_,rarity=GetInboxItem(index)
        if OpenMailPackageButton then paint(OpenMailPackageButton,rarity or (GetInboxItemLink and quality(GetInboxItemLink(index)))) end
    end
    if visible("SendMailFrame") then
        if MailAttachment1 then
            for i=1,21 do
                local button=getglobal("MailAttachment"..i)
                if button then
                    local item=button.item
                    if item then bagButton(button,item[1],item[2]) else paint(button,nil) end
                end
            end
        elseif SendMailPackageButton then
            local _,_,_,rarity=GetSendMailItem()
            paint(SendMailPackageButton,rarity or (GetSendMailItemLink and quality(GetSendMailItemLink())))
        end
    end
    if visible("LootFrame") then
        preload(GetLootSlotLink,GetNumLootItems(),"SetLootItem")
        local page=LootFrame.page or 1
        for i=1,LOOTFRAME_NUMBUTTONS or 4 do
            local button=getglobal("LootButton"..i)
            if button and button:IsVisible() then
                linked("LootButton"..i,GetLootSlotLink,button.slot or ((page-1)*(LOOTFRAME_NUMBUTTONS or 4)+i))
            end
        end
    end
    if visible("QuestFrame") then
        if GetNumQuestRewards then preload(GetQuestItemLink,GetNumQuestRewards(),"SetQuestItem","reward") end
        if GetNumQuestChoices then preload(GetQuestItemLink,GetNumQuestChoices(),"SetQuestItem","choice") end
        for i=1,6 do
            local button=getglobal("QuestInfoItem"..i)
            if button and button:IsVisible() and button.type then linked("QuestInfoItem"..i,GetQuestItemLink,button.type,button:GetID()) end
            linked("QuestRewardItem"..i,GetQuestItemLink,"reward",i)
            linked("QuestDetailItem"..i,GetQuestItemLink,"choice",i)
        end
    end
end
local function refresh()
    if not enabled then
        for button in pairs(borders) do paint(button,nil) end
        return
    end
    for _,name in ipairs(equipment) do
        local id=GetInventorySlotInfo(name)
        paint(getglobal("Character"..name),quality(GetInventoryItemLink("player",id)))
    end
    for i=1,NUM_CONTAINER_FRAMES or 12 do
        local frame=getglobal("ContainerFrame"..i)
        if frame and frame:IsVisible() then
            local bag=frame:GetID()
            if bag<=4 or bankOpen then
                for slot=1,GetContainerNumSlots(bag) do
                    local button=getglobal(frame:GetName().."Item"..slot)
                    if button then bagButton(button,bag,button:GetID()) end
                end
            end
        end
    end
    for _,owner in ipairs({OneBag or false,OneBank or false}) do
        if owner and owner.frame and owner.frame.bags and (owner==OneBag or bankOpen) then
            for bag,slots in pairs(owner.frame.bags) do
                if type(bag)=="number" and type(slots)=="table" then
                    for slot=1,slots.size or 0 do bagButton(slots[slot],bag,slot) end
                end
            end
        end
    end
    if bankOpen then
        for slot=1,24 do bagButton(getglobal("BankFrameItem"..slot),-1,slot) end
    end
    for bag=0,4 do
        for slot=1,GetContainerNumSlots(bag) do
            local link=GetContainerItemLink(bag,slot)
            if link then quality(link) end
        end
    end
    if bankOpen then
        for bag=-1,10 do
            if bag==-1 or bag>=5 then
                for slot=1,GetContainerNumSlots(bag) do
                    local link=GetContainerItemLink(bag,slot)
                    if link then quality(link) end
                end
            end
        end
    end
    refreshOther()
end
local watcher=CreateFrame("Frame")
watcher:Hide()
watcher:SetScript("OnUpdate",function() watcher:Hide() refresh() end)
local function schedule() if enabled then watcher:Show() end end
local hookedFrames,hookedFunctions={},{}
local function hookFrame(frame,script)
    if not frame then return end
    hookedFrames[frame]=hookedFrames[frame] or {}
    if hookedFrames[frame][script] then return end
    hookedFrames[frame][script]=true
    local original=frame:GetScript(script)
    frame:SetScript(script,function()
        if original then original() end
        schedule()
    end)
end
local function hookUpdate(name)
    local original=getglobal(name)
    if type(original)~="function" or hookedFunctions[name]==original then return end
    local wrapper=function(a,b,c,d,e,f,g,h)
        local r1,r2,r3,r4=original(a,b,c,d,e,f,g,h)
        schedule()
        return r1,r2,r3,r4
    end
    hookedFunctions[name]=wrapper
    setglobal(name,wrapper)
end
local oneViewHook
local function installHooks()
    if OneView then
        local original=OneView.FillBags
        if original and oneViewHook~=original then
            local wrapper=function(self)
                original(self)
                schedule()
            end
            oneViewHook=wrapper
            OneView.FillBags=wrapper
        end
    end
    for _,name in ipairs({"MerchantPrevPageButton","MerchantNextPageButton"}) do
        local button=getglobal(name)
        if button then
            hookedFrames[button]=hookedFrames[button] or {}
            if not hookedFrames[button].OnClick then
                hookedFrames[button].OnClick=true
                local original=button:GetScript("OnClick")
                button:SetScript("OnClick",function()
                    if original then original() end
                    if enabled then refreshMerchant() end
                end)
            end
        end
    end
    if OneView then hookFrame(OneView.frame,"OnShow") end
    for _,name in ipairs({"CharacterFrame","PaperDollFrame","InspectFrame","InspectPaperDollFrame","TradeFrame","AuctionFrame","AuctionFrameBrowse","AuctionFrameBid","AuctionFrameAuctions","MerchantFrame","MerchantFrameTab1","MerchantFrameTab2","MailFrame","InboxFrame","OpenMailFrame","SendMailFrame","LootFrame","QuestFrame","QuestFrameDetailPanel","QuestFrameRewardPanel","BankFrame"}) do
        hookFrame(getglobal(name),"OnShow")
    end
    for _,name in ipairs({"BrowseScrollFrame","BidScrollFrame","AuctionsScrollFrame","InboxFrameScrollFrame"}) do
        hookFrame(getglobal(name),"OnVerticalScroll")
    end
    if OneBag then hookFrame(OneBag.frame,"OnShow") end
    if OneBank then hookFrame(OneBank.frame,"OnShow") end
    for _,name in ipairs({"ContainerFrame_Update","PaperDollItemSlotButton_Update","InspectPaperDollFrame_Update","InspectPaperDollItemSlotButton_Update","TradeFrame_Update","TradeFrame_UpdatePlayerItem","TradeFrame_UpdateTargetItem","AuctionFrameBrowse_Update","AuctionFrameBid_Update","AuctionFrameAuctions_Update","AuctionFrameAuctions_UpdateAuctionItem","MerchantFrame_Update","MerchantFrame_UpdateMerchantInfo","MerchantFrame_UpdateBuybackInfo","InboxFrame_Update","OpenMail_Update","SendMailFrame_Update","LootFrame_Update","LootFrame_Show","QuestFrameItems_Update","QuestFrameDetailPanel_OnShow","QuestFrameRewardPanel_OnShow","QuestInfo_Display","QuestInfo_ShowRewards"}) do
        hookUpdate(name)
    end
end
for _,name in ipairs({"PLAYER_LOGIN","PLAYER_ENTERING_WORLD","ADDON_LOADED","BAG_UPDATE","UNIT_INVENTORY_CHANGED","BANKFRAME_OPENED","BANKFRAME_CLOSED","PLAYERBANKSLOTS_CHANGED","TRADE_SHOW","TRADE_PLAYER_ITEM_CHANGED","TRADE_TARGET_ITEM_CHANGED","AUCTION_HOUSE_SHOW","AUCTION_ITEM_LIST_UPDATE","AUCTION_BIDDER_LIST_UPDATE","AUCTION_OWNED_LIST_UPDATE","NEW_AUCTION_UPDATE","MERCHANT_SHOW","MERCHANT_UPDATE","MAIL_SHOW","MAIL_INBOX_UPDATE","MAIL_SEND_INFO_UPDATE","LOOT_OPENED","LOOT_SLOT_CLEARED","QUEST_DETAIL","QUEST_PROGRESS","QUEST_COMPLETE","PLAYER_TARGET_CHANGED","UNIT_MODEL_CHANGED","ITEM_LOCK_CHANGED"}) do
    watcher:RegisterEvent(name)
end
watcher:SetScript("OnEvent",function()
    if event=="BANKFRAME_OPENED" then bankOpen=true end
    if event=="BANKFRAME_CLOSED" then bankOpen=false end
    if event=="ADDON_LOADED" or event=="PLAYER_LOGIN" or event=="PLAYER_ENTERING_WORLD" then installHooks() end
    schedule()
end)
installHooks()
local function apply(v)
    enabled=v==1 or v==true
    if enabled then schedule() else watcher:Hide() refresh() end
end
ModManagement_RegisterMod("染色相关","Interface\\Icons\\INV_Enchant_EssenceAstralLarge","染色相关","",nil)
ModManagement_RegisterCheckBox("染色相关","装备品质染色",nil,"ItemQualityBorder",1,apply)
apply(BigFace_GetModVariable("染色相关","ItemQualityBorder"))
end

-- 职业染色：社交列表
do
local enabled=false
local originalColors={}
local classes={
    ["战士"]="WARRIOR",["戰士"]="WARRIOR",["Warrior"]="WARRIOR",
    ["法师"]="MAGE",["法師"]="MAGE",["Mage"]="MAGE",
    ["术士"]="WARLOCK",["術士"]="WARLOCK",["Warlock"]="WARLOCK",
    ["牧师"]="PRIEST",["牧師"]="PRIEST",["Priest"]="PRIEST",
    ["盗贼"]="ROGUE",["盜賊"]="ROGUE",["潜行者"]="ROGUE",["Rogue"]="ROGUE",
    ["猎人"]="HUNTER",["獵人"]="HUNTER",["Hunter"]="HUNTER",
    ["德鲁伊"]="DRUID",["德魯伊"]="DRUID",["Druid"]="DRUID",
    ["萨满祭司"]="SHAMAN",["薩滿"]="SHAMAN",["薩滿祭司"]="SHAMAN",["Shaman"]="SHAMAN",
    ["圣骑士"]="PALADIN",["聖騎士"]="PALADIN",["Paladin"]="PALADIN"
}
local function restore(font)
    local color=font and originalColors[font]
    if color then font:SetTextColor(color[1],color[2],color[3]) end
end
local function tint(font,r,g,b)
    if not font then return end
    if not originalColors[font] then
        local oldR,oldG,oldB=font:GetTextColor()
        originalColors[font]={oldR,oldG,oldB}
    end
    font:SetTextColor(r,g,b)
end
local function classColor(class)
    local token=classes[class] or class
    return token and RAID_CLASS_COLORS and RAID_CLASS_COLORS[token]
end
local function zoneColor(zone)
    if zone and zone==GetRealZoneText() then return 0,1,0 end
    return 1,1,1
end
local function colorCode(color)
    return string.format("|cff%02x%02x%02x",math.floor(color.r*255+0.5),math.floor(color.g*255+0.5),math.floor(color.b*255+0.5))
end
-- Shared native class-color provider for optional consumers.
function BigFace_ClassColorEnabled()
    local value=BigFace_GetModVariable("染色相关","ClassColor")
    if value~=nil then return value==1 or value==true end
    return enabled
end
function BigFace_GetPlayerClassColor(name)
    if not BigFace_ClassColorEnabled() or not name or name=="" then return nil end
    local key=string.lower(name)
    local function match(n) return n and string.lower(n)==key end
    local function unitColor(unit)
        if UnitIsPlayer(unit) and match(UnitName(unit)) then
            local localized,token=UnitClass(unit)
            return classColor(token or localized)
        end
    end
    local color=unitColor("player") or unitColor("target")
    if color then return colorCode(color) end
    for i=1,GetNumPartyMembers() do
        color=unitColor("party"..i)
        if color then return colorCode(color) end
    end
    for i=1,GetNumRaidMembers() do
        local n,_,_,_,class,token=GetRaidRosterInfo(i)
        if match(n) then color=classColor(token or class) if color then return colorCode(color) end end
    end
    for i=1,GetNumGuildMembers() do
        local n,_,_,_,class=GetGuildRosterInfo(i)
        if match(n) then color=classColor(class) if color then return colorCode(color) end end
    end
    for i=1,GetNumFriends() do
        local n,_,class=GetFriendInfo(i)
        if match(n) then color=classColor(class) if color then return colorCode(color) end end
    end
    for i=1,GetNumWhoResults() do
        local n,_,_,_,class=GetWhoInfo(i)
        if match(n) then color=classColor(class) if color then return colorCode(color) end end
    end
end
-- Read only existing roster data; never issue a WHO request.
local zoneWhoTime
local zoneWhoEvents=CreateFrame("Frame")
zoneWhoEvents:RegisterEvent("WHO_LIST_UPDATE")
zoneWhoEvents:SetScript("OnEvent",function() zoneWhoTime=GetTime() end)
function BigFace_GetPlayerZone(name)
    if not BigFace_ClassColorEnabled() or not name or name=="" then return nil end
    local key=string.lower(name)
    local function match(n,zone) return n and string.lower(n)==key and zone and zone~="" and zone end
    local zone
    local currentZone=GetRealZoneText()
    for _,unit in ipairs({"player","target","mouseover","targettarget"}) do
        if UnitExists(unit) and UnitIsPlayer(unit) and UnitIsVisible(unit) and match(UnitName(unit),currentZone) then
            zone=currentZone
            break
        end
    end
    if not zone and zoneWhoTime and GetTime()-zoneWhoTime<=30 then
        for i=1,GetNumWhoResults() do
            local n,_,_,_,_,area=GetWhoInfo(i)
            if match(n,area) then zone=area break end
        end
    end
    if not zone then
        for i=1,GetNumRaidMembers() do
            local n,_,_,_,_,_,area,online=GetRaidRosterInfo(i)
            if online and match(n,area) then zone=area break end
        end
    end
    if not zone then
        for i=1,GetNumGuildMembers() do
            local n,_,_,_,_,area,_,_,online=GetGuildRosterInfo(i)
            if online and match(n,area) then zone=area break end
        end
    end
    if not zone then
        for i=1,GetNumFriends() do
            local n,_,_,area,online=GetFriendInfo(i)
            if online and match(n,area) then zone=area break end
        end
    end
    if zone then
        local r,g,b=zoneColor(zone)
        return zone,colorCode({r=r,g=g,b=b})
    end
end
local function refreshFriends()
    if not enabled or not FriendsListFrame or not FriendsListFrame:IsVisible() then return end
    for i=1,FRIENDS_TO_DISPLAY or 10 do
        local prefix="FriendsFrameFriendButton"..i
        local row=getglobal(prefix)
        if row and row:IsShown() then
            local name,level,class,area,online,status=GetFriendInfo(row:GetID())
            if name and online then
                local color=classColor(class)
                local code=color and colorCode(color) or "|cffffd100"
                local r,g,b=zoneColor(area)
                local zoneCode=colorCode({r=r,g=g,b=b})
                getglobal(prefix.."ButtonTextNameLocation"):SetText(format(TEXT(FRIENDS_LIST_TEMPLATE),code..name.."|r",zoneCode..(area or "").."|r",status or ""))
                getglobal(prefix.."ButtonTextInfo"):SetText(format(TEXT(FRIENDS_LEVEL_TEMPLATE),level,code..(class or "").."|r"))
            end
        end
    end
end
local function refreshGuild()
    if not enabled or not GuildFrame or not GuildFrame:IsVisible() then return end
    for _,prefix in ipairs({"GuildFrameButton","GuildFrameGuildStatusButton"}) do
        for i=1,GUILDMEMBERS_TO_DISPLAY or 13 do
            local key=prefix..i
            local row=getglobal(key)
            if row and row:IsVisible() and row.guildIndex then
                local name,rank,rankIndex,level,class,zone,note,officer,online=GetGuildRosterInfo(row.guildIndex)
                local color=classColor(class)
                local nameText=getglobal(key.."Name")
                local classText=getglobal(key.."Class")
                local zoneText=getglobal(key.."Zone")
                if online then
                    if color then
                        tint(nameText,color.r,color.g,color.b)
                        tint(classText,color.r,color.g,color.b)
                    end
                    tint(zoneText,zoneColor(zone))
                else
                    if nameText then nameText:SetTextColor(0.5,0.5,0.5) end
                    if classText then classText:SetTextColor(0.5,0.5,0.5) end
                    if zoneText then zoneText:SetTextColor(0.5,0.5,0.5) end
                end
            end
        end
    end
end
local function refreshRaid()
    if not enabled or not RaidFrame or not RaidFrame:IsVisible() then return end
    for i=1,GetNumRaidMembers() do
        local key="RaidGroupButton"..i
        local row=getglobal(key)
        if row and row:IsVisible() then
            local name,rank,group,level,class,token,zone,online=GetRaidRosterInfo(i)
            local color=classColor(token or class)
            if not online then color={r=0.5,g=0.5,b=0.5} end
            if color then
                tint(getglobal(key.."Name"),color.r,color.g,color.b)
                tint(getglobal(key.."Class"),color.r,color.g,color.b)
            end
        end
    end
end
local function refreshWho()
    if not enabled then return end
    if not WhoFrame or not WhoFrame:IsVisible() then return end
    local zoneNow=GetRealZoneText()
    local showZone=UIDropDownMenu_GetSelectedID(WhoFrameDropDown)==1
    local count=GetNumWhoResults()
    for i=1,WHOS_TO_DISPLAY or 17 do
        local row=getglobal("WhoFrameButton"..i)
        if row and row:IsShown() and row.whoIndex and row.whoIndex<=count then
            local _,_,_,_,class,zone=GetWhoInfo(row.whoIndex)
            local color=classColor(class)
            local nameText=getglobal("WhoFrameButton"..i.."Name")
            local classText=getglobal("WhoFrameButton"..i.."Class")
            local zoneText=getglobal("WhoFrameButton"..i.."Variable")
            if color then
                tint(nameText,color.r,color.g,color.b)
                tint(classText,color.r,color.g,color.b)
            else
                restore(nameText)
                restore(classText)
            end
            if showZone then
                if zone and zoneNow and zone==zoneNow then
                    tint(zoneText,0,1,0)
                else
                    tint(zoneText,1,1,1)
                end
            else
                restore(zoneText)
            end
        end
    end
end
local originalWhoUpdate=WhoList_Update
if originalWhoUpdate then
    WhoList_Update=function()
        originalWhoUpdate()
        refreshWho()
    end
end
local hooks={}
local function hook(name,refresh)
    local original=getglobal(name)
    if original and not hooks[name] then
        hooks[name]=original
        setglobal(name,function(a,b,c,d)
            original(a,b,c,d)
            refresh()
        end)
    end
end
local function installHooks()
    hook("FriendsList_Update",refreshFriends)
    hook("GuildStatus_Update",refreshGuild)
    hook("RaidGroupFrame_Update",refreshRaid)
    hook("RaidGroupFrame_UpdateHealth",refreshRaid)
end
local function refreshAll()
    refreshWho()
    refreshFriends()
    refreshGuild()
    refreshRaid()
end
installHooks()
local watcher=CreateFrame("Frame")
watcher:RegisterEvent("ZONE_CHANGED_NEW_AREA")
watcher:RegisterEvent("ZONE_CHANGED")
watcher:RegisterEvent("ADDON_LOADED")
watcher:RegisterEvent("PLAYER_LOGIN")
watcher:SetScript("OnEvent",function()
    if event=="PLAYER_LOGIN" then
        enabled=BigFace_ClassColorEnabled()
        if enabled and IsInGuild() then GuildRoster() end
    end
    installHooks()
    refreshAll()
end)
local function apply(v)
    enabled=v==1 or v==true
    if enabled then refreshAll() else
        for font in pairs(originalColors) do restore(font) end
        if FriendsListFrame and FriendsListFrame:IsVisible() and hooks.FriendsList_Update then hooks.FriendsList_Update() end
        if GuildFrame and GuildFrame:IsVisible() and hooks.GuildStatus_Update then hooks.GuildStatus_Update() end
        if RaidFrame and RaidFrame:IsVisible() and hooks.RaidGroupFrame_Update then hooks.RaidGroupFrame_Update() end
    end
end
ModManagement_RegisterCheckBox("染色相关","职业染色",nil,"ClassColor",1,apply)
apply(BigFace_GetModVariable("染色相关","ClassColor"))
end

-- 大脸信息条
do
local gap=16
local height=22
local padding=10
local root=CreateFrame("Frame","BigFaceInformationBar",UIParent)
root:SetWidth(1)
root:SetHeight(height)
root:SetPoint("TOP",UIParent,"TOP",0,0)
root:SetFrameStrata("MEDIUM")
local bg=root:CreateTexture(nil,"BACKGROUND")
bg:SetTexture(0,0,0,0.55)
local fadeWidth=40
local fadeLeft=root:CreateTexture(nil,"BACKGROUND")
fadeLeft:SetTexture(1,1,1,1)
fadeLeft:SetGradientAlpha("HORIZONTAL",0,0,0,0,0,0,0,0.55)
fadeLeft:SetWidth(fadeWidth)
fadeLeft:SetHeight(height)
local fadeRight=root:CreateTexture(nil,"BACKGROUND")
fadeRight:SetTexture(1,1,1,1)
fadeRight:SetGradientAlpha("HORIZONTAL",0,0,0,0.55,0,0,0,0)
fadeRight:SetWidth(fadeWidth)
fadeRight:SetHeight(height)
local center=CreateFrame("Button",nil,root)
center:SetHeight(height)
center:SetWidth(1)
center:SetPoint("CENTER",root,"CENTER",0,0)
local centerText=center:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
centerText:SetPoint("CENTER",center,"CENTER",0,0)
local lists={LEFT={},RIGHT={}}
local entries={}
local function layout()
    local ends={}
    for _,side in ipairs({"LEFT","RIGHT"}) do
        local prev=center
        local opposite=side=="LEFT" and "RIGHT" or "LEFT"
        local offset=side=="LEFT" and -gap or gap
        for _,entry in ipairs(lists[side]) do
            local frame=entry.frame
            if frame:IsShown() then
                frame:ClearAllPoints()
                frame:SetPoint(opposite,prev,side,offset,0)
                prev=frame
            end
        end
        ends[side]=prev
    end
    bg:ClearAllPoints()
    bg:SetPoint("TOPLEFT",ends.LEFT,"LEFT",-padding,height/2)
    bg:SetPoint("BOTTOMRIGHT",ends.RIGHT,"RIGHT",padding,-height/2)
    fadeLeft:ClearAllPoints()
    fadeLeft:SetPoint("RIGHT",bg,"LEFT",0,0)
    fadeRight:ClearAllPoints()
    fadeRight:SetPoint("LEFT",bg,"RIGHT",0,0)
end
function BigFace_InfoBar_Register(name,side,frame)
    if not name or entries[name] or not lists[side] or not frame or not frame.SetParent then return end
    for _,entry in pairs(entries) do if entry.frame==frame then return end end
    local entry={name=name,frame=frame,parent=frame:GetParent()}
    entries[name]=entry
    frame:SetParent(root)
    if side=="RIGHT" then
        local order={["一键驱散"]=1,["伤害统计"]=2,["仇恨统计"]=3}
        local rank=order[name]
        if rank then
            local insertAt=table.getn(lists.RIGHT)+1
            for i,existing in ipairs(lists.RIGHT) do
                if order[existing.name] and order[existing.name]>rank then
                    insertAt=i
                    break
                end
            end
            table.insert(lists.RIGHT,insertAt,entry)
        else
            table.insert(lists[side],entry)
        end
    else
        table.insert(lists[side],entry)
    end
    layout()
    return 1
end
function BigFace_InfoBar_Unregister(name)
    local entry=entries[name]
    if not entry then return end
    for _,list in pairs(lists) do
        for i,v in ipairs(list) do
            if v==entry then table.remove(list,i) break end
        end
    end
    entry.frame:Hide()
    entry.frame:ClearAllPoints()
    entry.frame:SetParent(entry.parent or UIParent)
    entries[name]=nil
    layout()
end
local function clickable(frame,label,action)
    frame:EnableMouse(true)
    frame:RegisterForClicks("LeftButtonUp")
    frame:SetScript("OnClick",action)
    local r,g,b=label:GetTextColor()
    frame:SetScript("OnEnter",function() label:SetTextColor(1,1,0.5) end)
    frame:SetScript("OnLeave",function() label:SetTextColor(r,g,b) end)
end
clickable(center,centerText,function() ToggleWorldMap() end)
local actions={
    ["耐久"]=function() ToggleCharacter("PaperDollFrame") end,
    ["好友"]=function() ToggleFriendsFrame(1) end,
    ["背包"]=function() ToggleBackpack() end,
    ["副本重置"]=function()
        BigFace_SetAutoResetInstances(BigFace_AutoResetEnabled() and 0 or 1)
        if ModManagementFrame and ModManagementFrame:IsVisible() then
            for i=1,20 do
                local check=getglobal("ModOptionCheckButton"..i)
                if check and check:IsShown() and check.mod=="ResetReload" and check.variable=="AutoResetInstances" then
                    check:SetChecked(BigFace_AutoResetEnabled() and 1 or 0)
                end
            end
        end
    end,
    ["自动交接任务"]=function()
        local mode=BigFace_GetModVariable("任务相关","AutoQuest") or 0
        BigFace_SetAutoQuestMode(math.mod(mode+1,3))
    end,
    ["任务通告"]=function()
        BigFace_SetQuestAnnouncer(BigFace_GetModVariable("任务相关","QuestAnnouncer")==1 and 0 or 1)
    end
}
local labels={}
local function add(name,side)
    local frame=CreateFrame(actions[name] and "Button" or "Frame",nil,root)
    frame:SetWidth(1)
    frame:SetHeight(height)
    local label=frame:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    label:SetPoint("CENTER",frame,"CENTER",0,0)
    labels[name]={frame=frame,label=label}
    if actions[name] then clickable(frame,label,actions[name]) end
    BigFace_InfoBar_Register(name,side,frame)
end
local function set(name,value)
    local item=labels[name]
    item.label:SetText(value)
    item.frame:SetWidth(math.max(1,item.label:GetStringWidth()))
end
-- Register from the center outward.
add("好友","LEFT")
add("时间","LEFT")
add("延迟","LEFT")
add("FPS","LEFT")
add("耐久","LEFT")
add("背包","RIGHT")
add("金钱","RIGHT")
add("任务通告","LEFT")
add("自动交接任务","LEFT")
add("副本重置","LEFT")
local function tooltip(name,title,description)
    local item=labels[name]
    item.frame:SetScript("OnEnter",function()
        GameTooltip:SetOwner(item.frame,"ANCHOR_BOTTOM")
        GameTooltip:SetText(title,0,1,0)
        GameTooltip:AddLine(description(),0,1,0)
        GameTooltip:Show()
    end)
    item.frame:SetScript("OnLeave",function() GameTooltip:Hide() end)
end
local questModes={[0]="关闭",[1]="单个任务",[2]="全部任务"}
tooltip("副本重置","自动重置副本",function()
    return "当前:"..(BigFace_AutoResetEnabled() and "开启" or "关闭")
end)
tooltip("自动交接任务","自动交接任务",function()
    return "当前:"..(questModes[BigFace_GetModVariable("任务相关","AutoQuest")] or "关闭")
end)
tooltip("任务通告","任务通告",function()
    return "当前:"..(BigFace_GetModVariable("任务相关","QuestAnnouncer")==1 and "开启" or "关闭")
end)
local tip=CreateFrame("GameTooltip","BigFaceInfoDurabilityTooltip",UIParent,"GameTooltipTemplate")
local function durability()
    local current,maximum=0,0
    for slot=1,19 do
        local a,b
        if GetInventoryItemDurability then
            a,b=GetInventoryItemDurability(slot)
        elseif GetInventoryItemLink("player",slot) then
            tip:SetOwner(UIParent,"ANCHOR_NONE")
            tip:ClearLines()
            tip:SetInventoryItem("player",slot)
            for i=1,tip:NumLines() do
                local line=getglobal("BigFaceInfoDurabilityTooltipTextLeft"..i)
                local value=line and line:GetText()
                if value and (string.find(value,"耐久") or string.find(value,"Durability")) then
                    local _,_,x,y=string.find(value,"(%d+)%s*/%s*(%d+)")
                    a,b=tonumber(x),tonumber(y)
                    if b then break end
                end
            end
            tip:Hide()
        end
        if a and b and b>0 then current=current+a maximum=maximum+b end
    end
    if maximum==0 then return "--" end
    return math.floor(current*100/maximum+0.5).."%"
end
local coords="--,--"
local currentMap
function BigFace_InfoBar_RefreshQuest()
    local mode=BigFace_GetModVariable("任务相关","AutoQuest") or 0
    local announce=BigFace_GetModVariable("任务相关","QuestAnnouncer")==1
    set("自动交接任务",(mode==0 and "|cff00ff66" or "|cffffff00").."任:"..(mode==0 and "关" or mode==1 and "单" or "全").."|r")
    set("任务通告",(announce and "|cffffff00" or "|cff00ff66").."通:"..(announce and "开" or "关").."|r")
    layout()
end
function BigFace_InfoBar_RefreshReset()
    local enabled=BigFace_AutoResetEnabled()
    set("副本重置",(enabled and "|cff00ff00" or "|cffff0066").."重置副本:"..(enabled and "开" or "关").."|r")
    layout()
end
local function refresh()
    BigFace_InfoBar_RefreshReset()
    BigFace_InfoBar_RefreshQuest()
    set("耐久","耐久 "..durability())
    set("FPS",math.floor(GetFramerate()+0.5).." FPS")
    local _,_,latency=GetNetStats()
    set("延迟",(latency or 0).."ms")
    local h,m=GetGameTime()
    set("时间",string.format("%02d:%02d",h or 0,m or 0))
    local online=0
    for i=1,GetNumFriends() do
        local _,_,_,_,connected=GetFriendInfo(i)
        if connected then online=online+1 end
    end
    set("好友","好友 "..online)
    local total,used=0,0
    for bag=0,4 do
        local count=GetContainerNumSlots(bag) or 0
        total=total+count
        for slot=1,count do
            if GetContainerItemLink(bag,slot) then used=used+1 end
        end
    end
    set("背包","背包 "..used.."/"..total)
    local money=GetMoney() or 0
    set("金钱",string.format("|cffffd700%d金|r |cffc7c7cf%d银|r |cffeda55f%d铜|r",math.floor(money/10000),math.mod(math.floor(money/100),100),math.mod(money,100)))
    local zone=GetRealZoneText() or ""
    if not WorldMapFrame or not WorldMapFrame:IsVisible() then
        SetMapToCurrentZone()
        currentMap=GetMapInfo()
    end
    if currentMap and GetMapInfo()==currentMap then
        local x,y=GetPlayerMapPosition("player")
        if x and y and (x>0 or y>0) then coords=string.format("%.1f, %.1f",x*100,y*100) end
    end
    centerText:SetText(zone.." ("..coords..")")
    center:SetWidth(math.max(1,centerText:GetStringWidth()))
    layout()
end
local elapsed=0
root:SetScript("OnUpdate",function()
    elapsed=elapsed+arg1
    if elapsed>=1 then elapsed=0 refresh() else layout() end
end)
local function apply(v)
    if v==1 or v==true then root:Show() refresh() else root:Hide() end
end
ModManagement_RegisterMod("大脸信息条","Interface\\Icons\\INV_Misc_Note_01","大脸信息条","",nil)
ModManagement_RegisterCheckBox("大脸信息条","显示信息条",nil,"InfoBar",1,apply)
apply(BigFace_GetModVariable("大脸信息条","InfoBar"))
end

end
