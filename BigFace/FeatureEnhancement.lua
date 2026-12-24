-- 功能目录：重置重载 2-24、119-122 行；BUFF判断 26-111、118 行；右键增强 126-180、114-117 行；NPC对话框居中 182-194 行；公共初始化 113-123、125-197 行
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

function BigFace_InitFeatureEnhancement()
ModManagement_RegisterMod("RightClickEnhance", "Interface\\Icons\\INV_Misc_Coin_01", "右键增强", "", nil)
ModManagement_RegisterCheckBox("RightClickEnhance", "邮件", nil, "Mail", 1, nil)
ModManagement_RegisterCheckBox("RightClickEnhance", "交易", nil, "Trade", 1, nil)
ModManagement_RegisterCheckBox("RightClickEnhance", "拍卖行", nil, "Auction", 1, nil)
ModManagement_RegisterMod("BuffQuery", "Interface\\Icons\\Spell_Holy_MagicalSentry", "BUFF判断", "", nil, "BigFaceBuffQueryHelp")
ModManagement_RegisterMod("ResetReload", "Interface\\Icons\\INV_Misc_Gear_01", "重置重载", "", nil)
ModManagement_RegisterButton("ResetReload", "重载界面", function() ReloadUI() end)
ModManagement_RegisterButton("ResetReload", "副本重置", function() ResetInstances() end)
BigFace_InitResetReload()
end

function BigFace_LoadFeatureEnhancement()
local originalUseContainerItem = UseContainerItem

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
    return originalUseContainerItem(bag, slot, onself)
end

UseContainerItem = BigFace_RightClickEnhance

local function reset(f) f:SetScript( "OnMouseDown", function() if arg1 == "LeftButton" and not this.isMoving then this:StartMoving() this.isMoving = true end end ) f:SetScript( "OnMouseUp", function() if arg1 == "LeftButton" and this.isMoving then this:StopMovingOrSizing() this.isMoving = false end end ) local original = f:GetScript("OnShow") f:SetScript( "OnShow", function() if original then original(f) end f:ClearAllPoints() f:SetPoint("CENTER", UIParent, "CENTER") end ) end

local active = false
ModManagement_RegisterCheckBox("InfoEnhancement", "NPC对话框居中", nil, "NPCCenter", 1, function(arg)
    if arg == 1 then
        if active then return end
        reset(FriendsFrame) reset(SpellBookFrame) reset(GossipFrame) reset(MerchantFrame) reset(QuestFrame) reset(QuestLogFrame) reset(TaxiFrame) reset(ItemTextFrame) reset(BattlefieldFrame)
        active = true
    elseif active then
        BigFace_SetModVariable("InfoEnhancement", "NPCCenter", 0)
        ReloadUI()
    end
end)

BigFace_CreateBuffQueryUI()
end
