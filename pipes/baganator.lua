local _, ns = ...
local Glow = ns.Glow
local L = ns.L

if(not Baganator and not (C_AddOns.DoesAddOnExist("Baganator") and C_AddOns.GetAddOnEnableState("Baganator") > 0)) then
	return
end

local GetItemQualityByID = C_Item.GetItemQualityByID
local IsItemDataCachedByID = C_Item.IsItemDataCachedByID

local _E
local registered = false

local function onInit(itemButton)
	local container = CreateFrame('Frame', nil, itemButton)
	container:SetSize(1, 1)
	container:Hide()
	container._glowVisible = false
	container.glowTarget = itemButton
	return container
end

local function clearCorner(cornerFrame)
	if(cornerFrame.GlowBorder and cornerFrame.GlowBorder._shown) then
		Glow:CallFilters('baganator', cornerFrame, nil)
	end
	if(cornerFrame._glowVisible) then
		cornerFrame:Hide()
		cornerFrame._glowVisible = false
	end
	return false
end

local function onUpdate(cornerFrame, details)
	if(not _E or not details) then
		return clearCorner(cornerFrame)
	end

	local item = details.itemLink or details.itemID
	if(not item) then
		return clearCorner(cornerFrame)
	end

	if(details.quality == nil and not (IsItemDataCachedByID and IsItemDataCachedByID(item)) and GetItemQualityByID(item) == nil) then
		return nil
	end

	Glow:CallFilters('baganator', cornerFrame, item)

	local shown = cornerFrame.GlowBorder and cornerFrame.GlowBorder._shown
	if(shown) then
		if(not cornerFrame._glowVisible) then
			cornerFrame:Show()
			cornerFrame._glowVisible = true
		end
	elseif(cornerFrame._glowVisible) then
		cornerFrame:Hide()
		cornerFrame._glowVisible = false
	end

	return false
end

local function registerWidget()
	if(registered) then return end

	if(Baganator and Baganator.API and Baganator.API.RegisterCornerWidget) then
		Baganator.API.RegisterCornerWidget(
			L.CATEGORY_TITLE,
			'glow_quality_border',
			onUpdate,
			onInit,
			{ corner = 'top_left', priority = 1 }
		)
		registered = true
	end
end

local refreshReasons
local update = function(self)
	if(Baganator and Baganator.API and Baganator.API.RequestItemButtonsRefresh) then
		if(refreshReasons == nil) then
			local reason = Baganator.Constants and Baganator.Constants.RefreshReason and Baganator.Constants.RefreshReason.ItemWidgets
			refreshReasons = reason and { reason } or false
		end
		if(refreshReasons) then
			Baganator.API.RequestItemButtonsRefresh(refreshReasons)
		else
			Baganator.API.RequestItemButtonsRefresh()
		end
	end
end

local function ADDON_LOADED(self, event, addon)
	if(addon == 'Baganator') then
		registerWidget()
		update(self)
		self:UnregisterEvent(event, ADDON_LOADED)
	end
end

local enable = function(self)
	_E = true

	if(C_AddOns.IsAddOnLoaded('Baganator') or (Baganator and Baganator.API)) then
		registerWidget()
	else
		self:RegisterEvent('ADDON_LOADED', ADDON_LOADED)
	end
end

local disable = function(self)
	_E = nil
	self:UnregisterEvent('ADDON_LOADED', ADDON_LOADED)
end

Glow:RegisterPipe('baganator', enable, disable, update, L.PIPE_BAGANATOR_NAME, L.PIPE_BAGANATOR_DESC, true, 'addons')
