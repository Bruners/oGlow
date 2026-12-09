local _, ns = ...
local Glow = ns.Glow
local L = ns.L

local _E
local hook
local merchantButtons = {}

local function getMerchantButton(i)
	local slotFrame = merchantButtons[i]
	if(not slotFrame) then
		slotFrame = _G['MerchantItem' .. i .. 'ItemButton']
		merchantButtons[i] = slotFrame
	end
	return slotFrame
end

local update = function()
	if(not MerchantFrame or (not MerchantFrame:IsShown() and _E)) then return end

	if(MerchantFrame.selectedTab == 1) then
		local perPage = MERCHANT_ITEMS_PER_PAGE or 10
		for i=1, perPage do
			local index = ((((MerchantFrame.page or 1) - 1) * perPage) + i)
			local itemLink = _E and GetMerchantItemLink(index)
			local slotFrame = getMerchantButton(i)

			if(slotFrame) then
				Glow:CallFilters('merchant', slotFrame, itemLink)
			end
		end

		if(MerchantBuyBackItemItemButton) then
			local buyBackLink = _E and GetBuybackItemLink(GetNumBuybackItems())
			Glow:CallFilters('merchant', MerchantBuyBackItemItemButton, buyBackLink)
		end
	else
		for i=1, BUYBACK_ITEMS_PER_PAGE or 12 do
			local itemLink = _E and GetBuybackItemLink(i)
			local slotFrame = getMerchantButton(i)

			if(slotFrame) then
				Glow:CallFilters('merchant', slotFrame, itemLink)
			end
		end
	end
end

local enable = function(self)
	_E = true

	if(not hook) then
		hook = function(...)
			if(_E) then return update(...) end
		end

		if(MerchantFrame_Update) then
			hooksecurefunc('MerchantFrame_Update', hook)
		end
		if(MerchantFrame_UpdateItemQualityBorders) then
			hooksecurefunc('MerchantFrame_UpdateItemQualityBorders', hook)
		end
	end
end

local disable = function(self)
	_E = nil
end

Glow:RegisterPipe('merchant', enable, disable, update, L.PIPE_MERCHANT_NAME, L.PIPE_MERCHANT_DESC)
