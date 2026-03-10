# Project: Fideo (macOS Clipboard Manager)

## Overview
Fideo is a hyper-minimalist, blazing-fast macOS clipboard manager. It does exactly one thing: tracks the last 5 copied text strings and allows the user to paste them via a custom global hotkey. It specifically avoids bloated features, maintaining a near-zero memory footprint.

## Core Requirements
1. **History Limit:** Strictly maintain only the last 5 plain-text entries.
2. **Normal Paste:** `Cmd + V` remains untouched and is handled natively by macOS (pastes the most recent item).
3. **Custom Hotkey:** `Cmd + Shift + V` triggers a floating SwiftUI window or menu displaying the 5 stored items.
4. **Paste Action:** Clicking an item (or pressing 1-5) puts that item at the top of the clipboard, simulates a `Cmd + V` keystroke to paste into the active app, and hides the UI.
5. **Background Operation:** The app runs as a background agent (`LSUIElement = YES` in Info.plist). No dock icon.

## Tech Stack
* **Platform:** macOS Native
* **Language:** Swift 5+
* **UI Framework:** SwiftUI
* **System APIs:** AppKit (`NSPasteboard` for clipboard, `NSEvent` / `CGEvent` for keystrokes/hotkeys)
* **Dependencies:** Zero if possible. Strictly avoid heavy wrappers.

## Developer Context
* The primary developer is an **experienced Android Engineer** but a **beginner in macOS/Swift development**.
* **AI Instructions:** * Analogies to Android development (e.g., Kotlin, Jetpack Compose, Application class, Intents, BroadcastReceivers) are highly encouraged to explain Swift/macOS concepts.
  * Do not assume implicit knowledge of Xcode build phases, Info.plist configurations, or AppKit legacy behavior. Explain *where* code goes, not just *what* the code is.
  * Keep code architecture flat and simple. Avoid over-engineering (no complex design patterns like VIPER or Redux for a 5-item list).
  * Prioritize bare-metal performance and minimal RAM usage.

## Current Architecture Architecture
* **Clipboard Monitoring:** Uses a background `Timer` (0.5s interval) checking `NSPasteboard.general.changeCount`.
* **State Management:** A simple Swift class (ObservableObject) holds a `[String]` array of max 5 items.
* **Accessibility:** Simulating `Cmd + V` will require macOS Accessibility permissions. The app must handle prompting the user for this cleanly.

