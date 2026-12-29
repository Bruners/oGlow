local _, ns = ...
local Glow = ns.Glow
local L = ns.L

local IsItemDataCachedByID = C_Item.IsItemDataCachedByID
local GetItemQualityByID = C_Item.GetItemQualityByID

local _E
local hookForm
local hookTemplates
local hookedMixinSetReagent
local hookedButtons = setmetatable({}, { __mode = 'k' })

local applyItemGlow = function(frame, item)
	if(not frame) then return end

	frame._glowPendingItem = (_E and item) or nil

	if(not _E or not item) then
		if(frame.GlowBorder and frame.GlowBorder._shown) then
			Glow:CallFilters('tradeskill', frame, nil)
		end
		return
	end

	Glow:CallFilters('tradeskill', frame, item)

	-- Item data for uncached numeric itemIDs may arrive asynchronously after SetReagent.
	if(type(item) == 'number'
		and not (frame.GlowBorder and frame.GlowBorder._shown)
		and not (IsItemDataCachedByID and IsItemDataCachedByID(item))
		and GetItemQualityByID(item) == nil
		and Item and Item.CreateFromItemID) then
		local itemObj = Item:CreateFromItemID(item)
		itemObj:ContinueOnItemLoad(function()
			if(_E and frame._glowPendingItem == item) then
				Glow:CallFilters('tradeskill', frame, item)
			end
		end)
	end
end

local updateOutput = function(form, outputItemInfo)
	if(not form or not form.OutputIcon) then return end

	local itemLink
	if(_E) then
		if(outputItemInfo) then
			itemLink = outputItemInfo.hyperlink or outputItemInfo.itemID
		elseif(form.transaction and form.transaction.GetRecipeID) then
			local recipeID = form.transaction:GetRecipeID()
			if(recipeID) then
				local reagentInfos = form.transaction.CreateCraftingReagentInfoTbl and form.transaction:CreateCraftingReagentInfoTbl()
				local allocationGUID = form.transaction.GetAllocationItemGUID and form.transaction:GetAllocationItemGUID()
				local outputInfo = C_TradeSkillUI.GetRecipeOutputItemData(recipeID, reagentInfos, allocationGUID)
				itemLink = outputInfo and (outputInfo.hyperlink or outputInfo.itemID)
			end
		end
	end

	applyItemGlow(form.OutputIcon, _E and itemLink)
end

local updateReagentButton = function(button, reagent)
	if(not button) then return end

	local info = reagent or (button.GetReagent and button:GetReagent()) or button.reagent
	local item = info and info.itemID
	if(not item and button.GetItemLink) then
		item = button:GetItemLink()
	end
	if(not item and button.GetItem) then
		item = button:GetItem()
	end

	applyItemGlow(button, _E and item)
end

local hookReagentButton = function(button)
	if(not button or hookedButtons[button]) then return end
	if(hookedMixinSetReagent and button.SetReagent == hookedMixinSetReagent) then
		hookedButtons[button] = true
		return
	end

	if(button.SetReagent) then
		hooksecurefunc(button, 'SetReagent', function(btn, reagent)
			if(_E) then updateReagentButton(btn, reagent) end
		end)
	end
	if(button.Clear) then
		hooksecurefunc(button, 'Clear', function(btn)
			if(_E) then applyItemGlow(btn, nil) end
		end)
	end
	if(button.Init) then
		hooksecurefunc(button, 'Init', function(btn)
			if(_E) then applyItemGlow(btn, nil) end
		end)
	end

	hookedButtons[button] = true
end

local updateSlot = function(slot)
	if(not slot or not slot.Button) then return end

	hookReagentButton(slot.Button)
	updateReagentButton(slot.Button)
end

local updateForm = function(form, skipOutput)
	if(not form) then return end

	if(not skipOutput) then
		updateOutput(form)
	end

	if(form.reagentSlotPool) then
		for slot in form.reagentSlotPool:EnumerateActive() do
			updateSlot(slot)
		end
	end

	if(form.salvageSlot and form.salvageSlot.Button) then
		updateSlot(form.salvageSlot)
	end
	if(form.enchantSlot and form.enchantSlot.Button) then
		updateSlot(form.enchantSlot)
	end
end

local doHook = function()
	if(not hookTemplates and Professions and Professions.SetupOutputIcon) then
		hooksecurefunc(Professions, 'SetupOutputIcon', function(outputIcon, _, outputItemInfo)
			if(_E and outputIcon) then
				applyItemGlow(outputIcon, outputItemInfo and (outputItemInfo.hyperlink or outputItemInfo.itemID))
			end
		end)

		if(ProfessionsReagentSlotButtonMixin) then
			if(ProfessionsReagentSlotButtonMixin.SetReagent) then
				hooksecurefunc(ProfessionsReagentSlotButtonMixin, 'SetReagent', function(btn, reagent)
					if(_E) then updateReagentButton(btn, reagent) end
				end)
				hookedMixinSetReagent = ProfessionsReagentSlotButtonMixin.SetReagent
			end
			if(ProfessionsReagentSlotButtonMixin.Clear) then
				hooksecurefunc(ProfessionsReagentSlotButtonMixin, 'Clear', function(btn)
					if(_E) then applyItemGlow(btn, nil) end
				end)
			end
			if(ProfessionsReagentSlotButtonMixin.Init) then
				hooksecurefunc(ProfessionsReagentSlotButtonMixin, 'Init', function(btn)
					if(_E) then applyItemGlow(btn, nil) end
				end)
			end
		end

		hookTemplates = true
	end

	local form = ProfessionsFrame and ProfessionsFrame.CraftingPage and ProfessionsFrame.CraftingPage.SchematicForm
	if(form and not hookForm) then
		if(form.Init) then
			hooksecurefunc(form, 'Init', function(f)
				if(_E) then updateForm(f, hookTemplates) end
			end)
		end

		hookForm = true

		if(_E and ProfessionsFrame:IsShown()) then
			updateForm(form)
		end
	end

	return hookForm and hookTemplates
end

local function ADDON_LOADED(self, event, addon)
	if(addon == 'Blizzard_Professions' or addon == 'Blizzard_ProfessionsTemplates') then
		if(doHook()) then
			self:UnregisterEvent(event, ADDON_LOADED)
		end
	end
end

local function TRADE_SKILL_SHOW(self)
	local wasHooked = hookForm
	if(doHook()) then
		self:UnregisterEvent('ADDON_LOADED', ADDON_LOADED)
	end

	if(wasHooked) then
		local form = ProfessionsFrame and ProfessionsFrame.CraftingPage and ProfessionsFrame.CraftingPage.SchematicForm
		if(form and _E) then
			updateForm(form)
		end
	end
end

local update = function(self)
	local form = ProfessionsFrame and ProfessionsFrame.CraftingPage and ProfessionsFrame.CraftingPage.SchematicForm
	if(form and (ProfessionsFrame:IsShown() or not _E)) then
		updateForm(form)
	end
end

local enable = function(self)
	_E = true

	self:RegisterEvent('TRADE_SKILL_SHOW', TRADE_SKILL_SHOW)

	if(not doHook()) then
		self:RegisterEvent('ADDON_LOADED', ADDON_LOADED)
	end
end

local disable = function(self)
	_E = nil

	self:UnregisterEvent('ADDON_LOADED', ADDON_LOADED)
	self:UnregisterEvent('TRADE_SKILL_SHOW', TRADE_SKILL_SHOW)
end

Glow:RegisterPipe('tradeskill', enable, disable, update, L.PIPE_TRADESKILL_NAME, L.PIPE_TRADESKILL_DESC)