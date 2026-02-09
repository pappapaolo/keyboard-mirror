import Foundation
import Carbon

final class GlobalHotkeyManager {
    private var hotKeyRef: EventHotKeyRef?
    private var eventHandlerRef: EventHandlerRef?

    private let hotKeySignature: OSType = 0x4B4D4854 // "KMHT"
    private let hotKeyID: UInt32 = 1
    private let toggleKeyCode: UInt32 = 49 // Space
    private let toggleModifiers: UInt32 = UInt32(controlKey)

    func startToggleHotkey() {
        stop()

        var eventType = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )

        let handlerStatus = InstallEventHandler(
            GetEventDispatcherTarget(),
            { _, eventRef, userData in
                guard let userData else { return noErr }
                let manager = Unmanaged<GlobalHotkeyManager>.fromOpaque(userData).takeUnretainedValue()
                manager.handleHotKeyEvent(eventRef)
                return noErr
            },
            1,
            &eventType,
            UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque()),
            &eventHandlerRef
        )

        guard handlerStatus == noErr else { return }

        let eventHotKeyID = EventHotKeyID(signature: hotKeySignature, id: hotKeyID)
        let registerStatus = RegisterEventHotKey(
            toggleKeyCode,
            toggleModifiers,
            eventHotKeyID,
            GetEventDispatcherTarget(),
            0,
            &hotKeyRef
        )

        if registerStatus != noErr {
            stop()
        }
    }

    func stop() {
        if let hotKeyRef {
            UnregisterEventHotKey(hotKeyRef)
            self.hotKeyRef = nil
        }

        if let eventHandlerRef {
            RemoveEventHandler(eventHandlerRef)
            self.eventHandlerRef = nil
        }
    }

    private func handleHotKeyEvent(_ eventRef: EventRef?) {
        guard let eventRef else { return }

        var hotKeyID = EventHotKeyID()
        let status = GetEventParameter(
            eventRef,
            EventParamName(kEventParamDirectObject),
            EventParamType(typeEventHotKeyID),
            nil,
            MemoryLayout<EventHotKeyID>.size,
            nil,
            &hotKeyID
        )

        guard status == noErr else { return }
        guard hotKeyID.signature == hotKeySignature, hotKeyID.id == self.hotKeyID else { return }

        NotificationCenter.default.post(name: .toggleKeyboardMirrorWindow, object: nil)
    }

    deinit {
        stop()
    }
}
