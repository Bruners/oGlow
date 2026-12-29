local name, ns = ...
local Glow = ns.Glow

local argcheck = Glow.argcheck

local eventFrame = CreateFrame'Frame'
eventFrame:SetScript('OnEvent', function(self, event, ...)
	return Glow[event](Glow, event, ...)
end)

local safeCall = securecallfunction

local dispatchScratch = {}
local dispatchInUse = false

local eventMetatable = {
	__call = function(funcs, self, ...)
		-- Snapshot using a scratch table (falling back on re-entrant dispatch)
		-- so UnregisterEvent/RegisterEvent inside a listener never skips siblings.
		local reentrant = dispatchInUse
		local snapshot = reentrant and {} or dispatchScratch
		local count = #funcs
		for i = 1, count do
			snapshot[i] = funcs[i]
		end

		if(not reentrant) then
			dispatchInUse = true
		end

		for i = 1, count do
			local func = snapshot[i]
			snapshot[i] = nil
			if(safeCall) then
				safeCall(func, self, ...)
			else
				func(self, ...)
			end
		end

		if(not reentrant) then
			dispatchInUse = false
		end
	end,
}

function Glow:RegisterEvent(event, func)
	argcheck(event, 2, 'string')

	if(type(func) == 'string' and type(self[func]) == 'function') then
		func = self[func]
	end

	local curev = self[event]
	local kind = type(curev)
	if(curev and func) then
		if(kind == 'function' and curev ~= func) then
			self[event] = setmetatable({curev, func}, eventMetatable)
		elseif(kind == 'table') then
			for _, infunc in next, curev do
				if(infunc == func) then return end
			end

			table.insert(curev, func)
		end
	elseif(eventFrame:IsEventRegistered(event)) then
		return
	else
		if(type(func) == 'function') then
			self[event] = func
		elseif(not self[event]) then
			return error(("Handler for event [%s] does not exist."):format(event))
		end

		eventFrame:RegisterEvent(event)
	end
end

function Glow:IsEventRegistered(event)
	return eventFrame:IsEventRegistered(event)
end

function Glow:UnregisterEvent(event, func)
	argcheck(event, 2, 'string')

	local curev = self[event]
	if(type(curev) == 'table' and func) then
		for k, infunc in next, curev do
			if(infunc == func) then
				table.remove(curev, k)

				local n = #curev
				if(n == 1) then
					local _, handler = next(curev)
					self[event] = handler
				elseif(n == 0) then
					self[event] = nil
					eventFrame:UnregisterEvent(event)
				end

				break
			end
		end
	elseif(curev == func) then
		self[event] = nil
		eventFrame:UnregisterEvent(event)
	end
end
