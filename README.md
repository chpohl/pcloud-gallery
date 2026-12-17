# cumuvue

An open-source photo gallery app for the photos and videos already stored in your pCloud account: a timeline, search by time, person and place, clean-up of duplicates, look-alikes and low-quality items, and throwbacks. Everything is worked out on the phone; there is no server.

**Status:** the app builds and shows a start screen. Nothing else works yet.

This project is not affiliated with or endorsed by pCloud.

- Why and what: [vision](docs/design/vision.md), [charter](docs/design/charter.md), [use cases](docs/design/use-cases.md)
- How: [architecture](docs/design/architecture.md), [structure](docs/design/structure.md), [design decisions](docs/design/design-decisions.md)
- Words: [glossary](docs/design/glossary.md)
- Sources: [research](docs/design/research.md)

## Build

The build needs only [Docker](https://docs.docker.com/get-docker/). From a clean checkout:

```sh
tool/build release   # the release build: app/build/app/outputs/flutter-apk/app-prod-release.apk
tool/build test      # the test build:    app/build/app/outputs/flutter-apk/app-qa-release.apk
```

The first run takes long, because it downloads the build environment that [tool/Dockerfile](tool/Dockerfile) describes: Flutter 3.50.2, Java 21 and the Android packages named there (platform 36, build tools 36.0.0, NDK 28.2). Install an app file on a phone with `adb install <app file>`. The test build may hold parts for testing and installs beside the release build as "cumuvue test".

Any other Flutter command runs in the same environment through `tool/in-container`; the check on the release build needs only `unzip`:

```sh
tool/in-container sh -c 'cd app && flutter test'   # the app's tests
tool/in-container sh -c 'cd packages/core/pcloud && dart test'   # the pCloud client's tests
tool/check-release-build                           # the release build holds nothing of the test build
```

On every pull request and every push to `main`, [an automatic run](.github/workflows/emulator.yml) builds both builds from a clean checkout, runs the tests and the check on the release build, and tries both builds on an emulated Android 10 phone with `tool/emulator-test`; the run keeps a screenshot of each start screen.

With those tools installed on your own machine, the builds are `flutter build apk --flavor prod` and `flutter build apk --flavor qa --target lib/main_qa.dart`, run in `app/`.

Licence: [AGPL-3.0](LICENSE).
