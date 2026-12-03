from pathlib import Path

from tanime.domain import SubtitleDocument
from tanime.roles import BACKGROUND


def _format_timestamp(seconds: float) -> str:
    milliseconds = round(seconds * 1000)
    hours, milliseconds = divmod(milliseconds, 3_600_000)
    minutes, milliseconds = divmod(milliseconds, 60_000)
    whole_seconds, milliseconds = divmod(milliseconds, 1000)

    return (
        f"{hours:02}:{minutes:02}:{whole_seconds:02},"
        f"{milliseconds:03}"
    )


def write_srt(document: SubtitleDocument, path: Path) -> None:
    """Scrive SRT conservando i timestamp dei segmenti sorgente.

    Le voci sovrapposte restano entrambe, ordinate per inizio (a parità,
    prima il protagonista): i tempi originali non si toccano.
    """
    blocks: list[str] = []

    ordered = sorted(
        document.subtitles, key=lambda s: (s.start, 0 if s.role != BACKGROUND else 1)
    )
    for index, subtitle in enumerate(ordered, start=1):
        text = subtitle.translated_text.strip()
        if not text:
            continue

        blocks.append(
            f"{index}\n"
            f"{_format_timestamp(subtitle.start)} --> "
            f"{_format_timestamp(subtitle.end)}\n"
            f"{text}\n"
        )

    path.write_text("\n".join(blocks), encoding="utf-8")


def _ass_stamp(seconds: float) -> str:
    """Secondi -> h:mm:ss.cc (ASS usa i centesimi)."""
    milliseconds = round(max(0.0, seconds) * 1000)
    hours, milliseconds = divmod(milliseconds, 3_600_000)
    minutes, milliseconds = divmod(milliseconds, 60_000)
    whole_seconds, milliseconds = divmod(milliseconds, 1000)
    return f"{hours}:{minutes:02}:{whole_seconds:02}.{milliseconds // 10:02}"


def write_ass(document: SubtitleDocument, path: Path) -> None:
    """Scrive ASS con posizioni: protagonista in alto, brusio in basso.

    Serve al burn-in (filtro subtitles di FFmpeg): gli stili TAnimeMain
    (Alignment 8, alto-centro) e TAnimeBg (Alignment 2, basso-centro)
    separano le due voci negli stessi tempi originali.
    """
    header = [
        "[Script Info]",
        "Title: TANIME layered subtitles",
        "ScriptType: v4.00+",
        "PlayResX: 1280",
        "PlayResY: 720",
        "ScaledBorderAndShadow: yes",
        "",
        "[V4+ Styles]",
        "Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour,"
        " OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut,"
        " ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow,"
        " Alignment, MarginL, MarginR, MarginV, Encoding",
        "Style: TAnimeMain,Arial,52,&H00FFFFFF,&H000019FF,&H80000000,"
        "&H80000000,0,0,0,0,100,100,0,0,1,2,0,8,20,20,30,1",
        "Style: TAnimeBg,Arial,40,&H0000D9FF,&H000019FF,&H80000000,"
        "&H80000000,0,0,0,0,100,100,0,0,1,2,0,2,20,20,30,1",
        "",
        "[Events]",
        "Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV,"
        " Effect, Text",
    ]
    events: list[str] = []
    ordered = sorted(
        document.subtitles, key=lambda s: (s.start, 0 if s.role != BACKGROUND else 1)
    )
    for subtitle in ordered:
        text = subtitle.translated_text.strip().replace("\n", "\\N")
        if not text:
            continue
        if subtitle.role == BACKGROUND:
            style, layer = "TAnimeBg", 0
        else:
            style, layer = "TAnimeMain", 1
        events.append(
            f"Dialogue: {layer},{_ass_stamp(subtitle.start)},"
            f"{_ass_stamp(subtitle.end)},{style},,0,0,0,,{text}"
        )

    path.write_text("\n".join(header + events) + "\n", encoding="utf-8")
