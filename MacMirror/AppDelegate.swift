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
