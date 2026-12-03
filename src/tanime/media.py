"""Adattatori multimediali: implementare qui l'integrazione con FFmpeg.

Usare subprocess.run con una lista di argomenti, non con una shell string,
e riportare all'interfaccia gli errori di FFmpeg in modo leggibile.

La pipeline passa al renderer un file .ass (layered.ass): gli stili TAnimeMain
(protagonista, in alto) e TAnimeBg (brusio, in basso) sono già posizionati,
quindi basta il filtro subtitles senza stili aggiuntivi. L'.srt con gli stessi
tempi resta disponibile per l'esportazione.
"""

from pathlib import Path


class FFmpegAudioExtractor:
    def extract(self, video_path: Path, audio_path: Path) -> None:
        raise NotImplementedError("Collegare FFmpeg per estrarre l'audio.")


class FFmpegVideoRenderer:
    def burn_subtitles(
        self,
        video_path: Path,
        subtitle_path: Path,
        output_path: Path,
    ) -> None:
        raise NotImplementedError("Collegare FFmpeg per imprimere i sottotitoli.")
