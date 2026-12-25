--[[

	File containing localized strings
	for Simplified Chinese and English versions, defaults to English

]]

local localization_loader = getglobal("SC_Localization_"..GetLocale())
if( localization_loader ) then localization_loader()
else
	-- Chinese localized variables (supplied fallback)
	-- general
	SC_Localization_zhCN()
end

localization_loader = nil
