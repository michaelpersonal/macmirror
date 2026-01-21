# 🪞 MacMirror

A lightweight macOS menu bar app that shows a quick mirror with LED frame lighting — perfect for checking yourself before video calls.

## Features

- **Menu bar app** — Click to show, click again to hide. No dock icon clutter.
- **Rectangular mirror** — Clean 480×360 window with rounded corners
- **LED frame lighting** — Warm white glow around the mirror, just like modern bathroom mirrors
- **Adjustable brightness** — Toggle light on/off, adjust brightness with +/- buttons
- **Privacy focused** — Camera only runs when mirror is visible
- **Fast & native** — Built with Swift/SwiftUI, launches instantly

## Installation

### Build from Source

Requires Xcode 15+ and macOS 13+.

```bash
# Clone the repo
git clone https://github.com/michaelpersonal/macmirror.git
cd macmirror

# Generate Xcode project (requires xcodegen)
brew install xcodegen
xcodegen generate
sed -i '' 's/objectVersion = 77/objectVersion = 56/' MacMirror.xcodeproj/project.pbxproj

# Build
xcodebuild -project MacMirror.xcodeproj -scheme MacMirror -configuration Release build

# Run
open ~/Library/Developer/Xcode/DerivedData/MacMirror-*/Build/Products/Release/MacMirror.app
```

Or open `MacMirror.xcodeproj` in Xcode and build directly.

## Usage

1. **Launch** — MacMirror appears as a circle icon in your menu bar
2. **Left-click** the icon — Mirror window appears centered on screen
3. **Hover** over mirror — Control buttons appear in bottom-right corner
   - 💡 Toggle LED frame on/off
   - ➕ Increase brightness
   - ➖ Decrease brightness
4. **Left-click again** or press **Esc** — Mirror hides
5. **Right-click** the icon — Menu with About and Quit options

## Tech Stack

- Swift 5
- SwiftUI
- AVFoundation (camera capture)
- AppKit (menu bar, window management)

## Privacy

- Camera permission requested on first launch
- Camera only active when mirror window is visible
- No data collection, no network requests
- Runs entirely locally

## License

MIT

---

Made with ❤️ for quick self-checks before video calls.
