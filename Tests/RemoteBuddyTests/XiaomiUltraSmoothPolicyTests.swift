import XCTest
@testable import RemoteBuddy

final class XiaomiUltraSmoothPolicyTests: XCTestCase {
    func testTailSilencePadFitsSingleEnqueueCapacity() {
        XCTAssertEqual(VoiceTailSilencePadPolicy.sampleRate, 16_000)
        XCTAssertEqual(VoiceTailSilencePadPolicy.durationMilliseconds, 180)
        XCTAssertEqual(VoiceTailSilencePadPolicy.sampleCount, 2_880)
        XCTAssertLessThanOrEqual(
            VoiceTailSilencePadPolicy.sampleCount,
            VoicePlaybackQueueCapacity.maximumSamples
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
