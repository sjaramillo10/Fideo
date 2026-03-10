# Fideo

A hyper-minimalist clipboard manager for macOS. It remembers your last 5 copied texts and lets you paste any of them with a single shortcut.

---

## Why I Built This

macOS gives you one clipboard slot. Copy something new and the old thing is gone. I wanted a tool that fixes just that — nothing more. No syncing, no cloud, no rich media, no 500-item history. Just the last 5 plain-text strings, always one shortcut away.

Every clipboard manager I found was either bloated with features I didn't need or required a subscription. Fideo is the tool I wished existed: it does one thing, stays out of the way, and uses zero dependencies.

---

## Usage

| Action | How |
|--------|-----|
| **Open clipboard history** | Press `⌘ Shift V` from any app |
| **Paste an item** | Click it, or press `1`–`5` on your keyboard |
| **Dismiss the panel** | Press `Escape` or click anywhere outside it |

The panel appears centered on screen with your most recent copies listed top to bottom. Selecting an item pastes it directly into whatever app you were using.

A menu bar icon (📋) gives you quick access to show the history or quit the app. You can hide the icon from the menu bar if you prefer.

---

## Setup

### Requirements

- macOS 14 (Sonoma) or later
- Accessibility permission (the app will prompt you on first launch)

### Install

1. Clone the repo and open `Fideo.xcodeproj` in Xcode.
2. Build and run (`⌘R`).
3. When prompted, grant Accessibility access in **System Settings → Privacy & Security → Accessibility**. This is required so Fideo can simulate `⌘V` to paste into other apps.

That's it. Fideo runs as a background agent — no Dock icon, just the menu bar item and the `⌘ Shift V` shortcut.

---

## How It Works

- Fideo polls the system clipboard every 0.5 seconds for new plain-text entries.
- It keeps the 5 most recent unique strings. Duplicates are moved to the top instead of being added again.
- When you select an item, Fideo writes it to the clipboard and simulates a `⌘V` keypress so it gets pasted into the active app immediately.
- The floating panel is non-activating — it doesn't steal focus from your current app.

---

## License

Personal project. No license yet.
