local _, ns = ...
local Glow = ns.Glow
local L = ns.L

local _E
local hooked

local getPanel = function()
	return BankPanel or (BankFrame and BankFrame.BankPanel)
end

local update = function(self)
	local panel = getPanel()
	if(not panel or not panel.EnumerateValidItems) then return end

	if(panel:IsShown() or not _E) then
		for itemButton in panel:EnumerateValidItems() do
			local tabID = itemButton.GetBankTabID and itemButton:GetBankTabID()
			local slotID = itemButton.GetContainerSlotID and itemButton:GetContainerSlotID()
			local slotLink = _E and tabID and slotID and C_Container.GetContainerItemLink(tabID, slotID)

			self:CallFilters('bank', itemButton, slotLink)
		end
	end
end

local hookUpdate = function()
	if(_E) then
		update(Glow)
	end
end

local enable = function(self)
	_E = true

	local panel = getPanel()
	if(panel and not hooked) then
		if(panel.GenerateItemSlotsForSelectedTab) then
			hooksecurefunc(panel, 'GenerateItemSlotsForSelectedTab', hookUpdate)
		end
		if(panel.RefreshAllItemsForSelectedTab) then
			hooksecurefunc(panel, 'RefreshAllItemsForSelectedTab', hookUpdate)
		end
		hooked = true
	end

	self:RegisterEvent('BANKFRAME_OPENED', update)
end

local disable = function(self)
	_E = nil

	self:UnregisterEvent('BANKFRAME_OPENED', update)
end

Glow:RegisterPipe('bank', enable, disable, update, L.PIPE_BANK_NAME, L.PIPE_BANK_DESC)
