-- Preserve existing defaults and migrate legacy saved variables once.
ChatMODSettings = {}
ChatMODCharacterSettings = {}
local defaults = {ChatMODSettings, ChatMODCharacterSettings}
local keys = {
    {"ChatMOD_MapSettings","SCCN_mousescroll","SCCN_hidechanname","SCCN_colornicks","SCCN_topeditbox","SCCN_timestamp","SCCN_colormap","SCCN_hyperlinker","SCCN_selfhighlight","SCCN_clickinvite","SCCN_editboxkeys","SCCN_chatstring","SCCN_selfhighlightmsg","SCCN_ts_format","SCCN_HideChatButtons","SCCN_AutoBGMap","SCCN_WELCOMESHOWED","SCCN_Highlight_Text","SCCN_Highlight","SCCN_shortchanname","SCCN_AutoDismount","SCCN_AutoGossipSkip","SCCN_Chan_Replace","SCCN_Chan_ReplaceWith","SCCN_chatsound","SCCN_InChatHighlight","SCCN_AllSticky","SCCN_NOFADE","SCCN_disablewhocheck","ErrorRedirect_IsEnabled","ErrorRedirect_Frame"},
    {"ChatBar_VerticalDisplay","ChatBar_AlternateOrientation","ChatBar_HideSpecialChannels","ChatBar_StoredStickies","ChatBar_HiddenButtons","ChatBar_TextChannelNumbers","ChatBar_ShowBelow","ChartBar_IsLargeFontSize"},
 }
local loaded = false
function ChatMOD_LoadSettings()
    if loaded then return end
    loaded = true
    if type(ChatMODSettings) ~= "table" then ChatMODSettings = {} end
    if type(ChatMODCharacterSettings) ~= "table" then ChatMODCharacterSettings = {} end
    ChatMODCharacterSettings.SCCN_storage = nil
    SCCN_storage = nil
    local stores = {ChatMODSettings, ChatMODCharacterSettings}
    for i = 1, 2 do
        local store = stores[i]
        for _, key in ipairs(keys[i]) do
            if store[key] == nil then
                local legacy = getglobal(key)
                if legacy ~= nil then store[key] = legacy
                else store[key] = defaults[i][key] end
            end
        end
    end
end
