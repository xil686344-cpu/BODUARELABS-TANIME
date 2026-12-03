import Foundation

/// Scrittura sottotitoli SRT e WebVTT. Funzioni pure, coperte da test.
public struct SrtWriter {

    /// Secondi -> "HH:MM:SS,mmm" (SRT) o "HH:MM:SS.mmm" (VTT).
    public static func stamp(_ seconds: Double, vtt: Bool = false) -> String {
        let total = max(0, seconds)
        let h = Int(total / 3600)
        let m = Int(total.truncatingRemainder(dividingBy: 3600) / 60)
        let s = Int(total.truncatingRemainder(dividingBy: 60))
        let ms = Int((total * 1000).truncatingRemainder(dividingBy: 1000))
        let sep = vtt ? "." : ","
        return String(format: "%02d:%02d:%02d%@%03d", h, m, s, sep, ms)
    }

    public static func srt(_ track: SubtitleTrack) -> String {
        var out: [String] = []
        for seg in track.segments {
            out.append("\(seg.index)")
            out.append("\(stamp(seg.start)) --> \(stamp(seg.end))")
            out.append(seg.text)
            out.append("")
        }
        return out.joined(separator: "\n")
    }

    public static func vtt(_ track: SubtitleTrack) -> String {
        var out: [String] = ["WEBVTT", ""]
        for seg in track.segments {
            out.append("\(stamp(seg.start, vtt: true)) --> \(stamp(seg.end, vtt: true))")
            out.append(seg.text)
            out.append("")
        }
        return out.joined(separator: "\n")
    }
}
