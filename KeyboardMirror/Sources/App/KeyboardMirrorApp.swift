import SwiftUI
import AppKit

@main
struct KeyboardMirrorApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    var window: NSWindow!

    func applicationDidFinishLaunching(_ notification: Notification) {
        // 0. Permission Check - Handled by KeyboardMonitor with polling
        // No blocking alert here.


        // 1. Single Instance Check (Robust PID File + Bundle Check)
        let pidFile = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".keyboard_mirror.pid")
        
        // A. Check for existing instance via PID file (Most Reliable for Toggling)
        if let data = try? Data(contentsOf: pidFile),
           let pidString = String(data: data, encoding: .utf8),
           let pid = Int32(pidString.trimmingCharacters(in: .whitespacesAndNewlines)) {
            
            // Check if this PID is actually running
            let app = NSRunningApplication(processIdentifier: pid)
            if let runningApp = app, runningApp.isTerminated == false {
                 print("Found existing instance (PID: \(pid)). Toggling OFF.")
                 runningApp.terminate()
                 
                 // If it refuses to die, force it
                 DispatchQueue.global().asyncAfter(deadline: .now() + 0.2) {
                     if !runningApp.isTerminated {
                         kill(pid, SIGKILL)
                     }
                 }
                 
                 // Remove PID file and Exit Self
                 try? FileManager.default.removeItem(at: pidFile)
                 NSApp.terminate(nil)
                 return
            }
        }
        
        // B. Secondary Check: Bundle ID (Fallback)
        let bundleID = "com.paolopuglielli.keyboardmirror.v2"
        let runningApps = NSRunningApplication.runningApplications(withBundleIdentifier: bundleID)
        let myPID = ProcessInfo.processInfo.processIdentifier
        
        for app in runningApps {
            if app.processIdentifier != myPID {
                 print("Found instance via Bundle ID (PID: \(app.processIdentifier)). Terminating.")
                 app.terminate()
                 NSApp.terminate(nil)
                 return
            }
        }
        
        // C. If we are here, we are the new instance (Toggle ON). Write our PID.
        try? "\(myPID)".write(to: pidFile, atomically: true, encoding: .utf8)
        
        // 2. Create Borderless Window (Transparent)
        // Default "Medium Small" Size: 600pt width (User Requested)
        let window = MovableWindow(
            contentRect: NSRect(x: 0, y: 0, width: 600, height: 220),
            styleMask: [.borderless, .resizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        window.minSize = NSSize(width: 350, height: 100)
        
        // Persistence: Remember size and position across relaunches
        window.setFrameAutosaveName("KeyboardMirrorMainWindow")
        window.isRestorable = true
        
        // 3. Visual Configuration (Liquid Glass)
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = true // Enable system shadow
        
        // 4. Window Behavior
        window.level = .floating
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        window.isMovableByWindowBackground = true
        
        // Extra Transparency Settings
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        
        // 5. Host SwiftUI Content
        let rootView = KeyboardView()
            // Internal padding is handled by KeyboardView (12pt)
            // We apply the glass background directly to it
            .background(
                Material.ultraThinMaterial,
                in: RoundedRectangle(cornerRadius: 24, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(Color.white.opacity(0.15), lineWidth: 1)
            )
            // Native Shadow is handled by the Window
            .environment(\.colorScheme, .dark)

        let hostingView = NSHostingView(rootView: rootView)
        hostingView.translatesAutoresizingMaskIntoConstraints = false
        hostingView.wantsLayer = true
        hostingView.layer?.backgroundColor = NSColor.clear.cgColor
        
        window.contentView = hostingView
        window.invalidateShadow() // Force shadow update
        
        self.window = window
        window.delegate = self
        
        // Force Initial Aspect Ratio
        let currentFrame = window.frame
        let width = currentFrame.width
        // Padding Logic: 
        // 12 (Inner Key Left) + 12 (Inner Key Right) = 24
        // Total Width Consumed = 24
        let padding: CGFloat = 24.0
        let gridRatio: CGFloat = 3.0
        let height = (width - padding) / gridRatio + padding
        
        window.setFrame(NSRect(x: currentFrame.minX, y: currentFrame.minY, width: width, height: height), display: true)
        
        window.orderFront(nil)
    }
    
    // Enforce Aspect Ratio manually using LINEAR FORMULA
    // Height = (Width - HorizontalPadding) / GridRatio + VerticalPadding
    func windowWillResize(_ sender: NSWindow, to frameSize: NSSize) -> NSSize {
        let padding: CGFloat = 24.0 
        let gridRatio: CGFloat = 3.0
        
        var newHeight = (frameSize.width - padding) / gridRatio + padding
        if newHeight < 100 { newHeight = 100 }
        
        return NSSize(width: frameSize.width, height: newHeight)
    }
    
    func application(_ application: NSApplication, open urls: [URL]) {
        for url in urls {
             if url.host == "toggle" {
                 if let window = self.window {
                     if window.isVisible {
                         window.orderOut(nil)
                     } else {
                         // Do not steal focus ("makeKey"). Just show the window.
                         window.orderFront(nil)
                     }
                 }
             }
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        let pidFile = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".keyboard_mirror.pid")
        try? FileManager.default.removeItem(at: pidFile)
    }

}

class MovableWindow: NSWindow {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
    

    
    override func keyDown(with event: NSEvent) {
        // Handle Cmd+Q explicitly since we are blocking standard processing
        if event.keyCode == 12 && event.modifierFlags.contains(.command) {
            NSApp.terminate(nil)
            return
        }
        // Swallow all other events to prevent system beep
    }
}
