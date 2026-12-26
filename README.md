<p align="center">
  <img src="brand/ngondro/icon/app_icon.png" alt="Ngondro app icon: a gold Dharma wheel on maroon" width="120">
</p>

<h1 align="center">Ngondro</h1>

<p align="center">
  An app for the ngöndro, the preliminary practices of Tibetan Buddhism.<br>
  From the team behind <a href="https://webuddhist.com">WeBuddhist</a>.
</p>

> **In development.** Ngondro is in internal testing on Google Play and isn't public yet. "Ngondro" is a working name, and the verses in the app are placeholders until a practitioner has approved them.

## About

The ngöndro is a set of practices done under a qualified teacher, often over months or years. Ngondro is being built to support that daily practice.

What guides the app:

- **The teacher comes first.** The app supports a teacher's instruction and doesn't replace it.
- **Many lineages.** Communities follow their own ngöndro, so no single text or set of stages is built in as the only one.
- **No competition.** Ngöndro practice is meant to have no streaks, rankings or badges, and personal counts to stay private unless someone chooses to share them. The streak on Home comes from WeBuddhist and doesn't follow this yet.

## What's in the app

**Working now**

- **The four thoughts** lead Home: precious human life, impermanence, karma, and the faults of samsara. Each one opens as a Tibetan verse over a thangka, with English on a tap and optional music.
- **Practice:** a daily routine, practice plans and chants
- **Connect:** communities, each with its own Space
- **Reader:** Buddhist texts from the WeBuddhist Library
- **13 interface languages,** including Tibetan, Chinese, Hindi, Nepali and Mongolian

**Planned**

- The stages of the ngöndro, with a private count for each
- A paced player that repeats a prayer, leaves a silence you set, and counts each round
- Progress and past sessions
- Each community's own ngöndro text in its Space
- A web version

## How it fits with WeBuddhist

Ngondro is built from the WeBuddhist app, which we call the mother app. It is a separate app with its own name, look, features and releases.

| | |
|---|---|
| **Android package** | `com.webuddhist.ngondro` |
| **Platforms** | Android now, web next |
| **Shared with WeBuddhist** | The backend, user accounts, the text Library and translations |
| **Its own** | Everything in [`brand/ngondro/`](brand/ngondro/): name, icon, colours, images and feature switches |

Updates from the mother app come into `develop`. A new feature built here goes behind a feature switch, so it can be offered back to the mother app without changing WeBuddhist.

## Run it on your computer

You need:

- **Flutter 3.41.9**, the version in [`.fvmrc`](.fvmrc). With [FVM](https://fvm.app), run `fvm use`, then put `fvm` in front of the `flutter` and `dart` commands below.
- **Android Studio** and **JDK 17**
- An Android phone with USB debugging on, or an emulator

**1. Get the code**

```sh
git clone https://github.com/WeBuddhist/WeBuddhist-Ngondro-app.git
cd WeBuddhist-Ngondro-app
flutter pub get
```

**2. Add the settings files**

```sh
cp .env.example .env.dev
cp .env.example .env.staging
cp .env.example .env.prod
```

All three files must exist, even if you use only one. Ask a teammate for the values. `.env.staging` is the one for the testing server.

These files are packed into the app and can be read from any build, so never put server secrets in them. Never commit them either.

**3. Run Ngondro on the testing server**

```sh
flutter run --flavor prod -t lib/main_staging.dart --dart-define-from-file=brand/ngondro/brand.json
```

Always keep the last part, `--dart-define-from-file=…`. Without it, the app starts as WeBuddhist.

## Change the name, look or features

Ngondro's settings are in [`brand/ngondro/brand.json`](brand/ngondro/brand.json). Don't write them anywhere else in the code.

| To change | Edit |
|---|---|
| Name, colours, fonts, languages | `brand/ngondro/brand.json` |
| Turn a feature on or off | The `BRAND_FEATURE_*` switches in the same file |
| App icon | `brand/ngondro/icon/`, then run `dart run flutter_launcher_icons -f brand/ngondro/flutter_launcher_icons.yaml` |
| Logo, images and music | `brand/ngondro/assets/` |
| Version people see | `brand/ngondro/version.txt` |

[`brand/README.md`](brand/README.md) explains every setting. To check them, and your computer's setup, run:

```sh
dart run tool/brand.dart doctor ngondro
```

## Work on the code

1. Make a branch from `develop`.
2. Name commits like `feat(home): …` or `fix(reader): …`.
3. Open a pull request into `develop`. Never push to `develop` or `main` directly.

Run the same checks as CI before you open it:

```sh
flutter pub get --enforce-lockfile
dart run tool/generate_tolgee_bridge.dart --check
dart run tool/tolgee_sync.dart doctor
flutter analyze --no-fatal-infos --no-fatal-warnings
flutter test
flutter test --dart-define-from-file=brand/webuddhist/brand.json test/core/brand/
flutter test --dart-define-from-file=brand/template/brand.json test/core/brand/
```

### Where things are

```
brand/ngondro/      Ngondro's name, look, images and feature switches
lib/main_*.dart     Starting points: dev, staging (testing server) and prod
lib/core/           Shared parts: brand, network, router, theme, translations
lib/features/       One folder per feature, most with a doc/README.md
lib/shared/         Helpers and widgets that several features use
test/               Unit and widget tests
```

The app is written in Flutter with Riverpod. Features are split into `data`, `domain` and `presentation`.

## Release to testers

Merging `develop` into `main` releases the app. [`release-ngondro.yml`](.github/workflows/release-ngondro.yml) builds it against the testing server and sends it to **internal testing** on Google Play. It never releases to the public.

Before a release, raise the version in `brand/ngondro/version.txt`. The build number goes up by itself.

## More

- [AGENTS.md](AGENTS.md): the rules of this repo, for people and AI coding tools
- [brand/README.md](brand/README.md): brand settings and feature switches
- [docs/README.md](docs/README.md): architecture and technical notes
- [docs/tolgee.md](docs/tolgee.md): translations
- [lib/features/doc/README.md](lib/features/doc/README.md): guides to each feature
- [TESTING.md](TESTING.md): tests
- [The mother app's README](https://github.com/WeBuddhist/WeBuddhist-app/blob/develop/README.md): more on analytics, networking and sign-in (team members only)

Some of these come from the mother app and describe WeBuddhist. Where they differ, this README and `AGENTS.md` are right for Ngondro.
