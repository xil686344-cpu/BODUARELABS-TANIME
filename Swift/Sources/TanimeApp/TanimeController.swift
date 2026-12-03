import Foundation
import TanimeCore

/// Orchestra la pipeline: video -> WAV -> whisper (timestamp originali) ->
/// traduzione (stessi timestamp) -> SRT/MP4. Chiama `onUpdate` sul main thread.
final class TanimeController {

    var videoURL: URL?
    var videoName: String = "nessun video"
    var videoInfo: String = ""
    var sourceLanguage = Language(code: "auto", name: "Rileva da sola")
    var targetLanguage = Language(code: "it", name: "Italiano")
    var modelVariant: String = "base"

    private(set) var progress: Double = 0
    private(set) var status: String = "Apri un video per cominciare."
    private(set) var running = false
    private(set) var originalTrack: SubtitleTrack?
    private(set) var translatedTrack: SubtitleTrack?

    var onUpdate: (() -> Void)?
    var onPreview: ((String) -> Void)?

    private let extractor = VideoAudioExtractor.self
    private var transcriber: WhisperTranscriber?
    private var translator: SegmentTranslator?

    func openVideo(_ url: URL) {
        videoURL = url
        videoName = url.lastPathComponent
        let info = VideoAudioExtractor.info(videoURL: url)
        videoInfo = info.sizeText.isEmpty
            ? String(format: "durata %.0f s", info.duration)
            : String(format: "%@ · durata %.0f s", info.sizeText, info.duration)
        originalTrack = nil
        translatedTrack = nil
        progress = 0
        status = "Video pronto: premi Genera sottotitoli."
        onUpdate?()
    }

    /// Scorciatoia veloce anime: giapponese -> inglese in un passo solo.
    var fastEnglishPath: Bool {
        return targetLanguage.code == "en"
    }

    func translatorForJob() -> SegmentTranslator {
        let st = ArgosTranslator.status()
        if st.ready {
            return ArgosTranslator()
        }
        return MissingTranslator(hint: "Argos non installato: esegui scripts/install-argos.sh "
            + "(oppure scegli Inglese per la traduzione diretta whisper).")
    }

    func generate() {
        guard let videoURL = videoURL else {
            status = "Apri prima un video."
            onUpdate?()
            return
        }
        guard !running else { return }
        running = true
        progress = 0
        originalTrack = nil
        translatedTrack = nil
        status = "Estrazione audio…"
        onUpdate?()

        let urls = WhisperTranscriber.standardURLs()
        let transcriber = WhisperTranscriber(cliURL: urls.cli, modelsDir: urls.models,
                                             modelVariant: modelVariant)
        self.transcriber = transcriber

        VideoAudioExtractor.extractWav(videoURL: videoURL, progress: { [weak self] p in
            self?.progress = p * 0.2
            self?.onUpdate?()
        }) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .failure(let err):
                self.finish(error: err.message)
            case .success(let wav):
                self.transcribe(wav: wav, transcriber: transcriber)
            }
        }
    }

    private func transcribe(wav: URL, transcriber: WhisperTranscriber) {
        status = "Trascrizione whisper (con timestamp)…"
        onUpdate?()
        let lang = sourceLanguage.code
        transcriber.transcribe(wav: wav, languageCode: lang,
                              translateToEnglish: fastEnglishPath,
                              progress: { [weak self] p in
                                self?.progress = 0.2 + p * 0.5
                                self?.onUpdate?()
                              }) { [weak self] result in
            guard let self = self else { return }
            try? FileManager.default.removeItem(at: wav)
            switch result {
            case .failure(let err):
                self.finish(error: err.message)
            case .success(let (track, detected)):
                if self.fastEnglishPath {
                    // Già tradotta in inglese: una sola traccia.
                    let en = SubtitleTrack(languageCode: "en", segments: track.segments)
                    self.originalTrack = track
                    self.translatedTrack = en
                    self.finishTrack(original: track, translated: en, detected: detected)
                } else {
                    let fixed = SubtitleTrack(languageCode: detected == "auto" ? lang : detected,
                                              segments: track.segments)
                    self.originalTrack = fixed
                    self.translate(track: fixed)
                }
            }
        }
    }

    private func translate(track: SubtitleTrack) {
        status = "Traduzione \(track.languageCode)→\(targetLanguage.code) (stessi timestamp)…"
        onUpdate?()
        let translator = translatorForJob()
        self.translator = translator
        translator.translate(track: track, targetLanguage: targetLanguage.code,
                             progress: { [weak self] p in
                                self?.progress = 0.7 + p * 0.3
                                self?.onUpdate?()
                             }) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .failure(let err):
                self.finish(error: err.message)
            case .success(let out):
                self.translatedTrack = out
                self.finishTrack(original: track, translated: out, detected: track.languageCode)
            }
        }
    }

    private func finishTrack(original: SubtitleTrack, translated: SubtitleTrack, detected: String) {
        // Voci sovrapposte: protagonista in alto, brusio in basso.
        let layered = SubtitleTrack(languageCode: translated.languageCode,
                                    segments: SpeakerRoles.assign(translated.segments))
        translatedTrack = layered
        progress = 1.0
        running = false
        let bg = layered.segments.filter { $0.role == .background }.count
        let note = bg > 0 ? " (\(bg) voci di fondo in basso)" : ""
        status = "Pronto: \(layered.segments.count) sottotitoli (\(detected)→\(layered.languageCode))\(note). Esporta .srt o MP4."
        onPreview?(SrtWriter.srt(layered))
        onUpdate?()
    }

    private func finish(error: String) {
        running = false
        progress = 0
        status = error
        onUpdate?()
    }

    // MARK: - Export

    func exportSRT(track: SubtitleTrack?, suffix: String) {
        guard let track = track, let videoURL = videoURL else { return }
        let dest = videoURL.deletingPathExtension()
            .appendingPathExtension("\(suffix).srt")
        do {
            try SrtWriter.srt(track).write(to: dest, atomically: true, encoding: .utf8)
            status = "Salvato: \(dest.lastPathComponent)"
        } catch {
            status = "Scrittura fallita: \(error.localizedDescription)"
        }
        onUpdate?()
    }

    func exportMP4() {
        guard let track = translatedTrack, let videoURL = videoURL, !running else { return }
        running = true
        status = "Impressione sottotitoli nel video…"
        onUpdate?()
        let dest = videoURL.deletingPathExtension()
            .appendingPathExtension("sub-\(track.languageCode).mp4")
        SubtitleBurner.burn(videoURL: videoURL, track: track, outputURL: dest,
                            progress: { [weak self] p in
                                self?.progress = p
                                self?.onUpdate?()
                            }) { [weak self] result in
            guard let self = self else { return }
            self.running = false
            switch result {
            case .success(let url):
                self.progress = 1.0
                self.status = "Video pronto: \(url.lastPathComponent)"
            case .failure(let err):
                self.status = err.message
            }
            self.onUpdate?()
        }
    }
}
