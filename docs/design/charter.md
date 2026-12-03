# Charter

## Goal

On my Android phone I can find any item in my pCloud by time, person or place, clear out duplicates, look-alikes and low-quality items, and get throwbacks shown to me from time to time.

## Boundary

As in [vision.md](vision.md#boundary).

## Deadline

31 December 2027.

## Exit criteria

The initiative is finished when, on the user's phone and against the user's full library:

1. Every item of the library can be opened from the timeline: a photo is shown, a video plays.
2. Searching a person shows the photos that person is in, and searching a place shows the items taken there. For 5 persons the user picks, at least 80% of 40 photos each, collected by hand outside the app's person search, are found; every item with a stored GPS position appears under its place.
3. Every duplicate in the library that is not part of a declined suggestion appears in a suggestion. In a hand-marked folder of about 500 photos, for look-alikes and for low-quality items separately, at least 8 in 10 are suggested and at most 3 in 10 suggestions would trash an item the user wants to keep. After the user trashes an item, it is in pCloud's trash and no longer in its folder.
4. In each of four consecutive weeks at least one throwback arrives as a notification without the app being opened, unless no item fits the user's settings.
5. After the app is installed afresh on a phone with no restored app data, and indexing has finished, the user decisions are back: the same folders are picked, each named person shows the same photos as before (at least 80% of the sample of criterion 2), and no declined suggestion is shown again.
6. The public repository builds an installable app from a clean checkout, under an open-source licence.
