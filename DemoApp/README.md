# Rerender Demo App

An iOS 17+ SwiftUI app that exercises the [Rerender](../) library against six hand-built scenarios designed to make SwiftUI's invalidation behavior visible.

## Run it

Open `DemoApp.xcodeproj` in Xcode 26.4 (or later), pick any iPhone simulator, and hit ⌘R.

The project consumes the `Rerender` library as a local Swift package reference to `..` — no `Package.resolved` to fetch, no remote dependency.

## What you see

A `NavigationStack` + `List` of examples organised into three sections, plus a draggable HUD overlay that floats over every screen and shows live re-render counts for every `.rerender()`-wrapped view. Tap the HUD's chevron to collapse it; drag its header to any corner of the screen and it snaps to the nearest one on release.

## Examples

### Core lesson

| Example | What it shows |
|---|---|
| **Wasteful dashboard** | The parent body reads `ticker.tick` directly. Every tick re-evaluates every child — including the static `ChartCard`s and the `DashboardHeader`. The HUD shows every entry climbing in lockstep. |
| **Optimized dashboard** | The same UI, but the `tick` read is pushed down into leaf views (`LiveClock`, `BigTick`). The parent never subscribes, so the static siblings stay pinned at `1×` while the leaves climb. |

The two screens render an identical-looking dashboard; the HUD is the only place you can see the difference. Flip between them to watch the counts diverge.

### User input

The same lesson as the core pair, but the mutating state comes from a `TextField`, `Slider`, and `Button` instead of a background timer.

| Example | What it shows |
|---|---|
| **User input — wasteful** | Three `@State` properties live at the parent; every keystroke and every continuous slider sample re-runs the parent body, so the three "static reference" cards below the controls tick up alongside the live preview — even though their `let` inputs literally cannot have changed. |
| **User input — isolated** | Same controls, but wrapped in `IsolatedInputCluster`, a leaf view that owns its own `@State`. The outer body never reads or owns those values, so it never re-runs, and the static reference cards stay pinned at `1×` forever. |

Side-by-side comparison with the wasteful version is the whole lesson — typing in the TextField should not invalidate a privacy policy card.

### Isolation patterns

| Example | What it shows |
|---|---|
| **Isolated regions** | One screen split into a green "live" region (timer cards that subscribe to `ticker.tick` in their leaf bodies) and a gray "static" region (account cards that read nothing observable). Demonstrates that two independent areas of the same screen can have wildly different re-render rates. |
| **Live feed** | An eight-row feed where three rows are flagged `isLive` and read the ticker in their own leaf bodies. The other five rows hold only `let` strings. The three live rows climb; the five static rows stay at `1×` forever. |

## Files

```
DemoApp/
├── DemoApp.xcodeproj/                        Hand-written Xcode project
└── DemoApp/
    ├── DemoAppApp.swift                      @main — owns and injects the RerenderStore
    ├── ContentView.swift                     NavigationStack + List of examples
    ├── Assets.xcassets/                      Empty AppIcon + AccentColor placeholders
    ├── Models/
    │   └── Ticker.swift                      @Observable timer; driven by a .task modifier
    ├── Components/                           Shared views used by multiple examples
    │   ├── DashboardHeader.swift
    │   ├── LiveBadge.swift
    │   ├── ChartCard.swift
    │   ├── ControlsCard.swift
    │   ├── LivePreview.swift
    │   └── StaticInfoCard.swift
    └── Examples/                             One screen per file
        ├── WastefulExample.swift             Core lesson — wasteful pattern
        ├── OptimizedExample.swift            Core lesson — optimized pattern
        ├── IsolatedRegionsExample.swift      Live region above, static region below
        ├── LiveRowsExample.swift             Mixed live + static rows in one feed
        ├── UserInputExample.swift            TextField / Slider / Button at the parent
        └── UserInputIsolatedExample.swift    Same controls inside a leaf-owned @State cluster
```

## How the store is injected

`DemoAppApp` owns the store and injects it once at the scene root:

```swift
@main
struct DemoAppApp: App {
    @State private var rerenderStore = RerenderStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(rerenderStore)
        }
    }
}
```

Every example reads the same store via `@Environment(RerenderStore.self) private var rerenderStore` and calls `rerenderStore.reset()` in `.onAppear` so the HUD numbers always start at zero for the screen you're looking at. The HUD overlay (`.rerenderHUD()` on `ContentView`) also reads the store from the environment, so it shows counts from all `.rerender()`-wrapped views below the injection point.

## How the ticker stays honest

Each example that needs a timer owns its own `@State private var ticker = Ticker()` and starts the tick loop via:

```swift
.task { await ticker.run() }
```

`.task` ties the async work to the view's *visibility*, not to the `@State` property's lifetime. When SwiftUI starts popping the destination view, `.task` cancels the loop immediately — so no stale Ticker keeps ticking in the background and no orphan records leak into the HUD after you navigate away. Pushing back into the same example starts a fresh loop from a fresh `Ticker` instance.

## What the HUD shows

Each row in the HUD is one `.rerender()` call site:

- **Label** — the explicit string passed to `.rerender("…")`, or `#fileID:#line` if you didn't pass one.
- **Reason** — the changed stored-property names from the last re-render (e.g. `tick`), or `<external signal>` when the wrapped view's struct didn't change but the body ran anyway, or `initial` on first appearance.
- **Count** — total body re-evaluations since the last reset. Color-coded green / yellow / red at thresholds of 5 and 20.

Rows are sorted by count descending, then by label ascending, so ties resolve stably instead of jittering when counts are equal. The HUD has a **Reset** button in its footer that clears all counts without touching any other state.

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
