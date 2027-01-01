function EUF_GetPercentColor(value, valueMax)
	local r = 0;
	local g = 1;
	local b = 0;
	if (value and valueMax) then
		local valuePercent =  tonumber(value) / tonumber(valueMax);
		if (valuePercent >= 0 and valuePercent <= 1) then
			if (valuePercent > 0.5) then
				r = (1.0 - valuePercent) * 2;
				g = 1.0;
			else
				r = 1.0;
				g = valuePercent * 2;
			end;
		end;
	end;
	if r < 0 then
		r = 0;
	end;
	if g < 0 then
		g = 0;
	end;
	if b < 0 then
		b = 0;
	end;
	if r > 1 then
		r = 1;
	end;
	if g > 1 then
		g = 1;
	end;
	if b > 1 then
		b = 1;
	end;	
	return r, g, b;
end;

-- Shared name fitting for target and target-of-target.
local EUF_NameMeasure = UIParent:CreateFontString(nil, "OVERLAY")
EUF_NameMeasure:Hide()
local EUF_NameFitCache = {}
function EUF_FitUnitName(label, name, availableWidth)
 name = name or ""
 local width = math.min(label:GetWidth(), availableWidth) - 2
 if width <= 0 then return end
 local font, oldSize, flags = label:GetFont()
 if not font then return end
 local cache = EUF_NameFitCache[label]
 if cache and cache.name == name and cache.width == width and cache.font == font and cache.size == oldSize and cache.flags == flags then return end
 local size = 20
 EUF_NameMeasure:SetFont(font, size, flags or "")
 EUF_NameMeasure:SetText(name)
 while size > 1 and EUF_NameMeasure:GetStringWidth() > width do
  size = size - 1
  EUF_NameMeasure:SetFont(font, size, flags or "")
 end
 label:SetFont(font, size, flags or "")
 if label == TargetName then
  label:SetHeight(17)
 else
  label:SetHeight(size + 2)
 end
 label:SetJustifyH("CENTER")
 label:SetText(name)
 EUF_NameFitCache[label] = {name=name, width=width, font=font, size=size, flags=flags}
end
