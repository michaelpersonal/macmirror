# MacMirror Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Build a native macOS menu bar app that displays a circular mirror with an LED ring light frame.

**Architecture:** Menu bar app (LSUIElement) using SwiftUI for UI and AVFoundation for camera. The app has no dock icon, lives in the menu bar, and shows a floating borderless window with the mirror when clicked.

**Tech Stack:** Swift 5, SwiftUI, AppKit (NSWindow customization), AVFoundation (camera capture)

---

## Task 1: Create Xcode Project

**Files:**
- Create: `MacMirror.xcodeproj` (Xcode project)
- Create: `MacMirror/MacMirrorApp.swift`
- Create: `MacMirror/Info.plist`

**Step 1: Create the Xcode project**

Run in terminal:
```bash
cd /Users/zhisongguo/code/macmirror
mkdir -p MacMirror
```

Then create `MacMirror/MacMirrorApp.swift`:
```swift
import SwiftUI

@main
struct MacMirrorApp: App {
    var body: some Scene {
        WindowGroup {
            Text("MacMirror")
        }
    }
}
```

**Step 2: Create the Xcode project file**

Create `project.yml` for XcodeGen:
```yaml
name: MacMirror
options:
  bundleIdPrefix: com.macmirror
  deploymentTarget:
    macOS: "13.0"
targets:
  MacMirror:
    type: application
    platform: macOS
    sources:
      - MacMirror
    settings:
      INFOPLIST_FILE: MacMirror/Info.plist
      PRODUCT_BUNDLE_IDENTIFIER: com.macmirror.app
      MARKETING_VERSION: "1.0.0"
      CURRENT_PROJECT_VERSION: 1
      MACOSX_DEPLOYMENT_TARGET: "13.0"
```

**Step 3: Create Info.plist with LSUIElement**

Create `MacMirror/Info.plist`:
```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>LSUIElement</key>
    <true/>
    <key>NSCameraUsageDescription</key>
    <string>MacMirror needs camera access to show your reflection.</string>
</dict>
</plist>
```

**Step 4: Generate Xcode project**

Run:
```bash
cd /Users/zhisongguo/code/macmirror
brew install xcodegen  # if not installed
xcodegen generate
```
Expected: Creates `MacMirror.xcodeproj`

**Step 5: Build to verify**

Run:
```bash
xcodebuild -project MacMirror.xcodeproj -scheme MacMirror -configuration Debug build
```
Expected: BUILD SUCCEEDED

**Step 6: Commit**

```bash
git add .
git commit -m "feat: initial Xcode project setup with LSUIElement"
```

---

## Task 2: Menu Bar Controller

**Files:**
- Create: `MacMirror/AppDelegate.swift`
- Modify: `MacMirror/MacMirrorApp.swift`

**Step 1: Create AppDelegate with menu bar item**

Create `MacMirror/AppDelegate.swift`:
```swift
import AppKit
import SwiftUI

class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        setupMenuBar()
    }
    
    private func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "circle.circle", accessibilityDescription: "MacMirror")
            button.action = #selector(toggleMirror)
            button.target = self
        }
        
        // Right-click menu
        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "About MacMirror", action: #selector(showAbout), keyEquivalent: ""))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Quit", action: #selector(quitApp), keyEquivalent: "q"))
        statusItem?.menu = menu
    }
    
    @objc private func toggleMirror() {
        print("Toggle mirror - TODO")
    }
    
    @objc private func showAbout() {
        NSApp.orderFrontStandardAboutPanel()
    }
    
    @objc private func quitApp() {
        NSApp.terminate(nil)
    }
}
```

**Step 2: Update MacMirrorApp to use AppDelegate**

Replace `MacMirror/MacMirrorApp.swift`:
```swift
import SwiftUI

@main
struct MacMirrorApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}
```

**Step 3: Build and run to verify menu bar icon appears**

Run:
```bash
xcodebuild -project MacMirror.xcodeproj -scheme MacMirror -configuration Debug build
open /Users/zhisongguo/code/macmirror/build/Debug/MacMirror.app
```
Expected: App launches with icon in menu bar, right-click shows menu with Quit option

**Step 4: Commit**

```bash
git add .
git commit -m "feat: add menu bar controller with status item"
```

---

## Task 3: Mirror Window (Basic)

**Files:**
- Create: `MacMirror/MirrorWindow.swift`
- Create: `MacMirror/MirrorView.swift`
- Modify: `MacMirror/AppDelegate.swift`

**Step 1: Create MirrorView (placeholder)**

Create `MacMirror/MirrorView.swift`:
```swift
import SwiftUI

struct MirrorView: View {
    var body: some View {
        ZStack {
            // Placeholder - will be camera feed
            Circle()
                .fill(Color.black)
            
            Text("Mirror")
                .foregroundColor(.white)
        }
        .frame(width: 450, height: 450)
    }
}
```

**Step 2: Create MirrorWindow controller**

Create `MacMirror/MirrorWindow.swift`:
```swift
import AppKit
import SwiftUI

class MirrorWindowController {
    private var window: NSWindow?
    
    var isVisible: Bool {
        window?.isVisible ?? false
    }
    
    func toggle() {
        if isVisible {
            hide()
        } else {
            show()
        }
    }
    
    func show() {
        if window == nil {
            createWindow()
        }
        
        window?.center()
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
    
    func hide() {
        window?.orderOut(nil)
    }
    
    private func createWindow() {
        let contentView = NSHostingView(rootView: MirrorView())
        
        window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 450, height: 450),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        
        window?.contentView = contentView
        window?.isOpaque = false
        window?.backgroundColor = .clear
        window?.level = .floating
        window?.hasShadow = true
        
        // Make window circular
        window?.contentView?.wantsLayer = true
        window?.contentView?.layer?.cornerRadius = 225
        window?.contentView?.layer?.masksToBounds = true
    }
}
```

**Step 3: Wire up AppDelegate to use MirrorWindowController**

Update `MacMirror/AppDelegate.swift` - add property and update methods:
```swift
import AppKit
import SwiftUI

class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem?
    private let mirrorWindow = MirrorWindowController()
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        setupMenuBar()
    }
    
    private func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "circle.circle", accessibilityDescription: "MacMirror")
            button.action = #selector(toggleMirror)
            button.target = self
            
            // Left-click action (not right-click menu)
            button.sendAction(on: [.leftMouseUp])
        }
        
        // Setup right-click menu separately
        setupMenu()
    }
    
    private func setupMenu() {
        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "About MacMirror", action: #selector(showAbout), keyEquivalent: ""))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Quit", action: #selector(quitApp), keyEquivalent: "q"))
        
        // Attach menu for right-click
        statusItem?.button?.menu = menu
    }
    
    @objc private func toggleMirror() {
        mirrorWindow.toggle()
    }
    
    @objc private func showAbout() {
        NSApp.orderFrontStandardAboutPanel()
    }
    
    @objc private func quitApp() {
        NSApp.terminate(nil)
    }
}
```

**Step 4: Build and run to verify window appears**

Run:
```bash
xcodebuild -project MacMirror.xcodeproj -scheme MacMirror -configuration Debug build
open build/Debug/MacMirror.app
```
Expected: Click menu bar icon → black circular window appears centered. Click again → hides.

**Step 5: Commit**

```bash
git add .
git commit -m "feat: add basic circular mirror window with show/hide toggle"
```

---

## Task 4: Camera Capture Manager

**Files:**
- Create: `MacMirror/CameraManager.swift`

**Step 1: Create CameraManager**

Create `MacMirror/CameraManager.swift`:
```swift
import AVFoundation
import CoreImage

class CameraManager: NSObject, ObservableObject {
    @Published var currentFrame: CGImage?
    @Published var isAuthorized = false
    @Published var isCameraBusy = false
    
    private let captureSession = AVCaptureSession()
    private let videoOutput = AVCaptureVideoDataOutput()
    private let sessionQueue = DispatchQueue(label: "camera.session")
    private let context = CIContext()
    
    override init() {
        super.init()
        checkAuthorization()
    }
    
    func checkAuthorization() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            isAuthorized = true
            setupCamera()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                DispatchQueue.main.async {
                    self?.isAuthorized = granted
                    if granted {
                        self?.setupCamera()
                    }
                }
            }
        default:
            isAuthorized = false
        }
    }
    
    private func setupCamera() {
        sessionQueue.async { [weak self] in
            self?.configureSession()
        }
    }
    
    private func configureSession() {
        captureSession.beginConfiguration()
        captureSession.sessionPreset = .high
        
        // Get front camera (FaceTime camera)
        guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front)
                ?? AVCaptureDevice.default(for: .video) else {
            DispatchQueue.main.async {
                self.isCameraBusy = true
            }
            return
        }
        
        do {
            let input = try AVCaptureDeviceInput(device: camera)
            if captureSession.canAddInput(input) {
                captureSession.addInput(input)
            }
        } catch {
            DispatchQueue.main.async {
                self.isCameraBusy = true
            }
            return
        }
        
        videoOutput.setSampleBufferDelegate(self, queue: DispatchQueue(label: "camera.frame"))
        videoOutput.alwaysDiscardsLateVideoFrames = true
        
        if captureSession.canAddOutput(videoOutput) {
            captureSession.addOutput(videoOutput)
        }
        
        // Mirror the video (like a real mirror)
        if let connection = videoOutput.connection(with: .video) {
            connection.isVideoMirrored = true
        }
        
        captureSession.commitConfiguration()
    }
    
    func start() {
        sessionQueue.async { [weak self] in
            guard let self = self, !self.captureSession.isRunning else { return }
            self.captureSession.startRunning()
        }
    }
    
    func stop() {
        sessionQueue.async { [weak self] in
            guard let self = self, self.captureSession.isRunning else { return }
            self.captureSession.stopRunning()
        }
    }
}

extension CameraManager: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        
        let ciImage = CIImage(cvPixelBuffer: pixelBuffer)
        guard let cgImage = context.createCGImage(ciImage, from: ciImage.extent) else { return }
        
        DispatchQueue.main.async {
            self.currentFrame = cgImage
        }
    }
}
```

**Step 2: Build to verify no errors**

Run:
```bash
xcodebuild -project MacMirror.xcodeproj -scheme MacMirror -configuration Debug build
```
Expected: BUILD SUCCEEDED

**Step 3: Commit**

```bash
git add .
git commit -m "feat: add CameraManager with AVFoundation capture"
```

---

## Task 5: Display Camera Feed in Mirror

**Files:**
- Modify: `MacMirror/MirrorView.swift`
- Modify: `MacMirror/MirrorWindowController.swift`

**Step 1: Update MirrorView to display camera feed**

Replace `MacMirror/MirrorView.swift`:
```swift
import SwiftUI

struct MirrorView: View {
    @ObservedObject var cameraManager: CameraManager
    
    var body: some View {
        ZStack {
            // Background
            Circle()
                .fill(Color.black)
            
            // Camera feed or status message
            if !cameraManager.isAuthorized {
                VStack(spacing: 12) {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.gray)
                    Text("Camera access needed")
                        .foregroundColor(.white)
                    Button("Open Settings") {
                        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Camera") {
                            NSWorkspace.shared.open(url)
                        }
                    }
                    .buttonStyle(.borderedProminent)
                }
            } else if cameraManager.isCameraBusy {
                VStack(spacing: 12) {
                    Image(systemName: "camera.badge.ellipsis")
                        .font(.system(size: 40))
                        .foregroundColor(.gray)
                    Text("Camera is busy")
                        .foregroundColor(.white)
                }
            } else if let frame = cameraManager.currentFrame {
                Image(decorative: frame, scale: 1.0)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 450, height: 450)
                    .clipShape(Circle())
            } else {
                ProgressView()
                    .scaleEffect(1.5)
            }
        }
        .frame(width: 450, height: 450)
    }
}
```

**Step 2: Update MirrorWindowController to manage camera**

Replace `MacMirror/MirrorWindow.swift`:
```swift
import AppKit
import SwiftUI

class MirrorWindowController {
    private var window: NSWindow?
    private let cameraManager = CameraManager()
    
    var isVisible: Bool {
        window?.isVisible ?? false
    }
    
    func toggle() {
        if isVisible {
            hide()
        } else {
            show()
        }
    }
    
    func show() {
        if window == nil {
            createWindow()
        }
        
        cameraManager.start()
        window?.center()
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
    
    func hide() {
        window?.orderOut(nil)
        cameraManager.stop()
    }
    
    private func createWindow() {
        let contentView = NSHostingView(rootView: MirrorView(cameraManager: cameraManager))
        
        window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 450, height: 450),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        
        window?.contentView = contentView
        window?.isOpaque = false
        window?.backgroundColor = .clear
        window?.level = .floating
        window?.hasShadow = true
        
        // Make window circular
        window?.contentView?.wantsLayer = true
        window?.contentView?.layer?.cornerRadius = 225
        window?.contentView?.layer?.masksToBounds = true
    }
}
```

**Step 3: Build and run to verify camera appears**

Run:
```bash
xcodebuild -project MacMirror.xcodeproj -scheme MacMirror -configuration Debug build
open build/Debug/MacMirror.app
```
Expected: Click menu bar icon → circular window shows camera feed (mirrored). Grant camera permission if prompted.

**Step 4: Commit**

```bash
git add .
git commit -m "feat: display camera feed in circular mirror window"
```

---

## Task 6: LED Ring Light Effect

**Files:**
- Modify: `MacMirror/MirrorView.swift`

**Step 1: Add LED ring overlay**

Update `MacMirror/MirrorView.swift` to add ring light:
```swift
import SwiftUI

struct MirrorView: View {
    @ObservedObject var cameraManager: CameraManager
    @State private var ringBrightness: Double = 0.4
    
    private let ringWidth: CGFloat = 25
    private let mirrorSize: CGFloat = 450
    
    var body: some View {
        ZStack {
            // LED Ring (behind the mirror)
            Circle()
                .stroke(
                    RadialGradient(
                        gradient: Gradient(colors: [
                            Color.white.opacity(ringBrightness * 0.9),
                            Color(red: 1.0, green: 0.95, blue: 0.85).opacity(ringBrightness),
                            Color(red: 1.0, green: 0.9, blue: 0.7).opacity(ringBrightness * 0.5),
                            Color.clear
                        ]),
                        center: .center,
                        startRadius: mirrorSize / 2 - ringWidth,
                        endRadius: mirrorSize / 2 + ringWidth
                    ),
                    lineWidth: ringWidth * 2
                )
                .frame(width: mirrorSize, height: mirrorSize)
                .blur(radius: 8)
            
            // Inner glow
            Circle()
                .stroke(
                    Color.white.opacity(ringBrightness * 0.3),
                    lineWidth: 2
                )
                .frame(width: mirrorSize - ringWidth * 2 - 4, height: mirrorSize - ringWidth * 2 - 4)
                .blur(radius: 2)
            
            // Mirror content (camera feed)
            mirrorContent
                .frame(width: mirrorSize - ringWidth * 2, height: mirrorSize - ringWidth * 2)
                .clipShape(Circle())
        }
        .frame(width: mirrorSize, height: mirrorSize)
        .onScrollWheel { delta in
            let newBrightness = ringBrightness - delta * 0.01
            ringBrightness = max(0, min(1, newBrightness))
        }
    }
    
    @ViewBuilder
    private var mirrorContent: some View {
        ZStack {
            Circle()
                .fill(Color.black)
            
            if !cameraManager.isAuthorized {
                VStack(spacing: 12) {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.gray)
                    Text("Camera access needed")
                        .foregroundColor(.white)
                    Button("Open Settings") {
                        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Camera") {
                            NSWorkspace.shared.open(url)
                        }
                    }
                    .buttonStyle(.borderedProminent)
                }
            } else if cameraManager.isCameraBusy {
                VStack(spacing: 12) {
                    Image(systemName: "camera.badge.ellipsis")
                        .font(.system(size: 40))
                        .foregroundColor(.gray)
                    Text("Camera is busy")
                        .foregroundColor(.white)
                }
            } else if let frame = cameraManager.currentFrame {
                Image(decorative: frame, scale: 1.0)
                    .resizable()
                    .scaledToFill()
            } else {
                ProgressView()
                    .scaleEffect(1.5)
            }
        }
    }
}

// Scroll wheel modifier
struct ScrollWheelModifier: ViewModifier {
    let action: (CGFloat) -> Void
    
    func body(content: Content) -> some View {
        content.background(
            ScrollWheelView(action: action)
        )
    }
}

struct ScrollWheelView: NSViewRepresentable {
    let action: (CGFloat) -> Void
    
    func makeNSView(context: Context) -> NSView {
        let view = ScrollWheelNSView()
        view.action = action
        return view
    }
    
    func updateNSView(_ nsView: NSView, context: Context) {}
}

class ScrollWheelNSView: NSView {
    var action: ((CGFloat) -> Void)?
    
    override func scrollWheel(with event: NSEvent) {
        action?(event.deltaY)
    }
}

extension View {
    func onScrollWheel(action: @escaping (CGFloat) -> Void) -> some View {
        modifier(ScrollWheelModifier(action: action))
    }
}
```

**Step 2: Build and run to verify ring light**

Run:
```bash
xcodebuild -project MacMirror.xcodeproj -scheme MacMirror -configuration Debug build
open build/Debug/MacMirror.app
```
Expected: Mirror now has a warm glowing ring around it. Scroll wheel adjusts brightness.

**Step 3: Commit**

```bash
git add .
git commit -m "feat: add LED ring light effect with scroll brightness control"
```

---

## Task 7: Persist Brightness Setting

**Files:**
- Modify: `MacMirror/MirrorView.swift`

**Step 1: Add UserDefaults persistence**

Update the `ringBrightness` property in `MirrorView.swift`:
```swift
import SwiftUI

struct MirrorView: View {
    @ObservedObject var cameraManager: CameraManager
    @AppStorage("ringBrightness") private var ringBrightness: Double = 0.4
    
    // ... rest of the view stays the same
```

**Step 2: Build and verify persistence**

Run:
```bash
xcodebuild -project MacMirror.xcodeproj -scheme MacMirror -configuration Debug build
open build/Debug/MacMirror.app
```
Expected: Change brightness with scroll wheel, quit and reopen app, brightness is remembered.

**Step 3: Commit**

```bash
git add .
git commit -m "feat: persist ring brightness setting"
```

---

## Task 8: Keyboard Dismiss and Animations

**Files:**
- Modify: `MacMirror/MirrorWindow.swift`
- Modify: `MacMirror/MirrorView.swift`

**Step 1: Add Esc key to dismiss**

Update `MacMirror/MirrorWindow.swift` to handle keyboard:
```swift
import AppKit
import SwiftUI

class MirrorWindowController {
    private var window: NSWindow?
    private let cameraManager = CameraManager()
    private var eventMonitor: Any?
    
    var isVisible: Bool {
        window?.isVisible ?? false
    }
    
    func toggle() {
        if isVisible {
            hide()
        } else {
            show()
        }
    }
    
    func show() {
        if window == nil {
            createWindow()
        }
        
        cameraManager.start()
        
        // Animate in
        window?.alphaValue = 0
        window?.setFrame(
            NSRect(x: 0, y: 0, width: 420, height: 420),
            display: false
        )
        window?.center()
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        
        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.2
            context.timingFunction = CAMediaTimingFunction(name: .easeOut)
            window?.animator().alphaValue = 1
            window?.animator().setFrame(
                NSRect(x: (window?.frame.origin.x ?? 0) - 15,
                       y: (window?.frame.origin.y ?? 0) - 15,
                       width: 450, height: 450),
                display: true
            )
        }
        
        startEventMonitor()
    }
    
    func hide() {
        stopEventMonitor()
        
        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.15
            context.timingFunction = CAMediaTimingFunction(name: .easeIn)
            window?.animator().alphaValue = 0
        }, completionHandler: { [weak self] in
            self?.window?.orderOut(nil)
            self?.cameraManager.stop()
        })
    }
    
    private func createWindow() {
        let contentView = NSHostingView(rootView: MirrorView(cameraManager: cameraManager))
        
        window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 450, height: 450),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        
        window?.contentView = contentView
        window?.isOpaque = false
        window?.backgroundColor = .clear
        window?.level = .floating
        window?.hasShadow = true
        
        window?.contentView?.wantsLayer = true
        window?.contentView?.layer?.cornerRadius = 225
        window?.contentView?.layer?.masksToBounds = true
    }
    
    private func startEventMonitor() {
        eventMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            if event.keyCode == 53 { // Esc key
                self?.hide()
                return nil
            }
            return event
        }
    }
    
    private func stopEventMonitor() {
        if let monitor = eventMonitor {
            NSEvent.removeMonitor(monitor)
            eventMonitor = nil
        }
    }
}
```

**Step 2: Add smooth brightness animation**

Update `MirrorView.swift` - add animation to brightness changes:
```swift
.onScrollWheel { delta in
    withAnimation(.easeOut(duration: 0.1)) {
        let newBrightness = ringBrightness - delta * 0.01
        ringBrightness = max(0, min(1, newBrightness))
    }
}
```

**Step 3: Build and verify**

Run:
```bash
xcodebuild -project MacMirror.xcodeproj -scheme MacMirror -configuration Debug build
open build/Debug/MacMirror.app
```
Expected: 
- Mirror appears with scale-up + fade animation
- Press Esc → mirror fades out
- Brightness changes smoothly

**Step 4: Commit**

```bash
git add .
git commit -m "feat: add Esc dismiss and show/hide animations"
```

---

## Task 9: Left-Click vs Right-Click Menu Bar

**Files:**
- Modify: `MacMirror/AppDelegate.swift`

**Step 1: Fix menu bar to handle left vs right click properly**

Replace `MacMirror/AppDelegate.swift`:
```swift
import AppKit
import SwiftUI

class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem?
    private let mirrorWindow = MirrorWindowController()
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        setupMenuBar()
    }
    
    private func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "circle.circle.fill", accessibilityDescription: "MacMirror")
            button.action = #selector(handleClick)
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
            button.target = self
        }
    }
    
    @objc private func handleClick(_ sender: NSStatusBarButton) {
        guard let event = NSApp.currentEvent else { return }
        
        if event.type == .rightMouseUp {
            showMenu()
        } else {
            mirrorWindow.toggle()
        }
    }
    
    private func showMenu() {
        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "About MacMirror", action: #selector(showAbout), keyEquivalent: ""))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Quit", action: #selector(quitApp), keyEquivalent: "q"))
        
        statusItem?.menu = menu
        statusItem?.button?.performClick(nil)
        statusItem?.menu = nil
    }
    
    @objc private func showAbout() {
        NSApp.orderFrontStandardAboutPanel()
    }
    
    @objc private func quitApp() {
        NSApp.terminate(nil)
    }
}
```

**Step 2: Build and verify**

Run:
```bash
xcodebuild -project MacMirror.xcodeproj -scheme MacMirror -configuration Debug build
open build/Debug/MacMirror.app
```
Expected:
- Left-click menu bar icon → toggles mirror
- Right-click menu bar icon → shows context menu

**Step 3: Commit**

```bash
git add .
git commit -m "feat: separate left-click toggle from right-click menu"
```

---

## Task 10: Final Polish

**Files:**
- Create: `MacMirror/Assets.xcassets` (optional - for custom icon)
- Modify: `MacMirror/MirrorView.swift`

**Step 1: Add shadow to mirror for depth**

Update `MirrorView.swift` - add shadow to the ZStack:
```swift
var body: some View {
    ZStack {
        // ... existing content
    }
    .frame(width: mirrorSize, height: mirrorSize)
    .shadow(color: .black.opacity(0.3), radius: 20, x: 0, y: 10)
    .onScrollWheel { delta in
        // ... existing code
    }
}
```

**Step 2: Build final version**

Run:
```bash
xcodebuild -project MacMirror.xcodeproj -scheme MacMirror -configuration Release build
```
Expected: BUILD SUCCEEDED

**Step 3: Run and verify all features**

```bash
open build/Release/MacMirror.app
```

**Verification checklist:**
- [ ] Menu bar icon appears (no dock icon)
- [ ] Left-click toggles mirror
- [ ] Right-click shows menu with Quit
- [ ] Mirror shows camera feed (mirrored/flipped)
- [ ] LED ring glows around mirror
- [ ] Scroll wheel adjusts brightness
- [ ] Brightness persists after restart
- [ ] Esc key dismisses mirror
- [ ] Show/hide has smooth animation
- [ ] Camera stops when mirror hidden

**Step 4: Final commit**

```bash
git add .
git commit -m "feat: add shadow polish, complete MacMirror v1.0"
```

---

## Summary

You now have a complete MacMirror app with:
- Menu bar toggle (left-click show/hide, right-click menu)
- Circular mirror with camera feed (horizontally flipped)
- LED ring light effect with scroll wheel brightness control
- Persisted settings
- Smooth animations
- Esc to dismiss

**To run the finished app:**
```bash
cd /Users/zhisongguo/code/macmirror
xcodebuild -project MacMirror.xcodeproj -scheme MacMirror -configuration Release build
open build/Release/MacMirror.app
```
