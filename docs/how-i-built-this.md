# How I Built MacMirror

A retrospective on building a macOS menu bar mirror app with LED frame lighting using AI-assisted development.

## The Idea

I was on a video call and caught myself awkwardly checking my reflection in my phone before the meeting started — just like the photo I took of myself doing exactly that. I thought: *why isn't there a simple Mac app that does this?*

I wanted something that:
- Lives in the menu bar (no dock clutter)
- Shows my camera feed instantly
- Looks nice (not just a raw camera window)
- Gets out of the way quickly

## Tech Stack Decisions

| Choice | Why |
|--------|-----|
| **Swift + SwiftUI** | Native = fast launch (<0.5s), small binary, proper macOS integration |
| **AVFoundation** | Direct camera access, efficient frame capture |
| **AppKit** | Menu bar status item, borderless window management |
| **XcodeGen** | Generate Xcode project from simple YAML config |

I specifically avoided Electron — this needed to be instant and lightweight, not a 150MB Chrome wrapper.

## The Build Process

### Phase 1: Design Through Dialogue

I used a brainstorming approach where Claude asked me one question at a time with multiple choice options. This made it easy to think through decisions without getting overwhelmed:

**Key prompts that shaped the design:**

| My Response | What It Decided |
|-------------|-----------------|
| "Quick check before video calls" | Menu bar app, not always-on |
| "Yes, mirror-style (flipped)" | Horizontally flip camera feed |
| "Decorative frame" | Add visual styling, not just raw video |
| "LED ring light style" | The distinctive glow effect |
| "Adjustable brightness" | Scroll wheel control (later changed to buttons) |
| "Menu bar app" | No dock icon, click to toggle |

### Phase 2: Implementation Plan

After the design was clear, we created a detailed 10-task implementation plan:

1. Create Xcode project with LSUIElement (no dock icon)
2. Menu bar controller with status item
3. Basic mirror window with show/hide
4. Camera capture manager (AVFoundation)
5. Display camera feed in mirror
6. LED ring light effect with brightness control
7. Persist brightness setting
8. Keyboard dismiss (Esc) and animations
9. Left-click toggle vs right-click menu
10. Final polish

Each task built on the previous one, with commits after each step.

### Phase 3: Iteration Based on Feedback

This is where the real magic happened. After the initial build, I tested it and provided feedback:

**Iteration 1: Button Controls**

> "I don't see the wheel on the mirror. how about to create a light button 'on/off', and up/down arrow for brighter/dimmer"

I showed a reference image of physical buttons. The scroll wheel was invisible/non-obvious, so we replaced it with explicit button controls that appear on hover.

**Iteration 2: Rectangular Design**

> "can you make the frame and light similar to attached"

I sent a photo of a modern bathroom mirror with a clean rectangular LED frame strip. We completely redesigned from circular to rectangular, changing the whole aesthetic to match real-world LED mirrors.

## Challenges & Solutions

### XcodeGen Compatibility Issue

**Problem:** XcodeGen 2.44.1 generated project format version 77, but my Xcode 15.4 only supports up to version 56.

**Error:** `The project 'MacMirror' cannot be opened because it is in a future Xcode project file format (77)`

**Solution:** Patch the generated project file:
```bash
sed -i '' 's/objectVersion = 77/objectVersion = 56/' MacMirror.xcodeproj/project.pbxproj
```

This became part of the standard build process.

### Camera Privacy

**Problem:** Need to handle camera permissions gracefully.

**Solution:** 
- Check `AVCaptureDevice.authorizationStatus` on init
- Show friendly message with button to open System Preferences
- Only run camera when window is visible (privacy + battery)

## Key Prompts That Worked

| Prompt | Result |
|--------|--------|
| "I'd like to create a macbook application that allows me to create a 'mirror' so I can check on myself, similar to the attachment" | Started the whole project with clear intent + visual reference |
| Answering multiple choice questions (a, b, c) | Rapid design decisions without overthinking |
| "yes" to continue at each checkpoint | Kept momentum going through implementation |
| Sharing reference images for UI changes | Visual feedback > text descriptions for design |
| "update the doc and commit the changes" | Kept documentation in sync with code |

## Lessons Learned

### What Worked Well

1. **One question at a time** — Multiple choice questions made design decisions fast and focused
2. **Visual references** — Sharing images of what I wanted was more effective than describing it
3. **Incremental commits** — Each feature was a separate commit, easy to track progress
4. **Test and iterate** — Running the app between changes caught UX issues early
5. **Subagent-driven development** — Breaking work into independent tasks with fresh context

### What I'd Do Differently

1. **Research XcodeGen compatibility first** — Would have saved debugging time
2. **Start with rectangular design** — The circular → rectangular pivot was significant rework
3. **Design controls upfront** — Scroll wheel was invisible; buttons were obvious in hindsight

## Final Stats

- **Time:** ~1 hour from idea to working app
- **Commits:** 16 total
- **Lines of Swift:** ~400
- **App size:** ~5MB (vs 150MB+ for Electron equivalent)

## The Result

A clean, fast, native macOS app that does exactly one thing well: shows me a quick mirror when I need it before video calls. Click the menu bar, check myself, press Esc, done.

---

*Built with Claude AI assistance using the superpowers workflow: brainstorm → plan → execute → iterate*
