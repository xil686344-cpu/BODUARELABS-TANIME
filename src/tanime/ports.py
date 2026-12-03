from pathlib import Path
from typing import Protocol

from tanime.domain import Transcript


class AudioExtractor(Protocol):
    def extract(self, video_path: Path, audio_path: Path) -> None:
        """Estrae l'audio in un formato adatto al riconoscimento."""
        ...


class SpeechRecognizer(Protocol):
    def transcribe(
        self,
        audio_path: Path,
        language_hint: str | None = None,
    ) -> Transcript:
        """Ritorna lingua riconosciuta e segmenti con timestamp."""
        ...


class TextTranslator(Protocol):
    def translate(
        self,
        text: str,
        source_language: str,
        target_language: str,
    ) -> str:
        """Traduce un segmento usando un modello locale."""
        ...


class VideoRenderer(Protocol):
    def burn_subtitles(
        self,
        video_path: Path,
        subtitle_path: Path,
        output_path: Path,
    ) -> None:
        """Crea una copia del video con sottotitoli impressi."""
        ...
