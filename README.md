# trippier-app-mobile

The Trippier mobile app: **React Native 0.76** (Android + iOS), with MapLibre for
the maps. Talks to the API in
[trippier-app-back](https://github.com/trippier-app/trippier-app-back).

## Quick start

```bash
make setup     # .env from .env.example — fill in the MapTiler keys
make install   # bun install
make start     # Metro
make android   # build + install on a device/emulator (runs adb reverse first)
```

`make android` forwards `tcp:3001` so `API_URL=http://localhost:3001` resolves
from the device to the API running on your machine. Start `trippier-app-back`
first, or point `API_URL` elsewhere.

Run `make` (or `make help`) for the full list of targets.

## Environment

Values are read at **bundle time** by `react-native-dotenv` and exposed through
the `@env` module (see `env.d.ts`) — changing `.env` means restarting Metro with
`make start-clean`.

| Variable                              | Purpose                                     |
| ------------------------------------- | ------------------------------------------- |
| `API_URL`                             | Base URL of the app API                     |
| `MAPTILER_API_KEY` / `MAPTILER_MAP_ID`| MapTiler credentials for the maps           |
| `POI_API_URL` / `POI_API_KEY`         | Public POI API (`trippier-app/public-API`)  |
| `ITINERARY_API_URL` / `..._KEY`       | Public itinerary API                        |

## Android APK

```bash
make build-apk    # debug APK, built in a container — no local Android SDK needed
```

The APK lands in `android/app/build/outputs/apk/debug/`. Release builds are
produced by CI: pushing a `v*` tag publishes a GitHub Release with `trippier.apk`
attached; pushing to `main` uploads it as a workflow artifact.

## Quality

```bash
make lint      # eslint (use `make fix-lint` to rewrite what's fixable)
make types     # tsc
make test      # jest
make check     # all three
```

## Notes

- After any change to the onboarding flow, run `make reset` (`adb shell pm clear
  com.mobile`) — otherwise the device keeps the "onboarding done" flag and you
  will not see the new screens.
- iOS needs a macOS host with Xcode and CocoaPods installed.

## Layout

```
src/            screens, navigation, components, api clients, theme
android/        native Android project
ios/            native iOS project
docker/         APK builder image used by `make build-apk`
```
