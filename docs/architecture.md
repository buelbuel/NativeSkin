# NativeSuite 2.0 — product architecture

This repository documents NativeSkin’s side of the [NativeSuite 2.0 architecture](https://github.com/buelbuel/NativeSuite/blob/milestone/nativesuite-2/docs/architecture.md). All four products implement the same settings hierarchy and appearance contract directly.

## Product boundaries

NativeSuite is the umbrella brand, repository index and shared settings hierarchy, not an installable UI replacement or mandatory runtime.

```text
NativeSuite
├── NativeEconomy
├── NativeVersus
├── NativeInterface
│   ├── Action Bars
│   ├── Damage Meter
│   ├── Minimap
│   ├── Swing Timer
│   └── World Map
└── NativeSkin
```

All four addon products have independent repositories, versions, ZIPs and enablement. NativeInterface keeps separately enabled modules. The recovered World Map module owns its original-canvas navigation and frame artwork. NativeSkin only supplies the theme.

- NativeEconomy owns market data, price charts, transactions, wealth, native AH and bag integration and its optional companion.
- NativeVersus owns enemy raid-frame awareness, available PvP data, stable unit bindings and match history.
- NativeInterface owns functional improvements to native systems. It does not become an alternative UI engine.
- NativeSkin owns the global appearance choice and skins otherwise unmodified Blizzard UI. It does not own addon business logic or combat data.

## Settings hierarchy

Open **Settings → AddOns → NativeSuite → NativeSkin** with `/nskin`. Each product calls its local `ns.RegisterSuitePage(build)`. The first caller creates the NativeSuite root. The others attach their own pages to the shared handle. NativeInterface registers its modules under its own page. See the [Forever source review](forever.md) for navigation and search limits.

## Appearance ownership and precedence

Each standalone addon retains its local saved appearance preferences and rendering implementation. NativeSkin is an optional appearance provider, not an addon-local renderer replacement.

| NativeSkin state | Effective appearance |
| --- | --- |
| Missing or disabled | Each addon uses its own saved appearance; Blizzard remains unmodified by NativeSkin |
| Enabled, Native | Native in all participating addons; original Blizzard artwork |
| Enabled, Minimal | Minimal in all participating addons; selected Blizzard elements receive Minimal skins |
| Enabled, Modern | Modern in all participating addons; selected Blizzard elements receive Modern skins |

Never write the global theme into another addon's saved variables or simulate settings clicks to apply it. Compute effective appearance separately from local preference. While managed, local appearance controls show the effective choice with a NativeSkin suffix and remain read-only. Keep proxy names and defaults static. Nonappearance settings remain editable: layout, enablement, docking, visibility, data options, bindings, timing, range indicators and similar behavior.

When NativeSkin is disabled through Blizzard addon management and the UI is reloaded, participating addons restore their independently saved preferences. No special migration or reset is needed. A theme change should apply live where safely possible, otherwise defer until combat ends or clearly request a reload. Native is the default.

## Optional appearance contract v1

[Provider.lua](../NativeSkin/Provider.lua) publishes `NativeSkin.apiVersion == 1` when the file loads. The only persisted field it writes is the account-wide `NativeSkinDB.theme`. Invalid or missing choices revert to `"native"`.

- `NativeSkin:GetTheme()` returns the last activated ID or `nil` before activation. Activation requires saved variables, login and no combat lockdown. During combat the dropdown saves the latest request and the active ID stays unchanged until `PLAYER_REGEN_ENABLED`.
- `NativeSkin:RegisterConsumer(addonID, applyAppearance)` accepts a nonempty string and a function. It returns false for invalid arguments. A stable addon ID gets one callback. The same function registers once, and a replacement takes its place. A ready provider can call it synchronously before returning true.
- The callback gets only `"native"`, `"minimal"` or `"modern"`. Delivery succeeds after the callback returns without an error or explicit false. A failed delivery invalidates the previous success. The same registration can retry, as can the Retry button. Repeated successful registrations skip rendering. Returning to the original choice during combat needs no redraw. Errors go to the client error handler and do not stop other consumers. The participant list distinguishes registered, applied and failed states.

### Consumer discovery

NativeEconomy, NativeVersus and NativeInterface use Forever’s `EventUtil.ContinueOnAddOnLoaded` to register one function per product with NativeSkin when available. They apply the local choice until the first valid global theme arrives. Each product computes the effective ID in its own SuiteSettings.lua and calls its own `ApplyAppearance(theme)`. Lazy windows read the same in-memory ID. A managed dropdown shows the active choice, rejects local writes and preserves the local preference on reset. Functional controls stay editable.

## One cosmetic owner per region

NativeSkin supplies theme intent. NativeEconomy, NativeVersus and NativeInterface own their existing frames and controlled Blizzard regions and render the theme themselves. NativeSkin directly skins only Blizzard regions not already owned by a participating module. For an overlapping region, ownership must be explicit, resolved once after load and independent of theme. If an enhancement module is absent, NativeSkin may skin the unmodified Blizzard region only where a dedicated safe implementation exists.

Do not let two addons hide, recolor or restore the same region concurrently. Avoid global hooks that unintentionally affect other addon frames. No automatic third-party addon skinning in initial scope.

## Scope constraints

Never replace bags, unit frames, auction house, action bars, cooldown manager, combat meter, quest tracker, map or Edit Mode with custom equivalents merely for appearance. Preserve Blizzard's controls, secure interactions, data providers, event processing, layout and accessibility. NativeSkin is a cosmetic layer, not a UI-replacement suite.

NativeEconomy's archived feature/market and feature/profit branches remain archived. No economy feature revival or PvP feature expansion belongs in NativeSkin work.
