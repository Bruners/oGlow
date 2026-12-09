local _, ns = ...

local L = {
	CATEGORY_TITLE = "Glow",
	SUBCATEGORY_QUALITY = "Filter: Quality",
	SUBCATEGORY_COLORS = "Colors",

	SECTION_PIPES = "Item Frames",
	SECTION_ADDONS = "Addons",
	SECTION_FILTERS = "Filters",

	PIPE_BAGS_NAME = "Bag containers",
	PIPE_BAGS_DESC = "Highlight items in your backpack and bag frames.",

	PIPE_BAGANATOR_NAME = "Baganator",
	PIPE_BAGANATOR_DESC = "Highlight items in Baganator bag, bank, and guild bank frames.",

	PIPE_BAGNON_NAME = "Bagnon",
	PIPE_BAGNON_DESC = "Highlight items in Bagnon bag, bank, and guild bank frames (replaces Bagnon's built-in item glow while enabled).",

	PIPE_BETTERBAGS_NAME = "BetterBags",
	PIPE_BETTERBAGS_DESC = "Highlight items in BetterBags bag and bank frames (replaces BetterBags' built-in quality border while enabled).",

	PIPE_BANK_NAME = "Player bank frame",
	PIPE_BANK_DESC = "Highlight items in your character and account bank.",

	PIPE_CHAR_NAME = "Character frame",
	PIPE_CHAR_DESC = "Highlight equipped items on the Character sheet.",

	PIPE_CHAR_FLYOUT_NAME = "Character equipment flyout frame",
	PIPE_CHAR_FLYOUT_DESC = "Highlight items in the equipment manager flyout menu.",

	PIPE_GBANK_NAME = "Guild bank frame",
	PIPE_GBANK_DESC = "Highlight items in the Guild Bank.",

	PIPE_INSPECT_NAME = "Inspect frame",
	PIPE_INSPECT_DESC = "Highlight equipped items when inspecting another player.",

	PIPE_LOOT_NAME = "Loot frame",
	PIPE_LOOT_DESC = "Highlight items in the Loot window.",

	PIPE_MAIL_NAME = "Mail frame",
	PIPE_MAIL_DESC = "Highlight items in your Inbox, Open Mail, and Send Mail frames.",

	PIPE_MERCHANT_NAME = "Vendor frame",
	PIPE_MERCHANT_DESC = "Highlight items sold by vendors and in the Buyback tab.",

	PIPE_TRADE_NAME = "Trade frame",
	PIPE_TRADE_DESC = "Highlight items in the Trade window.",

	PIPE_TRADESKILL_NAME = "Profession frame",
	PIPE_TRADESKILL_DESC = "Highlight crafted outputs and reagents in the Professions frame.",

	FILTER_QUALITY_NAME = "Quality border",
	FILTER_QUALITY_DESC = "Adds a glowing border to item icons indicating their quality.",

	QUALITY_THRESHOLD_NAME = "Quality Threshold",
	QUALITY_THRESHOLD_DESC = "Controls the lowest item quality color that should be displayed.",

	COLOR_DESC_FORMAT = "Customize the glow border color for %s items.",

	OPTIONS_UNAVAILABLE = "Addon options are unavailable in this client state.",
	CANNOT_OPEN_IN_COMBAT = "Cannot open Glow settings while in combat.",
}

setmetatable(L, {
	__index = function(_, key)
		return key
	end,
})

ns.L = L
