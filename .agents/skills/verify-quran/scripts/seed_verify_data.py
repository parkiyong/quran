#!/usr/bin/env python3
"""Seeds a disposable QURAN_DATA_DIR with a minimal valid Madani Mushaf bundle
(pages 1, 302, 604 PNGs, ayahinfo_1024.db, quran.ar.uthmani.v2.db, and
quran.en.sahih.db) so Windows verification runs deterministically offline."""

from pathlib import Path
import base64
import json
import sqlite3
import sys

# Minimal valid 1x1 cream PNG (68 bytes)
PNG_1X1 = base64.b64decode(
    "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg=="
)


def seed(data_dir: Path) -> None:
    data_dir.mkdir(parents=True, exist_ok=True)

    images_dir = data_dir / "madani" / "width_1024"
    mushaf_db_dir = data_dir / "madani" / "databases"
    dbs_dir = data_dir / "databases"
    images_dir.mkdir(parents=True, exist_ok=True)
    mushaf_db_dir.mkdir(parents=True, exist_ok=True)
    dbs_dir.mkdir(parents=True, exist_ok=True)

    # Madani bundle readiness checks .complete_v8 marker (imageVersion = 8) or all 604 PNGs
    for page in (1, 2, 302, 604):
        (images_dir / f"page{page:03d}.png").write_bytes(PNG_1X1)
    (images_dir / ".complete_v8").write_text("1", encoding="utf-8")

    # 1. ayahinfo_1024.db (must exceed 1024 bytes for hasAyahInfoDatabase)
    ayahinfo_path = mushaf_db_dir / "ayahinfo_1024.db"
    if ayahinfo_path.exists():
        ayahinfo_path.unlink()
    conn = sqlite3.connect(ayahinfo_path)
    conn.execute(
        """
        CREATE TABLE glyphs (
            glyph_id INTEGER PRIMARY KEY,
            page_number INTEGER,
            line_number INTEGER,
            sura_number INTEGER,
            ayah_number INTEGER,
            position INTEGER,
            min_x INTEGER,
            max_x INTEGER,
            min_y INTEGER,
            max_y INTEGER
        )
        """
    )
    rows = [
        (i, 1, i, 1, i, 1, 120, 900, 100 + (i - 1) * 160, 220 + (i - 1) * 160)
        for i in range(1, 8)
    ]
    conn.executemany("INSERT INTO glyphs VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)", rows)
    conn.commit()
    conn.close()

    # 2. quran.ar.uthmani.v2.db
    arabic_db_path = dbs_dir / "quran.ar.uthmani.v2.db"
    if arabic_db_path.exists():
        arabic_db_path.unlink()
    conn = sqlite3.connect(arabic_db_path)
    conn.execute("CREATE TABLE arabic_text (sura INTEGER, ayah INTEGER, text TEXT)")
    conn.executemany(
        "INSERT INTO arabic_text VALUES (?, ?, ?)",
        [
            (1, 1, "بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ"),
            (1, 2, "ٱلْحَمْدُ لِلَّهِ رَبِّ ٱلْعَٰلَمِينَ"),
            (1, 3, "ٱلرَّحْمَٰنِ ٱلرَّحِيمِ"),
            (1, 4, "مَٰلِكِ يَوْمِ ٱلدِّينِ"),
            (1, 5, "إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ"),
            (1, 6, "ٱهْدِنَا ٱلصِّرَٰطَ ٱلْمُسْتَقِيمَ"),
            (1, 7, "صِرَٰطَ ٱلَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ ٱلْمَغْضُوبِ عَلَيْهِمْ وَلَا ٱلضَّآلِّينَ"),
            (2, 255, "ٱللَّهُ لَآ إِلَٰهَ إِلَّا هُوَ ٱلْحَىُّ ٱلْقَيُّومُ"),
        ],
    )
    conn.commit()
    conn.close()

    # 3. quran.en.sahih.db (active English translation for Search & Translation view)
    en_db_path = dbs_dir / "quran.en.sahih.db"
    if en_db_path.exists():
        en_db_path.unlink()
    conn = sqlite3.connect(en_db_path)
    conn.execute("CREATE TABLE verses (sura INTEGER, ayah INTEGER, text TEXT)")
    conn.executemany(
        "INSERT INTO verses VALUES (?, ?, ?)",
        [
            (1, 1, "In the name of Allah, the Entirely Merciful, the Especially Merciful."),
            (1, 2, "All praise is due to Allah, Lord of the worlds."),
            (1, 3, "The Entirely Merciful, the Especially Merciful."),
            (1, 4, "Sovereign of the Day of Recompense."),
            (1, 5, "It is You we worship and You we ask for help."),
            (1, 6, "Guide us to the straight path."),
            (1, 7, "The path of those upon whom You have bestowed favor."),
            (2, 255, "Allah - there is no deity except Him, the Ever-Living, the Sustainer of all existence."),
        ],
    )
    conn.commit()
    conn.close()

    # 4. quran_settings.json (English default, Sahih International active)
    settings = {
        "mushafType": "madani",
        "pageAppearance": "cream",
        "activeTranslationFileNames": ["quran.en.sahih.db"],
        "appLocaleCode": "en",
    }
    (data_dir / "quran_settings.json").write_text(
        json.dumps(settings, indent=2), encoding="utf-8"
    )
    print(f"Seeded verification data dir: {data_dir}")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        print("Usage: seed_verify_data.py <data_dir>", file=sys.stderr)
        sys.exit(2)
    seed(Path(sys.argv[1]))
