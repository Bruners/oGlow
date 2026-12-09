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

local updateSlot = function(slotFrame, slotID)
	if(not slotFrame) then return end

	local slotLink = _E and GetInventoryItemLink('player', slotID)
	Glow:CallFilters('char', slotFrame, slotLink)
end

local update = function(self)
	if(CharacterFrame and (CharacterFrame:IsShown() or not _E)) then
		for key, slotName in pairs(slots) do
			local slotFrame = slotFrames[key]
			if(not slotFrame) then
				slotFrame = _G['Character' .. slotName .. 'Slot']
				slotFrames[key] = slotFrame
			end
			updateSlot(slotFrame, key)
		end
	end
end

local UNIT_INVENTORY_CHANGED = function(self, event, unit)
	if(unit == 'player') then
		update(self)
	end
end

local enable = function(self)
	_E = true

	self:RegisterEvent('UNIT_INVENTORY_CHANGED', UNIT_INVENTORY_CHANGED)

	if(not hook) then
		if(CharacterFrame) then
			CharacterFrame:HookScript('OnShow', function()
				if(_E) then update(Glow) end
			end)
		end

		if(PaperDollItemSlotButton_Update) then
			hooksecurefunc('PaperDollItemSlotButton_Update', function(slot)
				if(_E and slot and CharacterFrame and CharacterFrame:IsShown()) then
					local id = slot:GetID()
					if(id and slots[id]) then
						updateSlot(slot, id)
					end
				end
			end)
		end

		hook = true
	end
end

local disable = function(self)
	_E = nil
	self:UnregisterEvent('UNIT_INVENTORY_CHANGED', UNIT_INVENTORY_CHANGED)
end

Glow:RegisterPipe('char', enable, disable, update, L.PIPE_CHAR_NAME, L.PIPE_CHAR_DESC)
