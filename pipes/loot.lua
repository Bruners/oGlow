local _, ns = ...
local Glow = ns.Glow
local L = ns.L

local hook
local _E

local update = function()
	if(not LootFrame or not LootFrame.ScrollBox) then return end

	if(LootFrame:IsShown() or not _E) then
		for _, frame in LootFrame.ScrollBox:EnumerateFrames() do
			if(frame.Item and frame.GetSlotIndex) then
				local slotIndex = frame:GetSlotIndex()
				local itemLink = _E and slotIndex and GetLootSlotLink(slotIndex)

				Glow:CallFilters('loot', frame.Item, itemLink)
			end
		end
	end
end

local updateSlot = function(self, event, slotIndex)
	if(not LootFrame or not LootFrame.ScrollBox or not LootFrame:IsShown()) then return end

	if(slotIndex == nil) then
		return update()
	end

	for _, frame in LootFrame.ScrollBox:EnumerateFrames() do
		if(frame.Item and frame.GetSlotIndex and frame:GetSlotIndex() == slotIndex) then
			local itemLink = _E and GetLootSlotLink(slotIndex)
			Glow:CallFilters('loot', frame.Item, itemLink)
			break
		end
	end
end

local enable = function(self)
	_E = true

	if(not hook and LootFrame and LootFrame.ScrollBox and ScrollBoxListMixin and ScrollBoxListMixin.Event) then
		LootFrame.ScrollBox:RegisterCallback(ScrollBoxListMixin.Event.OnUpdate, function()
			if(_E) then update() end
		end, Glow)
		hook = true
	end

	if(not hook) then
		self:RegisterEvent('LOOT_OPENED', update)
		self:RegisterEvent('LOOT_SLOT_CLEARED', update)
	end
	self:RegisterEvent('LOOT_SLOT_CHANGED', updateSlot)
end

local disable = function(self)
	_E = nil

	self:UnregisterEvent('LOOT_OPENED', update)
	self:UnregisterEvent('LOOT_SLOT_CLEARED', update)
	self:UnregisterEvent('LOOT_SLOT_CHANGED', updateSlot)
end

Glow:RegisterPipe('loot', enable, disable, update, L.PIPE_LOOT_NAME, L.PIPE_LOOT_DESC)
