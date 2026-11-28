# Synapse

Synapse 是一款能操作你 iPhone 的应用。它读取屏幕，在真实的应用里点击、输入和滑动。你在对话里交代任务，它去别的应用里完成；付款、删除这类操作总会先问你。

Synapse 是 [Poki](https://github.com/JosssphZhou/poki) 的 fork，从上游提交 `8c5a8da` 分出。它换了名字和标识，重画了全部品牌图形，并把每个界面改成了深色的控制台风格。它是独立的项目，不是 Poki，也没有得到 Poki 项目的背书。

**现在是 MVP。** 仓库里的每个部分都叫 Synapse 了：iPhone 应用、电脑上的 Synapse Setup、MCP 服务和终端智能体、中继、发布脚本和文档。iPhone 应用另外换了图和界面，能在 iOS 模拟器上构建、运行和测试。它还没有在真机上装过，也没有发布过任何版本，见[还没验证和还没发布的部分](#还没验证和还没发布的部分)。

<p align="center">
  <img src="docs/images/synapse-home.png" width="200" alt="首页：问候语和可以交代的任务">
  <img src="docs/images/synapse-task.png" width="200" alt="任务进行中：任务卡片显示每一步">
  <img src="docs/images/synapse-approval.png" width="200" alt="敏感操作等待你的许可">
  <img src="docs/images/synapse-settings.png" width="200" alt="设置">
</p>

## 它怎么工作

1. **你说任务。** 在对话里打字或说话，例如“告诉妈妈我晚到 10 分钟”。
2. **模型看屏幕。** 应用把屏幕上的元素和截图发给你自己配置的模型（ChatGPT 登录，或 Anthropic、OpenAI、Gemini、DeepSeek、OpenRouter 的 API 密钥）。模型回答下一步做什么。
3. **应用动手。** PokiCore 把这一步变成真实的点击、输入或滑动，再把新的屏幕交给模型，直到任务完成。
4. **敏感的步骤先问你。** 付款、删除和钱包里的操作总要你确认；发消息、输密码这类步骤按“设置 › 审批”里的选择来。问题会出现在对话里、锁屏的实时活动上和通知里。

iPhone 之所以能操作自己，是因为应用借用了 Xcode 做 UI 测试时用的系统服务 `testmanagerd`：它能读任何应用的辅助功能树、截图，并注入触摸和按键。这个服务只在挂载了开发者磁盘映像之后才有，而挂载要通过手机的开发者服务来做，所以应用用一份配对记录和一条只通向本机的隧道（`10.7.0.1`）连上手机自己。挂载之后，应用在自己的进程里打开 XCTest 自动化会话（默认），或者启动一个单独的 WebDriverAgent Runner（备选）。iOS 27 起手机可以和自己配对；更早的系统要由电脑上的 Setup 配对一次。

| 部分 | 位置 | 做什么 |
| --- | --- | --- |
| iPhone 应用 | `native/ios-app/Synapse` | 对话、任务卡片、审批、设置、语音（SwiftUI，iOS 18 起） |
| 实时活动 | `native/ios-app/SynapseWidgets`、`Shared` | 锁屏和灵动岛上的进度，以及“允许 / 不允许” |
| 本机隧道 | `native/ios-app/SynapseTunnel` | 把 `10.7.0.1` 连回手机自己 |
| PokiCore | `native/ios/PokiCore` | 读屏幕、执行动作、判断哪一步要审批（Swift 包） |
| PokiLauncher | `native/launcher` | 在手机上打开开发者服务（Rust 静态库） |
| Synapse Setup | `desktop/` | 在电脑上把应用装进手机、配对、签名和续签。`core` 是不带界面的核心，`cli` 是命令行 `synapse-setup`，`mac` 和 `app` 是两种窗口（macOS 原生的和 Tauri 的） |
| Synapse MCP 和终端智能体 | `src`、`bin`、`agent`、`skills` | 上游早先的用法，上游已不再更新：`synapse-mcp` 让电脑上的 AI 客户端（Claude Code、Codex 等）操作 iPhone 或模拟器，`synapse` 命令在终端、iMessage 或 Telegram 里接任务。见 [docs/synapse-mcp.md](docs/synapse-mcp.md) |
| 中继和代理模块 | `deploy/` | 部署到自己 Cloudflare 账户的中继（`cf-relay`），代理应用用的回环模块（`proxy-modules`） |

`PokiCore`、`PokiLauncher` 这些是从上游继承的标识符，只是代码里的名字，界面上不会出现。保留它们是为了以后还能合并上游的改动，完整的说明见[还写着 Poki 的地方](#还写着-poki-的地方)。

## 和 Poki 相比改了什么

- **名字和标识。** 每个部分都叫 Synapse。应用的 Bundle ID 是 `com.jettzhang.synapse`，App Group 是 `group.com.jettzhang.synapse`，三种界面语言（英文、简体中文、繁体中文）的文案都已改过。电脑上的程序是 Synapse Setup、`synapse-setup`、`synapse-mcp` 和 `synapse`；模型调用的工具是 `ask_synapse`、`open_synapse`；环境变量是 `SYNAPSE_…`；打开应用的链接是 `synapse://`；各部分之间交换的文件和协议的标识是 `synapse.…`。
- **图形。** Poki 的小熊和图标不在 AGPL 的授权范围内，已全部移除。Synapse 的标志是一个带环的核心，完全由代码画出，会随状态变色：工作时青色，等你时琥珀色，完成时绿色，出错时红色。应用图标和桌面图标都由同一段绘图代码生成。
- **界面。** 每个界面都换成了控制台风格，见下一节。应用只有深色外观，“外观”设置已移除。
- **工具。** `scripts/fork/rebrand.py` 给整个仓库改名（文字、文件名、包名、链接），并检查有没有漏掉的；`scripts/fork/make-icons.sh` 重画桌面图标；`native/ios-app/scripts/dev-sim.sh` 和 `dev-shots.sh` 在模拟器上构建并给每个主要界面截图。

## 控制台风格

所有界面都由下面这几样东西拼成。新界面应当用它们，不要在视图里写颜色值。

| 是什么 | 在哪里 | 说明 |
| --- | --- | --- |
| 颜色表 `Palette` | `native/ios-app/Shared/SynapsePalette.swift` | 接近黑色的底，一种青色信号色，加上琥珀、绿、红三种状态色 |
| 用途名 `Tint` | `native/ios-app/Synapse/App/Theme.swift` | 给每种颜色起一个说明用途的名字。青、绿、红色块上的字用 `Tint.onBright`（墨色），白字在上面看不清 |
| 形状 `CutCorner` | `native/ios-app/Shared/CutCorner.swift` | 左上和右下两个角被切掉。四种大小：`.chip`、`.key`、`.button`、`.card` |
| 面板、列表、背景 | `native/ios-app/Synapse/App/Console.swift` | `consoleSurface` 画面板，`ConsoleList` 和 `ConsoleForm` 代替系统列表，`ConsoleBackdrop` 是带网格和青色底光的页面背景 |
| 字体 | `native/ios-app/Shared/ProminentFont.swift` | 标题、数值、时间用系统等宽字体，正文用系统字体。不再打包 Geist |
| 按钮 | `native/ios-app/Synapse/Chat/TaskCard.swift` | `SolidButtonStyle`（主要操作，`.synapse` 是青底墨字）和 `QuietButtonStyle`（次要操作） |

`SynapseTests/ConsoleThemeTests.swift` 检查这些规则：亮色块上的墨色字、深色底上的文字都达到 4.5 的对比度，切角形状不会超出自己的边框。

## 构建和运行

需要一台装有 Xcode 26 或更新版本的 Mac，以及 [mise](https://mise.jdx.dev)（它按 `mise.toml` 安装 Rust 和 XcodeGen）。

```sh
mise install

# xcode-select -p 指向的不是 Xcode 时，先让这个终端里的 xcrun 用 Xcode
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer

# 建一台专用的模拟器，只需做一次。可用的机型见 xcrun simctl list devicetypes
mkdir -p build
xcrun simctl create "Synapse Dev" "iPhone 18 Pro" > build/sim-udid

# 构建并装进模拟器。第一次要下载依赖、编译 Rust，会慢一些；之后大约 20 秒
native/ios-app/scripts/dev-sim.sh

# 启动应用，再打开模拟器的窗口
xcrun simctl launch "$(cat build/sim-udid)" com.jettzhang.synapse
open -a DeviceHub   # Xcode 27；Xcode 26 是 open -a Simulator
```

Xcode 27 里没有 Simulator 这个应用了，模拟器的画面在 Device Hub 里，按名字找 Synapse Dev。不开窗口也能看到画面：`xcrun simctl io "$(cat build/sim-udid)" screenshot build/now.png`。

模拟器上没有真实的开发者服务，所以应用不会真的去操作别的应用。想看各种状态下的界面，用启动参数打开示例场景：

```sh
xcrun simctl launch "$(cat build/sim-udid)" com.jettzhang.synapse -pokiScreen chat -pokiChat working
```

`-pokiChat` 可以是 `empty`、`working`、`approval`、`handoff`、`approved`、`failed`；`-pokiScreen` 还可以是 `details`（设置）、`setup`、`voice`、`welcome` 等，完整的列表在 [native/ios-app/README.md](native/ios-app/README.md)。加上 `-AppleLanguages '(zh-Hans)'` 可以看中文界面。

给每个主要界面截一张图，改完界面后用来检查：

```sh
native/ios-app/scripts/dev-shots.sh build/shots
```

### 装到真机

```sh
# 真机用的 PokiLauncher 库。dev-sim.sh 只建模拟器的那一份；
# 少了这一份，Xcode 在链接时报 Library 'poki_launcher' not found
native/launcher/fetch-idevice.sh
CARGO_TARGET_DIR=native/launcher/target mise exec -- cargo build --release --locked \
  --target aarch64-apple-ios --manifest-path native/launcher/Cargo.toml

open native/ios-app/Synapse.xcodeproj
```

在 Xcode 的 Signing & Capabilities 里给 Synapse、SynapseWidgets 和 SynapseTunnel 选自己的 Team，运行目标选手机，然后运行。工程文件是 XcodeGen 生成的，`dev-sim.sh` 每次都会重新生成它，在 Xcode 里选的 Team 随之清空，要再选一次。

验证过的只到这里：真机版本在不签名时能构建通过。装到手机上之后的步骤还没有验证过。应用需要用你自己的 Apple 账户签名：付费开发者账户用 `native/ios-app/project.yml`；免费账户不能使用网络扩展，要用 `native/ios-app/project-external.yml`，并在手机上另装一个能把 `10.7.0.1` 连回本机的 VPN 应用（例如 LocalDevVPN）。免费账户的签名 7 天后过期。细节见 [native/ios-app/README.md](native/ios-app/README.md)。

## 测试

```sh
# 应用要先装进模拟器（dev-sim.sh），再给它定位权限：有的测试假定已经有了
xcrun simctl privacy "$(cat build/sim-udid)" grant location-always com.jettzhang.synapse

mise exec -- xcodegen generate --quiet --spec native/ios-app/project.yml
xcodebuild test -project native/ios-app/Synapse.xcodeproj -scheme Synapse -configuration Debug \
  -destination "id=$(cat build/sim-udid)" -derivedDataPath build/sim ARCHS=arm64 \
  CODE_SIGNING_ALLOWED=YES CODE_SIGN_IDENTITY=- CODE_SIGN_STYLE=Manual DEVELOPMENT_TEAM= PROVISIONING_PROFILE_SPECIFIER=
```

只跑一个测试类时加上 `-only-testing:SynapseTests/ConsoleThemeTests`。签名用的是临时签名（`-`），不需要 Apple 账户；不签名的话钥匙串用不了，会多失败一个用例。

138 个用例里有 10 个会失败。这 10 个在没有改动过的上游代码上也失败（当时没有签名、没有给定位权限，一共失败 13 个），不是这个 fork 的改动造成的：

| 用例 | 看到的错误 |
| --- | --- |
| `AppNamePresentationTests`（1 个）、`ChatHarnessTests.testTheFinishedTaskAnswersWithTheRequestedFacts` | `Not authorized for performing UI testing actions`：这种跑法下测试不能截图 |
| `MessageMarkdownTests`（4 个） | `The test conversation did not become accessible` |
| `InProcessPasscodeTests`（3 个） | 等待超时，或断言不成立 |
| `ChatHarnessTests.testThePromptNamesOnlyToolsTheModelHas` | 提示词里提到了 `ask_user`，但没有把它提供给模型 |

上游在 CI 里用的是另一种跑法，`native/ios-app/scripts/app-tests.sh`：把测试包注入应用，而不经过 `xcodebuild test`。这个脚本依赖 GNU 的 `timeout` 命令，macOS 默认没有，所以它在这个 fork 里还没有跑通过，上面这 10 个用例在那种跑法下是否通过也还不知道。

### 其他部分的测试

iPhone 应用之外的部分各有各的测试。给整个仓库改名之前和之后各跑了一遍，除了第一行，结果都一样：

| 部分 | 命令 | 结果 |
| --- | --- | --- |
| MCP 服务和它的工具 | `npm test` | 314 个都通过。改名前有 4 个失败，它们找的是 `native/ios-app/Poki/…`，这个目录早先已经改叫 `Synapse` |
| 终端智能体 | `cd agent && node --test test/<文件>`，一次一个文件 | 21 个测试文件里 19 个通过（54 个用例）。`opening.test.mjs` 和 `step-timeout-cli.test.mjs` 在这台机器上等 4 分钟也跑不完，改名前也一样，原因还没查。所以 `node --test test/*.test.mjs` 一起跑时不会自己结束 |
| 中继 | `cd deploy/cf-relay && npm test` | 14 个都通过 |
| Setup 的核心、命令行和桥 | `cd desktop && SYNAPSE_SETUP_FILE_SECRETS=1 cargo test -p synapse-setup-core -p synapse-setup-cli -p synapse-setup-bridge` | 48 个都通过 |
| Setup 的窗口 | `cd desktop/mac && swift build`，`cd desktop/app && npm run build` | 都能构建 |
| PokiLauncher | `cd native/launcher && CARGO_TARGET_DIR="$PWD/target" cargo test` | 19 个单元测试通过。`tests/soak.rs` 的 3 个失败（`AddrNotAvailable`）：它们要绑定 `127.0.0.1` 以外的回环地址，macOS 默认没有 |
| PokiCore、PokiLoopback | `cd native/ios/PokiCore && swift test`，`cd native/ios/PokiLoopback && swift test` | 256 个和 4 个，都通过 |

跑这些之前要先装好依赖：各目录里 `npm ci`，`native/launcher/fetch-idevice.sh`，以及 `npm test` 要用的原生助手。原生助手本该由 `./bin/setup` 准备，但它要求装有 ffmpeg，这台机器上没有，所以只做了它其中的两步：按 `bin/setup` 里写的版本把 idevice 克隆到 `.deps/idevice` 并编译，再跑 `npm run build:native`。`./bin/setup` 本身没有跑过。

## 还没验证和还没发布的部分

改名是用 `scripts/fork/rebrand.py` 对整个仓库做的：文字、文件名、包名、命令和链接。上一节是能在这台 Mac 上验证的部分。下面这些还没做：

| 部分 | 位置 | 现状 |
| --- | --- | --- |
| Synapse Setup | `desktop/` | 能构建，核心的测试通过。窗口还是上游的蓝色外观，没有换成控制台风格。还没有用它给真机装过应用 |
| Synapse MCP 和终端智能体 | `src`、`agent`、`bin`、`skills`、`test` | 测试结果和改名前一样。没有连真机或模拟器实际用过 |
| 发布和 CI | `.github`、`scripts/release`、`deploy` | 还是上游那套发布流程，只是换了名字。它需要的签名密钥、存储桶和域名都没有为这个项目配置；仓库的 GitHub Actions 是关着的，这些流程一次也没有跑过。配置好之前不要打开 |
| Runner 路径 | `native/ios-runner` | 显示名是 Synapse Runner，图标用 Setup 的图标。给 WebDriverAgent 的补丁在仓库固定的那个版本上能打上，Runner 本身没有构建过 |
| 文档 | `docs/`、`CONTRIBUTING.md`、`SECURITY.md`、`INSTALL-IPHONE.md`、`CODE_OF_CONDUCT.md`、各目录的 README | 上游的文档，改了名字和链接。它们写的是一个已经发布的产品：下载安装包、应用内更新、别人部署好的中继。这些 Synapse 都还没有 |

还有几处需要知道：

- **没有发布过任何版本。** `config/release-source.json` 是空的，这个仓库在 GitHub 上也没有 release。应用和 Setup 检查更新时只会提示没有发布来源；`bin/install-iphone.mjs` 和 MCP 的更新检查改名后查的是这个仓库的 release，不再是 Poki 的，所以什么也找不到。文档里“下载 Synapse Setup”“安装包”这类步骤现在走不通，只能从源码构建。
- **各部分要用同一份代码构建。** 改名也改了各部分之间约定的名字：配对文件 `synapse-hello.json`、协议标识 `synapse.hello/1`、链接 `synapse://`、请求头 `x-synapse-mcp-session`、环境变量 `SYNAPSE_…`、电脑上的数据目录（如 `~/Library/Application Support/SynapseMCP`）。所以 Synapse 的任何一部分都不能和 Poki 的对应部分搭配使用，Poki 留下的文件和设置 Synapse 也不认。
- **代理模块从这个仓库下载。** `native/ios-app/Synapse/Loopback/ProxyApps.swift` 里的地址是这个仓库 `main` 分支的 `deploy/proxy-modules/`。仓库改名或搬走之后要跟着改。
- **标识符是占位的。** `com.jettzhang.synapse` 是按本机用户名取的，仓库地址 `Nevermore130/synapse` 也写进了很多文件。要换的话，在整个仓库里替换这两个字符串，包括 `scripts/fork/rebrand.py` 开头的 `APP_IDENTIFIER` 和 `FORK_REPOSITORY`。

### 还写着 Poki 的地方

改名之后，仓库里还有这几类地方写着 Poki，都是有意留下的。`scripts/fork/rebrand.py` 开头列着完整的规则。

- **代码里的标识符。** `PokiCore`、`PokiLauncher`、`pokiScreen`、`poki_launcher`、枚举里的 `.poki` 等。用的人看不到它们；改掉的话，以后每次合并上游都会在这些行上冲突。其中有一些还是应用写进已保存对话里的值。
- **上游自己的记录。** `CHANGELOG.md`、`HANDOFF.md`、`docs/HANDOFF-standalone.md`、两份 `NOTE-FOR-…md`、`agent/SOURCES.md`、`third_party/` 和各处的许可文本。它们记的是 Poki 做过的事，内容和上游的一样。
- **指向上游的引用。** 上游 issue 和 PR 的链接，上游的其他仓库（`poki-remote`、`poki-for-linux`、`poki-for-windows`）和域名 `poki.bot`。
- **说明来历的文档。** 这份 README、`AGENTS.md`、`BRAND.md`、`THIRD_PARTY_NOTICES.md` 和 `docs/images/NOTICE.md`。
- **补丁文件里原有的行。** 补丁里只有它新增的行改了名（现在只有 `native/ios-runner/patches/wda-synapse-runner.patch` 有这样的行），其余的行要和被打补丁的代码对得上。

## 合并上游的改动

```sh
git fetch upstream && git merge upstream/main
# 先删掉合并带进来的 Poki 图形（Bear/、ActivityBears/、docs/images/poki-*），
# 再跑下面的脚本：它连文件名一起改，不先删就会把这些图也改名
scripts/fork/rebrand.py            # 给新进来的内容改名
scripts/fork/rebrand.py --check    # 确认没有漏掉的
```

会有冲突的地方：这个 fork 重画过的文件（`Theme.swift`、对话、任务卡片、设置），根目录的文档，以及带着名字、上游后来又改过的那些行。一个文件如果在这个 fork 里只是被改了名，冲突时取上游的版本，再跑一遍脚本就行。到现在还没有合并过一次上游，这个办法没有实际试过。

## 许可和致谢

代码以 [AGPL-3.0-only](LICENSE) 授权，这个 fork 的改动也是。如果你分发它，或者把它作为网络服务提供给别人用，就必须按同样的许可公开你的源代码。

Synapse 的绝大部分代码来自 Poki：Copyright (c) 2026 Joseph Zhou (周瑟夫) and contributors。贡献者名单见[上游的 README](https://github.com/JosssphZhou/poki#readme)。Poki 的名字、小熊和图标属于上游，不随代码授权，这个 fork 里没有它们，见 [BRAND.md](BRAND.md)。第三方代码和素材各自的许可见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。
