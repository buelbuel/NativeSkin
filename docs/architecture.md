# Retired architecture

The experiment combined a common Settings parent, optional appearance provider and theme notifications with cosmetic changes to Blizzard controls and windows. Its maintenance cost and regressions outweighed the benefit of a single appearance choice. The precise origin of the reported protected action failure remains unknown.

The code in `NativeSkin/` is retained unchanged for historical review. Its registration and callback contract is retired. Active products own independent Blizzard Settings categories, local preferences and rendering. There is no successor provider.

[Historical technical design](https://github.com/buelbuel/NativeSkin/blob/e705b5337f97509f3e413283daececa459a405dc/docs/architecture.md) · [Current architecture](https://github.com/buelbuel/NativeSuite/blob/stabilization/independent-addons/docs/architecture.md)
