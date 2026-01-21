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
