import Foundation
import AVFoundation
import TanimeCore

/// Estrae l'audio di un video in WAV 16 kHz mono 16-bit: il formato che
/// whisper.cpp digerisce direttamente. Gira in background.
final class VideoAudioExtractor {

    /// Info video per la UI: durata + dimensioni.
    struct Info {
        let duration: Double
        let sizeText: String
    }

    static func info(videoURL: URL) -> Info {
        let asset = AVAsset(url: videoURL)
        let dur = CMTimeGetSeconds(asset.duration)
        var size = ""
        if let track = asset.tracks(withMediaType: .video).first {
            let s = track.naturalSize.applying(track.preferredTransform)
            size = "\(Int(abs(s.width)))×\(Int(abs(s.height)))"
        }
        return Info(duration: dur.isFinite ? dur : 0, sizeText: size)
    }

    static func extractWav(videoURL: URL,
                           progress: ((Double) -> Void)?,
                           completion: @escaping (Result<URL, TanimeError>) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async {
            let asset = AVAsset(url: videoURL)
            guard asset.tracks(withMediaType: .video).first != nil else {
                complete(.failure(.noVideoTrack)); return
            }
            guard let audioTrack = asset.tracks(withMediaType: .audio).first else {
                complete(.failure(.noAudioTrack)); return
            }
            do {
                let reader = try AVAssetReader(asset: asset)
                let outSettings: [String: Any] = [
                    AVFormatIDKey: kAudioFormatLinearPCM,
                    AVSampleRateKey: 16000,
                    AVNumberOfChannelsKey: 1,
                    AVLinearPCMBitDepthKey: 16,
                    AVLinearPCMIsFloatKey: false,
                    AVLinearPCMIsNonInterleaved: false
                ]
                let readerOut = AVAssetReaderTrackOutput(track: audioTrack, outputSettings: outSettings)
                readerOut.alwaysCopiesSampleData = false
                reader.add(readerOut)
                let wavURL = FileManager.default.temporaryDirectory
                    .appendingPathComponent("tanime-\(Int(Date().timeIntervalSince1970)).wav")
                try? FileManager.default.removeItem(at: wavURL)
                let writer = try AVAssetWriter(outputURL: wavURL, fileType: .wav)
                let writerIn = AVAssetWriterInput(mediaType: .audio, outputSettings: outSettings)
                writerIn.expectsMediaDataInRealTime = false
                writer.add(writerIn)
                writer.startWriting()
                reader.startReading()
                writer.startSession(atSourceTime: .zero)
                let dur = CMTimeGetSeconds(asset.duration)
                while reader.status == .reading {
                    guard let buffer = readerOut.copyNextSampleBuffer() else { break }
                    while !writerIn.isReadyForMoreMediaData { Thread.sleep(forTimeInterval: 0.01) }
                    writerIn.append(buffer)
                    if dur.isFinite && dur > 0 {
                        let t = CMTimeGetSeconds(CMSampleBufferGetPresentationTimeStamp(buffer))
                        DispatchQueue.main.async { progress?(min(0.99, t / dur)) }
                    }
                }
                writerIn.markAsFinished()
                writer.finishWriting {
                    if writer.status == .completed {
                        DispatchQueue.main.async { progress?(1.0) }
                        complete(.success(wavURL))
                    } else {
                        complete(.failure(.audioExtractionFailed(writer.error?.localizedDescription ?? "writer")))
                    }
                }
            } catch {
                complete(.failure(.audioExtractionFailed(error.localizedDescription)))
            }

            func complete(_ result: Result<URL, TanimeError>) {
                DispatchQueue.main.async { completion(result) }
            }
        }
    }
}
