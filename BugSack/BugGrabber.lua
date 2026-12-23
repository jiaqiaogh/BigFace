local ADDON_CALL_PROTECTED = "[%s] AddOn '%s' tried to call the protected function '%s'."
local ADDON_CALL_PROTECTED_MATCH = "^%[(.*)%] (AddOn '.*' tried to call the protected function '.*'.)$"

local f = CreateFrame("Frame", "BugGrabber")

local string_gmatch = string.gmatch or string.gfind

BugGrabber.loaded = false
BugGrabber.loadErrors = {}

BugGrabber.errors = {}

BugGrabberDB = {}
BugGrabberDB.session = 0
BugGrabberDB.save = true
BugGrabberDB.limit = 100
BugGrabberDB.errors = {}

function BugGrabber.GetDB()
	if not BugGrabber.loaded then
		return BugGrabber.loadErrors
	end
	if not BugGrabberDB.save then
		return BugGrabber.errors
	end
	return BugGrabberDB.errors
end

function BugGrabber.GrabError(_, err)

	err = err .. "\n" .. debugstack(4)

	local errmsg = ""
	
	for trace in string_gmatch(err, "(.-)\n") do
		local match, found, path, file, line, msg
		found = false


		if not found then
			match, _, path, file, line, msg = string.find(trace, "^.-([^\\]+\\)([^\\]-)(:%d+):(.*)$")
			if match then
				found = true
			end
		end

		if not found then
			match, _, path, file, line, msg = string.find(trace, "^%[string \".-([^\\]+\\)([^\\]-)\"%](:%d+):(.*)$")
			if match then
				found = true
			end
		end

		if not found then
			match, _, file, line, msg = string.find(trace, "^%[string (\".-\")%](:%d+):(.*)$")
			if match then
				found = true
				path = '<string>:'
			end
		end

		if not found then
			match, _, msg = string.find(trace, "^%[C%]:(.*)$")
			if match then
				found = true
				path = '<in C code>'
				file = ''
				line = ''
			end
		end

		if not found then
			match, _, file, msg = string.find(trace, ADDON_CALL_PROTECTED_MATCH)
			if match then
				found = true
				path = '<event>'
				file = 'ADDON_ACTION_BLOCKED'
				line = ''
			end
		end

		if not found then
			path = '<unknown>'
			file = ''
			line = ''
			msg = trace
		end

		errmsg = errmsg .. path .. file .. line .. ":" .. msg .. "\n"
	end

	BugGrabber.SaveError(errmsg)
end

function BugGrabber.SaveError(message)

	local oe = {}
	oe.message = message .. "\n  ---"
	oe.session = BugGrabberDB.session
	oe.time = date("%Y/%m/%d %H:%M:%S")
	oe.counter = 1



	if string.len(oe.message) > 980 then
		oe.message = string.sub(oe.message, 1, 980)
	end

	local added = false


	local found = false
	local db = BugGrabber.GetDB()
	for i, err in ipairs(db) do
		if err.message == oe.message and err.session == oe.session then


			if not err.counter or type(err.counter) ~= "number" then
				err.counter = 1
			end
			err.counter = err.counter + 1

			oe.counter = err.counter
			oe.time = err.time
			found = true
			break
		end
	end


	if not found then
		table.insert(db, oe)
		added = true
	end

	if table.getn(db) > BugGrabberDB.limit then
		table.remove(db, 1)
	end

	if BugSack and BugSack.QueueError then BugSack:QueueError(oe, added) end
end

function BugGrabber.AddonLoaded()
	BugGrabber.loaded = true

	if not BugGrabberDB or type(BugGrabberDB) ~= "table" then
		BugGrabberDB = {}
	end
	if not BugGrabberDB.session or type(BugGrabberDB.session) ~= "number" then
		BugGrabberDB.session = 0
	end
	if not BugGrabberDB.errors or type(BugGrabberDB.errors) ~= "table" then
		BugGrabberDB.errors = {}
	end
	if not BugGrabberDB.limit or type(BugGrabberDB.limit) ~= "number" then
		BugGrabberDB.limit = 100
	end
	if BugGrabberDB.save == nil or type(BugGrabberDB.save) ~= "boolean" then
		BugGrabberDB.save = true
	end

	BugGrabberDB.session = BugGrabberDB.session + 1

	local db = BugGrabber.GetDB()

	while table.getn(db) > 0 and table.getn(db) + table.getn(BugGrabber.loadErrors) > BugGrabberDB.limit do
		table.remove(db, 1)
	end


	for _,err in pairs(BugGrabber.loadErrors) do
		err.session = BugGrabberDB.session
		table.insert(db, err)
	end

	BugGrabber.loadErrors = nil
	while table.getn(db) > BugGrabberDB.limit do table.remove(db,1) end
end

function BugGrabber.OnEvent()
	if event == "ADDON_LOADED" and arg1 == "BugSack" then
		BugGrabber.AddonLoaded()
	elseif event == "ADDON_ACTION_BLOCKED" or event == "ADDON_ACTION_FORBIDDEN" then
		BugGrabber.GrabError(nil, string.format(ADDON_CALL_PROTECTED, event, arg1, arg2))
	end
end

function BugGrabber.GetSave()
	return BugGrabberDB.save
end

function BugGrabber.ToggleSave()
	BugGrabberDB.save = not BugGrabberDB.save
	if BugGrabberDB.save then
		BugGrabberDB.errors = BugGrabber.errors
		BugGrabber.errors = {}
	else
		BugGrabber.errors = BugGrabberDB.errors
		BugGrabberDB.errors = {}
	end
end

function BugGrabber.GetLimit()
	return BugGrabberDB.limit
end

function BugGrabber.SetLimit(l)
	if not l or type(l) ~= "number" or l < 10 or l > 100 then
		return false
	end

	BugGrabberDB.limit = math.floor(l)

	local db = BugGrabber.GetDB()
	while table.getn(db) > l do
		table.remove(db, 1)
	end
	return true
end

BugGrabber.oldset = ScriptErrors_Message.SetText
BugGrabber.oldshow = ScriptErrors.Show

ScriptErrors_Message.SetText = BugGrabber.GrabError
ScriptErrors.Show = function() end

f:RegisterEvent("ADDON_LOADED")



f:SetScript("OnEvent", BugGrabber.OnEvent)
