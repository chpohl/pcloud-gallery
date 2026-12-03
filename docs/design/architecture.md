# Architecture

One app, built for Android first (DD010), no server of its own. Everything it knows comes from pCloud or is computed on the phone. Decisions are in [design-decisions.md](design-decisions.md).

## Components

```mermaid
flowchart TD
    subgraph Screens
        TL[Timeline and item viewer]
        SE[Search]
        CU[Clean-up]
        PE[Persons]
        TB[Throwbacks]
        ST[Setup and settings]
    end
    subgraph Phone
        LIB[Library reader]
        IDX[Indexer]
        DB[(Index)]
        TH[(Thumbnail store)]
        SUG[Suggestion builder]
        TBP[Throwback picker]
        UIS[User decisions]
    end
    PC[pCloud client]
    CLOUD[(pCloud account)]

    TL --> DB
    TL --> TH
    SE --> DB
    CU --> SUG
    CU --> PC
    PE --> DB
    PE --> UIS
    TB --> TBP
    ST --> LIB
    ST --> UIS
    LIB --> PC
    LIB --> DB
    IDX --> PC
    IDX --> DB
    IDX --> TH
    SUG --> DB
    SUG --> UIS
    TBP --> DB
    TH --> PC
    UIS --> PC
    PC --> CLOUD
```

| Component | Does |
|---|---|
| pCloud client | The only part that talks to pCloud: login, the region's address, folder listing, changes, thumbnails, checksums, partial and full downloads, trash and restore, reading and writing the file of user decisions. Speaks pCloud's HTTP interface directly. |
| Library reader | Reads the picked folders and afterwards only pCloud's list of changes; keeps the list of items in the index equal to the library. |
| Indexer | Works through items not yet indexed, in small resumable steps: checksum, capture date and place, the 256-pixel thumbnail, and for photos faces, the perceptual fingerprint and the sharpness and compression figures (DD130). Runs under the phone's scheduler on Wi-Fi while charging, or while the app is open (DD060). |
| Index | A database on the phone: items with their dates, places, faces, face groups, persons, what clean-up compares and judges by, suggestions and their state. |
| Thumbnail store | A 256-pixel thumbnail of every item, written by the indexer or fetched from pCloud when an item not yet indexed is scrolled to; larger versions of opened items within the storage limit the user set (DD090). |
| Suggestion builder | Builds suggestions from the index: duplicates by checksum (DD140), look-alikes (DD160), low-quality items by the Python tool's signals; leaves out declined ones. |
| Throwback picker | Once a day picks at most one throwback from the index within the user's settings and posts the notification (DD110). |
| User decisions | Holds the user decisions; writes them to the app's file in pCloud after each change and reads them at first start (DD180). |
| Screens | Show the index and thumbnails and take the user's decisions. No screen talks to pCloud except through the components above; clean-up trashes through the pCloud client (DD190). |

## Dataflow: from pCloud to the timeline

```mermaid
sequenceDiagram
    participant U as User
    participant L as Library reader
    participant P as pCloud
    participant D as Index
    participant I as Indexer
    U->>L: picks folders
    L->>P: list folders with subfolders
    P-->>L: items with size, file date, kind
    L->>D: store items
    Note over U,D: timeline usable from here, ordered by the best date known (DD200)
    loop on Wi-Fi while charging, 20 items per step
        I->>D: next items not indexed
        I->>P: checksum, large thumbnail, metadata part of file
        I->>D: capture date, place, faces, fingerprint, quality
    end
    Note over U,D: timeline ordered by capture date, search and suggestions fill up
    loop whenever the app opens and once a day
        L->>P: changes since last time
        L->>D: add, move or drop items
    end
```

## Timing

- Reading the folders: one call per picked folder; pCloud calls a full recursive listing inexpensive. The time for the user's library is measured in M1.
- Indexing: a few hundred kilobytes per item in M1; from the clean-up milestone on also the large thumbnail, and from the persons milestone a model run per photo (DD220). The number of nights for the user's library is measured in M1; it is not known today.
- Change check: at each start of the app, and every 12 hours as a scheduled job on any connection, charging or not, so a new item appears within a day. After 6 months without one, pCloud requires reading the folders anew.
- Throwback pick: once a day as a scheduled job that needs no connection (DD110).

## Failures

| What fails | What the app does |
|---|---|
| No connection | Timeline and search work from the phone; opening an item shows its thumbnail; trashing is not offered. |
| pCloud answers with an error or slowly | The step is retried later with growing pauses; indexing moves to the next item when a part of it failed and comes back to it in the next run. When the part has failed on three different days, the item is counted as "not indexable" until it changes in pCloud or the user runs indexing by hand. |
| Android stops indexing | The next run continues after the last finished step. |
| pCloud makes no thumbnail for an item | It appears in the timeline with a placeholder and still gets its checksum, capture date, place and duplicate suggestions; faces, look-alikes and low-quality judgement are skipped, and the progress display counts it as "partly indexed". |
| An item's file cannot be read | It appears in the timeline under the next best date (DD200) and is counted as "not indexable". |
| An item has no capture date | It is ordered by the next best date (DD200) and left out of time-ago throwbacks. |
| A user decision refers to an item that no longer exists | The decision is kept in the file, since the item may return from trash, and is ignored until it matches again. |
| A saved face matches no face found now | The decision is kept in the file and ignored. |
| A declined suggestion's items are suggested again with a new item | Only the new item is suggested, against the item to keep (DD180). |
| A face's photo exists as several duplicates | The face belongs to the person in all of them (DD180). |
| No item fits the throwback settings | No notification is sent that day. |
| The item changed since a suggestion was built | The suggestion is dropped and built again (DD190). |
| Login is no longer valid | The app asks the user to log in again; the index and thumbnails stay. |
| Notifications not permitted | Throwbacks appear only inside the app (DD110). |
| The app's file in pCloud is unreadable | The app keeps what it has on the phone, tells the user, and writes a fresh file at the next change; the unreadable one is kept under another name. |
