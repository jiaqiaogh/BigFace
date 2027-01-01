function ETT_OnUpdate()
	if UnitIsVisible("targettarget") then
		ETT_TargetTargetFrame:Show();
	else
		ETT_TargetTargetFrame:Hide();
	end
end;

function ETT_TargetTargetFrame_OnUpdate()
	ETT_TargetTargetFrameName:SetText(UnitName("targettarget"));

	local color = ManaBarColor[UnitPowerType("targettarget")];
	ETT_TargetTargetFrameManaBar:SetStatusBarColor(color.r, color.g, color.b);

	SetPortraitTexture(ETT_TargetTargetFramePortrait, "targettarget");

	if UnitHealthMax("targettarget") == 0 then
		ETT_TargetTargetFrameHealthBar:SetValue(0);
	else
		ETT_TargetTargetFrameHealthBar:SetValue(UnitHealth("targettarget") / UnitHealthMax("targettarget") * 100);
	end;
	if UnitManaMax("targettarget") == 0 then
		ETT_TargetTargetFrameManaBar:SetValue(0);
	else
		ETT_TargetTargetFrameManaBar:SetValue(UnitMana("targettarget") / UnitManaMax("targettarget") * 100);
	end;
end;
