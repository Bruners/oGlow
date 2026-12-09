local _, ns = ...
local Glow = ns.Glow
local L = ns.L

local _E
local hook

local pipe = function()
	if(not GuildBankFrame or (not GuildBankFrame:IsShown() and _E)) then return end

	local tab = GetCurrentGuildBankTab()
	local perCol = NUM_SLOTS_PER_GUILDBANK_GROUP or 14
	for i=1, MAX_GUILDBANK_SLOTS_PER_TAB or 98 do
		local index = math.fmod(i, perCol)
		if(index == 0) then
			index = perCol
		end
		local column = math.ceil((i-0.5)/perCol)

		local col = GuildBankFrame.Columns and GuildBankFrame.Columns[column]
		local slotFrame = col and col.Buttons and col.Buttons[index]
		if(slotFrame) then
			local slotLink = (_E and tab and tab > 0) and GetGuildBankItemLink(tab, i)
			Glow:CallFilters('gbank', slotFrame, slotLink)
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
