# MacMirror Design

> A lightweight macOS menu bar app that shows a circular mirror with an LED ring light frame.

## Overview

**Purpose:** Quick self-check before video calls - pop open a mirror, check your appearance, close it.

**Core Experience:**
- Click menu bar icon → mirror appears centered on screen
- See yourself reflected (horizontally flipped, like a real mirror)
- Glowing LED ring surrounds the circular video feed
- Scroll to adjust ring brightness
- Click menu bar icon again (or Esc) → mirror hides instantly
- Camera turns off when hidden (privacy + battery)

## Visual Design

- **Shape:** Circular, ~450px diameter
- **Window:** Borderless, no title bar, floats above normal windows
- **Video:** Fills the circle, horizontally flipped (mirror-style)
- **LED Ring:** Soft gradient glow around the edge, ~20-30px wide, warm white color
- **Shadow:** Subtle shadow beneath to make it "float" on screen

## Technical Approach

**Platform:** Native macOS app using Swift + SwiftUI

**Why native:**
- Instant launch (< 0.5 sec)
- Minimal resource usage when hidden
- Native camera access, no browser overhead
- Proper menu bar app behavior
- Small app size (~5-10 MB)

**Key Components:**

| Component | Responsibility |
|-----------|---------------|
| Menu Bar Controller | Status item icon, click to toggle mirror |
| Mirror Window | Borderless, circular-masked NSWindow |
| Camera Manager | AVCaptureSession, starts/stops with visibility |
| Ring Light View | SwiftUI radial gradient, animates brightness |

**Camera Handling:**
- Request permission on first launch
- Start capture only when mirror is shown
- Stop immediately when hidden
- Handle camera-in-use gracefully (show message)

**Window Behavior:**
- Appears centered on active screen
- Floats above normal windows (not full-screen apps)
- No dock icon (LSUIElement = true)
- Esc key dismisses

## Interactions

**Brightness Control:**
- Scroll wheel anywhere on mirror → adjusts ring brightness
- Range: 0% (barely visible) → 100% (bright glow)
- Default: ~40%
- Preference saved between sessions

**Menu Bar:**
- Icon: small circle with ring (suggests mirror/ring light)
- Left-click: toggle mirror on/off
- Right-click: menu with "Quit MacMirror" and "About"

**Animations:**
- Show: scale-up + fade-in (0.2s)
- Hide: fade-out (0.15s)
- Brightness: smooth transition (0.1s)

**Edge Cases:**
- Camera permission denied → message with link to System Preferences
- Camera in use → "Camera busy" message in circle
- Multiple displays → appears on display where menu bar was clicked

## Out of Scope (v1)

Intentionally omitted to keep it simple:

- ❌ Screenshot/photo capture
- ❌ Video recording
- ❌ Filters or effects
- ❌ Ring color temperature adjustment
- ❌ Multiple window shapes
- ❌ Resizing
- ❌ Settings window
- ❌ Keyboard shortcut

## Future Possibilities

Only if needed after using v1:

- Launch at login option
- Draggable position (remember placement)
- Keyboard shortcut toggle
