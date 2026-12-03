import Foundation
import TanimeCore

/// Trascrittore reale: lancia `whisper-cli -oj` sul WAV e legge i segmenti
/// con i loro timestamp. Con `translateToEnglish` usa `--translate` (passo
/// singolo giapponese→inglese, ideale anime). Rilevamento lingua con `-l auto`.
final class WhisperTranscriber: SegmentTranscriber {

    let cliURL: URL
    let modelsDir: URL
    var modelVariant: String
    var timeout: TimeInterval = 1800

    init(cliURL: URL, modelsDir: URL, modelVariant: String = "base") {
        self.cliURL = cliURL
        self.modelsDir = modelsDir
        self.modelVariant = modelVariant
    }

    static func modelFile(variant: String) -> String {
        return "ggml-\(variant).bin"
    }

    static func standardURLs() -> (cli: URL, models: URL) {
        let fm = FileManager.default
        let bundled = Bundle.main.executableURL?.deletingLastPathComponent()
            .appendingPathComponent("whisper-cli")
        let cli = ([bundled, URL(fileURLWithPath: "/usr/local/bin/whisper-cli")].compactMap { $0 })
            .first(where: { fm.isExecutableFile(atPath: $0.path) })
            ?? URL(fileURLWithPath: "/usr/local/bin/whisper-cli")
        let support = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let models = support
            .appendingPathComponent("Tanime", isDirectory: true)
            .appendingPathComponent("models", isDirectory: true)
        return (cli, models)
    }

    static func status(cliURL: URL, modelsDir: URL, variant: String) -> (ready: Bool, detail: String) {
        let fm = FileManager.default
        guard fm.isExecutableFile(atPath: cliURL.path) else {
            return (false, "whisper-cli non trovato: esegui scripts/setup-whisper.sh")
        }
        let model = modelsDir.appendingPathComponent(modelFile(variant: variant)).path
        var isDir: ObjCBool = false
        guard fm.fileExists(atPath: model, isDirectory: &isDir), !isDir.boolValue else {
            return (false, "Modello \(modelFile(variant: variant)) mancante: esegui scripts/download-model.sh \(variant)")
        }
        return (true, "whisper + \(modelFile(variant: variant)) pronti, offline.")
    }

    func transcribe(wav: URL,
                    languageCode: String,
                    translateToEnglish: Bool,
                    progress: ((Double) -> Void)?,
                    completion: @escaping (Result<(SubtitleTrack, detected: String), TanimeError>) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async {
            let fm = FileManager.default
            guard fm.isExecutableFile(atPath: self.cliURL.path) else {
                self.done(.failure(.whisperMissing("whisper-cli non trovato: esegui scripts/setup-whisper.sh")), completion)
                return
            }
            let model = self.modelsDir.appendingPathComponent(WhisperTranscriber.modelFile(variant: self.modelVariant)).path
            guard fm.fileExists(atPath: model) else {
                self.done(.failure(.whisperMissing("modello mancante: esegui scripts/download-model.sh \(self.modelVariant)")), completion)
                return
            }
            let prefix = wav.deletingPathExtension().path + "-subs"
            var args = ["-m", model, "-l", languageCode, "-f", wav.path, "-oj", "-of", prefix]
            if translateToEnglish { args.append("-tr") }
            let proc = Process()
            proc.executableURL = self.cliURL
            proc.arguments = args
            let errPipe = Pipe()
            proc.standardError = errPipe
            proc.standardOutput = FileHandle.nullDevice
            DispatchQueue.main.async { progress?(0.05) }
            do {
                try proc.run()
            } catch {
                self.done(.failure(.whisperFailed(error.localizedDescription)), completion)
                return
            }
            let deadline = Date().addingTimeInterval(self.timeout)
            while proc.isRunning && Date() < deadline {
                Thread.sleep(forTimeInterval: 0.5)
                DispatchQueue.main.async { progress?(0.5) }
            }
            if proc.isRunning {
                proc.terminate()
                self.done(.failure(.whisperFailed("timeout dopo \(Int(self.timeout)) s.")), completion)
                return
            }
            guard proc.terminationStatus == 0 else {
                let msg = String(data: errPipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
                self.done(.failure(.whisperFailed(String(msg.prefix(200))))), completion)
                return
            }
            let jsonURL = URL(fileURLWithPath: prefix + ".json")
            guard let data = try? Data(contentsOf: jsonURL) else {
                self.done(.failure(.whisperFailed("JSON whisper illeggibile.")), completion)
                return
            }
            try? fm.removeItem(at: jsonURL)
            do {
                let (track, detected) = try WhisperSupport.track(fromJson: data, languageCode: languageCode)
                guard !track.segments.isEmpty else {
                    self.done(.failure(.emptyTranscription), completion)
                    return
                }
                DispatchQueue.main.async { progress?(1.0) }
                self.done(.success((track, detected)), completion)
            } catch {
                self.done(.failure(.whisperFailed("JSON non valido: \(error.localizedDescription)")), completion)
            }
        }
    }

    private func done(_ result: Result<(SubtitleTrack, detected: String), TanimeError>,
                      _ completion: @escaping (Result<(SubtitleTrack, detected: String), TanimeError>) -> Void) {
        DispatchQueue.main.async { completion(result) }
    }
}
