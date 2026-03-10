sn't '# AGENTS.md — AI Agent Instructions for Fideo

> This file is the single source of truth for AI coding agents working on this project.
> Read it fully before making any changes.

> **⚠️ DOCUMENTATION RULE:** Every code change you make **must** include corresponding updates to project documentation (`AGENTS.md`, `README.md`, and any other relevant docs). See [§6](#6-documentation-maintenance-rules) for details. This is not optional.

---

## 1. Project Summary

**Fideo** is a hyper-minimalist macOS clipboard manager. It tracks the last **5** copied plain-text strings and lets the user paste any of them via `⌘ Shift V`. That's the entire scope — do not add features beyond this without explicit instruction.

---

## 2. Developer Context

The developer is an **experienced Android/Kotlin engineer** who is a **beginner in macOS/Swift**.

- **Do:** Use Android analogies (Compose ↔ SwiftUI, Application ↔ AppDelegate, BroadcastReceiver ↔ NSEvent monitors, etc.) when explaining concepts.
- **Do:** Explain *where* code goes (which file, which struct/class), not just *what* it is.
- **Do:** Explain any Xcode-specific steps (Info.plist keys, build phases, entitlements) explicitly.
- **Don't:** Assume familiarity with AppKit legacy patterns, Objective-C bridging, or Xcode project settings.
- **Don't:** Over-engineer. No complex architectures (VIPER, Redux, TCA) for a 5-item list.

---

## 3. Tech Stack & Constraints

| Area          | Choice                                |
| ------------- | ------------------------------------- |
| Platform      | macOS (native)                        |
| Language      | Swift 5+                              |
| UI            | SwiftUI (panels hosted via AppKit)    |
| System APIs   | AppKit (`NSPasteboard`, `NSEvent`, `CGEvent`, `NSPanel`) |
| Dependencies  | **Zero**. No third-party packages.    |
| Min target    | macOS 14+ (Sonoma)                    |

**Performance rule:** near-zero memory footprint, no unnecessary allocations. The clipboard poll timer runs every 0.5 s — keep it lightweight.

---

## 4. Architecture & File Map

```
Fideo/
├── FideoApp.swift          # @main entry point + AppDelegate
│                             - Registers global/local hotkey monitors (⌘⇧V)
│                             - Creates ClipboardManager & FloatingPanel
│                             - Menu-bar status item setup
│                             - simulatePaste() via CGEvent
│
├── ClipboardManager.swift  # Clipboard polling & state (ObservableObject)
│                             - 0.5s Timer checks NSPasteboard.changeCount
│                             - Maintains [String] array, max 5 items
│                             - select(index:) puts item on pasteboard
│                             - init(startPolling:) allows disabling timer for tests
│
├── ClipboardPanel.swift    # FloatingPanel (NSPanel subclass) + SwiftUI views
│                             - ClipboardListView: renders items, keyboard nav
│                             - ItemRow: single row UI
│                             - VisualEffectBackground: vibrancy
│
├── ContentView.swift       # Default Xcode template (unused, can be removed)
│
└── Assets.xcassets/        # Asset catalog (accent color, app icon)

FideoTests/
└── ClipboardManagerTests.swift  # Unit tests for ClipboardManager
                                   - Uses Swift Testing (@Test, #expect)
                                   - 9 tests: add, dedup, cap, select, edge cases
```

### Key Flows

1. **Clipboard monitoring:** `ClipboardManager.poll()` fires every 0.5 s → checks `NSPasteboard.general.changeCount` → if changed, reads string → pushes to front of `items` (deduped, capped at 5).
2. **Hotkey trigger:** `⌘ Shift V` caught by `NSEvent.addGlobalMonitorForEvents` (when app is not focused) or `addLocalMonitorForEvents` (when app is focused) → calls `togglePanel()`.
3. **Paste action:** User clicks an item or presses 1-5 → `ClipboardManager.select(index:)` writes to pasteboard → after 50 ms delay, `simulatePaste()` posts `CGEvent` for `⌘V`.
4. **Auto-dismiss:** Panel hides on `resignKey()` or `Escape`.

### Important Implementation Details

- The app is a **background agent** (`LSUIElement = YES`). No Dock icon.
- `FloatingPanel` uses `.nonactivatingPanel` so it doesn't steal focus from the active app during paste.
- Accessibility permission (`AXIsProcessTrustedWithOptions`) is required for `CGEvent`-based paste simulation.
- `lastChangeCount` is updated in `select(index:)` to prevent the manager from re-capturing its own paste-back.

---

## 5. Coding Conventions

- **Architecture:** Flat and simple. One file per concern. No nested folders unless the project grows significantly.
- **Naming:** Swift API Design Guidelines. Descriptive names, no abbreviations.
- **State:** Use `@Published` / `ObservableObject` for reactive state. Keep the single `ClipboardManager` instance as the only source of truth.
- **Error handling:** Fail silently for clipboard operations (the pasteboard can be empty — that's fine). Log unexpected states with `print()` for now.
- **Comments:** Explain *why*, not *what*. No boilerplate header comments.
- **UI:** Keep the panel minimal — no animations, no custom themes, no preferences window unless explicitly requested.
- **Testing:** Use Swift Testing framework (`import Testing`, `@Test`, `#expect`). Create managers with `ClipboardManager(startPolling: false)` to avoid timer side effects. Add tests for any new public logic. Run tests with `xcodebuild test -project Fideo.xcodeproj -scheme Fideo -destination 'platform=macOS'`.

---

## 6. Documentation Maintenance Rules

> **This is mandatory, not optional.** Every code change must include corresponding documentation updates in the **same response**. Do not defer doc updates to a follow-up step.

### What to update and when

| Document | Update when… |
|----------|-------------|
| **AGENTS.md** (this file) | A file is added/removed/renamed → update File Map (§4). Architecture or key flows change → update §4. New conventions or constraints → update §5 or §3. Tech stack changes (dependency, min target) → update §3. A new common task emerges → add to §7. |
| **README.md** | User-facing behavior changes (hotkey, feature, limits). Setup or installation steps change. Permissions requirements change. |
| **Any other doc** (if created) | Keep it in sync with the code it describes. If a doc references behavior that you changed, update it. |

### General doc rules

- Keep docs concise and factual. No filler.
- If you are unsure whether a change warrants a doc update, **update anyway** — it's cheaper to over-document than to leave stale info.
- Never delete documentation sections — update or mark them as deprecated instead.
- When adding a new file to the project, add a one-line description to the File Map (§4) **and** mention it in README.md if it affects user-facing behavior.

---

## 7. Common Tasks Reference

| Task | Where to look |
|------|--------------|
| Change clipboard history limit | `ClipboardManager.swift` → `add(_:)` method, the `> 5` check |
| Change the global hotkey | `FideoApp.swift` → `setupHotkey()` |
| Modify panel appearance | `ClipboardPanel.swift` → `FloatingPanel.init` and `ClipboardListView` |
| Change polling interval | `ClipboardManager.swift` → `Timer.scheduledTimer(withTimeInterval:)` |
| Add menu bar actions | `FideoApp.swift` → `setupMenuBar()` |
| Run tests | `xcodebuild test -project Fideo.xcodeproj -scheme Fideo -destination 'platform=macOS'` |
| Add new tests | `FideoTests/ClipboardManagerTests.swift` — use `@Test` and `#expect` |
