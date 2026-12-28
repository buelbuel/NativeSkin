# NativeSkin

**Modernize Blizzard's UI without replacing it.**

NativeSkin is an optional appearance addon for [NativeSuite](https://github.com/buelbuel/NativeSuite) on World of Warcraft: Forever.

**NativeSuite 2.0 development build.** Install alone or with the matching NativeInterface, NativeEconomy and NativeVersus development builds. Each product keeps its own preference. The archived 1.4 releases predate this feature.

## Try it in Forever

1. Copy the inner `NativeSkin` folder into `Interface/AddOns`. Check that `NativeSkin/NativeSkin.toc` is directly inside AddOns.
2. Enable NativeSkin and reload. Open **Settings → AddOns → NativeSuite → NativeSkin** or type `/nskin`.
3. Choose an appearance. Native is the default. Reload to check that the choice persists. The setting is account-wide.
4. Use **Participating addons** to see registered names in chat. Expect **None registered** when running alone and three names with all matching products enabled.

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

See the [Forever source review and manual checks](docs/forever.md) for what has been verified and what still needs in-game testing.
