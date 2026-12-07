# Structure

One repository, `pcloud-gallery`, one Flutter project. Packages follow the components in [architecture.md](architecture.md), so a story usually touches one package.

```
pcloud-gallery/
  app/                    start-up, navigation, wiring; the android/ folder (later ios/, macos/)
  packages/
    core/
      pcloud/             pCloud client
      index/              Index: database, its tables and queries
      library/            Library reader
      indexing/           Indexer and its steps
      thumbnails/         Thumbnail store
      userdecisions/      User decisions
      ui/                 shared look: colours, type, common screen parts
    feature/
      setup/              login, picking folders, settings, indexing progress
      timeline/           timeline and item viewer
      cleanup/            Suggestion builder and clean-up screens
      places/             place lookup and its table of towns
      persons/            face models, grouping, persons screens
      search/             combined search
      throwbacks/         Throwback picker, notification, settings
  tool/                   the build environment and the build's commands and checks (DD250)
  .github/workflows/      the automatic runs on GitHub
  docs/design/            these design docs
  LICENSE                 AGPL-3.0
  workflow.md
```

Rules:

- A package's Dart name is `cumuvue_` followed by its folder's name, as in `cumuvue_library`, because `library` alone is a reserved word in Dart and names such as `ui` are taken by public packages.
- A `feature` package may use `core` packages, never another `feature` package; what two features share moves to `core`.
- Only `core/pcloud` knows pCloud's interface, so tests of everything else run against a stand-in for pCloud, which `core/pcloud` provides; the story that creates the stand-in gives it an answer for every call `core/pcloud` holds by then, and every story that adds a call afterwards adds its answer.
- Rules that decide about the user's items (which are duplicates, look-alikes or low-quality, what to keep, what a throwback may show) are plain Dart without Flutter or phone parts, so they are tested on a computer without a phone.
- Code that exists only for one kind of phone (background scheduling, notifications) sits behind one interface per purpose in `core`, with the Android side built first.
- A test of an assumption about pCloud (what a call really does on a real account) is a Dart command-line program in `packages/core/pcloud/tool/`, run by hand with a token from an environment variable; it prints no file names and no token.
- Names in code follow [glossary.md](glossary.md): `Item`, `Library`, `Suggestion`, `Throwback`, `Person`, `Place`, `Thumbnail`.
