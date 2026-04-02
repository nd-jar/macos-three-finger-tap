import CoreGraphics

enum MiddleClickEmitter {
    static func emit() {
        guard let currentPos = CGEvent(source: nil)?.location else { return }

        let mouseDown = CGEvent(
            mouseEventSource: nil,
            mouseType: .otherMouseDown,
            mouseCursorPosition: currentPos,
            mouseButton: .center
        )
        mouseDown?.post(tap: .cghidEventTap)

        let mouseUp = CGEvent(
            mouseEventSource: nil,
            mouseType: .otherMouseUp,
            mouseCursorPosition: currentPos,
            mouseButton: .center
        )
        mouseUp?.post(tap: .cghidEventTap)
    }
}
