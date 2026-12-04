import XCTest
@testable import RemoteBuddy

final class XiaomiUltraSmoothPolicyTests: XCTestCase {
    func testTailSilencePadFitsSingleEnqueueCapacity() {
        XCTAssertEqual(VoiceTailSilencePadPolicy.sampleRate, 16_000)
        XCTAssertEqual(VoiceTailSilencePadPolicy.durationMilliseconds, 55)
        XCTAssertEqual(VoiceTailSilencePadPolicy.sampleCount, 880)
        XCTAssertLessThanOrEqual(
            VoiceTailSilencePadPolicy.sampleCount,
            VoicePlaybackQueueCapacity.maximumSamples
        )
    }

    func testKeepWarmAfterVoiceFinishedPolicy() {
        XCTAssertTrue(
            VirtualAudioConnectionLifecyclePolicy.shouldKeepWarmAfterVoiceFinished(
                reason: "bluetooth_voice_finished",
                isTerminating: false,
                isSystemSuspended: false,
                readyBluetoothBridgeCount: 1
            )
        )
        XCTAssertTrue(
            VirtualAudioConnectionLifecyclePolicy.shouldKeepWarmAfterVoiceFinished(
                reason: "voice_fn_tap_idle",
                isTerminating: false,
                isSystemSuspended: false,
                readyBluetoothBridgeCount: 1
            )
        )
        XCTAssertTrue(
            VirtualAudioConnectionLifecyclePolicy.shouldKeepWarmAfterVoiceFinished(
                reason: "rebind_complete_bluetooth_ready_prewarm",
                isTerminating: false,
                isSystemSuspended: false,
                readyBluetoothBridgeCount: 1
            )
        )
        XCTAssertFalse(
            VirtualAudioConnectionLifecyclePolicy.shouldKeepWarmAfterVoiceFinished(
                reason: "rebind_complete_bluetooth_ready_prewarm",
                isTerminating: false,
                isSystemSuspended: false,
                readyBluetoothBridgeCount: 0
            )
        )
        XCTAssertFalse(
            VirtualAudioConnectionLifecyclePolicy.shouldKeepWarmAfterVoiceFinished(
                reason: "bluetooth_voice_finished",
                isTerminating: false,
                isSystemSuspended: false,
                readyBluetoothBridgeCount: 0
            )
        )
        XCTAssertFalse(
            VirtualAudioConnectionLifecyclePolicy.shouldKeepWarmAfterVoiceFinished(
                reason: "bluetooth_voice_finished",
                isTerminating: true,
                isSystemSuspended: false,
                readyBluetoothBridgeCount: 1
            )
        )
        XCTAssertFalse(
            VirtualAudioConnectionLifecyclePolicy.shouldKeepWarmAfterVoiceFinished(
                reason: "bluetooth_voice_finished",
                isTerminating: false,
                isSystemSuspended: true,
                readyBluetoothBridgeCount: 1
            )
        )
        XCTAssertFalse(
            VirtualAudioConnectionLifecyclePolicy.shouldKeepWarmAfterVoiceFinished(
                reason: "bluetooth_not_ready",
                isTerminating: false,
                isSystemSuspended: false,
                readyBluetoothBridgeCount: 1
            )
        )
    }

    func testShouldPrewarmOnBluetoothReadyPolicy() {
        XCTAssertTrue(
            VirtualAudioConnectionLifecyclePolicy.shouldPrewarmOnBluetoothReady(
                isTerminating: false,
                isSystemSuspended: false,
                selectedAudioDeviceAvailable: true,
                isAudioOutputReady: false
            )
        )
        XCTAssertFalse(
            VirtualAudioConnectionLifecyclePolicy.shouldPrewarmOnBluetoothReady(
                isTerminating: true,
                isSystemSuspended: false,
                selectedAudioDeviceAvailable: true,
                isAudioOutputReady: false
            )
        )
        XCTAssertFalse(
            VirtualAudioConnectionLifecyclePolicy.shouldPrewarmOnBluetoothReady(
                isTerminating: false,
                isSystemSuspended: true,
                selectedAudioDeviceAvailable: true,
                isAudioOutputReady: false
            )
        )
        XCTAssertFalse(
            VirtualAudioConnectionLifecyclePolicy.shouldPrewarmOnBluetoothReady(
                isTerminating: false,
                isSystemSuspended: false,
                selectedAudioDeviceAvailable: false,
                isAudioOutputReady: false
            )
        )
        XCTAssertFalse(
            VirtualAudioConnectionLifecyclePolicy.shouldPrewarmOnBluetoothReady(
                isTerminating: false,
                isSystemSuspended: false,
                selectedAudioDeviceAvailable: true,
                isAudioOutputReady: true
            )
        )
    }

    func testActiveStreamHealthyDeviceChurnIsIgnored() {
        XCTAssertTrue(
            VirtualAudioRecoveryPolicy.shouldIgnoreHealthyActiveStreamDeviceChurn(
                reason: "hardware_change",
                details: "properties=devices",
                configurationHealthy: true,
                hasActiveAudioSource: true
            )
        )
    }

    func testActiveStreamDeviceChurnStillRecoversWhenIdleOrUnhealthyOrOtherProperty() {
        XCTAssertFalse(
            VirtualAudioRecoveryPolicy.shouldIgnoreHealthyActiveStreamDeviceChurn(
                reason: "hardware_change",
                details: "properties=devices",
                configurationHealthy: true,
                hasActiveAudioSource: false
            )
        )
        XCTAssertFalse(
            VirtualAudioRecoveryPolicy.shouldIgnoreHealthyActiveStreamDeviceChurn(
                reason: "hardware_change",
                details: "properties=devices",
                configurationHealthy: false,
                hasActiveAudioSource: true
            )
        )
        XCTAssertFalse(
            VirtualAudioRecoveryPolicy.shouldIgnoreHealthyActiveStreamDeviceChurn(
                reason: "hardware_change",
                details: "properties=default_output",
                configurationHealthy: true,
                hasActiveAudioSource: true
            )
        )
        XCTAssertFalse(
            VirtualAudioRecoveryPolicy.shouldIgnoreHealthyActiveStreamDeviceChurn(
                reason: "engine_configuration_change",
                details: "properties=devices",
                configurationHealthy: true,
                hasActiveAudioSource: true
            )
        )
    }

    func testCanRepairAudibilityInPlacePolicy() {
        XCTAssertTrue(
            VirtualAudioRecoveryPolicy.canRepairAudibilityInPlace(
                engineRunning: true,
                playerPlaying: true,
                boundToSelectedDevice: true,
                requiresAudibilityRepair: true
            )
        )
        XCTAssertFalse(
            VirtualAudioRecoveryPolicy.canRepairAudibilityInPlace(
                engineRunning: false,
                playerPlaying: true,
                boundToSelectedDevice: true,
                requiresAudibilityRepair: true
            )
        )
        XCTAssertFalse(
            VirtualAudioRecoveryPolicy.canRepairAudibilityInPlace(
                engineRunning: true,
                playerPlaying: false,
                boundToSelectedDevice: true,
                requiresAudibilityRepair: true
            )
        )
        XCTAssertFalse(
            VirtualAudioRecoveryPolicy.canRepairAudibilityInPlace(
                engineRunning: true,
                playerPlaying: true,
                boundToSelectedDevice: false,
                requiresAudibilityRepair: true
            )
        )
        XCTAssertFalse(
            VirtualAudioRecoveryPolicy.canRepairAudibilityInPlace(
                engineRunning: true,
                playerPlaying: true,
                boundToSelectedDevice: nil,
                requiresAudibilityRepair: true
            )
        )
        XCTAssertFalse(
            VirtualAudioRecoveryPolicy.canRepairAudibilityInPlace(
                engineRunning: true,
                playerPlaying: true,
                boundToSelectedDevice: true,
                requiresAudibilityRepair: false
            )
        )
    }

    @MainActor
    func testInPlaceAudibilityRepairAvoidsEngineReconfiguration() throws {
        let name = UUID().uuidString
        let values = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { values.removePersistentDomain(forName: name) }
        let model = BridgeAppModel(settings: AppSettings(defaults: values))
        model.started = true
        model.voiceSession.isActive = true
        defer { model.started = false }
        model.isAudioOutputReady = false

        let device = AudioDeviceInfo(id: 101, uid: model.settings.selectedAudioDeviceUID, name: "Remote Buddy Mic")
        let healthyEngine = VirtualAudioOutputDiagnosticSnapshot(
            engineRunning: true,
            playerPlaying: true,
            boundToSelectedDevice: true,
            audibilityHealthy: false,
            pendingBuffers: 0,
            pendingSamples: 0
        )
        let mutedSnapshot = VirtualAudioDeviceAudibilitySnapshot(
            output: VirtualAudioDeviceLevelObservation(mute: true, volume: 1.0),
            input: VirtualAudioDeviceLevelObservation(mute: true, volume: 1.0)
        )
        let repairedSnapshot = VirtualAudioDeviceAudibilitySnapshot(
            output: VirtualAudioDeviceLevelObservation(mute: false, volume: 1.0),
            input: VirtualAudioDeviceLevelObservation(mute: false, volume: 1.0)
        )

        var reconfigurations = 0
        model.completeAudioRecoveryDeviceRefresh(
            generation: 0,
            reason: "hardware_change",
            details: "properties=device_mute",
            devices: [device],
            outputSnapshot: healthyEngine,
            audibilitySnapshot: mutedSnapshot,
            repairAudibility: { _ in
                VirtualAudioDeviceAudibilityRepairResult(
                    applicable: true,
                    before: mutedSnapshot,
                    after: repairedSnapshot,
                    unmuteAttempted: true,
                    volumeRestoreAttempted: false,
                    writeFailed: false
                )
            },
            configureOutput: { _ in reconfigurations += 1 }
        )
        XCTAssertEqual(reconfigurations, 0)
        XCTAssertTrue(model.isAudioOutputReady)

        var fallbackReconfigurations = 0
        model.completeAudioRecoveryDeviceRefresh(
            generation: 0,
            reason: "hardware_change",
            details: "properties=device_mute",
            devices: [device],
            outputSnapshot: healthyEngine,
            audibilitySnapshot: mutedSnapshot,
            repairAudibility: { _ in
                VirtualAudioDeviceAudibilityRepairResult(
                    applicable: true,
                    before: mutedSnapshot,
                    after: mutedSnapshot,
                    unmuteAttempted: true,
                    volumeRestoreAttempted: false,
                    writeFailed: true
                )
            },
            configureOutput: { _ in fallbackReconfigurations += 1 }
        )
        XCTAssertEqual(fallbackReconfigurations, 1)
    }
}
