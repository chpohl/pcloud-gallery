# Research

Outside facts for the design of cumuvue, gathered on 2026-12-03. A claim marked **unconfirmed** rests on one source or on inference. Doc pages without a date count as read on that day.

## Answer

- **The app can be built as scoped.** pCloud's interface offers a login without a secret, folder listings with change tracking, ready-made thumbnails, checksums without download, and a trash that deletes go to. Nothing found blocks the boundary.
- **The problem statement needs a check.** pCloud's own Android app gained a timeline, Memories and a map view in 2026, and its release notes mention "People, Places or Moments". Whether "People" is face grouping is unconfirmed. Duplicate, look-alike and low-quality clean-up is absent from pCloud's app.
- **Nothing existing does this for pCloud without a server.** The closest reusable code is Ente Photos (indexing on the phone, AGPL-3.0), but its storage is its own encrypted backend.
- **Indexing on the phone is feasible but slow and must be resumable.** Android 15 limits long background services to 6 hours per day. Capture date and place are not in pCloud's listing, so they need bytes of each file.
- **F-Droid is reachable** if no Google proprietary library is used; the app would carry the "depends on a non-free network service" flag.

## pCloud's interface

### Trashing

- Deleted files are "moved to the Trash, from which they could be restored or removed"; trash can be listed, restored and cleared ([trash methods](https://docs.pcloud.com/methods/trash/index.html), [trash_list](https://docs.pcloud.com/methods/trash/trash_list.html), [trash_restore](https://docs.pcloud.com/methods/trash/trash_restore.html)). rclone states the same: "Deleted files will be moved to the trash" ([rclone pCloud](https://rclone.org/pcloud/)). Confirmed by two sources; the [deletefile page](https://docs.pcloud.com/methods/file/deletefile.html) itself does not say it, so a hands-on test is still due.
- How long trash keeps a file: see Conflicts.

### Login

- Two flows exist; the token flow needs no secret and is described as suitable for mobile apps ([authorize](https://docs.pcloud.com/methods/oauth_2.0/authorize.html)). The code flow needs a client secret ([oauth2_token](https://docs.pcloud.com/methods/oauth_2.0/oauth2_token.html), unconfirmed). PKCE is not mentioned (unconfirmed absence).
- Access tokens do not expire and there is no refresh token ([OAuth overview](https://docs.pcloud.com/methods/oauth_2.0/index.html), [rclone pCloud](https://rclone.org/pcloud/)).
- The login answer names the region (`locationid`, `hostname`: `api.pcloud.com` for the United States, `eapi.pcloud.com` for Europe); every later call must use that host ([authorize](https://docs.pcloud.com/methods/oauth_2.0/authorize.html), [rclone pCloud](https://rclone.org/pcloud/)).
- The official SDK's Android module brings a login screen; the app registers the redirect `pcloud-oauth://{package}` and enables "Allow implicit grant" ([pcloud-sdk-java](https://github.com/pCloud/pcloud-sdk-java)).
- rclone ships its client id publicly; a 2026 report says that id now fails with "Invalid 'client_id'", so a shared id can go stale and users may need their own ([rclone forum](https://forum.rclone.org/t/pcloud-remote-client-id-seems-invalid-or-expired/54315)).

### Reading

- A folder can be listed recursively; the docs call this "not an expensive operation" even on the root ([listfolder](https://docs.pcloud.com/methods/folder/listfolder.html)).
- The listing gives width, height, a category (image or video) and for videos duration; it gives **no capture date and no GPS** ([metadata](https://docs.pcloud.com/structures/metadata.html), unconfirmed absence). Both must be read from the file.
- Changes since a known point come from `diff`; after 6 months without it a full re-read is needed ([diff](https://docs.pcloud.com/methods/general/diff.html)).
- Thumbnails are made by pCloud at any size from 16 to 2048 × 1024 for files marked `thumb=true` ([getthumblink](https://docs.pcloud.com/methods/thumbnails/getthumblink.html)). Whether HEIC files and videos get one is undocumented.
- Checksums without download: SHA-1 and MD5 on United States servers, SHA-1 and SHA-256 on European ones, one call per file ([checksumfile](https://docs.pcloud.com/methods/file/checksumfile.html), [rclone pCloud](https://rclone.org/pcloud/)). SHA-1 is the one both regions share. The `hash` in listings is proprietary and region-dependent ([SDK issue 46](https://github.com/pCloud/pcloud-sdk-java/issues/46), unconfirmed).
- Video: pCloud offers transcoded streams ([getvideolink](https://docs.pcloud.com/methods/streaming/getvideolink.html), [gethlslink](https://docs.pcloud.com/methods/streaming/gethlslink.html)).

### SDK and limits

- The official Java SDK with its Android module is Apache-2.0, last pushed 2026-06-16, version 1.9.1, 8 open issues, among them timeouts on downloads and a missing batch checksum ([repository](https://github.com/pCloud/pcloud-sdk-java), [open issues](https://api.github.com/repos/pCloud/pcloud-sdk-java/issues?state=open)).
- No official rate limit or download quota was found. One user reports about 100 calls per second ([SDK issue 46](https://github.com/pCloud/pcloud-sdk-java/issues/46), unconfirmed); older reports name transient "no servers available" errors ([rclone forum, 2022](https://forum.rclone.org/t/how-to-handle-pcloud-rate-limit/31279)).
- pCloud Crypto folders are not readable through the interface ([rclone forum](https://forum.rclone.org/t/pcloud-client-crypto-drive/26917), unconfirmed).

## Indexing on the phone

### Persons

- Google's ML Kit finds faces but gives nothing to compare them by ([ML Kit face detection](https://developers.google.com/ml-kit/vision/face-detection/android)), and F-Droid treats it as non-free ([fdroid-metadata issue](https://gitlab.com/guardianproject/fdroid-metadata/-/issues/4), [F-Droid forum](https://forum.f-droid.org/t/ml-kit-for-qr-code-scanning/32971), unconfirmed as policy).
- Openly licensed models exist: the YuNet face finder (MIT, [OpenCV Zoo](https://github.com/opencv/opencv_zoo/tree/main/models/face_detection_yunet)) and the SFace face comparer (Apache-2.0, [OpenCV Zoo](https://github.com/opencv/opencv_zoo/tree/main/models/face_recognition_sface)). Each unconfirmed beyond its repository.
- InsightFace's ready models, which Immich uses on its server, are for non-commercial research only ([README](https://raw.githubusercontent.com/deepinsight/insightface/HEAD/README.md), [model zoo](https://github.com/deepinsight/insightface/blob/e68b8b076fb11e9f75c87244d234385f0f318181/model_zoo/README.md)).
- Ente does all of this on the phone: YOLO5Face, MobileFaceNet, ONNX Runtime, incremental grouping with merge and split by the user ([Ente ML](https://ente.com/ml/), unconfirmed), and ships an F-Droid build ([F-Droid listing](https://f-droid.org/en/packages/io.ente.photos.fdroid/)). MobileFaceNet reaches 99.48% on the LFW benchmark ([paper](https://arxiv.org/pdf/1804.07573)); that measures the comparer, not the grouping.
- Reported weaknesses: grouping on the phone is "a little more hit-and-miss" than Google's; children need manual merging every few months; siblings of the same age get merged ([Android Authority](https://www.androidauthority.com/ente-photos-hands-on-3542198/), [dev.to comparison](https://dev.to/selfhostingsh/immich-vs-google-photos-can-self-hosted-replace-google-9o), [Immich discussion](https://github.com/immich-app/immich/discussions/24119), [Babylist engineering](https://www.babylist.com/engineering/blog/clementine/face-matching)).

### Look-alikes and low-quality items

- A common, confirmed design: a cheap picture fingerprint first (distance up to 8), then a check by a learned comparison ([paper](https://arxiv.org/pdf/2603.25091), [write-up](https://dev.to/wiscale-fr/find-duplicate-photos-on-your-machine-in-03ms-a-two-pass-pipeline-with-hamming-and-clip-2b93)). Which of the two is better alone: see Conflicts.
- Users recommend staged thresholds and trashing only; "largest file wins" as keep rule is criticised; crops are missed; edits get mixed with duplicates ([Immich duplicates](https://docs.immich.app/features/duplicates-utility), [immich-deduper](https://github.com/RazgrizHsu/immich-deduper), [Apple forum](https://discussions-jp-prz.apple.com/thread/256125398)).
- The usual blur measure depends on threshold and content and cannot tell blur from heavy compression ([PyImageSearch](https://pyimagesearch.com/2015/09/07/blur-detection-with-opencv/), [Voxel51](https://voxel51.com/glossary/image-blurriness); both weak sources).

### Places

- Immich turns GPS into the nearest populated place within about 25 km using GeoNames data ([Immich reverse geocoding](https://docs.immich.app/features/reverse-geocoding), unconfirmed). A GeoNames table of places above 1,000 inhabitants is about 12 MB ([offline-geocoder](https://github.com/sunrule/offline-geocoder), unconfirmed); a Java library exists under MIT ([OfflineReverseGeocode](https://jitpack.io/p/Vineeth-Mohan/OfflineReverseGeocode)).

### Android's limits

- From Android 15, background services for data and media work get 6 hours per 24 hours; opening the app resets the timer ([foreground service timeout](https://developer.android.com/develop/background-work/services/fgs/timeout)).
- Android recommends WorkManager, which may stop and retry work, so work must be resumable; Android 16 tightens runtime further ([data transfer options](https://developer.android.com/develop/background-work/background-tasks/data-transfer-options), [Android 16 changes](https://developer.android.com/about/versions/16/behavior-changes-all)).
- Ente indexes only on an unmetered connection, watches temperature and battery, and recommends indexing on a desktop because phones are slower ([Ente ML](https://ente.com/ml/), [Ente troubleshooting](https://help.ente.io/photos/faq/troubleshooting)); users report slow runs and the advice to keep the app open while charging ([GrapheneOS forum](https://discuss.grapheneos.org/d/13253-ente-photos-issues-slow-machine-learning-indexing-and-no-notifications)).
- Notifications need the user's permission from Android 13 ([notification permission](https://developer.android.com/develop/ui/views/notifications/notification-permission)); a weekly schedule needs nothing from Google ([alarms](https://developer.android.com/develop/background-work/services/alarms/schedule)).

### Throwbacks

- Users find frequent notifications annoying and welcome separate switches per kind and hiding of persons or dates ([Google Photos help](https://support.google.com/photos/answer/9454489), [Android Authority](https://www.androidauthority.com/make-google-photos-less-annoying-3724727/)).

## What exists already

- pCloud's own Android app: timeline gallery, Memories (1, 3 or 5 years back), a map view still rolling out, an editor ([Kotaku, 2026-04-03](https://kotaku.com/pcloud-at-68-off-i-tested-its-new-photo-gallery-and-heres-what-i-found-2000683136), unconfirmed). Its 2026 release notes list "People, Places or Moments", search filters, an Explore tab and Memories exclusions, and no duplicate or quality clean-up ([release notes](https://www.pcloud.com/release-notes/android)).
- No third-party app was found that gives pCloud a timeline with person and place search without a server (absence of evidence).
- Generic routes are poor: storage-provider apps over rclone load each photo singly and keep no thumbnails ([rclone forum, 2024](https://forum.rclone.org/t/android-photo-gallery-app-with-rclone-backend/45567), unconfirmed, older than two years).
- Reusable code:
  - Ente Photos: AGPL-3.0, Flutter, active (1.3.69 on 2026-11-11), indexing on the phone, own encrypted storage ([F-Droid listing](https://f-droid.org/en/packages/io.ente.photos.fdroid/), [changelog](https://ente.com/help/photos/changelog)). Whether its storage can be swapped is unverified.
  - Aves: Flutter, local files only, releases up to 2026-07 ([repository](https://github.com/deckerst/aves), unconfirmed).
  - Fossify Gallery: GPL-3.0, local files, last release 2026-02-17 ([Fossify](https://www.fossify.org/apps/gallery/), [F-Droid](https://f-droid.org/packages/org.fossify.gallery)).
  - Immich and Nextcloud Memories need a server ([Memories README](https://raw.githubusercontent.com/pulsejet/memories/master/README.md)).
- Framework for a later Mac app: Compose Multiplatform lists desktop as stable ([Kotlin](https://kotlinlang.org/compose-multiplatform/)); Flutter runs on macOS ([comparison, 2026-06-30](https://devmil.de/2026/06/30/2026-06-30-Desktop-framework-comparison/)). Unconfirmed; no gallery project reported its own experience.

## Open-source release

- Apache-2.0 and MIT parts (the pCloud SDK, AndroidX, ONNX Runtime) may go into a GPL-3 or AGPL-3 app, not the reverse; reusing Ente or Fossify code forces their licence (recalled from the licence texts, unconfirmed).
- F-Droid accepts only free software, bans Google Play Services and Firebase, and builds from source ([inclusion policy](https://f-droid.org/docs/Inclusion_Policy/)). An app that depends on a proprietary network service is flagged `NonFreeNet` ([anti-features](https://f-droid.org/docs/Anti-Features/)). There is no formal rule on bundled models ([F-Droid forum](https://forum.f-droid.org/t/does-f-droid-have-a-formal-policy-on-libre-ai/33279)).
- pCloud publishes no brand rules for apps using its interface; its business agreement forbids using the name or logo without written consent ([business agreement](https://www.pcloud.com/business_agreement), unconfirmed that it applies). Google Play bans implying affiliation ([impersonation policy](https://support.google.com/googleplay/android-developer/answer/9888374)).
- Google's developer verification started 2026-09-30 in four countries outside the EU and is to go global in 2027; hobby distribution to up to 50 devices needs no ID ([developer verification](https://developer.android.com/developer-verification), [open-source registration](https://developer.android.com/developer-verification/guides/open-source-app-registration.md.txt)). F-Droid opposes it ([open letter, 2026-02-24](https://f-droid.org/en/2026/02/24/open-letter-opposing-developer-verification.html)).
- Data handled only on the device need not be declared on Google Play ([data safety](https://support.google.com/googleplay/answer/11416267)); private use falls under the GDPR's household exemption, while the developer's role is unsettled ([Irish regulator](https://dataprotection.ie/en/faqs/general/what-household-exemption), [scholarly post](https://private-law-theory.org/?p=30811)).

### Where a file keeps its date and place

- Android's recorder writes the describing block of an MP4 video at the end of the file for long recordings ([AOSP commit](https://android.googlesource.com/platform/frameworks/base/+/b5e7423%5E%21/), [progressive download](https://en.wikipedia.org/wiki/Progressive_download)), so a video's date and place are not in its first bytes.

## Conflicts

- **Persons in pCloud's app.** The [release notes](https://www.pcloud.com/release-notes/android) list "People"; the [Kotaku review](https://kotaku.com/pcloud-at-68-off-i-tested-its-new-photo-gallery-and-heres-what-i-found-2000683136) of April 2026 says there is no face recognition. The user's own phone settles it.
- **Trash retention.** pCloud's [help page](https://help.pcloud.com/article/file-recovery-and-history) says 30 days free, 60 days paid, 365 with Extended File History; an older [feature page](https://pcloud.com/features/file-management.html) says 15 and 30. The help page is newer.
- **Fingerprint versus learned comparison for look-alikes.** One [evaluation](https://arxiv.org/pdf/2608.18957) puts the fingerprint ahead (F1 0.72 against 0.65); the [imagededup benchmark](https://idealo.github.io/imagededup/user_guide/benchmarks) finds fingerprints weak beyond exact copies. Neither tested bursts.
- **WebDAV with two-factor login.** Reports differ ([Zotero forum](https://forums.zotero.org/discussion/comment/508287), [Cyberduck](https://docs.cyberduck.io/protocols/webdav/pcloud/)); pCloud's own interface avoids the question.

## Gaps

- Speed and accuracy of face grouping on a mid-range phone; no source measured it.
- Whether an app registered with pCloud can reach picked folders anywhere in the account or only a folder of its own, and whether registration needs approval: answered by a test, see DD260 in [design-decisions.md](design-decisions.md#dd260-every-user-registers-their-own-app-with-pcloud).
- Whether file links accept partial downloads, which would let capture date and GPS be read without the whole file.
- Whether HEIC files and videos get thumbnails.
- Any official rate limit or download quota.
- Whether the pCloud app uploads a trashed item again while the phone still holds it.
- F-Droid's treatment of the stock model runtimes and of model licences; whether any pCloud client is listed there.
- pCloud's terms for apps using its interface, and how other third-party apps name themselves.
