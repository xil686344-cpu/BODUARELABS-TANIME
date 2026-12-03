from pathlib import Path
from tempfile import TemporaryDirectory

from tanime.domain import ProjectOptions, Subtitle, SubtitleDocument
from tanime.ports import (
    AudioExtractor,
    SpeakerResolver,
    SpeechRecognizer,
    TextTranslator,
    VideoRenderer,
)
from tanime.roles import assign_roles
from tanime.subtitles import write_ass, write_srt


class TranslationPipeline:
    def __init__(
        self,
        audio_extractor: AudioExtractor,
        speech_recognizer: SpeechRecognizer,
        translator: TextTranslator,
        video_renderer: VideoRenderer,
        speaker_resolver: SpeakerResolver | None = None,
    ) -> None:
        self.audio_extractor = audio_extractor
        self.speech_recognizer = speech_recognizer
        self.translator = translator
        self.video_renderer = video_renderer
        self.speaker_resolver = speaker_resolver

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

            # Segmenti validi; i ruoli si calcolano sui tempi originali.
            valid = [s for s in transcript.segments if s.end > s.start]
            if self.speaker_resolver is not None:
                roles = list(self.speaker_resolver.resolve(tuple(valid)))
            else:
                roles = assign_roles(valid)

            subtitles: list[Subtitle] = []
            for segment, role in zip(valid, roles):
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
                        role=role,
                    )
                )

            document = SubtitleDocument(
                source_language=transcript.detected_language,
                target_language=options.target_language,
                subtitles=tuple(subtitles),
            )

            srt_path = Path(temp_dir) / "translated.srt"
            write_srt(document, srt_path)

            # ASS per il burn-in: protagonista in alto, brusio in basso.
            ass_path = Path(temp_dir) / "layered.ass"
            write_ass(document, ass_path)

            self.video_renderer.burn_subtitles(
                video_path=video_path,
                subtitle_path=ass_path,
                output_path=output_path,
            )

            return document
