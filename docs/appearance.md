# Appearance system

The current [NativeSuite visual specification](https://github.com/buelbuel/NativeSuite/blob/main/docs/ui-style.md) is the baseline. This document proposes extending it from two themes to three; do not silently change the released 1.4 palette or claim the existing addons support Minimal already.

## Native

Use original Forever artwork, textures, icons, frames and controls. For full windows, use actual Combined Backpack / PortraitFrameFlatTemplate characteristics, not a black rectangle. Preserve portrait, title, close button, native tabs, search fields and scroll controls. For raid frames preserve authentic dimensions, range fading and native selection language. Functional module behavior remains active.

## Minimal

Remove unnecessary decorative artwork and borders. Use borderless icons, restrained typography, text-led navigation, transparent or reduced backgrounds and no ornamental accents. This is intentionally lighter than Modern. Keep sufficient contrast for numbers, names, tooltips and complex windows; transparency must not make game-world text interfere with reading. Preserve usable hit areas, hover/pressed/disabled feedback, item quality borders where meaningful, selection, range and cooldown information. Do not make protected controls invisible or unclickable.

## Modern

Retain the successful compact charcoal NativeSuite 1.4 direction: square edges, dark integrated surfaces, small fonts, restrained gold accent, coherent tabs and controls. Avoid generic grey outlined desktop buttons, protruding close controls, detached tabs, large headings, excessive padding, heavy borders and gradients.

Existing suite baseline tokens:

| Token | Hex |
| --- | --- |
| Surface | #161719 |
| Border | #08090B |
| Header | #202226 |
| Control | #26282D |
| Input | #101114 |
| Text | #E6E8EB |
| Muted | #A9ADB3 |
| Accent | #D4B878 |
| Focus | #A6D9D9 |

Use these as the starting point; review actual current addon values before implementation. Any palette refinements must be coordinated and documented. Use one physical pixel where the client safely supports it, otherwise one UI unit; approximately four-unit internal spacing and compact controls where layout permits. Preserve item quality, class, weapon, resource, currency and chart-series semantics. Maintain numeric alignment, hover and selection states. Do not change actual health or range to achieve a visual effect.

## Component matrix

| Element | Native | Minimal | Modern |
| --- | --- | --- | --- |
| Action Bars | Original artwork | Borderless icons | Square icons, thin neutral edge |
| Damage Meter | Original header/background | Transparent, optional headerless | Compact charcoal header and panel |
| Minimap | Native artwork on existing module shape | No decorative edge | Thin dark edge |
| Swing Timer | Native bevel | Reduced decoration | Flat slim track |
| World Map (planned) | Original | Reduced decoration | Flat surfaces where safe |
| Economy windows | Authentic inventory style | Reduced borders; readable surfaces | Integrated charcoal panel and navigation |
| Enemy raid frames | Native raid appearance | Reduced decoration, range opacity | Thin neutral edge, flat health presentation where allowed |
| Micro Menu / Bag Bar | Original | Borderless, native icons | Thin edges, restrained feedback |
| Bags / Bank | Original | Reduced framing | Compact charcoal, native slots |
| Tooltips | Original | Reduced decoration | Flat, readable panel |
| Unit Frames | Original | Reduced decoration | Cleaner chrome where safe |
| Quest Tracker | Original | Reduced decoration | Subtle surfaces and headings |
| Other Blizzard windows | Original | Case-by-case | Case-by-case |

This is a target design, not a promise that every region can safely be styled. In particular Blizzard Damage Meter rows remain native in all themes: the reported secret specIconID taint path led to removal of row hooks in NativeInterface 3.4.2. Do not reintroduce row styling through a new owner. NativeInterface may keep its existing manual non-theme options; distinguish the global theme from local overrides and document any intentional exceptions.

## Renderer rules

Reuse frames and textures. Native restoration must restore the actual original appearance, not an approximation or duplicate overlay. Prefer narrowly scoped visual region changes, and use reload if safe restoration is not possible. No blanket recursive frame traversal, global texture replacements or replacement of protected widgets. Native Blizzard settings controls stay native. Use current game-provided assets and retain the actual interaction model.

Each component should be consistent in tone, not forced into one shape: a raid frame, compact action icon and large auction window have different purposes. No runtime UI toolkit is required. Shared visual tokens can remain small addon-local definitions, while NativeSkin supplies the selected theme ID.
