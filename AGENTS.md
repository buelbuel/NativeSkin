# NativeSkin development instructions

- Read README.md and docs/architecture.md, docs/appearance.md and docs/roadmap.md. Also read [NativeSuite AGENTS.md](https://github.com/buelbuel/NativeSuite/blob/main/AGENTS.md) and its current visual specification.
- Coordinate first-party implementation directly across NativeSkin, NativeInterface, NativeEconomy, NativeVersus and NativeSuite. Read the canonical NativeSuite docs/architecture.md and docs/ui-style.md. Products own their renderers and register their own settings. No adapters, monkey patches or synthetic controls.
- Support only current World of Warcraft: Forever. NativeSkin is optional; existing NativeSuite addons remain independently installable.
- Cosmetic changes only. Prefer Blizzard templates, actual game-provided artwork and existing controls; do not replace systems, secure handlers, protected attributes or combat data.
- Keep the appearance contract tiny, optional and load-order independent. Preserve local saved settings; global appearance is an effective override, not a destructive write.
- No mandatory core, generic UI framework, dependencies, legacy compatibility or migration frameworks. Keep ownership of every visual region clear.
- No restricted-value workarounds, pooled damage-meter row hooks, background polling or permanent OnUpdate. Defer protected changes and omit unsafe skins.
- No GitHub Actions, CI/CD, automated test suites, test harnesses or benchmarks. Owner tests manually in live Forever. Ordinary syntax and packaging inspection are appropriate once implementation exists.
- Keep versions independent. Publish matching installable ZIPs on GitHub Releases when requested; never commit generated ZIPs or binaries. No historical release repair.
- Keep eventual CurseForge summary, description and user-provided artwork in curseforge/; exclude documentation and promotional assets from installable ZIPs. Do not fabricate screenshots.
- Keep NativeEconomy’s feature/market and feature/profit archived. Do not edit historical releases.
