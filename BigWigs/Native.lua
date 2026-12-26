-- BigWigs 1.12: addon-local state. No shared event bus or global library registry.
BigWigsNative = {Locale={}, Textures={}, Colors={}, Panels={}, Menu={}, Raid={}}
local N = BigWigsNative
local locales = {}
local dictionary = {}
function dictionary:RegisterTranslations(locale, build)
    if locale ~= GetLocale() and locale ~= "enUS" then return end
    for key,value in pairs(build()) do
        if locale == GetLocale() or not self.entries[key] then
            if value == true then value = key end
            self.entries[key] = value
            self.reverse[value] = key
        end
    end
end
function dictionary:HasTranslation(key) return self.entries[key] ~= nil end
function dictionary:HasReverseTranslation(key) return self.reverse[key] ~= nil end
function dictionary:GetTranslation(key) return self.entries[key] or key end
function dictionary:GetReverseTranslation(key) return self.reverse[key] or key end
function N.Locale:new(id)
    if not locales[id] then
        locales[id] = setmetatable({entries={},reverse={}}, {
            __index=function(t,k) return dictionary[k] or t.entries[k] or k end
        })
    end
    return locales[id]
end

local textures = {}
function N.Textures:Register(key,path) textures[key] = path end
function N.Textures:Fetch(key) return textures[key] end
function N.Textures:List()
    local list = {}
    for key in pairs(textures) do table.insert(list,key) end
    table.sort(list)
    return list
end

local frame = CreateFrame("Frame","BigWigsNativeEvents")
local listeners, jobs, modules, ordered = {}, {}, {}, {}
local methods = {}
local base = {__index=methods}
N.Core = setmetatable({name="BigWigs",modulePrototype=setmetatable({},base)},base)
N.Options = setmetatable({name="BigWigsOptions"},base)
N.Loader = setmetatable({name="BigWigsLoD"},base)
local function label(m) return m.name end
local moduleMeta = {__index=N.Core.modulePrototype, __tostring=label}
function methods:ToString() return self.name end
function methods:NewModule(name)
    local m = setmetatable({name=name},moduleMeta)
    modules[name] = m
    table.insert(ordered,m)
    return m
end
function methods:IterateModules() return pairs(modules) end
function methods:GetModule(name)
    if type(name)=="table" then return name end
    return modules[name]
end
function methods:HasModule(name) return self:GetModule(name) ~= nil end
function methods:IsActive() return self.active or false end
function methods:IsModuleActive(name)
    local m=self:GetModule(name)
    return m and m:IsActive()
end
function methods:Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cffffcc00BigWigs|r "..tostring(msg))
end
function methods:IsDebugging() return self.debugging end
function methods:SetDebugging(value) self.debugging=value end
function methods:Debug(msg) if self.debugging then self:Print(msg) end end

local function defaults(t,values)
    for k,v in pairs(values) do
        if type(v)=="table" then
            if type(t[k])~="table" then t[k]={} end
            defaults(t[k],v)
        elseif t[k]==nil then t[k]=v end
    end
end
function methods:AcquireDBNamespace(name)
    local ns=BigWigsDB.namespaces
    ns[name]=ns[name] or {}
    local data=ns[name]
    data.profiles=data.profiles or {}
    local key=N.profile
    data.profiles[key]=data.profiles[key] or {}
    return {profile=data.profiles[key],raw=data}
end
function methods:RegisterDefaults(name,scope,values)
    if values then defaults(self:AcquireDBNamespace(name).profile,values)
    else defaults(self.db.profile,scope) end
end

function methods:RegisterEvent(key,handler)
    if not listeners[key] then
        listeners[key]={}
        if string.find(key,"^[A-Z0-9_]+$") then frame:RegisterEvent(key) end
    end
    if type(handler)=="number" then
        local interval,last=handler,nil
        handler=function(...)
            local now=GetTime()
            if not last or now-last>=interval then
                last=now
                self[key](self,unpack(arg))
            end
        end
    end
    listeners[key][self]=handler or key
end
function methods:IsEventRegistered(key) return listeners[key] and listeners[key][self] ~= nil end
function methods:UnregisterEvent(key)
    if listeners[key] then listeners[key][self]=nil end
end
function methods:UnregisterAllEvents()
    for _,list in pairs(listeners) do list[self]=nil end
end
local function invoke(fn,...)
    local ok,msg=pcall(fn,unpack(arg))
    if not ok then geterrorhandler()(msg) end
end
function methods:TriggerEvent(key,...)
    local list=listeners[key]
    if not list then return end
    local copy={}
    for m,cb in pairs(list) do copy[m]=cb end
    for m,cb in pairs(copy) do
        if list[m]==cb then
            if type(cb)=="function" then invoke(cb,unpack(arg))
            elseif m[cb] then invoke(m[cb],m,unpack(arg)) end
        end
    end
end

local function schedule(owner,repeating,args)
    local key,callback,delay=args[1],args[2],args[3]
    local start=4
    if type(callback)=="number" then
        start=3
        delay=callback
        callback=key
        key={}
    end
    local params={n=args.n-start+1}
    for i=start,args.n do params[i-start+1]=args[i] end
    jobs[key]={owner=owner,callback=callback,params=params,at=GetTime()+delay,interval=repeating and delay}
    return key
end
function methods:ScheduleEvent(...) return schedule(self,false,arg) end
function methods:ScheduleRepeatingEvent(...) return schedule(self,true,arg) end
function methods:IsEventScheduled(key) return jobs[key]~=nil end
function methods:CancelScheduledEvent(key) if key then jobs[key]=nil end end
function methods:CancelAllScheduledEvents()
    for key,j in pairs(jobs) do if j.owner==self then jobs[key]=nil end end
end
local due={}
frame:SetScript("OnUpdate",function()
    local now=GetTime()
    for key,j in pairs(jobs) do if now>=j.at then due[key]=j end end
    for key,j in pairs(due) do
        due[key]=nil
        if jobs[key]==j then
            if j.interval then j.at=now+j.interval else jobs[key]=nil end
            if type(j.callback)=="function" then invoke(j.callback,unpack(j.params))
            else j.owner:TriggerEvent(j.callback,unpack(j.params)) end
        end
    end
end)

-- Chain chat filters and restore the original handler on disable.
function methods:Hook(target,key,method)
    local global=type(target)=="string"
    if global then method=key key=target
    elseif not target then return end
    if type(method)~="string" then method=key end
    self.hooks=self.hooks or {}
    local hooks=self.hooks
    if not global then hooks[target]=hooks[target] or {} hooks=hooks[target] end
    local function current()
        if global then return getglobal(key) end
        return target[key]
    end
    local function install(fn)
        if global then setglobal(key,fn) else target[key]=fn end
    end
    local previous=current()
    if hooks[key] or type(previous)~="function" then return end
    hooks[key]=previous
    local attached=true
    local function wrapper(...)
        if attached and self.active then return self[method](self,unpack(arg)) end
        return previous(unpack(arg))
    end
    install(wrapper)
    self.restores=self.restores or {}
    table.insert(self.restores,function()
        attached=false
        if current()==wrapper then install(previous) end
        hooks[key]=nil
    end)
end
function methods:ToggleActive(state)
    if state==nil then state=not self.active end
    if self:IsActive()==state then return end
    self.active=state
    if state then
        if self.OnEnable then self:OnEnable() end
    else
        if self.OnDisable then self:OnDisable() end
        self:UnregisterAllEvents()
        self:CancelAllScheduledEvents()
        for _,restore in ipairs(self.restores or {}) do restore() end
        self.restores=nil
        self:TriggerEvent("BigWigs_ModuleDisabled",self)
    end
end
function methods:ToggleModuleActive(name,state)
    local m=self:GetModule(name)
    if m then m:ToggleActive(state) end
end
function N:EnablePlugins()
    for _,m in ipairs(ordered) do
        if not m:IsBossModule() then m:ToggleActive(true) end
    end
end
function N:DisablePlugins()
    for i=table.getn(ordered),1,-1 do
        local m=ordered[i]
        if not m:IsBossModule() then m:ToggleActive(false) end
    end
end
local function initialize()
    BigWigsDB=BigWigsDB or {}
    BigWigsDB.namespaces=BigWigsDB.namespaces or {}
    BigWigsDBPerChar=BigWigsDBPerChar or {}
    local realm=GetRealmName()
    local char=string.format(PLAYER_OF_REALM or "%s of %s",UnitName("player"),realm)
    local id=(BigWigsDB.currentProfile or {})[char] or "Default"
    local _,class=UnitClass("player")
    N.profile=({char="char/"..char,realm="realm/"..realm,class="class/"..class})[id] or id
    N.Loader:OnInitialize()
    for _,m in ipairs(ordered) do m:OnInitialize() end
    N.Options:Initialize()
    N.Loader:ToggleActive(true)
    BigWigs:OnInitialize()
    N.Options:UpdateTooltip()
end
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent",function()
    if event=="PLAYER_LOGIN" then
        frame:UnregisterEvent("PLAYER_LOGIN")
        initialize()
    else
        N.Core:TriggerEvent(event,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9)
    end
end)

function N.Raid:IterateRoster()
    local i=0
    local count=GetNumRaidMembers()
    return function()
        while i<count do
            i=i+1
            local id="raid"..i
            local name=UnitName(id)
            if name then
                local _,class=UnitClass(id)
                return {name=name,class=class,unitid=id}
            end
        end
    end
end

-- Scan only units whose aura state changed, and only while a consumer is listening.
local debuffs,tip={},nil
function N.Loader:UNIT_AURA(unit)
    local list=listeners.BigWigs_DebuffGained
    if not unit or not list or not next(list) then return end
    if not tip then tip=CreateFrame("GameTooltip","BigWigsDebuffScan",UIParent,"GameTooltipTemplate") end
    local old=debuffs[unit] or {}
    local current={name=UnitName(unit)}
    for i=1,16 do
        local texture,count,kind=UnitDebuff(unit,i)
        if not texture then break end
        tip:SetOwner(UIParent,"ANCHOR_NONE")
        tip:ClearLines()
        tip:SetUnitDebuff(unit,i)
        local name=BigWigsDebuffScanTextLeft1:GetText()
        tip:Hide()
        if name then
            current[name]=true
            if old.name~=current.name or not old[name] then
                self:TriggerEvent("BigWigs_DebuffGained",unit,name,count,kind,texture)
            end
        end
    end
    debuffs[unit]=current
end
N.Loader:RegisterEvent("UNIT_AURA")
N.Loader:RegisterEvent("PLAYER_TARGET_CHANGED",function() N.Loader:UNIT_AURA("target") end)
