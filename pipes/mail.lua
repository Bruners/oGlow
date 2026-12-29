local _, ns = ...
local Glow = ns.Glow
local L = ns.L

local _E
local hook
local hookSendInstalled = false
local stack = {}
local sendButtons = {}
local inboxButtons = {}
local openButtons = {}

local send = function(self, fromHook)
	if(not SendMailFrame) then return end
	if(_E) then
		local visible = SendMailFrame:IsShown() or (fromHook and MailFrame and MailFrame:IsShown())
		if(not visible) then return end
	end

	for i=1, ATTACHMENTS_MAX_SEND or 12 do
		local slotLink = _E and GetSendMailItemLink(i)
		local slotFrame = sendButtons[i]
		if(not slotFrame) then
			slotFrame = (SendMailFrame.SendMailAttachments and SendMailFrame.SendMailAttachments[i]) or _G["SendMailAttachment"..i]
			sendButtons[i] = slotFrame
		end
		if(slotFrame) then
			Glow:CallFilters('mail', slotFrame, slotLink)
		end
	end
end

local inbox = function()
	if(not InboxFrame or (not InboxFrame:IsShown() and _E)) then return end

	local numItems = GetInboxNumItems()
	local perPage = INBOXITEMS_TO_DISPLAY or 7
	local index = (((InboxFrame.pageNum or 1) - 1) * perPage) + 1

	for i=1, perPage do
		local slotFrame = inboxButtons[i]
		if(not slotFrame) then
			slotFrame = _G["MailItem"..i.."Button"]
			inboxButtons[i] = slotFrame
		end
		if(slotFrame) then
			if(_E and index <= numItems) then
				local _, _, _, _, _, _, _, itemCount, _, _, _, _, _, _, firstItemLink = GetInboxHeaderInfo(index)
				if(not itemCount or itemCount == 0) then
					Glow:CallFilters('mail', slotFrame, nil)
				elseif(itemCount == 1 and firstItemLink) then
					Glow:CallFilters('mail', slotFrame, firstItemLink)
				else
					for j=1, ATTACHMENTS_MAX_RECEIVE or 16 do
						local attachLink = GetInboxItemLink(index, j)
						if(attachLink) then
							table.insert(stack, attachLink)
							if(#stack >= itemCount) then break end
						end
					end

					Glow:CallFilters('mail', slotFrame, unpack(stack))
					wipe(stack)
				end
			else
				Glow:CallFilters('mail', slotFrame, nil)
			end
		end

		index = index + 1
	end
end

local letter = function()
	if(not InboxFrame or not OpenMailFrame or (not OpenMailFrame:IsShown() and _E)) then return end

	local mailID = InboxFrame.openMailID
	for i=1, ATTACHMENTS_MAX_RECEIVE or 16 do
		local slotFrame = openButtons[i]
		if(not slotFrame) then
			slotFrame = _G["OpenMailAttachmentButton"..i]
			openButtons[i] = slotFrame
		end
		if(slotFrame) then
			local itemLink = (_E and mailID) and GetInboxItemLink(mailID, i)
			Glow:CallFilters('mail', slotFrame, itemLink)
		end
	end
end

local update = function(self)
	send(self)
	inbox()
	letter()
end

local hookLetter = function(...)
	if(_E) then return letter(...) end
end

local hookInbox = function(...)
	if(_E) then return inbox(...) end
end

local hookSend = function(...)
	if(_E) then return send(Glow, true) end
end

local enable = function(self)
	_E = true

	if(not hook) then
		if(OpenMailFrame and OpenMailFrame.Update) then
			hooksecurefunc(OpenMailFrame, "Update", hookLetter)
		end
		if(InboxFrame and InboxFrame.Update) then
			hooksecurefunc(InboxFrame, "Update", hookInbox)
		end
		if(SendMailFrame_Update) then
			hooksecurefunc("SendMailFrame_Update", hookSend)
			hookSendInstalled = true
		end
		hook = true
	end

	if(not hookSendInstalled) then
		self:RegisterEvent('MAIL_SHOW', send)
		self:RegisterEvent('MAIL_SEND_INFO_UPDATE', send)
		self:RegisterEvent('MAIL_SEND_SUCCESS', send)
	end
end

local disable = function(self)
	_E = nil

	self:UnregisterEvent('MAIL_SHOW', send)
	self:UnregisterEvent('MAIL_SEND_INFO_UPDATE', send)
	self:UnregisterEvent('MAIL_SEND_SUCCESS', send)
end

Glow:RegisterPipe('mail', enable, disable, update, L.PIPE_MAIL_NAME, L.PIPE_MAIL_DESC)
