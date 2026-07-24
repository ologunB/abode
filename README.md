# Abode

**An editorial apartment-hunting app for renters** — iOS, SwiftUI, built screen-for-screen from a [Claude Design](https://claude.ai/design) export. Cormorant Garamond over Lora, gold applied as stroke and small marks, photographs matted as tipped-in plates.

<p>
  <img src="docs/screenshots/onboarding.png" width="19%" alt="Onboarding" />
  <img src="docs/screenshots/home.png" width="19%" alt="Home" />
  <img src="docs/screenshots/detail.png" width="19%" alt="Listing detail" />
  <img src="docs/screenshots/search.png" width="19%" alt="Search" />
  <img src="docs/screenshots/affordability.png" width="19%" alt="Affordability" />
</p>

![Swift 6](https://img.shields.io/badge/Swift-6-orange?logo=swift&logoColor=white)
![iOS 18+](https://img.shields.io/badge/iOS-18%2B-black?logo=apple&logoColor=white)
![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-blue)
![License: MIT](https://img.shields.io/badge/License-MIT-informational)

## Run it

```
open Abode.xcodeproj      # ⌘R — iPhone simulator, portrait
```

Requires **Xcode 26**. The project uses synchronized folder groups, so new
`.swift` files under `Abode/` are picked up without editing the project file —
there is no `xcodegen`/`tuist`/SPM step. No third-party dependencies.

## More screens

<p>
  <img src="docs/screenshots/gallery.png" width="19%" alt="Gallery" />
  <img src="docs/screenshots/filters.png" width="19%" alt="Filters" />
  <img src="docs/screenshots/tour.png" width="19%" alt="Schedule a tour" />
  <img src="docs/screenshots/saved.png" width="19%" alt="Saved" />
  <img src="docs/screenshots/profile.png" width="19%" alt="Profile" />
</p>

## Layout

| Path | What's in it |
| --- | --- |
| [Abode/DesignSystem/](Abode/DesignSystem/) | Tokens, type scale, the plate, shared components |
| [Abode/Screens/](Abode/Screens/) | One file per screen |
| [Abode/Models/](Abode/Models/) | `Listing`, `LeasingAgent`, and the sample data |
| [Abode/Resources/Fonts/](Abode/Resources/Fonts/) | Cormorant Garamond + Lora (OFL) |
| [design/](design/) | The original design export — open the `.dc.html` in a browser |

## Screens

All ten screens of the core flow (`1a`–`1j`), plus six the design references
but never draws: Sign up, Sign in, Tours, Renter profile, Notifications, Help.

Turn 2 of the design offers three alternative directions for the Home screen
(`2a` index, `2b` map-led, `2c` image-led). Home is built as `1b`, the version
the core flow uses; the other three are not implemented.

## What works

There is no backend — everything runs off `SampleData` and `AppState`, and
nothing persists across launches.

| Area | Behaviour |
| --- | --- |
| **Session** | Signing out returns to the onboarding welcome plate and resets the tab to Home, so signing back in never drops you on the profile |
| **Onboarding** | "Create an account" and "I already have one" push to real auth screens |
| **Sign up / Sign in** | Inline validation on name, email shape and password length, show/hide password, keyboard-driven field advance, cross-links between the two. Signing in always lands on Home |
| **Home** | Chips jump to Search with that filter applied; search/grid icons open Search in map or list; heart saves the featured home; "See all" clears filters and opens Search |
| **Search** | Live text query over name, neighbourhood and address; tap a pin to focus it and promote it in the results sheet; List/Map toggle; filter button shows a dot when filters are active; empty state offers to clear |
| **Filters** | Two-handle rent slider, clearable bedroom segment, multi-select amenities, inline graphical date picker. The button counts real matches and disables at zero |
| **Detail** | Read more / less truncation, share sheet, save, tap the hero for the gallery, tap the map to see the home on Search, call or message the agent |
| **Gallery** | Swipe or tap the filmstrip to move through every plate; the strip scrolls the current one into view |
| **Saved** | Unsave from the grid; tapping a saved search loads its filters and opens Search; empty state |
| **Tours** | Requests made on the tour screen appear here, with withdraw behind a confirmation, and a withdrawn section |
| **Schedule a tour** | Kind, day, time and note compose the request; taken slots are disabled; the button is inert until a time is chosen |
| **Affordability** | Both inputs are live and every figure below recomputes |
| **Profile** | Every row navigates; sign-out is confirmed; the pending-tour count is real |

Actions that change state raise a brief toast.

**Filter defaults follow the design** — 1 bedroom, Laundry and Pet-friendly,
$2,500–$4,500 — so Search opens showing 2 of the 6 rentals. The design's own
search screen says "24 rentals" while its refine sheet shows those selections,
which cannot both hold; the filters are honoured and the gold dot on the filter
button marks them as active.

## Design system

Transcribed from `design/_ds/classical-…/styles.css` into
[Tokens.swift](Abode/DesignSystem/Tokens.swift) — the same palette, the 9.2px
spacing scale, three radii and three elevations.

**Type.** Cormorant Garamond over Lora. Both are bundled as variable fonts and
registered via `UIAppFonts`. Cormorant's named instances carry PostScript names
so `CormorantGaramond-SemiBold` resolves directly; Lora's don't, so its weights
come from the family name plus a weight trait. Every lookup falls back to the
system serif, and the resolved names are logged at launch.

**The plate.** The design mats every photograph in a wide surface-coloured
border with a hairline rule — a plate tipped into a book. Since there is no
photography, images are a warm gradient with an architectural line drawing over
it, in [Plate.swift](Abode/DesignSystem/Plate.swift). The motif is drawn into a
fixed-aspect box scaled to *cover*, mirroring the design's
`preserveAspectRatio="xMidYMid slice"`; stretching it to fit throws the arch's
radius out of proportion with its spring line. Only large plates carry the
motif — thumbnails are plain gradient washes, as in the design.

**Light only.** The design ships one colour scheme; its two dark screens are
painted scrims, not a dark theme. Colours are literal sRGB and the app pins
`.preferredColorScheme(.light)`.

## Notes on the build

- **Justified text.** The listing description is set `text-align: justify;
  hyphens: auto`. SwiftUI's `Text` can't justify, so
  [JustifiedText.swift](Abode/DesignSystem/JustifiedText.swift) wraps a
  `UILabel`.
- **No `TabView`.** On iOS 26 the native tab bar renders as a floating capsule
  that `.toolbar(.hidden, for: .tabBar)` doesn't fully suppress, and it showed
  through over content. `MainTabView` switches panes itself and keeps each
  alive so navigation state survives.
- **Currency.** `.currency(code: "USD")` renders "US$4,200" outside the US.
  `Int.usd` in [Money.swift](Abode/DesignSystem/Money.swift) pins en_US.
- **Tap to dismiss.** A single window-level tap recogniser at the root ends
  editing anywhere ([KeyboardDismiss.swift](Abode/DesignSystem/KeyboardDismiss.swift)).
  `cancelsTouchesInView` is false and it runs simultaneously with other
  gestures, so buttons, scrolling and the map's own tap handling still fire;
  taps landing on a `UIControl` are ignored so tapping a field doesn't close it.
- **Keyboard.** The tab bar stays pinned to the bottom and the keyboard slides
  over it, as a native tab bar does — `MainTabView` sets
  `.ignoresSafeArea(.keyboard, edges: .bottom)`. Without it the whole stack is
  shrunk by keyboard avoidance and the bar rides up above the keys. Content
  still avoids the keyboard normally.

## Where this departs from the design

- **Affordability maths.** The design draws fixed figures. The inputs here are
  live, and the formula reproduces every number the design shows that derives
  from its own inputs: $3,300 comfortable rent, $4,400 cap, $3,508 all-in. The
  one figure that doesn't derive is "you clear it up to **$4,300**" — that
  follows from neither the 40× rule nor the 40% cap its own bar is labelled
  with. This uses the 40% ceiling less debts, which is consistent with the bar.
- **Affordability has no entry point** in the design — screen `1i` is drawn but
  never linked. It hangs off a "What you can carry" row in the profile's
  Account section.
- **The Tours tab** is specified (the tab, and "1 pending" on the profile) but
  never drawn. It's built from existing components rather than invented.
- **Auth is shape-only.** There is no backend, so sign up / sign in validate the
  form and are then accepted. Only the name and email are kept, to greet you and
  fill the profile header.
- **Sepia.** `.plate` carries `filter: sepia(.22) saturate(.82) contrast(1.05)`.
  The gradients are already warm, so the filter is not reproduced; the
  difference is slight.

## Debug harness

Any screen can be launched directly (`DEBUG` only):

```
xcrun simctl launch <sim-id> com.abode.Abode -screen detail
```

Valid: `onboarding signUp signIn home search filters detail gallery saved tours
tour affordability profile renterProfile notifications help afterSignOut
afterSignIn`.

`afterSignOut` and `afterSignIn` render the real `AppFlow` branch after driving
the corresponding action from deep inside the profile tab, so where each one
lands is verifiable rather than assumed.

`-screen tours` seeds a tour request so the populated state is visible.
Add `-focusField` to open `search` or `tour` with the keyboard already up.

## Platform

iOS only. SwiftUI is Apple-platforms only — Xcode 26 has no Android target.
Shipping this UI on Android would mean adopting [Skip](https://skip.tools),
which transpiles SwiftUI to Jetpack Compose. Nothing here is constrained to
Skip's supported subset.

## Credits & licence

- **Code** — MIT, see [LICENSE](LICENSE). Swap the copyright holder if you fork it.
  Asset notices are collected in [NOTICE](NOTICE).
- **Fonts** — [Cormorant Garamond](https://github.com/google/fonts/tree/main/ofl/cormorantgaramond)
  and [Lora](https://github.com/google/fonts/tree/main/ofl/lora), both under the
  SIL Open Font License 1.1 and bundled with their licence texts in
  [Abode/Resources/Fonts/](Abode/Resources/Fonts/).
- **Design** — the [design/](design/) export was produced with Claude Design and
  is included as the reference the implementation was built against.
- There is no affiliation with any real letting agency; every listing, agent and
  figure is sample data drawn from the design.
