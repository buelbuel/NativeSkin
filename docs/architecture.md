# NativeSuite 2.0 — product architecture

Status: proposed design, 24 December 2026. No runtime changes are approved by this document.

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
│   └── World Map (planned)
└── NativeSkin
```

All four addon products have independent repositories, versions, ZIPs and enablement. NativeInterface keeps separately enabled modules. World Map is a proposed future functional module, not part of the current release and not a prerequisite for NativeSkin.

- NativeEconomy owns market data, price charts, transactions, wealth, native AH and bag integration and its optional companion.
- NativeVersus owns enemy raid-frame awareness, available PvP data, stable unit bindings and match history.
- NativeInterface owns functional improvements to native systems. It does not become an alternative UI engine.
- NativeSkin owns the global appearance choice and skins otherwise unmodified Blizzard UI. It does not own addon business logic or combat data.

## Settings hierarchy

Target Blizzard Settings → AddOns → NativeSuite, with pages for installed and enabled products and NativeInterface module subpages. NativeSkin offers the global Native / Minimal / Modern selector and concise status of its participating addons. Prefer native settings controls and existing slash commands, including /ni options and /ne. A new /nskin command may open the appearance page.

A shared root category is a logical grouping, not a dependency. Investigate actual Forever Settings APIs and category registration/lookup before implementation. Prefer an idempotent shared root registration helper used by whichever participating addon loads first. Keep the category handle in a tiny versioned suite namespace; register each child once and tolerate missing products. If native APIs do not support the desired nested structure, use the closest supported grouping without replacing Blizzard Settings. Do not invent category APIs. A mandatory NativeCore addon is explicitly not approved.

## Appearance ownership and precedence

Each standalone addon retains its local saved appearance preferences and rendering implementation. NativeSkin is an optional appearance provider, not an addon-local renderer replacement.

| NativeSkin state | Effective appearance |
| --- | --- |
| Missing or disabled | Each addon uses its own saved appearance; Blizzard remains unmodified by NativeSkin |
| Enabled, Native | Native in all participating addons; original Blizzard artwork |
| Enabled, Minimal | Minimal in all participating addons; selected Blizzard elements receive Minimal skins |
| Enabled, Modern | Modern in all participating addons; selected Blizzard elements receive Modern skins |

Never write the global theme into another addon's saved variables or simulate settings clicks to apply it. Compute effective appearance separately from local preference. While managed, local appearance controls should clearly say "Managed by NativeSkin" and not falsely suggest they change the active skin. Nonappearance settings remain editable: layout, enablement, docking, visibility, data options, bindings, timing, range indicators and similar behavior.

When NativeSkin is disabled through Blizzard addon management and the UI is reloaded, participating addons restore their independently saved preferences. No special migration or reset is needed. A theme change should apply live where safely possible, otherwise defer until combat ends or clearly request a reload. Initial default: Native, consistent with the current suite; confirm before implementation if a different default is desired.

## Integration contract (proposed, not implemented)

Use a tiny optional contract, not a framework. Illustrative Lua interface names below are design proposals, not existing APIs:

```lua
-- Optional provider
NativeSkin:GetTheme() -- "native", "minimal", or "modern"
NativeSkin:RegisterConsumer(addonID, applyAppearance)

-- Consumer, conceptually
local effective = providerTheme or localSavedAppearance
applyAppearance(effective)
```

The exact handshake must support either load order, optional dependencies only, late-loaded modules, a provider already present when a consumer initializes, consumers absent or disabled, and repeated registration without duplicate callbacks. Use normal addon loading events or a minimal discovery handshake. Register only static theme callbacks; never transmit unit data, pricing, secret values or protected attributes. Consumers validate supported theme IDs, apply existing renderers idempotently and gracefully fall back to local appearance when no compatible provider is present. One consumer failure must not block other addons. Theme notifications occur on changes, not every frame.

NativeSkin may declare an optional dependency to improve ordering where justified, but no circular required dependency and no requirement to install all addons. Each standalone product remains fully usable without NativeSkin.

## One cosmetic owner per region

NativeSkin supplies theme intent. NativeEconomy, NativeVersus and NativeInterface own their existing frames and controlled Blizzard regions and render the theme themselves. NativeSkin directly skins only Blizzard regions not already owned by a participating module. For an overlapping region, ownership must be explicit, resolved once after load and independent of theme. If an enhancement module is absent, NativeSkin may skin the unmodified Blizzard region only where a dedicated safe implementation exists.

Do not let two addons hide, recolor or restore the same region concurrently. Avoid global hooks that unintentionally affect other addon frames. No automatic third-party addon skinning in initial scope.

## Scope constraints

Never replace bags, unit frames, auction house, action bars, cooldown manager, combat meter, quest tracker, map or Edit Mode with custom equivalents merely for appearance. Preserve Blizzard's controls, secure interactions, data providers, event processing, layout and accessibility. NativeSkin is a cosmetic layer, not a UI-replacement suite.

NativeEconomy's archived feature/market and feature/profit branches remain archived. No economy feature revival or PvP feature expansion belongs in NativeSkin work.
