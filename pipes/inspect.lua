local _, ns = ...
local Glow = ns.Glow
local L = ns.L

if(C_AddOns.DoesAddOnExist("Fizzle") and C_AddOns.GetAddOnEnableState("Fizzle") > 0) then return end

local _E
local hook
local slotFrames = {}
local slots = {
	"Head", "Neck", "Shoulder", "Shirt", "Chest", "Waist", "Legs", "Feet", "Wrist",
	"Hands", "Finger0", "Finger1", "Trinket0", "Trinket1", "Back", "MainHand",
	"SecondaryHand", "Ranged", [19] = "Tabard",
}

local function getSlotFrame(i, slotName)
	local slotFrame = slotFrames[i]
	if(not slotFrame) then
		slotFrame = _G['Inspect' .. slotName .. 'Slot']
		slotFrames[i] = slotFrame
	end
	return slotFrame
end

local _MISSING = {}
local pollFrame = CreateFrame'Frame'
pollFrame:Hide()

local elapsedTime = 0
pollFrame:SetScript('OnUpdate', function(self, elapsed)
	elapsedTime = elapsedTime + elapsed

	if(elapsedTime >= 0.5) then
		elapsedTime = 0

		local unit = InspectFrame and InspectFrame.unit
		if(not _E or not InspectFrame or not InspectFrame:IsShown() or not unit) then
			self:Hide()
			table.wipe(_MISSING)
			return
		end

		for i, slotName in next, _MISSING do
			local itemLink = GetInventoryItemLink(unit, i)
			if(itemLink) then
				Glow:CallFilters('inspect', getSlotFrame(i, slotName), _E and itemLink)

				_MISSING[i] = nil
			end
		end

		if(not next(_MISSING)) then
			self:Hide()
		end
	end
end)

local update = function(self)
	if(not InspectFrame or (not InspectFrame:IsShown() and _E)) then return end

	local unit = InspectFrame.unit
	for i, slotName in next, slots do
		local slotFrame = getSlotFrame(i, slotName)
		if(slotFrame) then
			local itemLink = unit and GetInventoryItemLink(unit, i)
			local itemTexture = unit and GetInventoryItemTexture(unit, i)

			if(_E and itemTexture and not itemLink) then
				_MISSING[i] = slotName
				pollFrame:Show()
			end

			Glow:CallFilters('inspect', slotFrame, _E and itemLink)
		end
	end
end

local UNIT_INVENTORY_CHANGED = function(self, event, unit)
	if(InspectFrame and InspectFrame.unit == unit) then
		update(self)
	end
end

local registerHooks = function(self)
	if(not InspectFrame) then return false end

	self:RegisterEvent("PLAYER_TARGET_CHANGED", update)
	self:RegisterEvent('UNIT_INVENTORY_CHANGED', UNIT_INVENTORY_CHANGED)
	self:RegisterEvent('INSPECT_READY', update)

	if(not hook and InspectPaperDollItemSlotButton_Update) then
		hooksecurefunc('InspectPaperDollItemSlotButton_Update', function(button)
			if(_E and button and InspectFrame and InspectFrame:IsShown() and InspectFrame.unit) then
				local id = button:GetID()
				if(id and slots[id]) then
					Glow:CallFilters('inspect', button, GetInventoryItemLink(InspectFrame.unit, id))
				end
			end
		end)
		hook = true
	end

	return true
end

local function ADDON_LOADED(self, event, addon)
	if(addon == "Blizzard_InspectUI" and registerHooks(self)) then
		self:UnregisterEvent("ADDON_LOADED", ADDON_LOADED)
	end
end

local enable = function(self)
	_E = true

	if(not registerHooks(self)) then
		self:RegisterEvent("ADDON_LOADED", ADDON_LOADED)
	end
end

local disable = function(self)
	_E = nil
	pollFrame:Hide()
	table.wipe(_MISSING)

	self:UnregisterEvent('ADDON_LOADED', ADDON_LOADED)
	self:UnregisterEvent('PLAYER_TARGET_CHANGED', update)
	self:UnregisterEvent('UNIT_INVENTORY_CHANGED', UNIT_INVENTORY_CHANGED)
	self:UnregisterEvent('INSPECT_READY', update)
end

Glow:RegisterPipe('inspect', enable, disable, update, L.PIPE_INSPECT_NAME, L.PIPE_INSPECT_DESC)
