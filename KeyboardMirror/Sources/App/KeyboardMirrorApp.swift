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
    private let pidFile = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".keyboard_mirror.pid")
    private let bundleID = "com.paolopuglielli.keyboardmirror.v2"
    private var toggleSignalSource: DispatchSourceSignal?
    private var keyboardToggleObserver: NSObjectProtocol?
    private let hotkeyManager = GlobalHotkeyManager()
    private var isOverlayVisible = true

    func applicationDidFinishLaunching(_ notification: Notification) {
        if handOffToExistingInstanceIfNeeded() {
            NSApp.terminate(nil)
            return
        }

        setupSignalToggle()
        observeKeyboardToggleShortcut()
        hotkeyManager.startToggleHotkey()

        let myPID = ProcessInfo.processInfo.processIdentifier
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
        window.animationBehavior = .none
        // window.isMovableByWindowBackground = true // Handled by MovableWindow for snapping support
        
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
        
        setWindowVisible(window, visible: true)
    }

    private func handOffToExistingInstanceIfNeeded() -> Bool {
        let myPID = ProcessInfo.processInfo.processIdentifier

        // Fast path: use PID file and signal running instance to toggle visibility.
        if let data = try? Data(contentsOf: pidFile),
           let pidString = String(data: data, encoding: .utf8),
           let pid = Int32(pidString.trimmingCharacters(in: .whitespacesAndNewlines)),
           pid != myPID,
           let existing = NSRunningApplication(processIdentifier: pid),
           !existing.isTerminated {
            kill(pid, SIGUSR1)
            return true
        }

        // Fallback for stale/missing pid files.
        let runningApps = NSRunningApplication.runningApplications(withBundleIdentifier: bundleID)
        for app in runningApps where app.processIdentifier != myPID && !app.isTerminated {
            kill(app.processIdentifier, SIGUSR1)
            return true
        }

        return false
    }

    private func setupSignalToggle() {
        signal(SIGUSR1, SIG_IGN)
        let source = DispatchSource.makeSignalSource(signal: SIGUSR1, queue: .main)
        source.setEventHandler { [weak self] in
            self?.toggleWindowVisibility()
        }
        source.resume()
        toggleSignalSource = source
    }

    private func observeKeyboardToggleShortcut() {
        keyboardToggleObserver = NotificationCenter.default.addObserver(
            forName: .toggleKeyboardMirrorWindow,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.toggleWindowVisibility()
        }
    }

    private func toggleWindowVisibility() {
        guard let window else { return }
        if isOverlayVisible {
            setWindowVisible(window, visible: false)
        } else {
            setWindowVisible(window, visible: true)
        }
    }

    private func setWindowVisible(_ window: NSWindow, visible: Bool) {
        isOverlayVisible = visible

        if visible {
            // Keep the window ordered when showing to avoid compositor/setup work.
            window.orderFrontRegardless()
            window.ignoresMouseEvents = false
            window.alphaValue = 1.0
        } else {
            window.ignoresMouseEvents = true
            window.alphaValue = 0.0
        }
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
                 toggleWindowVisibility()
             }
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        toggleSignalSource?.cancel()
        toggleSignalSource = nil
        hotkeyManager.stop()
        if let observer = keyboardToggleObserver {
            NotificationCenter.default.removeObserver(observer)
            keyboardToggleObserver = nil
        }
        removeOwnedPIDFile()
    }

    private func removeOwnedPIDFile() {
        let myPID = ProcessInfo.processInfo.processIdentifier
        if let data = try? Data(contentsOf: pidFile),
           let pidString = String(data: data, encoding: .utf8),
           let pid = Int32(pidString.trimmingCharacters(in: .whitespacesAndNewlines)),
           pid == myPID {
            try? FileManager.default.removeItem(at: pidFile)
        }
    }
}

extension Notification.Name {
    static let toggleKeyboardMirrorWindow = Notification.Name("ToggleKeyboardMirrorWindow")
}
