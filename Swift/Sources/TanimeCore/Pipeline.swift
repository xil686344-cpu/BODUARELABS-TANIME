import Foundation
import TanimeCore

/// Confine del trascrittore: WAV 16 kHz -> traccia con timestamp originali.
/// Implementazione reale: WhisperTranscriber (whisper.cpp -oj).
public protocol SegmentTranscriber {
    func transcribe(wav: URL,
                    languageCode: String,
                    translateToEnglish: Bool,
                    progress: ((Double) -> Void)?,
                    completion: @escaping (Result<(SubtitleTrack, detected: String), TanimeError>) -> Void)
}

/// Confine del traduttore: stessi segmenti, testo nella lingua di destinazione,
/// timestamp INVARIATI (vanno con il parlato originale).
/// Implementazioni: ArgosTranslator (offline, tutte le coppie installate),
/// MissingTranslator (seam onesto quando manca il pacchetto).
public protocol SegmentTranslator {
    var name: String { get }
    func translate(track: SubtitleTrack,
                   targetLanguage: String,
                   progress: ((Double) -> Void)?,
                   completion: @escaping (Result<SubtitleTrack, TanimeError>) -> Void)
}

/// Seam onesto: niente pacchetto, niente traduzione inventata.
public struct MissingTranslator: SegmentTranslator {
    public let name = "mancante"
    public let hint: String
    public init(hint: String) { self.hint = hint }

    public func translate(track: SubtitleTrack,
                          targetLanguage: String,
                          progress: ((Double) -> Void)?,
                          completion: @escaping (Result<SubtitleTrack, TanimeError>) -> Void) {
        completion(.failure(.translatorMissing(hint)))
    }
}
