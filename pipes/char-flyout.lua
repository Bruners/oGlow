local _, ns = ...
local Glow = ns.Glow
local L = ns.L

local hook
local _E

local pipe = function(self)
	if(not self) then return end

	local location, id = self.location
	if(location and EQUIPMENTFLYOUT_FIRST_SPECIAL_LOCATION and location < EQUIPMENTFLYOUT_FIRST_SPECIAL_LOCATION and EquipmentManager_GetItemInfoByLocation) then
		id = EquipmentManager_GetItemInfoByLocation(location)
	end

	return Glow:CallFilters('char-flyout', self, _E and id)
end

local update = function(self)
	if(not EquipmentFlyoutFrame or (not EquipmentFlyoutFrame:IsShown() and _E)) then return end

	if(EquipmentFlyoutFrame.buttons) then
		for _, button in next, EquipmentFlyoutFrame.buttons do
			pipe(button)
		end
	end
end

local enable = function(self)
	_E = true

	if(not hook and EquipmentFlyout_DisplayButton) then
		hook = function(...)
			if(_E) then return pipe(...) end
		end

		hooksecurefunc('EquipmentFlyout_DisplayButton', hook)
	end
end

local disable = function(self)
	_E = nil
end

Glow:RegisterPipe('char-flyout', enable, disable, update, L.PIPE_CHAR_FLYOUT_NAME, L.PIPE_CHAR_FLYOUT_DESC)
