local _, ns = ...
local Glow = ns.Glow

local argcheck = Glow.argcheck

local colorTable = setmetatable(
	{},

	-- We mainly want to handle item quality coloring, so this acts as a fallback.
	-- The bonus of doing this is that we don't really have to make any updates to
	-- the add-on if any new item colors are added. It also caches unlike the old
	-- version.
	{__index = function(self, val)
		argcheck(val, 2, 'number')
		local r, g, b = C_Item.GetItemQualityColor(val)
		if(not r) then return nil end

		rawset(self, val, {r, g, b})

		return self[val]
	end}
)

function Glow:GetDefaultColor(val)
	argcheck(val, 2, 'number')

	return C_Item.GetItemQualityColor(val)
end

function Glow:RegisterColor(name, r, g, b)
	argcheck(name, 2, 'string', 'number')
	argcheck(r, 3, 'number')
	argcheck(g, 4, 'number')
	argcheck(b, 5, 'number')

	local color = rawget(colorTable, name)
	if(color) then
		color[1], color[2], color[3] = r, g, b
	else
		color = {r, g, b}
		rawset(colorTable, name, color)
	end

	if(GlowDB and GlowDB.Colors) then
		GlowDB.Colors[name] = {r, g, b}
	end

	if(ns.BumpGlowGeneration) then
		ns.BumpGlowGeneration()
	end

	return true
end

function Glow:ResetColor(name)
	argcheck(name, 2, 'string', 'number')

	if(GlowDB and GlowDB.Colors) then
		GlowDB.Colors[name] = nil
	end
	rawset(colorTable, name, nil)

	if(ns.BumpGlowGeneration) then
		ns.BumpGlowGeneration()
	end

	local color = colorTable[name]
	if(color) then
		return unpack(color)
	end
end

ns.colorTable = colorTable
