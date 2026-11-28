# Working on Synapse

Synapse is a fork of [Poki](https://github.com/JosssphZhou/poki): an iPhone app that reads the screen and taps, types and scrolls in real apps for an AI model. The fork has its own name, its own mark and a console look. [README.md](README.md) says what has changed and what has not; read it first.

## Where things are

Every part is named Synapse. They differ in how far the fork has taken them.

| Path | What | State |
| --- | --- | --- |
| `native/ios-app` | The iPhone app, its Live Activity widget and tunnel | Redrawn in the console look; builds, runs and is tested on the simulator |
| `native/ios`, `native/ios-gym`, `native/launcher` | PokiCore (Swift), the test gym, PokiLauncher (Rust) | Upstream's code; `Poki…` stays in identifiers |
| `desktop` | Synapse Setup: the core that installs and signs the app (`core`), its command line `synapse-setup` (`cli`) and its windows (`mac`, `app`) | Renamed; upstream's look |
| `src`, `agent`, `bin`, `test`, `skills` | Synapse MCP (`synapse-mcp`), the terminal agent (`synapse`) and their tools | Renamed; upstream no longer updates them |
| `.github`, `deploy`, `scripts/release`, `config` | Release workflows, the relay, proxy modules, the release source | Renamed; never run, and not set up for this fork |
| `docs` | Upstream's documents under Synapse's name. `docs/agent-guide.md` is for an agent installing Synapse MCP for someone | Renamed; they describe releases Synapse does not have |
| `scripts/fork` | This fork's own tools | |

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

The other parts have their own tests. Run the ones for the part you changed; [README.md](README.md) has what each needs first and what each gave before and after the rename.

```sh
npm test                                              # Synapse MCP and its tools (needs the native helpers: npm run build:native)
(cd agent && node --test test/routes.test.mjs)        # the terminal agent, one file at a time: two of its files never finish on this Mac
(cd deploy/cf-relay && npm test)                      # the relay
(cd desktop && SYNAPSE_SETUP_FILE_SECRETS=1 cargo test -p synapse-setup-core -p synapse-setup-cli -p synapse-setup-bridge)
(cd desktop/mac && swift build)                       # the Setup window for macOS
(cd native/launcher && CARGO_TARGET_DIR="$PWD/target" cargo test)
(cd native/ios/PokiCore && swift test)
```

## Rules

1. **The product is Synapse.** No screen, string, comment, document, file name, package or command says Poki, in any part. `scripts/fork/rebrand.py --check` fails if one does. Identifiers such as `PokiCore`, `-pokiScreen` and `poki_launcher` stay as they are, and so do upstream's own records and links; the top of that script lists what stays and why. Give a new name Synapse's, and leave an inherited identifier alone.
2. **No artwork from Poki.** The Poki bear and Poki's icons are not licensed to this fork ([BRAND.md](BRAND.md)). Synapse's mark is drawn in code (`native/ios-app/Shared/SynapseMark.swift`); after changing it, run `scripts/fork/make-icons.sh`.
3. **One look.** Colours come from `Tint` (`native/ios-app/Synapse/App/Theme.swift`), never a hex value in a view. Shapes are `CutCorner`'s `.chip`, `.key`, `.button` and `.card`. Panels use `consoleSurface`, lists `ConsoleList` and `ConsoleForm`, pages `ConsoleBackdrop`. Text on a cyan, green or red block is `Tint.onBright`; white cannot be read there. The app is dark only.
4. **Keep the notices.** The code is AGPL-3.0-only. Do not remove a source header that names where code came from, and keep [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) true when a file it names moves or goes.
5. **Leave Poki's project alone.** Do not open issues or pull requests on `JosssphZhou/poki` for Synapse. Do not run or switch on the workflows in `.github`: they are Poki's release pipeline under Synapse's name, they need signing keys, a storage bucket and a domain this fork does not have, and GitHub Actions is off for the repository on purpose.
6. **Scripted launches ask nothing.** A launch with a `-poki…` argument or under XCTest has nobody to answer a question from iOS (`ScriptedLaunch`). Anything new that asks for a permission checks it first.

## Taking changes from Poki

```sh
git fetch upstream && git merge upstream/main
# Remove the artwork that came in (Bear/, ActivityBears/, docs/images/poki-*) before the next step,
# which would otherwise rename those files too.
scripts/fork/rebrand.py            # names in what came in: text, file names, packages, links
scripts/fork/rebrand.py --check
```

Conflicts are to be expected in the files this fork redrew (`Theme.swift`, the chat, the task card, settings), in the documents at the root, and on any line that carries the name and that upstream has changed since. Where the fork's only change to a file is its name, take upstream's side of the conflict and run the script again. No merge from Poki has been made yet, so this is untried.
