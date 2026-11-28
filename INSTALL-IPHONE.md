# Install or update the Synapse iPhone app (for agents)

> Synapse has not published a build yet. The installer looks for one in this repository's GitHub releases and finds none, so for now the app can only be built with Xcode, as the [README](README.md#装到真机) describes.

Use the agent skill [skills/install-synapse/SKILL.md](skills/install-synapse/SKILL.md). Read it and choose its first-install or update branch before running a command. First installation uses `node bin/install-iphone.mjs run --json`. Updating an existing app first checks its version, channel and signing identity. It is the backup when the iPhone cannot download an in-app update from GitHub.

Keep the existing app and its data. Synapse Setup cannot preserve every custom signing or extension setup; the skill names the cases that must stop. Finish by reading the version and build on the iPhone and explaining signing renewal. A successful installer exit alone is not completion.

To keep it for later sessions, copy the whole `skills/install-synapse` folder into your client's skill folder:

- Claude Code: `${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills/install-synapse`
- Codex: `${CODEX_HOME:-$HOME/.codex}/skills/install-synapse`

The skill runs the installer from a Synapse checkout; it clones one when there is none.
