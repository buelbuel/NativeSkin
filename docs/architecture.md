# NativeSuite 2.0 — product architecture

NativeSkin implements the settings group and version 1 appearance provider. The rest of the hierarchy and all consumer integrations are planned.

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

Open **Settings → AddOns → NativeSuite → NativeSkin** with `/nskin`. Only participating products add pages. Existing releases keep their separate categories and commands.

Each adopting product can include [SuiteSettings.lua](../NativeSkin/SuiteSettings.lua) locally and call `ns.RegisterSuitePage(productName, build)` when ready. The first caller registers NativeSuite. The session-only global `NativeSuiteSettingsV1` holds the root, its layout, registration flag and pages by product name. Calling twice returns the same page and runs `build(page, layout)` once. The helper works independently of the appearance provider. No product loads another.

NativeInterface can attach each module to its product page with `Settings.RegisterVerticalLayoutSubcategory(page, title)`. Keep direct navigation via `/ni options` and the product page. Forever can show all three levels, but its Settings search skips grandchildren. See the [source review](forever.md).

## Appearance ownership and precedence

Each standalone addon retains its local saved appearance preferences and rendering implementation. NativeSkin is an optional appearance provider, not an addon-local renderer replacement.

| NativeSkin state | Effective appearance |
| --- | --- |
| Missing or disabled | Each addon uses its own saved appearance; Blizzard remains unmodified by NativeSkin |
| Enabled, Native | Native in all participating addons; original Blizzard artwork |
| Enabled, Minimal | Minimal in all participating addons; selected Blizzard elements receive Minimal skins |
| Enabled, Modern | Modern in all participating addons; selected Blizzard elements receive Modern skins |

Never write the global theme into another addon's saved variables or simulate settings clicks to apply it. Compute effective appearance separately from local preference. While managed, local appearance controls should clearly say "Managed by NativeSkin" and not falsely suggest they change the active skin. Nonappearance settings remain editable: layout, enablement, docking, visibility, data options, bindings, timing, range indicators and similar behavior.

When NativeSkin is disabled through Blizzard addon management and the UI is reloaded, participating addons restore their independently saved preferences. No special migration or reset is needed. A theme change should apply live where safely possible, otherwise defer until combat ends or clearly request a reload. Native is the default.

## Optional appearance contract v1

[Provider.lua](../NativeSkin/Provider.lua) publishes `NativeSkin.apiVersion == 1` when the file loads. The only persisted field it writes is the account-wide `NativeSkinDB.theme`. Invalid or missing choices revert to `"native"`.

- `NativeSkin:GetTheme()` returns the last activated ID or `nil` before activation. Activation requires saved variables, login and no combat lockdown. During combat the dropdown saves the latest request and the active ID stays unchanged until `PLAYER_REGEN_ENABLED`.
- `NativeSkin:RegisterConsumer(addonID, applyAppearance)` accepts a nonempty string and a function. It returns false for invalid arguments. A stable addon ID gets one callback. The same function registers once, and a replacement takes its place. A ready provider can call it synchronously before returning true.
- The callback gets only `"native"`, `"minimal"` or `"modern"`. Delivery happens once on registration or activation and on subsequent changes. Returning to the original choice during combat needs no redraw. Errors go to the client error handler and do not stop other consumers. Registration status counts listeners, regardless of rendering success.

### Consumer discovery

Initialize local settings and the renderer first. Use the local appearance until a supported ID arrives. Check for a compatible provider immediately. If absent, listen for `ADDON_LOADED` with the exact addon name `NativeSkin`, then repeat the check and unregister the listener. The provider publishes its methods before that event, so both handler orders work. No dependency or polling is needed. A late module can read its product's current effective theme when it initializes.

For example, the following consumer-side pattern assumes the addon has already rendered its local appearance and defines `RenderAppearance` and `localAppearance`. It is not installed into the existing products.

```lua
local addonID = ...
local supported = { native = true, minimal = true, modern = true }
local override
local function ApplyAppearance(id)
    override = supported[id] and id or nil
    RenderAppearance(override or localAppearance)
end

local function Connect()
    local provider = NativeSkin
    if type(provider) == "table" and provider.apiVersion == 1
        and type(provider.RegisterConsumer) == "function" then
        provider:RegisterConsumer(addonID, ApplyAppearance)
    end
end

if NativeSkin then
    Connect()
else
    local listener = CreateFrame("Frame")
    listener:RegisterEvent("ADDON_LOADED")
    listener:SetScript("OnEvent", function(self, event, name)
        if name ~= "NativeSkin" then return end
        self:UnregisterEvent(event)
        Connect()
    end)
end
```

Use a stable product folder name for `addonID`. Reuse the effective appearance for future renders. Never pass prices, unit data, secret values or protected attributes to the provider. Each product remains responsible for safety inside its renderer. Disabling NativeSkin and reloading clears the session override automatically.

## One cosmetic owner per region

NativeSkin supplies theme intent. NativeEconomy, NativeVersus and NativeInterface own their existing frames and controlled Blizzard regions and render the theme themselves. NativeSkin directly skins only Blizzard regions not already owned by a participating module. For an overlapping region, ownership must be explicit, resolved once after load and independent of theme. If an enhancement module is absent, NativeSkin may skin the unmodified Blizzard region only where a dedicated safe implementation exists.

Do not let two addons hide, recolor or restore the same region concurrently. Avoid global hooks that unintentionally affect other addon frames. No automatic third-party addon skinning in initial scope.

## Scope constraints

Never replace bags, unit frames, auction house, action bars, cooldown manager, combat meter, quest tracker, map or Edit Mode with custom equivalents merely for appearance. Preserve Blizzard's controls, secure interactions, data providers, event processing, layout and accessibility. NativeSkin is a cosmetic layer, not a UI-replacement suite.

NativeEconomy's archived feature/market and feature/profit branches remain archived. No economy feature revival or PvP feature expansion belongs in NativeSkin work.
