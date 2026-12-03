from pathlib import Path
from tempfile import TemporaryDirectory

from tanime.domain import ProjectOptions, Subtitle, SubtitleDocument
from tanime.ports import (
    AudioExtractor,
    SpeechRecognizer,
    TextTranslator,
    VideoRenderer,
)
from tanime.subtitles import write_srt


class TranslationPipeline:
    def __init__(
        self,
        audio_extractor: AudioExtractor,
        speech_recognizer: SpeechRecognizer,
        translator: TextTranslator,
        video_renderer: VideoRenderer,
    ) -> None:
        self.audio_extractor = audio_extractor
        self.speech_recognizer = speech_recognizer
        self.translator = translator
        self.video_renderer = video_renderer

    def run(self, options: ProjectOptions) -> SubtitleDocument:
        video_path = Path(options.input_video)
        output_path = Path(options.output_video)

        if not video_path.is_file():
            raise FileNotFoundError(f"Video non trovato: {video_path}")
        if options.target_language == options.source_language:
            raise ValueError("La lingua di destinazione deve essere diversa.")

        with TemporaryDirectory(prefix="tanime-") as temp_dir:
            audio_path = Path(temp_dir) / "audio.wav"
            self.audio_extractor.extract(video_path, audio_path)

            transcript = self.speech_recognizer.transcribe(
                audio_path,
                language_hint=options.source_language,
            )

            subtitles: list[Subtitle] = []
            for segment in transcript.segments:
                if segment.end <= segment.start:
                    continue

                translated = self.translator.translate(
                    segment.text,
                    source_language=transcript.detected_language,
                    target_language=options.target_language,
                )

                # I tempi rimangono quelli riconosciuti nel video originale.
                subtitles.append(
                    Subtitle(
                        start=segment.start,
                        end=segment.end,
                        original_text=segment.text,
                        translated_text=translated,
                    )
                )

            document = SubtitleDocument(
                source_language=transcript.detected_language,
                target_language=options.target_language,
                subtitles=tuple(subtitles),
            )

            srt_path = Path(temp_dir) / "translated.srt"
            write_srt(document, srt_path)

            self.video_renderer.burn_subtitles(
                video_path=video_path,
                subtitle_path=srt_path,
                output_path=output_path,
            )

            return document
