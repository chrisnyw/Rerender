# Rerender

**Drop `.rerender()` on any SwiftUI view, see exactly how many times it re-evaluates and why.**

A tiny, focused debug tool for spotting wasted SwiftUI invalidations. DEBUG-only, zero cost in release builds.

```swift
import Rerender

@main
struct MyApp: App {
    @State private var rerenderStore = RerenderStore()

    var body: some Scene {
        WindowGroup {
            Dashboard()
                .environment(rerenderStore)
        }
    }
}

struct Dashboard: View {
    var body: some View {
        VStack {
            Header().rerender("Header")
            LiveClock(tick: tick).rerender("LiveClock")
            ChartCard(label: "Revenue").rerender("Chart/Revenue")
        }
        .rerenderHUD()
    }
}
```

You get an overlay listing each wrapped view, how many times its body has been re-evaluated, and — when possible — which stored property actually changed.

## Why this exists

SwiftUI's invalidation model is notoriously hard to reason about. A parent reads one `@Observable` property and the whole subtree re-evaluates. A "static" child turns out to re-run its body 400 times per second. The existing options are:

- **Apple Instruments 26 SwiftUI template** — the gold standard, but requires profiling mode, Xcode, and a willingness to interrupt your flow.
- **DebugSwift's render tracking** — kitchen-sink toolkit, border + count only, no reason attribution, no `@Observable` awareness.
- **`_printChanges()`** — private API, text-only, easy to miss in the log firehose.

Rerender is the always-on, in-app, zero-setup middle ground. Not a replacement for Instruments when you're hunting a real performance bug — a replacement for *noticing* you have one.

## Install

Swift Package Manager:

```swift
.package(url: "https://github.com/<your-handle>/Rerender.git", from: "0.1.0")
```

Then add `"Rerender"` to your target's dependencies.

Requires iOS 17 / macOS 14 and Swift 6.

## Usage

### Set up the store

Create a `RerenderStore` at your app root and inject it into the SwiftUI environment:

```swift
@main
struct MyApp: App {
    @State private var rerenderStore = RerenderStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(rerenderStore)
        }
    }
}
```

`@State` ties the store's lifetime to the scene, so one instance lives for as long as the window does. Both `.rerender()` and `.rerenderHUD()` read this store from the environment — if you forget the injection, both calls are silent no-ops.

### Count a view

```swift
MyView().rerender()             // label inferred from #fileID:#line
MyView().rerender("CartTotal")  // explicit label, stable across refactors
```

Wraps the view in a counter that records every body re-evaluation to the injected `RerenderStore`.

### Show the HUD

```swift
RootView()
    .rerenderHUD()                       // default: top trailing
    .rerenderHUD(alignment: .bottomLeading)
```

Renders a floating panel over the attached view with a ranked list of every tracked view, its re-render count, the reason for the last re-render, and a reset button. The HUD reads the same store as `.rerender()` — attach it below the `.environment(rerenderStore)` injection.

### Reset programmatically

```swift
struct MyScreen: View {
    @Environment(RerenderStore.self) private var rerenderStore

    var body: some View {
        SomeView()
            .onAppear { rerenderStore.reset() }
    }
}
```

### Release builds

`.rerender()` and `.rerenderHUD()` expand to no-ops under `#if !DEBUG`. You can leave them in production code without cost.

## Try the demo

```bash
cd DemoApp
open DemoApp.xcodeproj
```

Opens an iOS 17+ demo app in Xcode with six hand-built scenarios: a "wasteful" dashboard whose parent reads a tick counter directly (everything re-renders), an "optimized" version that pushes the read into leaf views (static siblings stay at `1×`), two isolation examples showing live and static regions on the same screen, and a paired wasteful/isolated `TextField` + `Slider` + `Button` form demonstrating how parent-owned `@State` cascades re-renders to every static sibling. Pick any iPhone simulator and hit ⌘R.

See [`DemoApp/README.md`](DemoApp/README.md) for the full breakdown of each example.

## How attribution works

Each `.rerender()` invocation:

1. Times the wrapped view's construction with `ContinuousClock`.
2. Snapshots the wrapped view's stored properties via `Mirror`.
3. Dispatches the result to the environment's `RerenderStore` on `@MainActor` (deferred via a `Task` to avoid "modifying state during view update").
4. Diffs the snapshot against the previous one. The reason is:
   - `"initial"` on first render,
   - the comma-joined list of changed stored-property labels when Mirror sees a diff (e.g. `"tick, selection"`),
   - `"<external signal>"` when Mirror sees no change but the body ran anyway — usually an `@Observable` model mutation that reflection can't peer into.

This is deliberately honest. The alternative was scraping `_printChanges()` stdout, which is private API and fragile.

## Limitations

These are real and worth knowing before you trust a number:

1. **Duration is construction + reflection time, not body-eval time.** SwiftUI evaluates bodies lazily, so a wrapper view can't directly measure the body of what it wraps. A true body-eval timer is v0.2 via `os_signpost`.
2. **`@Observable` attribution is partial.** When an `@Observable` model mutates, the view struct's stored properties haven't changed — Rerender reports `<external signal>`. Correct, but less informative than a keypath. A `withObservationTracking` probe is on the roadmap.
3. **View identity uses `#fileID:#line` by default.** Fragile across refactors. Pass an explicit label for anything long-lived: `.rerender("CartSummary")`.
4. **Mirror reflection has a cost.** Not benchmarked yet. If it shows up in your profile, file an issue — sampling is a straightforward fix.
5. **Potential overlap feedback.** If `.rerenderHUD()` observation invalidates a subtree containing `.rerender()`, counts can bias upward. Haven't seen it in practice; if it bites, v0.1.1 moves the HUD to a separate `UIWindow`.

## Positioning

Rerender is **focused**, not a toolkit. If you want network inspection, keychain dump, log viewer, and twelve other debug panels in one package, use [DebugSwift](https://github.com/DebugSwift/DebugSwift). If you want to answer one question — *which of my views are re-rendering, and why?* — use this.

## Roadmap

- **v0.2** — `os_signpost` for true body-eval timing; `withObservationTracking` probe for `@Observable` keypath attribution; hang attribution via sampling watchdog; tap a HUD row to pulse-border the offending view.
- **v0.3** — Widget / Live Activity support.

## License

MIT.
