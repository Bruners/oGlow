local _, ns = ...
local Glow = ns.Glow

local argcheck = Glow.argcheck
local pipesTable = ns.pipesTable

local filtersTable = {}
local activeFilters = {}
local numFilters = 0

function Glow:RegisterFilter(name, type, filter, desc, displayName)
	argcheck(name, 2, 'string')
	argcheck(type, 3, 'string')
	argcheck(filter, 4, 'function')
	argcheck(desc, 5, 'string', 'nil')
	argcheck(displayName, 6, 'string', 'nil')

	if(filtersTable[name]) then return nil, 'Filter function is already registered.' end
	filtersTable[name] = {type, filter, name, desc, displayName or name}

	numFilters = numFilters + 1

	return true
end

do
	local function iter(_, n)
		local n, t = next(filtersTable, n)
		if(t) then
			return n, t[1], t[4], t[5]
		end
	end

	function Glow.IterateFilters()
		return iter, nil, nil
	end
end

-- TODO: Validate that the display we try to use actually exists.
function Glow:RegisterFilterOnPipe(pipe, filter)
	argcheck(pipe, 2, 'string')
	argcheck(filter, 3, 'string')

	if(not pipesTable[pipe]) then return nil, 'Pipe does not exist.' end
	if(not filtersTable[filter]) then return nil, 'Filter does not exist.' end

	local filterTable = filtersTable[filter]
	local display = filterTable[1]

	if(not activeFilters[pipe]) then
		activeFilters[pipe] = {}
	end

	local ref = activeFilters[pipe][display]
	if(not ref) then
		ref = {}
		activeFilters[pipe][display] = ref
	end

	for _, func in next, ref do
		if(func == filterTable) then
			return nil, 'Filter function is already registered.'
		end
	end
	table.insert(ref, filterTable)

	if(GlowDB and GlowDB.EnabledFilters) then
		if(not GlowDB.EnabledFilters[filter]) then
			GlowDB.EnabledFilters[filter] = {}
		end
		GlowDB.EnabledFilters[filter][pipe] = true
	end

	if(ns.BumpGlowGeneration) then
		ns.BumpGlowGeneration()
	end

	return true
end

Glow.IterateFiltersOnPipe = function(pipe)
	local t = activeFilters[pipe]
	local displayKey, sub
	local index = 0
	return function()
		if(not t) then return end
		while(true) do
			if(not sub) then
				displayKey, sub = next(t, displayKey)
				if(not displayKey) then return end
				index = 0
			end
			index = index + 1
			local v = sub[index]
			if(v) then
				return v[3], v[1], v[4]
			end
			sub = nil
		end
	end
end

function Glow:UnregisterFilterOnPipe(pipe, filter)
	argcheck(pipe, 2, 'string')
	argcheck(filter, 3, 'string')

	if(not pipesTable[pipe]) then return nil, 'Pipe does not exist.' end
	if(not filtersTable[filter]) then return nil, 'Filter does not exist.' end

	local filterTable = filtersTable[filter]
	local pipeFilters = activeFilters[pipe]
	local ref = pipeFilters and pipeFilters[filterTable[1]]
	if(ref) then
		for k, func in next, ref do
			if(func == filterTable) then
				table.remove(ref, k)
				if(GlowDB and GlowDB.EnabledFilters and GlowDB.EnabledFilters[filter]) then
					GlowDB.EnabledFilters[filter][pipe] = nil
				end

				if(ns.BumpGlowGeneration) then
					ns.BumpGlowGeneration()
				end

				return true
			end
		end
	end
end

function Glow:IsFilterRegisteredOnPipe(pipe, filter)
	argcheck(pipe, 2, 'string')
	argcheck(filter, 3, 'string')

	local filterTable = filtersTable[filter]
	local pipeFilters = activeFilters[pipe]
	local ref = filterTable and pipeFilters and pipeFilters[filterTable[1]]
	if(ref) then
		for _, func in next, ref do
			if(func == filterTable) then
				return true
			end
		end
	end

	return false
end

function Glow:GetNumFilters()
	return numFilters
end

ns.filtersTable = filtersTable
ns.activeFilters = activeFilters
