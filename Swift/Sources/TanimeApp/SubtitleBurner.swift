import Foundation
import AVFoundation
import CoreMedia
import QuartzCore
import TanimeCore

/// Imprime i sottotitoli nel video (sovraimpressione reale): composition con
/// livello CoreAnimation; il testo cambia ai timestamp via keyframe discreta.
/// Audio originale invariato; export MP4 HighestQuality.
final class SubtitleBurner {

    static func burn(videoURL: URL,
                     track: SubtitleTrack,
                     outputURL: URL,
                     progress: ((Double) -> Void)?,
                     completion: @escaping (Result<URL, TanimeError>) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async {
            let asset = AVAsset(url: videoURL)
            guard let videoTrack = asset.tracks(withMediaType: .video).first else {
                self.done(.failure(.noVideoTrack), completion); return
            }
            var renderSize = videoTrack.naturalSize.applying(videoTrack.preferredTransform)
            renderSize = CGSize(width: abs(renderSize.width), height: abs(renderSize.height))
            guard renderSize.width > 0, renderSize.height > 0 else {
                self.done(.failure(.exportFailed("dimensioni video non valide.")), completion); return
            }
            let duration = asset.duration
            let durSec = CMTimeGetSeconds(duration)
            guard durSec.isFinite && durSec > 0 else {
                self.done(.failure(.exportFailed("durata video non valida.")), completion); return
            }

            let composition = AVMutableVideoComposition()
            composition.renderSize = renderSize
            composition.frameDuration = CMTime(value: 1, timescale: 30)
            let instruction = AVMutableVideoCompositionInstruction()
            instruction.timeRange = CMTimeRange(start: .zero, duration: duration)
            let layerInstruction = AVMutableVideoCompositionLayerInstruction(assetTrack: videoTrack)
            instruction.layerInstructions = [layerInstruction]
            composition.instructions = [instruction]

            // Overlay: due livelli — protagonista in alto, brusio in basso.
            let overlay = CALayer()
            overlay.frame = CGRect(origin: .zero, size: renderSize)
            let boxH = renderSize.height * 0.16
            let textLayer = CATextLayer()
            textLayer.frame = CGRect(x: renderSize.width * 0.06, y: renderSize.height * 0.03,
                                     width: renderSize.width * 0.88, height: boxH)
            textLayer.alignmentMode = .center
            textLayer.isWrapped = true
            textLayer.truncationMode = .end
            textLayer.fontSize = max(12, renderSize.height * 0.04)
            if let font = CGFont("Helvetica-Bold" as CFString) {
                textLayer.font = font
            }
            textLayer.foregroundColor = CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 1)
            textLayer.shadowOpacity = 0.9
            textLayer.shadowRadius = 3
            textLayer.contentsScale = 2.0

            // Fascia alta per il protagonista (textLayer resta per il fondo).
            let topLayer = CATextLayer()
            topLayer.frame = CGRect(x: renderSize.width * 0.06, y: renderSize.height * 0.81,
                                    width: renderSize.width * 0.88, height: boxH)
            topLayer.alignmentMode = .center
            topLayer.isWrapped = true
            topLayer.truncationMode = .end
            topLayer.fontSize = max(14, renderSize.height * 0.045)
            if let topFont = CGFont("Helvetica-Bold" as CFString) {
                topLayer.font = topFont
            }
            topLayer.foregroundColor = CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 1)
            topLayer.shadowOpacity = 0.9
            topLayer.shadowRadius = 3
            topLayer.contentsScale = 2.0

            // Keyframe discreta per ruolo: testo ai timestamp, vuoto fuori.
            func animate(_ layer: CATextLayer, role: SubtitleRole) {
                var values: [NSString] = ["", ""]
                var times: [NSNumber] = [0, 0]
                for seg in track.segments where seg.role == role {
                    values.append(seg.text as NSString)
                    times.append(NSNumber(value: seg.start / durSec))
                    values.append("")
                    times.append(NSNumber(value: min(1.0, seg.end / durSec)))
                }
                values.append("")
                times.append(1.0)
                let anim = CAKeyframeAnimation(keyPath: "string")
                anim.values = values
                anim.keyTimes = times
                anim.calculationMode = .discrete
                anim.duration = durSec
                anim.beginTime = AVCoreAnimationBeginTimeAtZero
                anim.isRemovedOnCompletion = false
                anim.fillMode = .forwards
                layer.add(anim, forKey: "subs")
            }
            animate(topLayer, role: .main)
            animate(textLayer, role: .background)

            let parent = CALayer()
            parent.frame = CGRect(origin: .zero, size: renderSize)
            let videoLayer = CALayer()
            videoLayer.frame = CGRect(origin: .zero, size: renderSize)
            parent.addSublayer(videoLayer)
            parent.addSublayer(overlay)
            overlay.addSublayer(topLayer)
            overlay.addSublayer(textLayer)
            composition.animationTool = AVVideoCompositionCoreAnimationTool(
                postProcessingAsVideoLayer: videoLayer, in: parent)

            try? FileManager.default.removeItem(at: outputURL)
            guard let export = AVAssetExportSession(asset: asset,
                                                    presetName: AVAssetExportPresetHighestQuality) else {
                self.done(.failure(.exportFailed("export session non creata.")), completion); return
            }
            export.videoComposition = composition
            export.outputURL = outputURL
            export.outputFileType = .mp4
            var timer: Timer?
            DispatchQueue.main.sync {
                timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
                    progress?(Double(export.progress))
                }
            }
            export.exportAsynchronously {
                DispatchQueue.main.async { timer?.invalidate() }
                if export.status == .completed {
                    DispatchQueue.main.async { progress?(1.0) }
                    self.done(.success(outputURL), completion)
                } else {
                    self.done(.failure(.exportFailed(export.error?.localizedDescription ?? "sconosciuto")), completion)
                }
            }
        }
    }

    private static func done(_ result: Result<URL, TanimeError>,
                             _ completion: @escaping (Result<URL, TanimeError>) -> Void) {
        DispatchQueue.main.async { completion(result) }
    }
}
