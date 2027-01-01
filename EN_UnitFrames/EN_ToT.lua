function ETT_OnUpdate()
	if UnitIsVisible("targettarget") then
		ETT_TargetTargetFrame:Show();
	else
		ETT_TargetTargetFrame:Hide();
	end
end;

function ETT_TargetTargetFrame_OnUpdate()
	EUF_FitUnitName(ETT_TargetTargetFrameName, UnitName("targettarget"), ETT_TargetTargetFrameHealthBar:GetWidth());
	local level=UnitLevel("targettarget");
	ETT_TargetTargetFrameLevel:SetText(level and level>0 and level or "??");
	local _,class=UnitClass("targettarget");
	if UnitIsPlayer("targettarget") and class and EUF_SetPortraitTexture then
		EUF_SetPortraitTexture(ETT_TargetTargetFrameClassIcon,class);
		ETT_TargetTargetFrameClassIcon:Show();
		ETT_TargetTargetFrameClassBorder:Show();
	else
		ETT_TargetTargetFrameClassIcon:Hide();
		ETT_TargetTargetFrameClassBorder:Hide();
	end;

	local color = ManaBarColor[UnitPowerType("targettarget")] or ManaBarColor[0];
	ETT_TargetTargetFrameManaBar:SetStatusBarColor(color.r, color.g, color.b);

	SetPortraitTexture(ETT_TargetTargetFramePortrait, "targettarget");

	if UnitHealthMax("targettarget") == 0 then
		ETT_TargetTargetFrameHealthBar:SetValue(0);
		ETT_TargetTargetFrameHealthBarPercent:SetText("");
	else
		local hp = UnitHealth("targettarget") / UnitHealthMax("targettarget") * 100;
		ETT_TargetTargetFrameHealthBar:SetValue(hp);
		ETT_TargetTargetFrameHealthBarPercent:SetText(math.floor(hp).."%");
		if EUF_GetPercentColor then ETT_TargetTargetFrameHealthBar:SetStatusBarColor(EUF_GetPercentColor(UnitHealth("targettarget"),UnitHealthMax("targettarget"))) end;
	end;
	if UnitManaMax("targettarget") == 0 then
		ETT_TargetTargetFrameManaBar:SetValue(0);
		ETT_TargetTargetFrameManaBarPercent:SetText("");
	else
		local mp = UnitMana("targettarget") / UnitManaMax("targettarget") * 100;
		ETT_TargetTargetFrameManaBar:SetValue(mp);
		ETT_TargetTargetFrameManaBarPercent:SetText(math.floor(mp).."%");
	end;
end;
