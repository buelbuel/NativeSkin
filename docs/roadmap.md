# Implementation roadmap

Phase 1 source review is complete. A standalone NativeSkin build includes the provider and selector from Phase 2 for [manual verification](forever.md). Consumer integrations and Blizzard skins remain planned. No existing product or release has changed.

## Phase 1 — shared architecture

Inspect current repositories and current Forever FrameXML/API. Validate shared Settings root, nesting and optional provider handshake with actual supported APIs. Specify ownership for each existing module. Keep standalone use intact. Do not introduce NativeCore unless separately approved after proving the optional approach insufficient.

## Phase 2 — NativeSkin foundation

Implement the optional standalone addon, Native / Minimal / Modern selection, saved preference, global appearance provider and concise participation status. Integrate NativeEconomy, NativeVersus and NativeInterface with the provider. Add Minimal renderers deliberately, rather than equating Minimal with the current Modern preset. Verify loading orders, disabling and reloading, local preference preservation, absence of other addons and switching outside combat. No new functional modules.

## Phase 3 — small Blizzard skins

Start with Micro Menu and Bag Bar. They are the most obvious remaining mismatch when using the Modern action bars. Preserve icons, button states, tooltips, clicks, position, bag counts and Edit Mode where applicable. Add only visually necessary changes.

## Phase 4 — inventory and tooltips

Combined Backpack, individual bags if applicable, bank and tooltips. Reuse native controls, preserve slot quality, locked/quest/upgrade indicators, drag/drop, search, sort and highlights. Avoid recycled content and protected operations where unsafe.

## Phase 5 — sensitive HUD elements

Unit Frames, raid frames and Quest Tracker. Scope cosmetics only and prioritize safe static regions. Do not replace unit frames or intercept combat-data rendering. NativeVersus owns its own enemy grid. If a desired change causes taint, remove that integration rather than bypass secret values.

## Phase 6 — other Blizzard windows, only as needed

Character, spellbook, professions, auction house, map and additional windows may be evaluated individually. No commitment to skin every window. World Map functional enhancement belongs to NativeInterface as an independently approved module. Never turn visual completion into an obligation to replace Blizzard systems.

## Safety and performance

- Verify actual Forever source and APIs; secret-value and protection behavior can differ from other clients.
- Never inspect, compare, branch on, convert, cache or infer restricted values through unsupported methods. Do not replace secure handlers, action attributes, bindings, layout or data providers.
- Do not hook damage-meter pooled row setup/initialization, row style methods or ScrollBox callbacks to restyle combat entries. The previous specIconID taint warning is a specific known failure mode, not a challenge to work around.
- Keep window-level cosmetics out of native restricted-data update paths. Defer protected changes out of combat; when uncertain, leave the original region alone.
- No perpetual OnUpdate, whole-UI polling, indiscriminate hooks, duplicate textures or repeated full refreshes. Use relevant events, coalescing, lazy creation and idempotent application.
- Manual verification is performed by the owner in the actual game. Source/API inspection is not proof of taint-free behavior.

## Manual acceptance before release

Check all four products alone and together, with NativeSkin absent and enabled. Test local preferences before enabling, each global theme, theme changes and disabling plus reload. Ensure one NativeSuite settings group and no duplicate registrations where supported. Verify native functionality, UI scale, docking, bags, Edit Mode, keybinds, target selection, cooldowns, range opacity and tooltip behavior. Check combat, battleground transitions and meter breakdowns for Lua warnings or taint. Ensure non-native themes do not erase important status information.

## Delivery

The current NativeSuite 1.4 releases remain unchanged until a future coordinated milestone is approved. NativeSuite 2.0 is a working architectural milestone name, not a committed release date or synchronized addon version number. Each addon retains independent versioning. Once approved, coordinate the shared specification, documentation, release assets and CurseForge metadata across affected repositories. Publish only actual installable archives after source/build inspection; do not invent screenshots or claim live verification.

Out of scope: UI replacements, new data backends, mandatory core, third-party addon skins, CI/CD, automated test suites, compatibility frameworks, historical release repair, revived Market/Profit features and unrelated changes.
