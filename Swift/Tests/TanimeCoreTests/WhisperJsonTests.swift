import XCTest
@testable import TanimeCore

final class WhisperJsonTests: XCTestCase {

    private func sample() -> Data {
        return """
        {"transcription": [
          {"timestamps": {"from": "00:00:03,540", "to": "00:00:05,100"}, "offsets": {"from": 0, "to": 0}, "text": " おはようございます "},
          {"timestamps": {"from": "00:00:06,000", "to": "00:00:07,250"}, "offsets": {"from": 0, "to": 0}, "text": "元気ですか?"},
          {"timestamps": {"from": "00:00:08,000", "to": "00:00:09,000"}, "offsets": {"from": 0, "to": 0}, "text": "   "}
        ], "language": "ja"}
        """.data(using: .utf8)!
    }

    func testParsesSegmentsWithOriginalTimestamps() throws {
        let (track, detected) = try WhisperSupport.track(fromJson: sample(), languageCode: "ja")
        XCTAssertEqual(detected, "ja")
        XCTAssertEqual(track.segments.count, 2)
        XCTAssertEqual(track.segments[0].index, 1)
        XCTAssertEqual(track.segments[0].start, 3.54, accuracy: 0.001)
        XCTAssertEqual(track.segments[0].end, 5.1, accuracy: 0.001)
        XCTAssertEqual(track.segments[0].text, "おはようございます")
    }

    func testMissingLanguageFallsBack() throws {
        let data = """
        {"transcription": [
          {"timestamps": {"from": "00:00:01.000", "to": "00:00:02.000"}, "text": "Hello."}
        ]}
        """.data(using: .utf8)!
        let (track, detected) = try WhisperSupport.track(fromJson: data, languageCode: "auto")
        XCTAssertEqual(detected, "auto")
        XCTAssertEqual(track.segments.count, 1)
    }

    func testBadTimestampsSkipped() throws {
        let data = """
        {"transcription": [
          {"timestamps": {"from": "xx", "to": "yy"}, "text": "Nope."},
          {"timestamps": {"from": "00:00:01,000", "to": "00:00:02,000"}, "text": "Sì."}
        ]}
        """.data(using: .utf8)!
        let (track, _) = try WhisperSupport.track(fromJson: data, languageCode: "it")
        XCTAssertEqual(track.segments.count, 1)
        XCTAssertEqual(track.segments[0].index, 1)
    }

    func testSecondsParser() {
        XCTAssertEqual(WhisperSupport.seconds("01:02:03,045")!, 3723.045, accuracy: 0.001)
        XCTAssertEqual(WhisperSupport.seconds("00:00:01.000")!, 1.0, accuracy: 0.001)
        XCTAssertNil(WhisperSupport.seconds("nope"))
    }

    func testErrorMessagesNotEmpty() {
        for err in [TanimeError.noVideoTrack, .noAudioTrack, .emptyTranscription] as [TanimeError] {
            XCTAssertFalse(err.message.isEmpty)
        }
    }
}
