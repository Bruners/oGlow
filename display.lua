local _, ns = ...
local Glow = ns.Glow
local argcheck = Glow.argcheck

local displaysTable = {}

--[[ Display API ]]

function Glow:RegisterDisplay(name, display)
	argcheck(name, 2, 'string')
	argcheck(display, 3, 'function')

	displaysTable[name] = display
end

ns.displaysTable = displaysTable
