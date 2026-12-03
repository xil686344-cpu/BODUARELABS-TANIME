import Foundation
import TanimeCore

/// Traduttore offline via Argos Translate (Python, modelli locali).
/// Parla con `scripts/argos_bridge.py` via JSON su stdin/stdout:
/// in {"from": "en", "to": "it", "texts": [...]} -> out {"texts": [...]}.
/// I timestamp NON si toccano: vanno con il parlato originale.
final class ArgosTranslator: SegmentTranslator {

    let name = "argos"
    let pythonURL: URL
    let bridgeURL: URL
    var timeout: TimeInterval = 900

    init(pythonURL: URL = URL(fileURLWithPath: "/usr/bin/python3"),
         bridgeURL: URL? = nil) {
        self.pythonURL = pythonURL
        if let bridgeURL = bridgeURL {
            self.bridgeURL = bridgeURL
        } else if let bundled = Bundle.main.resourceURL?.appendingPathComponent("argos_bridge.py"),
                  FileManager.default.fileExists(atPath: bundled.path) {
            self.bridgeURL = bundled
        } else {
            self.bridgeURL = URL(fileURLWithPath: "scripts/argos_bridge.py")
        }
    }

    static func status(pythonURL: URL = URL(fileURLWithPath: "/usr/bin/python3"),
                       bridgeURL: URL? = nil) -> (ready: Bool, detail: String) {
        let fm = FileManager.default
        let me = ArgosTranslator(pythonURL: pythonURL, bridgeURL: bridgeURL)
        guard fm.isExecutableFile(atPath: me.pythonURL.path)
            || fm.fileExists(atPath: me.pythonURL.path) else {
            return (false, "python3 non trovato.")
        }
        guard fm.fileExists(atPath: me.bridgeURL.path) else {
            return (false, "argos_bridge.py non trovato: ricompila la app dallo zip del repo.")
        }
        let check = Process()
        check.executableURL = me.pythonURL
        check.arguments = ["-c", "import argostranslate.translate"]
        check.standardOutput = FileHandle.nullDevice
        check.standardError = FileHandle.nullDevice
        do {
            try check.run()
            check.waitUntilExit()
        } catch {
            return (false, "argostranslate non installato: esegui scripts/install-argos.sh")
        }
        guard check.terminationStatus == 0 else {
            return (false, "argostranslate non installato: esegui scripts/install-argos.sh")
        }
        return (true, "Argos Translate pronto, offline.")
    }

    func translate(track: SubtitleTrack,
                   targetLanguage: String,
                   progress: ((Double) -> Void)?,
                   completion: @escaping (Result<SubtitleTrack, TanimeError>) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async {
            struct Req: Encodable {
                let from: String
                let to: String
                let texts: [String]
            }
            struct Res: Decodable {
                let texts: [String]?
                let error: String?
            }
            let req = Req(from: track.languageCode, to: targetLanguage,
                          texts: track.segments.map { $0.text })
            guard let input = try? JSONEncoder().encode(req) else {
                self.done(.failure(.translationFailed("richiesta non codificabile.")), completion)
                return
            }
            let proc = Process()
            proc.executableURL = self.pythonURL
            proc.arguments = [self.bridgeURL.path]
            let inPipe = Pipe()
            let outPipe = Pipe()
            let errPipe = Pipe()
            proc.standardInput = inPipe
            proc.standardOutput = outPipe
            proc.standardError = errPipe
            do {
                try proc.run()
            } catch {
                self.done(.failure(.translationFailed(error.localizedDescription)), completion)
                return
            }
            inPipe.fileHandleForWriting.write(input)
            try? inPipe.fileHandleForWriting.close()
            let deadline = Date().addingTimeInterval(self.timeout)
            var polled = false
            while proc.isRunning && Date() < deadline {
                Thread.sleep(forTimeInterval: 0.5)
                if !polled {
                    polled = true
                    DispatchQueue.main.async { progress?(0.5) }
                }
            }
            if proc.isRunning {
                proc.terminate()
                self.done(.failure(.translationFailed("timeout.")), completion)
                return
            }
            guard proc.terminationStatus == 0 else {
                let msg = String(data: errPipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
                self.done(.failure(.translationFailed(String(msg.prefix(300))))), completion)
                return
            }
            let data = outPipe.fileHandleForReading.readDataToEndOfFile()
            guard let res = try? JSONDecoder().decode(Res.self, from: data),
                  let texts = res.texts, texts.count == track.segments.count else {
                let msg = (try? JSONDecoder().decode(Res.self, from: data))?.error
                self.done(.failure(.translationFailed(msg ?? "coppia \(track.languageCode)→\(targetLanguage) non installata: vedi scripts/install-argos.sh")), completion)
                return
            }
            let segs = zip(track.segments, texts).map { old, text in
                SubtitleSegment(index: old.index, start: old.start, end: old.end, text: text)
            }
            DispatchQueue.main.async { progress?(1.0) }
            self.done(.success(SubtitleTrack(languageCode: targetLanguage, segments: segs)), completion)
        }
    }

    private func done(_ result: Result<SubtitleTrack, TanimeError>,
                      _ completion: @escaping (Result<SubtitleTrack, TanimeError>) -> Void) {
        DispatchQueue.main.async { completion(result) }
    }
}
