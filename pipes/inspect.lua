local _, ns = ...
local Glow = ns.Glow
local L = ns.L

if(C_AddOns.DoesAddOnExist("Fizzle") and C_AddOns.GetAddOnEnableState("Fizzle") > 0) then return end

local _E
local hook
local visibilityHooked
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

local MAX_POLL_TICKS = 20
local elapsedTime = 0
local pollTicks = 0
pollFrame:SetScript('OnUpdate', function(self, elapsed)
	elapsedTime = elapsedTime + elapsed

	if(elapsedTime >= 0.5) then
		elapsedTime = 0
		pollTicks = pollTicks + 1

		local unit = InspectFrame and InspectFrame.unit
		if(not _E or not InspectFrame or not InspectFrame:IsShown() or not unit) then
			self:Hide()
			pollTicks = 0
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

		if(not next(_MISSING) or pollTicks >= MAX_POLL_TICKS) then
			self:Hide()
			pollTicks = 0
			table.wipe(_MISSING)
		end
	end
end)

local update = function(self)
	if(not InspectFrame or (not InspectFrame:IsShown() and _E)) then return end

	local unit = InspectFrame.unit
	local hasMissing = false
	for i, slotName in next, slots do
		local slotFrame = getSlotFrame(i, slotName)
		if(slotFrame) then
			local itemLink = unit and GetInventoryItemLink(unit, i)

			if(_E and unit and not itemLink and GetInventoryItemTexture(unit, i)) then
				_MISSING[i] = slotName
				hasMissing = true
			end

			Glow:CallFilters('inspect', slotFrame, _E and itemLink)
		end
	end

	if(hasMissing) then
		pollTicks = 0
		elapsedTime = 0
		pollFrame:Show()
	end
end

local UNIT_INVENTORY_CHANGED = function(self, event, unit)
	if(InspectFrame and InspectFrame.unit == unit) then
		update(self)
	end
end

local function registerVisibilityEvents(self)
	self:RegisterEvent("PLAYER_TARGET_CHANGED", update)
	self:RegisterEvent('UNIT_INVENTORY_CHANGED', UNIT_INVENTORY_CHANGED)
end

local function unregisterVisibilityEvents(self)
	self:UnregisterEvent('PLAYER_TARGET_CHANGED', update)
	self:UnregisterEvent('UNIT_INVENTORY_CHANGED', UNIT_INVENTORY_CHANGED)
	pollFrame:Hide()
	pollTicks = 0
	table.wipe(_MISSING)
end

local registerHooks = function(self)
	if(not InspectFrame) then return false end

	self:RegisterEvent('INSPECT_READY', update)

	if(not visibilityHooked) then
		InspectFrame:HookScript('OnShow', function()
			if(_E) then
				registerVisibilityEvents(Glow)
			end
		end)
		InspectFrame:HookScript('OnHide', function()
			unregisterVisibilityEvents(Glow)
		end)
		visibilityHooked = true
	end

	if(InspectFrame:IsShown()) then
		registerVisibilityEvents(self)
	end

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

	self:UnregisterEvent('ADDON_LOADED', ADDON_LOADED)
	self:UnregisterEvent('INSPECT_READY', update)
	unregisterVisibilityEvents(self)
end

Glow:RegisterPipe('inspect', enable, disable, update, L.PIPE_INSPECT_NAME, L.PIPE_INSPECT_DESC)
