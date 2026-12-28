# NativeSkin

**Modernize Blizzard's UI without replacing it.**

NativeSkin is an optional appearance addon for [NativeSuite](https://github.com/buelbuel/NativeSuite) on World of Warcraft: Forever.

**Development build.** You can save a global theme and see which addons have registered. The released NativeSuite 1.4 addons still use their own settings. None register yet, so changing themes in this build has no visible effect on them or on Blizzard artwork.

## Try it in Forever

1. Copy the inner `NativeSkin` folder into `Interface/AddOns`. Check that `NativeSkin/NativeSkin.toc` is directly inside AddOns.
2. Enable NativeSkin and reload. Open **Settings → AddOns → NativeSuite → NativeSkin** or type `/nskin`.
3. Choose an appearance. Native is the default. Reload to check that the choice persists. The setting is account-wide.
4. Use **Participating addons** to see registered names in chat. With the current releases, expect **None registered**.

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
