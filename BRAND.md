# Synapse's name and artwork

Synapse is a fork of [Poki](https://github.com/JosssphZhou/poki). It is a separate project: it is not Poki, and the Poki project neither makes nor endorses it.

## What is Synapse's own

Synapse's mark is a core with rings round it, drawn in code. Nothing in it is a picture file that someone drew by hand.

| What | Where |
| --- | --- |
| The mark and its states | [`native/ios-app/Shared/SynapseMark.swift`](native/ios-app/Shared/SynapseMark.swift), [`native/ios-app/Shared/CoreLook.swift`](native/ios-app/Shared/CoreLook.swift), [`native/ios-app/Synapse/Mark/`](native/ios-app/Synapse/Mark) |
| The colours | [`native/ios-app/Shared/SynapsePalette.swift`](native/ios-app/Shared/SynapsePalette.swift) |
| The iPhone app's icon | Drawn at build time by [`native/ios-app/scripts/make-assets.sh`](native/ios-app/scripts/make-assets.sh) |
| The desktop icons | Drawn by [`scripts/fork/make-icons.sh`](scripts/fork/make-icons.sh) into `desktop/app/src-tauri/icons/`, `desktop/app/public/icon.png` and `desktop/mac/Resources/` |

All of it is code or made by code, and is under the same [AGPL-3.0-only license](LICENSE) as the rest of the repository. There are no separate terms for it.

## What belongs to Poki

The name Poki, the Poki bear, Poki's app icon and Poki's promotional images belong to Joseph Zhou (周瑟夫). They are not under the AGPL; Poki's own [BRAND.md](https://github.com/JosssphZhou/poki/blob/main/BRAND.md) gives their terms. That file asks three things of a published fork, and this is where Synapse stands on each:

1. **Replace the bear, the app icon and the other brand assets.** Done. This fork has no picture, model or animation of the bear: the folders `Bear/` and `ActivityBears/`, `PokiFace.png`, the desktop icons, and the images in `docs/images/` that showed the bear or Poki's icon are removed or redrawn.
2. **Use a name other than Poki, and identifiers of your own.** Done for every part. The iPhone app is Synapse, with the bundle identifier `com.jettzhang.synapse` and the app group `group.com.jettzhang.synapse`. The desktop app is Synapse Setup, `com.jettzhang.synapse.setup`. The packages and commands are `synapse-setup`, `synapse-mcp` and `synapse`. No build of any part has been published yet; the README says what else is not done under [还没验证和还没发布的部分](README.md#还没验证和还没发布的部分) (what is not verified and not published).
3. **Keep the copyright and license notices.** Kept: [LICENSE](LICENSE), [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md), `third_party/` and the source headers.

The commits this fork inherits from Poki still hold Poki's artwork, as every clone of Poki does. To publish a history without it, publish the fork's commits squashed onto a tree that has none.

## The word Poki in this repository

`PokiCore`, `PokiLauncher`, `PokiMood`, `poki_launcher` and `-poki…` launch arguments are identifiers inherited from Poki. They name code, not the product, and no screen shows them. They stay so that changes from Poki can still be merged.

The word also stays where it names Poki itself: in the records Poki keeps of its own work (`CHANGELOG.md`, `HANDOFF.md`, the notes written to its maintainer, `third_party/`), in links to Poki's issues, pull requests and other repositories, and in the documents that say where Synapse came from, this one among them. [`scripts/fork/rebrand.py`](scripts/fork/rebrand.py) renames everything else and lists what it leaves.

Saying that Synapse is "based on Poki" or "a fork of Poki" is true, and Poki's terms allow it.
