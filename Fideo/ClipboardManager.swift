import AppKit
import Combine

class ClipboardManager: ObservableObject {
    @Published var items: [String] = []

    private var lastChangeCount: Int = NSPasteboard.general.changeCount
    private var timer: Timer? 

    init(startPolling: Bool = true) {
        guard startPolling else { return }
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.poll()
        }
    }

    private func poll() {
        let pb = NSPasteboard.general
        guard pb.changeCount != lastChangeCount else { return }
        lastChangeCount = pb.changeCount
        guard let str = pb.string(forType: .string), !str.isEmpty else { return }
        add(str)
    }

    func add(_ str: String) {
        if let idx = items.firstIndex(of: str) {
            items.remove(at: idx)
        }
        items.insert(str, at: 0)
        if items.count > 5 { items = Array(items.prefix(5)) }
    }

    func select(index: Int) {
        guard index < items.count else { return }
        let str = items[index]
        let pb = NSPasteboard.general
        pb.clearContents()
        pb.setString(str, forType: .string)
        lastChangeCount = pb.changeCount
        // move to front
        items.remove(at: index)
        items.insert(str, at: 0)
    }
}
