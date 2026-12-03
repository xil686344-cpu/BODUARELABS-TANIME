import Foundation

/// Parsing dell'output JSON di whisper.cpp (`whisper-cli -oj`).
/// Forma reale: {"transcription": [{"timestamps": {"from": "00:00:03,540",
/// "to": "00:00:05,100"}, "offsets": {...}, "text": "..."}], ...}
/// La lingua rilevata può mancare (versioni vecchie): in quel caso resta "auto".
public struct WhisperSupport {

    struct Payload: Decodable {
        struct Item: Decodable {
            struct Stamps: Decodable {
                let from: String
                let to: String
            }
            let timestamps: Stamps
            let text: String
        }
        let transcription: [Item]
        let language: String?
    }

    /// "00:00:03,540" (o con il punto) -> secondi. Funzione pura.
    public static func seconds(_ stamp: String) -> Double? {
        let clean = stamp.replacingOccurrences(of: ",", with: ".")
        let parts = clean.split(separator: ":")
        guard parts.count == 3,
              let h = Double(parts[0]),
              let m = Double(parts[1]),
              let s = Double(parts[2]) else { return nil }
        return h * 3600 + m * 60 + s
    }

    /// JSON whisper -> traccia sottotitoli con timestamp ORIGINALI.
    /// Gli indici partono da 1 (formato SRT). Righe vuote scartate.
    public static func track(fromJson data: Data, languageCode: String) throws -> (SubtitleTrack, detected: String) {
        let payload = try JSONDecoder().decode(Payload.self, from: data)
        var segments: [SubtitleSegment] = []
        var n = 1
        for item in payload.transcription {
            guard let start = seconds(item.timestamps.from),
                  let end = seconds(item.timestamps.to) else { continue }
            let text = item.text.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !text.isEmpty, end > start else { continue }
            segments.append(SubtitleSegment(index: n, start: start, end: end, text: text))
            n += 1
        }
        let lang = payload.language ?? languageCode
        return (SubtitleTrack(languageCode: languageCode, segments: segments), lang)
    }
}
