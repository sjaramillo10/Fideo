import Testing
@testable import Fideo

@Suite("ClipboardManager Tests")
struct ClipboardManagerTests {

    private func makeManager() -> ClipboardManager {
        ClipboardManager(startPolling: false)
    }

    // MARK: - Adding items

    @Test("Adding a string places it at the front")
    func addSingleItem() {
        let manager = makeManager()
        manager.add("hello")
        #expect(manager.items == ["hello"])
    }

    @Test("Most recent add is at index 0")
    func addMultipleItems() {
        let manager = makeManager()
        manager.add("first")
        manager.add("second")
        #expect(manager.items == ["second", "first"])
    }

    // MARK: - Deduplication

    @Test("Adding a duplicate moves it to the front instead of creating a copy")
    func addDuplicateMovesToFront() {
        let manager = makeManager()
        manager.add("a")
        manager.add("b")
        manager.add("c")
        manager.add("a") // duplicate
        #expect(manager.items == ["a", "c", "b"])
    }

    // MARK: - Cap at 5

    @Test("Items are capped at 5")
    func cappedAtFive() {
        let manager = makeManager()
        for i in 1...7 {
            manager.add("item \(i)")
        }
        #expect(manager.items.count == 5)
        #expect(manager.items.first == "item 7")
        #expect(manager.items.last == "item 3")
    }

    // MARK: - Select

    @Test("Selecting an item moves it to the front")
    func selectMovesToFront() {
        let manager = makeManager()
        manager.add("a")
        manager.add("b")
        manager.add("c")
        // items: ["c", "b", "a"]
        manager.select(index: 2) // selects "a"
        #expect(manager.items.first == "a")
        #expect(manager.items == ["a", "c", "b"])
    }

    @Test("Selecting an out-of-bounds index does nothing")
    func selectOutOfBounds() {
        let manager = makeManager()
        manager.add("only")
        manager.select(index: 5)
        #expect(manager.items == ["only"])
    }

    @Test("Selecting index 0 keeps order unchanged")
    func selectFirstItem() {
        let manager = makeManager()
        manager.add("a")
        manager.add("b")
        // items: ["b", "a"]
        manager.select(index: 0)
        #expect(manager.items == ["b", "a"])
    }

    // MARK: - Edge cases

    @Test("Empty manager has no items")
    func emptyManager() {
        let manager = makeManager()
        #expect(manager.items.isEmpty)
    }

    @Test("Adding empty string is technically allowed by add() but poll() guards against it")
    func addEmptyString() {
        let manager = makeManager()
        manager.add("")
        #expect(manager.items == [""])
    }
}
