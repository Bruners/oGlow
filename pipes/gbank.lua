local _, ns = ...
local Glow = ns.Glow
local L = ns.L

local _E
local hook

local pipe = function()
	if(not GuildBankFrame or (not GuildBankFrame:IsShown() and _E)) then return end

	local columns = GuildBankFrame.Columns
	if(not columns) then return end

	local tab = GetCurrentGuildBankTab()
	local validTab = _E and tab and tab > 0
	local perCol = NUM_SLOTS_PER_GUILDBANK_GROUP or 14
	local maxSlots = MAX_GUILDBANK_SLOTS_PER_TAB or 98
	local numCols = math.ceil(maxSlots / perCol)
	local slotIndex = 0

	for column = 1, numCols do
		local col = columns[column]
		local buttons = col and col.Buttons
		for index = 1, perCol do
			slotIndex = slotIndex + 1
			if(slotIndex > maxSlots) then return end

			local slotFrame = buttons and buttons[index]
			if(slotFrame) then
				local slotLink = validTab and GetGuildBankItemLink(tab, slotIndex)
				Glow:CallFilters('gbank', slotFrame, slotLink)
			end
		end
	end
end

local doHook = function()
	if(not hook and GuildBankFrame and GuildBankFrame.Update) then
		hook = function(...)
			if(_E) then return pipe(...) end
		end

		hooksecurefunc(GuildBankFrame, "Update", hook)
	end

	return hook ~= nil
end

local function ADDON_LOADED(self, event, addon)
	if(addon == 'Blizzard_GuildBankUI' and doHook()) then
		self:UnregisterEvent(event, ADDON_LOADED)
	end
end

local update = function(self)
	if(GuildBankFrame) then
		return pipe()
	end
end

local enable = function(self)
	_E = true

	if(not doHook()) then
		self:RegisterEvent("ADDON_LOADED", ADDON_LOADED)
	end
end

local disable = function(self)
	_E = nil

	self:UnregisterEvent('ADDON_LOADED', ADDON_LOADED)
end

Glow:RegisterPipe('gbank', enable, disable, update, L.PIPE_GBANK_NAME, L.PIPE_GBANK_DESC)
