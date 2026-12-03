import Foundation

/// Lingua con codice whisper/Argos. "auto" = rilevamento whisper.
public struct Language: Codable, Hashable {
    public let code: String
    public let name: String

    public init(code: String, name: String) {
        self.code = code
        self.name = name
    }

    public static let auto = Language(code: "auto", name: "Rileva da sola")

    /// Giapponese per primo: TANIME nasce per gli anime.
    public static let initial: [Language] = [
        .auto,
        Language(code: "ja", name: "Giapponese"),
        Language(code: "en", name: "Inglese"),
        Language(code: "it", name: "Italiano"),
        Language(code: "de", name: "Tedesco"),
        Language(code: "fr", name: "Francese"),
        Language(code: "es", name: "Spagnolo"),
        Language(code: "pt", name: "Portoghese"),
        Language(code: "zh", name: "Cinese"),
        Language(code: "ko", name: "Coreano")
    ]
}

/// Un sottotitolo: tempi in secondi, testo già pulito.
/// role: protagonista (in alto) o fondo/brusio (in basso).
public struct SubtitleSegment: Codable, Hashable {
    public let index: Int
    public let start: Double
    public let end: Double
    public let text: String
    public let role: SubtitleRole

    public init(index: Int, start: Double, end: Double, text: String,
                role: SubtitleRole = .main) {
        self.index = index
        self.start = start
        self.end = end
        self.text = text
        self.role = role
    }
}

/// Ruolo voce per le sovrapposizioni: protagonista in alto, fondo in basso.
public enum SubtitleRole: String, Codable, Hashable {
    case main
    case background
}

public struct SubtitleTrack: Codable {
    public let languageCode: String
    public var segments: [SubtitleSegment]

    public init(languageCode: String, segments: [SubtitleSegment]) {
        self.languageCode = languageCode
        self.segments = segments
    }

    /// Sposta tutti i tempi (sincronizzazione fine). Funzione pura.
    public func shifted(by delta: Double) -> SubtitleTrack {
        let segs = segments.map {
            SubtitleSegment(index: $0.index,
                            start: max(0, $0.start + delta),
                            end: max(0, $0.end + delta),
                            text: $0.text, role: $0.role)
        }
        return SubtitleTrack(languageCode: languageCode, segments: segs)
    }
}

public enum TanimeError: Error, Equatable {
    case noVideoTrack
    case noAudioTrack
    case audioExtractionFailed(String)
    case whisperMissing(String)
    case whisperFailed(String)
    case emptyTranscription
    case translatorMissing(String)
    case translationFailed(String)
    case exportFailed(String)
    case fileWriteFailed(String)

    public var message: String {
        switch self {
        case .noVideoTrack:
            return "Il file non contiene una traccia video."
        case .noAudioTrack:
            return "Il video non ha traccia audio da trascrivere."
        case let .audioExtractionFailed(d):
            return "Estrazione audio fallita: \(d)"
        case let .whisperMissing(d):
            return "whisper non pronto: \(d)"
        case let .whisperFailed(d):
            return "Trascrizione fallita: \(d)"
        case .emptyTranscription:
            return "whisper non ha rilevato parlato nel video."
        case let .translatorMissing(d):
            return "Traduttore non disponibile: \(d)"
        case let .translationFailed(d):
            return "Traduzione fallita: \(d)"
        case let .exportFailed(d):
            return "Export fallito: \(d)"
        case let .fileWriteFailed(d):
            return "Scrittura file fallita: \(d)"
        }
    }
}
