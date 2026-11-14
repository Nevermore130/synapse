# Working on Synapse

Synapse is a fork of [Poki](https://github.com/JosssphZhou/poki): an iPhone app that reads the screen and taps, types and scrolls in real apps for an AI model. The fork has its own name, its own mark and a console look. [README.md](README.md) says what has changed and what has not; read it first.

## Where things are

| Path | What | Named |
| --- | --- | --- |
| `native/ios-app` | The iPhone app, its Live Activity widget and tunnel | Synapse |
| `native/ios`, `native/ios-gym`, `native/launcher` | PokiCore (Swift), the test gym, PokiLauncher (Rust) | Synapse in text, `Poki…` in identifiers |
| `desktop/core` | The Setup core that installs and signs the app | Synapse |
| `desktop/app`, `desktop/mac`, `desktop/cli` | The Setup windows and command line | Still Poki |
| `src`, `agent`, `bin`, `test`, `skills` | The MCP server, the terminal agent and their tools | Still Poki |
| `.github`, `deploy`, `scripts/release`, `docs` | Poki's release workflows, relay and documents | Still Poki |
| `scripts/fork` | This fork's own tools | Synapse |

## Build, look, test

All three need Xcode and [mise](https://mise.jdx.dev) (`mise install` reads `mise.toml` for Rust and XcodeGen), and a simulator whose identifier is in `build/sim-udid`.

```sh
native/ios-app/scripts/dev-sim.sh                 # build and install on the simulator; errors from build/sim.log
native/ios-app/scripts/dev-shots.sh build/shots   # a screenshot of every main screen

# The app's tests; add -only-testing:SynapseTests/<Class> for one class.
xcrun simctl privacy "$(cat build/sim-udid)" grant location-always com.jettzhang.synapse
mise exec -- xcodegen generate --quiet --spec native/ios-app/project.yml
xcodebuild test -project native/ios-app/Synapse.xcodeproj -scheme Synapse -configuration Debug \
  -destination "id=$(cat build/sim-udid)" -derivedDataPath build/sim ARCHS=arm64 \
  CODE_SIGNING_ALLOWED=YES CODE_SIGN_IDENTITY=- CODE_SIGN_STYLE=Manual DEVELOPMENT_TEAM= PROVISIONING_PROFILE_SPECIFIER=
```

After a change to a screen, run the first two and look at the screenshots. After a change to code, run the tests. [README.md](README.md) lists the ten tests that fail when run this way; a failure outside that list is yours.

## Rules

1. **The product is Synapse.** In the trees named Synapse above, no screen, string or comment says Poki. `scripts/fork/rebrand.py --check` fails if one does. Identifiers such as `PokiCore` and `-pokiScreen` stay as they are.
2. **No artwork from Poki.** The Poki bear and Poki's icons are not licensed to this fork ([BRAND.md](BRAND.md)). Synapse's mark is drawn in code (`native/ios-app/Shared/SynapseMark.swift`); after changing it, run `scripts/fork/make-icons.sh`.
3. **One look.** Colours come from `Tint` (`native/ios-app/Synapse/App/Theme.swift`), never a hex value in a view. Shapes are `CutCorner`'s `.chip`, `.key`, `.button` and `.card`. Panels use `consoleSurface`, lists `ConsoleList` and `ConsoleForm`, pages `ConsoleBackdrop`. Text on a cyan, green or red block is `Tint.onBright`; white cannot be read there. The app is dark only.
4. **Keep the notices.** The code is AGPL-3.0-only. Do not remove a source header that names where code came from, and keep [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) true when a file it names moves or goes.
5. **Leave Poki's project alone.** Do not open issues or pull requests on `JosssphZhou/poki` for Synapse, and do not run the workflows in `.github`: they build and publish Poki, and are not set up for this fork.
6. **Scripted launches ask nothing.** A launch with a `-poki…` argument or under XCTest has nobody to answer a question from iOS (`ScriptedLaunch`). Anything new that asks for a permission checks it first.

## Taking changes from Poki

```sh
git fetch upstream && git merge upstream/main
scripts/fork/rebrand.py            # names in what came in
scripts/fork/rebrand.py --check
```

Conflicts are to be expected in the files this fork redrew (`Theme.swift`, the chat, the task card, settings) and in the documents at the root. Artwork that comes in with a merge (`Bear/`, `ActivityBears/`, `docs/images/poki-*`) is removed again before committing.
