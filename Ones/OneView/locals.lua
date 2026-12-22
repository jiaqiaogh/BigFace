--$Id: locals.lua 12749 2006-10-03 02:19:17Z kergoth $-- 

-- zhCN localization by hk2717
-- deDE localization by Gamefaq
-- koKR localization by Next96
-- frFR loacalization by Tazmanyak



if GetLocale() == "koKR" then 
	ONEVIEW_LOCALE_CONFIGMENU = "설정 메뉴" 
	ONEVIEW_LOCALE_CHARSELECT = "캐릭터 선택"
elseif GetLocale() == "frFR" then 
    ONEVIEW_LOCALE_CONFIGMENU = "Menu" 
    ONEVIEW_LOCALE_CHARSELECT = "Perso"
elseif GetLocale() == "zhCN" then 
    ONEVIEW_LOCALE_CONFIGMENU = "设置菜单" 
    ONEVIEW_LOCALE_CHARSELECT = "人物选择"
elseif GetLocale() == "deDE" then 
    ONEVIEW_LOCALE_CONFIGMENU = "Config-Men\195\188" 
    ONEVIEW_LOCALE_CHARSELECT = "Charakterauswahl"
else 
    ONEVIEW_LOCALE_CONFIGMENU = "Config Menu" 
    ONEVIEW_LOCALE_CHARSELECT = "Char Select"
end

