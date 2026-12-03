"""Ruoli delle voci sovrapposte: protagonista in alto, brusio in basso.

Quando due voci parlano insieme (flashback, scene affollate, audio registrati
da una sola fonte), i segmenti con tempi sovrapposti formano un gruppo.
Nel gruppo, il segmento che continua la voce principale è il protagonista
("main"), gli altri sono fondo ("background").

Euristica provvisoria in attesa di diarizzazione reale (es. whisperx/pyannote):
nel gruppo vince il segmento più lungo (di solito il protagonista tiene la
battuta, interiezioni e brusio sono più brevi); a parità vince chi inizia prima.
I segmenti isolati restano "main". Funzione pura, coperta da test.
I ruoli assegnati in automatico vanno sempre rivisti a mano.
"""

from tanime.domain import SpeechSegment

MAIN = "main"
BACKGROUND = "background"


def assign_roles(segments: list[SpeechSegment]) -> list[str]:
    """Assegna un ruolo a ogni segmento, mantenendo l'ordine in ingresso."""
    roles = [MAIN] * len(segments)
    order = sorted(
        range(len(segments)),
        key=lambda i: (segments[i].start, segments[i].end),
    )

    i = 0
    while i < len(order):
        j = i
        group_end = segments[order[i]].end
        # Sovrapposizione stretta: chi inizia esattamente alla fine non si tocca.
        while j + 1 < len(order) and segments[order[j + 1]].start < group_end:
            j += 1
            group_end = max(group_end, segments[order[j]].end)

        if j > i:
            group = order[i : j + 1]
            best = max(
                group,
                key=lambda k: (
                    segments[k].end - segments[k].start,
                    -segments[k].start,
                ),
            )
            for k in group:
                roles[k] = MAIN if k == best else BACKGROUND

        i = j + 1

    return roles
