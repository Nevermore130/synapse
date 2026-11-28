# Synapse MCP and Synapse Agent

Synapse MCP is the earlier way to use Synapse: an agent on your Mac, such as Claude Code or Codex, drives an iPhone or the iOS Simulator, and Synapse Agent, a terminal agent with iMessage and Telegram channels, runs on it. It is no longer updated and stays here as it is for people who already use it or want to build on it. For a maintained way to run Synapse, [build the Synapse app](../README.md#装到真机) for your iPhone.

**Let your agent install it.** Copy this to your agent:

```text
Install https://github.com/Nevermore130/synapse following its docs/agent-guide.md, including the MCP skill, and stop whenever you need me to act.
```

**Synapse MCP.** Already using Claude Code, Codex, or another MCP client? Connect Synapse MCP and use your own subscription. No extra model account needed.

Start the server and keep it running:

```sh
git clone https://github.com/Nevermore130/synapse.git
cd synapse
./bin/setup
npm start
```

Synapse MCP builds from source, so it has its own requirements: macOS 15 or later, full Xcode, Rust, Node.js 24+, Python 3, and ffmpeg. The Synapse app does not need Xcode. `./bin/setup` checks for missing dependencies. The initial build takes a few minutes.

Synapse targets macOS. The upstream project has community ports for Linux ([poki-for-linux](https://github.com/carrotciallo/poki-for-linux)) and Windows ([poki-for-windows](https://github.com/scy7796/poki-for-windows)); they are maintained by their authors and follow upstream, not this repository.

## Prebuilt macOS arm64 package

Synapse has not published one, so build from source as above. A package is named `synapse-vX.Y.Z-macos-arm64.tar.gz` and belongs to a release tagged `vX.Y.Z` (the iPhone app's `app-` releases do not carry it). It includes the native bridge and idevice tools, so it needs neither Rust nor `./bin/setup`, but still macOS on Apple Silicon, full Xcode, Node.js 24+, Python 3, and ffmpeg. `synapse update` recognises an installation made from one and says where to download the next. Register your MCP client and install the optional Agent as described below.

In another terminal, from the same directory, register the MCP server:

```sh
claude mcp add --scope user synapse-mcp -- node "$PWD/src/stdio.mjs"   # Claude Code
codex mcp add synapse-mcp -- node "$PWD/src/stdio.mjs"                 # Codex
```

**Synapse Agent.** For Synapse's standalone terminal agent or messaging channels, keep `npm start` running and open another terminal in the same directory. Install the agent, add its command to this terminal's path, and sign in:

```sh
npm ci --prefix agent
export PATH="$PWD/bin:$PATH"
synapse login
synapse status
```

Synapse Agent uses GPT-6.1 Terra (`gpt-6.1-terra`) with low reasoning by default. We recommend keeping it: it is the fastest setup we have tested for phone tasks. Override it with `SYNAPSE_AGENT_MODEL`; see [Run Synapse Agent](../agent/README.md).

For a physical iPhone, pair it with your Mac over USB first. See [Physical iPhone setup](physical-iphone.md).

`./bin/synapse update` still pulls the newest `main` and rebuilds. See [Update](agent-guide.md#update) for the restart steps and the optional update check.

## Try a task with Synapse Agent

With Synapse Agent, one connected iPhone is selected automatically. With multiple devices, add `--device '<device UUID>'`.

```sh
node bin/call.mjs list_devices   # Find your device UUID
synapse "Search esp32 in Chrome and summarize the top result"
```

> **Note:** Synapse controls your real iPhone. If you ask it to send messages or make payments, it will. Screen contents are sent to your configured model service.

Gets faster with use: Synapse Agent remembers past tasks and runs them faster on repeat.

**Channels:** After configuring an authorized channel, start it with `synapse imessage` or [`synapse telegram`](../agent/README.md#telegram). See [Synapse Agent](../agent/README.md) for setup.

**MCP clients:** Claude Code, Codex, and any client supporting `mcpServers` JSON.

On physical devices, app container export and direct links to Settings subpages are unavailable. See [verification and known limits](verification.md).


## Reference

| Topic | Read |
| --- | --- |
| Synapse MCP installation, other MCP clients, and troubleshooting (no longer updated) | [Install guide](install.md) |
| Synapse Agent, models, iMessage, and Telegram | [Run Synapse Agent](../agent/README.md) |
| MCP tool reference | [Tool behavior](tools.md) |
| Environment variables and sessions | [Configuration](configuration.md) |
| USB pairing, Developer Mode, and Wi-Fi | [Physical iPhone setup](physical-iphone.md) |
| Bridge architecture | [Native bridge](../native/NATIVE.md) and [simulator adapter](../native/simulator.md) |

## Acknowledgments

<p align="center">
  <sub>Open source acknowledgments: <a href="https://github.com/earendil-works/pi">pi</a> | <a href="https://github.com/jkcoxson/idevice">idevice</a> | <a href="https://github.com/facebook/idb">idb</a> | <a href="https://github.com/BlueBubblesApp/bluebubbles-server">BlueBubbles</a> | <a href="https://github.com/NousResearch/hermes-agent">Hermes Agent</a> | <a href="https://github.com/modelcontextprotocol/typescript-sdk">MCP SDK</a> | <a href="https://github.com/lovell/sharp">sharp</a> | <a href="https://github.com/FFmpeg/FFmpeg">FFmpeg</a></sub>
</p>
