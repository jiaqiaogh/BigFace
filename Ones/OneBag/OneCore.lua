--$Id: OneCore.lua 12749 2006-10-03 02:19:17Z kergoth $
-- Ones 2.0-2026.12.22 | Native core, WoW 1.12
OneCore = {modulePrototype = {}, modules = {}}
local translations = {OneBag = {}, OneCore = {}}
translations.OneBag["enUS"] = {
      ["Frame"]	= true,
      ["Frame Options"]	= true,
      ["Columns"]	= true,
      ["Sets the number of columns to use"]	= true,
      ["Scale"]	= true,
      ["Sets the scale of the frame"]	= true,
      ["Strata"]	= true,
      ["Sets the strata of the frame"]	= true,
      ["Alpha"]	= true,
      ["Sets the alpha of the frame"]	= true,
      ["Locked"]	= true,
      ["Toggles the ability to move the frame"]	= true,
      ["Clamped"]	= true,
      ["Toggles the ability to drag the frame off screen."]	= true,
      ["Bag Break"] = true,
      ["Sets wether to start a new row at the beginning of a bag."] = true,
      ["Vertical Alignment"] = true,
      ["Sets wether to have the extra spaces on the top or bottom."] = true,
      ["Top"] = true,
      ["Bottom"] = true,

      ["Show"]	= true,
      ["Various Display Options"]	= true,
      ["Counts"]	= true,
      ["Toggles showing the counts for special bags."]	= true,
      ["Direction"]	= true,
      ["Forward"]	= true,
      ["Toggles direction the bags are shown"]	= true,
      ["|cffff0000Reverse|r"]	= true,
      ["|cff00ff00Forward|r"]	= true,
      ["Ammo Bag"]	= true,
      ["Turns display of ammo bags on and off."]	= true,
      ["Soul Bag"]	= true,
      ["Turns display of soul bags on and off."]	= true,
      ["Profession Bag"]	= true,
      ["Turns display of profession bags on and off."]	= true,
      ["Backpack"] = true,
      ["Turns display of your backpack on and off."] = true,
      ["First Bag"] = true,
      ["Turns display of your first bag on and off."] = true,
      ["Second Bag"] = true,
      ["Turns display of your second bag on and off."] = true,
      ["Third Bag"] = true,
      ["Turns display of your third bag on and off."] = true,
      ["Fourth Bag"] = true,
      ["Turns display of your fourth bag on and off."] = true,
      ["Bags"] = true,		

      ["Colors"]	= true,
      ["Different color code settings."]	= true,
      ["Mouseover Color"]	= true,
      ["Changes the highlight color for when you mouseover a bag slot."]	= true,
      ["Ammo Bag Color"]	= true,
      ["Changes the highlight color for Ammo Bags."]	= true,
      ["Soul Bag Color"]	= true,
      ["Changes the highlight color for Soul Bags."]	= true,
      ["Profession Bag Color"]	= true,
      ["Changes the highlight color for Profession Bags."]	= true,
      ["Background Color"]	= true,
      ["Changes the background color for the frame."]	= true,
      ["Highlight Glow"]	= true,
      ["Turns hightlight glow on and off."]	= true,
      ["Rarity Coloring"]	= true,
      ["Turns rarity coloring on and off."]	= true,

      ["Reset"]	= true,
      ["Reset the different colors."]	= true,
      ["Mouseover Color"]	= true,
      ["Returns your mouseover color to the default."]	= true,
      ["Ammo Slot Color"]	= true,
      ["Returns your ammo slot color to the default."]	= true,
      ["Soul Slot Color"]	= true,
      ["Returns your soul slot color to the default."]	= true,
      ["Profession Slot Color"]	= true,
      ["Returns your profession slot color to the default."]	= true,
      ["Background"]	= true,
      ["Returns your frame background to the default."]	= true,

      ["Pick Locale"] = true, 
      ["Sets the locale to use.  Will not take effect until you reload your UI."] = true,

      ["%s ran in %s"]	= true,
      ["Checking if bag %s is open"]	= true,
      ["Opening bag %s"]	= true,
      ["Closing bag %s"]	= true,

      ["Normal used: %s, Soul used: %s, Prof used: %s, Ammo used %s, Ammo quantity %s."]	= true,
      ["%s/%s Slots"]	= true,
      ["%s/%s Ammo"]	= true,
      ["%s/%s Soul Shards"]	= true,
      ["%s/%s Profession Slots"]	= true,
      
      ["Menu"] = true ,
	  ["packup"] = true,
   }
translations.OneBag["zhCN"] = {
		["Frame"]	= "框体",
		["Frame Options"]	= "框体设置",
		["Columns"]	= "栏数",
		["Sets the number of columns to use"]	= "设置每行的背包格子数量",
		["Scale"]	= "缩放",
		["Sets the scale of the frame"]	= "设置框体缩放比例",
		["Strata"]	= "层级",
		["Sets the strata of the frame"]	= "设置框体显示优先级",
		["Alpha"]	= "透明度",
		["Sets the alpha of the frame"]	= "设置框体透明度",
		["Locked"]	= "锁定",
		["Toggles the ability to move the frame"]	= "切换是否锁定框体位置",
		["Clamped"]	= "限制",
		["Toggles the ability to drag the frame off screen."]	= "切换是否限制框体位置使其不能被拖动到屏幕边缘之外。",
		["Bag Break"] = "背包分隔",
		["Sets wether to start a new row at the beginning of a bag."] = "设置是否在背包的起始位置前增加一格。",
		["Vertical Alignment"] = "垂直对齐",
		["Sets wether to have the extra spaces on the top or bottom."] = "设置是否在顶端或底端显示额外的空间。",
		["Top"] = "顶端",
		["Bottom"] = "底端",
		
		["Show"]	= "显示",
		["Various Display Options"]	= "各种显示设置",
		["Counts"]	= "计数",
		["Toggles showing the counts for special bags."]	= "切换是否显示特殊背包的格子计数。",
		["Direction"]	= "方向",
		["Forward"]	= "正向",
		["Toggles direction the bags are shown"]	= "切换背包显示顺序",
		["|cffff0000Reverse|r"]	= "|cffff0000反向|r",
		["|cff00ff00Forward|r"]	= "|cff00ff00正向|r",
		["Ammo Bag"]	= "弹药袋",
		["Turns display of ammo bags on and off."]	= "切换是否显示弹药袋。",
		["Soul Bag"]	= "灵魂袋",
		["Turns display of soul bags on and off."]	= "切换是否显示灵魂袋。",
		["Profession Bag"]	= "专业袋",
		["Turns display of profession bags on and off."]	= "切换是否显示专业袋。",
		["Backpack"] = "背包",
		["Turns display of your backpack on and off."] = "切换是否显示背包。",
		["First Bag"] = "第一个包",
		["Turns display of your first bag on and off."] = "切换是否显示第一个包。",
		["Second Bag"] = "第二个包",
		["Turns display of your second bag on and off."] = "切换是否显示第二个包。",
		["Third Bag"] = "第三个包",
		["Turns display of your third bag on and off."] = "切换是否显示第三个包。",
		["Fourth Bag"] = "第四个包",
		["Turns display of your fourth bag on and off."] = "切换是否显示第四个包。",
		["Bags"] = "背包",		
		
		["Colors"]	= "颜色",
		["Different color code settings."]	= "各种颜色设置。",
		["Mouseover Color"]	= "鼠标悬浮颜色",
		["Changes the highlight color for when you mouseover a bag slot."]	= "变更鼠标悬浮于背包格子上时的高亮颜色。",
		["Ammo Bag Color"]	= "弹药袋颜色",
		["Changes the highlight color for Ammo Bags."]	= "变更弹药袋的高亮颜色。",
		["Soul Bag Color"]	= "灵魂袋颜色",
		["Changes the highlight color for Soul Bags."]	= "变更灵魂袋的高亮颜色。",
		["Profession Bag Color"]	= "专业袋颜色",
		["Changes the highlight color for Profession Bags."]	= "变更专业袋的高亮颜色。",
		["Background Color"]	= "背景颜色",
		["Changes the background color for the frame."]	= "变更框体背景颜色。",
		["Highlight Glow"]	= "高亮发光",
		["Turns hightlight glow on and off."]	= "开关高亮发光。",
		["Rarity Coloring"]	= "品质颜色",
		["Turns rarity coloring on and off."]	= "开关品质颜色。",
		
		["Reset"]	= "重置",
		["Reset the different colors."]	= "重置各种颜色设置",
		["Mouseover Color"]	= "鼠标悬浮颜色",
		["Returns your mouseover color to the default."]	= "重置鼠标悬浮颜色为默认设置。",
		["Ammo Slot Color"]	= "弹药格颜色",
		["Returns your ammo slot color to the default."]	= "重置弹药格颜色为默认设置。",
		["Soul Slot Color"]	= "灵魂格颜色",
		["Returns your soul slot color to the default."]	= "重置灵魂格颜色为默认设置。",
		["Profession Slot Color"]	= "专业格颜色",
		["Returns your profession slot color to the default."]	= "重置专业格颜色为默认设置。",
		["Background"]	= "背景",
		["Returns your frame background to the default."]	= "重置背景颜色为默认设置。",
		
		["Pick Locale"] = "选择语言",
		["%s ran in %s"]	= "%s运行于%s下",
		["Checking if bag %s is open"]	= "检测背包%s是否是打开状态",
		["Opening bag %s"]	= "打开背包%s",
		["Closing bag %s"]	= "关闭背包%s",
			
		["Normal used: %s, Soul used: %s, Prof used: %s, Ammo used %s, Ammo quantity %s."]	= "普通背包已用：%s，灵魂袋已用：%s，专业袋已用：%s，弹药袋已用：%s，弹药品质：%s。",
		["%s/%s Slots"]	= "%s/%s背包",
		["%s/%s Ammo"]	= "%s/%s弹药",
		["%s/%s Soul Shards"]	= "%s/%s灵魂碎片",
		["%s/%s Profession Slots"]	= "%s/%s专业袋",
        
		["Menu"] = "背包设置",
		["packup"] = "整理",
    }
translations.OneCore["enUS"] = {
      ["Quiver"]	= true,
      ["Soul Bag"]	= true,
      ["Container"]	= true,
      ["Bag"]	= true,
    }
translations.OneCore["zhCN"] = {
      ["Quiver"]	= "箭袋",
      ["Soul Bag"]	= "灵魂袋",
      ["Container"]	= "背包",
      ["Bag"]	    = "包裹",
   }
translations.OneCore["deDE"] = {
      ["Quiver"]	= "K\195\182cher",
      ["Soul Bag"]	= "Seelentasche",
      ["Container"]	= "Beh\195\164lter",
      ["Bag"]	    = "Beh\195\164lter",
   }
translations.OneCore["koKR"] = {
      ["Quiver"]	= "화살통",
      ["Soul Bag"]	= "영혼의 가방",
      ["Container"]	= "가방",
      ["Bag"]	    = "가방",
   }
translations.OneCore["frFR"] = {
     ["Quiver"]        = "Carquois",
     ["Soul Bag"]      = "Sac d'\195\162me",
     ["Container"]     = "Conteneur",
     ["Bag"]   = "Conteneur",
  }
translations.OneBank = {}
translations.OneBank["enUS"] = {
		["First Bag"]	= true,
		["Turns display of your first bag on and off."]	= true,
		["Second Bag"]	= true,
		["Turns display of your second bag on and off."]	= true,
		["Third Bag"]	= true,
		["Turns display of your third bag on and off."]	= true,
		["Fourth Bag"]	= true,
		["Turns display of your fourth bag on and off."]	= true,
		["Fifth Bag"]	= true,
		["Turns display of your fifth bag on and off."]	= true,
		["Sixth Bag"]	= true,
		["Turns display of your sixth bag on and off."]	= true,
		["Bank Bags"]	= true,
    }
translations.OneBank["frFR"] = {
		["First Bag"]	= "Sac 1",
--		["Turns display of your first bag on and off."]	= true,
		["Second Bag"]	= "Sac 2",
--		["Turns display of your second bag on and off."]	= true,
		["Third Bag"]	= "Sac 3",
--		["Turns display of your third bag on and off."]	= true,
		["Fourth Bag"]	= "Sac 4",
--		["Turns display of your fourth bag on and off."]	= true,
		["Fifth Bag"]	= "Sac 5",
--		["Turns display of your fifth bag on and off."]	= true,
		["Sixth Bag"]	= "Sac 6",
--		["Turns display of your sixth bag on and off."]	= true,
		["Bank Bags"]	= " : Banque",
    }
translations.OneBank["zhCN"] = {
		["First Bag"]	= "第一个包",
		["Turns display of your first bag on and off."]	= "切换是否显示第一个包。",
		["Second Bag"]	= "第二个包",
		["Turns display of your second bag on and off."]	= "切换是否显示第二个包。",
		["Third Bag"]	= "第三个包",
		["Turns display of your third bag on and off."]	= "切换是否显示第三个包。",
		["Fourth Bag"]	= "第四个包",
		["Turns display of your fourth bag on and off."]	= "切换是否显示第四个包。",
		["Fifth Bag"]	= "第五个包",
		["Turns display of your fifth bag on and off."]	= "切换是否显示第五个包。",
		["Sixth Bag"]	= "第六个包",
		["Turns display of your sixth bag on and off."]	= "切换是否显示第六个包。",
		["Bank Bags"]	= "银行",
    }
translations.OneBank["deDE"] = {
		["First Bag"]	= "Erste Tasche",
		["Turns display of your first bag on and off."]	= "Schaltet das Anzeigen der ersten Tasche an und aus",
		["Second Bag"]	= "Zweite Tasche",
		["Turns display of your second bag on and off."]	= "Schaltet das Anzeigen der zweiten Bank Tasche an und aus",
		["Third Bag"]	= "Dritte Tasche",
		["Turns display of your third bag on and off."]	= "Schaltet das Anzeigen der dritten Tasche an und aus",
		["Fourth Bag"]	= "Vierte Tasche",
		["Turns display of your fourth bag on and off."]	= "Schaltet das Anzeigen der vierte Tasche an und aus",
		["Fifth Bag"]	= "F\195\188nfte Tasche",
		["Turns display of your fifth bag on and off."]	= "Schaltet das Anzeigen der f\195\188nften Tasche an und aus",
		["Sixth Bag"]	= "Sechste Tasche",
		["Turns display of your sixth bag on and off."]	= "Schaltet das Anzeigen der sechsten Tasche an und aus",
		["Bank Bags"]	= "'s Bank Taschen",
    }
translations.OneBank["koKR"] = {
		["First Bag"]	= "은행 첫번째 가방",
		["Turns display of your first bag on and off."]	= "첫번째 가방을 열거나 닫습니다.",
		["Second Bag"]	= "은행 두번째 가방",
		["Turns display of your second bag on and off."]	= "두번째 가방을 열거나 닫습니다.",
		["Third Bag"]	= "은행 세번째 가방",
		["Turns display of your third bag on and off."]	= "세번째 가방을 열거나 닫습니다.",
		["Fourth Bag"]	= "은행 네번째 가방",
		["Turns display of your fourth bag on and off."]	= "네번째 가방을 열거나 닫습니다.",
		["Fifth Bag"]	= "은행 다섯번째 가방",
		["Turns display of your fifth bag on and off."]	= "다섯번째 가방을 열거나 닫습니다.",
		["Sixth Bag"]	= "은행 여섯번째 가방",
		["Turns display of your sixth bag on and off."]	= "여섯번째 가방을 열거나 닫습니다.",
		["Bank Bags"]	= "의 은행 가방",
    }
translations.OneRing = {enUS = {Keyring = true}, zhCN = {Keyring = "钥匙链"}}
translations.OneView = translations.OneView or {}
translations.OneView.enUS = {
		["Quiver"]	= true,
		["Soul Bag"]	= true,
		["Container"]	= true,
		["Bag"]	= true,
		
		["Backpack"] = true,
		["Turns display of your backpack on and off."] = true,
		["First Bag"] = true,
		["Turns display of your first bag on and off."] = true,
		["Second Bag"] = true,
		["Turns display of your second bag on and off."] = true,
		["Third Bag"] = true,
		["Turns display of your third bag on and off."] = true,
		["Fourth Bag"] = true,
		["Turns display of your fourth bag on and off."] = true,
		["First Bank Bag"] = true,
		["Second Bank Bag"] = true,
		["Third Bank Bag"] = true,
		["Fourth Bank Bag"] = true,
		["Fifth Bank Bag"] = true,
		["Turns display of your fifth bag on and off."] = true,
		["Sixth Bank Bag"] = true,
		["Turns display of your sixth bag on and off."] = true,
		["Remember"] = true,
		["Remember Selection"] = true,
		["Toggles wether to remember which was the last character you selected."] = true,
		["%s's Bank Bags"] = true,
		["%s's Bags"] = true,
		["%s/%s Slots"] = true,
		["%s/%s Ammo"] = true,
		["%s/%s Soul Shards"] = true,
		["%s/%s Profession Slots"] = true,
		["Characters on "] = true,
    }
translations.OneView = translations.OneView or {}
translations.OneView.zhCN = {
		["Quiver"]	= "箭袋",
		["Soul Bag"]	= "灵魂袋",
		["Container"]	= "背包",
		["Bag"]	= "行囊",
		
		["Backpack"] = "背包",
		["Turns display of your backpack on and off."] = "切换是否显示背包。",
		["First Bag"] = "第一个包",
		["Turns display of your first bag on and off."] = "切换是否显示第一个包。",
		["Second Bag"] = "第二个包",
		["Turns display of your second bag on and off."] = "切换是否显示第二个包。",
		["Third Bag"] = "第三个包",
		["Turns display of your third bag on and off."] = "切换是否显示第三个包。",
		["Fourth Bag"] = "第四个包",
		["Turns display of your fourth bag on and off."] = "切换是否显示第四个包。",
		["First Bank Bag"] = "第一个银行包",
		["Second Bank Bag"] = "第二个银行包",
		["Third Bank Bag"] = "第三个银行包",
		["Fourth Bank Bag"] = "第四个银行包",
		["Fifth Bank Bag"] = "第五个银行包",
		["Turns display of your fifth bag on and off."] = "切换是否显示第五个包。",
		["Sixth Bank Bag"] = "第六个银行包",
		["Turns display of your sixth bag on and off."] = "切换是否显示第六个包。",
		["Remember"] = "记忆",
		["Remember Selection"] = "记忆选择",
		["Toggles wether to remember which was the last character you selected."] = "切换是否记忆你选择的最后一个人物。",
		["%s's Bank Bags"] = "%s的银行",
		["%s's Bags"] = "%s的背包",
		["%s/%s Slots"] = "%s/%s背包",
		["%s/%s Ammo"] = "%s/%s弹药",
		["%s/%s Soul Shards"] = "%s/%s灵魂碎片",
		["%s/%s Profession Slots"] = "%s/%s专业袋",
		["Characters on "] = "人物所在服务器阵营：",
    }
local function localeTable(group, language)
    local result = {}
    for k,v in pairs(translations[group].enUS or {}) do result[k] = v == true and k or v end
    for k,v in pairs(translations[group][language] or {}) do result[k] = v == true and k or v end
    return setmetatable(result, {__index = function(t,k) return k end})
end
local L = localeTable("OneBag", GetLocale())
local LC = localeTable("OneCore", GetLocale())
function OneCore:GetRingLocale() return localeTable("OneRing", GetLocale()) end
function OneCore:GetBankLocale() return localeTable("OneBank", GetLocale()) end
function OneCore:GetBagLocale(language)
    if language == true then language = GetLocale() end
    if language then
        local values = localeTable("OneBag", language)
        for k in pairs(L) do L[k] = nil end
        for k,v in pairs(values) do L[k] = v end
        self.defaults = nil
    end
    return L
end
function OneCore:HasModule(name) return self.modules[name] ~= nil end
function OneCore:GetModule(name) return self.modules[name] end
function OneCore:NewModule(name)
    local m = setmetatable({name = name}, {__index = self.modulePrototype, __tostring = function(t) return t.name end})
    self.modules[name] = m
    return m
end
function OneCore.modulePrototype:IsActive() return self.active end

function OneCore:OnInitialize()
    if self.initialized then return end
    self.initialized = true
	local originalBankEvent = BankFrame_OnEvent
    BankFrame_OnEvent = function(event) 
        local module = self:HasModule("OneBank") and self:GetModule("OneBank")
		if not module or not module:IsActive()  then
			originalBankEvent(event)
		end
	end
    
    local originalNumSlots = GetContainerNumSlots
    GetContainerNumSlots = function(id)
        if not id then error("Usage is GetContainerNumSlots(bagID)", 2) end
        if id == -2 then
            return GetKeyRingSize()
        else
            return originalNumSlots(id)
        end
    end
    
    self.modulePrototype.colWidth  		= 39
    self.modulePrototype.rowHeight 		= 39
    self.modulePrototype.topBorder 		= 2
    self.modulePrototype.bottomBorder 	= 24
    self.modulePrototype.rightBorder    = 5
    self.modulePrototype.leftBorder     = 8 
    
    self.modulePrototype.stratas = {
        "LOW",
        "MEDIUM",
        "HIGH",
        "DIALOG",
        "FULLSCREEN",
        "FULLSCREEN_DIALOG",
        "TOOLTIP",
    }

end

function OneCore:GetDefaults()
    if not self.defaults then
        self.defaults = {
            cols = 8,
            scale = 1,
            alpha = 1,
            colors = {
                mouseover 	= {r = 0, g = .7, b = 1},
                ammo 		= {r = 1, g = 1, b = 0},
                soul 		= {r = .5, g = .5, b = 1}, 
                prof 		= {r = 1, g = 0, b = 1},
                bground     = {r = 0, g = 0, b = 0, a = .45},
                glow        = false,
                rarity 		= true,
            },
            show = {
                ['*'] = true
            },
            strata = 3,
            locked = false,
            clamped = true,
            bagBreak = false,
            vAlign = L["Top"],
        }
    end
    
    return self.defaults
end

function OneCore:GetFreshOptionsTable(module)
    local self = module
    return {
		type="group", 
		args = {
            frame = {
				name = L["Frame"], type = 'group',
				desc = L["Frame Options"], order = 2,
				args = {
                    cols = { 
                        name = L["Columns"], type = "range", step = 1,
                        desc = L["Sets the number of columns to use"], 
                        get  = function() return self.db.profile.cols end, 
                        set  = function(num) 
                            self.db.profile.cols = num
                            self:OrganizeFrame(true)
                        end, 
                        min  = 5, max  = 32,
                    },
                    scale = { 
                        name = L["Scale"], type = "range", 
                        desc = L["Sets the scale of the frame"], 
                        get  = function() return self.db.profile.scale end, 
                        set  = function(num) 
                            self.db.profile.scale = num
                            self.frame:SetScale(num)
                            if self.frame.bagFrame then
                                self.frame.bagFrame:SetScale(num)
                                local shownContainerID = IsBagOpen(KEYRING_CONTAINER)
                                if ( shownContainerID and not self.isBank) then
                                    local frame = getglobal("ContainerFrame"..shownContainerID)
                                    frame:SetScale(num)
                                end
                            end
                        end, 
                        min  = .2, max  = 2,
                        isPercent = true,
                    },
                    strata = { 
                        name = L["Strata"], type = "range", 
                        desc = L["Sets the strata of the frame"], 
                        get  = function() return self.db.profile.strata end, 
                        set  = function(num) 
                            self.db.profile.strata = num
                            self.frame:SetFrameStrata(self.stratas[num])
                            if self.frame.bagFrame then
                                self.frame.bagFrame:SetFrameStrata(self.stratas[num])
                            end
                            StackSplitFrame:SetFrameStrata(self.stratas[num+1])
                        end, 
                        min  = 1, max  = 5, step = 1,
                    },
                    bagbreak = { 
                        name = L["Bag Break"], type = "toggle",
                        desc = L["Sets wether to start a new row at the beginning of a bag."], 
                        get  = function() return self.db.profile.bagBreak end, 
                        set  = function(value) 
                            self.db.profile.bagBreak = value
                            self:OrganizeFrame(true)
                        end, 
                    },
                    valign = { 
                        name = L["Vertical Alignment"], type = "text",
                        desc = L["Sets wether to have the extra spaces on the top or bottom."], 
                        get  = function() return self.db.profile.vAlign end, 
                        set  = function(value) 
                            self.db.profile.vAlign = value
                            self:OrganizeFrame(true)
                        end,
                        validate = {L["Top"], L["Bottom"]}
                    },
                    alpha = { 
                        name = L["Alpha"], type = "range", 
                        desc = L["Sets the alpha of the frame"], 
                        get  = function() return self.db.profile.alpha end, 
                        set  = function(num) 
                            self.db.profile.alpha = num
                            self.frame:SetAlpha(num)
                            if self.frame.bagFrame then
                                self.frame.bagFrame:SetAlpha(num)
                            
                                local shownContainerID = IsBagOpen(KEYRING_CONTAINER)
                                if ( shownContainerID and not self.isBank) then
                                    local frame = getglobal("ContainerFrame"..shownContainerID)
                                    frame:SetAlpha(num)
                                end
                            end
                        end, 
                        min  = .05, max  = 1,
                        isPercent = true,
                    },
                    locked = {
                        name = L["Locked"], 
                        type = 'toggle',
                        desc = L["Toggles the ability to move the frame"],
                        get = function() return self.db.profile.locked end,
                        set = function(v) 
                            self.db.profile.locked = v 
                        end,
                    },
                    clamped = {
                        name = L["Clamped"],
                        type = 'toggle',
                        desc = L["Toggles the ability to drag the frame off screen."],
                        get = function() return self.db.profile.clamped end,
                        set = function(v) 
                            self.db.profile.clamped = v 
                            self.frame:SetClampedToScreen(v)
                            if self.frame.bagFrame then
                                self.frame.bagFrame:SetClampedToScreen(v)
                            end
                        end,
                    }, 
                }
            },
			show = {
				name = L["Show"], type = 'group', order = 3,
				desc = L["Various Display Options"],
				args = {
                     counts = {
						name = L["Counts"],
                        type = 'toggle', order = 1,
						desc = L["Toggles showing the counts for special bags."],
						get = function() return self.db.profile.show.counts end,
						set = function(v) 
							self.db.profile.show.counts = v 
                            if self.DoBankSlotCounts then
                                self:DoBankSlotCounts()
                                self:DoInventorySlotCounts()
                            else
                                self:DoSlotCounts()
                            end
						end,
					},
                    direction = {
						cmdName = L["Direction"], guiName = L["Forward"],
                        type = 'toggle', order = 2,
						desc = L["Toggles direction the bags are shown"],
						get = function() return self.db.profile.show.direction end,
						set = function(v) 
							self.db.profile.show.direction = v 
							self:OrganizeFrame(true)
						end,
                        map = { [false] = L["|cffff0000Reverse|r"], [true] = L["|cff00ff00Forward|r"] }
					},
                    ammo = {
						name = L["Ammo Bag"], type = 'toggle', order = 3,
						desc = L["Turns display of ammo bags on and off."],
						get = function() return self.db.profile.show.ammo end,
						set = function(v) 
							self.db.profile.show.ammo = v 
							self:OrganizeFrame(true)
						end,
					},
					soul = {
						name = L["Soul Bag"], type = 'toggle', order = 4,
						desc = L["Turns display of soul bags on and off."],
						get = function() return self.db.profile.show.soul end,
						set = function(v) 
							self.db.profile.show.soul = v 
							self:OrganizeFrame(true)
						end,
					},
					prof = {
						name = L["Profession Bag"], type = 'toggle', order = 4.5,
						desc = L["Turns display of profession bags on and off."],
						get = function() return self.db.profile.show.prof end,
						set = function(v) 
							self.db.profile.show.prof = v 
							self:OrganizeFrame(true)
						end,
					},
				}
			},
			colors = {
				name = L["Colors"], type = 'group', order = 1,
				desc = L["Different color code settings."],
				args = {
					mouseover = {
						name = L["Mouseover Color"], type = "color", order = 1,
						desc = L["Changes the highlight color for when you mouseover a bag slot."],
						get = function()
							local color = self.db.profile.colors.mouseover
							return color.r, color.g, color.b
						end,
						set = function(r, g, b) self.db.profile.colors.mouseover = {r = r, g = g, b = b} end,
					},
					ammo = {
						name = L["Ammo Bag Color"], type = "color", order = 2,
						desc = L["Changes the highlight color for Ammo Bags."],
						get = function() 
							local color = self.db.profile.colors.ammo
							return color.r, color.g, color.b
						end, 
						set = function(r, g, b) 
							self.db.profile.colors.ammo = {r = r, g = g, b = b} 
							for k, bag in self.fBags do
                                if self.frame.bags[bag] then
                                    for k, v in ipairs(self.frame.bags[bag]) do 
                                        self:SetBorderColor(v)
                                    end
                                end
							end
						end,
					},
					soul = {
						name = L["Soul Bag Color"], type = "color", order = 3,
						desc = L["Changes the highlight color for Soul Bags."],
						get = function()
							local color = self.db.profile.colors.soul
							return color.r, color.g, color.b
						end,
						set = function(r, g, b) 
							self.db.profile.colors.soul = {r = r, g = g, b = b} 
							for k, bag in self.fBags do
                                if self.frame.bags[bag] then
                                    for k, v in ipairs(self.frame.bags[bag]) do 
                                        self:SetBorderColor(v)
                                    end
                                end
							end
						end,
					},
					prof = {
						name = L["Profession Bag Color"], type = "color", order = 4,
						desc = L["Changes the highlight color for Profession Bags."],
						get = function()
							local color = self.db.profile.colors.prof
							return color.r, color.g, color.b
						end,
						set = function(r, g, b) 
							self.db.profile.colors.prof = {r = r, g = g, b = b} 
							for k, bag in self.fBags do
                                if self.frame.bags[bag] then
                                    for k, v in ipairs(self.frame.bags[bag]) do 
                                        self:SetBorderColor(v)
                                    end
                                end
							end
						end,
					},
                    background = {
						name = L["Background Color"], type = "color", order = 5,
						desc = L["Changes the background color for the frame."],
						get = function()
							local color = self.db.profile.colors.bground
							return color.r, color.g, color.b, color.a
						end,
						set = function(r, g, b, a) 
							self.db.profile.colors.bground = {r = r, g = g, b = b, a = a} 
							self.frame:SetBackdropColor(r, g, b, a)
                            if self.frame.bagFrame then
                                self.frame.bagFrame:SetBackdropColor(r, g, b, a)
                            end
						end,
                        hasAlpha = true,
					},
                    glow = {
						name = L["Highlight Glow"], type = 'toggle', order = 6,
						desc = L["Turns hightlight glow on and off."],
						get = function() return self.db.profile.colors.glow end,
						set = function(v) 
							self.db.profile.colors.glow = v 
                            for k, bag in self.fBags do
								if self.frame.bags[bag] then
									for k, v in ipairs(self.frame.bags[bag]) do 
										self:SetBorderColor(v)
									end
								end
							end
						end,
                    },
					rarity = {
						name = L["Rarity Coloring"], type = 'toggle', order = 7,
						desc = L["Turns rarity coloring on and off."],
						get = function() return self.db.profile.colors.rarity end,
						set = function(v) 
							self.db.profile.colors.rarity = v 
							for k, bag in self.fBags do
								if self.frame.bags[bag] then
									for k, v in ipairs(self.frame.bags[bag]) do 
										self:SetBorderColor(v)
									end
								end
							end
						end,
                    },
                    reset = {
                        name = L['Reset'], type = 'group', order = -1,
                        desc = L["Reset the different colors."],
                        args = {
                            mouseover = {
                                name = L["Mouseover Color"], type = "execute",
                                desc = L["Returns your mouseover color to the default."],
                                func = function() 
                                    self.db.profile.colors.mouseover = {r = 0, g = .7, b = 1}
                                end,
                                order = 1
                            },
                            ammo = {
                                name = L["Ammo Slot Color"], type = "execute",
                                desc = L["Returns your ammo slot color to the default."],
                                func = function() 
                                    self.db.profile.colors.ammo = {r = 1, g = 1, b = 0}
                                    for k, bag in self.fBags do
                                        if self.frame.bags[bag] then
                                            for k, v in ipairs(self.frame.bags[bag]) do 
                                                self:SetBorderColor(v)
                                            end
                                        end
                                    end
                                end,
                                order = 2
                            },
                            soul = {
                                name = L["Soul Slot Color"], type = "execute",
                                desc = L["Returns your soul slot color to the default."],
                                func = function() 
                                    self.db.profile.colors.soul = {r = .5, g = .5, b = 1}
                                    for k, bag in self.fBags do
                                        if self.frame.bags[bag] then
                                            for k, v in ipairs(self.frame.bags[bag]) do 
                                                self:SetBorderColor(v)
                                            end
                                        end
                                    end
                                end,
                                order = 3
                            },
                            prof = {
                                name = L["Profession Slot Color"], type = "execute",
                                desc = L["Returns your profession slot color to the default."],
                                func = function() 
                                    self.db.profile.colors.prof = {r = 1, g = 0, b = 1}
                                    for k, bag in self.fBags do
                                        if self.frame.bags[bag] then
                                            for k, v in ipairs(self.frame.bags[bag]) do 
                                                self:SetBorderColor(v)
                                            end
                                        end
                                    end
                                end,
                                order = 4
                            },
                            background = {
                                name = L["Background"], type = "execute",
                                desc = L["Returns your frame background to the default."],
                                func = function() 
                                    self.db.profile.colors.bground = {r = 0, g = 0, b = 0, a = .45}  
                                    self.frame:SetBackdropColor(0, 0, 0, .45)
                                    if self.frame.bagFrame then
                                        self.frame.bagFrame:SetBackdropColor(0, 0, 0, .45)
                                    end
                                end,
                                order = 5
                            }
                        }
					}
				}
			}
		}
	}   
end

function OneCore:LoadLocaleCommands(baseArgs, module, bL)
    local self, values = module, {}
    
    for k, v in pairs(translations.OneBag) do 
            tinsert(values, k)
    end
    tinsert(values, "None")
    
    baseArgs.args.Locale = {
        name = L["Pick Locale"], type = "text",
        desc = L["Sets the locale to use.  Will not take effect until you reload your UI."], 
        get  = function() return self.db.profile.locale or "None" end, 
        set  = function(value) 
            if value == "None" then value = nil end
            self.db.profile.locale = value
            OneCore:GetBagLocale(value or GetLocale())
            if self.UpdateLocale then self:UpdateLocale(value or true) end
        end,
        order = -5, 
        validate = values
    }
end

function OneCore:CopyTable(from, into)
    if type(into) ~= "table" then into = {} end
    
	for key, val in from do
		if( type(val) == "table" ) then
			into[key] = self:CopyTable(val)
		else
			into[key] = val
		end
	end
	
	if (getn(from)) then
		table.setn(into, getn(from))		
	end

	return into
end

local module = OneCore.modulePrototype

function module:BuildFrame()

	if self.isBank then
		if not self.frame.bags[BANK_CONTAINER] then 
			self.frame.bags[BANK_CONTAINER] = CreateFrame("Frame", "BBankFrame", self.frame)
			self.frame.bags[BANK_CONTAINER]:SetID(BANK_CONTAINER)
			self.frame.bags[BANK_CONTAINER].size = 24
			for slot = 1, 24 do
				self.frame.bags[BANK_CONTAINER][slot] = CreateFrame("Button", self.frame.bags[BANK_CONTAINER]:GetName().."Item"..slot, self.frame.bags[BANK_CONTAINER], "OneBankItemButtonTemplate")
				self.frame.bags[BANK_CONTAINER][slot]:SetID(slot)
			end
			self.needToOrganize = true
		end
	end
	
	for k, bag in self.fBags do		
		local size = GetContainerNumSlots(bag)
		for slot = 1, size do
			if not self.frame.bags[bag] then 
				self.frame.bags[bag] = CreateFrame("Frame", tostring(self)..bag, self.frame)
				self.frame.bags[bag]:SetID(bag)
			end
			if not self.frame.bags[bag][slot] then
				self.frame.bags[bag][slot] = CreateFrame("Button", tostring(self)..bag.."Item"..slot, self.frame.bags[bag], "OneBagItemButtonTemplate")
				self.frame.bags[bag][slot]:SetID(slot)
				self.needToOrganize = true
			end
		end
		if self.frame.bags[bag] then
			local curBag = self.frame.bags[bag]
			local isAmmo, isSoul, isProf = self:GetBagTypes(bag)
			if curBag.size ~= size or curBag.isAmmo ~= isAmmo or curBag.isSoul ~= isSoul or curBag.isProf ~= isProf then
				self.needToOrganize = true
			end
			curBag.size, curBag.isAmmo, curBag.isSoul, curBag.isProf = size, isAmmo, isSoul, isProf
		end
	end

end

function module:OrganizeFrame(needs)

	if not self.needToOrganize and not needs then return end
	self.needToOrganize = false
	
	local cols, curCol, curRow, justinc = self.db.profile.cols, 1, 1, false
	
	self.soulSlots, self.ammoSlots, self.profSlots, self.slotCount, self.totalCount = 0, 0, 0, 0, 0
	
	for k, bag in self.fBags do 
		if self.frame.bags[bag] then
			for k2, v2 in ipairs(self.frame.bags[bag]) do 
				v2:Hide()
			end
            self.totalCount = self.totalCount + (self.frame.bags[bag].size or 0)
        end
	end
	
    if self.db.profile.vAlign == L["Bottom"] then
        curCol = math.mod(self.totalCount, cols) > 0 and cols - math.mod(self.totalCount, cols) + 1 or 1
        if self.db.profile.bagBreak then
            for k, bag in self.fBags do 
                if self.frame.bags[bag] and self.frame.bags[bag].size then curCol = curCol - 1 end
            end
            curCol = curCol + 1
        end
    end
    
    
	for k, bag in (self.db.profile.show.direction and self.fBags or self.rBags) do
		local curBag = self.frame.bags[bag]
        
		if curBag and curBag.size and curBag.size > 0 then
            if bag > 0 and math.mod(self.frame.bags[bag-1] and self.frame.bags[bag-1].size or 0, cols) ~= 0 and self.db.profile.bagBreak then 
                curCol = curCol + 1
                if curCol > cols then curCol, curRow, justinc = 1, curRow + 1, true  end
            end
			if curBag.isAmmo then
				self.ammoSlots = self.ammoSlots + curBag.size
			elseif curBag.isSoul then
				self.soulSlots = self.soulSlots + curBag.size
			elseif curBag.isProf then
				self.profSlots = self.profSlots + curBag.size
			else
				self.slotCount = self.slotCount + curBag.size
			end
			if self:ShouldShow(bag, curBag.isAmmo, curBag.isSoul, curBag.isProf) then
				for slot = 1, curBag.size do
                    justinc = false
					curBag[slot]:ClearAllPoints()
					curBag[slot]:SetPoint("TOPLEFT", self.frame:GetName(), "TOPLEFT", self.leftBorder + (self.colWidth * (curCol - 1)) , 0 - self.topBorder - (self.rowHeight * curRow)-25)
					curBag[slot]:Show()				
					curCol = curCol + 1
					if curCol > cols then curCol, curRow, justinc = 1, curRow + 1, true  end
				end
			end
		end
	end

	if  not justinc then curRow = curRow + 1 end
	self.frame:SetHeight(curRow * self.rowHeight + self.bottomBorder + self.topBorder+25) 
	self.frame:SetWidth(cols * self.colWidth + self.leftBorder + self.rightBorder)

end

function module:SetBorderColor(slot)
	local color = {r = 1, g = 1, b = 1}
	
	local bag = slot:GetParent()
	local special = false
    
	if bag.isAmmo then 
		color = self.db.profile.colors.ammo
        special = true
	elseif bag.isSoul then
		color = self.db.profile.colors.soul
        special = true
	elseif bag.isProf then
		color = self.db.profile.colors.prof
        special = true
	elseif self.db.profile.colors.rarity then
		local _, _, hex = strfind(GetContainerItemLink(bag:GetID(), slot:GetID()) or "", "(|cff%x%x%x%x%x%x)")
		
		for k, v in ipairs(ITEM_QUALITY_COLORS) do
			if hex == v.hex then 
                color = v 
                if k > 1 then
                    special = true 
                end
            end
        end
	end
    
    if special and self.db.profile.colors.glow then        
        slot:SetNormalTexture("Interface\\Buttons\\UI-ActionButton-Border")
        slot:GetNormalTexture():SetBlendMode("ADD")
        slot:GetNormalTexture():SetAlpha(.8)
        slot:GetNormalTexture():SetPoint("CENTER", slot:GetName(), "CENTER", 0, 1)
    elseif special then
        slot:SetNormalTexture("Interface\\AddOns\\Ones\\OneBag\\media\\BagSlot2")
        slot:GetNormalTexture():SetBlendMode("BLEND")
        slot:GetNormalTexture():SetPoint("CENTER", slot:GetName(), "CENTER", 0, 0)
    else
        slot:SetNormalTexture("Interface\\AddOns\\Ones\\OneBag\\media\\BagSlot")
        slot:GetNormalTexture():SetBlendMode("BLEND")
        slot:GetNormalTexture():SetPoint("CENTER", slot:GetName(), "CENTER", 0, 0)
    end
	slot:GetNormalTexture():SetVertexColor(color.r, color.g, color.b)
end

function module:GetBagTypes(bag)
	if( bag <= 0 ) then return end
	
	local _, _, id = strfind(GetInventoryItemLink("player", ContainerIDToInventoryID(bag)) or "", "item:(%d+)");
	if id then 
		local _, _, _, _, itemType, subType = GetItemInfo(id);
		return (itemType == LC["Quiver"] or false), (subType == LC["Soul Bag"] or false), (( itemType == LC["Container"] and not (subType == LC["Bag"] or subType == LC["Soul Bag"])  ) or false)
	end
end

function module:HighlightBagSlots(bag)
	if not self.frame.bags[bag] then return end
	
	local color = self.db.profile.colors.mouseover 
	for k, v in ipairs(self.frame.bags[bag]) do 
    
        if self.db.profile.colors.glow then        
            v:SetNormalTexture("Interface\\Buttons\\UI-ActionButton-Border")
            v:GetNormalTexture():SetBlendMode("ADD")
            v:GetNormalTexture():SetAlpha(.8)
        else
            v:SetNormalTexture("Interface\\AddOns\\Ones\\OneBag\\media\\BagSlot2")
            v:GetNormalTexture():SetBlendMode("BLEND")
        end
		v:GetNormalTexture():SetVertexColor(color.r, color.g, color.b)
	end
end

function module:UnhighlightBagSlots(bag)
	if not self.frame.bags[bag] then return end
	for k, v in ipairs(self.frame.bags[bag]) do 
		self:SetBorderColor(v)
	end
end

function module:UpdateBag(bag)

	if not self.frame.bags[bag] or not self.frame.bags[bag]:IsVisible() then return end
	
	self:BuildFrame()
	self:OrganizeFrame()
	
	if not self.frame.bags[bag].colorLocked then
		for k, v in ipairs(self.frame.bags[bag]) do 
			self:SetBorderColor(v)
		end
	end
	
	if self.frame.bags[bag].size and self.frame.bags[bag].size > 0 then
		ContainerFrame_Update(self.frame.bags[bag])
	end
	
	self:DoSlotCounts()

end

function module:DoSlotCounts()
	local usedSlots, usedAmmoSlots, usedSoulSlots, usedProfSlots, ammoQuantity = 0, 0, 0, 0, 0 
	
	for k, bag in self.fBags do
		if self.frame.bags[bag] then
			local tmp, qty = 0, 0
			for slot = 1, GetContainerNumSlots(bag) do
				local texture, itemCount = GetContainerItemInfo(bag, slot);
				if( texture) then 
					tmp = tmp + 1 
					qty = qty + itemCount
				end
			end
			
			if self.frame.bags[bag].isAmmo then
				usedAmmoSlots = usedAmmoSlots + tmp
				ammoQuantity = ammoQuantity + qty
			elseif self.frame.bags[bag].isSoul then
				usedSoulSlots = usedSoulSlots + tmp
			elseif self.frame.bags[bag].isProf then
				usedProfSlots = usedProfSlots + tmp
			else
				usedSlots = usedSlots + tmp
			end
		end
	end

	local info = 1
	local  name = self.frame:GetName() .. "Info"	
	
	
	getglobal(name .. info):SetText(format(L["%s/%s Slots"], usedSlots, self.slotCount))

    info = info + 1
    
    for i = 2, 4 do 
        getglobal(name .. i):SetText("")
    end
    
    if self.db.profile.show.counts then        
        if self.ammoSlots > 0 then
            getglobal(name .. info):SetText(format(L["%s/%s Ammo"], ammoQuantity, self.ammoSlots * 200))
            info = info + 1
        end
        if self.soulSlots > 0 then
            getglobal(name .. info):SetText(format(L["%s/%s Soul Shards"], usedSoulSlots, self.soulSlots))
            info = info + 1
        end
        if self.profSlots > 0 then
            getglobal(name .. info):SetText(format(L["%s/%s Profession Slots"], usedProfSlots, self.profSlots))
            info = info + 1
        end
    end
end

function module:ShouldShow(bag, isAmmo, isSoul, isProf) 
	local show = true
	
	show = show and self.db.profile.show[bag] or false
	
	if isAmmo then
		show = show and self.db.profile.show.ammo or false
	elseif isSoul then
		show = show and self.db.profile.show.soul or false
	elseif isProf then
		show = show and self.db.profile.show.prof or false
	end
	return (show or self.frame.bags[bag].colorLocked )
end

-- Ones menus: explicitly anchor the root after Blizzard has opened it.
local originalToggleDropDownMenu = ToggleDropDownMenu
local openingOnesMenu = false
local activeOnesMenu = false
local function anchorLeft(list, anchor)
    if list and list:IsShown() and anchor then
        list:ClearAllPoints()
        list:SetPoint("TOPRIGHT", anchor, "BOTTOMLEFT", 0, 0)
    end
end
ToggleDropDownMenu = function(level, value, menu, anchor, x, y)
    level = level or 1
    local parentButton = this
    if level == 1 then activeOnesMenu = openingOnesMenu end
    if level > 1 and activeOnesMenu then
        local parentList = getglobal("DropDownList"..(level-1))
        if type(anchor) == "string" then anchor = getglobal(anchor) end
        if anchor and anchor.GetParent and anchor:GetParent() == parentList then
            parentButton = anchor
        elseif parentButton and parentButton.GetParent and parentButton:GetParent() ~= parentList then
            parentButton = parentButton:GetParent()
        end
        if not parentButton or not parentButton.GetParent or parentButton:GetParent() ~= parentList then
            parentButton = nil
        end
    end
    originalToggleDropDownMenu(level, value, menu, anchor, x, y)
    if level > 1 and activeOnesMenu then
        anchorLeft(getglobal("DropDownList"..level), parentButton)
    end
end
function OneCore:OpenLeftMenu(menu, anchor)
    openingOnesMenu = true
    ToggleDropDownMenu(1, nil, menu, anchor, 0, 0)
    openingOnesMenu = false
    anchorLeft(DropDownList1, anchor)
end

function module:OpenMenu(anchor, rootGroup)
    if not self.nativeOptions then return end
    if not self.nativeMenu then
        self.nativeMenu = CreateFrame("Frame", self.name.."NativeOptions", UIParent, "UIDropDownMenuTemplate")
    end
    local owner = self
    UIDropDownMenu_Initialize(self.nativeMenu, function()
        local level = UIDROPDOWNMENU_MENU_LEVEL or 1
        local group = level == 1 and (rootGroup or owner.nativeOptions) or UIDROPDOWNMENU_MENU_VALUE
        if type(group) ~= "table" or not group.args then return end
        local entries = {}
        for k,v in pairs(group.args) do tinsert(entries, v) end
        table.sort(entries, function(a,b) return (a.order or 100) < (b.order or 100) end)
        for _,opt in ipairs(entries) do
            local o = opt
            local info = {text = o.name or o.guiName or o.cmdName, notCheckable = 1}
            if o.type == "group" then
                info.hasArrow = 1; info.value = o
            elseif o.type == "toggle" then
                info.notCheckable = nil; info.checked = o.get(); info.func = function() o.set(not o.get()) end
            elseif o.type == "execute" then info.func = o.func
            elseif o.type == "range" or o.type == "text" then
                local choices = {args = {}}
                if o.type == "range" then
                    local step = o.step or .05
                    for i=0,math.floor((o.max-o.min)/step+.0001) do
                        local v = o.min+i*step
                        choices.args[i] = {name = format("%.2f",v), order=i, type="execute", func=function() o.set(v) end}
                    end
                else
                    for i,v in ipairs(o.validate or {}) do
                        local value = v
                        choices.args[i] = {name=value, order=i, type="execute", func=function() o.set(value) end}
                    end
                end
                info.hasArrow = 1; info.value = choices
            elseif o.type == "color" then
                local r,g,b,a = o.get()
                info.hasColorSwatch = 1; info.r=r; info.g=g; info.b=b
                info.hasOpacity = o.hasAlpha; info.opacity = a and 1-a
                info.swatchFunc = function() local x,y,z=ColorPickerFrame:GetColorRGB(); o.set(x,y,z,o.hasAlpha and 1-OpacitySliderFrame:GetValue() or nil) end
                info.opacityFunc = info.swatchFunc
                info.cancelFunc = function() o.set(r,g,b,a) end
            end
            UIDropDownMenu_AddButton(info, level)
        end
    end, "MENU")
    OneCore:OpenLeftMenu(self.nativeMenu, anchor or getglobal(self.frame:GetName().."ConfigButton"))
end

function module:OnBaseShow()
    this:SetScale(self.db.profile.scale)
    this:SetAlpha(self.db.profile.alpha)
    this:SetFrameStrata(self.stratas[self.db.profile.strata])
    StackSplitFrame:SetFrameStrata(self.stratas[self.db.profile.strata+1])
    
    local color = self.db.profile.colors.bground
    this:SetBackdropColor(color.r, color.g, color.b, color.a)
    
	self.frame:SetClampedToScreen(self.db.profile.clamped or false)
end

function module:OnShow()
    self:OnBaseShow()
    self:OnCustomShow()
    PlaySound("igBackPackOpen")
    
    if self.frame.bagFrame and self.frame.bagFrame.wasShown then
        self.frame.bagFrame:Show()
        self.frame.bagFrame.wasShown  = false
    end
    
    self:BuildFrame()
    self:OrganizeFrame()
    for k, i in self.fBags do
        self:UpdateBag(i)     
    end
    
    if self.frame.bags[-1] and (not self.frame.bags[-1].colorLocked) then
        for k, v in ipairs(self.frame.bags[-1]) do 
            self:SetBorderColor(v)
        end
    end
    
    self:DoSlotCounts()
end

function module:OnCustomShow() end -- Meant to be overridden

function module:OnBaseHide()
    if self.nativeMenu then CloseDropDownMenus() end
end

function module:OnHide()
    self:OnBaseHide()
    self:OnCustomHide()
    PlaySound("igBackPackClose")
    if self.frame.bagFrame and self.frame.bagFrame:IsVisible() then
        self.frame.bagFrame:Hide()
        self.frame.bagFrame.wasShown = true
    end
end

function module:OnCustomHide() end -- Meant to be overridden


function module:RegisterNativeOptions(baseArgs)
    self.nativeOptions = baseArgs
end

OneCore:OnInitialize()

-- Native shared services for OneBag.
function OneCore.modulePrototype:BindEvent(name, callback)
    if not self.eventFrame then
        self.eventFrame = CreateFrame("Frame")
        self.eventCallbacks = {}
        local owner = self
        self.eventFrame:SetScript("OnEvent", function()
            local fn = owner.eventCallbacks[event]
            if fn then fn() end
        end)
    end
    self.eventCallbacks[name] = callback
    self.eventFrame:RegisterEvent(name)
end
function OneCore.modulePrototype:UnbindEvent(name)
    if self.eventFrame then
        self.eventFrame:UnregisterEvent(name)
        self.eventCallbacks[name] = nil
    end
end
function OneCore.modulePrototype:BindHook(name, method)
    self.hooks = self.hooks or {}
    if self.hooks[name] then return end
    local original = getglobal(name)
    if type(original) ~= "function" then return end
    self.hooks[name] = {orig = original}
    local owner = self
    setglobal(name, function(a,b,c,d,e) return owner[method or name](owner,a,b,c,d,e) end)
end
function OneCore.modulePrototype:LoadProfile(name)
    local saved = getglobal(name) or {}
    local profile = saved.profile
    if not profile and saved.profiles then
        local key = saved.currentProfile or "Default"
        profile = saved.profiles[key] or saved.profiles.Default
    end
    saved.profile = profile or {}
    local function fill(dst, src)
        for k,v in pairs(src) do
            if type(v) == "table" then
                if type(dst[k]) ~= "table" then dst[k] = {} end
                fill(dst[k],v)
            elseif dst[k] == nil then dst[k] = v end
        end
    end
    fill(saved.profile, self.GetDefaults and self:GetDefaults() or OneCore:GetDefaults())
    local show = saved.profile.show
    for _,k in ipairs({-2,-1,0,1,2,3,4,5,6,7,8,9,10,"counts","direction","ammo","soul","prof"}) do
        if show[k] == nil then show[k] = true end
    end
    setglobal(name,saved)
    self.db = saved
end

-- Shared native repeating timer (WoW 1.12 OnUpdate).
function OneCore.modulePrototype:StartTimer(interval, callback)
    if not self.timerFrame then self.timerFrame = CreateFrame("Frame") end
    local owner, elapsed = self, 0
    self.timerFrame:SetScript("OnUpdate", function()
        elapsed = elapsed + arg1
        if elapsed >= interval then
            elapsed = elapsed - interval
            callback(owner)
        end
    end)
    self.timerFrame:Show()
end
function OneCore.modulePrototype:StopTimer()
    if self.timerFrame then self.timerFrame:Hide() end
end

function OneCore:GetViewLocale() return localeTable("OneView", GetLocale()) end
function OneCore:CreateViewStorage(owner)
    local db = owner.db
    db.nativeStorage = db.nativeStorage or {}
    local records = db.nativeStorage
    local faction = GetRealmName() .. " - " .. UnitFactionGroup("player")
    local char = UnitName("player") .. " - " .. GetRealmName()
    local s = {faction=faction, characterId=char}
    local bankOpen = false
    local function record(f,id)
        return records[f] and records[f][id]
    end
    local function capture()
        records[faction] = records[faction] or {}
        local r = records[faction][char] or {bags={}}
        records[faction][char] = r
        r.money = GetMoney()
        for bag=-1,10 do
            if (bag>=0 and bag<=4) or bankOpen then
                local size = GetContainerNumSlots(bag) or 0
                local itemId
                if bag>0 then
                    local link = GetInventoryItemLink("player", ContainerIDToInventoryID(bag))
                    if link then local _,_,id = string.find(link,"item:(%d+)"); itemId=tonumber(id) end
                end
                local ammo,soul,prof = owner:GetBagTypes(bag)
                local data = {itemId=itemId,size=size,ammo=ammo,soul=soul,prof=prof,slots={}}
                for slot=1,size do
                    local link = GetContainerItemLink(bag,slot)
                    if link then
                        local _,_,id = string.find(link,"item:(%d+)")
                        local _,qty = GetContainerItemInfo(bag,slot)
                        if id then data.slots[slot]={id=tonumber(id),qty=qty or 1} end
                    end
                end
                r.bags[bag]=data
            end
        end
    end
    function s:Initialize()
        owner:BindEvent("BAG_UPDATE",capture)
        owner:BindEvent("PLAYER_MONEY",capture)
        owner:BindEvent("BANKFRAME_OPENED",function() bankOpen=true; capture() end)
        owner:BindEvent("BANKFRAME_CLOSED",function() bankOpen=false end)
        owner:BindEvent("PLAYERBANKSLOTS_CHANGED",capture)
        owner:BindEvent("PLAYER_LOGOUT",capture)
        capture()
    end
    function s:BagInfo(f,id,bag)
        local r=record(f,id); local b=r and r.bags[bag]
        if b then return b.itemId,b.size,b.ammo,b.soul,b.prof end
    end
    function s:SlotInfo(f,id,bag,slot)
        local r=record(f,id); local b=r and r.bags[bag]; local i=b and b.slots[slot]
        if i then return i.id,i.qty end
    end
    function s:GetMoney(f,id) local r=record(f,id); return r and r.money end
    function s:GetCharListByServerId()
        local list={}
        for f,chars in pairs(records) do
            list[f]={}
            for id in pairs(chars) do table.insert(list[f],id) end
        end
        return list
    end
    return s
end
