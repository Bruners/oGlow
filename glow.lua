local addonName, ns = ...
local Glow = ns.Glow

local _VERSION = C_AddOns.GetAddOnMetadata(addonName, 'Version')

local argcheck = Glow.argcheck

local pipesTable = ns.pipesTable
local filtersTable = ns.filtersTable
local displaysTable = ns.displaysTable

local optionCallbacks = {}
local activeFilters = ns.activeFilters

local upgradePath = {
	[0] = function(db)
		db.FilterSettings = {}
		db.Colors = {}
		db.version = 1
	end,
	[1] = function(db)
		if(type(db.EnabledPipes) == 'table') then
			db.EnabledPipes['baganator'] = true
		end
		if(type(db.EnabledFilters) == 'table') then
			for _, enabledPipes in next, db.EnabledFilters do
				if(type(enabledPipes) == 'table' and next(enabledPipes)) then
					enabledPipes['baganator'] = true
				end
			end
		end
		db.version = 2
	end,
	[2] = function(db)
		if(type(db.EnabledFilters) == 'table') then
			for _, enabledPipes in next, db.EnabledFilters do
				if(type(enabledPipes) == 'table' and next(enabledPipes)) then
					enabledPipes['bagnon'] = true
				end
			end
		end
		db.version = 3
	end,
	[3] = function(db)
		if(type(db.EnabledPipes) == 'table') then
			db.EnabledPipes['betterbags'] = true
		end
		if(type(db.EnabledFilters) == 'table') then
			for _, enabledPipes in next, db.EnabledFilters do
				if(type(enabledPipes) == 'table' and next(enabledPipes)) then
					enabledPipes['betterbags'] = true
				end
			end
		end
		db.version = 4
	end,
}

local upgradeDB = function(db)
	local version = db.version
	if(upgradePath[version]) then
		repeat
			upgradePath[version](db)
			version = version + 1
		until not upgradePath[version]
	end
end

local ADDON_LOADED
ADDON_LOADED = function(self, event, addon)
	if(addon == addonName) then
		self:UnregisterEvent('ADDON_LOADED', ADDON_LOADED)

		if(type(GlowDB) ~= 'table') then
			GlowDB = {
				version = 4,
				EnabledPipes = {},
				EnabledFilters = {},

				FilterSettings = {},
				Colors = {},
			}

			for pipe, ref in next, pipesTable do
				if(ref.defaultEnabled ~= false) then
					self:EnablePipe(pipe)
				end

				for filter in next, filtersTable do
					self:RegisterFilterOnPipe(pipe, filter)
				end
			end
		else
			upgradeDB(GlowDB)

			if(type(GlowDB.EnabledPipes) ~= 'table') then GlowDB.EnabledPipes = {} end
			if(type(GlowDB.EnabledFilters) ~= 'table') then GlowDB.EnabledFilters = {} end
			if(type(GlowDB.FilterSettings) ~= 'table') then GlowDB.FilterSettings = {} end
			if(type(GlowDB.Colors) ~= 'table') then GlowDB.Colors = {} end

			for name, color in next, GlowDB.Colors do
				if(type(color) == 'table' and #color >= 3) then
					Glow:RegisterColor(name, unpack(color))
				end
			end

			for pipe in next, GlowDB.EnabledPipes do
				self:EnablePipe(pipe)
			end

			for filter, enabledPipes in next, GlowDB.EnabledFilters do
				if(type(enabledPipes) == 'table') then
					for pipe, enabled in next, enabledPipes do
						if(enabled) then
							self:RegisterFilterOnPipe(pipe, filter)
						end
					end
				end
			end
		end

		if(ns.RegisterSettings) then
			ns.RegisterSettings()
		end

		self:CallOptionCallbacks()
	end
end

--[[ General API ]]

function Glow:CallFilters(pipe, frame, ...)
	if(type(pipe) ~= 'string') then
		argcheck(pipe, 2, 'string')
	end

	if(not pipesTable[pipe]) then return nil, 'Pipe does not exist.' end

	local ref = activeFilters[pipe]
	if(ref) then
		for display, filters in next, ref do
			local displayFunc = displaysTable[display]
			if(not displayFunc) then return nil, 'Display does not exist.' end

			local count = #filters
			if(count == 0) then
				displayFunc(frame, nil)
			else
				for i=1, count do
					local func = filters[i][2]

					-- drop out of the loop if we actually do something nifty on a frame.
					if(displayFunc(frame, func(...))) then break end
				end
			end
		end
	end
end

function Glow:RegisterOptionCallback(func)
	argcheck(func, 2, 'function')

	table.insert(optionCallbacks, func)
end

function Glow:CallOptionCallbacks()
	for _, func in next, optionCallbacks do
		func(GlowDB)
	end
end

Glow:RegisterEvent('ADDON_LOADED', ADDON_LOADED)

Glow.argcheck = argcheck

Glow.version = _VERSION
_G.Glow = Glow
