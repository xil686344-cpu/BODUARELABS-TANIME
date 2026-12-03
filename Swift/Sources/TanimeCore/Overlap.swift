import Foundation

/// Voci sovrapposte (flashback, scene affollate, brusio da una sola fonte):
/// i segmenti con tempi sovrapposti si separano in protagonista (in alto)
/// e fondo (in basso). Euristica provvisoria in attesa di diarizzazione reale:
/// nel gruppo sovrapposto vince il segmento più lungo (il protagonista tiene
/// la battuta, interiezioni e brusio sono più brevi); a parità vince chi inizia
/// prima. I segmenti isolati restano protagonista. Funzione pura, coperta da test.
/// I ruoli automatici vanno sempre rivisti a mano prima dell'export.
public struct SpeakerRoles {

    public static func assign(_ segments: [SubtitleSegment]) -> [SubtitleSegment] {
        var roles = Array(repeating: SubtitleRole.main, count: segments.count)
        let order = segments.indices.sorted {
            if segments[$0].start != segments[$1].start {
                return segments[$0].start < segments[$1].start
            }
            return segments[$0].end < segments[$1].end
        }
        var i = 0
        while i < order.count {
            var j = i
            var groupEnd = segments[order[i]].end
            // Sovrapposizione stretta: chi inizia alla fine non si tocca.
            while j + 1 < order.count, segments[order[j + 1]].start < groupEnd {
                j += 1
                groupEnd = max(groupEnd, segments[order[j]].end)
            }
            if j > i {
                let group = Array(order[i...j])
                var best = group[0]
                for k in group.dropFirst() {
                    let dBest = segments[best].end - segments[best].start
                    let dK = segments[k].end - segments[k].start
                    if dK > dBest
                        || (dK == dBest && segments[k].start < segments[best].start) {
                        best = k
                    }
                }
                for k in group {
                    roles[k] = (k == best) ? .main : .background
                }
            }
            i = j + 1
        }
        return segments.indices.map {
            SubtitleSegment(index: segments[$0].index,
                            start: segments[$0].start,
                            end: segments[$0].end,
                            text: segments[$0].text,
                            role: roles[$0])
        }
    }
}
