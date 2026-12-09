local _, ns = ...
local Glow = ns.Glow
local L = ns.L

local hookedFrames = {}
local _E

local pipe = function(self)
	if(not self or not self.EnumerateValidItems) then return end

	for _, itemButton in self:EnumerateValidItems() do
		local bagID = itemButton.GetBagID and itemButton:GetBagID()
		local slotID = itemButton.GetID and itemButton:GetID()
		local slotLink = _E and bagID and slotID and C_Container.GetContainerItemLink(bagID, slotID)

		Glow:CallFilters('bags', itemButton, slotLink)
	end
end

local hookFrame = function(frame)
	if(frame and frame.UpdateItems and not hookedFrames[frame]) then
		hooksecurefunc(frame, 'UpdateItems', function(self)
			if(_E) then
				pipe(self)
			end
		end)
		hookedFrames[frame] = true
	end
end

local hookAll = function()
	if(ContainerFrameCombinedBags) then
		hookFrame(ContainerFrameCombinedBags)
	end

	if(ContainerFrameContainer and ContainerFrameContainer.ContainerFrames) then
		for _, frame in ipairs(ContainerFrameContainer.ContainerFrames) do
			hookFrame(frame)
		end
	end

	for i=1, NUM_CONTAINER_FRAMES or 13 do
		hookFrame(_G['ContainerFrame' .. i])
	end
end

local update = function(self)
	if(ContainerFrameUtil_EnumerateContainerFrames) then
		for _, frame in ContainerFrameUtil_EnumerateContainerFrames() do
			hookFrame(frame)
			if(frame:IsShown() or not _E) then
				pipe(frame)
			end
		end
	else
		if(ContainerFrameCombinedBags and (ContainerFrameCombinedBags:IsShown() or not _E)) then
			hookFrame(ContainerFrameCombinedBags)
			pipe(ContainerFrameCombinedBags)
		end

		for i=1, NUM_CONTAINER_FRAMES or 13 do
			local frame = _G['ContainerFrame' .. i]
			if(frame and (frame:IsShown() or not _E)) then
				hookFrame(frame)
				pipe(frame)
			end
		end
	end
end

local enable = function(self)
	_E = true
	hookAll()
end

local disable = function(self)
	_E = nil
end

Glow:RegisterPipe('bags', enable, disable, update, L.PIPE_BAGS_NAME, L.PIPE_BAGS_DESC)
