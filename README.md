# Glow

Make your shiny items... glow in the dark!

**Glow** is a lightweight World of Warcraft Forever (`1.60.1`, Interface `16001`) addon that adds item-quality colored glowing borders to item icons across Blizzard UI frames.

## Features

- **14 Supported Item Frames**:
  - **Bags**: Individual bags and Combined Bags
  - **Baganator**: Bags, Bank, and Guild Bank via Baganator's official corner widget API
  - **Bagnon**: Optional Bagnon support (disabled by default in `/glow`; replaces Bagnon's built-in glow when enabled)
  - **BetterBags**: Bags and Bank via BetterBags' `ItemFrame` module (enabled by default; replaces BetterBags' built-in quality border while enabled)
  - **Bank**: Character Bank and Account Bank
  - **Character Sheet**: Equipped gear, Ammo, and Ranged slots (automatically yields to Fizzle if enabled)
  - **Equipment Flyout**: Equipment manager slot flyouts
  - **Guild Bank**
  - **Inspect Frame**
  - **Loot Window**
  - **Mail**: Inbox, Open Mail, and Send Mail attachments
  - **Merchant & Buyback**
  - **Trade Window**
  - **Professions**: Crafted recipe output and reagent slots
- **Native Blizzard Settings**: Configure enabled frames, filters, quality threshold (`Filter: Quality`), and per-quality RGB colors (`Colors`) under **Options -> AddOns -> Glow**, with full controller / `SmartNavigation` and `Defaults` support.
- **Slash Command**: `/glow` opens the Glow settings category (disabled during combat lockdown).

## Installation

Extract or copy the addon folder into your World of Warcraft Forever `Interface/AddOns/` directory so the folder name matches `Glow.toc`:

```text
Interface/AddOns/Glow/Glow.toc
```

## Credits

Updated and maintained for WoW Forever by **Bruners**, based on **Haste**'s original `oGlow` addon (see `LICENSE`).
