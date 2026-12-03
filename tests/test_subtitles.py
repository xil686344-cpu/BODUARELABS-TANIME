from tanime.domain import Subtitle, SubtitleDocument
from tanime.subtitles import write_ass, write_srt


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


def test_srt_keeps_overlapping_entries_with_original_times(tmp_path):
    output = tmp_path / "overlap.srt"
    document = SubtitleDocument(
        source_language="ja",
        target_language="it",
        subtitles=(
            Subtitle(
                start=1.0,
                end=4.0,
                original_text="protagonista",
                translated_text="Protagonista.",
                role="main",
            ),
            Subtitle(
                start=1.5,
                end=2.5,
                original_text="brusio",
                translated_text="(Brusio.)",
                role="background",
            ),
        ),
    )

    write_srt(document, output)

    text = output.read_text(encoding="utf-8")
    assert "00:00:01,000 --> 00:00:04,000\nProtagonista." in text
    assert "00:00:01,500 --> 00:00:02,500\n(Brusio.)" in text


def test_ass_places_main_top_and_background_bottom(tmp_path):
    output = tmp_path / "layered.ass"
    document = SubtitleDocument(
        source_language="ja",
        target_language="it",
        subtitles=(
            Subtitle(
                start=1.0,
                end=4.0,
                original_text="protagonista",
                translated_text="Protagonista.",
                role="main",
            ),
            Subtitle(
                start=1.5,
                end=2.5,
                original_text="brusio",
                translated_text="(Brusio.)",
                role="background",
            ),
        ),
    )

    write_ass(document, output)

    text = output.read_text(encoding="utf-8")
    # Stili: TAnimeMain in alto (Alignment 8), TAnimeBg in basso (Alignment 2).
    assert ",8,20,20,30,1" in text
    assert ",2,20,20,30,1" in text
    assert "Dialogue: 1,0:00:01.00,0:00:04.00,TAnimeMain," in text
    assert "Dialogue: 0,0:00:01.50,0:00:02.50,TAnimeBg," in text
