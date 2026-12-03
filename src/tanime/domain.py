from dataclasses import dataclass


@dataclass(frozen=True)
class SpeechSegment:
    """Segmento riconosciuto nella lingua originale, in secondi."""
    start: float
    end: float
    text: str


@dataclass(frozen=True)
class Transcript:
    detected_language: str
    segments: tuple[SpeechSegment, ...]


@dataclass(frozen=True)
class Subtitle:
    """Traduzione associata al timestamp del segmento originale.

    role: "main" = protagonista (in alto), "background" = brusio (in basso).
    """
    start: float
    end: float
    original_text: str
    translated_text: str
    role: str = "main"


@dataclass(frozen=True)
class SubtitleDocument:
    source_language: str
    target_language: str
    subtitles: tuple[Subtitle, ...]


@dataclass(frozen=True)
class ProjectOptions:
    input_video: str
    output_video: str
    target_language: str
    source_language: str | None = None  # None = rilevamento automatico
    export_srt: bool = True
