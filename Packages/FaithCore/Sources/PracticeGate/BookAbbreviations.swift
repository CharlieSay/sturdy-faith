/// Common short forms of each book, keyed by USFM code. Numbered books list the
/// abbreviation without its number; the number is matched separately.
/// Prefixes of three or more letters of the book name are matched as well, so
/// "Gen", "Matt" and "Rev" need no entry here.
enum BookAbbreviations {
    static let byCode: [String: [String]] = [
        "GEN": ["gn"], "EXO": ["ex", "exod"], "LEV": ["lv"], "NUM": ["nm", "nb"], "DEU": ["dt", "deut"],
        "JOS": ["jos", "josh"], "JDG": ["jdg", "jdgs", "judg"], "RUT": ["ru", "rth"],
        "1SA": ["sa", "sam", "sm"], "2SA": ["sa", "sam", "sm"], "1KI": ["ki", "kgs", "kin"], "2KI": ["ki", "kgs", "kin"],
        "1CH": ["ch", "chr", "chron"], "2CH": ["ch", "chr", "chron"], "EZR": ["ezr"], "NEH": ["ne"], "EST": ["es", "esth"],
        "JOB": ["jb"], "PSA": ["ps", "psa", "psalm", "pss"], "PRO": ["pr", "prv", "prov"], "ECC": ["ec", "eccl", "qoh"],
        "SNG": ["song", "sos", "songs", "canticles"], "ISA": ["is", "isa"], "JER": ["je", "jr"], "LAM": ["la"],
        "EZK": ["ezk", "eze", "ezek"], "DAN": ["dn", "da"], "HOS": ["ho"], "JOL": ["jl", "joe"], "AMO": ["am"],
        "OBA": ["ob", "obad"], "JON": ["jnh", "jon"], "MIC": ["mi", "mc"], "NAM": ["na", "nah"], "HAB": ["hb", "hab"],
        "ZEP": ["zp", "zeph"], "HAG": ["hg", "hag"], "ZEC": ["zc", "zech"], "MAL": ["ml"],
        "MAT": ["mt"], "MRK": ["mk", "mrk"], "LUK": ["lk"], "JHN": ["jn", "jhn"], "ACT": ["ac"],
        "ROM": ["ro", "rm"], "1CO": ["co", "cor"], "2CO": ["co", "cor"], "GAL": ["ga"], "EPH": ["ep"],
        "PHP": ["php", "phil", "pp"], "COL": ["co"], "1TH": ["th", "thes", "thess"], "2TH": ["th", "thes", "thess"],
        "1TI": ["ti", "tim", "tm"], "2TI": ["ti", "tim", "tm"], "TIT": ["ti"], "PHM": ["phm", "philem", "pm"],
        "HEB": ["he"], "JAS": ["jas", "jm"], "1PE": ["pe", "pet", "pt"], "2PE": ["pe", "pet", "pt"],
        "1JN": ["jn", "jhn", "jo"], "2JN": ["jn", "jhn", "jo"], "3JN": ["jn", "jhn", "jo"], "JUD": ["jud", "jd"],
        "REV": ["rv", "re", "revelations", "apocalypse"],
    ]

    /// Spoken or written forms of a book number, mapped to the digit.
    static let ordinals: [String: String] = [
        "first": "1", "1st": "1", "second": "2", "2nd": "2", "third": "3", "3rd": "3",
        "ii": "2", "iii": "3",
    ]
}
