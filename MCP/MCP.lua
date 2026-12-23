UIPanelWindows["MCP_AddonList"] = { area = "center", pushable = 0, whileDead = 1 };
local MCP_BLIZZARD_ADDONS = { 
	"Blizzard_AuctionUI",
	"Blizzard_BattlefieldMinimap",
	"Blizzard_BindingUI",
	"Blizzard_CraftUI",
	"Blizzard_InspectUI",
	"Blizzard_MacroUI",
	"Blizzard_RaidUI",
	"Blizzard_TalentUI",
	"Blizzard_TradeSkillUI",
	"Blizzard_TrainerUI",
};
local MCP_BLIZZARD_ADDONS_TITLES = { 
	"Blizzard: Auction",
	"Blizzard: Battlefield Minimap",
	"Blizzard: Binding",
	"Blizzard: Craft",
	"Blizzard: Inspect",
	"Blizzard: Macro",
	"Blizzard: Raid",
	"Blizzard: Talent",
	"Blizzard: Trade Skill",
	"Blizzard: Trainer",
};
local MCP_old_LoadAddOn = nil;
local scroll, child, bar, target
local rows = {}


local function MCP_new_LoadAddOn(name)
	if (not IsAddOnLoaded(name) and MCP_Config and MCP_Config.refusetoload and MCP_Config.refusetoload[name]) then
		return nil, "REFUSE_TO_LOAD";
	else
		return MCP_old_LoadAddOn(name);
	end
end

function MCP_OnLoad()
	MCP_old_LoadAddOn = LoadAddOn;
	LoadAddOn = MCP_new_LoadAddOn;

end

function MCP_AddonList_Enable(index,enabled)
	if (type(index) == "number") then
		if (enabled) then
			EnableAddOn(index)
		else
			DisableAddOn(index)
		end
	else
		if (enabled) then
			if (MCP_Config and MCP_Config.refusetoload) then
				MCP_Config.refusetoload[index] = nil;
			end
		else
			if (not MCP_Config) then MCP_Config = {}; end
			if (not MCP_Config.refusetoload) then MCP_Config.refusetoload = {}; end
			MCP_Config.refusetoload[index] = true;
		end
	end
	MCP_AddonList_OnShow();
end

function MCP_AddonList_LoadNow(index)
	UIParentLoadAddOn(index);
	MCP_AddonList_OnShow();
end

function MCP_AddonList_OnShow()
	local function setSecurity (obj, idx)
		local width,iconWidth = 64,16;
		local increment = iconWidth/width;
		local left = (idx-1)*increment;
		local right = idx*increment;
		obj:SetTexCoord(left, right, 0, 1);
	end

	local numAddons = GetNumAddOns();
	local origNumAddons = numAddons;
	numAddons = numAddons + table.getn(MCP_BLIZZARD_ADDONS);
	if not scroll then return end
	local height = math.max(410, numAddons * 20 + 5)
	child:SetHeight(height)
	scroll:UpdateScrollChildRect()
	local range = math.max(0, height - 410)
	target = nil
	bar:SetMinMaxValues(0, range)
	bar:SetValue(math.min(bar:GetValue(), range))
	scroll:SetVerticalScroll(bar:GetValue())
	if range > 0 then bar:Show() else bar:Hide() end
	for i = 1, math.max(numAddons, table.getn(rows)) do
		local obj = rows[i]
		if not obj then
			obj = CreateFrame("Button", "MCP_AddonListEntry"..i, child, "MCP_AddonListEntryTemplate")
			obj:SetPoint("TOPLEFT", child, "TOPLEFT", 12, -9-(i-1)*20)
			rows[i] = obj
		end
		local addonIdx = i;
		if (addonIdx > numAddons) then
			obj:Hide();
			obj.addon = nil;
		else
			obj:Show();
			local titleText = getglobal("MCP_AddonListEntry"..i.."Title");
			local status = getglobal("MCP_AddonListEntry"..i.."Status");
			local checkbox = getglobal("MCP_AddonListEntry"..i.."Enabled");
			local securityIcon = getglobal("MCP_AddonListEntry"..i.."SecurityIcon");
			local loadnow = getglobal("MCP_AddonListEntry"..i.."LoadNow");

			local name, title, notes, enabled, loadable, reason, security;
			if (addonIdx > origNumAddons) then
				name = MCP_BLIZZARD_ADDONS[(addonIdx-origNumAddons)];
				obj.addon = name;
				title = MCP_BLIZZARD_ADDONS_TITLES[(addonIdx-origNumAddons)];
				notes = "";
				if (MCP_Config and MCP_Config.refusetoload and MCP_Config.refusetoload[name]) then
					enabled = nil;
					loadable = nil;
					reason = "WILL_NOT_LOAD";
				else
					enabled = 1;
					loadable = 1;
				end
				if (IsAddOnLoaded(name)) then
					reason = "LOADED";
					loadable = 1;
				end
				security = "SECURE";
			else
				name, title, notes, enabled, loadable, reason, security = GetAddOnInfo(addonIdx);
				obj.addon = addonIdx;
			end
			obj.tooltipTitle = title or name
			obj.tooltipNotes = notes
			local loaded = IsAddOnLoaded(name);
			local ondemand = IsAddOnLoadOnDemand(name);
			if (loadable) then
				titleText:SetTextColor(1,0.78,0);
			elseif (enabled and reason ~= "DEP_DISABLED") then
				titleText:SetTextColor(1,0.1,0.1);
			else
				titleText:SetTextColor(0.5,0.5,0.5);
			end
			if (title) then
				titleText:SetText(title);
			else
				titleText:SetText(name);
			end
			if (name == "MCP") then
				checkbox:Hide();
			else
				checkbox:Show();
				checkbox:SetChecked(enabled);
			end
			if (security == "SECURE") then
				setSecurity(securityIcon,1);
			elseif (security == "INSECURE") then
				setSecurity(securityIcon,2);
			elseif (security == "BANNED") then
				setSecurity(securityIcon,3);
			end
			if (reason) then
				status:SetText(getglobal("MCP_ADDON_"..reason) or getglobal("ADDON_"..reason) or reason);
			elseif (loaded) then
				status:SetText(TEXT(MCP_ADDON_LOADED));
			elseif (ondemand) then
				status:SetText(MCP_LOADED_ON_DEMAND);
			else
				status:SetText("");
			end
			if (not loaded and enabled and ondemand) then
				loadnow:Show();
			else
				loadnow:Hide();
			end
		end

	end
end




function MCP_TooltipShow(index)
    if not index then return end
    GameTooltip:SetOwner(this, "ANCHOR_BOTTOMLEFT")
    GameTooltip:AddLine(this.tooltipTitle)
    GameTooltip:AddLine(this.tooltipNotes or MCP_NO_NOTES)
    GameTooltip:Show()
end

function MCP_SetAll(enabled)
    for i = 1, GetNumAddOns() do
        local name, _, _, active = GetAddOnInfo(i)
        if enabled and not active then EnableAddOn(i)
        elseif not enabled and active and name ~= "MCP" then DisableAddOn(i) end
    end
    MCP_AddonList_OnShow()
end

function MCP_SetupScroll()
    scroll = MCP_AddonList_ScrollFrame
    child = CreateFrame("Frame", "MCP_ListContent", scroll)
    child:SetWidth(534)
    child:SetHeight(410)
    scroll:SetScrollChild(child)
    bar = CreateFrame("Slider", "MCP_ListBar", MCP_AddonList, "UIPanelScrollBarTemplate")
    bar:SetPoint("TOPLEFT", scroll, "TOPRIGHT", 5.5, -16)
    bar:SetPoint("BOTTOMLEFT", scroll, "BOTTOMRIGHT", 5.5, 16)
    bar:SetMinMaxValues(0, 0)
    bar:SetValueStep(1)
    bar:SetScript("OnValueChanged", function() scroll:SetVerticalScroll(arg1) end)
    bar:SetScript("OnMouseDown", function() target = nil end)
    scroll:SetScript("OnUpdate", function()
        if not target then return end
        local current = bar:GetValue()
        local delta = target - current
        if math.abs(delta) <= 1 then
            bar:SetValue(target)
            target = nil
        else
            local step = math.max(1, math.abs(delta) * math.min(1, arg1 * 18))
            if delta < 0 then step = -step end
            bar:SetValue(current + step)
        end
    end)
    local function wheel()
        local low, high = bar:GetMinMaxValues()
        target = math.max(low, math.min(high, (target or bar:GetValue()) - arg1 * 60))
    end

    scroll:EnableMouseWheel(1)
    scroll:SetScript("OnMouseWheel", wheel)
    MCP_AddonList:EnableMouseWheel(1)
    MCP_AddonList:SetScript("OnMouseWheel", wheel)
end

local login = CreateFrame("Frame")
login:RegisterEvent("PLAYER_LOGIN")
login:SetScript("OnEvent", function()
    login:UnregisterEvent("PLAYER_LOGIN")
    MCP_Config = MCP_Config or {}
    local icon = MCP_CreateMapButton("MCP", "Interface\\Icons\\INV_Misc_Gear_01", "插件管理器")
    MCP_EnableMapPosition(icon, MCP_Config, 225)
    icon:SetScript("OnClick", function()
        if MCP_AddonList:IsVisible() then HideUIPanel(MCP_AddonList)
        else ShowUIPanel(MCP_AddonList) end
    end)
end)
