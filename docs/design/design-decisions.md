# Design decisions

Facts cited here are in [research.md](research.md).

## DD010 The app is written new, in Flutter

**Decision:** A new app written in Flutter (the Dart language), built for Android first. It speaks pCloud's HTTP interface directly.

**Reason:** The human may move to an iPhone and does not want to rewrite the app then; they also want a Mac app to stay possible. Flutter builds Android, iPhone and Mac apps from one codebase. Ente Photos and Immich, which solve the same problems, are Flutter apps under the licence of DD040, so their code can be borrowed; Ente ships indexing on the phone in Flutter on both Android and iPhone. The human's measures (performance, ease of use, a modern look, ease of extending) are met by those apps.

**Rules out:** Kotlin Multiplatform with Compose Multiplatform. It is the closest alternative and equal on most counts: the pCloud connection is written by hand either way, the model runtime needs bindings either way, and background scheduling and notifications are written per kind of phone either way. It loses on two: no comparable gallery to borrow from, and fewer years in use on iPhone and Mac. Also ruled out: pCloud's official SDK, which does not exist for Flutter, and adapting Ente Photos as a whole, whose storage is its own encrypted backend.

**Accepted limit:** An iPhone lets an app work in the background far less than Android does. On an iPhone, indexing would mostly run while the app is open; that is designed when an iPhone app is planned.

## DD020 The pCloud app is not enough, so everything in the boundary is built

**Decision:** Persons, places and throwbacks stay in the boundary although pCloud's own app gained a timeline, a map view, "Memories" and "People, Places or Moments" in 2026.

**Reason:** The human knows the current pCloud app and confirmed on 2026-12-03 that it still falls short.

**Rules out:** Shrinking the app to clean-up only.

## DD030 Only free-software components

**Decision:** The app contains no proprietary library, in particular none of Google's (Play Services, ML Kit, Firebase).

**Reason:** F-Droid refuses such apps, and removing them later costs a rewrite. Openly licensed models for finding and comparing faces exist, and ML Kit could not group faces into persons anyway.

**Rules out:** ML Kit for faces, Firebase for notifications or crash reports, Google's location services for places.

## DD040 The licence is AGPL-3.0

**Decision:** The repository carries AGPL-3.0 from its first commit.

**Reason:** Chosen by the human. It lets the app borrow code from Ente Photos and Immich, which solve the same problems under the same licence; Apache-2.0 and MIT parts may be included.

**Rules out:** Borrowing from the app into closed-source software. Bundling a model whose licence forbids redistribution or commercial use, such as InsightFace's ready models.

## DD050 Milestones in the order viewer, clean-up, places, persons, throwbacks

**Decision:** After "M1 Viewer" (login, picking folders, timeline) come clean-up, then places, then persons, then throwbacks, one milestone each.

**Reason:** Chosen by the human. Clean-up is the one part pCloud's app lacks entirely and its rules are already tuned in the Python tool. Places need only the GPS position that indexing reads anyway. Persons are the hardest part. Good throwbacks need places and persons.

**Rules out:** Starting persons before clean-up and places are in use.

## DD060 Indexing runs by itself only on Wi-Fi while charging

**Decision:** Indexing starts on its own only when the phone is on an unmetered connection and charging, as a job of the phone's scheduler with exactly those two conditions. Android ends such a run after about 10 minutes unless it shows a permanent notification ([data transfer options](https://developer.android.com/develop/background-work/background-tasks/data-transfer-options)), so indexing works in steps of 20 items, each safe to repeat, and the next run continues after the last finished step. While the app is open, "run now" indexes without pause. The app shows how many items are indexed and whether indexing is running or waiting.

**Reason:** Chosen by the human: no mobile data and no battery drain, at the price of a first run of several nights. Android may stop and retry any scheduled job, and limits long-running background services to 6 hours per day ([research.md](research.md#androids-limits)).

**Rules out:** Indexing over mobile data. One long-running background service.

**To verify as an early story of M1:** that a scheduled run started by Android with the screen off can, from Flutter, load the models and index items. Ente's users report slow background indexing and are advised to keep the app open while charging. If it fails, indexing runs only while the app is open and charging; that changes what the user feels, so the decision then returns to the human.

## DD070 The timeline does not wait for indexing

**Decision:** The timeline shows the library as soon as pCloud's folder listing is read, with thumbnails made by pCloud, ordered by the best date known so far (DD200); an item moves to its place when indexing has read its capture date.

**Reason:** pCloud's listing has no capture date and no place, so those need indexing, which takes nights; the user must be able to look at items on the first day.

**Rules out:** A timeline that is empty or partial until indexing finishes.

## DD080 Only duplicates can be trashed in bulk

**Decision:** All duplicate suggestions can be accepted with one confirmation. Suggestions for look-alikes and low-quality items are confirmed one at a time: one tap accepts, one tap declines, and the next suggestion follows without a further step.

**Reason:** Chosen by the human. A duplicate is byte-identical, so trashing all but one loses nothing; look-alikes and low-quality items are guesses, and a wrong one costs an item the user wanted.

**Rules out:** "Accept all" for look-alikes or low-quality items.

## DD090 Timeline and search work without a connection

**Decision:** The app keeps a thumbnail of 256 pixels for every item of the library on the phone, made during indexing (in M1 fetched from pCloud at that size for photos and videos alike, as DD220 says; from the clean-up milestone on a photo's is cut from the large thumbnail of DD130), and keeps the index. So the timeline and search work offline for every indexed item. Opening an item offline shows a larger version if the item was opened before, else its thumbnail. A larger version is the largest thumbnail pCloud makes of a photo (up to 2048 × 1024, about 300 KB), kept when the photo is opened; no larger version of a video is kept. Larger versions have a storage limit the user can set, 1 GB to begin with; thumbnails are not subject to it. An item indexing has not reached yet gets its thumbnail when first scrolled to; offline it shows a placeholder.

**Reason:** Chosen by the human. A 256-pixel JPEG is about 15 KB, so 50,000 items take about 0.75 GB; the real figure is measured in M1.

**Rules out:** Keeping chosen items in full on the phone. Dropping thumbnails to save storage.

## DD100 Persons can be corrected by merging, removing and reassigning

**Decision:** The user can merge two face groups into one person, remove a photo from a person, and move a face to another person. Every correction is kept and never undone when the app groups faces again.

**Reason:** Chosen by the human. Grouping on a phone splits one person into several groups, children above all, and merges siblings; naming is the user's work and must not be lost.

**Rules out:** The app asking "is this also the same person?" for uncertain faces.

## DD110 At most one throwback notification a day, with controls

**Decision:** The app sends at most one throwback notification per day and at least one per week, unless no item fits the user's settings. A daily job of the phone's scheduler picks it; it needs no connection and may arrive some hours off its usual time. A time-ago throwback uses only items that have a capture date. In settings the user can switch each kind on or off (time ago, place, person), exclude a person or a range of dates, and switch throwbacks off entirely. When notifications are not permitted, throwbacks appear only inside the app.

**Reason:** Chosen by the human. Users of Google Photos complain most about too many notifications and about being reminded of people or days they would rather not see.

**Rules out:** More than one notification a day. Asking for the notification permission again after the user refused it.

## DD120 Search combines persons, places and a time range

**Decision:** The user picks any mix of persons, places and one time range and sees the items that match all of them. Several persons means photos showing all of them together.

**Reason:** Chosen by the human: combining is what makes search feel like Google Photos, and costs little once all three exist.

**Rules out:** A typed search box that interprets free text. A map to pick places from.

## DD130 Indexing reads a large thumbnail and the metadata part of the file, not the whole item

**Decision:** For each item, indexing asks pCloud for its SHA-1 checksum and reads only those parts of the file that hold the capture date and the GPS position: the start of a JPEG, the index of an HEIC file, and for a video the block that describes it, which phones often write at the end. For each photo it also fetches one thumbnail at the largest size pCloud makes (up to 2048 × 1024); faces, look-alike comparison and low-quality judgement work on that thumbnail. For a video it fetches a 256-pixel thumbnail. The whole file is fetched only when the user opens the item.

**Reason:** Tens of gigabytes shrink to a few hundred kilobytes per photo, which decides whether the first run takes nights or weeks under DD060. pCloud computes checksums and thumbnails on its side.

**Rules out:** Comparing duplicates by anything but the checksum.

**To verify as early stories of M1:** that pCloud's file links accept partial downloads at any position, on the user's own photos and videos; which file types get a thumbnail from pCloud. Where partial download fails, the capture date and place cost one full download of that item, and the number of nights is measured again.

**To verify before the clean-up milestone is planned:** on the hand-marked folder of DD210, that low-quality judgement on the thumbnail meets DD210's measure. A blurred photo can look sharp when shrunk; if the measure is missed, sharpness is judged on a full-size cut-out of the photo's centre, fetched for candidates only.

**To verify before the persons milestone is planned:** the smallest face the finder still finds on the thumbnail. If faces of people standing in the background are missed so that DD210's measure for persons fails, photos are fetched at full size for face finding.

## DD140 Duplicates are found by pCloud's SHA-1 checksum

**Decision:** Two items are duplicates when pCloud reports the same SHA-1 checksum and size for both.

**Reason:** SHA-1 is the one checksum both pCloud regions offer, and it needs no download. The checksum in pCloud's folder listing is undocumented and differs by region.

**Rules out:** MD5, which the Python tool used and European accounts do not offer.

## DD150 Faces are found and compared by openly licensed models, run on the phone

**Decision:** One model finds faces and a second turns each face into numbers that can be compared; both run through ONNX Runtime, on Android and on an iPhone alike. The starting point is the YuNet finder and the SFace comparer. Faces are grouped step by step as indexing proceeds, so face groups exist before indexing is complete; the grouping follows Ente Photos' published method and may borrow its code.

**Reason:** YuNet and SFace may be redistributed (MIT, Apache-2.0), which DD030 and DD040 require. Ente Photos ships the same kind of pipeline in a Flutter app on phones.

**Rules out:** ML Kit, InsightFace's ready models.

**To verify before the persons milestone is planned:** speed per photo and grouping quality on the user's phone and library; no source measured either. If quality is too low, the models Ente uses (YOLO5Face, MobileFaceNet) are the alternative, once their licences are checked.

## DD160 Look-alikes pass two checks

**Decision:** Two photos are look-alikes when the 64-bit perceptual fingerprint of their thumbnails differs in at most 6 bits and they have the same proportions and a similar number of pixels. These are the Python tool's values and are tuned against DD210's measure. The suggestion keeps the photo with more pixels, then the sharper one, as the Python tool does; it never keeps by file size alone.

**Reason:** Research found the fingerprint good for resized copies and bursts when a second check follows; users of other tools criticise "largest file wins".

**Rules out:** Look-alikes across photos and videos. A learned comparison model in the first version.

## DD170 Places come from a table of towns inside the app

**Decision:** The app carries the GeoNames table of places with more than 1,000 inhabitants (about 12 MB) and gives each item with a GPS position the nearest town within 25 km, with its region and country.

**Reason:** Works offline and without any proprietary service (DD030); Immich does the same.

**Rules out:** Street-level place names. Asking an online service where a photo was taken, which would also send the user's whereabouts out.

## DD180 User decisions are saved as one file in a folder of the app in pCloud

**Decision:** The user decisions are written to one file in a folder named after the app in the user's pCloud account, after every change, and read at first start. What a decision refers to is stored so that it survives a move or rename in pCloud:

- A picked folder by pCloud's folder number.
- A face by the SHA-1 checksum of its photo and its position, stored as fractions of the photo's width and height; the same file content always shows the same faces, wherever its copies lie. A face found anew is the saved one when the two boxes share at least half of their combined area.
- An item in a suggestion by pCloud's file number together with its checksum, because duplicates share a checksum and only the file number tells the copies apart.
- A declined suggestion as the set of its items. Items that were declined together are never suggested together again. An item that joins later (a new copy, a new look-alike) forms a new suggestion with the item to keep.

A photo edited outside the app has a new checksum and counts as a new item: its faces are found anew and its corrections are lost.

**Reason:** The file is small and readable by an app on another phone or a Mac. It holds names and face positions but no pictures, in the same account that holds the photos themselves.

**Rules out:** Saving the index or thumbnails in pCloud. Two phones editing at the same moment: the later write wins.

## DD190 The app only ever trashes, and checks first

**Decision:** Before trashing, the app checks that the item's checksum still is what the suggestion was built on, and for a duplicate that at least one other copy still exists. It uses pCloud's delete call, which moves the file to pCloud's trash. After a trashing a message offers "undo" for 10 seconds, and clean-up holds a "Trashed" list of what the app trashed, from which the user restores any item as long as pCloud still keeps it.

**Reason:** The library is the user's only copy. The Python tool made the same check before moving a file. The two ways to restore were chosen by the human.

**Rules out:** Emptying pCloud's trash from the app. Trashing while offline.

**To verify as an early story of M1:** by a test on a throwaway file, that a delete through pCloud's interface lands in trash and can be restored. If not, the Trash decision returns to the human.

## DD200 The date of an item comes from the best source it has

**Decision:** The date an item is ordered and searched by is the first of: its capture date; a date in its file name (as phones and messengers write it); the earlier of the two dates pCloud holds for the file (created, modified). A date in a file name is either written out, as in `IMG_20240131_101530.jpg`, or a count of milliseconds since 1970 that falls between the year 2000 and today, as in `FB_IMG_1700000000000.jpg`. Capture dates and dates from file names are taken as written, without converting between time zones; pCloud's dates and millisecond counts are moments in time and are read in the phone's time zone, so that all items can be put in one order. An item without a capture date is marked as such in the index and is left out of time-ago throwbacks.

**Reason:** Screenshots and items received by messenger have no capture date, and pCloud's date for a file is often the upload time; the Python tool found a capture date in 3,851 of 9,534 files of one folder.

**Rules out:** Guessing a date from neighbouring items. Converting times to the phone's time zone.

## DD210 The measures for what the app finds

**Decision:** The milestones are checked against the user's own library by hand:

- **Places:** every item with a stored GPS position appears under its place.
- **Persons:** the user picks 5 persons they named; for each, the user collects 40 photos showing that person by going through the timeline or the folders, not through the app's person search, spread over at least 3 years where the library allows. After the user has merged face groups, searching the person finds at least 80% of them (32 of 40).
- **Look-alikes and low-quality items:** in one folder of about 500 photos the user marks by hand which are look-alikes of each other and which are low quality. Counted for each of the two kinds separately, the app suggests at least 8 in 10 of what the user marked, and at most 3 in 10 of its suggestions are wrong. A suggestion is wrong when the user would keep any item it would trash.

**Reason:** The numbers were chosen by the human: for persons the realistic bar for grouping on a phone; for clean-up "find most", accepting more declining.

**Rules out:** Judging the result on public test sets instead of the user's library.

## DD220 Each milestone adds its own part of indexing

**Decision:** Indexing is made of parts, and the index records for every item which parts are done, failed or not possible. M1 Viewer has the parts checksum, capture date with GPS position, and the 256-pixel thumbnail, which M1 fetches from pCloud at that size for photos and videos alike. The large thumbnail of DD130 and what is computed from it (the perceptual fingerprint and the sharpness and compression figures, faces) come with the clean-up and persons milestones, and the nearest town with the places milestone. When a milestone adds a part, indexing goes over all items again for that part alone, under the conditions of DD060.

**Reason:** Chosen by the human on 2026-12-03. The rules of the later parts are tested on the user's library before their milestones are planned (DD130, DD150), so building them in M1 would build on untested rules, and M1 would hold the hardest part of the app before a timeline is usable.

**Rules out:** One indexing pass that computes everything in M1. Keeping the large thumbnails on the phone between milestones, which would take 10 GB or more for 50,000 photos.

**Accepted limit:** Each later milestone starts with a further run of some nights before its results are complete.

## DD230 The app is named cumuvue

**Decision:** The app's name is "cumuvue", everywhere the app names itself: the name shown to the user, the names in the code, the Android application id `io.github.chpohl.cumuvue`, the return addresses registered with pCloud for the login (DD260), and later the app's folder in the user's pCloud account (DD180). The test build (DD250) carries the application id `io.github.chpohl.cumuvue.test`. The lowest Android version the app supports is Android 10 (API level 29). "pCloud" appears only where pCloud itself is meant, such as the package `core/pcloud`. The repository keeps the name `pcloud-gallery` until the human renames it.

**Reason:** Chosen by the human on 2026-12-06. A name containing pCloud's trademark might have to change before a public release; a changed application id would strand installed apps, and a changed folder would strand saved user decisions. A web search on that day found no app, product or trademark named "cumuvue"; the trademark registers of the EU and the US were not queried, which is due before a public release. Android 10 was chosen over older versions to spare later stories special cases.

**Rules out:** "pcloud" in any name of the app or in any identifier an installed app or a saved file depends on.

## DD240 The app speaks English and is ready for more languages

**Decision:** Every text the app shows comes from one file per language. M1 writes English only.

**Reason:** Chosen by the human on 2026-12-03. In a public repository another language is then a translation and not a code change.

**Rules out:** Texts written into the screens' code.

**Accepted limit:** The name under the app's icon is a proper name and is not translated. Android cannot read it from the language files, so it stands in the app's Android configuration as well. Accepted by the human on 2026-12-07.

## DD250 The app is built in a container, as a release build and a test build

**Decision:** `tool/Dockerfile` describes the build environment and pins the versions of Flutter, Java and the Android tools; `tool/build` builds the app inside it, and automatic runs on pull requests build and check in the same environment. There are two builds of the same code: the release build, and the test build, which may hold extra parts for testing and installs beside the release build under its own application id (DD230). Code that only the test build needs is plain Dart reached only from the test build's start file, `app/lib/main_qa.dart`. `tool/check-release-build` fails when the release build's app file holds anything listed in `tool/test-only-markers.txt`; whoever adds a test-only part adds its marker there. Whether the app installs and starts is tried on an emulated phone and not by hand: an automatic run on GitHub builds both builds from a clean checkout and runs `tool/emulator-test` on an emulated Android 10 phone; the emulated phone runs on GitHub's machine itself, outside the container.

**Reason:** Chosen by the human on 2026-12-06: a maintainer needs only Docker, and every machine builds with the same tools. The human installs the app on their own phone only once it is worth using, and an emulated phone needs hardware virtualisation, which a container on the maintainer's Mac does not get and GitHub's machines have. Flutter adds the native code of every plugin to every build of an app, so a plugin cannot be kept out of the release build; plain Dart that the release build's start file never reaches is left out by the compiler.

**Rules out:** A plugin or native library used only by the test build, without a new decision. A build that depends on tools installed on the maintainer's machine.

**Accepted limit:** Both builds are signed with the key Android's build tools create once per machine, which `tool/in-container` keeps in a Docker volume, so an app built on one machine does not install over one built on another. A shared release key is decided when a public release is planned.

## DD260 Every user registers their own app with pCloud

**Decision:** The repository and every build hold no client id. Whoever uses the app registers an app of their own in [pCloud's app console](https://docs.pcloud.com/my_apps/) and enters its client id in the app at login; the app keeps it on the phone. Such a registration holds:

- access to all folders, with write access, which trashing (DD190) and saving the user decisions (DD180) need;
- "Allow implicit grant" switched on, which is the login without a secret;
- the return addresses `io.github.chpohl.cumuvue:/login` for the release build and `io.github.chpohl.cumuvue.test:/login` for the test build, each the build's application id (DD230) as the address's scheme, and `http://localhost/cumuvue` for a maintainer who logs in from a browser on a computer to get a token by hand.

The name of a registration is of no consequence to the app and can be changed later.

**Reason:** Chosen by the human on 2026-12-11. rclone's shared client id stopped working in 2026 ([research.md](research.md#login)); with one registration per user nobody can switch the app off for everyone, and nothing in a public repository can be misused under the maintainer's name.

What registering took, found by the maintainer between 2026-12-12 and 2026-12-17:

- The form for a new app asks for a name, a publisher, a description, the access (a specific folder or all folders, and whether to write), and optionally an icon or a website.
- The access of an existing registration cannot be changed. The maintainer's earlier registration was limited to a specific folder, so it could not be taken over and a new one was made.
- A new registration is approved by pCloud before it can be used; for the maintainer's that took 1 to 2 days.
- The console accepted all three return addresses. The login from a browser used the third; the two of the app are first used by the login inside the app. A login that names a return address the registration does not hold is refused with "This 'redirect_uri' is not autorized."
- The name can still be edited after the approval.
- With a token from this registration's login without a secret, `packages/core/pcloud/tool/list_folder.dart` listed the account's top folder (14 folders and 1 file, which the maintainer recognised as the account's own top level) and, with everything below it, a folder the maintainer picked and the app did not create (2,155 files). So the login reaches the folders of the account and not a folder of the app's own; with access to all folders, nothing found limits which.
- pCloud accepts the token in the header `Authorization: Bearer`, which the [overview of the login](https://docs.pcloud.com/methods/oauth_2.0/index.html) documents and the pages of the single calls do not; the run above used it.

**Rules out:** A client id in the repository, in a build variable or in an app file handed out. A registration limited to a folder of the app's own.

**Accepted limit:** A new user spends some minutes in pCloud's app console and then waits for pCloud's approval before the first login.
