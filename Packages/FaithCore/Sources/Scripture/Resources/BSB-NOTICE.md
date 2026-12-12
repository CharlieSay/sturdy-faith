# Berean Standard Bible: source and licence

## Source

- Downloaded from the official BSB site: https://bereanbible.com/bsb.txt
  (linked from the official downloads page https://berean.bible/downloads.htm,
  "Berean Standard Bible - Text", current 3rd printing).
- Fetched: 2026-12-10.
- SHA-256 of the downloaded file: `2ac3af1de52d4e68261cba91d85c320b7eadc6560e830d99e591767b8ff5ca96`
  (4,331,393 bytes, UTF-8 with BOM, CRLF, one verse per line: `Book C:V<TAB>text`).
- The raw download is kept out of the repo, in `build/bsb-raw/` (gitignored).

## Licence

Confirmed on https://berean.bible/terms.htm on 2026-12-10:

> The Berean Bible and Majority Bible texts are officially dedicated to the public domain as of April 30, 2023.
> All uses are freely permitted.

The dedication links to CC0 1.0 (https://creativecommons.org/publicdomain/zero/1.0/).
The terms page adds a clarification dated 12-1-26 that files downloaded from BereanBible.com
"are dedicated to the public domain" and that this notice replaces any copyright notices on those files.
The downloads page says "All download files are now Public Domain".

Attribution is requested, not required. The app shows it on the reading screen anyway,
using the wording in the header of the downloaded file:

> The Holy Bible, Berean Standard Bible, BSB is produced in cooperation with Bible Hub, Discovery Bible,
> unfoldingWord, Bible Aquifer, OpenBible.com, and the Berean Bible Translation Committee.
> This text of God's Word has been dedicated to the public domain.

The text is not altered beyond whitespace, so the Berean name may be used.

## Bundled format

`BSB/<USFM code>.tsv`, one file per book (66 files, 31,086 verses, about 3.9 MB).
Each line is `<chapter><TAB><verse><TAB><text>`. Loading a chapter reads one book file only.

- Book names in the source map to USFM codes (`Psalm` → `PSA`, `Song of Solomon` → `SNG`, and so on).
- Runs of whitespace inside a verse collapse to one space.
- 16 verses that the BSB omits (empty in the source, e.g. Matthew 17:21, John 5:4, Acts 8:37) are dropped,
  so those chapters skip that verse number, as printed BSBs do.

## Regenerating

```sh
mkdir -p build/bsb-raw
curl -sSL -o build/bsb-raw/bsb.txt https://bereanbible.com/bsb.txt
python3 -I convert_bsb.py build/bsb-raw/bsb.txt Packages/FaithCore/Sources/Scripture/Resources/BSB
```

`convert_bsb.py`, kept here rather than as a file so the Scripture target has no stray sources:

```python
"""Convert bereanbible.com/bsb.txt into one tab-separated file per book.

Usage: python3 -I convert_bsb.py <bsb.txt> <output-dir>
Output lines: <chapter>\t<verse>\t<text>. Empty (omitted) verses are dropped.
"""
import os, re, sys

CODES = {
    "Genesis": "GEN", "Exodus": "EXO", "Leviticus": "LEV", "Numbers": "NUM", "Deuteronomy": "DEU",
    "Joshua": "JOS", "Judges": "JDG", "Ruth": "RUT", "1 Samuel": "1SA", "2 Samuel": "2SA",
    "1 Kings": "1KI", "2 Kings": "2KI", "1 Chronicles": "1CH", "2 Chronicles": "2CH", "Ezra": "EZR",
    "Nehemiah": "NEH", "Esther": "EST", "Job": "JOB", "Psalm": "PSA", "Proverbs": "PRO",
    "Ecclesiastes": "ECC", "Song of Solomon": "SNG", "Isaiah": "ISA", "Jeremiah": "JER",
    "Lamentations": "LAM", "Ezekiel": "EZK", "Daniel": "DAN", "Hosea": "HOS", "Joel": "JOL",
    "Amos": "AMO", "Obadiah": "OBA", "Jonah": "JON", "Micah": "MIC", "Nahum": "NAM",
    "Habakkuk": "HAB", "Zephaniah": "ZEP", "Haggai": "HAG", "Zechariah": "ZEC", "Malachi": "MAL",
    "Matthew": "MAT", "Mark": "MRK", "Luke": "LUK", "John": "JHN", "Acts": "ACT", "Romans": "ROM",
    "1 Corinthians": "1CO", "2 Corinthians": "2CO", "Galatians": "GAL", "Ephesians": "EPH",
    "Philippians": "PHP", "Colossians": "COL", "1 Thessalonians": "1TH", "2 Thessalonians": "2TH",
    "1 Timothy": "1TI", "2 Timothy": "2TI", "Titus": "TIT", "Philemon": "PHM", "Hebrews": "HEB",
    "James": "JAS", "1 Peter": "1PE", "2 Peter": "2PE", "1 John": "1JN", "2 John": "2JN",
    "3 John": "3JN", "Jude": "JUD", "Revelation": "REV",
}
REF = re.compile(r"^(.+) (\d+):(\d+)$")

def main(source, out_dir):
    books = {}
    with open(source, encoding="utf-8-sig") as f:
        for line in f.read().splitlines():
            ref, _, text = line.partition("\t")
            match = REF.match(ref)
            if not match:
                continue  # header lines
            text = " ".join(text.split())
            if not text:
                continue  # verse omitted in the BSB
            code = CODES[match.group(1)]
            books.setdefault(code, []).append(f"{int(match.group(2))}\t{int(match.group(3))}\t{text}")
    if len(books) != 66:
        sys.exit(f"expected 66 books, found {len(books)}")
    os.makedirs(out_dir, exist_ok=True)
    for code, lines in books.items():
        with open(os.path.join(out_dir, f"{code}.tsv"), "w", encoding="utf-8", newline="\n") as f:
            f.write("\n".join(lines) + "\n")

if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
```
