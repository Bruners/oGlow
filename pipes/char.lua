local _, ns = ...
local Glow = ns.Glow
local L = ns.L

if(C_AddOns.DoesAddOnExist("Fizzle") and C_AddOns.GetAddOnEnableState("Fizzle") > 0) then return end

local _E
local hook
local slotFrames = {}
local slots = {
	[0] = "Ammo",
	[1] = "Head",
	[2] = "Neck",
	[3] = "Shoulder",
	[4] = "Shirt",
	[5] = "Chest",
	[6] = "Waist",
	[7] = "Legs",
	[8] = "Feet",
	[9] = "Wrist",
	[10] = "Hands",
	[11] = "Finger0",
	[12] = "Finger1",
	[13] = "Trinket0",
	[14] = "Trinket1",
	[15] = "Back",
	[16] = "MainHand",
	[17] = "SecondaryHand",
	[18] = "Ranged",
	[19] = "Tabard",
}

local function getSlotFrame(slotID)
	local slotName = slots[slotID]
	if(not slotName) then return nil end

	local slotFrame = slotFrames[slotID]
	if(not slotFrame) then
		slotFrame = _G['Character' .. slotName .. 'Slot']
		slotFrames[slotID] = slotFrame
	end
	return slotFrame
end

local updateSlot = function(slotFrame, slotID)
	if(not slotFrame) then return end

	local slotLink = _E and GetInventoryItemLink('player', slotID)
	Glow:CallFilters('char', slotFrame, slotLink)
end

local update = function(self)
	if(CharacterFrame and (CharacterFrame:IsShown() or not _E)) then
		for key in pairs(slots) do
			updateSlot(getSlotFrame(key), key)
		end
	end
end

local PLAYER_EQUIPMENT_CHANGED = function(self, event, slotID)
	if(_E and CharacterFrame and CharacterFrame:IsShown() and slotID and slots[slotID]) then
		updateSlot(getSlotFrame(slotID), slotID)
	end
end

local UNIT_INVENTORY_CHANGED = function(self, event, unit)
	if(_E and unit == 'player' and CharacterFrame and CharacterFrame:IsShown()) then
		updateSlot(getSlotFrame(0), 0)
	end
end

local enable = function(self)
	_E = true

	self:RegisterEvent('PLAYER_EQUIPMENT_CHANGED', PLAYER_EQUIPMENT_CHANGED)
	self:RegisterEvent('UNIT_INVENTORY_CHANGED', UNIT_INVENTORY_CHANGED)

	if(not hook) then
		if(CharacterFrame) then
			CharacterFrame:HookScript('OnShow', function()
				if(_E) then update(Glow) end
			end)
		end

		hook = true
	end
end

local disable = function(self)
	_E = nil
	self:UnregisterEvent('PLAYER_EQUIPMENT_CHANGED', PLAYER_EQUIPMENT_CHANGED)
	self:UnregisterEvent('UNIT_INVENTORY_CHANGED', UNIT_INVENTORY_CHANGED)
end

Glow:RegisterPipe('char', enable, disable, update, L.PIPE_CHAR_NAME, L.PIPE_CHAR_DESC)
