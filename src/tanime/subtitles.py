from pathlib import Path

from tanime.domain import SubtitleDocument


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
    """Scrive SRT conservando i timestamp dei segmenti sorgente."""
    blocks: list[str] = []

    for index, subtitle in enumerate(document.subtitles, start=1):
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
