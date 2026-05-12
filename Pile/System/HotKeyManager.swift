import AppKit
import Carbon.HIToolbox

/// Thin wrapper around Carbon's RegisterEventHotKey.
/// No Accessibility permission required — works as soon as the app launches.
final class HotKeyManager {
    static let shared = HotKeyManager()

    /// Four-char code "PILE" — uniquely identifies our hotkey events.
    private static let signature: OSType = 0x50494C45

    private var hotKeyRef: EventHotKeyRef?
    private var eventHandler: EventHandlerRef?
    private var callback: (() -> Void)?

    private init() {}

    /// Register a global hotkey. `keyCode` uses Carbon kVK_* constants;
    /// `modifiers` is a bitmask of cmdKey / optionKey / shiftKey / controlKey.
    func register(keyCode: UInt32, modifiers: UInt32, callback: @escaping () -> Void) {
        unregister()
        self.callback = callback

        installHandlerIfNeeded()

        let id = EventHotKeyID(signature: Self.signature, id: 1)
        var ref: EventHotKeyRef?
        let status = RegisterEventHotKey(
            keyCode,
            modifiers,
            id,
            GetApplicationEventTarget(),
            0,
            &ref
        )
        if status == noErr {
            self.hotKeyRef = ref
        } else {
            Log.info("RegisterEventHotKey failed with status \(status)")
        }
    }

    func unregister() {
        if let ref = hotKeyRef {
            UnregisterEventHotKey(ref)
            hotKeyRef = nil
        }
    }

    private func installHandlerIfNeeded() {
        guard eventHandler == nil else { return }

        var spec = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )

        let selfPtr = Unmanaged.passUnretained(self).toOpaque()

        let handler: @convention(c) (
            EventHandlerCallRef?,
            EventRef?,
            UnsafeMutableRawPointer?
        ) -> OSStatus = { _, eventRef, userData in
            guard let userData, let eventRef else {
                return OSStatus(eventNotHandledErr)
            }
            let manager = Unmanaged<HotKeyManager>.fromOpaque(userData).takeUnretainedValue()

            var hkID = EventHotKeyID()
            let getStatus = GetEventParameter(
                eventRef,
                EventParamName(kEventParamDirectObject),
                EventParamType(typeEventHotKeyID),
                nil,
                MemoryLayout<EventHotKeyID>.size,
                nil,
                &hkID
            )

            if getStatus == noErr, hkID.signature == HotKeyManager.signature {
                DispatchQueue.main.async {
                    manager.callback?()
                }
            }
            return noErr
        }

        var handlerRef: EventHandlerRef?
        InstallEventHandler(
            GetApplicationEventTarget(),
            handler,
            1,
            &spec,
            selfPtr,
            &handlerRef
        )
        self.eventHandler = handlerRef
    }

    deinit {
        unregister()
        if let handler = eventHandler {
            RemoveEventHandler(handler)
        }
    }
}
