local _, ns = ...
local Glow = ns.Glow
local L = ns.L

if(not (C_AddOns.DoesAddOnExist("BetterBags") and C_AddOns.GetAddOnEnableState("BetterBags") > 0)) then
	return
end

local _E
local hooked = false
local cachedItemFrame
local seenItems = setmetatable({}, { __mode = 'k' })
local visited = {}

local function getItemFrameModule()
	if(cachedItemFrame) then return cachedItemFrame end

	local AceAddon = LibStub and LibStub('AceAddon-3.0', true)
	local bb = AceAddon and AceAddon:GetAddon('BetterBags', true)
	cachedItemFrame = bb and bb.GetModule and bb:GetModule('ItemFrame', true)
	return cachedItemFrame
end

local function getDecoration(item)
	return item and (item._decoration or item.button)
end

local function getItemData(item)
	if(not item) then return nil end
	return (item.GetItemData and item:GetItemData()) or item.currentData or item.staticData or item.data
end

local function clearDecoration(decoration)
	if(decoration and decoration.GlowBorder and decoration.GlowBorder._shown) then
		Glow:CallFilters('betterbags', decoration, nil)
	end
end

local function applyItem(item)
	if(not item) then return end

	seenItems[item] = true

	local decoration = getDecoration(item)
	if(not decoration) then return end

	if(not _E) then
		clearDecoration(decoration)

		local data = getItemData(item)
		local info = data and not data.isItemEmpty and data.itemInfo
		if(info and info.itemQuality) then
			if(item.DrawQualityGlow) then
				item:DrawQualityGlow(decoration, info.itemQuality)
			elseif(SetItemButtonQuality) then
				SetItemButtonQuality(decoration, info.itemQuality, info.itemLink)
			end
		end
		return
	end

	if(item.isFreeSlot or item.drawnAs == 'free' or item.drawnAs == 'empty') then
		clearDecoration(decoration)
		return
	end

	local data = getItemData(item)
	local info = data and not data.isItemEmpty and data.itemInfo
	local link = info and (info.itemLink or info.itemID)
	if(not link) then
		clearDecoration(decoration)
		return
	end

	Glow:CallFilters('betterbags', decoration, link)

	if(decoration.GlowBorder and decoration.GlowBorder._shown and decoration.IconBorder) then
		decoration.IconBorder:Hide()
	end
end

local update = function(self)
	wipe(visited)
	local itemFrame = getItemFrameModule()

	local function visit(item)
		if(visited[item]) then return end
		visited[item] = true
		if(_E) then
			local dec = getDecoration(item)
			if(not dec or not dec:IsVisible()) then return end
		end
		applyItem(item)
	end

	for item in next, seenItems do
		visit(item)
	end

	if(itemFrame and itemFrame.activeItems) then
		for item in next, itemFrame.activeItems do
			visit(item)
		end
	end

	if(itemFrame and itemFrame.buttonsBySlotkey) then
		for _, item in next, itemFrame.buttonsBySlotkey do
			visit(item)
		end
	end

	wipe(visited)
end

local function doHook()
	if(hooked) then return true end

	local itemFrame = getItemFrameModule()
	local proto = itemFrame and itemFrame.itemProto
	if(not proto) then return false end

	if(proto.SetItemFromData) then
		hooksecurefunc(proto, 'SetItemFromData', function(item)
			if(_E) then applyItem(item) end
		end)
	end
	if(proto.SetFreeSlots) then
		hooksecurefunc(proto, 'SetFreeSlots', function(item)
			clearDecoration(getDecoration(item))
		end)
	end
	if(proto.ClearItem) then
		hooksecurefunc(proto, 'ClearItem', function(item)
			clearDecoration(getDecoration(item))
		end)
	end
	if(proto.ResetVisuals) then
		hooksecurefunc(proto, 'ResetVisuals', function(item)
			clearDecoration(getDecoration(item))
		end)
	end

	hooked = true

	if(_E) then
		update(Glow)
	end

	return true
end

local function ADDON_LOADED(self, event, addon)
	if(addon == 'BetterBags' and doHook()) then
		self:UnregisterEvent(event, ADDON_LOADED)
	end
end

local enable = function(self)
	_E = true

	if(not doHook()) then
		self:RegisterEvent('ADDON_LOADED', ADDON_LOADED)
	end
end

local disable = function(self)
	_E = nil
	self:UnregisterEvent('ADDON_LOADED', ADDON_LOADED)
end

Glow:RegisterPipe('betterbags', enable, disable, update, L.PIPE_BETTERBAGS_NAME, L.PIPE_BETTERBAGS_DESC, true, 'addons')