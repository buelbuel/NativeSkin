# NativeSkin

**Modernize Blizzard's UI without replacing it.**

NativeSkin is the proposed optional appearance addon for [NativeSuite](https://github.com/buelbuel/NativeSuite), targeting World of Warcraft: Forever.

It will provide a single Native / Minimal / Modern appearance selection for installed NativeSuite addons and selected Blizzard interface elements. It will not replace Blizzard's interface, combat systems, inventory, Edit Mode or interaction handlers.

**Status: design specification only.** No installable addon or release exists yet. NativeSuite 1.4 remains unchanged.

## NativeSuite

- [NativeEconomy](https://github.com/buelbuel/NativeEconomy) — economy, auction house and price history.
- [NativeVersus](https://github.com/buelbuel/NativeVersus) — battleground awareness.
- [NativeInterface](https://github.com/buelbuel/NativeInterface) — functional UI enhancements: Action Bars, Damage Meter, Minimap, Swing Timer, and proposed World Map.
- NativeSkin — optional suite-wide appearance control and cosmetic Blizzard skins.

All addons remain independently installable. NativeSkin is not a mandatory core dependency.

## Appearance

| Theme | Direction |
| --- | --- |
| Native | Authentic Blizzard artwork and native controls |
| Minimal | Borderless, reduced decoration and controlled transparency |
| Modern | Compact opaque charcoal surfaces, thin edges and restrained gold accents |

When NativeSkin is enabled, its active theme takes precedence over local appearance preferences in participating addons. It does not overwrite those preferences. Disabling NativeSkin and reloading restores independent appearance settings and leaves Blizzard UI unmodified by NativeSkin.

## Specification

- [Architecture and settings](docs/architecture.md)
- [Visual system and ownership](docs/appearance.md)
- [Implementation roadmap and safety](docs/roadmap.md)
- [Development rules](AGENTS.md)

The specification describes intended behavior, not verified Forever API capabilities.
