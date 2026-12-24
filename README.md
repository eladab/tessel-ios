# Tessel

Tessel is a museum-grade hexagon rotation puzzle for iOS 17 and later. Each level is a continuous Escher-like optical illusion — tumbling cubes, hollow frames, Penrose tribars, endless stairs, vaults, Necker lattices, cantilevered towers, nested wells, and interlocking animal tessellations — sliced onto hexagonal tiles. Rotate a tile 60° clockwise. When neighboring shards share the solved orientation, their hairline seam dissolves and the sculpture snaps into solid 3D architecture or a flock of birds, lizards, koi, and moths.

The rules, hex math, world-space artwork, clipping, symmetry-aware solve detection, coupled and locked moves, and the deterministic scrambler live in [`Packages/GameCore`](Packages/GameCore). The iOS app is a SwiftUI `Canvas` renderer with no SpriteKit scene and no bitmap tiles. XcodeGen generates the project, so pull requests do not carry an `xcodeproj` diff. The bundle id and the Apple team id come from xcconfig and from GitHub configuration, not from Swift source.

| Workflow | When it runs | What it does |
| --- | --- | --- |
| [CI](.github/workflows/ci.yml) | Pull requests and pushes to `main` | Builds and tests on an iOS simulator. No signing secrets. |
| [TestFlight](.github/workflows/testflight.yml) | Tags `v*` and manual dispatch from `main` | Signs with match, archives, and uploads to TestFlight. The `certs` lane creates the certificate and profile. |

Both workflows use GitHub-hosted `macos-26` runners and Xcode **26.6**. Ruby is pinned in [`.ruby-version`](.ruby-version) (`3.4.13`). XcodeGen is pinned at `2.49.1`.

## Play

Eighteen handcrafted levels in four chapters:

1. **Forms** — pure rotation. *First Cube*, *Hollow Frame*, *Tribar*, *Ascending*.
2. **Anchors** — locked keystones stay fixed and pin the perspective. *Keystone Vault*, *Necker Lattice*, *Cantilever*, *Infinity Wells*.
3. **Gears** — coupled hexes turn together, some in opposite directions, alongside keystones. *Twin Pivot*, *Counterpoise*, *Escher's Atrium*, *Grand Monument*.
4. **Creatures** — unique multi-tile Escher compositions. *Swallows* (cubes unfolding into flight), *Geckos* (a climb around an isometric column), *Koi* (two fish spiraling a lotus vortex), *Moths* (an owl in a dusk archway), *Sky and Water* (birds becoming fish across the horizon), *Reptiles* (a lizard leaving a flat drawing for a 3D stair).

Play order places *Swallows* immediately after *First Cube*, then weaves the remaining creature boards through the original sculptures. Level ids 1–12 stay stable for saved progress.

The board sits on a warm stone and parchment field with readable isometric drafting, a hex lattice, and framing arcs. Slow zen ripples, drifting paper motes, ink wisps, breathing halos, and distant birds keep the field alive. Reduce Motion and UI tests freeze that background. Shadow planes and creature markings carry a restrained woodblock tint — indigo, celadon, terracotta, ochre, or plum — over the ivory and sumi foundation.

Every scramble is produced from the solved artwork using only legal player moves, so each board is solvable and `par` is the scramble length. Solve detection is rotational-symmetry aware: if a clipped tile looks the same after 60°, 120°, or 180°, any matching orientation counts.

The top bar stays inside the safe area. Gallery miniatures show the live vector artwork, scrambled or completed. Tile spins always settle on an exact 60° spoke, including after rapid taps and linked-gear bursts.

## Identity

- Home screen name: `INFOPLIST_KEY_CFBundleDisplayName` in [`project.yml`](project.yml).
- Bundle id: [`Config/Shared.xcconfig`](Config/Shared.xcconfig) (`com.eladab.tessel`), the `BUNDLE_ID` defaults in [`.github/workflows/ci.yml`](.github/workflows/ci.yml) and [`.github/workflows/testflight.yml`](.github/workflows/testflight.yml), [`fastlane/Appfile`](fastlane/Appfile), [`fastlane/Matchfile`](fastlane/Matchfile), and [`scripts/set-secrets.sh`](scripts/set-secrets.sh).

## One-time setup

Do these in order. After step 7, a push of `v0.1.0` uploads the first TestFlight build.

### 1. Apple Developer prerequisites

- An [Apple Developer Program](https://developer.apple.com/programs/) membership.
- The Account Holder or an Admin who can create App Store Connect API keys and manage Certificates, Identifiers & Profiles.
- Your **Team ID**: open [Membership details](https://developer.apple.com/account) and copy the 10-character Team ID. This becomes `APPLE_TEAM_ID`.

You do not need a Mac for the GitHub-hosted builds. You do need one if you prefer to run the `certs` lane locally instead of with a manual workflow dispatch.

### 2. Create the app record in App Store Connect

1. In [Certificates, Identifiers & Profiles](https://developer.apple.com/account/resources/identifiers/list), register an explicit App ID.
   - Bundle ID: `com.eladab.tessel`.
   - Leave extra capabilities off. The app has no entitlements.
2. In [App Store Connect](https://appstoreconnect.apple.com/apps), create a New App.
   - Platform: iOS.
   - Bundle ID: the identifier from the previous step.
   - Name: Tessel.
   - SKU: any unique string, such as `tessel`.

The upload fails if this App Store Connect record does not exist. The `certs` lane can create the Developer portal App ID, but it does not create the App Store Connect app record.

### 3. Create the App Store Connect API key

Use a **Team** key. An individual key cannot call the provisioning API.

1. App Store Connect → **Users and Access** → **Integrations** → **App Store Connect API** → **Team Keys**.
2. The Account Holder must request API access once, if that button is still showing.
3. Generate a key named `tessel`.
4. Role: **Admin**.

   App Manager can upload a build to TestFlight, which is why that role is often recommended. It cannot create the distribution certificate or the App Store profile. This template's `certs` lane does both, so the key needs **Admin** (access to Certificates, Identifiers & Profiles). You can switch to a separate App Manager key later for uploads only.
5. Download the `.p8` file once. Apple will not offer it again. Store it outside this repository, for example `~/private/AuthKey_XXXXXXXXXX.p8`.
6. Copy the **Key ID** and the **Issuer ID** shown on that page.

### 4. Create the private certificates repository

match stores the distribution certificate and profile, encrypted, in git.

1. Create a **private** repository, for example [`eladab/ios-certificates`](https://github.com/eladab/ios-certificates). An empty repository is fine. Do not make it public.
2. Create a GitHub personal access token that can read and write **only** that repository.
   - Fine-grained PAT: resource owner is the certificates repo owner, repository access is only `ios-certificates`, permission is **Contents: Read and write**.
   - Classic PAT: `repo` scope. Prefer the fine-grained token.
3. The username half of the basic-auth pair is your GitHub username, or the literal `x-access-token` (that works for any PAT).

### 5. Set the GitHub secrets

Run this from a checkout of the **app** repository. `gh` must already be authenticated (`gh auth login`). The script never prints the values.

```bash
export APPLE_TEAM_ID="YOUR10CHAR"          # Membership details, plain text
export ASC_KEY_ID="YOURKEYID"              # Key ID, plain text
export ASC_ISSUER_ID="YOUR-ISSUER-UUID"    # Issuer ID, plain text
export ASC_KEY_P8_PATH="$HOME/private/AuthKey_XXXXXXXXXX.p8"
export MATCH_PASSWORD="$(openssl rand -base64 32 | tr -d '\n')"
export MATCH_GIT_USERNAME="x-access-token" # or your GitHub username
export MATCH_GIT_TOKEN="github_pat_..."    # token from step 4
export BUNDLE_ID="com.eladab.tessel"
export MATCH_GIT_URL="https://github.com/eladab/ios-certificates"

# Optional: confirm the files and names without calling GitHub.
scripts/set-secrets.sh --dry-run

scripts/set-secrets.sh
```

Save `MATCH_PASSWORD` in a password manager. match cannot decrypt the certificates repo without it. The script stores it as a secret and does not keep a copy.

Secrets the script sets:

| Secret | How the value is produced |
| --- | --- |
| `APPLE_TEAM_ID` | 10-character Team ID, unchanged. |
| `ASC_KEY_ID` | Key ID, plain text |
| `ASC_ISSUER_ID` | Issuer ID, plain text |
| `ASC_KEY_P8` | `base64 < "$ASC_KEY_P8_PATH" \| tr -d '\n'` |
| `MATCH_PASSWORD` | `openssl rand -base64 32 \| tr -d '\n'` |
| `MATCH_GIT_BASIC_AUTHORIZATION` | `printf '%s:%s' "$MATCH_GIT_USERNAME" "$MATCH_GIT_TOKEN" \| base64 \| tr -d '\n'` |

Variables the script sets (not secret):

| Variable | Default |
| --- | --- |
| `BUNDLE_ID` | `com.eladab.tessel` |
| `MATCH_GIT_URL` | `https://github.com/eladab/ios-certificates` |

### 6. Run the certs lane once

This creates the Apple Distribution certificate and the App Store provisioning profile, then commits them (encrypted with `MATCH_PASSWORD`) to the private certificates repo. Later TestFlight runs use match in **read-only** mode and will not create new certificates.

From a Mac, in this repository:

```bash
bundle install
bash scripts/install-xcodegen.sh
export PATH="$HOME/.local/bin:$PATH"

export BUNDLE_ID="com.eladab.tessel"
export MATCH_GIT_URL="https://github.com/eladab/ios-certificates"
export APPLE_TEAM_ID="YOUR10CHAR"
export ASC_KEY_ID="YOURKEYID"
export ASC_ISSUER_ID="YOUR-ISSUER-UUID"
export ASC_KEY_P8="$(base64 < "$HOME/private/AuthKey_XXXXXXXXXX.p8" | tr -d '\n')"
export MATCH_PASSWORD="the passphrase from step 5"
export MATCH_GIT_BASIC_AUTHORIZATION="$(printf '%s:%s' "$MATCH_GIT_USERNAME" "$MATCH_GIT_TOKEN" | base64 | tr -d '\n')"

bundle exec fastlane certs
```

Or, after the secrets exist, from GitHub: **Actions → TestFlight → Run workflow** on `main`, lane `certs`. That job is refused on any branch other than `main`, and it does not run for pull requests.

### 7. Tag v0.1.0 to ship

```bash
git tag v0.1.0
git push origin v0.1.0
```

The tag must point at a commit that is already on `main`. The TestFlight workflow checks that, then sets the marketing version from the tag, signs, archives, and uploads. `ITSAppUsesNonExemptEncryption` is false, so the export-compliance prompt is skipped.

## Local development

```bash
bundle install
bash scripts/install-xcodegen.sh
export PATH="$HOME/.local/bin:$PATH"
xcodegen generate
open Tessel.xcodeproj
```

Debug builds are ad-hoc signed so the simulator runs without a team.

```bash
SIMULATOR_DEVICE="iPhone 17" SIMULATOR_OS="26.5" bundle exec fastlane test
swift test --package-path Packages/GameCore
```

`scripts/check.sh` runs the checks that do not need a Mac: actionlint, shellcheck, Ruby syntax, `project.yml`, and `swift test` for `GameCore` when a Swift toolchain is installed.

## Layout

```text
Config/                         xcconfig; bundle id and team id
Packages/GameCore/              hex math, illusions, clipping, puzzle engine
Tessel/                         SwiftUI canvas, gallery, haptics, tones
TesselUITests/                  launch, tap-to-rotate, undo/reset, gallery
fastlane/                       lanes test, beta, and certs
.github/workflows/ci.yml
.github/workflows/testflight.yml
scripts/set-secrets.sh
scripts/install-xcodegen.sh
scripts/check.sh
project.yml                     XcodeGen spec
```

## Security

- CI does not receive signing secrets. Fork pull requests cannot read this repository's secrets, and the CI workflow does not reference them.
- The TestFlight workflow has no `pull_request` or `pull_request_target` trigger. Manual runs are limited to `main`. Tag builds must be commits already on `main`.
- `permissions` are `contents: read` plus `actions: write` on CI (cache and test-result artifacts). The signing workflow is `contents: read` only.
- Actions are pinned to full commit SHAs. Dependabot opens weekly update PRs.
- Secrets are masked. Workflows do not use `set -x` and do not echo secret values. The `.p8`, certificates, profiles, and `Config/Signing.xcconfig` are gitignored.
- match on the `beta` lane is read-only. The token in `MATCH_GIT_BASIC_AUTHORIZATION` should be limited to the private certificates repo.
- Signing uses a temporary keychain created for the job and deleted before the job exits.

## Changing the Xcode pin

`runs-on` cannot read workflow `env`, so the runner label is written in both places. The first step exits if `MACOS_RUNNER` is not `macos-26`. Change that comparison, `env.MACOS_RUNNER`, and `runs-on` together.

- `env.XCODE_VERSION`, selected with `maxim-lobanov/setup-xcode`
- `SIMULATOR_DEVICE` and `SIMULATOR_OS` in `ci.yml`, using a simulator that image actually has

The current pin is `macos-26` with Xcode `26.6` and an **iPhone 17** simulator on iOS **26.5**.
