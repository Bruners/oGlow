local _, ns = ...
local Glow = ns.Glow
local L = ns.L

local _E
local hook
local playerButtons = {}
local targetButtons = {}

local player = function(self, event, index)
	local slotFrame = playerButtons[index]
	if(not slotFrame) then
		slotFrame = _G["TradePlayerItem"..index.."ItemButton"]
		playerButtons[index] = slotFrame
	end
	if(not slotFrame) then return end

	local slotLink = _E and GetTradePlayerItemLink(index)
	Glow:CallFilters('trade', slotFrame, slotLink)
end

local target = function(self, event, index)
	local slotFrame = targetButtons[index]
	if(not slotFrame) then
		slotFrame = _G["TradeRecipientItem"..index.."ItemButton"]
		targetButtons[index] = slotFrame
	end
	if(not slotFrame) then return end

	local slotLink = _E and GetTradeTargetItemLink(index)
	Glow:CallFilters('trade', slotFrame, slotLink)
end

local update = function(self)
	if(not TradeFrame or (not TradeFrame:IsShown() and _E)) then return end

	for i=1, MAX_TRADE_ITEMS or 7 do
		player(self, nil, i)
		target(self, nil, i)
	end
end

local enable = function(self)
	_E = true

	if(not hook) then
		local hookedPlayer = false
		local hookedTarget = false

		if(TradeFrame_UpdatePlayerItem) then
			hooksecurefunc('TradeFrame_UpdatePlayerItem', function(id)
				if(_E and id) then player(Glow, nil, id) end
			end)
			hookedPlayer = true
		end
		if(TradeFrame_UpdateTargetItem) then
			hooksecurefunc('TradeFrame_UpdateTargetItem', function(id)
				if(_E and id) then target(Glow, nil, id) end
			end)
			hookedTarget = true
		end
		hook = hookedPlayer and hookedTarget
	end

	if(not hook) then
		self:RegisterEvent('TRADE_UPDATE', update)
		self:RegisterEvent('TRADE_SHOW', update)
		self:RegisterEvent("TRADE_PLAYER_ITEM_CHANGED", player)
		self:RegisterEvent("TRADE_TARGET_ITEM_CHANGED", target)
	end
end

local disable = function(self)
	_E = nil

	self:UnregisterEvent('TRADE_UPDATE', update)
	self:UnregisterEvent('TRADE_SHOW', update)
	self:UnregisterEvent("TRADE_PLAYER_ITEM_CHANGED", player)
	self:UnregisterEvent("TRADE_TARGET_ITEM_CHANGED", target)
end

Glow:RegisterPipe('trade', enable, disable, update, L.PIPE_TRADE_NAME, L.PIPE_TRADE_DESC)
