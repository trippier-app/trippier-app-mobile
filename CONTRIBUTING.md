# Contributing to trippier-app-mobile

Thanks for contributing! This repo holds the Trippier mobile app (React Native).
The API and the web app live in
[trippier-app-back](https://github.com/trippier-app/trippier-app-back) and
[trippier-app-front](https://github.com/trippier-app/trippier-app-front).

## Getting set up

```bash
make setup     # .env from .env.example — fill in the MapTiler keys
make install
make start     # Metro
make android   # build + install on a device/emulator
```

`make doctor` tells you what is missing (bun, adb, Docker, `.env`).

## Coding standards

ESLint (`@react-native` config) is the source of truth — `.eslintrc.js`. Nothing
is enforced by hand:

```bash
make lint      # check
make fix-lint  # check and rewrite what can be fixed
make types     # tsc
make test      # jest
make check     # all of the above
```

## Environment variables

Values are read at **bundle time** by `react-native-dotenv` and exposed through
the `@env` module. Changing `.env` requires restarting Metro with
`make start-clean`.

When you add one:

1. add it to `.env.example` with a short comment,
2. declare its type in `env.d.ts`,
3. add it to the `.env` written by `.github/workflows/deploy.yml` if the release
   build needs it.

Anything bundled this way ships inside the APK — treat it as public.

## Gotchas

- After touching the onboarding flow, run `make reset` (`adb shell pm clear
  com.mobile`). Without it the device keeps the "onboarding done" flag and you
  will not see your changes.
- The APK builder uses **npm**, not bun: React Native auto-linking is only
  guaranteed with the npm layout. Keep `package-lock.json` in sync with
  `package.json` when you touch dependencies.
- iOS needs a macOS host with Xcode and CocoaPods.

## Workflow

1. Branch off an up-to-date `main`: `git checkout -b feat/my-feature`.
2. Commit with a conventional prefix: `feat:`, `fix:`, `docs:`, `chore:`, `ci:`.
3. Before opening a PR, run `make check` and test on a device or emulator.
4. CI runs lint, type-check, tests and an Android release build on every push and
   pull request.
