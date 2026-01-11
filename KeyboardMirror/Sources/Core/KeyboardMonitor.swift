import SwiftUI
import Foundation
import Cocoa

class KeyboardMonitor: ObservableObject {
    @Published var pressedKeys: Set<Int> = []
    @Published var accessGranted: Bool = false
    
    // Magic Word Buffer
    private var typedHistory = ""
    
    private var globalMonitor: Any?
    private var localMonitor: Any?
    private var flagsMonitor: Any?
    
    private var permissionTimer: Timer?
    
    init() {
        checkPermissions()
    }
    
    func checkPermissions() {
        let trusted = AXIsProcessTrusted()
        DispatchQueue.main.async {
            self.accessGranted = trusted
            if trusted {
                self.startMonitoring()
                self.permissionTimer?.invalidate()
                self.permissionTimer = nil
            } else {
                self.promptForPermissions()
                self.startPermissionPolling()
            }
        }
    }
    
    func promptForPermissions() {
        let options: NSDictionary = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String : true]
        AXIsProcessTrustedWithOptions(options)
    }
    
    func startPermissionPolling() {
        if permissionTimer != nil { return }
        permissionTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.checkPermissions()
        }
    }
    
    func log(_ message: String) {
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
        if globalMonitor != nil { return }
        log("Setting up Global Monitors")
        
        // GLOBAL Key Down
        globalMonitor = NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { [weak self] event in
            self?.log("Global KeyDown: \(event.keyCode)")
            self?.handleEvent(event)
        }
        
        // GLOBAL Key Up
        NSEvent.addGlobalMonitorForEvents(matching: .keyUp) { [weak self] event in
            self?.handleEvent(event)
        }
        
        // GLOBAL Flags
        flagsMonitor = NSEvent.addGlobalMonitorForEvents(matching: .flagsChanged) { [weak self] event in
            self?.handleModifiers(event)
        }
        
        // LOCAL Monitors
        // LOCAL Monitors
        localMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            self?.handleEvent(event)
            
            // Allow Cmd+Q to propagate so the app can quit
            if event.modifierFlags.contains(.command) && event.keyCode == 12 {
                return event
            }
            // Swallow all other events to PREVENT SYSTEM BEEP
            return nil
        }
        
        NSEvent.addLocalMonitorForEvents(matching: .keyUp) { [weak self] event in
            self?.handleEvent(event)
            return nil // Swallow keyUp
        }
        
        NSEvent.addLocalMonitorForEvents(matching: .flagsChanged) { [weak self] event in
            self?.handleModifiers(event)
            return nil // Swallow flags
        }
        
        
        startSafetyCheck()
    }
    
    private func handleEvent(_ event: NSEvent) {
        if event.type == .keyDown {
            
            // 1. Magic Word Detection (Simplified for Themes only)
            if let chars = event.characters {
                typedHistory += chars.lowercased()
                if typedHistory.count > 20 { typedHistory = String(typedHistory.suffix(20)) }
                
                if typedHistory.hasSuffix("colors") {
                     NotificationCenter.default.post(name: NSNotification.Name("ToggleTheme"), object: nil)
                     typedHistory = ""
                }
            }
            
            DispatchQueue.main.async {
                self.pressedKeys.insert(Int(event.keyCode))
            }
        } else if event.type == .keyUp {
            DispatchQueue.main.async {
                self.pressedKeys.remove(Int(event.keyCode))
            }
        }
    }
    
    
    // Safety Check Disabled
    /*
    private func startSafetyCheck() {
       ...
    }
    */
    
    private func handleModifiers(_ event: NSEvent) {
        let keyCode = Int(event.keyCode)
        let modifiers = [56, 60, 55, 54, 58, 61, 59, 62, 57, 63]
        if modifiers.contains(keyCode) {
            let isDown = CGEventSource.keyState(.combinedSessionState, key: CGKeyCode(keyCode))
            DispatchQueue.main.async {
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
        Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            let currentKeys = self.pressedKeys
            if currentKeys.isEmpty { return }
            
            for keyCode in currentKeys {
                // Check physical key state
                let isDown = CGEventSource.keyState(.combinedSessionState, key: CGKeyCode(keyCode))
                if !isDown {
                    // Key is physically UP but tracked as DOWN. Release it.
                    DispatchQueue.main.async {
                        self.pressedKeys.remove(keyCode)
                        // self.log("Healed stuck key: \(keyCode)")
                    }
                }
            }
        }
    }
}

extension String {
    func appendLineToURL(fileURL: URL) throws {
         try (self + "\n").data(using: .utf8)?.write(to: fileURL, options: .noFileProtection)
    }
}
