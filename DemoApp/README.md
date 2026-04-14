# Rerender Demo App

An iOS 17+ SwiftUI app that exercises the [Rerender](../) library against five hand-built scenarios designed to make SwiftUI's invalidation behavior visible.

## Run it

Open `DemoApp.xcodeproj` in Xcode 26.4 (or later), pick any iPhone simulator, and hit ⌘R.

The project consumes the `Rerender` library as a local Swift package reference to `..` — no `Package.resolved` to fetch, no remote dependency.

## What you see

A `NavigationStack` + `List` of examples organised into two sections, plus a draggable HUD overlay that floats over every screen and shows live re-render counts for every `.rerender()`-wrapped view. Tap the HUD's chevron to collapse it; drag its header to any corner of the screen and it snaps to the nearest one on release.

## Examples

### Core lesson

| Example | What it shows |
|---|---|
| **Wasteful dashboard** | The parent body reads `ticker.tick` directly. Every tick re-evaluates every child — including the static `ChartCard`s and the `DashboardHeader`. The HUD shows every entry climbing in lockstep. |
| **Optimized dashboard** | The same UI, but the `tick` read is pushed down into leaf views (`LiveClock`, `BigTick`). The parent never subscribes, so the static siblings stay pinned at `1×` while the leaves climb. |

The two screens render an identical-looking dashboard; the HUD is the only place you can see the difference. Flip between them to watch the counts diverge.

### Isolation patterns

| Example | What it shows |
|---|---|
| **Isolated regions** | One screen split into a green "live" region (timer cards that subscribe to `ticker.tick` in their leaf bodies) and a gray "static" region (account cards that read nothing observable). Demonstrates that two independent areas of the same screen can have wildly different re-render rates. |
| **Live feed** | An eight-row feed where three rows are flagged `isLive` and read the ticker in their own leaf bodies. The other five rows hold only `let` strings. The three live rows climb; the five static rows stay at `1×` forever. |
| **User input** | A `TextField`, `Slider`, and `Button` whose `@State` lives at the parent. Every keystroke and every continuous slider sample re-runs the parent body, so the three "static reference" cards below the controls tick up alongside the live preview — even though their `let` inputs literally cannot have changed. The lesson: scope input state to a leaf to avoid the cascade. |

## Files

```
DemoApp/
├── DemoApp.xcodeproj/                  Hand-written Xcode project, no xcuserdata
└── DemoApp/
    ├── DemoAppApp.swift                @main entry point
    ├── ContentView.swift               NavigationStack + List of examples
    ├── Ticker.swift                    Shared @Observable timer; ticks every 500ms
    ├── WastefulExample.swift           Core lesson — wasteful pattern
    ├── OptimizedExample.swift          Core lesson — optimized pattern
    ├── IsolatedRegionsExample.swift    Live region above, static region below
    ├── LiveRowsExample.swift           Mixed live + static rows in one feed
    ├── UserInputExample.swift          TextField / Slider / Button cascade
    └── Assets.xcassets/                Empty AppIcon + AccentColor placeholders
```

Each example owns its own `@State private var ticker = Ticker()` — popping back to the list cancels the timer's `Task`, and pushing into another example starts a fresh one. Each example also calls `RerenderStore.shared.reset()` in `.onAppear` so the HUD numbers always start at zero for the screen you're looking at.

## What the HUD shows

Each row in the HUD is one `.rerender()` call site:

- **Label** — the explicit string passed to `.rerender("…")`, or `#fileID:#line` if you didn't pass one.
- **Reason** — the changed stored-property names from the last re-render (e.g. `tick`), or `<external signal>` when the wrapped view's struct didn't change but the body ran anyway, or `initial` on first appearance.
- **Count** — total body re-evaluations since the last reset. Color-coded green / yellow / red at thresholds of 5 and 20.

The HUD has a **Reset** button in its footer that clears all counts without resetting any other state. There's also a **Reset** button in the navigation toolbar at the root list, for resetting from outside any example screen.

## Build commands

```bash
DEVELOPER_DIR=/Applications/Xcode26.4.app/Contents/Developer \
  xcodebuild \
  -project DemoApp.xcodeproj \
  -scheme DemoApp \
  -sdk iphonesimulator \
  -destination 'generic/platform=iOS Simulator' \
  build
```

`CODE_SIGNING_ALLOWED = NO` is set so the simulator build needs no signing identity. To run on a physical device, set a development team in the target's signing settings.
