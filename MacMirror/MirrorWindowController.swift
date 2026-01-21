import AppKit
import SwiftUI

class MirrorWindowController {
    private var window: NSWindow?
    private let cameraManager = CameraManager()
    private var eventMonitor: Any?
    
    private let windowWidth: CGFloat = 530
    private let windowHeight: CGFloat = 410
    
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
            NSRect(x: 0, y: 0, width: windowWidth - 20, height: windowHeight - 20),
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
                NSRect(x: (window?.frame.origin.x ?? 0) - 10,
                       y: (window?.frame.origin.y ?? 0) - 10,
                       width: windowWidth, height: windowHeight),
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
            contentRect: NSRect(x: 0, y: 0, width: windowWidth, height: windowHeight),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        
        window?.contentView = contentView
        window?.isOpaque = false
        window?.backgroundColor = .clear
        window?.level = .floating
        window?.hasShadow = true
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
