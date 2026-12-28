# Forever source review and manual checks

Reviewed [Forever 1.60.1 build 71619](https://github.com/Gethe/wow-ui-source/tree/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns) and the products below. This is a source review. The live client still needs to confirm navigation, loading order and combat behavior.

## Settings findings

- [Settings registration](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_Settings_Shared/Blizzard_Settings.lua#L134-L200) exposes vertical categories, subcategories, proxy settings and opening by ID. [SettingsInbound](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_Settings_Shared/Blizzard_SettingsInbound.lua#L171-L189) assigns a separate layout to each child. Use the public functions. Do not edit Blizzard's category tables.
- [Category creation](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_Settings_Shared/Blizzard_Category.lua#L6-L19) allocates numeric IDs at runtime. Despite the parameter name in `Settings.GetCategory(name)`, [lookup compares IDs](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_Settings_Shared/Blizzard_CategoryList.lua#L285-L343). Cache the root handle for the session and use `page:GetID()` for navigation. Register the root once. Registering a later product's parented page refreshes the list without inserting another root.
- [The sidebar](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_Settings_Shared/Blizzard_CategoryList.lua#L357-L426) expands ancestors and recursively lists children. [Search](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_Settings_Shared/Blizzard_SettingsPanel.lua#L612-L648) checks only top-level categories and direct children. Keep module navigation available from NativeInterface even when module controls do not appear in search.
- [Generated API documentation](https://github.com/Gethe/wow-ui-source/tree/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_APIDocumentationGenerated) lists the addon name first for `ADDON_LOADED` (AddOnsDocumentation), `PLAYER_LOGIN` (SystemDocumentation), `IsLoggedIn` (PlayerScriptDocumentation), `InCombatLockdown` (RestrictedActionsDocumentation), and `PLAYER_REGEN_ENABLED` (UnitDocumentation). SettingsUtilDocumentation marks opening settings as restricted. Open only on user request outside combat. The [v1 handshake](architecture.md#optional-appearance-contract-v1) is addon code built on these events.

## Ownership and integration points

Each of the three products currently registers its own root and has the [NativeSuite 1.4 palette](https://github.com/buelbuel/NativeSuite/blob/main/docs/ui-style.md). None consumes NativeSkin. Only the settings and provider code run in this build.

| Owner and source reviewed | Region and integration boundary |
| --- | --- |
| [NativeEconomy 1.4.0](https://github.com/buelbuel/NativeEconomy/tree/f0020977ad843807c7ade901f1eec1e3bb6ee6ce/NativeEconomy) | Economy windows, charts, tooltip additions, auction integrations and bag launcher. Resolve the effective ID in Style.lua, Chart.lua and Core.lua. Keep the saved appearance proxy, docking, bag search positioning and data untouched. |
| [NativeVersus 0.1.0-alpha.12](https://github.com/buelbuel/NativeVersus/tree/f4c498b4a91c03ddf5c53dfe1bb2ce7f60bbf531/NativeVersus) | Enemy grid, objectives and history. Use the effective theme in UI.lua and Battleground.lua. Keep unit bindings, target behavior, range fading and the saved preference intact. |
| [NativeInterface 3.4.2](https://github.com/buelbuel/NativeInterface/tree/6456604d7b66e0dddc49a67aaa538bbbdff7f3af) | One product listener can inform loaded modules. Settings.lua applies presets via setters that persist values. Never invoke these presets for an override. |
| Action Bars | Owns action button artwork and automatic text treatment. Evaluate the existing borderless style for Minimal. Preserve manual text choices, indicators, geometry and bindings. |
| Damage Meter | Owns window header and background only. Resolve appearance on the live window settings and account for the header context menu. Blizzard always owns pooled rows, icons, breakdowns and combat values. |
| Minimap | Owns the border on the existing map shape. Keep geometry, docking and exclusions independent. |
| Swing Timer | Owns track, edge and fill artwork. Minimal needs its own reduced decoration. Preserve timing, placement and resource colors. |
| NativeSkin | Owns the provider and selector. Micro Menu and Bag Bar are future candidates. Later bag artwork must exclude NativeEconomy's launcher and search adjustments. Never take over missing modules automatically. |

World Map remains a proposed NativeInterface module. Blizzard owns all other regions until an individual skin has been reviewed.

## Manual checks in Forever

### Standalone build

1. Enable only NativeSkin with fresh settings. Verify one NativeSuite group, one NativeSkin page, Native selected and no participants. Check the root Open button, `/nskin` and Settings search for “Global appearance”.
2. Select Minimal, reload and reopen the page. Repeat for Modern. Reset the NativeSkin page to defaults and check Native after reload. Blizzard artwork should remain unchanged throughout.
3. Enable the current suite releases. Confirm their existing settings pages and appearances remain independent. NativeSkin should still show no participants. Check for Lua errors and blocked actions during combat and after returning to Edit Mode.

### When consumers are available

1. Check each product alone, then all together, with and without NativeSkin. Verify one shared root for adopters and one page per product. Open every NativeInterface module via the sidebar.
2. Check both loading orders and a late module. Confirm the saved global choice applies on first delivery. Re-registering the same callback should leave the count and appearance unchanged.
3. Start with distinct local preferences. Switch through all three themes, check “Managed by NativeSkin”, and exercise nonappearance controls. During combat, where Settings permits changes, verify only the final choice applies after lockdown.
4. Disable NativeSkin and reload. Confirm the original local preferences, including module-specific overrides, return. Exercise meter breakdowns, battleground transitions, bag controls and Edit Mode with Lua errors visible.
