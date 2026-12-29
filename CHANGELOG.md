# Changelog

## v1.0.1 (2026-12-29)

### Performance
- Added an empty-slot fast path and generation-tracked per-button cache in `Glow:CallFilters` so unchanged and empty slots skip redundant quality lookups and border updates while still syncing border size for dynamic bag-addon resizing (`Baganator`, `Bagnon`, `BetterBags`) and retrying uncached items cleanly.
- Stopped the Character sheet pipe from re-running 19 slot updates on every cooldown/GCD (`BAG_UPDATE_COOLDOWN`) by switching to single-slot `PLAYER_EQUIPMENT_CHANGED` updates (with `UNIT_INVENTORY_CHANGED` scoped to ammo slot `0`).
- Eliminated redundant event + hook double-triggers in the Trade, Mail, Loot, and Professions pipes.
- Optimized Mail inbox scanning with `GetInboxHeaderInfo` to skip attachment loops on empty mail, pass single attachments directly, and stop early once all attachments are found.
- Optimized Guild Bank scanning with nested column/slot loops instead of per-slot `math.fmod`/`math.ceil` lookups.
- Scoped Inspect `PLAYER_TARGET_CHANGED` / `UNIT_INVENTORY_CHANGED` listeners to `InspectFrame` visibility, avoided `GetInventoryItemTexture` when links are already present, and capped missing-item polling at 10 seconds.
- Cached the `BetterBags` `ItemFrame` module reference, reused the `visited` table across refreshes, and skipped hidden decorations during active refreshes.
- Used `C_Item.IsItemDataCachedByID` in `Baganator` and `Professions` pipes to avoid redundant `C_Item.GetItemInfo` lookups and made `hookedButtons` weak-keyed in `Professions`.
- Updated `/glow` filter toggles to refresh only active pipes instead of disabled pipes.
- Replaced `coroutine.wrap` in `Glow.IterateFiltersOnPipe` with a lightweight closure iterator and hardened multi-listener event dispatch in `event.lua` with `securecallfunction`.

## v1.0.0 (2026-12-09)

### Added
- Initial release of **Glow** for World of Warcraft Forever (`1.60.1`, Interface `16001`), updated from Haste's `oGlow`.
- Support for 14 item frames: Bags (individual and combined), Baganator, Bagnon, BetterBags, Bank, Character sheet, Equipment Flyout, Guild Bank, Inspect, Loot, Mail, Merchant/Buyback, Trade, and Professions.
- Native Blizzard Settings panel (`/glow`) with per-frame toggles, filter toggles, quality threshold dropdown, and per-quality RGB color pickers.
