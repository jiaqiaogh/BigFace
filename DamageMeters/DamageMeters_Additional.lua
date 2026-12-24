
function DamageMeters_Uninitialize()
end

function DamageMeters_Initialize()
	-- Initialize debug timers.
	for timer = 1, DMPROF_COUNT do
		DamageMeters_debugTimers[timer] = {};
		DamageMeters_debugTimers[timer].time = 0;
		DamageMeters_debugTimers[timer].count = 0;
		DamageMeters_debugTimers[timer].peak = 0;
	end

	DamageMetersFrame:RegisterEvent("VARIABLES_LOADED");
	
	-- Define DamageMeters_Quantity_MAX.
	-- ALL QUANTITIES MUST BE DEFINED BEFORE THIS POINT.
	DamageMeters_Quantity_MAX = table.getn(DM_QUANTDEFS);
	DMPrintD("DamageMeters_Quantity_MAX = "..DamageMeters_Quantity_MAX);

	-- Inititalize quantity color codes.
	for quant = 1, DamageMeters_Quantity_MAX do
		local color = DM_QUANTDEFS[quant].defaultColor;
		local code = string.format("|cFF%02X%02X%02X",
			floor(color[1] * 255.0),
			floor(color[2] * 255.0),
			floor(color[3] * 255.0));
		DamageMeters_quantityColorCodeDefault[quant] = code;
	end

	DamageMetersFrame:Show();
	if (not DamageMetersFrame:IsUserPlaced()) then
		DMPrintD("Not user placed: resetting pos.");
		DamageMeters_ResetPos();
	end

	-- Build arrays for easy reference of Bars and BarText, and initialize those elements.
	local name = DamageMetersFrame:GetName();
	local i;
	for i = 1,DamageMeters_BARCOUNT_MAX do
		DamageMeters_bars[i] = getglobal(name.."Bar"..i);
		DamageMeters_bars[i]:SetID(i);
		DamageMeters_bars[i]:Hide();
		DamageMeters_text[i] = getglobal(name.."Text"..i);
		SetTextStatusBarText(DamageMeters_bars[i], DamageMeters_text[i]);
		-- Force text on always.
		ShowTextStatusBarText(DamageMeters_bars[i]);
	end

	-- Initialize the sync bars.
	DamageMeters_sendMsgQueueBar = getglobal("DamageMetersFrame_SendMsgQueueBar");
	DamageMeters_sendMsgQueueBarText = getglobal("DamageMetersFrame_SendMsgQueueBarText");
	SetTextStatusBarText(DamageMeters_sendMsgQueueBar, DamageMeters_sendMsgQueueBarText);
	DamageMeters_sendMsgQueueBar:SetMinMaxValues(0, 100);
	DamageMeters_sendMsgQueueBar:SetValue(100);
	DamageMeters_sendMsgQueueBar:SetStatusBarColor(1.00, 0.0, 0.00);
	-- Force text on always.
	ShowTextStatusBarText(DamageMeters_sendMsgQueueBar);
	DamageMeters_sendMsgQueueBarText:SetPoint("CENTER", DamageMeters_sendMsgQueueBar:GetName(), "CENTER", 0, 0);
	DamageMeters_sendMsgQueueBarText:SetText("");
	DamageMeters_sendMsgQueueBar:Hide();

	DamageMeters_processMsgQueueBar = getglobal("DamageMetersFrame_ProcessMsgQueueBar");
	DamageMeters_processMsgQueueBarText = getglobal("DamageMetersFrame_ProcessMsgQueueBarText");
	SetTextStatusBarText(DamageMeters_processMsgQueueBar, DamageMeters_processMsgQueueBarText);
	DamageMeters_processMsgQueueBar:SetMinMaxValues(0, 250);
	DamageMeters_processMsgQueueBar:SetValue(0);
	DamageMeters_processMsgQueueBar:SetStatusBarColor(1.00, 0.0, 0.00);
	-- Force text on always.
	ShowTextStatusBarText(DamageMeters_processMsgQueueBar);
	DamageMeters_processMsgQueueBarText:SetPoint("CENTER", DamageMeters_processMsgQueueBar:GetName(), "CENTER", 0, 0);
	DamageMeters_processMsgQueueBarText:SetText("");
	DamageMeters_processMsgQueueBar:Hide();

	-- No slash command registration.

	-- Tell the frame to rebuild itself.
	DamageMeters_UpdateVisibility();
	DamageMeters_frameNeedsToBeGenerated = true;

	DamageMeters_lastUpdateTime = GetTime();
	DamageMeters_lastProcessQueueTime = DamageMeters_lastUpdateTime;
	DamageMeters_lastEventTime = GetTime();
end

function DamageMeters_On()
	DamageMeters_Initialize();

	-- If the saved data is of a different version clear the table.
	if (DamageMeters_loadedDataVersion ~= DamageMeters_VERSION) then
		DMPrintD("Saved data version mismatch: loaded = "..DamageMeters_loadedDataVersion..", current = "..DamageMeters_VERSION);
		DamageMeters_InitTables();
		
		DamageMeters_pluginDMITable = {};

		if (DamageMeters_loadedDataVersion < 4500) then
			DMPrintD("Restoring default colors.");
			DamageMeters_SetDefaultColors();
		end

		DamageMeters_loadedDataVersion = DamageMeters_VERSION;
	end

	-- Reset the ages, as age values from old sessions are pointless.
	-- Reset the combat dmg too.
	local index, value;
	local now = GetTime();
	for tableIndex = 1, DMT_MAX do
		for index, value in DamageMeters_tables[tableIndex] do
			value.lastTime = now;
			for quantIx = 1, DMI_MAX do
				value.dmiData[quantIx].lastQuantTime = now;
			end
		end
	end

	DamageMeters_Reset();

	DamageMeters_textStateStartTime = GetTime();
	DamageMeters_currentQuantStartTime = DamageMeters_textStateStartTime;

	DamageMeters_Show();

	-- Intro text.
	-- Removed by Sharak@NGAcn.com
	-- DamageMeters_ShowVersion();
	if (DamageMeters_flags[DMFLAG_accumulateToMemory]) then
		DMPrint(DM_MSG_ACCUMULATING);
	end
	if (DamageMeters_debugEnabled) then
		DMPrintD("DamageMeters: Debug enabled.");
	end
	--if (not DamageMeters_takeOnlyPlayerData) then
	--	DMPrint(DM_MSG_PLAYERONLYEVENTDATAOFF);
	--end
	
	DMPrintD("Loading DM into mode "..DamageMeters_viewMode..", count = "..DamageMeters_barCount..", saved = "..DamageMeters_savedBarCount);


	-- This is a hack--if the frame is initially hidden the stupid dropdown 
	-- menu doesn't work right and needs to be opened twice to be seen the first
	-- time.
	DMReportFrame:Hide();

	-- Make sure this is called last.
	DamageMeters_OnLoadComplete();

	-- This needs to know that DamageMeters_quantity is valid.
	DamageMeters_SetQuantity(DamageMeters_quantity, true);

	DamageMetersHiddenFrame:Show();

	DamageMeters_RegisterEvents();

	DamageMeters_Enabled = true;
end

function DamageMeters_Off()
	-- Hide approriate UI frames
	DMReportFrame:Hide();
	
	-- Hide DM panel
	DamageMetersFrame:Hide();
	DamageMetersFrame_TitleButton:Hide();
	DamageMetersFrame_TotalButton:Hide();

	DamageMeters_Uninitialize();

	DamageMeters_UnregisterEvents();

	DamageMeters_Enabled = false;
end
