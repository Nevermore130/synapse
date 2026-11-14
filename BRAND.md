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
2. **Use a name other than Poki, and identifiers of your own.** Done for the iPhone app, its widget and tunnel, and the Setup core: the name is Synapse, the bundle identifier `com.jettzhang.synapse` and the app group `group.com.jettzhang.synapse`. Not done yet for the parts the README lists under [还叫 Poki 的部分](README.md#还叫-poki-的部分) (the parts still named Poki); they must be renamed before a build of them is published.
3. **Keep the copyright and license notices.** Kept: [LICENSE](LICENSE), [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md), `third_party/` and the source headers.

The commits this fork inherits from Poki still hold Poki's artwork, as every clone of Poki does. To publish a history without it, publish the fork's commits squashed onto a tree that has none.

## The word Poki in this repository

`PokiCore`, `PokiLauncher`, `PokiMood`, `POKI_*` build settings and `-poki…` launch arguments are identifiers inherited from Poki. They name code, not the product, and no screen shows them. They stay so that changes from Poki can still be merged.

Saying that Synapse is "based on Poki" or "a fork of Poki" is true, and Poki's terms allow it.
