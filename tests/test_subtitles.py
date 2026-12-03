from tanime.domain import Subtitle, SubtitleDocument
from tanime.subtitles import write_srt


def test_srt_uses_original_timestamps(tmp_path):
    output = tmp_path / "captions.srt"
    document = SubtitleDocument(
        source_language="ja",
        target_language="it",
        subtitles=(
            Subtitle(
                start=1.25,
                end=3.5,
                original_text="こんにちは",
                translated_text="Ciao.",
            ),
        ),
    )

    write_srt(document, output)

    assert output.read_text(encoding="utf-8") == (
        "1\n"
        "00:00:01,250 --> 00:00:03,500\n"
        "Ciao.\n"
    )
