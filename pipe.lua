local _, ns = ...
local Glow = ns.Glow

local pipesTable = {}
local numPipes = 0

local argcheck = Glow.argcheck

function Glow:RegisterPipe(pipe, enable, disable, update, name, desc, defaultEnabled, group)
	argcheck(pipe, 2, 'string')
	argcheck(enable, 3, 'function')
	argcheck(disable, 4, 'function', 'nil')
	argcheck(update, 5, 'function')
	argcheck(name, 6, 'string', 'nil')
	argcheck(desc, 7, 'string', 'nil')
	argcheck(defaultEnabled, 8, 'boolean', 'nil')
	argcheck(group, 9, 'string', 'nil')

	-- Silently fail.
	if(pipesTable[pipe]) then
		return nil, string.format('Pipe [%s] is already registered.', pipe)
	else
		numPipes = numPipes + 1

		pipesTable[pipe] = {
			enable = enable;
			disable = disable;
			name = name;
			update = update;
			desc = desc;
			defaultEnabled = (defaultEnabled ~= false);
			group = group or 'frames';
		}
	end

	return true
end

do
	local function iter(_, n)
		local n, t = next(pipesTable, n)
		if(t) then
			return n, t.isActive, t.name, t.desc, t.defaultEnabled, t.group
		end
	end

	function Glow.IteratePipes()
		return iter, nil, nil
	end
end

function Glow:EnablePipe(pipe)
	argcheck(pipe, 2, 'string')

	local ref = pipesTable[pipe]
	if(ref and not ref.isActive) then
		ref.enable(self)
		ref.isActive = true

		if(GlowDB and GlowDB.EnabledPipes) then
			GlowDB.EnabledPipes[pipe] = true
		end

		if(ns.BumpGlowGeneration) then
			ns.BumpGlowGeneration()
		end

		return true
	end
end

function Glow:DisablePipe(pipe)
	argcheck(pipe, 2, 'string')

	local ref = pipesTable[pipe]
	if(ref and ref.isActive) then
		if(ref.disable) then ref.disable(self) end
		ref.isActive = nil

		if(GlowDB and GlowDB.EnabledPipes) then
			GlowDB.EnabledPipes[pipe] = nil
		end

		if(ns.BumpGlowGeneration) then
			ns.BumpGlowGeneration()
		end

		return true
	end
end

function Glow:IsPipeEnabled(pipe)
	argcheck(pipe, 2, 'string')

	local ref = pipesTable[pipe]
	return ref and ref.isActive
end

function Glow:UpdatePipe(pipe)
	argcheck(pipe, 2, 'string')

	local ref = pipesTable[pipe]
	if(ref) then
		if(ns.BumpGlowGeneration) then
			ns.BumpGlowGeneration()
		end
		ref.update(self)

		return true
	end
end

function Glow:GetNumPipes()
	return numPipes
end

ns.pipesTable = pipesTable
