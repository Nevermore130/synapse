# Install Synapse for your client

This guide is for an agent that installs Synapse MCP for its user, keeps it up to date, or files an issue. It is the guide upstream keeps in its root `AGENTS.md` (commit `8c5a8da`) with the names changed; in this repository the root [AGENTS.md](../AGENTS.md) holds the rules for working on the code instead.

To install or update the Synapse app on the user's iPhone (the standalone app with Synapse Setup), follow the skill [skills/install-synapse/SKILL.md](../skills/install-synapse/SKILL.md) instead. That skill has separate first-install and update branches, including checks for preserving the existing signing identity and data. This file installs Synapse MCP for an MCP client.

Choose the installation path first:

- **MCP only.** If the user already uses Claude Code, Codex, or another MCP client and only asks to install this repository, connect Synapse MCP to that client. Use the user's existing subscription and model. No extra model account or Synapse login is needed. Follow steps 1–5 and the MCP checks in step 7, then end the installation. Skip step 6, including model login and the optional unlock question.
- **Synapse Agent.** If the user explicitly wants Synapse's standalone terminal agent or its messaging channels, also follow step 6. Synapse Agent needs its own model access setup through `synapse login`.

Follow these steps for the selected path. At each **STOP**, tell the user what they must do and wait for confirmation. Report completed steps and the remaining steps. Never describe a stopped installation as complete.

1. **Check prerequisites.** Read [requirements](install.md#requirements). Check macOS, full Xcode, Git, Python 3, Node.js 24+, npm, Rust/Cargo, ffmpeg, and ffprobe. **STOP if Xcode is missing or unfinished.** Ask the user to install full Xcode, open it, and complete its setup. For another missing prerequisite, report the exact tool and installation hint before continuing.

2. **Clone and build.** Use the repository URL supplied by the user, or `https://github.com/Nevermore130/synapse.git`. Clone into a new directory, enter it, and run `./bin/setup`. If already in the intended checkout, use it. Continue only when setup exits successfully. Setup fetches its pinned dependency and builds the native helpers. See [installation troubleshooting](install.md#fix-common-problems) on failure.

3. **Start the daemon in the background.** Run `npm start` with a persistent background process and a private log. Wait for a log line containing `"event":"ready"`. Keep the process running and report its PID and log path. For an isolated installation, set `SYNAPSE_MCP_STATE_DIR` to a new absolute directory and run `npm start -- --port 0`. Pass that same state directory to every client and terminal command below. Keep existing services and their state directories unchanged. Never print the token in `mcp.json`.

4. **Register your own client and install its skill.** Preserve existing configuration. From the checkout, choose only your client:

   - Claude Code: `claude mcp add --scope user synapse-mcp -- node "$PWD/src/stdio.mjs"`. With an isolated state directory, add `--env SYNAPSE_MCP_STATE_DIR="$SYNAPSE_MCP_STATE_DIR"` before `synapse-mcp`. Install the skill at `${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills/synapse-mcp` (normally `~/.claude/skills/synapse-mcp`).
   - Codex: `codex mcp add synapse-mcp -- node "$PWD/src/stdio.mjs"`. With an isolated state directory, add `--env SYNAPSE_MCP_STATE_DIR="$SYNAPSE_MCP_STATE_DIR"` before `synapse-mcp`. Install the skill at `${CODEX_HOME:-$HOME/.codex}/skills/synapse-mcp` (normally `~/.codex/skills/synapse-mcp`).

   Create the parent skill directory, then copy the whole `skills/synapse-mcp` directory to that destination. If a skill or MCP entry already exists, inspect it and preserve unrelated changes. Read the installed `SKILL.md` before any phone operation. Verify the registered absolute path and the installed skill contents. Other clients use [the MCP configuration examples](install.md#2-connect-an-mcp-client) and their supported skill directory. If tools or skills need a new session to load, tell the user.

5. **Pair the iPhone. STOP before any device command unless the user has confirmed this phone is prepared.** Ask the user to connect the iPhone over USB, unlock it, and accept **Trust This Computer**. **STOP for Developer Mode** until the user enables it and completes any restart prompts. **STOP for UI Automation** until the user enables it in Developer Settings. Read [physical iPhone setup](physical-iphone.md) for developer support files and `node bin/prepare-device.mjs YOUR_DEVICE_ID`. Run that helper only after confirmation. If Apple support files are missing, ask the user to finish device preparation in Xcode. After pairing, keep the phone unlocked on the same network as the Mac. Device discovery alone does not prove screen capture or input works.

6. **Install Synapse Agent and choose channels, only when requested.** From the repository root, run `npm ci --prefix agent` and add this checkout to the current terminal path with `export PATH="$PWD/bin:$PATH"`. Present the optional unlock question below together with the model-login stop. **STOP for model account login.** Give the user the checkout path and the same `export PATH="$PWD/bin:$PATH"` command for their own terminal. Ask them to run `synapse login` there and complete their chosen login method themselves. Read [Synapse Agent](../agent/README.md) for the API-key alternative and terminal tasks. Keep secrets out of chat, logs, and committed files. iMessage is optional. Skip it with `./bin/setup-channels --channel none`. If requested, read [the iMessage guide](imessage-gateway.md) before `./bin/setup-channels --channel imessage`. Stop for the user's Messages sign-in, BlueBubbles onboarding, and macOS permissions. Confirm the sender and destination before starting `synapse imessage`. For Telegram, follow the channel configuration in [Synapse Agent](../agent/README.md) before `synapse telegram`. Both commands start workers that can send replies.

   **Optional unlock configuration. Ask this exact question after installing Synapse Agent, and include the three disclosures in the same message:** "Do you want Synapse Agent to unlock this iPhone when it is locked?" **STOP for the answer. Default to no configuration.** Asking this question does not operate the phone. Ask it even when pairing or phone operations are skipped. Skip the question only if the user has already explicitly declined optional unlock. Synapse Agent can use `SYNAPSE_IPHONE_PASSCODE` when the phone is locked. Explain all three points before asking for a decision: the passcode stays on this Mac and does not enter the model or logs; anyone or any program with access to this Mac may be able to read it; verification covers only iPhone17,1 with a 402-by-874-point keypad, portrait orientation, and six digits. If the user declines, skip this option. Other features remain available. Only the user may configure this value in their private local launcher environment. Never read or write the user's passcode for them. The host passes it locally to the helper over stdin, outside model inputs and logs. If the user agrees, give them the hidden-input commands in [optional iPhone unlock](../agent/README.md#optional-iphone-unlock) to run in their own terminal. Never ask them to send the passcode in chat. Setup builds `build/native-target/release/examples/unlock_iphone`. Check that this executable exists before offering the option. Without configuration, ask the user to unlock manually.

7. **Verify and report.** After the relevant user confirmations, run from the checkout with the daemon's state directory:

   ```sh
   node bin/call.mjs synapse_mcp_status
   node bin/call.mjs list_devices
   ```

   Report the version, commit, `total_tools`, and whether the intended device appears. The default MCP `tools/list` exposes the tools for phone tasks. `total_tools` counts the complete catalog, including tools callable without default discovery. `SYNAPSE_MCP_TOOLS=all` exposes the complete list. Verify current output instead of treating either count as proof that installation works. For the Synapse Agent path, run `synapse status` after login. After authorization for a phone task, use `synapse "<user task>"` and verify its actual result. With multiple devices, pass `--device '<device UUID>'`. Report any untested pairing, login, channel, or phone operation explicitly.

## Update

For the iPhone app, use [install-synapse](../skills/install-synapse/SKILL.md#update-an-installed-synapse). The command below updates the computer installation.

When the user asks to update Synapse MCP or Synapse Agent, run `./bin/synapse update` from this installation. A source checkout must be on `main` with no local changes, including untracked files. The command runs `git fetch`, then `git merge --ff-only --no-overwrite-ignore @{upstream}`, then `./bin/setup`. If incoming files conflict with local ignored files, the merge stops and preserves them. If it stops, report the reason and preserve the user's changes. Do not reset, stash, or switch branches on their behalf. For a prebuilt package, follow the download steps printed by the command.

After a successful source update, reinstall Synapse Agent dependencies with `npm ci --prefix agent` if the user uses Synapse Agent. Tell the user to stop their existing service and restart it with `npm start`, using the same `SYNAPSE_MCP_STATE_DIR`. Updating does not restart the service. After restart, call `synapse_mcp_status` and, for Synapse Agent users, run `synapse status`. Report the installed version and any remaining update notice.

Synapse checks for a newer Synapse MCP release at service startup and once per day. It lists the repository's `vX.Y.Z` tags (`https://api.github.com/repos/Nevermore130/synapse/git/matching-refs/tags/v`) and reads that release only when it is newer, because GitHub's Latest can be an app release. These anonymous requests send no token, device information, or conversation data. Results and failed attempts are cached for 24 hours in `SYNAPSE_MCP_STATE_DIR/update-check.json`. With the default state directory, this file is in `~/Library/Application Support/SynapseMCP`. Startup does not wait for the request. Requests time out after 1.5 seconds, and failures stay silent. Status includes a newer stable version, the first sentence of its release notes, a release link, and `synapse update`. Tell the user when that notice appears.

To disable checks and notices, set `SYNAPSE_NO_UPDATE_CHECK=1` before starting the service. Set it in your terminal too to hide notices in `synapse status` from an already running service.

## File an issue

When the user asks you to report a problem or request a feature, file the issue so it matches one of the [issue forms](../.github/ISSUE_TEMPLATE). `gh issue create --body` skips the forms, so write the body in the form's shape yourself.

1. **Search first.** Run `gh issue list --repo Nevermore130/synapse --state all --search "<key words>"`. If an issue already covers the problem, add a comment with your new evidence instead of opening another one.
2. **Pick one form.** One problem per issue.

   | Form | Use it for | Required headings, in order |
   | --- | --- | --- |
   | `bug_report.yml` | Synapse MCP, Synapse Agent, iMessage or Telegram, setup, native helper, relay on a computer | What happened, Steps to reproduce, Component, Connection, Versions |
   | `ios_app_bug.yml` | The standalone Synapse iPhone app (Alpha or Pre-alpha) or Synapse Setup | What happened, Steps to reproduce, Area, App version, Installed with, iPhone and iOS |
   | `task_failure.yml` | The tools work, but a real task in a specific app does not finish | Task, Where it stopped, Driven by, Versions |
   | `feature_request.yml` | A capability, speed-up, or design proposal | What you want to do, What happens today, Area |
   | `field_report.yml` | A working setup, port, install path, or test results, with no fix requested | Summary, Environment |

3. **Write the body.** Read the chosen form file. Make one `### <label>` heading for each field, using the label exactly as written in English, in the form's order. Put the answer under each heading. For a dropdown, use one of its options verbatim. Leave out no required heading. Write `_No response_` under an optional heading you cannot fill. The answers can be in the user's language.
4. **Keep it reviewable.** State what you observed and what you inferred separately. Give versions and commits from `synapse_mcp_status` or the app's Settings. Quote exact error text. Remove passcodes, tokens, Apple account details, pairing records, phone numbers, and private screen contents.
5. **Create it.** Write the body to a file and run `gh issue create --repo Nevermore130/synapse --title "<specific title>" --body-file <file>`. Ask the user before creating it, and show them the title and body. Report vulnerabilities through [private reporting](https://github.com/Nevermore130/synapse/security/advisories/new), never in an issue.

Example body for `bug_report.yml`:

```markdown
### What happened

`terminate_app` returned `already_stopped: true`, but Calculator stayed in the foreground with the same PID.

### Steps to reproduce

1. `launch_app` with `com.apple.calculator`.
2. `terminate_app` with the same bundle ID.

### Component

Synapse MCP

### Connection

Physical iPhone over USB

### Versions

0.1.1 f4fd51e, macOS 27.0, Xcode 27.1, iPhone 15 Pro, iOS 27.3

### Logs

_No response_

### Suspected cause or fix

_No response_
```
