# Vision

## Problem

One person keeps their photos and videos in pCloud, uploaded automatically from the phone by the pCloud app. They used to look at them in Google Photos, but stopped syncing there when the storage ran out. The pCloud app's own photos mode does not replace it:

- It has no way to find items by person or by place; only scrolling by date or browsing folders.
- It gives no help with clean-up: duplicates, look-alikes and low-quality items stay, so the library only grows.
- It shows no throwbacks, so old items are rarely looked at.

Browsing speed in the pCloud app is not a complaint.

## Who has it

First one user, on their own Android phone. The source is public from the start, so other pCloud users can use the app later; supporting them (store release, onboarding) is not part of the first milestone.

## Goal

On my Android phone I can find any item in my pCloud by time, person or place, clear out duplicates, look-alikes and low-quality items, and get throwbacks shown to me from time to time.

## Boundary

In:

- An Android app that reads the library: the photos and videos in the pCloud folders the user picks.
- The timeline, and finding items by time, person and place.
- Clean-up: suggestions for duplicates, look-alikes and low-quality items; the user confirms, the app trashes. The app never deletes permanently.
- Throwbacks, reaching the user as a notification without the app being open.
- Videos: they play, appear in the timeline and by place, and are found as duplicates.
- Indexing runs on the phone, and the index stays on it.
- The user decisions are also saved in the user's pCloud account, so they survive a new phone, and are tied to items so that they still match after indexing runs again.
- Changes made in pCloud outside the app are followed: an item added, moved, renamed or deleted there is added, kept or dropped in the timeline, search and suggestions.

Out:

- pCloud folders the user did not pick.
- For videos: persons, look-alikes and low-quality judgement.
- The phone's own files: the app touches only what is in pCloud, never the copies on the phone.
- Uploading from the phone: the pCloud app keeps doing that.
- Editing items.
- Sharing and albums.
- A map to browse or pick places from.
- Keeping chosen items in full on the phone for offline use.
- A home-screen widget.
- An iPhone app and a Mac app: both possible later, so the design must not rule them out, but nothing is built or tested for them here. What is saved in pCloud is what such an app shares; it builds its own index.
- The earlier Python tool: it stays as a reference for its duplicate, look-alike and low-quality rules and is neither changed nor shipped.

## Open for design

Settled in [design-decisions.md](design-decisions.md) except for what only a test can show. These tests are the first stories of M1:

- That a delete through pCloud's interface lands in pCloud's trash and can be restored (DD190). pCloud's documentation and rclone's say so; no test was made.
- That an app registered with pCloud can read picked folders anywhere in the account, and what registering requires.
- That pCloud's file links accept partial downloads at any position, and which file types get thumbnails from pCloud (DD130). A file pCloud lists as image or video is an item either way; without a thumbnail it shows a placeholder.
- That indexing can run from Flutter in the background with the screen off (DD060).
- How many items the user's picked folders hold and how many nights the first indexing takes.
- Whether the pCloud app uploads an item again after it was trashed while the phone still holds its copy.

Open until a public release is planned: whether the name "pcloud-gallery" may be kept, since it contains pCloud's trademark and pCloud publishes no rules for such apps.

## Done when

On the user's phone, against the user's library:

- After login and picking folders, the timeline shows every item of the library before indexing has finished.
- Any item opens from the timeline: a photo is shown, a video plays.
- With the connection off, the timeline shows a thumbnail for every indexed item and search answers.
- With the phone on mobile data or not charging, indexing does not run by itself.
- An item uploaded to a picked folder appears in the timeline within a day without the user doing anything.
- Every duplicate that is not part of a declined suggestion appears in a suggestion, and all duplicate suggestions can be accepted with one confirmation.
- A trashed item is in pCloud's trash and gone from its folder; it comes back with "undo" within 10 seconds and from the "Trashed" list as long as pCloud keeps it.
- In a hand-marked folder of about 500 photos, for look-alikes and for low-quality items separately, at least 8 in 10 are suggested and at most 3 in 10 suggestions would trash an item the user wants to keep.
- Every item with a stored GPS position appears under its place.
- For 5 persons the user picks, searching each finds at least 32 of 40 photos collected by hand outside the app's person search.
- An item without a capture date appears in the timeline under the date in its file name, else under pCloud's date for the file.
- A declined suggestion is not shown again, also after a fresh install.
- Picking a person, a place and a time range together shows only items matching all three.
- A photo removed from a person does not return to that person after indexing runs again.
- In each of four consecutive weeks at least one throwback notification arrives, unless no item fits the user's settings, and on no day more than one.
- After a fresh install on a phone with no restored app data, the user decisions are back: the same folders are picked, each named person finds at least 80% of the hand-checked sample, and no declined suggestion is shown.
- The public repository builds an installable Android app from a clean checkout and contains no proprietary library.
