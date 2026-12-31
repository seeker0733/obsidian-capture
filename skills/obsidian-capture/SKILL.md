---
name: obsidian-capture
description: 把当前会话内容或总结一键采集/写入 Obsidian vault。当用户说"把 xxx 写入/保存到 Obsidian"、"总结这段会话到 Obsidian"、"存成笔记"、"capture to obsidian" 等类似意图时使用。
---

# Obsidian Capture

把用户在会话中提供的**动态内容**（某段文字、当前选中文本、本次对话的总结/结论），按固定流程写入 Obsidian vault，并自动添加 frontmatter 和 `[[双链]]` 关联。

## 核心原则

- **内容动态**：写什么，来自用户的请求、选中的文本、或本次对话的总结。skill 不预设内容。
- **流程固定**：怎么定位 vault、怎么命名、怎么加 frontmatter、怎么建双链 —— 这些是本 skill 固化的部分。
- **目录不纠结**：Obsidian 的组织靠 `#标签` 和 `[[双链]]`，不靠物理目录。默认写 vault 根目录（或 `Inbox`），不做激进的子目录自动分类。

## 触发条件

出现以下任一意图时，调用本 skill：

- 「把 xxx 输出/写入/保存/存到 Obsidian」
- 「总结这段会话到 Obsidian」「把讨论结论记成笔记」
- 「capture / save / note to obsidian」
- 用户明确提到「Obsidian」并要求做记录

## 执行流程

### 1. 定位 Obsidian vault

运行 `scripts/find-vault.sh`（或直接执行其逻辑）。脚本会：

1. 读取 `~/Library/Application Support/obsidian/obsidian.json`
2. 取 `vaults` 中 `open: true`（或最近使用）的那个 vault 路径
3. 找不到配置时，向用户询问 vault 路径（提示设置 `OBSIDIAN_VAULT` 环境变量），**不硬编码猜测**
4. 找到后 `echo` 输出 vault 根目录绝对路径

如果脚本输出为空或报错，向用户说明并询问 vault 路径，**不要静默猜测**。

### 2. 确定文件名

- 生成规则：`YYYY-MM-DD-<主题>.md`
- `<主题>`：从内容标题或用户指定主题中提取，用 kebab-case（小写、空格换 `-`），去掉路径非法字符。
- 若文件名已存在，追加数字后缀 `-2`、`-3`，避免覆盖。
- 用户显式指定文件名/路径时，优先采用用户的。

### 3. 生成笔记内容

按以下模板组装 markdown（内容 `{{CONTENT}}` 来自用户请求，原样保留，不重新总结）：

```markdown
---
title: {{标题}}
date: {{YYYY-MM-DD}}
tags: [{{标签}}]
---

# {{标题}}

{{CONTENT}}
```

- `{{标签}}`：用户未指定时，用 `obsidian-capture` 作为默认标签。
- 若内容本身是完整 markdown（含 frontmatter），直接采用内容，跳过模板封装。

### 4. 双链关联（wikilink）

在笔记正文末尾（或用户指定的相关笔记名）追加 `[[相关笔记]]` 双链：

- 若用户提到「关联到 xx」「链接 xx」，则加上 `[[xx]]`。
- 否则在内容末尾追加一行 `[[ai杂记]]` 之类已有笔记的双链（若存在）。
- 双链是**笔记名匹配**，不是文件路径，重命名/移动不失效。

### 5. 写入并回报

- 写入 `{{vault}}/{{文件名}}`
- 确认写入成功，向用户回报：**绝对路径 + 文件预览（前几行）**
- 提示用户 Obsidian 会自动检测到新笔记（当前打开的是该 vault 时）

## 注意事项

- 只做「采集/写入」，**不修改用户已有的 Obsidian 笔记**。
- 覆盖前必须确认文件不存在（已做重名规避）。
- 不硬编码 vault 路径到 SKILL.md 正文 —— 用脚本定位，vault 搬家也能跟上。
- 若用户内容含敏感信息，仅按用户意图写入本地 vault，不推送到任何外部服务。

## 相关

- 安装与配置详见仓库 `README.md`
