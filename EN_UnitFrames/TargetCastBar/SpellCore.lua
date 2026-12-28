




local Cast          = {}        local casts     = {}
local InstaBuff     = {}        local iBuffs    = {}
Cast.__index        = Cast
InstaBuff.__index   = InstaBuff

local playerName = UnitName("player")
local tradeSamples = {}

local FOCUS_CHANNELED_SPELLCASTS_TO_TRACK, FOCUS_INSTANT_SPELLCASTS_TO_TRACK =
      FOCUS_CHANNELED_SPELLCASTS_TO_TRACK, FOCUS_INSTANT_SPELLCASTS_TO_TRACK

local FOCUS_SPELLCASTS_TO_TRACK, FOCUS_TRADECASTS_TO_TRACK =
      FOCUS_SPELLCASTS_TO_TRACK, FOCUS_TRADECASTS_TO_TRACK



local tinsert, tremove, strfind, gsub, ipairs, pairs, GetTime, GetNetStats, setmetatable, tgetn, strlower =
      table.insert, table.remove, string.find, string.gsub, ipairs, pairs, GetTime, GetNetStats, setmetatable, table.getn, string.lower

Cast.create = function(caster, spell, info, timeMod, time, inv)
	local acnt = {
		caster      = caster,
		spell       = spell,
		icon        = info.icon,
		timeStart   = time,
		timeEnd     = time + info.casttime * timeMod,
		tick        = info.tick or 0,
		inverse     = inv,
		immune      = info.immune
	}

	acnt.nextTick = info.tick and time + acnt.tick or acnt.timeEnd
	setmetatable(acnt, Cast)

	return acnt
end

InstaBuff.create = function(c, b, list, time)
	local acnt = {
		caster       = c,
		spell        = b,
		timeMod      = list.mod,
		spellList    = list.list,
		timeStart    = time,
		timeEnd      = time + 10
	}

	setmetatable(acnt, InstaBuff)

	return acnt
end

local getAvgLatency = function()
	local _, _, lat = GetNetStats()
	return lat / 1000
end

local getTimeMinusPing = function()
	return GetTime() - 0.1 -- getAvgLatency() -- standby for now
end

local removeExpiredTableEntries = function(time, tab)
	local i = 1
	for k, v in pairs(tab) do
		if time > v.timeEnd then
			tremove(tab, i)
		end
		i = i + 1
	end
end

local forceHideTableItem = function(tab, caster, spell)
 for i=table.getn(tab),1,-1 do
  local v=tab[i]
  if v.caster==caster and (not spell or v.spell==spell) then tremove(tab,i) end
 end
end


local tableMaintenance = function(reset)
	if reset then
		casts = {}
		iBuffs = {}
		tradeSamples = {}
		return
	end

	local getTime = GetTime()
	local latency = getAvgLatency()
	local i = 1
	for k, v in pairs(casts) do
		if getTime > v.timeEnd or getTime > v.nextTick + latency then -- channeling cast verification
			tremove(casts, i)
		end
		i = i + 1
	end

	removeExpiredTableEntries(getTime, iBuffs) -- casting speed buffs

end

local removeDoubleCast = function(caster)
	local k = 1
	for i, j in pairs(casts) do
		if j.caster == caster then tremove(casts, k) end
		k = k + 1
	end
end

local checkForChannels = function(caster, spell)
	local k = 1
	for i, j in pairs(casts) do
		if j.caster == caster and j.spell == spell then
			j.nextTick = GetTime() + j.tick
			return true
		end
		k = k + 1
	end
	return false
end

local checkforCastTimeModBuffs = function(caster, spell)
	local k = 1
	for i, j in iBuffs do
		if j.caster == caster then
			if j.spellList[1] ~= "all" then
				local a, lastT = 1, 1
				for b, c in j.spellList do
					if c == spell then
						if lastT ~= 0 then -- priority to buffs that proc instant cast
							lastT = j.timeMod
						end
					end
				end
				return lastT
			else
				return j.timeMod
			end
		end
		k = k + 1
	end

	return 1
end

local newCast = function(caster, spell, channel, tradeTime, calibrating)
	if tradeTime then
		local info = FOCUS_TRADECASTS_TO_TRACK[spell]
		if not info then return end
		forceHideTableItem(casts, caster, nil)
		local n = Cast.create(caster, spell, info, tradeTime / info.casttime, GetTime(), false)
		n.calibrating = calibrating
		tinsert(casts, n)
		return
	end

	local getTime = getTimeMinusPing()
	local info

	if channel then
		if FOCUS_CHANNELED_SPELLCASTS_TO_TRACK[spell] then
			info = FOCUS_CHANNELED_SPELLCASTS_TO_TRACK[spell]
		end
	else
		removeDoubleCast(caster)
		if FOCUS_SPELLCASTS_TO_TRACK[spell] then
			info = FOCUS_SPELLCASTS_TO_TRACK[spell]
		else
			info = FOCUS_TRADECASTS_TO_TRACK[spell]
		end
	end

	if info then
		if not checkForChannels(caster, spell) then
			removeDoubleCast(caster)
			local tMod = checkforCastTimeModBuffs(caster, spell)
			if tMod > 0 then
				local n = Cast.create(caster, spell, info, tMod, getTime, channel)
				tinsert(casts, n)
			end
		end
	end
end

-- Learn only from consecutive completions by the same player and recipe.
local function TradeCraftComplete()
	if not arg1 then return end
	local _, _, caster, spell = strfind(arg1, "^(.+)制造了(.+)。$")
	local info = spell and FOCUS_TRADECASTS_TO_TRACK[spell]
	if not info or not info.casttime or info.casttime <= 0 then return end
	if caster == "你" then caster = UnitName("player") end
	if not caster then return end
	if type(EUF_TradeCastTimes) ~= "table" then EUF_TradeCastTimes = {} end
	local now = GetTime()
	local preset = info.casttime
	local saved = EUF_TradeCastTimes[spell]
	if type(saved) ~= "number" or saved <= 0 then saved = nil end
	local last = tradeSamples[caster]
	local sample
	if last and last.spell == spell then
		local elapsed = now - last.time
		if elapsed >= 0.5 and elapsed <= math.max(preset, saved or preset) * 2 then
			sample = elapsed
		end
	end
	local duration = saved
	if sample then
		if saved and math.abs(sample - saved) <= 0.2 then
			duration = saved
		elseif math.abs(sample - preset) <= 0.2 then
			duration = preset
		elseif last.sample and math.abs(sample - last.sample) <= 0.2 then
			duration = (sample + last.sample) / 2
		else
			duration = nil
		end
	end
	tradeSamples[caster] = {spell=spell, time=now, sample=sample}
	if duration then
		EUF_TradeCastTimes[spell] = duration
		newCast(caster, spell, false, duration, false)
	else
		newCast(caster, spell, false, math.max(preset, sample or preset) * 2, true)
	end
end

local newIBuff = function(caster, buff)

	local getTime = getTimeMinusPing()
	local b = InstaBuff.create(caster, buff, FOCUS_TIME_MODIFIER_BUFFS_TO_TRACK[buff], getTime)
	tinsert(iBuffs, b)
end

local CastCraftPerform = function()

	local pcast 	= '你施放了(.+)。'
	local cast		= '(.+)施放了(.+)。'
	local bcast 	= '(.+)开始施放(.+)。'
	local craft 	= '(.+) -> (.+)。'
	local perform 	= '(.+)使用(.+)。'
	local bperform 	= '(.+)开始施展(.+)。'
	local performOn = '(.+)对(.+)使用(.+)。'
	local pcastFin 	= '你对(.+)施放了(.+)。'
	local castFin 	= '(.+)对(.+)施放了(.+)。'

	local fpcast = strfind(arg1, pcast)
	local fcast = strfind(arg1, cast)
	local fbcast = strfind(arg1, bcast)
	local fcraft = strfind(arg1, craft)
	local fperform = strfind(arg1, perform)
	local fbperform = strfind(arg1, bperform)
	local fperformOn = strfind(arg1, performOn)

	local fpcastFin = strfind(arg1, pcastFin)
	local fcastFin = strfind(arg1, castFin)

	if fbcast or fcraft then
		local m = fbcast and bcast or fcraft and craft or fperform and perform
		local c = gsub(arg1, m, '%1')
		local s = gsub(arg1, m, '%2')

		newCast(c, s, false)

	elseif fperform or fbperform or fperformOn then
		local m = fperform and perform or fbperform and bperform or fperformOn and performOn
		local c = gsub(arg1, m, '%1')
		local s = gsub(arg1, m, '%2')
		newCast(c, s, fperform and true or false)

	elseif fcast then
		local m = cast
		local c = gsub(arg1, m, '%1')
		local s = gsub(arg1, m, '%2')

		if FOCUS_SPELLCASTS_TO_TRACK[s] then
			newCast(c, s, false)
		else
			forceHideTableItem(casts, c, nil)
		end
	end

	return fcast or fbcast or fpcast or fperform or fbperform or fpcastFin or fcastFin or fperformOn
end

local DirectInterrupt = function()
	local pintrr 	= '你打断了(.+)的(.+)。'			local fpintrr  	= strfind(arg1, pintrr)
	local intrr 	= '(.+)打断了(.+)的(.+)。'		local fintrr  	= strfind(arg1, intrr)

	if fpintrr or fintrr then
		local m = fpintrr and pintrr or intrr
		local t = fpintrr and gsub(arg1, m, '%1') or gsub(arg1, m, '%2')
		local s = fpintrr and gsub(arg1, m, '%2') or gsub(arg1, m, '%3')

		forceHideTableItem(casts, t, nil)
	end

	return fpintrr  or fintrr
end

local GainAfflict = function()
	local gain 		= '(.+)获得了(.+)的效果。'								local fgain = strfind(arg1, gain)
	local pgain 	= '你获得了(.+)的效果。'								local fpgain = strfind(arg1, pgain)
	local afflict 	= '(.+)受到了(.+)效果的影响。' 					local fafflict = strfind(arg1, afflict)
	local pafflict 	= '你受到了(.+)效果的影响。' 					local fpafflict = strfind(arg1, pafflict)

	if fgain or fpgain then
		local m = fgain and gain or fpgain and pgain
		local c = fgain and gsub(arg1, m, '%1') or fpgain and playerName
		local s = fgain and gsub(arg1, m, '%2') or fpgain and gsub(arg1, m, '%1')

		if FOCUS_INTERRUPT_BUFFS_TO_TRACK[s] then
			forceHideTableItem(casts, c, nil)
		end

		if FOCUS_CHANNELED_SPELLCASTS_TO_TRACK[s] then
			newCast(c, s, true)
		end

		if FOCUS_TIME_MODIFIER_BUFFS_TO_TRACK[s] then
			newIBuff(c, s)
		end

	elseif fafflict or fpafflict then
		local m = fafflict and afflict or fpafflict and pafflict
		local c = fafflict and gsub(arg1, m, '%1') or fpafflict and playerName
		local s = fafflict and gsub(arg1, m, '%2') or fpafflict and gsub(arg1, m, '%1')

		if FOCUS_INTERRUPT_BUFFS_TO_TRACK[s] then
			forceHideTableItem(casts, c, nil)
		end

		if FOCUS_TIME_MODIFIER_BUFFS_TO_TRACK[s] then
			newIBuff(c, s)
		end
	end

	return fgain or fpgain or fafflict or fpafflict
end

local FadeRem = function()
	local fade 		= '(.+)效果从(.+)身上消失。'					local ffade = strfind(arg1, fade)
	local rem 		= '(.+)的(.+)被移除了。'						local frem = strfind(arg1, rem)
	local prem 		= '你的(.+)被移除了。'							local fprem = strfind(arg1, prem)

	if ffade then
		local m = fade
		local c = gsub(arg1, m, '%2')
		local s = gsub(arg1, m, '%1')

		c = c == 'you' and playerName or c




		if FOCUS_CHANNELED_SPELLCASTS_TO_TRACK[s] then
			forceHideTableItem(casts, c, nil)
		end

		if FOCUS_TIME_MODIFIER_BUFFS_TO_TRACK[s] then
			forceHideTableItem(iBuffs, c, s)
		end
	elseif frem or fprem then
		local m = frem and rem or fprem and prem
		local c = frem and gsub(arg1, m, '%1') or fprem and playerName
		local s = frem and gsub(arg1, m, '%2') or fprem and gsub(arg1, m, '%1')




		if FOCUS_TIME_MODIFIER_BUFFS_TO_TRACK[s] then
			forceHideTableItem(iBuffs, c, s)
		end
	end

	return ffade or frem or fprem
end



local HitsCrits = function()
	local hits = '(.+)的(.+)击中(.+)造成(.+)点' 			local fhits = strfind(arg1, hits)
	local crits = '(.+)的(.+)致命一击对(.+)造成(.+)点' 		local fcrits = strfind(arg1, crits)
	local absb = '(.+)的(.+)被(.+)吸收了。'					local fabsb = strfind(arg1, absb)

	local phits = '你的(.+)击中(.+)造成(.+)点' 				local fphits = strfind(arg1, phits)
	local pcrits = '你的(.+)对(.+)造成(.+)的致命一击伤害' 	local fpcrits = strfind(arg1, pcrits)
	local pabsb = '你的(.+)被(.+)吸收了。'					local fpabsb = strfind(arg1, pabsb)

	local channelDotRes = "(.+)的(.+)被(.+)抵抗了。"		local fchannelDotRes = strfind(arg1, channelDotRes)
	local pchannelDotRes = "(.+)的(.+)被抵抗了"				local fpchannelDotRes = strfind(arg1, pchannelDotRes)

	if fhits or fcrits or fabsb then
		local m = fhits and hits or fcrits and crits or fabsb and absb
		local c = gsub(arg1, m, '%1')
		local s = gsub(arg1, m, '%2')
		local t = gsub(arg1, m, '%3')

		t = t == 'you' and playerName or t

		if FOCUS_INSTANT_SPELLCASTS_TO_TRACK[s] then
			forceHideTableItem(casts, c, nil)
		end

		
		if FOCUS_SPELLCASTS_TO_TRACK[s] then
			removeDoubleCast(c)
		end

		local channelSpell = FOCUS_CHANNELED_SPELLCASTS_TO_TRACK[s]
		if channelSpell and channelSpell.tick then
			newCast(c, s, true)
		end

		if FOCUS_INTERRUPTS_TO_TRACK[s] then
			forceHideTableItem(casts, t, nil)
		end

		
	end

	if fphits or fpcrits or fpabsb then
		local m = fphits and phits or fpcrits and pcrits or fpabsb and pabsb
		local s = gsub(arg1, m, '%1')
		local t = gsub(arg1, m, '%2')

		if FOCUS_INTERRUPTS_TO_TRACK[s] then
			forceHideTableItem(casts, t, nil)


		end

		
	end

	return fhits or fcrits or fphits or fpcrits or fabsb or fpabsb --or ffails
end



local channelDot = function()
	local channelDot 	= "(.+)的(.+)使(.+)受到了(.+)点伤害。"		local fchannelDot = strfind(arg1, channelDot)
	local channelpDot 	= '你的(.+)使(.+)受到了(.+)点伤害。'		local fchannelpDot	= strfind(arg1, channelpDot)
	local pchannelDot 	= "你受到(.+)点伤害（(.+)的(.+)）。"		local fpchannelDot = strfind(arg1, pchannelDot)

	local MDrain = '(.+)的(.+)从(.+)身上吸取了(.+)点法力值。' 		local fMDrain = strfind(arg1, MDrain)

	if fchannelDot then
		local m = channelDot
		local c = gsub(arg1, m, '%3')
		local s = gsub(arg1, m, '%4')
		local t = gsub(arg1, m, '%1')

		if FOCUS_CHANNELED_SPELLCASTS_TO_TRACK[s] then

			newCast(c, s, true)
		end

		
	end

	if fpchannelDot then
		local m = pchannelDot
		local c = gsub(arg1, m, '%2')
		local s = gsub(arg1, m, '%3')

		if FOCUS_CHANNELED_SPELLCASTS_TO_TRACK[s] then
			newCast(c, s, true)
		end

		
	end

	if fMDrain then
		local m = MDrain
		local c = gsub(arg1, m, '%1')
		local s = gsub(arg1, m, '%2')

		if FOCUS_CHANNELED_SPELLCASTS_TO_TRACK[s] then

			newCast(c, s, true)
		end
	end

	return fchannelDot or fpchannelDot or fchannelpDot or fMDrain
end

local playerDeath = function()
	local pdie 		= '你死了。'				local fpdie		= strfind(arg1, pdie)
	local dies		= '(.+)死亡了。'			local fdies		= strfind(arg1, dies)
	local slain 	= '(.+)被(.+)干掉了！'		local fslain 	= strfind(arg1, slain)
	local pslain 	= '你杀死了(.+)！'			local fpslain 	= strfind(arg1, pslain)

	if fpdie or fdies or fslain or fpslain then
		local m = fdies and dies or fslain and slain or fpslain and pslain
		local c = fpdie and playerName or gsub(arg1, m, '%1')

		if fpdie then

		else
			forceHideTableItem(casts, c, nil)
		end
	end

	return fpdie or fdies or fslain or fpslain
end

local fear = function()
	local fear = strfind(arg1, "(.+)充满恐惧地想要转身逃跑！")

	if fear then
		local target = arg2
		forceHideTableItem(casts, target)
	end

	return fear
end


local parsingCheck = function(out, display)
	if (not out) and display then
		print('Parsing failed:')
		print(event)
		print(arg1)
	end
end

local combatlogParser = function()

	local pSpell 	= 'CHAT_MSG_SPELL_PERIODIC_(.+)'		local fpSpell 		= strfind(event, pSpell)
	local breakAura = 'CHAT_MSG_SPELL_BREAK_AURA'			local fbreakAura 	= strfind(event, breakAura)
	local auraGone	= 'CHAT_MSG_SPELL_AURA_GONE_(.+)'		local fauraGone 	= strfind(event, auraGone)
	local dSpell 	= 'CHAT_MSG_SPELL_(.+)'					local fdSpell 		= strfind(event, dSpell)
	local death		= 'CHAT_MSG_COMBAT_(.+)_DEATH'			local fdeath 		= strfind(event, death)
	local mEmote	= 'CHAT_MSG_MONSTER_EMOTE'				local fmEmote		= strfind(event, mEmote)

	if event == 'CHAT_MSG_SPELL_TRADESKILLS' then
		TradeCraftComplete()
	elseif fpSpell then
		parsingCheck(channelDot() or GainAfflict(), false)

	elseif fbreakAura or fauraGone then
		parsingCheck(FadeRem(), false)

	elseif fdSpell then
		parsingCheck(CastCraftPerform() or DirectInterrupt() or HitsCrits(), false)

	elseif fdeath then
		parsingCheck(playerDeath(), false)

	elseif fmEmote then
		parsingCheck(fear(), false)
	else


	end
end


EUF_GetCast = function(caster)
	if caster then
		for k, v in pairs(casts) do
			if v.caster == caster then
				return v
			end
		end
	end

	return nil
end


do
	local refresh, interval = 0, 0.39

	local function OnUpdate()
		refresh = refresh - arg1
		if refresh < 0 then
			tableMaintenance(false)
			refresh = interval
		end
	end

	local events = CreateFrame("Frame")
	local f = CreateFrame("Frame")
	events:RegisterEvent("VARIABLES_LOADED")
	events:SetScript("OnEvent", function()
		if event == "VARIABLES_LOADED" then

			events:UnregisterEvent("VARIABLES_LOADED")
			events:RegisterEvent("PLAYER_ENTERING_WORLD")
			events:RegisterEvent("PLAYER_ALIVE") -- Releases from death to a graveyard
			events:SetScript("OnUpdate", OnUpdate)
			f:SetScript("OnEvent", combatlogParser)
		else
			tableMaintenance(true)
		end
	end)

	f:RegisterEvent'CHAT_MSG_MONSTER_EMOTE'
	
	f:RegisterEvent'CHAT_MSG_SPELL_TRADESKILLS'
	f:RegisterEvent'CHAT_MSG_SPELL_SELF_BUFF'
	f:RegisterEvent'CHAT_MSG_SPELL_SELF_DAMAGE'
	f:RegisterEvent'CHAT_MSG_SPELL_FRIENDLYPLAYER_DAMAGE'
	f:RegisterEvent'CHAT_MSG_SPELL_FRIENDLYPLAYER_BUFF'
	f:RegisterEvent'CHAT_MSG_SPELL_HOSTILEPLAYER_DAMAGE'
	f:RegisterEvent'CHAT_MSG_SPELL_HOSTILEPLAYER_BUFF'
	f:RegisterEvent'CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF'
	f:RegisterEvent'CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE'
	f:RegisterEvent'CHAT_MSG_SPELL_CREATURE_VS_PARTY_BUFF'
	f:RegisterEvent'CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE'
	f:RegisterEvent'CHAT_MSG_SPELL_CREATURE_VS_SELF_BUFF'
	f:RegisterEvent'CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE'
	f:RegisterEvent'CHAT_MSG_SPELL_PARTY_BUFF'
	f:RegisterEvent'CHAT_MSG_SPELL_PARTY_DAMAGE'
	f:RegisterEvent'CHAT_MSG_SPELL_PERIODIC_HOSTILEPLAYER_BUFFS'
	f:RegisterEvent'CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_BUFFS'
	f:RegisterEvent'CHAT_MSG_SPELL_PERIODIC_HOSTILEPLAYER_DAMAGE'
	f:RegisterEvent'CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE'
	f:RegisterEvent'CHAT_MSG_SPELL_PERIODIC_SELF_BUFFS'
	f:RegisterEvent'CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE'
	f:RegisterEvent'CHAT_MSG_SPELL_PERIODIC_PARTY_BUFFS'
	f:RegisterEvent'CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE'
	f:RegisterEvent'CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE'
	f:RegisterEvent'CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS'
	f:RegisterEvent'CHAT_MSG_SPELL_BREAK_AURA'
	f:RegisterEvent'CHAT_MSG_SPELL_AURA_GONE_SELF'
	f:RegisterEvent'CHAT_MSG_SPELL_AURA_GONE_PARTY'
	f:RegisterEvent'CHAT_MSG_SPELL_AURA_GONE_OTHER'
	f:RegisterEvent'CHAT_MSG_SPELL_DAMAGESHIELDS_ON_SELF'
	f:RegisterEvent'CHAT_MSG_SPELL_DAMAGESHIELDS_ON_OTHERS'
	f:RegisterEvent'CHAT_MSG_COMBAT_HOSTILE_DEATH'
	f:RegisterEvent'CHAT_MSG_COMBAT_FRIENDLY_DEATH'
	f:Hide()
end
