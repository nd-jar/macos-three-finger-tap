# three-finger-tap

macOS menu bar app: 3-finger tap on trackpad → middle mouse click emulation.

## Tech Stack

- Swift 5.9+, Swift Package Manager
- MultitouchSupport.framework (private) — raw trackpad data
- CGEvent — middle click emulation
- AppKit — menu bar UI

## Build & Run

```bash
swift build
.build/debug/ThreeFingerTap
```

Requires Accessibility permissions (prompted on first launch).

## Architecture

- `main.swift` — entry point, `NSApplication` with `.accessory` policy (no Dock icon)
- `AppDelegate` — NSStatusItem menu bar app ("3" icon), enable/disable toggle, wake re-init
- `MultitouchManager` — bridge to prдоivate MultitouchSupport framework via `@_silgen_name`; registers C callback for trackpad contact frames
- `TapDetector` — singleton state machine: idle → tracking → emit. Detects 3-finger tap (vs swipe/hold)
- `MiddleClickEmitter` — posts CGEvent `otherMouseDown`/`otherMouseUp` (.center) at cursor position
- `AccessibilityHelper` — checks/prompts for Accessibility permissions via `AXIsProcessTrustedWithOptions`

## Key Details

- `MTContact` struct (96 bytes) mirrors the private framework's C struct. The stride was determined empirically via memory dump — do NOT change field count without re-verifying against raw memory.
- Tap detection thresholds: finger arrival spread < 50ms, total duration < 300ms, movement < 0.01 normalized units, exactly 3 fingers.
- `CFArrayGetValueAtIndex` is used to extract devices from `MTDeviceCreateList()` — direct Swift array cast crashes.
- Devices are re-initialized on wake from sleep (`NSWorkspace.didWakeNotification`).
- System 3-finger gestures (Look Up, etc.) may conflict — user should disable them in Trackpad settings.
