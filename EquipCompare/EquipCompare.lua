--
-- EquipCompare by Legorol
-- Version: 2.6.1
--
-- Equipment comparison tooltips, not just at the merchant. If you hover over
-- any item in places like your bag, quest reward page or loot window, you
-- get a comparison tooltip showing the item of that type that you currently
-- have equipped.
--
--
-- Global variables
--

-- Configuration values
EquipCompare_Enabled = true;

-- Values for private use
EquipCompare_Recheck = true;
EquipCompare_Protected = false;
EquipCompare_GameTooltip_Owner = nil;
EquipCompare_TargetTooltip = nil;

EquipCompare_ItemTypes = {
	[INVTYPE_WEAPONMAINHAND] = 16, -- Main Hand
	[INVTYPE_2HWEAPON] = 16, -- Two-Hand
	[INVTYPE_WEAPON] = 16, -- One-Hand
	[INVTYPE_WEAPON.."_other"] = 17, -- One-Hand_other
	[INVTYPE_SHIELD] = 17, -- Off Hand
	[INVTYPE_WEAPONOFFHAND] = 17, -- Off Hand
	[INVTYPE_HOLDABLE] = 17, -- Held In Off-hand
	[INVTYPE_HEAD] = 1, -- Head
	[INVTYPE_WAIST] = 6, -- Waist
	[INVTYPE_SHOULDER] = 3, -- Shoulder
	[INVTYPE_LEGS] = 7, -- Legs
	[INVTYPE_CLOAK] = 15, -- Back
	[INVTYPE_FEET] = 8, -- Feet
	[INVTYPE_CHEST] = 5, -- Chest
	[INVTYPE_ROBE] = 5, -- Chest
	[INVTYPE_WRIST] = 9, -- Wrist
	[INVTYPE_HAND] = 10, -- Hands
	[INVTYPE_RANGED] = 18, -- Ranged
	[INVTYPE_BODY] = 4, -- Shirt
	[INVTYPE_TABARD] = 19, -- Tabard
	[INVTYPE_FINGER] = 11, -- Finger
	[INVTYPE_FINGER.."_other"] = 12, -- Finger_other
	[INVTYPE_NECK] = 2, -- Neck
	[INVTYPE_TRINKET] = 13, -- Trinket
	[INVTYPE_TRINKET.."_other"] = 14, -- Trinket_other
	[INVTYPE_WAND] = 18, -- Wand
	[INVTYPE_GUN] = 18, -- Gun
	[INVTYPE_GUNPROJECTILE] = 0, -- Projectile
	[INVTYPE_BOWPROJECTILE] = 0 -- Projectile
};




--
-- XML Event handlers
--

local Hook_OnTooltipCleared
function EquipCompare_OnTooltipCleared()
	if ( EquipCompare_Enabled ) then
		if ( not EquipCompare_Protected ) then
			EquipCompare_Recheck = true;
		end
	end

	if (Hook_OnTooltipCleared) then
		Hook_OnTooltipCleared();
	end
end

function EquipCompare_OnLoad()

	Hook_OnTooltipCleared = GameTooltip:GetScript("OnTooltipCleared");
	GameTooltip:SetScript("OnTooltipCleared", EquipCompare_OnTooltipCleared);

	-- Override GameTooltip.SetOwner so we can know who the owner is
	local orig_GameTooltip_SetOwner = GameTooltip.SetOwner;
	function GameTooltip.SetOwner(...)
		if (arg.n>1) then
			EquipCompare_GameTooltip_Owner = arg[2];
		end
		return orig_GameTooltip_SetOwner(unpack(arg));
	end
end


function EquipCompare_OnUpdate()
	if EquipCompare_UpdateUsabilityColor then EquipCompare_UpdateUsabilityColor(); end
	if ( not EquipCompare_Enabled ) then
		return;
	end
	
	-- If we currently have a target that has since become
	-- hidden, hide the comparison tooltips too.
	if ( EquipCompare_TargetTooltip and
	     not EquipCompare_TargetTooltip:IsVisible() ) then
		EquipCompare_Recheck = true;
		EquipCompare_TargetTooltip = nil;
		EquipCompare_HideTips();
	end
	
	if ( not EquipCompare_Recheck or not ((GameTooltip and GameTooltip:IsVisible()) or (ItemRefTooltip and ItemRefTooltip:IsVisible())) ) then
	 	return;
	end
	
	EquipCompare_ShowCompare();
end

function EquipCompare_Toggle(toggle)
	if ( toggle == 0 ) then toggle = false; end
	if toggle == 1 then toggle = true; end
	-- turn on
	if ( toggle and not EquipCompare_Enabled ) then
		EquipCompare_Enabled = true;
		EquipCompare_Recheck = true;
	end
	-- turn off
	if ( not toggle and EquipCompare_Enabled ) then
		EquipCompare_Enabled = false;
		EquipCompare_HideTips();
	end
end

function EquipCompare_HideTips()
	ComparisonTooltip1:Hide();
	ComparisonTooltip2:Hide();
end


-- This function is called on every OnUpdate. This is the only way to detect if a
-- game tooltip has been displayed, without overriding FrameXML files.
-- So that this function doesn't hog resources, the EquipCompare_Recheck flag is
-- set to false, until the game tooltip changes.
function EquipCompare_ShowCompare()
	--
	-- Local functions
	--
	
	-- Add a label at the top of the tooltip saying "Currently Equipped"
	local function AddLabel(tooltip, slot)
		--local i,textLeft,textRight,textAboveLeft,textAboveRight;
		
		if (not tooltip or not tooltip:IsVisible()) then
			return;
		end
		
		local tLabel = getglobal(tooltip:GetName().."TextLeft0");
		local suffix = ({[11]="手指1",[12]="手指2",[13]="饰品1",[14]="饰品2"})[slot];
		if suffix then
			tLabel:SetText("|cffff00ff目前装备:"..suffix.."|r");
		else
			tLabel:SetText(EQUIPCOMPARE_EQUIPPED_LABEL);
		end
		tLabel:SetTextColor(0.5, 0.5, 0.5);
		tLabel:Show();
		
		tooltip:AddLine(" ");
		tooltip:Show();
	end
	
	-- Display a comparison tooltip and set its contents to currently equipped item
	-- occupying slotid
	local function SetComparisonItem(tip, slot, allowEmpty)
		tip:SetInventoryItem("player", slot);
		local link = GetInventoryItemLink("player", slot);
		if link and ShaguScore and ShaguScore.ItemScore then
			local _, _, itemLink = string.find(link, "(item:%d+:%d+:%d+:%d+)");
			local score, rarity;
			if itemLink then
				score = ShaguScore:ItemScore(itemLink, "player");
				local _, _, quality = GetItemInfo(itemLink);
				rarity = quality;
			end
			if score ~= nil and rarity then
				local r, g, b = GetItemQualityColor(rarity);
				tip:AddLine("装备评分: " .. score, r, g, b);
				tip:Show();
			end
		end
		if allowEmpty and slot > 0 and not GetInventoryItemLink("player", slot) and EquipCompareSettings and EquipCompareSettings.statDifference ~= false then
			tip:ClearLines();
			tip:AddLine("未装备", 1, 1, 1);
			tip:Show();
		end
	end

	local function ShowComparisonTooltip(parent, slotid)
		local leftAlign, donePlacing;
		
		
		-- Set contents of tooltip.
		
		-- Note: you can't set a tooltip's contents before specifying at least
		-- one point. Hence anchor it to whatever, even if you later change
		-- its placement.
		ComparisonTooltip1:SetOwner(parent, "ANCHOR_LEFT");
		SetComparisonItem(ComparisonTooltip1, slotid, true);
		AddLabel(ComparisonTooltip1, slotid);
		
		if ( not ComparisonTooltip1:IsVisible() ) then
			return;
		end;
		
		-- Set placement of tooltip
		
		leftAlign = false;
		if ( parent == GameTooltip and EquipCompare_GameTooltip_Owner and
			 EquipCompare_GameTooltip_Owner:GetName() and string.find(EquipCompare_GameTooltip_Owner:GetName(),"ContainerFrame") ) then
			leftAlign = true;
		end
		
		donePlacing = true;
		repeat
			ComparisonTooltip1:ClearAllPoints();
			if (leftAlign) then
				ComparisonTooltip1:SetPoint("TOPRIGHT", parent:GetName(), "TOPLEFT", 0, -10);
			else
				ComparisonTooltip1:SetPoint("TOPLEFT", parent:GetName(), "TOPRIGHT", 0, -10);
			end
			
			local left = ComparisonTooltip1:GetLeft();
			local right = ComparisonTooltip1:GetRight();
			
			if ( left and right ) then
				left, right = left - (right-left), right + (right-left);
			end
			
			-- If the comparison tooltip would be off the screen, place it on other 
			-- side instead. Only perform this check once to avoid endless loop.
			if ( donePlacing ) then
				if ( left and left<0 ) then
					leftAlign = false;
					donePlacing = false;
				elseif ( right and right>UIParent:GetRight() ) then
					leftAlign = true;
					donePlacing = false;
				end
			else
				donePlacing = true;
			end
		until donePlacing;
		
		return leftAlign;
	end
	
	--
	-- Main code of EquipCompare_ShowCompare starts here
	--
	
	
	local tooltip, ttext, itype, slotid, other, leftAlign;
	local i;
	
	-- Check which Tooltip we are intersted in, in order of priority
	if ( ItemRefTooltip and ItemRefTooltip:IsVisible() ) then
		tooltip = ItemRefTooltip;
	elseif ( GameTooltip and GameTooltip:IsVisible() ) then
		tooltip = GameTooltip;
	else
		-- None of our potential targets are visible
		return;
	end
	EquipCompare_TargetTooltip = tooltip;
	
	-- Start processing
	
	EquipCompare_Recheck = false;
	EquipCompare_HideTips();
	
	-- Special checks when we are attaching to GameTooltip.
	-- Some frames provide equipment comparison tooltips already, so we don't need to,
	-- which we detect via ShoppingTooltip1 already being visible. Also, we don't need
	-- comparison tooltips when over e.g. PaperDollFrame. This is all true unless there
	-- is some special-case reason to override the tooltips.
	if ( tooltip == GameTooltip ) then
			if ( ( PaperDollFrame:IsVisible() and MouseIsOver(PaperDollFrame) ) or
				 (TempEnchant1:IsVisible() and MouseIsOver(TempEnchant1)) or
				 (TempEnchant2:IsVisible() and MouseIsOver(TempEnchant2)) ) then
				return;
			end
	end
	
	-- Infer the type of the item from one of the 2nd to 5th line of its tooltip description
	-- Match this type against the appropriate slot
	slotid = nil;
	i = 2;
	repeat
		ttext = getglobal(tooltip:GetName().."TextLeft"..i);
		if ( ttext and ttext:IsVisible() ) then
			itype = ttext:GetText();
			if ( itype ) then
				slotid = EquipCompare_ItemTypes[itype];
			end
		end
		i = i + 1;
	until (slotid or i > 5)
	
	if ( slotid ) then
		if tooltip == GameTooltip then
			if ShoppingTooltip1 and ShoppingTooltip1:IsVisible() then ShoppingTooltip1:Hide(); end
			if ShoppingTooltip2 and ShoppingTooltip2:IsVisible() then ShoppingTooltip2:Hide(); end
		end
		-- Whilst we are in the process of displaying additional tooltips, we don't
		-- want to reset the EquipCompare_Recheck flag. This protection is necessary
		-- because calling SetOwner or SetxxxItem on any tooltip causes a
		-- CLEAR_TOOLTIP event.
	    EquipCompare_Protected = true;
		
		-- In case money line is visible on GameTooltip, must protect it by overriding
		-- GameTooltip_ClearMoney. This is because calling SetOwner or SetxxxItem on
		-- any tooltip causes money line of GameTooltip to be cleared.
		local oldFunction = GameTooltip_ClearMoney;
		GameTooltip_ClearMoney = function() end;
		
		-- Display a comparison tooltip and set its contents to currently equipped item
		leftAlign = ShowComparisonTooltip(tooltip, slotid);
		
		other = false;
		-- If this is an item that can go into multiple slots, display additional
		-- tooltips as appropriate
		if ( itype == INVTYPE_FINGER ) then
			other = EquipCompare_ItemTypes[INVTYPE_FINGER.."_other"];
		end
		if ( itype == INVTYPE_TRINKET ) then
			other = EquipCompare_ItemTypes[INVTYPE_TRINKET.."_other"];
		end
		if ( itype == INVTYPE_WEAPON ) then
			other = EquipCompare_ItemTypes[INVTYPE_WEAPON.."_other"];
		end
		
		if ( itype == INVTYPE_2HWEAPON ) then
			other = EquipCompare_ItemTypes[INVTYPE_SHIELD];
		end
		
		if ( other ) then
			if ( ComparisonTooltip1:IsVisible() ) then
				-- First set the contents of the 2nd tooltip.
				-- Note that we must use either at least an anchor or SetPoint
				-- to be able to set the contents.
				ComparisonTooltip2:SetOwner(ComparisonTooltip1, "ANCHOR_LEFT");
				SetComparisonItem(ComparisonTooltip2, other, itype ~= INVTYPE_2HWEAPON);
				AddLabel(ComparisonTooltip2, other);
				
				if ( ComparisonTooltip2:IsVisible() ) then
					-- Now place it in its rightful place
					ComparisonTooltip2:ClearAllPoints();
					if ( leftAlign ) then
						ComparisonTooltip1:ClearAllPoints();
						ComparisonTooltip2:SetPoint("TOPRIGHT", tooltip:GetName(), "TOPLEFT", 0, -10);
						ComparisonTooltip1:SetPoint("TOPRIGHT", "ComparisonTooltip2", "TOPLEFT", 0, 0);
					else
						ComparisonTooltip2:SetPoint("TOPLEFT", "ComparisonTooltip1", "TOPRIGHT", 0, 0);
					end
				end
			else
				leftAlign = ShowComparisonTooltip(tooltip, other);
			end
		end
		
		if EquipCompare_ShowStatDifference then
			if itype == INVTYPE_2HWEAPON and ComparisonTooltip2:IsVisible() then
				EquipCompare_ShowStatDifference(tooltip, ComparisonTooltip1, ComparisonTooltip2);
			else
				EquipCompare_ShowStatDifference(tooltip, ComparisonTooltip1);
				EquipCompare_ShowStatDifference(tooltip, ComparisonTooltip2);
			end
		end

		-- Include the header in the final tooltip width.
		for _,tip in ipairs({ComparisonTooltip1,ComparisonTooltip2}) do
			if tip:IsVisible() then
				local label=getglobal(tip:GetName().."TextLeft0");
				local width=label:GetStringWidth()+20;
				if tip:GetWidth()<width then tip:SetWidth(width); end
                -- Reflow every visible row after all native and appended text is present.
                local offset=10;
                for row=0,64 do
                    local left=getglobal(tip:GetName().."TextLeft"..row);
                    local right=getglobal(tip:GetName().."TextRight"..row);
                    local height=0;
                    if left and left:IsShown() then
                        left:ClearAllPoints();
                        left:SetPoint("TOPLEFT",tip,"TOPLEFT",10,-offset);
                        height=math.max(height,left:GetHeight() or 0);
                        if left.GetStringHeight then height=math.max(height,left:GetStringHeight() or 0); end
                    end
                    if right and right:IsShown() then
                        right:ClearAllPoints();
                        right:SetPoint("TOPRIGHT",tip,"TOPRIGHT",-10,-offset);
                        height=math.max(height,right:GetHeight() or 0);
                        if right.GetStringHeight then height=math.max(height,right:GetStringHeight() or 0); end
                    end
                    if height>0 then offset=offset+height+2; end
                end
                tip:SetHeight(offset+8);
			end
		end

		-- Final placement must follow AddLine/Show, which can resize and reanchor tooltips.
		if ComparisonTooltip1:IsVisible() then
			local near = ComparisonTooltip1;
			local far = nil;
			if ComparisonTooltip2:IsVisible() then
				if leftAlign then
					near = ComparisonTooltip2;
					far = ComparisonTooltip1;
				else
					far = ComparisonTooltip2;
				end
			end
			local point = leftAlign and "TOPRIGHT" or "TOPLEFT";
			local relativePoint = leftAlign and "TOPLEFT" or "TOPRIGHT";
			near:ClearAllPoints();
			near:SetPoint(point, tooltip:GetName(), relativePoint, 0, 0);
			if far then
				far:ClearAllPoints();
				far:SetPoint(point, near:GetName(), relativePoint, 0, 0);
			end
		end

        -- Keep the final comparison tooltip inside the screen.
        for _,tip in ipairs({ComparisonTooltip1,ComparisonTooltip2}) do
            if tip:IsVisible() then
                local left,right,top,bottom=tip:GetLeft(),tip:GetRight(),tip:GetTop(),tip:GetBottom();
                local scale=tip:GetEffectiveScale()/UIParent:GetEffectiveScale();
                if left and right and top and bottom and scale>0 then
                    local screenWidth=UIParent:GetWidth()/scale;
                    local screenHeight=UIParent:GetHeight()/scale;
                    local margin=5/scale;
                    local x=math.max(margin,math.min(left,screenWidth-margin-(right-left)));
                    local y=math.min(screenHeight-margin,math.max(top,margin+(top-bottom)));
                    if x~=left or y~=top then
                        tip:ClearAllPoints();
                        tip:SetPoint("TOPLEFT",UIParent,"BOTTOMLEFT",x,y);
                    end
                end
            end
        end

		-- Restore GameTooltip_ClearMoney overriding.
		GameTooltip_ClearMoney = oldFunction;
		
		EquipCompare_Protected = false;
	end
end
