--[[
	Informant
	An addon for World of Warcraft that shows pertinent information about
	an item in a tooltip when you hover over the item in the game.

	3.9.0.1000 (Kangaroo)
	$Id: InfLocale.lua 632 2005-12-18 14:36:34Z norganna $

	Localization routines

	License:
		This program is free software; you can redistribute it and/or
		modify it under the terms of the GNU General Public License
		as published by the Free Software Foundation; either version 2
		of the License, or (at your option) any later version.

		This program is distributed in the hope that it will be useful,
		but WITHOUT ANY WARRANTY; without even the implied warranty of
		MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
		GNU General Public License for more details.

		You should have received a copy of the GNU General Public License
		along with this program(see GLP.txt); if not, write to the Free Software
		Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA  02110-1301, USA.
]]

Informant_CustomLocalizations = {
}

function _INFM(key, locale)
    local lang = type(locale)=="string" and locale or GetLocale()
    if not locale and Informant_CustomLocalizations[key] then lang=Informant_CustomLocalizations[key] end
    local t=InformantLocalizations[lang] or InformantLocalizations.enUS
    return t[key] or InformantLocalizations.enUS[key]
end
