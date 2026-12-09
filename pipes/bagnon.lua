local _, ns = ...
local Glow = ns.Glow
local L = ns.L

if(not Bagnon and not (C_AddOns.DoesAddOnExist("Bagnon") and C_AddOns.GetAddOnEnableState("Bagnon") > 0)) then
	return
end

local _E
local hooked = false

local function onUpdateBorder(button)
	if(not button) then return end

	if(not _E) then
		if(button.GlowBorder and button.GlowBorder._shown) then
			Glow:CallFilters('bagnon', button, nil)
		end
		return
	end

	local info = button.info
	local item = (button.searched ~= false) and info and (info.hyperlink or info.link or info.itemID or info.id)
	if(not item) then
		if(button.GlowBorder and button.GlowBorder._shown) then
			Glow:CallFilters('bagnon', button, nil)
		end
		return
	end

	Glow:CallFilters('bagnon', button, item)

	if(button.GlowBorder and button.GlowBorder._shown and button.IconGlow) then
		button.IconGlow:Hide()
	end
end

local function doHook()
	if(hooked) then return end

	if(Bagnon and Bagnon.Item and Bagnon.Item.UpdateBorder) then
		hooksecurefunc(Bagnon.Item, 'UpdateBorder', onUpdateBorder)

		if(rawget(Bagnon.Item, '__bindList')) then
			rawset(Bagnon.Item, '__bindList', nil)
		end
		if(Bagnon.ContainerItem and rawget(Bagnon.ContainerItem, '__bindList')) then
			rawset(Bagnon.ContainerItem, '__bindList', nil)
		end

		hooked = true
	end
end

local function onAddonLoaded(self, event, addon)
	if(addon == 'Bagnon') then
		doHook()
		self:UnregisterEvent(event, onAddonLoaded)
	end
end

if(C_AddOns.IsAddOnLoaded('Bagnon') or (Bagnon and Bagnon.Item)) then
	doHook()
else
	Glow:RegisterEvent('ADDON_LOADED', onAddonLoaded)
end

local update = function(self)
	if(Bagnon and Bagnon.Frames and Bagnon.Frames.Update) then
		Bagnon.Frames:Update()
	end
end

local enable = function(self)
	_E = true
	doHook()
end

local disable = function(self)
	_E = nil
end

Glow:RegisterPipe('bagnon', enable, disable, update, L.PIPE_BAGNON_NAME, L.PIPE_BAGNON_DESC, false, 'addons')
