local _, ns = ...
local Glow = ns.Glow

local colorTable = ns.colorTable

local SQUARE_TEXTURE = "Interface\\Buttons\\UI-ActionButton-Border"
local CIRCLE_TEXTURE = "Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight"

local function syncBorderSize(bc, target, isCircular)
	local w, h = target:GetSize()
	local scale = isCircular and (68 / 53) or (70 / 37)
	local fallback = isCircular and 68 or 70
	local bw = (w and w > 0) and (w * scale) or fallback
	local bh = (h and h > 0) and (h * scale) or fallback
	if(bc._w ~= bw or bc._h ~= bh) then
		bc:SetSize(bw, bh)
		bc._w, bc._h = bw, bh
	end
end

local createBorder = function(self, point)
	local isCircular = (self.glowShape == 'circle') or (self.CircleMask ~= nil)
	local target = point or self.glowTarget or (isCircular and self.Icon) or self
	local bc = self.GlowBorder
	if(not bc) then
		if(not self:IsObjectType'Frame') then
			bc = self:GetParent():CreateTexture(nil, 'OVERLAY')
		else
			bc = self:CreateTexture(nil, "OVERLAY")
		end

		bc:SetDrawLayer("OVERLAY", 1)
		bc:SetBlendMode"ADD"
		bc:SetAlpha(.8)

		bc:SetPoint("CENTER", target)
		bc._target = target
		self.GlowBorder = bc
	elseif(bc._target ~= target) then
		bc:ClearAllPoints()
		bc:SetPoint("CENTER", target)
		bc._target = target
	end

	if(bc._circular ~= isCircular) then
		bc:SetTexture(isCircular and CIRCLE_TEXTURE or SQUARE_TEXTURE)
		bc._circular = isCircular
	end

	syncBorderSize(bc, target, isCircular)

	return bc
end

function ns.SyncBorderSize(frame)
	local bc = frame and frame.GlowBorder
	if(not bc or not bc._shown) then return end

	local isCircular = (frame.glowShape == 'circle') or (frame.CircleMask ~= nil)
	local target = frame.glowTarget or (isCircular and frame.Icon) or frame
	if(bc._target ~= target) then
		bc:ClearAllPoints()
		bc:SetPoint("CENTER", target)
		bc._target = target
	end
	if(bc._circular ~= isCircular) then
		bc:SetTexture(isCircular and CIRCLE_TEXTURE or SQUARE_TEXTURE)
		bc._circular = isCircular
	end
	syncBorderSize(bc, target, isCircular)
end

local borderDisplay = function(frame, color)
	if(not frame) then return end

	if(color) then
		local rgb = colorTable[color]
		if(rgb) then
			local bc = createBorder(frame)
			local r, g, b = rgb[1], rgb[2], rgb[3]

			if(bc._r ~= r or bc._g ~= g or bc._b ~= b) then
				bc:SetVertexColor(r, g, b)
				bc._r, bc._g, bc._b = r, g, b
			end
			if(not bc._shown) then
				bc:Show()
				bc._shown = true
			end

			return true
		end
	end

	local bc = frame.GlowBorder
	if(bc and bc._shown) then
		bc:Hide()
		bc._shown = false
	end
end

Glow:RegisterDisplay('Border', borderDisplay)
