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

