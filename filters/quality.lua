local _, ns = ...
local Glow = ns.Glow
local L = ns.L

local select = select
local GetItemQualityByID = C_Item.GetItemQualityByID
local GetItemInfo = C_Item.GetItemInfo

local threshold = 1

local function getItemQuality(itemLink)
	local itemQuality = GetItemQualityByID(itemLink)
	if(itemQuality == nil) then
		itemQuality = select(3, GetItemInfo(itemLink))
	end
	return itemQuality
end

local quality = function(...)
	local count = select('#', ...)
	if(count == 1) then
		local itemLink = ...
		if(not itemLink) then return nil end

		local itemQuality = getItemQuality(itemLink)
		if(itemQuality == nil) then return nil end
		if(itemQuality > threshold) then
			return itemQuality
		end
		return false
	end

	local best = -1
	for i=1, count do
		local itemLink = select(i, ...)
		if(itemLink) then
			local itemQuality = getItemQuality(itemLink)
			if(itemQuality and itemQuality > best) then
				best = itemQuality
			end
		end
	end

	if(best > threshold) then
		return best
	end
end

Glow:RegisterOptionCallback(function(db)
	local filters = db and db.FilterSettings
	if(filters and filters.quality ~= nil) then
		threshold = filters.quality
	else
		threshold = 1
	end
end)

Glow:RegisterFilter('Quality border', 'Border', quality, L.FILTER_QUALITY_DESC, L.FILTER_QUALITY_NAME)
