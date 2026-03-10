import SwiftUI
import AppKit

@main
struct FideoApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Settings { EmptyView() }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var manager: ClipboardManager!
    var panel: FloatingPanel!
    var statusItem: NSStatusItem?
    var globalMonitor: Any?
    var localMonitor: Any?

    func applicationDidFinishLaunching(_ notification: Notification) {
        requestAccessibility()
        manager = ClipboardManager()
        panel = FloatingPanel(manager: manager)
        panel.onSelect = { [weak self] idx in
            guard let self else { return }
            self.manager.select(index: idx)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                self.simulatePaste()
            }
        }
        setupMenuBar()
        setupHotkey()
    }

    private func requestAccessibility() {
        let opts: NSDictionary = [kAXTrustedCheckOptionPrompt.takeRetainedValue(): true]
        AXIsProcessTrustedWithOptions(opts)
    }

    private func setupMenuBar() {
        let hidden = UserDefaults.standard.bool(forKey: "menuBarIconHidden")
        guard !hidden else { return }

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "doc.on.clipboard", accessibilityDescription: "Fideo")
        }

        let menu = NSMenu()
        menu.addItem(withTitle: "Fideo", action: nil, keyEquivalent: "")
        menu.addItem(.separator())
        menu.addItem(withTitle: "Show Clipboard History", action: #selector(showPanel), keyEquivalent: "")
        menu.addItem(.separator())
        menu.addItem(withTitle: "Hide Menu Bar Icon", action: #selector(hideMenuBarIcon), keyEquivalent: "")
        menu.addItem(withTitle: "Quit Fideo", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        statusItem?.menu = menu
    }

    @objc private func showPanel() {
        togglePanel()
    }

    @objc private func hideMenuBarIcon() {
        UserDefaults.standard.set(true, forKey: "menuBarIconHidden")
        statusItem?.statusBar?.removeStatusItem(statusItem!)
        statusItem = nil
    }

    private func setupHotkey() {
        let flags: NSEvent.ModifierFlags = [.command, .shift]

        globalMonitor = NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { [weak self] event in
            let ch = event.charactersIgnoringModifiers?.lowercased() ?? ""
            let mods = event.modifierFlags.intersection([.command, .shift, .control, .option])
            print("global keyDown: '\(ch)' mods=\(mods.rawValue) expected=\(flags.rawValue)")
            guard mods == flags else { return }
            if ch == "v" { self?.togglePanel() }
        }

        localMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard event.modifierFlags.intersection([.command, .shift, .control, .option]) == flags else { return event }
            let ch = event.charactersIgnoringModifiers?.lowercased()
            if ch == "v" { self?.togglePanel(); return nil }
            return event
        }
    }

    private func togglePanel() {
        if panel.isVisible {
            panel.hidePanel()
        } else {
            panel.showAtCenter()
        }
    }

    private func simulatePaste() {
        let src = CGEventSource(stateID: .hidSystemState)
        let keyDown = CGEvent(keyboardEventSource: src, virtualKey: 0x09, keyDown: true)
        let keyUp = CGEvent(keyboardEventSource: src, virtualKey: 0x09, keyDown: false)
        keyDown?.flags = .maskCommand
        keyUp?.flags = .maskCommand
        keyDown?.post(tap: .cghidEventTap)
        keyUp?.post(tap: .cghidEventTap)
    }

    deinit {
        if let g = globalMonitor { NSEvent.removeMonitor(g) }
        if let l = localMonitor { NSEvent.removeMonitor(l) }
    }
}
