import XCTest
@testable import RemoteBuddy

final class XiaomiUltraSmoothPolicyTests: XCTestCase {
    func testTailSilencePadFitsSingleEnqueueCapacity() {
        XCTAssertEqual(VoiceTailSilencePadPolicy.sampleRate, 16_000)
        XCTAssertEqual(VoiceTailSilencePadPolicy.durationMilliseconds, 90)
        XCTAssertEqual(VoiceTailSilencePadPolicy.sampleCount, 1_440)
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
}
