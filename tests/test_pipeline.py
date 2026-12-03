"""Test della pipeline con adapter finti: i tempi devono restare quelli originali."""

from pathlib import Path

import pytest

from tanime.domain import ProjectOptions, SpeechSegment, Transcript
from tanime.pipeline import TranslationPipeline


class FakeExtractor:
    def __init__(self):
        self.calls = []

    def extract(self, video_path, audio_path):
        self.calls.append((Path(video_path), Path(audio_path)))
        Path(audio_path).write_bytes(b"fake-wav")


class FakeRecognizer:
    def __init__(self, transcript):
        self.transcript = transcript
        self.hints = []

    def transcribe(self, audio_path, language_hint=None):
        self.hints.append(language_hint)
        return self.transcript


class FakeTranslator:
    def __init__(self):
        self.calls = []

    def translate(self, text, source_language, target_language):
        self.calls.append((text, source_language, target_language))
        return f"[{target_language}] {text}"


class FakeRenderer:
    def __init__(self):
        self.calls = []

    def burn_subtitles(self, video_path, subtitle_path, output_path):
        self.calls.append(
            {
                "video_path": Path(video_path),
                "subtitle_path": Path(subtitle_path),
                "output_path": Path(output_path),
            }
        )
        Path(output_path).write_bytes(b"fake-video")


def make_options(tmp_path, **overrides):
    video = tmp_path / "ep01.mp4"
    video.write_bytes(b"fake-video-in")
    kwargs = {
        "input_video": str(video),
        "output_video": str(tmp_path / "ep01-sub.mp4"),
        "target_language": "it",
    }
    kwargs.update(overrides)
    return ProjectOptions(**kwargs)


def build(transcript):
    extractor = FakeExtractor()
    recognizer = FakeRecognizer(transcript)
    translator = FakeTranslator()
    renderer = FakeRenderer()
    pipeline = TranslationPipeline(extractor, recognizer, translator, renderer)
    return pipeline, extractor, recognizer, translator, renderer


def test_run_preserves_original_timestamps(tmp_path):
    transcript = Transcript(
        detected_language="ja",
        segments=(
            SpeechSegment(start=1.25, end=3.5, text="こんにちは"),
            SpeechSegment(start=4.0, end=6.0, text="元気？"),
        ),
    )
    pipeline, extractor, recognizer, translator, renderer = build(transcript)

    options = make_options(tmp_path)
    document = pipeline.run(options)

    assert document.source_language == "ja"
    assert document.target_language == "it"
    assert [(s.start, s.end) for s in document.subtitles] == [(1.25, 3.5), (4.0, 6.0)]
    assert [s.original_text for s in document.subtitles] == ["こんにちは", "元気？"]
    assert [c[1:] for c in translator.calls] == [("ja", "it"), ("ja", "it")]
    assert recognizer.hints == [None]  # rilevamento automatico
    assert Path(options.output_video).is_file()
    assert renderer.calls[0]["video_path"] == Path(options.input_video)


def test_run_passes_manual_language_hint(tmp_path):
    transcript = Transcript(
        detected_language="ja",
        segments=(SpeechSegment(start=0.0, end=1.0, text="はい"),),
    )
    pipeline, _, recognizer, _, _ = build(transcript)

    pipeline.run(make_options(tmp_path, source_language="ja"))

    assert recognizer.hints == ["ja"]


def test_run_skips_invalid_segments(tmp_path):
    transcript = Transcript(
        detected_language="ja",
        segments=(
            SpeechSegment(start=2.0, end=2.0, text="vuoto"),
            SpeechSegment(start=5.0, end=3.0, text="invertito"),
            SpeechSegment(start=1.0, end=2.0, text="ok"),
        ),
    )
    pipeline, _, _, translator, _ = build(transcript)

    document = pipeline.run(make_options(tmp_path))

    assert [(s.start, s.end) for s in document.subtitles] == [(1.0, 2.0)]
    assert [c[0] for c in translator.calls] == ["ok"]


def test_run_missing_video_raises(tmp_path):    pipeline, _, _, _, _ = build(
        Transcript(detected_language="ja", segments=())
    )

    with pytest.raises(FileNotFoundError):
        pipeline.run(make_options(tmp_path, input_video=str(tmp_path / "manca.mp4")))


def test_run_same_language_raises(tmp_path):
    pipeline, _, _, _, _ = build(
        Transcript(detected_language="it", segments=())
    )

    with pytest.raises(ValueError):
        pipeline.run(
            make_options(tmp_path, source_language="it", target_language="it")
        )


def test_run_overlap_assigns_main_and_background(tmp_path):
    transcript = Transcript(
        detected_language="ja",
        segments=(
            SpeechSegment(start=1.0, end=4.0, text="protagonista parla"),
            SpeechSegment(start=1.5, end=2.5, text="brusio di fondo"),
        ),
    )
    pipeline, _, _, _, renderer = build(transcript)

    document = pipeline.run(make_options(tmp_path))

    roles = {s.original_text: s.role for s in document.subtitles}
    assert roles == {
        "protagonista parla": "main",
        "brusio di fondo": "background",
    }
    # I tempi originali non si toccano, anche sovrapposti.
    times = {s.original_text: (s.start, s.end) for s in document.subtitles}
    assert times == {
        "protagonista parla": (1.0, 4.0),
        "brusio di fondo": (1.5, 2.5),
    }
    # Il burn-in usa l'ASS stratificato, non l'SRT piatto.
    assert renderer.calls[0]["subtitle_path"].name == "layered.ass"


def test_run_without_overlap_everything_is_main(tmp_path):
    transcript = Transcript(
        detected_language="ja",
        segments=(
            SpeechSegment(start=1.0, end=2.0, text="prima"),
            SpeechSegment(start=2.0, end=3.0, text="dopo"),
        ),
    )
    pipeline, _, _, _, _ = build(transcript)

    document = pipeline.run(make_options(tmp_path))

    assert [s.role for s in document.subtitles] == ["main", "main"]
