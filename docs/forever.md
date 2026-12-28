# Forever source review and manual checks

Reviewed [Forever 1.60.1 build 71619](https://github.com/Gethe/wow-ui-source/tree/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns) and the products below. This is a source review. The live client still needs to confirm navigation, loading order and combat behavior.

## Settings findings

- [Settings registration](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_Settings_Shared/Blizzard_Settings.lua#L134-L200) exposes vertical categories, subcategories, proxy settings and opening by ID. [SettingsInbound](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_Settings_Shared/Blizzard_SettingsInbound.lua#L171-L189) assigns a separate layout to each child. Use the public functions. Do not edit Blizzard's category tables.
- [Category creation](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_Settings_Shared/Blizzard_Category.lua#L6-L19) allocates numeric IDs at runtime. Despite the parameter name in `Settings.GetCategory(name)`, [lookup compares IDs](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_Settings_Shared/Blizzard_CategoryList.lua#L285-L343). Cache the root handle for the session and use `page:GetID()` for navigation. Register the root once. Registering a later product's parented page refreshes the list without inserting another root.
- [The sidebar](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_Settings_Shared/Blizzard_CategoryList.lua#L357-L426) expands ancestors and recursively lists children. [Search](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_Settings_Shared/Blizzard_SettingsPanel.lua#L612-L648) checks only top-level categories and direct children. Keep module navigation available from NativeInterface even when module controls do not appear in search.
- [Generated API documentation](https://github.com/Gethe/wow-ui-source/tree/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_APIDocumentationGenerated) lists the addon name first for `ADDON_LOADED` (AddOnsDocumentation), `PLAYER_LOGIN` (SystemDocumentation), `IsLoggedIn` (PlayerScriptDocumentation), `InCombatLockdown` (RestrictedActionsDocumentation), and `PLAYER_REGEN_ENABLED` (UnitDocumentation). SettingsUtilDocumentation marks opening settings as restricted. Open only on user request outside combat. The [v1 handshake](architecture.md#optional-appearance-contract-v1) is addon code built on these events.

## Ownership and integration points

The baseline sources were [NativeInterface 3.4.2](https://github.com/buelbuel/NativeInterface/tree/6456604d7b66e0dddc49a67aaa538bbbdff7f3af), [NativeEconomy 1.4.0](https://github.com/buelbuel/NativeEconomy/tree/f0020977ad843807c7ade901f1eec1e3bb6ee6ce) and [NativeVersus 0.1.0-alpha.12](https://github.com/buelbuel/NativeVersus/tree/f4c498b4a91c03ddf5c53dfe1bb2ce7f60bbf531). The coordinated builds replace independent category registration and write-through presets. See [ownership](architecture.md) and the [canonical specification](https://github.com/buelbuel/NativeSuite/blob/milestone/nativesuite-2/docs/ui-style.md).

[EventUtil.lua](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_SharedXML/EventUtil.lua#L67-L98) confirms immediate and delayed addon discovery and one-shot event callbacks. [Proxy settings](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_Settings_Shared/Blizzard_Setting.lua#L337-L362) support dynamic labels and defaults. The provider sends only a static theme ID.

## Blizzard artwork

- [Camelot Micro Menu](https://github.com/Gethe/wow-ui-source/tree/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_MicroMenu) supplies BorderArt and BackgroundArt. The shared button template keeps the idle background separate from the icon, pressed state and notification layers. Only the two container regions participate. Child artwork stays untouched.
- [Camelot bag buttons](https://github.com/Gethe/wow-ui-source/tree/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_MainMenuBarBagButtons) use a normal frame atlas separate from the icon, free-slot count and slot highlight. Only BagsBar.BorderArt and addon-owned decoration participate.
- [Container and bank templates](https://github.com/Gethe/wow-ui-source/tree/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_UIPanels_Game) define the Combined Backpack, ContainerFrameContainer.ContainerFrames and BankFrame. The outer background and NineSlice are separate from portraits, contents and buttons. Both bag layouts exist at startup. ContainerFrame_OnShow emits ContainerFrame.OpenBag. Coalesce that notification and BANKFRAME_OPENED to revisit inventory shells. World entry, relevant late loads, UI scale, display and Edit Mode layout changes refresh all known shells. Reuse per-frame textures and recalculate edge thickness outside combat.
- [Generated region API](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_APIDocumentationGenerated/SimpleRegionAPIDocumentation.lua) marks alpha as potentially secret. Skip restricted alpha values. Cache only readable original decoration opacity and restore it on Native. New art uses textures with no input handlers.

## Manual checks in Forever

### Standalone build

1. Enable only NativeSkin with fresh settings. Verify one NativeSuite group, one NativeSkin page, Native selected and no participants. Check the root Open button, `/nskin` and Settings search for “Global appearance”.
2. Select Minimal, reload and reopen the page. Repeat for Modern. Reset the NativeSkin page to defaults and check Native after reload. Verify Native restores each original surround without extra edges.
3. Check Micro Menu hover, pressed, disabled and notification states. Open bags by key and mouse. Check empty and occupied bag slots, counts, highlights, gamepad navigation and Edit Mode orientation.
4. Switch between combined and separate bags. Check portrait filters, search, sorting, item quality, drag/drop, locking, bank tabs and cost prompts. Repeat with NativeEconomy docked, including after reload and a UI scale change.

### Coordinated development builds

1. Check each product alone, then all together, with and without NativeSkin. Verify one shared root and one page per product. With all four enabled, check for exactly three registered consumers. Open every NativeInterface module via the sidebar.
2. Check both loading orders and a late module. Confirm the saved global choice applies on first delivery. Re-registering a successful callback should leave the count and appearance unchanged. If a render fails, verify the other participants update, the failed status appears in chat and Retry attempts that participant again.
3. Start with distinct local preferences. Switch through all three themes, check “Managed by NativeSkin”, and exercise nonappearance controls. During combat, where Settings permits changes, verify only the final choice applies after lockdown.
4. Disable NativeSkin and reload. Confirm the original local preferences, including manual module options, return. Exercise meter breakdowns, battleground transitions, bag controls and Edit Mode with Lua errors visible.
