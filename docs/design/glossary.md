# Glossary

The domain terms of cumuvue, chosen by the human. A word under **Avoid** never names this thing.

## Library
Everything the app shows: all photos and videos in the pCloud folders the user picked, including their subfolders, now and later, taken together. The user can change the picked folders at any time; an item that leaves the library leaves the timeline, search and suggestions.
- Avoid: archive, collection, catalog

## Item
One single entry of the library. An item is either a photo (a still image) or a video.
- Avoid: image, picture, media; photo (for an entry that may be a video)
- Code: `images` (the Python tool's table)

## Throwback
One or more items the app shows on its own, without a search, because something ties them together, as in Google Photos: taken a certain time ago (for example on this date in an earlier year), taken at one place, or showing one person. It reaches the user as a notification.
- Avoid: memory, flashback

## Clean-up
Finding duplicates, look-alikes and low-quality items and trashing the ones the user confirms.
- Avoid: maintenance, review, tidy

## Indexing
The work the app does once per item in the background, to learn when and where it was taken, who is in it, and whether it is a duplicate, a look-alike or a low-quality item.
- Avoid: analysis, scan
- Code: `scan`, `analyze` (the Python tool's commands)

## Index
What indexing produces and the app keeps on the phone: for every item its capture date, its place, its persons and what clean-up needs to compare and judge it, without the item's full content.
- Avoid: catalog, metadata store
- Code: `catalog.sqlite3` (the Python tool's file)

## Suggestion
One thing clean-up puts in front of the user to decide on: a set of items that are duplicates or look-alikes of each other, or a single low-quality item, each saying which items the app would keep and which it would trash. The user accepts it, changes which items to keep, or declines it; a declined suggestion is not shown again.
- Avoid: review group, candidate group, case
- Code: `review_groups` (the Python tool's table)

## Trash
What happens to an item the user confirms in clean-up: it is deleted through pCloud, lands in pCloud's trash and can be restored from there while pCloud keeps it. The app never deletes permanently.
- Avoid: remove, delete, quarantine
- Code: `delete` (the Python tool's decision), `quarantine` (its move)

## Duplicate
An item whose file is byte-for-byte identical to another item's file.
- Avoid: exact duplicate; duplicate (for items that merely look alike)
- Code: `exact_duplicate` (the Python tool's group type)

## Look-alike
An item that looks like another without being identical to it, such as one shot of a burst or a resized copy. Less certain than a duplicate.
- Avoid: similar duplicate, near-duplicate
- Code: `similar_duplicate` (the Python tool's group type)

## Low-quality item
An item clean-up suggests trashing on its own merits, not because a twin exists: blurry, tiny, heavily compressed or a leftover thumbnail file (a tiny copy some other program once saved as a file of its own).
- Avoid: bad shot, junk
- Code: `low_quality` (the Python tool's group type)

## Person
Someone the user has named, shown in the photos their face was found in. A face group becomes a person when the user names it.
- Avoid: people, face (for the named someone)

## Place
Where an item was taken, from the GPS position stored in it. An item without a stored GPS position has no place.
- Avoid: location

## Timeline
The app's main screen: all items of the library ordered by when they were taken, newest first.
- Avoid: stream, grid, view ordered by time

## User
The person who uses the app with their own pCloud account; exactly one per installation.
- Avoid: owner, account holder

## Maintainer
Someone who builds the app and looks after its repository. The one who can tell whether a build, a check or a test of an assumption is done; never a role inside the app.
- Avoid: developer, contributor (for this meaning)

## Thumbnail
The small version of an item that the timeline and search show and that the app keeps on the phone so both work offline.
- Avoid: preview, tile, small picture; thumbnail (for a leftover thumbnail file in the library)

## Face group
A set of faces the app thinks belong to the same human, before the user has named it. Named, it is a person.
- Avoid: group of faces, cluster, unnamed person

## User decisions
What the user enters and the app cannot work out again: which folders are picked, the persons with their faces and corrections, and the declined suggestions. Saved on the phone and in the user's pCloud account.
- Avoid: saved user input, user data, profile

## Capture date
The moment an item was photographed or filmed, as the camera stored it inside the file. The timeline orders by it. It is not the date pCloud holds for the file, which is often the upload time.
- Avoid: date taken, shot date
- Code: `exif_capture_ts` (the Python tool's column)

## Release build
The build of the app that users get.
- Avoid: production build
- Code: `prod` (the Android flavor)

## Test build
A build of the same code that may hold extra parts for testing and installs on a phone beside the release build (DD250).
- Avoid: debug build, dev build
- Code: `qa` (the Android flavor), `main_qa.dart` (its start file)
