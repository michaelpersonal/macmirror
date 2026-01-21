# MacMirror Design

> A lightweight macOS menu bar app that shows a rectangular mirror with an LED frame strip.

## Overview

**Purpose:** Quick self-check before video calls - pop open a mirror, check your appearance, close it.

**Core Experience:**
- Click menu bar icon → mirror appears centered on screen
- See yourself reflected (horizontally flipped, like a real mirror)
- Clean white LED frame strip with warm diffuse glow
- Button controls to toggle light and adjust brightness
- Click menu bar icon again (or Esc) → mirror hides instantly
- Camera turns off when hidden (privacy + battery)

## Visual Design

- **Shape:** Rectangular, 480 × 360 pixels
- **Window:** Borderless, rounded corners (16px radius), floats above normal windows
- **Video:** Fills the rectangle, horizontally flipped (mirror-style)
- **LED Frame:** Clean white strip around the inner edge with warm diffuse glow behind
- **Controls:** Bottom-right corner - light on/off toggle, brightness +/- buttons (appear on hover)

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
| Mirror Window | Borderless, rectangular NSWindow |
| Camera Manager | AVCaptureSession, starts/stops with visibility |
| Mirror View | SwiftUI view with LED frame and controls |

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
- **Light button (💡):** Toggle LED frame on/off
- **Plus button (+):** Increase brightness by 10%
- **Minus button (-):** Decrease brightness by 10%
- Range: 20% → 100%
- Preference saved between sessions
- Controls appear on hover

**Menu Bar:**
- Icon: filled circle (suggests mirror)
- Left-click: toggle mirror on/off
- Right-click: menu with "About MacMirror" and "Quit"

**Animations:**
- Show: scale-up + fade-in (0.2s)
- Hide: fade-out (0.15s)
- Brightness: smooth transition (0.1s)

**Edge Cases:**
- Camera permission denied → message with link to System Preferences
- Camera in use → "Camera busy" message
- Multiple displays → appears on display where menu bar was clicked

## Out of Scope (v1)

Intentionally omitted to keep it simple:

- ❌ Screenshot/photo capture
- ❌ Video recording
- ❌ Filters or effects
- ❌ Color temperature adjustment
- ❌ Resizing
- ❌ Settings window
- ❌ Keyboard shortcut

## Future Possibilities

Only if needed after using v1:

- Launch at login option
- Draggable position (remember placement)
- Keyboard shortcut toggle
- Color temperature for LED frame
