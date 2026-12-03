import XCTest
@testable import TanimeCore

final class SrtTests: XCTestCase {

    func testStampFormats() {
        XCTAssertEqual(SrtWriter.stamp(0), "00:00:00,000")
        XCTAssertEqual(SrtWriter.stamp(3.54), "00:00:03,540")
        XCTAssertEqual(SrtWriter.stamp(3723.045), "01:02:03,045")
    }

    func testStampVttUsesDot() {
        XCTAssertEqual(SrtWriter.stamp(3.54, vtt: true), "00:00:03.540")
    }

    func testSrtLayout() {
        let track = SubtitleTrack(languageCode: "it", segments: [
            SubtitleSegment(index: 1, start: 3.54, end: 5.1, text: "Buongiorno."),
            SubtitleSegment(index: 2, start: 6.0, end: 7.25, text: "Come va?")
        ])
        let out = SrtWriter.srt(track)
        XCTAssertTrue(out.contains("1\n00:00:03,540 --> 00:00:05,100\nBuongiorno."))
        XCTAssertTrue(out.contains("2\n00:00:06,000 --> 00:00:07,250\nCome va?"))
    }

    func testVttHeader() {
        let track = SubtitleTrack(languageCode: "en", segments: [
            SubtitleSegment(index: 1, start: 1.0, end: 2.0, text: "Hello.")
        ])
        let out = SrtWriter.vtt(track)
        XCTAssertTrue(out.hasPrefix("WEBVTT"))
        XCTAssertTrue(out.contains("00:00:01.000 --> 00:00:02.000"))
    }

    func testShiftMovesAll() {
        let track = SubtitleTrack(languageCode: "ja", segments: [
            SubtitleSegment(index: 1, start: 10.0, end: 12.0, text: "あ")
        ])
        let moved = track.shifted(by: 0.5)
        XCTAssertEqual(moved.segments[0].start, 10.5, accuracy: 0.0001)
        XCTAssertEqual(moved.segments[0].end, 12.5, accuracy: 0.0001)
        let back = moved.shifted(by: -20.0)
        XCTAssertEqual(back.segments[0].start, 0, accuracy: 0.0001)
    }

    func testOverlapAssignsMainAndBackground() {
        let segs = [
            SubtitleSegment(index: 1, start: 1.0, end: 4.0, text: "Protagonista"),
            SubtitleSegment(index: 2, start: 1.5, end: 2.5, text: "Brusio")
        ]
        let out = SpeakerRoles.assign(segs)
        XCTAssertEqual(out[0].role, .main)
        XCTAssertEqual(out[1].role, .background)
        // I tempi originali non si toccano.
        XCTAssertEqual(out[0].start, 1.0, accuracy: 0.0001)
        XCTAssertEqual(out[1].end, 2.5, accuracy: 0.0001)
    }

    func testNoOverlapAllMain() {
        let segs = [
            SubtitleSegment(index: 1, start: 1.0, end: 2.0, text: "Prima"),
            SubtitleSegment(index: 2, start: 2.0, end: 3.0, text: "Dopo")
        ]
        let out = SpeakerRoles.assign(segs)
        XCTAssertTrue(out.allSatisfy { $0.role == .main })
    }

    func testAssUsesTopAndBottom() {
        let track = SubtitleTrack(languageCode: "it", segments: [
            SubtitleSegment(index: 1, start: 1.0, end: 4.0, text: "Protagonista.", role: .main),
            SubtitleSegment(index: 2, start: 1.5, end: 2.5, text: "(Brusio.)", role: .background)
        ])
        let out = SrtWriter.ass(track)
        XCTAssertTrue(out.contains(",8,20,20,30,1"))
        XCTAssertTrue(out.contains(",2,20,20,30,1"))
        XCTAssertTrue(out.contains("Dialogue: 1,0:00:01.00,0:00:04.00,TAnimeMain,"))
        XCTAssertTrue(out.contains("Dialogue: 0,0:00:01.50,0:00:02.50,TAnimeBg,"))
    }
}
