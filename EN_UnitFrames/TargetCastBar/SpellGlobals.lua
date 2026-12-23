-- Taken from enemyFrames by kuuurtz
-- https://github.com/zetone/enemyFrames

if FOCUS_TRADECASTS_TO_TRACK then return end

FOCUS_TRADECASTS_TO_TRACK = {
 -- MISC
  ['钓鱼'] = {['icon'] = [[Interface\Icons\Trade_Fishing]], ['casttime'] = 30},
  -- ALCHEMY
  ['强效治疗药水'] = {['icon'] = [[Interface\Icons\Inv_potion_52]], ['casttime'] = 3},
  ['强效火焰防护药水'] = {['icon'] = [[Interface\Icons\Inv_potion_24]], ['casttime'] = 3},
  ['魔血药剂'] = {['icon'] = [[Interface\Icons\inv_potion_45]], ['casttime'] = 3},
  ['特效治疗药水'] = {['icon'] = [[Interface\Icons\Inv_potion_54]], ['casttime'] = 3},
  ['特效法力药水'] = {['icon'] = [[Interface\Icons\Inv_potion_76]], ['casttime'] = 3},
  ['法力药水'] = {['icon'] = [[Interface\Icons\Inv_potion_72]], ['casttime'] = 3},
  ['迅捷药水'] = {['icon'] = [[Interface\Icons\Inv_potion_95]], ['casttime'] = 3},
  ['转化：奥金'] = {['icon'] = [[Interface\Icons\Inv_misc_stonetablet_05]], ['casttime'] = 25},
 -- BLACKSMITH
  ['劣质磨刀石'] = {['icon'] = [[Interface\Icons\inv_stone_sharpeningstone_01]], ['casttime'] = 5.125},
  ['劣质平衡石'] = {['icon'] = [[Interface\Icons\inv_stone_weightstone_01]], ['casttime'] = 5.125},
  ['粗制磨刀石'] = {['icon'] = [[Interface\Icons\inv_stone_sharpeningstone_02]], ['casttime'] = 5.125},
  ['粗制平衡石'] = {['icon'] = [[Interface\Icons\inv_stone_weightstone_02]], ['casttime'] = 5.125},
  ['重磨刀石'] = {['icon'] = [[Interface\Icons\inv_stone_sharpeningstone_03]], ['casttime'] = 5.125},
  ['重平衡石'] = {['icon'] = [[Interface\Icons\inv_stone_weightstone_03]], ['casttime'] = 5.125},
  ['坚固的磨刀石'] = {['icon'] = [[Interface\Icons\inv_stone_sharpeningstone_04]], ['casttime'] = 5.125},
  ['坚固的平衡石'] = {['icon'] = [[Interface\Icons\inv_stone_weightstone_04]], ['casttime'] = 5.125},
  ['致密磨刀石'] = {['icon'] = [[Interface\Icons\inv_stone_sharpeningstone_05]], ['casttime'] = 8},
  ['致密平衡石'] = {['icon'] = [[Interface\Icons\inv_stone_weightstone_05]], ['casttime'] = 8},
  -- COOKING
  ['烤鼠尾鱼'] = {['icon'] = [[Interface\Icons\Inv_misc_fish_20]], ['casttime'] = 3},
  ['美味风蛇'] = {['icon'] = [[Interface\Icons\Inv_misc_monsterhead_04]], ['casttime'] = 3},
  ['菊花茶'] = {['icon'] = [[Interface\Icons\inv_drink_milk_05]], ['casttime'] = 3},
  -- ENCHANTING
  ['附魔胸甲 - 初级法力'] = {['icon'] = [[Interface\Icons\Ability_warstomp]], ['casttime'] = 5},
  -- ENGINEERING
  ['魔化皮'] = {['icon'] = [[Interface\Icons\inv_misc_rune_05]], ['casttime'] = 12.5},
  ['劣质火药'] = {['icon'] = [[Interface\Icons\inv_misc_dust_01]], ['casttime'] = 5.125},
  ['粗制火药粉'] = {['icon'] = [[Interface\Icons\inv_misc_dust_02]], ['casttime'] = 5.125},
  ['烈性火药'] = {['icon'] = [[Interface\Icons\inv_misc_dust_06]], ['casttime'] = 5.125},
  ['实心炸药'] = {['icon'] = [[Interface\Icons\inv_misc_powder_black]], ['casttime'] = 8},
  ['致密炸药粉'] = {['icon'] = [[Interface\Icons\inv_misc_ammo_gunpowder_01]],['casttime'] = 8},
  
  ['扳手'] = {['icon'] = [[Interface\Icons\inv_misc_wrench_01]], ['casttime'] = 8},
  ['铜质调节器'] = {['icon'] = [[Interface\Icons\inv_gizmo_03]], ['casttime'] = 5.125},
  ['一把螺栓 '] = {['icon'] = [[Interface\Icons\inv_misc_gear_06]], ['casttime'] = 1.5},  
  -- FIRST AID
  ['亚麻绷带'] = {['icon'] = [[Interface\Icons\Inv_misc_bandage_15]], ['casttime'] = 3},
  ['厚亚麻绷带'] = {['icon'] = [[Interface\Icons\Inv_misc_bandage_18]], ['casttime'] = 3},
  ['绒线绷带'] = {['icon'] = [[Interface\Icons\Inv_misc_bandage_14]], ['casttime'] = 3},
  ['厚绒线绷带'] = {['icon'] = [[Interface\Icons\Inv_misc_bandage_17]], ['casttime'] = 3},
  ['丝质绷带'] = {['icon'] = [[Interface\Icons\Inv_misc_bandage_01]], ['casttime'] = 3},
  ['厚丝质绷带'] = {['icon'] = [[Interface\Icons\Inv_misc_bandage_02]], ['casttime'] = 3},
  ['魔纹绷带']  = {['icon'] = [[Interface\Icons\Inv_misc_bandage_19]], ['casttime'] = 3},
  ['厚魔纹绷带'] = {['icon'] = [[Interface\Icons\Inv_misc_bandage_20]], ['casttime'] = 3},
  ['符文布绷带']  = {['icon'] = [[Interface\Icons\Inv_misc_bandage_11]], ['casttime'] = 3},
  ['厚符文布绷带'] = {['icon'] = [[Interface\Icons\Inv_misc_bandage_12]], ['casttime'] = 3},
  -- LEATHERWORKING
  
  ['剥皮'] = {['icon'] = [[Interface\Icons\inv_misc_pelt_wolf_01]], ['casttime'] = 3},
  -- MINING
  ['熔炼铜锭'] = {['icon'] = [[Interface\Icons\Inv_ingot_02]], ['casttime'] = 3},
  ['铜锭'] = {['icon'] = [[Interface\Icons\Inv_ingot_02]], ['casttime'] = 3},
  ['熔炼锡锭'] = {['icon'] = [[Interface\Icons\Inv_ingot_05]], ['casttime'] = 3},
  ['熔炼青铜'] = {['icon'] = [[Interface\Icons\Inv_ingot_02]], ['casttime'] = 3},  
  ['熔炼银锭'] = {['icon'] = [[Interface\Icons\Inv_ingot_01]], ['casttime'] = 3}, 
  ['熔炼金锭'] = {['icon'] = [[Interface\Icons\Inv_ingot_03]], ['casttime'] = 3},
  ['熔炼铁锭'] = {['icon'] = [[Interface\Icons\Inv_ingot_04]], ['casttime'] = 3},
  ['熔炼秘银'] = {['icon'] = [[Interface\Icons\Inv_ingot_06]], ['casttime'] = 3},
  ['熔炼真银'] = {['icon'] = [[Interface\Icons\Inv_ingot_08]], ['casttime'] = 3},
  ['熔炼瑟银'] = {['icon'] = [[Interface\Icons\Inv_ingot_07]], ['casttime'] = 3}, 
  ['瑟银锭'] = {['icon'] = [[Interface\Icons\Inv_ingot_07]], ['casttime'] = 3},  
  -- TAILORING
  ['亚麻布卷'] = {['icon'] = [[Interface\Icons\inv_fabric_linen_02]], ['casttime'] = 3},
  ['毛布卷'] = {['icon'] = [[Interface\Icons\inv_fabric_wool_03]], ['casttime'] = 5.125},
  ['丝绸卷'] = {['icon'] = [[Interface\Icons\inv_fabric_silk_03]], ['casttime'] = 5.125},
  ['魔纹布卷'] = {['icon'] = [[Interface\Icons\inv_fabric_mageweave_03]], ['casttime'] = 8},
  ['符文布卷'] = {['icon'] = [[Interface\Icons\inv_fabric_purplefire_02]], ['casttime'] = 12.5},
}

FOCUS_SPELLCASTS_TO_TRACK = {
 -- MISC & MOB SPELLS
  ['酸液喷射'] = {['icon'] = [[Interface\Icons\spell_nature_acid_01]], ['casttime'] = 3.2},
  ['炸弹'] = {['icon'] = [[Interface\Icons\spell_fire_selfdestruct]], ['casttime'] = 2},
  ['黑泥术'] = {['icon'] = [[Interface\Icons\spell_shadow_callofbone]], ['casttime'] = 3},
  ['投石'] = {['icon'] = [[Interface\Icons\inv_stone_10]], ['casttime'] = 2},
  ['闪电链'] = {['icon'] = [[Interface\Icons\spell_nature_chainlightning]], ['casttime'] = 1.8},
  ['冰链术'] = {['icon'] = [[Interface\Icons\spell_frost_chainsofice]], ['casttime'] = 1.5},
  ['克隆'] = {['icon'] = [[Interface\Icons\spell_shadow_blackplague]], ['casttime'] = 2.5},
  ['慢性毒菌'] = {['icon'] = [[Interface\Icons\spell_shadow_creepingplague]], ['casttime'] = 3},
  ['残废术'] = {['icon'] = [[Interface\Icons\spell_shadow_cripple]], ['casttime'] = 3},
  ['水晶闪耀'] = {['icon'] = [[Interface\Icons\spell_shadow_teleport]], ['casttime'] = 2, ['immune'] = true,},
  ['水晶凝视'] = {['icon'] = [[Interface\Icons\ability_golemthunderclap]], ['casttime'] = 2, ['immune'] = true,},
  ['水晶沉睡'] = {['icon'] = [[Interface\Icons\spell_nature_sleep]], ['casttime'] = 2, ['immune'] = true,},
  ['培植种子'] = {['icon'] = [[Interface\Icons\inv_misc_food_45]], ['casttime'] = 10},
  ['治疗诅咒'] = {['icon'] = [[Interface\Icons\spell_shadow_antishadow]], ['casttime'] = 1},
  ['死木诅咒']  = {['icon'] = [[Interface\Icons\spell_shadow_gathershadows]], ['casttime'] = 2},
  ['玛格拉姆灵魂诅咒'] = {['icon'] = [[Interface\Icons\spell_shadow_unholyfrenzy]], ['casttime'] = 2},
  ['黑暗污泥'] = {['icon'] = [[Interface\Icons\spell_shadow_creepingplague]], ['casttime'] = 5},
  ['恐怖低吼'] = {['icon'] = [[Interface\Icons\ability_racial_cannibalize]], ['casttime'] = 1, ['immune'] = true,},
  ['热疫疲倦'] = {['icon'] = [[Interface\Icons\spell_nature_nullifydisease]], ['casttime'] = 3,},
  ['火焰之盾 II'] = {['icon'] = [[Interface\Icons\spell_fire_immolation]], ['casttime'] = 1,},
  ['烈焰尖刺'] = {['icon'] = [[Interface\Icons\spell_fire_flamebolt]], ['casttime'] = 3,},
  ['烈焰喷溅'] = {['icon'] = [[Interface\Icons\spell_fire_selfdestruct]], ['casttime'] = 3,},  
  ['冰霜凝固'] = {['icon'] = [[Interface\Icons\spell_frost_glacier]], ['casttime'] = 2.5},
  ['熊怪形态'] = {['icon'] = [[Interface\Icons\Inv_misc_monsterclaw_04]], ['casttime'] = 2, ['immune'] = true,},
  ['疾病软泥'] = {['icon'] = [[Interface\Icons\spell_shadow_creepingplague]], ['casttime'] = 2, ['immune'] = true,},
  ['分解'] = {['icon'] = [[Interface\Icons\Inv_Enchant_Disenchant]], ['casttime'] = 3},
  ['喝下初级药水'] = {['icon'] = [[Interface\Icons\Spell_holy_heal]], ['casttime'] = 3},
  ['炸药'] = {['icon'] = [[Interface\Icons\spell_fire_selfdestruct]], ['casttime'] = 1},
  ['陷地图腾'] = {['icon'] = [[Interface\Icons\spell_nature_naturetouchdecay]], ['casttime'] = .5},  
  ['爆炸射击'] = {['icon'] = [[Interface\Icons\spell_fire_fireball02]], ['casttime'] = 1},
  ['冰柱'] = {['icon'] = [[Interface\Icons\spell_frost_frostbolt02]], ['casttime'] = 1.5},
  ['墨汁喷射'] = {['icon'] = [[Interface\Icons\spell_nature_sleep]], ['casttime'] = 1, ['immune'] = true,},
  ['治疗结界'] = {['icon'] = [[Interface\Icons\spell_holy_layonhands]], ['casttime'] = 2},
  ['圣光击'] = {['icon'] = [[Interface\Icons\Spell_holy_holysmite]], ['casttime'] = 2.7},
  ['蜥蜴之矢'] = {['icon'] = [[Interface\Icons\spell_nature_lightning]], ['casttime'] = 2},
  ['闪电吐息'] = {['icon'] = [[Interface\Icons\spell_nature_lightning]], ['casttime'] = 2},
  ['瘟疫之云'] = {['icon'] = [[Interface\Icons\spell_shadow_callofbone]], ['casttime'] = 2,},
  ['瘟疫心灵'] = {['icon'] = [[Interface\Icons\spell_shadow_callofbone]], ['casttime'] = 4},
  ['毒性射击'] = {['icon'] = [[Interface\Icons\ability_poisons]], ['casttime'] = 2,},
  ['快速烈焰防护结界'] = {['icon'] = [[Interface\Icons\spell_fire_sealoffire]], ['casttime'] = 1.5,},
  ['缩小'] = {['icon'] = [[Interface\Icons\spell_shadow_antishadow]], ['casttime'] = 3,},
  ['异种蝎群瘟疫'] = {['icon'] = [[Interface\Icons\spell_nature_nullifydisease]], ['casttime'] = 2,},
  ['减速毒药'] = {['icon'] = [[Interface\Icons\spell_nature_slowpoison]], ['casttime'] = 1,},
  ['毒性喷溅'] = {['icon'] = [[Interface\Icons\spell_nature_corrosivebreath]], ['casttime'] = 2.5,},
  ['特雷莱恩冰触术'] = {['icon'] = [[Interface\Icons\spell_shadow_unsummonbuilding]], ['casttime'] = 3,},
  ['游荡瘟疫'] = {['icon'] = [[Interface\Icons\spell_shadow_callofbone]], ['casttime'] = 2},
  ['弱效寒冰箭'] = {['icon'] = [[Interface\Icons\spell_frost_frostbolt02]], ['casttime'] = 2.2},
  ['凋零之触'] = {['icon'] = [[Interface\Icons\spell_nature_drowsy]], ['casttime'] = 2},
  ['落雷之云'] = {['icon'] = [[Interface\Icons\Spell_Nature_CallStorm]], ['casttime'] = 3},
  -- AHN'QIRAJ
  ['爆炸'] = {['icon'] = [[Interface\Icons\Spell_fire_selfdestruct]], ['casttime'] = 6},
 -- BLACKWING LAIR
  ['暗影烈焰'] = {['icon'] = [[Interface\Icons\Spell_fire_incinerate]], ['casttime'] = 2},
  ['龙翼打击'] = {['icon'] = [[Interface\Icons\Inv_misc_monsterscales_14]],  ['casttime'] = 1},
  ['低沉咆哮']   = {['icon'] = [[Interface\Icons\Spell_fire_fire]], ['casttime'] = 1.75},
 -- BLACKROCK SPIRE
  ['烈焰打击']  = {['icon'] = [[Interface\Icons\Spell_fire_selfdestruct]], ['casttime'] = 6},
 -- ONYXIA
  ['吐息'] = {['icon'] = [[Interface\Icons\Spell_fire_fire]], ['casttime'] = 8},
 -- MOLTEN CORE
  ['黑暗治疗']  = {['icon'] = [[Interface\Icons\Spell_shadow_chilltouch]], ['casttime'] = 2},
  ['统御意志'] = {['icon'] = [[Interface\Icons\Spell_shadow_shadowworddominate]], ['casttime'] = 2},
  ['元素火焰'] = {['icon'] = [[Interface\Icons\Spell_fire_fireball02]], ['casttime'] = .5},
  ['熔岩冲击']  = {['icon'] = [[Interface\Icons\Spell_fire_fireblast]], ['casttime'] = 1},
  ['召唤拉格纳罗斯']   = {['icon'] = [[Interface\Icons\Spell_fire_lavaspawn]], ['casttime'] = 10},
 -- DIRE MAIL
  ['奥术箭']  = {['icon'] = [[Interface\Icons\Spell_arcane_starfire]], ['casttime'] = 1},
 -- STRATHOLME
  ['女妖哀嚎']  = {['icon'] = [[Interface\Icons\Spell_shadow_shadowbolt]], ['casttime'] = 1.5},
  ['毒液喷吐']   = {['icon'] = [[Interface\Icons\Spell_nature_corrosivebreath]], ['casttime'] = 2.5},
  
 -- GLOBAL
 ['黑暗治疗'] = {['icon'] = [[Interface\Icons\Spell_shadow_chilltouch]], ['casttime'] = 2},
 ['逃命专家'] = {['icon'] = [[Interface\Icons\ability_rogue_trip]], ['casttime'] = .5},
 ['炉石'] = {['icon'] = [[Interface\Icons\INV_Misc_Rune_01]], ['casttime'] = 10},
 ['魔尘']  = {['icon'] = [[Interface\Icons\Inv_misc_dust_02]], ['casttime'] = 1.5},
 ['无畏冲锋']  = {['icon'] = [[Interface\Icons\Spell_nature_astralrecal]], ['casttime'] = .1},
 ['催眠术']  = {['icon'] = [[Interface\Icons\Spell_nature_sleep]], ['casttime'] = 1.5},
 ['战争践踏']  = {['icon'] = [[Interface\Icons\Ability_warstomp]], ['casttime'] = .5},

  -- ENGINEERING
 ['劣质铜壳炸弹'] = {['icon'] = [[Interface\Icons\Inv_misc_bomb_09]], ['casttime'] = 1},
 ['大型铜壳炸弹'] = {['icon'] = [[Interface\Icons\Inv_misc_bomb_01]], ['casttime'] = 1},
 ['小型青铜炸弹'] = {['icon'] = [[Interface\Icons\Inv_misc_bomb_09]], ['casttime'] = 1},
 ['重磅青铜炸弹']  = {['icon'] = [[Interface\Icons\Inv_misc_bomb_05]], ['casttime'] = 1},
 ['铁皮手雷'] = {['icon'] = [[Interface\Icons\Inv_misc_bomb_08]], ['casttime'] = 1},
 ['重磅铁制炸弹']   = {['icon'] = [[Interface\Icons\Inv_misc_bomb_01]], ['casttime'] = 1},
 ['秘银破片炸弹'] = {['icon'] = [[Interface\Icons\Inv_misc_bomb_02]], ['casttime'] = 1},
 ['高爆炸弹'] = {['icon'] = [[Interface\Icons\Inv_misc_bomb_07]], ['casttime'] = 1},
 ['瑟银手榴弹']  = {['icon'] = [[Interface\Icons\Inv_misc_bomb_08]], ['casttime'] = 1},
 ['黑铁炸弹']   = {['icon'] = [[Interface\Icons\Inv_misc_bomb_05]], ['casttime'] = 1},
 ['奥术炸弹'] = {['icon'] = [[Interface\Icons\Spell_shadow_mindbomb]], ['casttime'] = 1},

  -- DRUID
 ['纠缠根须']  = {['icon'] = [[Interface\Icons\Spell_nature_stranglevines]], ['casttime'] = 1.5, ['type'] = 'dmg', ['school'] = 'nature', ['class'] = '德鲁伊'},
 ['治疗之触']   = {['icon'] = [[Interface\Icons\Spell_nature_healingtouch]], ['casttime'] = 3,  ['class'] = '德鲁伊'},
 ['休眠']  = {['icon'] = [[Interface\Icons\Spell_nature_sleep]], ['casttime'] = 1.5, ['type'] = 'dmg', ['school'] = 'nature', ['class'] = '德鲁伊'},
 ['复生'] = {['icon'] = [[Interface\Icons\Spell_nature_reincarnation]], ['casttime'] = 2,  ['class'] = '德鲁伊'},
 ['愈合']   = {['icon'] = [[Interface\Icons\Spell_nature_resistnature]], ['casttime'] = 2,  ['class'] = '德鲁伊'},
 ['安抚动物']   = {['icon'] = [[Interface\Icons\Ability_hunter_beastsoothe]], ['casttime'] = 1.5,  ['class'] = '德鲁伊'},
 ['星火术']   = {['icon'] = [[Interface\Icons\Spell_arcane_starfire]], ['casttime'] = 3, ['type'] = 'dmg', ['school'] = 'nature', ['class'] = '德鲁伊'},
 ['传送：月光林地']   = {['icon'] = [[Interface\Icons\Spell_arcane_teleportmoonglade]], ['casttime'] = 10,  ['class'] = '德鲁伊'},
 ['愤怒']  = {['icon'] = [[Interface\Icons\Spell_nature_abolishmagic]], ['casttime'] = 1.5, ['type'] = 'dmg', ['school'] = 'nature', ['class'] = '德鲁伊'},
  -- HUNTER
  ['瞄准射击']  = {['icon'] = [[Interface\Icons\Inv_spear_07]], ['casttime'] = 2.5, ['type'] = 'dmg', ['school'] = 'physical', ['class'] = '猎人', ['immune'] = true,},
  ['解散野兽'] = {['icon'] = [[Interface\Icons\Spell_nature_spiritwolf]], ['casttime'] = 5},
  ['野兽之眼'] = {['icon'] = [[Interface\Icons\Ability_eyeoftheowl]], ['casttime'] = 2},
  ['多重射击']  = {['icon'] = [[Interface\Icons\ability_upgrademoonglaive]], ['casttime'] = 0.5, ['type'] = 'dmg', ['school'] = 'physical', ['class'] = '猎人', ['immune'] = true,},
  ['复活宠物']  = {['icon'] = [[Interface\Icons\Ability_hunter_beastsoothe]], ['casttime'] = 10},
  ['恐吓野兽'] = {['icon'] = [[Interface\Icons\Ability_druid_cower]], ['casttime'] = 1.5, ['type'] = 'dmg', ['school'] = 'physical', ['class'] = '猎人'},
  -- MAGE
--  ['Arcane Missile']  = {[[Interface\Icons\Spell_nature_starfall]], 3},
--  ['Arcane Missiles']  = {[[Interface\Icons\Spell_nature_starfall]], 5},
--  ['Blizzard']   = {[[Interface\Icons\Spell_frost_icestorm]], 8},
  ['造食术'] = {['icon'] = [[Interface\Icons\Inv_misc_food_73cinnamonroll]], ['casttime'] = 3, ['class'] = '法师'},
  ['造水术']   = {['icon'] = [[Interface\Icons\Inv_drink_18]], ['casttime'] = 3, ['class'] = '法师'},
  ['制造魔法玛瑙'] = {['icon'] = [[Interface\Icons\Inv_misc_gem_emerald_01]], ['casttime'] = 3, ['class'] = '法师'},
  ['制造魔法黄水晶']  = {['icon'] = [[Interface\Icons\Inv_misc_gem_opal_01]], ['casttime'] = 3, ['class'] = '法师'},
  ['制造魔法翡翠'] = {['icon'] = [[Interface\Icons\Inv_misc_gem_emerald_02]], ['casttime'] = 3, ['class'] = '法师'},
  ['制造魔法红宝石'] = {['icon'] = [[Interface\Icons\Inv_misc_gem_ruby_01]], ['casttime'] = 3, ['class'] = '法师'},
--  ['Evocation']  = {[[Interf ace\Icons\Spell_nature_purge]], 8},
  ['火球术']   = {['icon'] = [[Interface\Icons\Spell_fire_flamebolt]], ['casttime'] = 3.4, ['class'] = '法师', ['type'] = 'dmg', ['school'] = 'fire', },
  ['寒冰箭']  = {['icon'] = [[Interface\Icons\Spell_frost_frostbolt02]], ['casttime'] = 3.2, ['class'] = '法师', ['type'] = 'dmg', ['school'] = 'frost'},
  ['烈焰风暴'] = {['icon'] = [[Interface\Icons\Spell_fire_selfdestruct]], ['casttime'] = 3, ['class'] = '法师'},
  ['变形术']  = {['icon'] = [[Interface\Icons\Spell_nature_polymorph]], ['casttime'] = 1.5, ['class'] = '法师', ['type'] = 'dmg', ['school'] = 'arcane',},
  ['变形术：猪']   = {['icon'] = [[Interface\Icons\Spell_magic_polymorphpig]], ['casttime'] = 1.5, ['class'] = '法师', ['type'] = 'dmg', ['school'] = 'arcane',},
  ['变形术：龟'] = {['icon'] = [[Interface\Icons\Ability_hunter_pet_turtle]], ['casttime'] = 1.5, ['class'] = '法师', ['type'] = 'dmg', ['school'] = 'arcane',},
  ['传送门：达纳苏斯'] = {['icon'] = [[Interface\Icons\Spell_arcane_portaldarnassus]], ['casttime'] = 10},
  ['传送门：雷霆崖']  = {['icon'] = [[Interface\Icons\Spell_arcane_portalthunderbluff]], ['casttime'] = 10},
  ['传送门：铁炉堡'] = {['icon'] = [[Interface\Icons\Spell_arcane_portalironforge]], ['casttime'] = 10},
  ['传送门：奥格瑞玛'] = {['icon'] = [[Interface\Icons\Spell_arcane_portalorgrimmar]], ['casttime'] = 10},
  ['传送门：暴风城'] = {['icon'] = [[Interface\Icons\Spell_arcane_portalstormwind]], ['casttime'] = 10},
  ['传送门：幽暗城'] = {['icon'] = [[Interface\Icons\Spell_arcane_portalundercity]], ['casttime'] = 10},
  ['传送：达纳苏斯']   = {['icon'] = [[Interface\Icons\Spell_arcane_teleportdarnassus]], ['casttime'] = 10},
  ['传送：雷霆崖'] = {['icon'] = [[Interface\Icons\Spell_arcane_teleportthunderbluff]],['casttime'] = 10},
  ['传送：铁炉堡']   = {['icon'] = [[Interface\Icons\Spell_arcane_portalironforge]], ['casttime'] = 10},
  ['传送：奥格瑞玛']   = {['icon'] = [[Interface\Icons\Spell_arcane_teleportorgrimmar]], ['casttime'] = 10},
  ['传送：暴风城']   = {['icon'] = [[Interface\Icons\Spell_arcane_teleportstormwind]], ['casttime'] = 10},
  ['传送：幽暗城']   = {['icon'] = [[Interface\Icons\Spell_arcane_teleportundercity]], ['casttime'] = 10},
  ['炎爆术']  = {['icon'] = [[Interface\Icons\Spell_fire_fireball02]], ['casttime'] = 6, ['type'] = 'dmg', ['school'] = 'fire', ['class'] = '法师'},
  ['灼烧'] = {['icon'] = [[Interface\Icons\Spell_fire_soulburn]], ['casttime'] = 1.5, ['type'] = 'dmg', ['school'] = 'fire', ['class'] = '法师'},
  -- PALADIN
  ['愤怒之锤']  = {['icon'] = [[Interface\Icons\Ability_ThunderClap]], ['casttime'] = 1},
  ['圣光术']  = {['icon'] = [[Interface\Icons\Spell_holy_holybolt]], ['casttime'] = 2.5},
  ['神圣愤怒']  = {['icon'] = [[Interface\Icons\Spell_holy_weaponmastery]], ['casttime'] = 2},
  ['圣光闪现']   = {['icon'] = [[Interface\Icons\Spell_holy_flashheal]], ['casttime'] = 1.5},
  ['救赎']  = {['icon'] = [[Interface\Icons\Spell_holy_resurrection]], ['casttime'] = 10},
  ['召唤军马']  = {['icon'] = [[Interface\Icons\Spell_nature_swiftness]], ['casttime'] = 3},
  ['召唤战马']   = {['icon'] = [[Interface\Icons\Ability_mount_charger]], ['casttime'] = 3},
  ['超度亡灵'] = {['icon'] = [[Interface\Icons\Spell_holy_turnundead]], ['casttime'] = 1.5},

  -- PRIEST
  ['快速治疗']  = {['icon'] = [[Interface\Icons\Spell_holy_flashheal]], ['casttime'] = 1.5},
  ['强效治疗术'] = {['icon'] = [[Interface\Icons\Spell_holy_greaterheal]], ['casttime'] = 2.5},
  ['治疗术']  = {['icon'] = [[Interface\Icons\Spell_holy_heal]], ['casttime'] = 2.5},
  ['神圣之火']  = {['icon'] = [[Interface\Icons\Spell_holy_searinglight]], ['casttime'] = 3.5, ['type'] = 'dmg', ['school'] = 'holy', ['class'] = '牧师'},
  ['次级治疗术'] = {['icon'] = [[Interface\Icons\Spell_holy_lesserheal]], ['casttime'] = 1.5},
  ['法力燃烧']  = {['icon'] = [[Interface\Icons\Spell_shadow_manaburn]], ['casttime'] = 3, ['type'] = 'dmg', ['school'] = 'shadow', ['class'] = '牧师'},
  ['心灵震爆']  = {['icon'] = [[Interface\Icons\Spell_shadow_unholyfrenzy]], ['casttime'] = 1.5, ['type'] = 'dmg', ['school'] = 'shadow', ['class'] = '牧师'},
  ['精神控制'] = {['icon'] = [[Interface\Icons\Spell_shadow_shadowworddominate]], ['casttime'] = 3, ['type'] = 'dmg', ['school'] = 'shadow', ['class'] = '牧师'},
  ['治疗祷言'] = {['icon'] = [[Interface\Icons\Spell_holy_prayerofhealing02]], ['casttime'] = 3},
  ['复活术'] = {['icon'] = [[Interface\Icons\Spell_holy_resurrection]], ['casttime'] = 10},
  ['束缚亡灵']   = {['icon'] = [[Interface\Icons\Spell_nature_slow]], ['casttime'] = 1.5},
  ['惩击']  = {['icon'] = [[Interface\Icons\Spell_holy_holysmite]], ['casttime'] = 2.5, ['type'] = 'dmg', ['school'] = 'holy', ['class'] = '牧师'},
 -- ROGUE
  ['解除陷阱'] = {['icon'] = [[Interface\Icons\Spell_shadow_grimward]], ['casttime'] = 5},
  ['麻痹毒药']   = {['icon'] = [[Interface\Icons\Spell_nature_nullifydisease]], ['casttime'] = 3},
  ['麻痹毒药 II'] = {['icon'] = [[Interface\Icons\Spell_nature_nullifydisease]], ['casttime'] = 3},
  ['麻痹毒药 III'] = {['icon'] = [[Interface\Icons\Spell_nature_nullifydisease]], ['casttime'] = 3},
  ['速效毒药']   = {['icon'] = [[Interface\Icons\Spell_nature_corrosivebreath]], ['casttime'] = 3},
  ['速效毒药 II'] = {['icon'] = [[Interface\Icons\Spell_nature_corrosivebreath]], ['casttime'] = 3},
  ['速效毒药 III'] = {['icon'] = [[Interface\Icons\Spell_nature_corrosivebreath]], ['casttime'] = 3},
  ['速效毒药 IV'] = {['icon'] = [[Interface\Icons\Spell_nature_corrosivebreath]], ['casttime'] = 3},
  ['速效毒药 V']  = {['icon'] = [[Interface\Icons\Spell_nature_corrosivebreath]], ['casttime'] = 3},
  ['速效毒药 VI'] = {['icon'] = [[Interface\Icons\Spell_nature_corrosivebreath]], ['casttime'] = 3},
  ['致命毒药']   = {['icon'] = [[Interface\Icons\Ability_rogue_dualweild]], ['casttime'] = 3},
  ['致命毒药 II']  = {['icon'] = [[Interface\Icons\Ability_rogue_dualweild]], ['casttime'] = 3},
  ['致命毒药 III'] = {['icon'] = [[Interface\Icons\Ability_rogue_dualweild]], ['casttime'] = 3},
  ['致命毒药 IV']  = {['icon'] = [[Interface\Icons\Ability_rogue_dualweild]], ['casttime'] = 3},
  ['致命毒药 V']  = {['icon'] = [[Interface\Icons\Ability_rogue_dualweild]], ['casttime'] = 3},
  ['致残毒药']  = {['icon'] = [[Interface\Icons\Ability_poisonsting]], ['casttime'] = 3},
  ['开锁']  = {['icon'] = [[Interface\Icons\Spell_nature_moonkey]], ['casttime'] = 5},
  -- SHAMAN
  ['先祖之魂']  = {['icon'] = [[Interface\Icons\Spell_nature_regenerate]], ['casttime'] = 10},
  ['星界传送']   = {['icon'] = [[Interface\Icons\Spell_nature_astralrecal]], ['casttime'] = 10},
  ['治疗链']  = {['icon'] = [[Interface\Icons\Spell_nature_healingwavegreater]], ['casttime'] = 2.5},
  ['闪电链']  = {['icon'] = [[Interface\Icons\Spell_nature_chainlightning]], ['casttime'] = 1.5, ['type'] = 'dmg', ['school'] = 'nature', ['class'] = '萨满祭司'},
  ['视界术']  = {['icon'] = [[Interface\Icons\Spell_nature_farsight]], ['casttime'] = 2},
  ['幽魂之狼']  = {['icon'] = [[Interface\Icons\Spell_nature_spiritwolf]], ['casttime'] = 3},
  ['治疗波'] = {['icon'] = [[Interface\Icons\Spell_nature_healingwavegreater]], ['casttime'] = 2.5},
  ['次级治疗波']   = {['icon'] = [[Interface\Icons\Spell_nature_healingwavelesser]], ['casttime'] = 1.5},
  ['闪电箭']   = {['icon'] = [[Interface\Icons\Spell_nature_lightning]], ['casttime'] = 3.2, ['type'] = 'dmg', ['school'] = 'nature', ['class'] = '萨满祭司'},
 -- 术士
  ['放逐术'] = {['icon'] = [[Interface\Icons\Spell_shadow_cripple]], ['casttime'] = 1.5},
  ['制造火焰石']  = {['icon'] = [[Interface\Icons\Inv_misc_gem_bloodstone_02]], ['casttime'] = 3},
  ['制造特效火焰石'] = {['icon'] = [[Interface\Icons\Inv_stone_04]], ['casttime'] = 3},
  ['制造法术石'] = {['icon'] = [[Interface\Icons\Inv_misc_gem_sapphire_01]], ['casttime'] = 5},
  ['制造特效法术石']  = {['icon'] = [[Interface\Icons\Spell_shadow_soulgem]], ['casttime'] = 3},
  ['奴役恶魔']   = {['icon'] = [[Interface\Icons\Spell_shadow_enslavedemon]], ['casttime'] = 3},
  ['恐惧术']  = {['icon'] = [[Interface\Icons\Spell_shadow_possession]], ['casttime'] = 1.5, ['type'] = 'dmg', ['school'] = 'shadow', ['class'] = '术士'},
  ['恐惧嚎叫']   = {['icon'] = [[Interface\Icons\Spell_shadow_deathscream]], ['casttime'] = 2, ['type'] = 'dmg', ['school'] = 'shadow', ['class'] = '术士'},
  ['献祭']   = {['icon'] = [[Interface\Icons\Spell_fire_immolation]], ['casttime'] = 1.5, ['type'] = 'dmg', ['school'] = 'fire', ['class'] = '术士'},
  ['地狱火'] = {['icon'] = [[Interface\Icons\Spell_fire_incinerate]], ['casttime'] = 2},
  ['末日仪式']   = {['icon'] = [[Interface\Icons\Spell_shadow_antimagicshell]], ['casttime'] = 10},
  ['召唤仪式']   = {['icon'] = [[Interface\Icons\Spell_shadow_twilight]], ['casttime'] = 5},
  ['灼热之痛'] = {['icon'] = [[Interface\Icons\Spell_fire_soulburn]], ['casttime'] = 1.5, ['type'] = 'dmg', ['school'] = 'fire', ['class'] = '术士'},
  ['诱惑']  = {['icon'] = [[Interface\Icons\Spell_shadow_mindsteal]], ['casttime'] = 1.5, ['type'] = 'dmg', ['school'] = 'shadow', ['class'] = '术士'},
  ['暗影箭'] = {['icon'] = [[Interface\Icons\Spell_shadow_shadowbolt]], ['casttime'] = 3.2, ['type'] = 'dmg', ['school'] = 'shadow', ['class'] = '术士'},
  ['灵魂之火']  = {['icon'] = [[Interface\Icons\Spell_fire_fireball02]], ['casttime'] = 4, ['type'] = 'dmg', ['school'] = 'fire', ['class'] = '术士'},
  ['灵魂石复活']  = {['icon'] = [[Interface\Icons\Spell_shadow_soulgem]], ['casttime'] = 3},
  ['召唤恐惧战马'] = {['icon'] = [[Interface\Icons\Ability_mount_dreadsteed]], ['casttime'] = 3},
  ['召唤地狱猎犬']  = {['icon'] = [[Interface\Icons\Spell_shadow_summonfelhunter]], ['casttime'] = 10},
  ['召唤地狱战马']  = {['icon'] = [[Interface\Icons\Spell_nature_swiftness]], ['casttime'] = 3},
  ['召唤小鬼']  = {['icon'] = [[Interface\Icons\Spell_shadow_summonimp]], ['casttime'] = 10},
  ['召唤魅魔']  = {['icon'] = [[Interface\Icons\Spell_shadow_summonsuccubus]], ['casttime'] = 10},
  ['召唤虚空行者'] = {['icon'] = [[Interface\Icons\Spell_shadow_summonvoidwalker]],['casttime'] = 10},
  -- WARRIOR
 ['猛击']  = {['icon'] = [[Interface\Icons\ability_warrior_decisivestrike]], ['casttime'] = 1.5, ['type'] = 'dmg', ['school'] = 'physical', ['class'] = '战士', ['immune'] = true,},
}

FOCUS_CHANNELED_SPELLCASTS_TO_TRACK = {
 -- MISC
 ['侏儒死亡射线']  = {['icon'] = [[Interface\Icons\inv_gizmo_08]], ['casttime'] = 4},
 -- DRUID
 ['飓风'] = {['icon'] = [[Interface\Icons\Spell_nature_cyclone]], ['casttime'] = 9.5, ['tick'] = 1},

 -- HUNTER
 ['鹰眼术'] = {['icon'] = [[Interface\Icons\Ability_hunter_eagleeye]], ['casttime'] = 60},
 ['野兽之眼'] = {['icon'] = [[Interface\Icons\Ability_eyeoftheowl]], ['casttime'] = 60},

 -- MAGE
 ['奥术飞弹']  = {['icon'] = [[Interface\Icons\Spell_nature_starfall]], ['casttime'] = 2.5,  ['tick'] = 3},
 ['奥术飞弹']  = {['icon'] = [[Interface\Icons\Spell_nature_starfall]], ['casttime'] = 4.5, ['tick'] = 3},
 ['暴风雪']   = {['icon'] = [[Interface\Icons\Spell_frost_icestorm]], ['casttime'] = 7.5, ['tick'] = 1},
 ['唤醒']  = {['icon'] = [[Interface\Icons\Spell_nature_purge]], ['casttime'] = 8},

 -- PRIEST
 ['精神鞭笞']   = {['icon'] = [[Interface\Icons\Spell_shadow_siphonmana]], ['casttime'] = 3, ['tick'] = 1},
 ['心灵视界'] = {['icon'] = [[Interface\Icons\Spell_holy_mindvision]], ['casttime'] = 30},

 -- WARLOCK
 ['吸取生命']  = {['icon'] = [[Interface\Icons\Spell_shadow_lifedrain02]], ['casttime'] = 4.5, ['tick'] = 1},
 ['吸取法力']  = {['icon'] = [[Interface\Icons\Spell_shadow_siphonmana]], ['casttime'] = 4.5, ['tick'] = 1},
 ['吸取灵魂 '] = {['icon'] = [[Interface\Icons\Spell_shadow_haunting]], ['casttime'] = 14.5, ['tick'] = 3},
 ['火焰之雨'] = {['icon'] = [[Interface\Icons\Spell_shadow_rainoffire]], ['casttime'] = 7.5, ['tick'] = 2},
}

FOCUS_INSTANT_SPELLCASTS_TO_TRACK = {
 -- MISC
 ['射击'] = true,

 -- DRUID
 ['月火术'] = true,

 -- MAGE
 ['魔爆术'] = true,
 ['冰锥术']  = true,
 ['火焰冲击'] = true,
 ['冰霜新星'] = true,

 -- PALADIN
 ['神圣震击'] = true,

 -- PRIEST
 ['神圣新星'] = true,

 -- SHAMAN
 ['地震术'] = true,
 ['烈焰震击'] = true,
 ['冰霜震击'] = true,

 -- WARLOCK
 ['暗影灼烧'] = true,
}

------------------------------------------------------------
-- Buffs
------------------------------------------------------------

FOCUS_INTERRUPTS_TO_TRACK = {
 ["脚踢"] = true,
 ["地震术"] = true,
 ["拳击"] = true,
 ["盾击"] = true,
}

FOCUS_INTERRUPT_BUFFS_TO_TRACK = {
 -- MISC
 ['地狱火效果'] = true, ['铁皮手雷'] = true, ['无畏冲锋'] = true, ['潮汐咒符'] = true, ['瑟银手榴弹'] = true,
 -- DRUID
 ['重击'] = true, ['熊形态'] = true, ['猎豹形态'] = true, ['巨熊形态'] = true,
 ['野性冲锋效果'] = true, ['枭兽形态'] = true, ['自然迅捷'] = true, ['血袭'] = true,
 ['旅行形态'] = true, ['星火昏迷'] = true,
 -- HUNTER
 ['猎豹守护'] = true, ['雄鹰守护'] = true, ['灵猴守护'] = true, ['冰冻陷阱效果'] = true,
 ['强化震荡射击'] = true,['胁迫'] = true, ['驱散射击'] = true, ['翼龙钉刺'] = true,
 -- MAGE
 ['闪现术'] = true, ['法术反制 - 沉默'] = true, ['防护火焰结界'] = true, ['霜甲术'] = true, ['防护冰霜结界'] = true,
 ['寒冰护体'] = true, ['冰甲术'] = true, ['寒冰屏障'] = true, ['冲击'] = true, ['魔甲术'] = true,
 ['法力护盾'] = true, ['变形术'] = true, ['变形术：猪'] = true, ['变形术：龟'] = true,
 -- PALADIN
 ['神圣干涉'] = true, ['圣佑术'] = true, ['圣盾术'] = true, ['制裁之锤'] = true,
 ['十字军圣印'] = true, ['正义圣印'] = true, ['昏迷'] = true,
 -- PRIEST
 ['昏阙'] = true, ['心灵之火'] = true, ['心灵尖啸'] = true,  ['沉默'] = true,
 -- ROGUE
 ['致盲'] = true, ['偷袭'] = true, ['凿击'] = true, ['肾击'] = true, ['脚踢 - 沉默'] = true,
 -- SHAMAN
 ['元素掌握'] = true, ['幽魂之狼'] = true, ['闪电之盾'] = true, ['自然迅捷'] = true,
 -- WARLOCK
 ['死亡缠绕'] = true, ['恐惧术'] = true, ['防护暗影结界'] = true, ['法术封锁'] = true,
 -- WARRIOR
 ['冲锋击昏'] = true, ['震荡猛击'] = true, ['拦截昏迷'] = true, ['破胆怒吼'] = true, ['锤击昏迷效果'] = true,
 ['复仇昏迷'] = true, ['盾击 - 沉默'] = true,
}

FOCUS_TIME_MODIFIER_BUFFS_TO_TRACK = {
 ['树皮术'] = {['mod'] = 1.4, ['list'] = {'all'}}, -- its 1 second flat increase but 1.4 should be close enough
 ['语言诅咒'] = {['mod'] = 1.6, ['list'] = {'all'}},

 ['眼之诅咒'] = {['mod'] = 1.2, ['list'] = {'all'}},

 ['麻痹毒药'] = {['mod'] = 1.6, ['list'] = {'all'}}, ['麻痹毒药 II'] = {['mod'] = 1.6, ['list'] = {'all'}}, ['麻痹毒药 III'] = {['mod'] = 1.6, ['list'] = {'all'}},

 ['水晶蜘蛛之牙'] = {['mod'] = 1.1, ['list'] = {'all'}},

 ['自然迅捷'] = {['mod'] = 0.1, ['list'] = {'治疗链', '闪电链', '视界术', '幽魂之狼', '治疗波', '次级治疗波', '闪电箭',  -- shaman
  '纠缠根须', '治疗之触', '休眠', '复生', '愈合', '安抚动物', '愤怒'}}, -- druid

 ['急速射击'] = {['mod'] = .6, ['list'] = {'瞄准射击'}},
 ['暗影冥思'] = {['mod'] = 0, ['list'] = {'暗影箭'}},
 ['恶魔支配'] = {['mod'] = 0.05, ['list'] = {'召唤地狱猎犬', '召唤小鬼', '召唤魅魔', '召唤虚空行者'}},

 ['气定神闲'] = {['mod'] = 0, ['list'] = {'火球术', '寒冰箭', '炎爆术', '灼烧', '变形术', '变形术：猪', '变形术：龟'}},
 ['思维敏捷'] = {['mod'] = 0.66, ['list'] = {'火球术', '寒冰箭', '炎爆术', '灼烧', '变形术', '变形术：猪', '变形术：龟'}},
}

