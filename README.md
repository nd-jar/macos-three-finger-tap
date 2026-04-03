# Three Finger Tap

A lightweight macOS menu bar app that converts a **3-finger tap** on the trackpad into a **middle mouse click**.

Works great with browsers — close tabs, open links in new tabs, and more.

## Features

- Runs silently in the menu bar (no Dock icon)
- Toggle on/off from the menu bar
- Distinguishes taps from swipes and holds
- Survives sleep/wake cycles
- Zero dependencies — pure Swift + system frameworks

## Requirements

- macOS 13+
- Accessibility permissions (prompted on first launch)

## Install

```bash
git clone https://github.com/nd-jar/macos-three-finger-tap.git
cd macos-three-finger-tap
swift build -c release
cp .build/release/ThreeFingerTap /usr/local/bin/
```

## Usage

```bash
ThreeFingerTap
```

A **"3"** icon appears in the menu bar. Tap three fingers on the trackpad simultaneously — a middle click is emitted at the cursor position.

Click the menu bar icon to toggle or quit.

## Troubleshooting

- **Middle click doesn't work** — grant Accessibility permissions in System Settings → Privacy & Security → Accessibility.
- **Conflicts with system gestures** — disable "Look Up & data detectors" in System Settings → Trackpad → Point & Click, as the system 3-finger tap gesture intercepts touches before this app.

## How It Works

The app uses Apple's private `MultitouchSupport.framework` to receive raw trackpad contact data. A state machine analyzes each frame to detect when exactly 3 fingers tap simultaneously (arrive within 50ms, release within 300ms, with minimal movement). On detection, a `CGEvent` middle mouse click is posted at the current cursor position.

## License

MIT
