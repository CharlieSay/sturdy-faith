# TheosU integration research (public pages only, 2026-12-10)

Method: public pages only, no login, no authenticated endpoints, no content scraping. Marketing site fetched once each; no lesson content read.

## Summary
- my.theosu.ca runs on **Uscreen** (VERIFIED: response headers on https://my.theosu.ca/ carry a CSP frame-ancestors for uscreen.io / uscreen.tv and load assets from assets-gke.uscreencdn.com; Android package is tv.uscreen.theosu). The marketing site www.theosu.ca is Webflow (cdn.prod.website-files.com).
- There is **no student-facing API**, no member progress export and no ICS/calendar feed that I could verify. Uscreen's API is a Publisher (admin) API, Plus plan, key issued by Uscreen.
- There **is** an official native iOS app ("TheosU", TheosU, LLC, v3.37.0, iOS 16+), so lessons are watched there or on the web.
- Terms ban scraping, automated access, downloading outside official features, and using content with AI tools. A personal app storing only your own notes and links appears compatible, provided it never touches TheosU content or logs in on your behalf.
- Best path: manual workflow with Universal Links to lesson URLs, plus Uscreen's own notes/calendar features.

## Integration options
| Option | Available to subscriber? | Evidence |
|---|---|---|
| Student/member API | No (none found) | Only Publisher API documented, Plus-plan store key, server-side; no viewer API mentioned. https://help.uscreen.tv/developers/authentication.md . UNKNOWN: whether private member endpoints exist (and using them would breach terms 7.2(j)/9.3(d) anyway) |
| Progress export | No (none found) | Watch History member view: last 12 months, no export, cannot clear. https://help.uscreen.tv/en/articles/13545535-watch-history-member-view.md . Exports (user reports) are admin-side: https://help.uscreen.tv/en/articles/4316072-export-user-reports.md |
| In-platform progress | Yes, manual | Mark as Watched, Continue Watching, Watch History, calendar completion ticks (mobile app auto-marks) https://help.uscreen.tv/en/articles/7004269-calendar-complete-guide.md |
| In-platform private notes | Conditional | Video Notes: Plus plan, admin must enable, app 3.20.1+, no export. https://help.uscreen.tv/en/articles/9739798-private-video-notes.md . UNKNOWN: whether TheosU has enabled it |
| Native iOS app | Yes | https://apps.apple.com/us/app/theosu/id1483942514 (free + subscription IAP, iOS 16+, tvOS too). Also Android, Fire, Roku, Apple TV, Android TV per https://www.theosu.ca/ |
| Offline download | Possible, in-app only | Site says offline viewing on iOS/Android (https://www.theosu.ca/). Uscreen: https://help.uscreen.tv/en/articles/4315947-enable-download-for-offline-viewing.md . App Store page does not list it and one review says it is missing; UNKNOWN for TheosU |
| Deep links to course/lesson | Yes (ordinary URLs) | Uscreen universal links use the normal storefront URLs; open the app if installed, else browser. Covers videos, collections, categories. No deep link for Calendar. https://help.uscreen.tv/en/articles/6558937-mobile-deep-links-support.md . Course page pattern: https://my.theosu.ca/programs/books-of-the-bible (VERIFIED as the "Sign In to Watch" target, https://www.theosu.ca/course/books-of-the-bible). Per-lesson URL pattern: UNKNOWN (needs login to see) |
| Calendar / reminders | Partly, in-platform only | Members can schedule a video/collection to dates (2/3/5 days a week), push reminders in mobile app; no ICS/Google/iCal export mentioned (article silent). https://help.uscreen.tv/en/articles/7004269-calendar-complete-guide.md |
| Webhooks / Zapier | No (admin tools) | https://help.uscreen.tv/en/articles/4316239-zapier-integration.md , https://help.uscreen.tv/developers/webhooks.md |
| Own app: reminders via iOS Calendar/Notifications | Yes, independent of TheosU | Your own app/EventKit; no TheosU data needed |

## Course list (public, https://www.theosu.ca/courses, about 100 titles; titles only)
Books of the Bible: VERIFIED, 62 lessons, about 10 hours total (so roughly 10 min/lesson, my arithmetic, not stated), instructor Gabriel Finochio, split Old/New Testament, one lesson per book (some combined e.g. 1-2 Samuel, Ezra & Nehemiah); numbering has gaps and a duplicate "15". Source https://www.theosu.ca/course/books-of-the-bible . Lesson length per lesson: UNKNOWN.

Sets you asked about (grouping is mine from titles):
- Eschatology: Eschatology; New Testament Eschatology; The Rapture; The Antichrist; Mark of the Beast; Apocalyptic Christmas; Revelation
- Systematic theology: Systematic Theology; Soteriology; Order Salutis; Doctrine of Kenosis; Ecclesiology; Calvinism; Covenants
- Hermeneutics: How To Read The Bible I; How To Read the Bible II; Narrative Hermeneutics; Greek Hermeneutics
- Pentecostal/charismatic: Spiritual Gifts; Spiritual Gifts II; Speaking In Tongues; Cessationism; Revival; Healing; Generational Curses; School of the Prophets 101 / II; Prophetic Women

Full title list: A Guide to Biblical Giving, Abortion, Against Empathy, Acts, Alcohol, Apocalyptic Christmas, Battle for the Bible, Biblical Justice, Books of the Bible, Calvinism, Catechism I-III, Cessationism, Christian Nationalism, Christian Persecution, Christianity & Politics, Church History I-II, Church Hurt, Church Planting, Colossians, Covenants, Critical Theory I-II, Cultivating Your Calling, Decoding Deconstruction, Defense Against the Dark Arts I-II, Dietrich Bonhoeffer, Divorce & Remarriage, Does God Have A Wife?, Doctrine of Kenosis, Ecclesiology, Enoch & Alien Conspiracies, Ephesians, Eschatology, Faith, Feminism, Foundations, G. K. Chesterton, Generational Curses, Genesis, Good Team / Bad Team, Greek Hermeneutics, Healing, Hebrews, Hell, Heresies, Homosexuality, How To Be A Modern Monk, How To Read The Bible I-II, Introduction To Philosophy, James, Jordan Peterson and The Bible, John, Joshua, Leadership, Leadership Epistles I, Leviticus, Major Prophets, Mark of the Beast, Mental Health & Ministry, Minor Prophets, New Testament Eschatology, Narrative Hermeneutics, Old Testament History, Order Salutis, Pauline Epistles, Pentateuch, Petrine Literature & Jude, Prayer, Prophetic Women, Psalms, Purity Culture, Race & Culture, Revelation, Revival, Romans, School of the Prophets 101 / II, Soteriology, Socialism, Speaking In Tongues, Spiritual Gifts I-II, Suffering, Suicide, Synoptic Gospels, Systematic Theology, The Antichrist, The Church & Western Civilization, The Creationism Debates, The Crusades, The Rapture, Town Hall, Transgenderism, Western Civilization I-II, Wisdom Literature, Women in Ministry, Woke Theology, Worship I-III, WTF Podcast; also C.S. Lewis, Abortion etc. on the homepage.
Note: the fetch tool summarised the page, so the list may be incomplete or slightly off; confirm in-app. Lesson counts for other courses: UNKNOWN. Catalogue sections: Capstone, Trending, Newly Added, Where to Start, Hot Topics, OT, NT, History, Theology Concepts.

## Terms summary (https://my.theosu.ca/terms, section numbers as reported by the fetch tool; re-check wording yourself)
- Personal use: limited, non-exclusive, non-transferable, revocable licence to stream for personal, non-commercial, educational and devotional use while subscribed (9.2).
- Downloading/recording: no downloading, screen-recording, capturing, copying or storing unless via a feature TheosU provides (9.3a).
- Scraping/automation: no crawling, scraping, indexing or extracting by automated means (9.3d); no bots, spiders, headless browsers against the Platform (7.2j).
- Sharing: no republishing, public display or group/church/classroom showing unless a group plan allows (9.3b); no sharing logins (4.3); no building libraries or derivative collections (9.3c).
- AI: no using Content to train, fine-tune, evaluate or develop AI/ML models or datasets, or make derivative works (7.2k, 9.3e). TheosU says it will not train on User Content (8.4).
- For a personal notes-and-links app: storing your own written notes and plain URLs is very likely fine; it does not copy Content. Risk points: transcripts, screenshots, summaries derived from lessons fed to an AI tool, auto-sync by logging in, scraping progress, or a saved "library" of lesson material. Your own paraphrased notes typed by you sit in a grey area only if shared or fed to AI training; keep them private. Not legal advice; ask TheosU support if unsure.

## Recommended honest manual workflow
1. Watch in the official TheosU iOS app (or my.theosu.ca in Safari). Use its Continue Watching / Mark as Watched / calendar scheduling as the source of truth for progress.
2. In your app, store per course: title, course URL (e.g. https://my.theosu.ca/programs/books-of-the-bible), lesson number typed by you, status, date, and your own notes. Paste lesson URLs by hand from Share/Copy Link; tapping them should open the TheosU app via universal link (if not, Safari).
3. Seed your tracker with the public course titles and the Books of the Bible count (62) as a checklist; user ticks lessons manually.
4. Reminders from your own app via iOS notifications/EventKit, not via TheosU.
5. Do not log in programmatically, read cookies/tokens, scrape the catalogue behind login, or pipe lesson audio/transcripts to AI tools.
6. Optional: email TheosU support to ask for an export or Video Notes, and ask whether personal tracking tools are acceptable.

## Unknowns
- Per-lesson URL format and whether lesson links open the app (needs login; not checked).
- Whether TheosU has Video Notes, offline downloads and Watch History enabled in the iOS app (Plus-plan/admin toggles).
- Whether any ICS/calendar-feed or data export exists for members (none found in help docs).
- Lesson lengths for Books of the Bible and lesson counts for other courses.
- Whether my.theosu.ca/sitemap.xml lists public course URLs (robots.txt points to it; I did not crawl it).
- Exact accuracy of term section numbers (summarised by a fetch tool).
- Pricing varies in sources ($13.33/mo annual, $15.99/mo monthly on the marketing site; $13.99 and $15.99 variants on App Store).
