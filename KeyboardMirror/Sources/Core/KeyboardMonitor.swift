import SwiftUI
import Foundation
import Cocoa

class KeyboardMonitor: ObservableObject {
    @Published var pressedKeys: Set<Int> = []
    @Published var accessGranted: Bool = false
    
    // Magic Word Buffer
    private var typedHistory = ""
    
    private var permissionTimer: Timer?
    private var hasPromptedForPermissions = false
    private let debugLoggingEnabled = ProcessInfo.processInfo.environment["KEYBOARD_MIRROR_DEBUG_LOG"] == "1" || FileManager.default.fileExists(atPath: "/tmp/keyboard_mirror_debug_enabled")
    
    // Preferred backend (Input Monitoring permission path)
    private var eventTap: CFMachPort?
    private var eventTapSource: CFRunLoopSource?

    // Fallback backend (Accessibility permission path)
    private var globalKeyDownMonitor: Any?
    private var globalKeyUpMonitor: Any?
    private var globalFlagsMonitor: Any?
    private var localKeyDownMonitor: Any?
    private var localKeyUpMonitor: Any?
    private var localFlagsMonitor: Any?

    private var safetyTimer: Timer?
    private var hasStarted = false
    
    init() {}

    func startIfNeeded() {
        guard !hasStarted else { return }
        hasStarted = true
        checkPermissions(promptIfNeeded: true)
    }
    
    func checkPermissions(promptIfNeeded: Bool = false) {
        let hasListenAccess = CGPreflightListenEventAccess()
        let hasAccessibilityAccess = AXIsProcessTrusted()
        let trusted = hasListenAccess || hasAccessibilityAccess

        runOnMain {
            self.accessGranted = trusted
            if trusted {
                self.startMonitoring()
                self.permissionTimer?.invalidate()
                self.permissionTimer = nil
                self.hasPromptedForPermissions = false
            } else {
                if promptIfNeeded && !self.hasPromptedForPermissions {
                    self.promptForPermissions()
                    self.hasPromptedForPermissions = true
                }
                self.startPermissionPolling()
            }
        }
    }
    
    func promptForPermissions() {
        if !CGPreflightListenEventAccess() {
            _ = CGRequestListenEventAccess()
        }

        if !AXIsProcessTrusted() {
            let options: NSDictionary = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String : true]
            _ = AXIsProcessTrustedWithOptions(options)
        }
    }
    
    func startPermissionPolling() {
        if permissionTimer != nil { return }
        permissionTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.checkPermissions(promptIfNeeded: false)
        }
    }
    
    func log(_ message: String) {
        guard debugLoggingEnabled else { return }
        let logFile = URL(fileURLWithPath: "/tmp/keyboard_mirror_debug.log")
        let timestamp = Date().description
        let entry = "\(timestamp): \(message)\n"
        // Simple fire-and-forget logging
        if let data = entry.data(using: .utf8) {
             if FileManager.default.fileExists(atPath: logFile.path) {
                 if let fileHandle = try? FileHandle(forWritingTo: logFile) {
                     fileHandle.seekToEndOfFile()
                     fileHandle.write(data)
                     fileHandle.closeFile()
                 }
             } else {
                 try? data.write(to: logFile)
             }
        }
    }


    func startMonitoring() {
        // Prevent double setup
        if isMonitoringActive() { return }

        log("Setting up CGEvent tap")

        let mask: CGEventMask =
            (CGEventMask(1) << CGEventType.keyDown.rawValue) |
            (CGEventMask(1) << CGEventType.keyUp.rawValue) |
            (CGEventMask(1) << CGEventType.flagsChanged.rawValue)

        let callback: CGEventTapCallBack = { _, type, event, userInfo in
            guard let userInfo else {
                return Unmanaged.passUnretained(event)
            }
            let monitor = Unmanaged<KeyboardMonitor>.fromOpaque(userInfo).takeUnretainedValue()
            monitor.handleCGEvent(type: type, event: event)
            return Unmanaged.passUnretained(event)
        }

        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .listenOnly,
            eventsOfInterest: mask,
            callback: callback,
            userInfo: UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque())
        ) else {
            log("Failed to create CGEvent tap")
            startNSEventFallbackMonitoring()
            startSafetyCheck()
            return
        }

        guard let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0) else {
            log("Failed to create run loop source for CGEvent tap")
            startNSEventFallbackMonitoring()
            startSafetyCheck()
            return
        }

        eventTap = tap
        eventTapSource = source
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)

        startSafetyCheck()
    }

    private func isMonitoringActive() -> Bool {
        eventTap != nil || globalKeyDownMonitor != nil || localKeyDownMonitor != nil
    }

    private func startNSEventFallbackMonitoring() {
        guard globalKeyDownMonitor == nil && localKeyDownMonitor == nil else { return }

        log("Falling back to NSEvent monitors")

        globalKeyDownMonitor = NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { [weak self] event in
            self?.handleNSEvent(event)
        }
        globalKeyUpMonitor = NSEvent.addGlobalMonitorForEvents(matching: .keyUp) { [weak self] event in
            self?.handleNSEvent(event)
        }
        globalFlagsMonitor = NSEvent.addGlobalMonitorForEvents(matching: .flagsChanged) { [weak self] event in
            self?.handleNSEvent(event)
        }

        localKeyDownMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            self?.handleNSEvent(event)
            return event
        }
        localKeyUpMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyUp) { [weak self] event in
            self?.handleNSEvent(event)
            return event
        }
        localFlagsMonitor = NSEvent.addLocalMonitorForEvents(matching: .flagsChanged) { [weak self] event in
            self?.handleNSEvent(event)
            return event
        }
    }
    
    private func handleCGEvent(type: CGEventType, event: CGEvent) {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let tap = eventTap {
                log("CGEvent tap disabled by system, re-enabling")
                CGEvent.tapEnable(tap: tap, enable: true)
            }
            return
        }

        let keyCode = Int(event.getIntegerValueField(.keyboardEventKeycode))

        if type == .keyDown {
            let characters = NSEvent(cgEvent: event)?.characters
            handleKeyDown(keyCode: keyCode, characters: characters)
        } else if type == .keyUp {
            handleKeyUp(keyCode: keyCode)
        } else if type == .flagsChanged {
            handleModifiers(keyCode: keyCode)
        }
    }

    private func handleNSEvent(_ event: NSEvent) {
        let keyCode = Int(event.keyCode)

        if event.type == .keyDown {
            handleKeyDown(keyCode: keyCode, characters: event.characters)
        } else if event.type == .keyUp {
            handleKeyUp(keyCode: keyCode)
        } else if event.type == .flagsChanged {
            handleModifiers(keyCode: keyCode)
        }
    }

    private func handleKeyDown(keyCode: Int, characters: String?) {
        if let chars = characters {
            typedHistory += chars.lowercased()
            if typedHistory.count > 20 { typedHistory = String(typedHistory.suffix(20)) }

            if typedHistory.hasSuffix("colors") {
                 NotificationCenter.default.post(name: NSNotification.Name("ToggleTheme"), object: nil)
                 typedHistory = ""
            }
        }

        runOnMain {
            self.pressedKeys.insert(keyCode)
        }
    }

    private func handleKeyUp(keyCode: Int) {
        runOnMain {
            self.pressedKeys.remove(keyCode)
        }
    }

    // Safety Check Disabled
    /*
    private func startSafetyCheck() {
       ...
    }
    */
    
    private func handleModifiers(keyCode: Int) {
        let modifiers = [56, 60, 55, 54, 58, 61, 59, 62, 57, 63]
        if modifiers.contains(keyCode) {
            let isDown = CGEventSource.keyState(.combinedSessionState, key: CGKeyCode(keyCode))
            runOnMain {
                if isDown {
                    self.pressedKeys.insert(keyCode)
                } else {
                    self.pressedKeys.remove(keyCode)
                }
            }
        }
    }
    
    // MARK: - Self Healing
    // Periodically check if "pressed" keys are actually still held down.
    // This fixes "stuck keys" if a keyUp event is missed.
    private func startSafetyCheck() {
        if safetyTimer != nil { return }
        safetyTimer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            let currentKeys = self.pressedKeys
            if currentKeys.isEmpty { return }
            
            for keyCode in currentKeys {
                // Check physical key state
                let isDown = CGEventSource.keyState(.combinedSessionState, key: CGKeyCode(keyCode))
                if !isDown {
                    // Key is physically UP but tracked as DOWN. Release it.
                    self.runOnMain {
                        self.pressedKeys.remove(keyCode)
                        // self.log("Healed stuck key: \(keyCode)")
                    }
                }
            }
        }
    }

    private func runOnMain(_ block: @escaping () -> Void) {
        if Thread.isMainThread {
            block()
        } else {
            DispatchQueue.main.async(execute: block)
        }
    }

    deinit {
        permissionTimer?.invalidate()
        safetyTimer?.invalidate()

        if let source = eventTapSource {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes)
        }
        eventTap = nil
        eventTapSource = nil

        if let monitor = globalKeyDownMonitor {
            NSEvent.removeMonitor(monitor)
        }
        if let monitor = globalKeyUpMonitor {
            NSEvent.removeMonitor(monitor)
        }
        if let monitor = globalFlagsMonitor {
            NSEvent.removeMonitor(monitor)
        }
        if let monitor = localKeyDownMonitor {
            NSEvent.removeMonitor(monitor)
        }
        if let monitor = localKeyUpMonitor {
            NSEvent.removeMonitor(monitor)
        }
        if let monitor = localFlagsMonitor {
            NSEvent.removeMonitor(monitor)
        }
    }
}
