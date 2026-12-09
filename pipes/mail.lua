local _, ns = ...
local Glow = ns.Glow
local L = ns.L

local _E
local hook
local stack = {}
local sendButtons = {}
local inboxButtons = {}
local openButtons = {}

local send = function(self)
	if(not SendMailFrame or (not SendMailFrame:IsShown() and _E)) then return end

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
				for j=1, ATTACHMENTS_MAX_RECEIVE or 16 do
					local attachLink = GetInboxItemLink(index, j)
					if(attachLink) then
						table.insert(stack, attachLink)
					end
				end

				Glow:CallFilters('mail', slotFrame, unpack(stack))
				wipe(stack)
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
	if(_E) then return send(Glow) end
end

local enable = function(self)
	_E = true

	self:RegisterEvent('MAIL_SHOW', send)
	self:RegisterEvent('MAIL_SEND_INFO_UPDATE', send)
	self:RegisterEvent('MAIL_SEND_SUCCESS', send)

	if(not hook) then
		if(OpenMailFrame and OpenMailFrame.Update) then
			hooksecurefunc(OpenMailFrame, "Update", hookLetter)
		end
		if(InboxFrame and InboxFrame.Update) then
			hooksecurefunc(InboxFrame, "Update", hookInbox)
		end
		if(SendMailFrame_Update) then
			hooksecurefunc("SendMailFrame_Update", hookSend)
		end
		hook = true
	end
end

local disable = function(self)
	_E = nil

	self:UnregisterEvent('MAIL_SHOW', send)
	self:UnregisterEvent('MAIL_SEND_INFO_UPDATE', send)
	self:UnregisterEvent('MAIL_SEND_SUCCESS', send)
end

Glow:RegisterPipe('mail', enable, disable, update, L.PIPE_MAIL_NAME, L.PIPE_MAIL_DESC)
