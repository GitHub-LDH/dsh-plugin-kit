# dsh-plugin-kit

面向 **DeepSeek Harness 0.4.0-rc.2** 的离线插件包集：Deep PTC 模式、OPS、Claude Code 预设及 Claude 预设的兼容补丁。所有插件以 `.tgz` 形式随仓库提供，**无需访问 npm 或 GitHub** 即可在受限网络的电脑上安装。

> 本仓库只包含插件本体、必需运行时依赖及其许可证，不包含任何个人 profile 配置、模型/账号/API 密钥、会话记录或 token/cookie。

## 包含内容

| 插件 | 版本 | 运行时依赖 | 上游来源 | 许可证 |
| --- | --- | --- | --- | --- |
| `dsh-deep-ptc-mode` | 3.7.0 | `js-yaml` 4.3.2（已捆绑在 tarball 内） | https://github.com/lishize20040802-rgb/dsh-deep-ptc-mode | MIT |
| `dsh-ops` | 0.5.13 | `semver` 7.8.6（已捆绑在 tarball 内） | https://github.com/T-Auto/dsh-ops | MIT |
| `dsh-claude-preset` | 1.0.4 | 无运行时依赖；`@deepseek-ai/*` peer 依赖由 DSH 宿主提供 | https://github.com/killher1/dsh-claude-preset | MIT |
| `@local/dsh-claude-preset-compat` | 1.0.0 | 无 | 由 `dsh-claude-preset` 1.0.4 的 `cordis.patch.yml` 派生，适配 DSH 0.4.0-rc.2 | MIT |

四个 tarball 位于 [`tarballs/`](tarballs)，校验值见 [`tarballs/SHA256SUMS.txt`](tarballs/SHA256SUMS.txt)。许可证副本在 [`licenses/`](licenses)，详细来源与改动见 [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md)。

## 环境要求

- **DeepSeek Harness 0.4.0-rc.2**（安装脚本会精确比较 `dsh --version`，其他版本会被拒绝；未验证其他版本）。
- Windows 10/11 或 macOS/Linux 之一。`dsh-ops` 的 tarball 已包含各平台运行时；`dsh-deep-ptc-mode` 的 npm `engines` 要求 Node `^24.22.3 || >=26.13.1`，DSH 0.4.0-rc.2 自带 Node 24.22.3。
- 安装时使用 **DSH 自带的 CLI**（`resources/runtime/cli/bin/dsh.cmd` 或对应可执行文件），不需要单独安装 pnpm，也不需要联网。
- 本仓库约 43 MB（主要是 `dsh-ops` 的多平台运行时 tarball）；复制整个目录到目标电脑即可（U 盘、共享盘或内网压缩包）。

## 安装（Windows）

> 开始前：先打开一次 DeepSeek Harness 桌面版，让它初始化默认的 `desktop` profile（如果从未打开过），然后**完全退出** DSH，安装期间不要运行它。如果目标 profile 尚未初始化，DSH 会报错要求先打开桌面版一次并退出；也可以先启动一次 DSH 再重试。

1. 把整个仓库目录复制到公司电脑，例如 `C:\dsh-plugin-kit`（至少需要 `install.ps1` 和 `tarballs/`）。
2. 找到 DSH 的 CLI，通常是 `<DeepSeek Harness 安装目录>\resources\runtime\cli\bin\dsh.cmd`。
3. 在本目录打开 PowerShell 并执行：

   ```powershell
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install.ps1 -DshCli "C:\path\to\DeepSeekHARNESS\resources\runtime\cli\bin\dsh.cmd"
   ```

   `-Profile` 默认 `desktop`；若使用其他 profile，追加 `-Profile 你的profile名`。若 `dsh.cmd` 已在 `PATH` 中，可省略 `-DshCli`；也可通过环境变量 `DSH_CLI` 传入路径。
4. 脚本会先核对四个 tarball 的 SHA-256，检查 DSH 版本为 0.4.0-rc.2，然后在离线模式下分两步安装：
   - 第 1 步：`dsh-claude-preset`、`dsh-deep-ptc-mode`、`dsh-ops`
   - 第 2 步：`@local/dsh-claude-preset-compat`（必须在 Claude 预设之后安装，才能覆盖其声明）
5. 安装完成后**完全退出并重新启动 DeepSeek Harness**。打开 设置 → 插件，确认四个插件已出现并启用；新建会话时，预设列表应出现 Deep PTC 与 Claude Code。

## 安装（macOS / Linux）

```bash
chmod +x ./install.sh
./install.sh --dsh-cli "/path/to/dsh" --profile desktop
```

`--dsh-cli` 可省略（若 `dsh` 在 `PATH` 中，或通过 `DSH_CLI` 环境变量指定）。脚本同样会检查 DSH 版本、用 `sha256sum` 或 `shasum` 校验 tarball，并以两步离线方式安装。

## 手动离线安装（等价命令）

> 顺序很重要：`@local/dsh-claude-preset-compat` 的补丁会完整替换 `preset-claude-code` 配置并移除 DSH 0.4.0-rc.2 中不存在的 `workflow-ptc`、`tool-workflow` 两行。若把它放在第一步，随后安装的 `dsh-claude-preset` 会再次覆盖它，导致兼容补丁失效。脚本已固定为两步；手动执行时也请保持该顺序。

Windows PowerShell（请替换 `$dsh`、`$kit` 为实际路径）：

```powershell
$dsh = "C:\path\to\DeepSeekHARNESS\resources\runtime\cli\bin\dsh.cmd"
$kit = "C:\dsh-plugin-kit\tarballs"
$common = @("plugin","--profile","desktop","add","--offline","--ignore-scripts","--registry=http://127.0.0.1:9")
& $dsh @common "$kit\dsh-claude-preset-1.0.4.tgz" "$kit\dsh-deep-ptc-mode-3.7.0.tgz" "$kit\dsh-ops-0.5.13.tgz"
& $dsh @common "$kit\local-dsh-claude-preset-compat-1.0.0.tgz"
```

macOS / Linux：

```bash
dsh plugin --profile desktop add --offline --ignore-scripts --registry=http://127.0.0.1:9 \
  ./tarballs/dsh-claude-preset-1.0.4.tgz ./tarballs/dsh-deep-ptc-mode-3.7.0.tgz ./tarballs/dsh-ops-0.5.13.tgz
dsh plugin --profile desktop add --offline --ignore-scripts --registry=http://127.0.0.1:9 \
  ./tarballs/local-dsh-claude-preset-compat-1.0.0.tgz
```

参数说明：`--offline` 禁止 pnpm 从网络取包；`--registry=http://127.0.0.1:9` 是一个本机不可达地址，让任何遗漏的网络请求立即失败而不是挂起或访问外网；`--ignore-scripts` 是因为这些包没有安装期脚本，避免执行不必要的生命周期脚本。

## 验证记录

以下检查在制作本仓库的 Windows 机器上完成，使用隔离的临时 `DSH_HOME` 与全新的 `offline-test` profile，并设置空 pnpm store、`--offline` 和不可达 registry（`http://127.0.0.1:9`）：

- 两步离线安装均退出码 0，pnpm 报告 **downloaded 0**（没有下载任何包）。
- 安装后的 `dsh.profile.bundles` 顺序为 `@deepseek-ai/dsh-base` → `dsh-claude-preset` → `dsh-deep-ptc-mode` → `dsh-ops` → `@local/dsh-claude-preset-compat`。
- `dsh-deep-ptc-mode` 包内 `node_modules/js-yaml` 解析为 4.3.2；`dsh-ops` 包内 `node_modules/semver` 解析为 7.8.6；安装树中无缺失依赖。
- `dsh --profile offline-test --dump-config` 退出码 0；合成配置包含 `# == dsh-claude-preset, patched by @local/dsh-claude-preset-compat`、`preset-claude-code`、`claude-code-prompt`、`deep-ptc-settings`、`dsh-ops`，且 `workflow-ptc` 与 `tool-workflow` 出现次数均为 0。
- `install.ps1` 已在 Windows PowerShell 5.1（通过 `powershell.exe -NoProfile -ExecutionPolicy Bypass -File`）下实测完成上述两步离线安装并退出码 0；`install.sh` 已在 Windows 的 Git Bash 中实测通过。`install.sh` 尚未在真实的 Linux/macOS 主机上实际运行。
- 所有安装与验证命令都只在临时 `DSH_HOME` 中执行，没有改动当前个人 profile 的插件。

> 注意：本仓库仅针对 DSH 0.4.0-rc.2 制作并验证。DSH 升级后，请改用与新版匹配的上游 `dsh-claude-preset`，或重新评估兼容补丁是否仍需要。

## 目录结构

```text
dsh-plugin-kit/
├─ install.ps1              # Windows PowerShell 5.1+ 离线安装脚本
├─ install.sh               # macOS/Linux 离线安装脚本
├─ tarballs/                # 四个插件 tarball 及 SHA256SUMS.txt
├─ licenses/                # 各组件许可证与附加声明（含 dsh-ops/licenses/）
├─ THIRD_PARTY_NOTICES.md   # 第三方来源、版本、改动与许可证对应关系
├─ LICENSE                  # 本仓库脚本与文档的 MIT 许可证
└─ README.md
```

## 许可证

本仓库自己的安装脚本与文档采用 MIT 许可证（见 [`LICENSE`](LICENSE)）。`tarballs/` 内各组件保留各自的原许可证，详情见 [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md)。
