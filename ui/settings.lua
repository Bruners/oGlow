local _, ns = ...
local Glow = ns.Glow
local L = ns.L

local colorTable = ns.colorTable

local registered = false
local rootCategory

local function refreshActivePipes()
	for pipe, active in Glow.IteratePipes() do
		if(active) then
			Glow:UpdatePipe(pipe)
		end
	end
end

local refreshPending = false
local function scheduleRefreshActivePipes()
	if(not (C_Timer and C_Timer.After)) then
		refreshActivePipes()
		return
	end
	if(refreshPending) then return end

	refreshPending = true
	C_Timer.After(0, function()
		refreshPending = false
		refreshActivePipes()
	end)
end

local function refreshAllPipes()
	for pipe in Glow.IteratePipes() do
		Glow:UpdatePipe(pipe)
	end
end

local function sanitizeVarSegment(str)
	return (tostring(str):gsub("[^%w_]", "_"):upper())
end

local function formatQualityText(qualityIndex, text)
	local r, g, b = Glow:GetDefaultColor(qualityIndex)
	if(r and g and b) then
		return string.format("|cff%02x%02x%02x%s|r", r * 255, g * 255, b * 255, text)
	end
	return text
end

function ns.RegisterSettings()
	if(registered) then return end

	if(not (Settings
		and Settings.RegisterVerticalLayoutCategory
		and Settings.RegisterProxySetting
		and Settings.CreateCheckbox
		and Settings.RegisterAddOnCategory)) then
		print("|cff33ff99Glow:|r " .. L.OPTIONS_UNAVAILABLE)
		return
	end

	registered = true

	local category, layout = Settings.RegisterVerticalLayoutCategory(L.CATEGORY_TITLE)
	rootCategory = category

	local function sortByName(a, b)
		return a.name < b.name
	end

	local framePipes = {}
	local addonPipes = {}
	for pipe, _, name, desc, defaultEnabled, group in Glow.IteratePipes() do
		local target = (group == 'addons') and addonPipes or framePipes
		table.insert(target, {
			id = pipe,
			name = name or pipe,
			desc = desc,
			defaultEnabled = (defaultEnabled ~= false),
		})
	end
	table.sort(framePipes, sortByName)
	table.sort(addonPipes, sortByName)

	local function addSectionHeader(title)
		if(layout and CreateSettingsListSectionHeaderInitializer) then
			layout:AddInitializer(CreateSettingsListSectionHeaderInitializer(title))
		end
	end

	local function addPipeCheckbox(entry)
		local pipeID = entry.id
		local variable = "GLOW_PIPE_" .. sanitizeVarSegment(pipeID)
		local setting = Settings.RegisterProxySetting(
			category,
			variable,
			Settings.VarType.Boolean,
			entry.name,
			entry.defaultEnabled,
			function()
				return Glow:IsPipeEnabled(pipeID) and true or false
			end,
			function(value)
				if(value) then
					Glow:EnablePipe(pipeID)
				else
					Glow:DisablePipe(pipeID)
				end
				Glow:UpdatePipe(pipeID)
			end
		)
		Settings.CreateCheckbox(category, setting, entry.desc)
	end

	addSectionHeader(L.SECTION_PIPES)
	for _, entry in ipairs(framePipes) do
		addPipeCheckbox(entry)
	end

	if(#addonPipes > 0) then
		addSectionHeader(L.SECTION_ADDONS)
		for _, entry in ipairs(addonPipes) do
			addPipeCheckbox(entry)
		end
	end

	addSectionHeader(L.SECTION_FILTERS)

	local filters = {}
	for filterID, _, desc, displayName in Glow.IterateFilters() do
		table.insert(filters, {
			id = filterID,
			name = displayName or filterID,
			desc = desc,
		})
	end
	table.sort(filters, function(a, b)
		return a.name < b.name
	end)

	for _, entry in ipairs(filters) do
		local filterID = entry.id
		local variable = "GLOW_FILTER_" .. sanitizeVarSegment(filterID)
		local setting = Settings.RegisterProxySetting(
			category,
			variable,
			Settings.VarType.Boolean,
			entry.name,
			true,
			function()
				for pipe in Glow.IteratePipes() do
					if(Glow:IsFilterRegisteredOnPipe(pipe, filterID)) then
						return true
					end
				end
				return false
			end,
			function(value)
				for pipe in Glow.IteratePipes() do
					if(value) then
						Glow:RegisterFilterOnPipe(pipe, filterID)
					else
						Glow:UnregisterFilterOnPipe(pipe, filterID)
					end
				end
				refreshAllPipes()
			end
		)
		Settings.CreateCheckbox(category, setting, entry.desc)
	end

	-- Subcategory: Filter: Quality
	if(Settings.RegisterVerticalLayoutSubcategory and Settings.CreateDropdown and Settings.CreateControlTextContainer) then
		local qualityCategory = Settings.RegisterVerticalLayoutSubcategory(category, L.SUBCATEGORY_QUALITY)

		local thresholdSetting = Settings.RegisterProxySetting(
			qualityCategory,
			"GLOW_QUALITY_THRESHOLD",
			Settings.VarType.Number,
			L.QUALITY_THRESHOLD_NAME,
			2,
			function()
				local settings = GlowDB and GlowDB.FilterSettings
				if(settings and type(settings.quality) == "number") then
					return settings.quality + 1
				end
				return 2
			end,
			function(value)
				if(GlowDB and GlowDB.FilterSettings and type(value) == "number") then
					GlowDB.FilterSettings.quality = value - 1
					Glow:CallOptionCallbacks()
					refreshActivePipes()
				end
			end
		)

		local function GetQualityOptions()
			local container = Settings.CreateControlTextContainer()
			for i=0, 8 do
				local desc = _G["ITEM_QUALITY" .. i .. "_DESC"]
				if(desc) then
					container:Add(i, formatQualityText(i, desc))
				end
			end
			return container:GetData()
		end

		Settings.CreateDropdown(qualityCategory, thresholdSetting, GetQualityOptions, L.QUALITY_THRESHOLD_DESC)
	end

	-- Subcategory: Colors
	if(Settings.RegisterVerticalLayoutSubcategory and Settings.CreateColorSwatch and CreateColor and CreateColorFromHexString) then
		local colorsCategory = Settings.RegisterVerticalLayoutSubcategory(category, L.SUBCATEGORY_COLORS)

		for i=0, 8 do
			local desc = _G["ITEM_QUALITY" .. i .. "_DESC"]
			if(desc) then
				local dr, dg, db = Glow:GetDefaultColor(i)
				if(dr and dg and db) then
					local qualityIndex = i
					local defaultHex = CreateColor(dr, dg, db, 1):GenerateHexColor()
					local colorSetting = Settings.RegisterProxySetting(
						colorsCategory,
						"GLOW_COLOR_QUALITY_" .. qualityIndex,
						Settings.VarType.String,
						formatQualityText(qualityIndex, desc),
						defaultHex,
						function()
							local c = colorTable[qualityIndex]
							if(c) then
								return CreateColor(c[1], c[2], c[3], 1):GenerateHexColor()
							end
							return defaultHex
						end,
						function(hexStr)
							if(not hexStr or hexStr == defaultHex) then
								Glow:ResetColor(qualityIndex)
							else
								local colorObj = CreateColorFromHexString(hexStr)
								if(colorObj) then
									local r, g, b = colorObj:GetRGB()
									Glow:RegisterColor(qualityIndex, r, g, b)
								end
							end
							scheduleRefreshActivePipes()
						end
					)

					Settings.CreateColorSwatch(
						colorsCategory,
						colorSetting,
						string.format(L.COLOR_DESC_FORMAT, desc)
					)
				end
			end
		end
	end

	Settings.RegisterAddOnCategory(category)
end

SLASH_GLOW_UI1 = '/glow'
SlashCmdList['GLOW_UI'] = function()
	if(InCombatLockdown()) then
		print("|cff33ff99Glow:|r " .. L.CANNOT_OPEN_IN_COMBAT)
		return
	end

	if(rootCategory and Settings and Settings.OpenToCategory) then
		Settings.OpenToCategory(rootCategory:GetID())
	end
end
