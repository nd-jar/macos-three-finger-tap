import ApplicationServices

enum AccessibilityHelper {
    /// Checks if the app has Accessibility permissions.
    /// If not granted, shows the system prompt to the user.
    /// Returns `true` if already granted.
    @discardableResult
    static func checkAndPrompt() -> Bool {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue(): true] as CFDictionary
        return AXIsProcessTrustedWithOptions(options)
    }
}
