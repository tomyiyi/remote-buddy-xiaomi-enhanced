import Foundation

struct SystemAudioSuspensionState {
    private(set) var reasons = Set<SystemAudioSuspensionReason>()
    private(set) var pendingSystemWakeRecovery = false

    var isSuspended: Bool {
        !reasons.isEmpty
    }

    /// Whether HID monitoring should stay paused while the host is asleep or the session is inactive.
    var suspendsHIDMonitoring: Bool {
        reasons.contains(.sessionInactive) || reasons.contains(.systemSleeping)
    }

    var diagnostic: String {
        let values = reasons.map(\.rawValue).sorted()
        return values.isEmpty ? "none" : values.joined(separator: ",")
    }

    @discardableResult
    mutating func apply(_ event: SystemAudioLifecycleEvent) -> Bool {
        if event == .systemWillSleep {
            pendingSystemWakeRecovery = false
        }
        if event.isSuspending {
            return reasons.insert(event.suspensionReason).inserted
        }
        let removed = reasons.remove(event.suspensionReason) != nil
        if removed, event == .systemDidWake {
            pendingSystemWakeRecovery = true
        }
        return removed
    }

    mutating func consumePendingSystemWakeRecovery() -> Bool {
        defer { pendingSystemWakeRecovery = false }
        return pendingSystemWakeRecovery
    }

    mutating func clearPendingSystemWakeRecovery() {
        pendingSystemWakeRecovery = false
    }
}

enum VirtualAudioConnectionLifecyclePolicy {
    static func shouldScheduleRelease(
        hasPendingRelease: Bool,
        hasAllocatedOutputResources: Bool,
        pendingVoiceBufferCount: Int
    ) -> Bool {
        !hasPendingRelease && (hasAllocatedOutputResources || pendingVoiceBufferCount > 0)
    }

    static func shouldKeepWarmAfterVoiceFinished(
        reason: String,
        isTerminating: Bool,
        isSystemSuspended: Bool,
        readyBluetoothBridgeCount: Int
    ) -> Bool {
        (reason == "bluetooth_voice_finished" ||
            reason == "voice_fn_tap_idle" ||
            reason == "rebind_complete_bluetooth_ready_prewarm") &&
            !isTerminating &&
            !isSystemSuspended &&
            readyBluetoothBridgeCount > 0
    }

    static func shouldPrewarmOnBluetoothReady(
        isTerminating: Bool,
        isSystemSuspended: Bool,
        selectedAudioDeviceAvailable: Bool,
        isAudioOutputReady: Bool
    ) -> Bool {
        !isTerminating &&
            !isSystemSuspended &&
            selectedAudioDeviceAvailable &&
            !isAudioOutputReady
    }
}

/// Whether a debounced `AVAudioEngineConfigurationChange` still needs recovery.
///
/// Reconfiguring the engine emits the same notification as a real route failure. A correctly
/// bound but idle output can therefore create a self-sustaining rebind loop if the stopped engine
/// alone is treated as damage. Active delivery and queued tail audio are different: when either
/// exists, an unhealthy engine still has user audio to protect and must retain the existing
/// recovery behavior.
enum AudioEngineConfigurationChangePolicy {
    static func needsRecovery(
        boundToSelectedDevice: Bool?,
        configurationHealthy: Bool,
        hasActiveAudioSource: Bool,
        pendingVoiceBufferCount: Int
    ) -> Bool {
        guard boundToSelectedDevice == true else { return true }
        if configurationHealthy { return false }
        return hasActiveAudioSource || pendingVoiceBufferCount > 0
    }
}

enum VirtualAudioRecoveryPolicy {
    static func shouldIgnoreDefaultSystemOutputChange(
        details: String,
        configurationHealthy: Bool
    ) -> Bool {
        AudioHardwareChangeProperties(details: details).selectors == ["default_system_output"] && configurationHealthy
    }

    static func shouldIgnoreHealthyActiveStreamDeviceChurn(
        reason: String,
        details: String,
        configurationHealthy: Bool,
        hasActiveAudioSource: Bool
    ) -> Bool {
        reason == "hardware_change" &&
            AudioHardwareChangeProperties(details: details).selectors == ["devices"] &&
            configurationHealthy &&
            hasActiveAudioSource
    }

    static func canRepairAudibilityInPlace(
        engineRunning: Bool,
        playerPlaying: Bool,
        boundToSelectedDevice: Bool?,
        requiresAudibilityRepair: Bool
    ) -> Bool {
        engineRunning &&
            playerPlaying &&
            boundToSelectedDevice == true &&
            requiresAudibilityRepair
    }
}

enum VoiceTailSilencePadPolicy {
    static let sampleRate = 16_000
    static let durationMilliseconds = 55
    static let sampleCount = sampleRate * durationMilliseconds / 1_000
}

enum VirtualAudioHealthPolicy {
    static func isPlaybackReady(
        hasSelectedDevice: Bool,
        engineRunning: Bool,
        playerPlaying: Bool
    ) -> Bool {
        hasSelectedDevice && engineRunning && playerPlaying
    }

    static func isConfigurationHealthy(
        hasSelectedDevice: Bool,
        engineRunning: Bool,
        playerPlaying: Bool,
        boundToSelectedDevice: Bool
    ) -> Bool {
        isPlaybackReady(
            hasSelectedDevice: hasSelectedDevice,
            engineRunning: engineRunning,
            playerPlaying: playerPlaying
        ) && boundToSelectedDevice
    }
}

