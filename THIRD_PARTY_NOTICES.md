# 第三方组件与许可证声明

本仓库的 `tarballs/` 目录分发以下第三方软件包。它们各自保留原许可证；根目录 `LICENSE` 只适用于本仓库自己的安装脚本与文档，不改变下列组件的许可证。

| 组件 | 版本 | 许可证 | 上游项目 | 许可证副本 |
| --- | --- | --- | --- | --- |
| `dsh-deep-ptc-mode` | 3.7.0 | MIT | https://github.com/lishize20040802-rgb/dsh-deep-ptc-mode | `licenses/dsh-deep-ptc-mode.LICENSE` |
| `dsh-ops` | 0.5.13 | MIT | https://github.com/T-Auto/dsh-ops | `licenses/dsh-ops.LICENSE`、`licenses/dsh-ops.NOTICE` 及 `licenses/dsh-ops/` 下的完整声明 |
| `dsh-claude-preset` | 1.0.4 | MIT | https://github.com/killher1/dsh-claude-preset | `licenses/dsh-claude-preset.LICENSE` |
| `@local/dsh-claude-preset-compat` | 1.0.0 | MIT | 派生自 `dsh-claude-preset` 1.0.4 的 `cordis.patch.yml` | `licenses/dsh-claude-preset-compat.LICENSE` |

## 随 tarball 捆绑的运行时依赖

| 组件 | 版本 | 许可证 | 上游项目 | 位置 |
| --- | --- | --- | --- | --- |
| `js-yaml` | 4.3.2 | MIT | https://github.com/nodeca/js-yaml | 位于 `dsh-deep-ptc-mode-3.7.0.tgz` 内的 `node_modules/js-yaml/`；副本见 `licenses/js-yaml.LICENSE` |
| `semver` | 7.8.6 | ISC | https://github.com/npm/node-semver | 位于 `dsh-ops-0.5.13.tgz` 内的 `node_modules/semver/`；副本见 `licenses/semver.LICENSE` |

`dsh-ops` 的 tarball 还附带 `LICENSE`、`NOTICE` 及 `licenses/` 目录中的第三方声明（包括 DeepSeek Harness、fastctx 及各平台索引组件的声明）；它们已原样保留在 tarball 中，并复制到本仓库的 `licenses/dsh-ops/`。

`dsh-claude-preset` 在 `peerDependencies` 中把 `@deepseek-ai/dsh-agent-preset` 和 `@deepseek-ai/dsh-compaction-basic` 声明为可选，它们由 DeepSeek Harness 宿主提供，本仓库不分发。

## 打包说明与改动

- `dsh-deep-ptc-mode`：上游包内容未改动，仅加入 `bundledDependencies: ["js-yaml"]` 并把 `js-yaml` 4.3.2 放入包内 `node_modules/`，使离线安装不依赖 npm。上游 `package.json` 声明的运行时依赖就是 `js-yaml`。
- `dsh-ops`：上游包内容未改动，仅加入 `bundledDependencies: ["semver"]` 并把 `semver` 7.8.6 放入包内 `node_modules/`。上游 `package.json` 声明的运行时依赖就是 `semver`。
- `dsh-claude-preset`：与上游 1.0.4 发布内容一致，未改动。
- `@local/dsh-claude-preset-compat`：基于上游 `dsh-claude-preset` 1.0.4 的 `cordis.patch.yml` 制作，删除两条引用 DSH 0.4.0-rc.2 宿主未提供的 `workflow-ptc`、`tool-workflow` 插件的行，使 Claude 预设可在 DSH 0.4.0-rc.2 中加载；另补充了 LICENSE 和 README，并在 `package.json` 中移除 `private`、将 `files` 仅限定为 `cordis.patch.yml`、`LICENSE`、`README.md`。

本仓库不包含任何个人 profile 配置、模型/账号/API 密钥、会话记录或 token/cookie，也不包含 `dsh-context`、`billion-context`、`dsh-whale-widget`、Surfcore/QQ 桥接等其它插件。
