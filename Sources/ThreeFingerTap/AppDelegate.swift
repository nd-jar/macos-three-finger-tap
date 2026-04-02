import AppKit

public class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private let multitouchManager = MultitouchManager()
    private var isEnabled = true

    public func applicationDidFinishLaunching(_ notification: Notification) {
        let granted = AccessibilityHelper.checkAndPrompt()
        if !granted {
            print("⚠️  Accessibility permissions not granted yet. Middle click won't work until you allow it in System Settings.")
        }

        setupStatusItem()
        multitouchManager.start()

        // Re-init devices on wake from sleep
        NSWorkspace.shared.notificationCenter.addObserver(
            self,
            selector: #selector(handleWake),
            name: NSWorkspace.didWakeNotification,
            object: nil
        )
    }

    public func applicationWillTerminate(_ notification: Notification) {
        multitouchManager.stop()
    }

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.title = "3"

        let menu = NSMenu()

        let titleItem = NSMenuItem(title: "Three Finger Tap", action: nil, keyEquivalent: "")
        titleItem.isEnabled = false
        menu.addItem(titleItem)

        menu.addItem(NSMenuItem.separator())

        let toggleItem = NSMenuItem(title: "Enabled", action: #selector(toggleEnabled(_:)), keyEquivalent: "e")
        toggleItem.target = self
        toggleItem.state = .on
        menu.addItem(toggleItem)

        menu.addItem(NSMenuItem.separator())

        let quitItem = NSMenuItem(title: "Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        menu.addItem(quitItem)

        statusItem.menu = menu
    }

    @objc private func toggleEnabled(_ sender: NSMenuItem) {
        isEnabled.toggle()
        sender.state = isEnabled ? .on : .off
        TapDetector.shared.isEnabled = isEnabled
        statusItem.button?.title = isEnabled ? "3" : "–"
    }

    @objc private func handleWake() {
        multitouchManager.stop()
        multitouchManager.start()
    }
}
