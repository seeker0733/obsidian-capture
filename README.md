# obsidian-capture

> Claude Code skill：把会话内容/讨论结论**一键采集进 Obsidian vault**。

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Platform: macOS](https://img.shields.io/badge/Platform-macOS%20%7C%20Linux-blue.svg)](#)
[![Shellcheck](https://img.shields.io/badge/Shellcheck-passing-brightgreen.svg)](.github/workflows/ci.yml)
[![Version](https://img.shields.io/badge/Version-v0.1.0-purple.svg)](https://github.com/seeker0733/obsidian-capture/releases/tag/v0.1.0)

`obsidian-capture` 是一个 Claude Code 的 skill。当你对 Claude 说「把 xxx 输出到 Obsidian」「总结这段会话存成笔记」，它会自动触发，把内容写成一篇带 frontmatter 和 `[[双链]]` 的 markdown 笔记，存进你的 Obsidian vault。

---

## 这是什么

Claude Code 的 skill 是「可复用的能力包」。这个 skill 固化了**写入 Obsidian 的完整流程**：

- **自动定位 vault** —— 脚本读 Obsidian 的配置文件，找到你当前打开的库，不用每次手动找。
- **自动命名** —— 按 `YYYY-MM-DD-<主题>.md` 生成文件名，重名自动加后缀，不覆盖。
- **自动加 frontmatter** —— 标题、日期、标签，Obsidian 的属性和检索直接可用。
- **自动建双链** —— 用 `[[笔记名]]` 关联到相关笔记，织入你的知识网。
- **内容完全动态** —— 写什么是你每次说的，skill 只负责「怎么写好」，不预设内容。

## 核心设计理念

> **内容动态，流程固定。目录不纠结，组织靠标签和双链。**

| 维度 | 做法 | 原因 |
|---|---|---|
| **内容** | 来自用户请求，原样写入，不重新总结 | 用户要什么就存什么 |
| **流程** | skill 固化（定位/命名/模板/落盘） | 每次都一样的部分，才值得固化 |
| **目录** | 默认写 vault 根目录，不做激进分类 | Obsidian 组织不靠物理目录 |
| **组织** | `#标签` + `[[双链]]` | 笔记放哪都能被检索、关联 |

## 安装

### 方式一：clone（推荐）

```bash
git clone https://github.com/seeker0733/obsidian-capture.git
# 把 skill 软链或复制到你的全局 skills 目录
mkdir -p ~/.claude/skills
ln -s "$(pwd)/obsidian-capture/skills/obsidian-capture" ~/.claude/skills/obsidian-capture
```

### 方式二：直接复制

```bash
git clone https://github.com/seeker0733/obsidian-capture.git
cp -r obsidian-capture/skills/obsidian-capture ~/.claude/skills/
```

### 方式三：项目级（只在某个项目用）

```bash
git clone https://github.com/seeker0733/obsidian-capture.git
mkdir -p /path/to/your/project/.claude/skills
cp -r obsidian-capture/skills/obsidian-capture /path/to/your/project/.claude/skills/
```

> **要求**：macOS 或 Linux。需要 `python3`（用于解析 Obsidian 配置）。Windows 未适配。

## 使用

安装后，在 Claude Code 里对 Claude 说：

```
把这段讨论总结写入 Obsidian
总结这次会话到 Obsidian，标题：商汤模型对比
把下面的内容存成笔记：<你的内容>
```

Claude 会自动调用本 skill，完成定位 → 命名 → 写入，并回报**笔记的绝对路径**。

### 可选参数

| 你想要 | 说 |
|---|---|
| 指定标题 | `... 标题：xxx` |
| 指定文件名 | `... 文件名：2026-12-31-商汤对比.md` |
| 指定标签 | `... 标签：[AI, 商汤]` |
| 关联到某笔记 | `... 关联到 [[ai杂记]]` |
| 写到子目录 | `... 目录：AI笔记` |

## 工作原理

```
你说"把 xxx 写入 Obsidian"
        │
        ▼
skill 自动触发 ──► scripts/find-vault.sh 定位 vault（读 obsidian.json）
        │
        ▼
   生成文件名 + frontmatter + [[双链]]
        │
        ▼
   写入 {{vault}}/{{文件名}}.md ──► 回报绝对路径
```

**vault 定位优先级**：
1. `$OBSIDIAN_VAULT` 环境变量（用户显式指定）
2. `obsidian.json` 里 `open: true` 的库
3. `obsidian.json` 里任意一个库
4. 都找不到 → 明确报错，提示用户设置 `OBSIDIAN_VAULT`（**不硬编码猜测**）

## 目录结构

```
obsidian-capture/
├── README.md                    # 本文件
├── LICENSE                      # MIT
├── skills/
│   └── obsidian-capture/
│       ├── SKILL.md             # skill 定义：触发词 + 流程指令
│       └── scripts/
│           └── find-vault.sh    # 自动定位 vault 的脚本
└── examples/
    └── 示例笔记.md              # 生成结果长什么样
```

## 常见问题

**skill 没有自动触发？**
- 重启 Claude Code 后新会话才会加载 skill。
- 用 `/obsidian-capture` 手动调用试试。

**脚本找不到我的 vault？**
- 设置环境变量 `OBSIDIAN_VAULT=/路径/到/vault`，例如 `export OBSIDIAN_VAULT="$HOME/Documents/MyVault"`。
- 脚本不会硬编码猜测路径，找不到时会在 `stderr` 报错并提示你设置该变量。

**会覆盖已有笔记吗？**
- 不会。文件名冲突时自动加 `-2`、`-3` 后缀。

**写到哪里？**
- 默认 vault 根目录。Obsidian 靠标签和双链组织，物理目录不重要。

## License

MIT © seeker0733
