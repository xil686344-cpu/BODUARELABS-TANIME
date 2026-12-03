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

    /// Secondi -> "h:mm:ss.cc" (ASS usa i centesimi).
    public static func assStamp(_ seconds: Double) -> String {
        let ms = Int((max(0, seconds) * 1000).rounded())
        let h = ms / 3_600_000
        let m = (ms % 3_600_000) / 60_000
        let s = (ms % 60_000) / 1000
        let cs = (ms % 1000) / 10
        return String(format: "%d:%02d:%02d.%02d", h, m, s, cs)
    }

    /// ASS con posizioni: protagonista in alto (Alignment 8),
    /// brusio in basso (Alignment 2). Tempi originali invariati.
    public static func ass(_ track: SubtitleTrack) -> String {
        var out: [String] = [
            "[Script Info]",
            "Title: TANIME layered subtitles",
            "ScriptType: v4.00+",
            "PlayResX: 1280",
            "PlayResY: 720",
            "ScaledBorderAndShadow: yes",
            "",
            "[V4+ Styles]",
            "Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour,"
                + " OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut,"
                + " ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow,"
                + " Alignment, MarginL, MarginR, MarginV, Encoding",
            "Style: TAnimeMain,Arial,52,&H00FFFFFF,&H000019FF,&H80000000,"
                + "&H80000000,0,0,0,0,100,100,0,0,1,2,0,8,20,20,30,1",
            "Style: TAnimeBg,Arial,40,&H0000D9FF,&H000019FF,&H80000000,"
                + "&H80000000,0,0,0,0,100,100,0,0,1,2,0,2,20,20,30,1",
            "",
            "[Events]",
            "Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV,"
                + " Effect, Text"
        ]
        for seg in track.segments.sorted(by: { $0.start < $1.start }) {
            let text = seg.text.trimmingCharacters(in: .whitespacesAndNewlines)
                .replacingOccurrences(of: "\n", with: "\\N")
            guard !text.isEmpty else { continue }
            let style = seg.role == .background ? "TAnimeBg" : "TAnimeMain"
            let layer = seg.role == .background ? 0 : 1
            out.append("Dialogue: \(layer),\(assStamp(seg.start)),"
                + "\(assStamp(seg.end)),\(style),,0,0,0,,\(text)")
        }
        return out.joined(separator: "\n") + "\n"
    }
}
