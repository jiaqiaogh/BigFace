--[[
--
-- BigWigs Strategy Module for Thaddius in Naxxramas.
--
-- Adds graphical, textual and sound warnings for what direction
-- you should move in when you get a polarity debuff in phase 2.
--
-- Many thanks to rabbit for all the help.
--
--
--]]

------------------------------
--      Are you local?      --
------------------------------

local myname = "塔迪乌斯策略"
local L = BigWigsNative.Locale:new("BigWigs"..myname)
local boss = BigWigsNative.Boss["Thaddius"]
local TL = BigWigsNative.Locale:new("BigWigs"..boss)

-- Known strategies, values are the index in the L["strat_validate"] table.

----------------------------
--      Localization      --
----------------------------

L:RegisterTranslations("enUS", function() return {

	graphic_name = "Graphical Arrows",
	graphic_desc = "Display Graphical Arrows",

	text_name = "Text Arrows",
	text_desc = "Display Text Arrows",

	sound_name = "Sound Effects",
	sound_desc = "Play Direction Sound Effects",

	strat_name = "Strategy",
	strat_desc = "Pick the strategy to use for moving",
	strat_validate = { "Circular, L/R", "Circular, R/L", "Run Through", "Four States" },

	setstrategy_name = "Broadcast strategy",
	setstrategy_desc = "Broadcasts your current strategy to the raid",

	["Thaddius strategy is set to "] = true,
	["Make sure everyone in the raid has the same strategy set!"] = true,
	["Invalid Thaddius strategy, resetting to default."] = true,
	["You can't broadcast the strategy if you are not the leader or promoted in the raid group."] = true,
	["Broadcasting strategy ..."] = true,
	["Strategy broadcast detected from %s. Strategy set to %s."] = true,
	["Invalid Thaddius strategy received from %s."] = true,


	warnleft = "<----  GO LEFT  <---- GO LEFT <----",
	warnright = "---->  GO RIGHT  ----> GO RIGHT ---->",
	warnacross = "^^^^ SWITCH SIDES ^^^^ SWITCH SIDES ^^^^",
	
} end )

L:RegisterTranslations("zhCN", function() return {
	graphic_name = "图形箭头",
	graphic_desc = "显示图形箭头",

	text_name = "箭头文本",
	text_desc = "显示箭头文本",

	sound_name = "音效",
	sound_desc = "播放方向音效",

	strat_name = "策略",
	strat_desc = "选择用于移动的策略",
	strat_validate = { "圆环循环, 左/右", "圆环循环, 右/左", "跑穿Boss" , "四象跑法" },

	setstrategy_name = "广播策略",
	setstrategy_desc = "将当前跑位策略同步给团队中的助手用户",

	["Thaddius strategy is set to "] = "塔迪乌斯策略设置到 ",
	["Make sure everyone in the raid has the same strategy set!"] = "确保RAID中的每个人都有相同的策略设置!",
	["Invalid Thaddius strategy, resetting to default."] = "无效的塔迪乌斯的策略, 重新设置为默认.",
	["You can't broadcast the strategy if you are not the leader or promoted in the raid group."] = "如果你不是RAID团队的领导者或有A者，你就不能广播这个策略。",
	["Broadcasting strategy ..."] = "广播策略中 ...",
	["Strategy broadcast detected from %s. Strategy set to %s."] = "从 %s 检测到策略广播. 策略设置到 %s.",
	["Invalid Thaddius strategy received from %s."] = "收到了 %s 无效的塔迪乌斯的策略",


	warnleft = "<----  左跑  <---- 往左跑 <----",
	warnright = "---->  右跑  ----> 往右跑 ---->",
	warnacross = "^^^^ 换边 ^^^^ 两边对换 ^^^^",
	
} end )

L:RegisterTranslations("deDE", function() return {
	graphic_name = "Grafiksymbole",
	graphic_desc = "Anzeigen der Grafiksymbole",

	text_name = "Textausgabe",
	text_desc = "Anzeige der Textausgabe",

	sound_name = "Soundausgabe",
	sound_desc = "Abspielen einer Soundausgabe",

	strat_name = "Strategie",
	strat_desc = "W\195\164hle die Laufstrategie aus",
	strat_validate = { "Kreisf\195\182rmig , L/R", "Kreisf\195\182rmig , R/L", "Durch laufen", "Vier Punkte" },

	setstrategy_name = "Strategie verteilen",
	setstrategy_desc = "Jetzige Strategie auf die Schlachtgruppe verteilen",

	["Thaddius strategy is set to "] = "Thaddius Strategie wurde ge\195\164ndert auf ",
	["Make sure everyone in the raid has the same strategy set!"] = "Stellt sicher das jeder in der Schlachtgruppe die selbe Strategie eingestellt hat!",
	["Invalid Thaddius strategy, resetting to default."] = "Ung\195\188ltige Thaddius Strategie, Strategie wurde auf Standard gesetzt.",
	["You can't broadcast the strategy if you are not the leader or promoted in the raid group."] = "Du kannst keine Strategie verteilen solange du nicht Schlachtgruppenleiter oder dazu berechtigt bist.",
	["Broadcasting strategy ..."] = "Strategie wird verteilt ...",
	["Strategy broadcast detected from %s. Strategy set to %s."] = "Strategieverteilung von %s erkannt. Strategie wurde auf [%s] gesetzt",
	["Invalid Thaddius strategy received from %s."] = "Ung\195\188ltige Thaddius Strategie von %s erhalten.",


	warnleft   = "<----  Geh Links  <---- Geh Links <----",
	warnright  = "---->  Geh Rechts  ----> Geh Rechts ---->",
	warnacross = "^^^^ Seitenwechseln ^^^^ Seitenwechseln ^^^^",

} end )


----------------------------------
--      Module Declaration      --
----------------------------------

BigWigsThaddiusArrows = BigWigs:NewModule(myname)
local arrows = BigWigsThaddiusArrows
local strategies = L["strat_validate"]
local stratCircularLR, stratCircularRL, stratThrough, fourStates = unpack(strategies)
arrows.external = true
arrows.defaultDB = {enabled=true, strat=stratCircularLR, graphic=true, text=true, sound=true}

BigWigsThaddiusArrows.strat_four_states =
{
	[1] = {
		change = { direction = "Right", state = 3 },
		nochange = { direction = "Left", state = 2 },
	},
	[2] = {
		change = { direction = "Left", state = 4 },
		nochange = { direction = "Right", state = 1 },
	},
	[3] = {
		change = { direction = "Left", state = 1 },
		nochange = { direction = "Right", state = 4 },
	},
	[4] = {
		change = { direction = "Right", state = 2 },
		nochange = { direction = "Left", state = 3 },
	},
}

------------------------------
--      Initialization      --
------------------------------

local function strategyIndex(value)
    for i, name in ipairs(strategies) do
        if name == value then return i end
    end
end

local function setStrategy(value)
    if strategyIndex(value) and arrows.db.profile.strat ~= value then
        arrows.db.profile.strat = value
        arrows:ResetArrows()
    end
end

local function toggle(key, name, desc, order)
    return {
        type="toggle", name=name, desc=desc, order=order,
        get=function() return arrows.db.profile[key] end,
        set=function(value)
            arrows.db.profile[key] = value
            if key == "enabled" then arrows:ResetArrows()
            elseif key == "graphic" and not value then arrows:HideArrow() end
        end,
    }
end

arrows.menuOptions = {
    type="group", name=myname,
    args={
        enabled=toggle("enabled", "启用跑位助手", "随塔迪乌斯的极性转换提示跑位", 1),
        strat={
            type="text", name=L["strat_name"], desc=L["strat_desc"], order=2,
            get=function() return arrows.db.profile.strat end,
            set=setStrategy, validate=strategies,
        },
        graphic=toggle("graphic", L["graphic_name"], L["graphic_desc"], 3),
        text=toggle("text", L["text_name"], L["text_desc"], 4),
        sound=toggle("sound", L["sound_name"], L["sound_desc"], 5),
        broadcast={
            type="execute", name=L["setstrategy_name"], desc=L["setstrategy_desc"], order=6,
            disabled=function() return not (IsRaidLeader() or IsRaidOfficer()) end,
            func=function() arrows:BroadCastStrategy() end,
        },
    },
}

-- Draw once using native solid textures. Each slice is perpendicular to the shaft.
local function createArrow(direction, x, y)
    local f = CreateFrame("Frame", nil, UIParent)
    f:SetFrameStrata("MEDIUM")
    f:SetWidth(200)
    f:SetHeight(200)
    f:SetPoint("CENTER", UIParent, "CENTER", x, y)
    local function slice(offset, length, width, border)
        local t = f:CreateTexture(nil, border and "BACKGROUND" or "ARTWORK")
        if direction == "Across" then
            t:SetWidth(width)
            t:SetHeight(length)
            t:SetPoint("CENTER", f, "CENTER", 0, offset)
        else
            t:SetWidth(length)
            t:SetHeight(width)
            t:SetPoint("CENTER", f, "CENTER", direction == "Left" and -offset or offset, 0)
        end
        if border then t:SetTexture(.1,.04,0,.95) else t:SetTexture(1,.82,.1,1) end
    end
    slice(-36,116,46,true)
    slice(-36,108,38,false)
    for i=0,19 do
        slice(16+4*i,12,168-8*i,true)
        slice(16+4*i,4,160-8*i,false)
    end
    f:Hide()
    return f
end

function arrows:OnRegister()
    if not strategyIndex(self.db.profile.strat) then self.db.profile.strat = stratCircularLR end
    self.frames = {}
end

function arrows:HideArrow()
    self:CancelScheduledEvent("ThaddiusArrows_Hide")
    for _,f in pairs(self.frames) do f:Hide() end
end

function arrows:ResetArrows()
    self:HideArrow()
    self.previousCharge = nil
    self.strat_four_current = 1
end

function arrows:OnEnable()
    self:ResetArrows()
    self:RegisterEvent("BigWigs_ThaddiusCharge", "Charge")
    self:RegisterEvent("BigWigs_ThaddiusReset", "ResetArrows")
    self:RegisterEvent("BigWigs_RecvSync")
    self:ThrottleSync(2, "ThaddiusArrowsStrategy")
end

function arrows:OnDisable()
    self:ResetArrows()
end

function arrows:BroadCastStrategy()
    if not IsRaidLeader() and not IsRaidOfficer() then
        self:Print(L["You can't broadcast the strategy if you are not the leader or promoted in the raid group."])
        return
    end
    local index = strategyIndex(self.db.profile.strat)
    if index then
        self:Print(L["Broadcasting strategy ..."])
        self:Sync("ThaddiusArrowsStrategy "..index)
    end
end

function arrows:BigWigs_RecvSync(sync, rest, nick)
    if sync ~= "ThaddiusArrowsStrategy" or not rest or not nick or nick == UnitName("player") then return end
    local promoted = false
    for i=1,GetNumRaidMembers() do
        local name, rank = GetRaidRosterInfo(i)
        if name == nick and rank and rank > 0 then promoted = true break end
    end
    if not promoted then return end
    -- Accept numeric strategy IDs and legacy broadcasts by name.
    local index = tonumber(rest) or strategyIndex(rest)
    if not index or not strategies[index] then
        self:Print(string.format(L["Invalid Thaddius strategy received from %s."], nick))
        return
    end
    setStrategy(strategies[index])
    self:Print(string.format(L["Strategy broadcast detected from %s. Strategy set to %s."], nick, strategies[index]))
end

local directions = {
    Left={x=-250,y=100,sound="Alert",text=L["warnleft"]},
    Right={x=250,y=100,sound="Alarm",text=L["warnright"]},
    Across={x=0,y=200,sound="Info",text=L["warnacross"]},
}

function arrows:Direction(direction)
    local cue = directions[direction]
    if self.db.profile.graphic then
        if not self.frames[direction] then self.frames[direction] = createArrow(direction, cue.x, cue.y) end
        self.frames[direction]:Show()
        self:ScheduleEvent("ThaddiusArrows_Hide", self.HideArrow, 4, self)
    end
    if self.db.profile.sound then self:Sound(cue.sound) end
    if self.db.profile.text then self:Message(cue.text, "Red", true) end
end

function arrows:Charge(charge)
    if not self.db.profile.enabled then return end
    if charge ~= TL["positivetype"] and charge ~= TL["negativetype"] then return end
    self:HideArrow()
	local strat = self.db.profile.strat
	if charge == self.previousCharge then
		if strat == stratCircularLR then
			self:Direction("Left")
		elseif strat == stratCircularRL then
			self:Direction("Right")
		elseif strat == fourStates then
			self:Direction(self.strat_four_states[self.strat_four_current].nochange.direction)
			self.strat_four_current = self.strat_four_states[self.strat_four_current].nochange.state
		end
		self.previousCharge = charge
	else
		if self.previousCharge then
			if strat == stratCircularLR then
				self:Direction("Right")
			elseif strat == stratThrough then
				self:Direction("Across")
			elseif strat == stratCircularRL then
				self:Direction("Left")
			elseif strat == fourStates then
				self:Direction(self.strat_four_states[self.strat_four_current].change.direction)
				self.strat_four_current = self.strat_four_states[self.strat_four_current].change.state
			end
		else
			-- First charge
			if charge == TL["positivetype"] then
				if strat == stratCircularLR then
					self:Direction("Left")
				elseif strat == stratCircularRL then
					self:Direction("Right")
				elseif strat == fourStates then
					self:Direction("Right")
					self.strat_four_current = 3
				end
			elseif charge == TL["negativetype"] then
				if strat == stratCircularLR then
					self:Direction("Right")
				elseif strat == stratCircularRL then
					self:Direction("Left")
				elseif strat == stratThrough then
					self:Direction("Across")
				elseif strat == fourStates then
					self:Direction("Left")
					self.strat_four_current = 2
				end
			end
		end
		self.previousCharge = charge
	end
end

