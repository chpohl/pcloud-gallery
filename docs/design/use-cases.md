# Use cases

One actor: the user. Each use case names the milestone it belongs to (DD050 in [design-decisions.md](design-decisions.md)).

## UC010 Connect the app to pCloud

*M1 Viewer.* Before the first login the user registers an app of their own with pCloud and enters its client id in the app (DD260). The user starts the app, logs in on pCloud's own login page and returns to the app. The app works for accounts in both pCloud regions. If user decisions exist in the account (UC130), the app takes them over.

## UC020 Pick the folders of the library

*M1 Viewer.* The user picks one or more pCloud folders; their subfolders count. The user can change the pick later. Items in folders no longer picked leave the timeline, search and suggestions.

## UC030 Look through the timeline

*M1 Viewer.* The user scrolls all items, newest first, and jumps to a month or year. The timeline is there as soon as the folders are read and does not wait for indexing (DD070); items are ordered by capture date, else by the next best date (DD200). It works offline with the thumbnails on the phone (DD090).

## UC040 Open an item

*M1 Viewer.* The user opens an item from the timeline or a search: a photo is shown in full and can be zoomed, a video plays. The user swipes to the next item. Offline, the largest version on the phone is shown (DD090).

## UC050 Follow indexing

*M1 Viewer.* The user sees how many items indexing has covered and whether it is running or waiting for Wi-Fi and charging, and can run it now while the app is open (DD060).

## UC060 See changes made in pCloud

*M1 Viewer.* Items added, moved, renamed or deleted in pCloud outside the app appear, stay or disappear in the app without the user doing anything; newly uploaded items are indexed in the next run.

## UC070 Trash duplicates

*Clean-up.* The user sees the suggestions for duplicates, each naming the item to keep, and trashes all others with one confirmation or one suggestion at a time (DD080).

## UC080 Decide on look-alikes and low-quality items

*Clean-up.* The user goes through suggestions one at a time: accept (the named items are trashed), change which items to keep, or decline. A declined suggestion never comes back. After a trashing the user can undo it for 10 seconds, and later restore the item from the "Trashed" list as long as pCloud keeps it (DD190).

## UC090 Find items by place

*Places.* The user picks a town, region or country from the places found in the library and sees the items taken there. Items without a stored GPS position have no place.

## UC100 Name and correct persons

*Persons.* The user sees the face groups the app found, names a face group to make it a person, merges face groups, removes a photo from a person and moves a face to another person (DD100).

## UC110 Find items by person, place and time together

*Persons.* The user picks any mix of persons, places and a time range and sees the items matching all of them (DD120). Before the persons milestone, the same works with places and time.

## UC120 Get a throwback

*Throwbacks.* The user gets a notification, at most one a day and at least one a week, and opens the throwback from it: items taken a certain time ago, at one place, or showing one person. The user sets which kinds come and excludes persons or dates (DD110).

## UC130 Move to a new phone

*Persons (first used in M1 for the picked folders).* The user installs the app on another phone and logs in. The user decisions are back: the picked folders at once, persons and declined suggestions once indexing has run (DD180).
