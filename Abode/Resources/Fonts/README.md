# Fonts

Two variable fonts, both under the [SIL Open Font License 1.1](https://openfontlicense.org):

| File | Family | License | Source |
| --- | --- | --- | --- |
| `CormorantGaramond-VF.ttf` | Cormorant Garamond | [OFL](CormorantGaramond-OFL.txt) | [google/fonts](https://github.com/google/fonts/tree/main/ofl/cormorantgaramond) |
| `Lora-VF.ttf` | Lora | [OFL](Lora-OFL.txt) | [google/fonts](https://github.com/google/fonts/tree/main/ofl/lora) |

Both are registered with the app via `UIAppFonts` in `Abode-Info.plist`. See
[Typography.swift](../../DesignSystem/Typography.swift) for how the weights are
resolved at runtime.

The OFL permits bundling and redistribution provided the license text travels
with the fonts — which is why the two `*-OFL.txt` files sit alongside them here.
