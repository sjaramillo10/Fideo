import AppKit
import SwiftUI

class FloatingPanel: NSPanel {
    var onSelect: ((Int) -> Void)?

    init(manager: ClipboardManager) {
        super.init(
            contentRect: NSRect(x: 0, y: 0, width: 320, height: 280),
            styleMask: [.nonactivatingPanel, .titled, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        isFloatingPanel = true
        level = .floating
        titleVisibility = .hidden
        titlebarAppearsTransparent = true
        isMovableByWindowBackground = true
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        isReleasedWhenClosed = false
        backgroundColor = .clear

        let hosting = NSHostingView(rootView: ClipboardListView(manager: manager, panel: self, onSelect: { [weak self] idx in
            self?.onSelect?(idx)
        }))
        hosting.sizingOptions = .preferredContentSize
        contentView = hosting
    }

    override var canBecomeKey: Bool { true }

    func showAtCenter() {
        if let screen = NSScreen.main {
            let sr = screen.visibleFrame
            let x = sr.midX - frame.width / 2
            let y = sr.midY - frame.height / 2
            setFrameOrigin(NSPoint(x: x, y: y))
        }
        makeKeyAndOrderFront(nil)
    }

    func hidePanel() {
        orderOut(nil)
    }

    override func resignKey() {
        super.resignKey()
        hidePanel()
    }
}

struct ClipboardListView: View {
    @ObservedObject var manager: ClipboardManager
    let panel: FloatingPanel
    let onSelect: (Int) -> Void
    @FocusState private var focused: Bool

    private func selectItem(_ idx: Int) {
        panel.hidePanel()
        onSelect(idx)
    }

    var body: some View {
        ZStack {
            VisualEffectBackground()
                .cornerRadius(12)

            VStack(spacing: 0) {
                if manager.items.isEmpty {
                    Text("No clipboard history")
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .padding()
                } else {
                    ForEach(Array(manager.items.enumerated()), id: \.offset) { idx, item in
                        ItemRow(index: idx, text: item) {
                            selectItem(idx)
                        }
                        if idx < manager.items.count - 1 {
                            Divider().padding(.horizontal, 8)
                        }
                    }
                }
            }
            .padding(8)
        }
        .frame(width: 320)
        .fixedSize(horizontal: false, vertical: true)
        .focusable()
        .focused($focused)
        .onAppear { focused = true }
        .onKeyPress(.escape) { panel.hidePanel(); return .handled }
        .onKeyPress(characters: .init(charactersIn: "12345"), phases: .down) { press in
            if let num = press.characters.first?.wholeNumberValue {
                let idx = num - 1
                if idx < manager.items.count {
                    selectItem(idx)
                    return .handled
                }
            }
            return .ignored
        }
    }
}

struct ItemRow: View {
    let index: Int
    let text: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text("\(index + 1)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.secondary)
                    .frame(width: 16)
                Text(text)
                    .lineLimit(2)
                    .truncationMode(.tail)
                    .foregroundColor(.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 6)
            .padding(.horizontal, 8)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct VisualEffectBackground: NSViewRepresentable {
    func makeNSView(context: Context) -> NSVisualEffectView {
        let v = NSVisualEffectView()
        v.material = .hudWindow
        v.blendingMode = .behindWindow
        v.state = .active
        return v
    }
    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {}
}
