# knowledge-base-builder（知识库建设教练）

> **作者**：青棰（GitHub: [qingchui](https://github.com/qingchui)）｜**版本**：v1.0.0（基线 2026-12-28）｜**许可证**：[CC BY-NC-ND 4.0](LICENSE)（须署名、禁商用、禁演绎）
> **官方来源（唯一）**：<https://github.com/qingchui/knowledge-base-builder>｜**防伪验证**：见 [VERIFY.md](VERIFY.md)（哈希清单 + 作者 SSH 签名 + 签名 tag）

一个可以直接发给朋友的 **AI agent skill**：朋友把它喂给任意 AI agent 后，agent 会手把手带他（GitHub 零基础也没关系）建立自己的个人知识库，并实现跨机自动同步。全程中文、分阶段确认门禁、每步必验证。

## 怎么交给朋友

两种方式任选：

1. **发单文件**（最简单）：把 `knowledge-base-builder-单文件版.md` 整个发给朋友，让他把全文粘贴给他的 AI agent（或作为附件/规则文件导入）。任何能读长文本的 agent 都能用。
2. **发仓库链接 / Release 包**：朋友从官方仓库下载 zip（或 Release 附件），解压后 agent 从 `SKILL.md` 进入，按需加载 `references/`、`templates/`、`scripts/`（渐进式，省上下文）。

> 转发时请保留署名与许可证；收到来路不明的副本，先按 VERIFY.md 对照官方来源验证。

## 朋友拿到后怎么用

对 agent 说一句即可：

> 请按 knowledge-base-builder 这个 skill，手把手带我建立我自己的知识库和跨机同步。我没用过 GitHub，从零开始。

agent 会先摸底（几台电脑、什么工具、存什么），然后按阶段推进：GitHub 扫盲与建仓 → 知识库骨架 → 日常纪律 → 跨机同步 → 端到端验收 → 可选进阶（长任务接力 / 多工具共享 / 工作日志仓）。

## 目录结构

```
knowledge-base-builder/
├── SKILL.md                        # 主入口：教练流程、总纪律、阶段路线、验收清单
├── references/                     # 分阶段详细指导（agent 按需读取）
│   ├── 01-github扫盲与建仓.md
│   ├── 02-知识库建设标准.md
│   ├── 03-日常使用纪律.md
│   ├── 04-跨机同步.md
│   └── 05-进阶机制.md
├── templates/                      # 建库时落盘的模板（占位符由 agent 问用户后填）
│   ├── AGENTS.md.tpl / README.md.tpl / gitignore.tpl
│   └── sessions/                   # 长任务两文件 + INDEX + 工序
├── scripts/                        # Windows 脚本（UTF-8 带 BOM）
│   ├── sync-kb.ps1                 # 同步：pull --rebase + 领先则 push，不自动 commit
│   ├── register-sync-task.ps1      # 计划任务注册（每小时 + 登录触发，可重复执行）
│   ├── test-sync-failure.ps1       # 可观测性验收辅助（制造失败→验证日志→自动恢复）
│   └── build-single-file.ps1       # 维护用：重生成单文件版 + 哈希清单 + 签名
├── knowledge-base-builder-单文件版.md  # 合并快照（生成物，勿手改）
├── LICENSE                         # CC BY-NC-ND 4.0
├── VERIFY.md                       # 防伪验证指南
├── SHA256SUMS.txt / .sig           # 全文件哈希清单 + 作者 SSH 签名（生成物）
└── signing-key.pub / allowed_signers  # 作者公钥与验签配置
```

## 维护须知（作者向）

- **本仓库是唯一源**（公开仓）；`D:\个人项目` 总仓只留 README 指针，不存副本。
- 改动任何内容后：跑 `scripts/build-single-file.ps1` 重新生成单文件版与哈希清单（需作者私钥才能重签名）→ 提交（自动签名）→ 打新签名 tag（如 v1.1.0）→ 推送 → 更新 Release。
- **签名即防伪**：他人改动内容后无法产出有效签名；验证者按 VERIFY.md 一验便知。
- 内容基线：2026-12-28 首版，只含当前有效的最新口径；已脱敏（无个人信息 / 机器名 / 单位路径），自包含、不依赖任何外部私有仓库。
- 脚本按 **Windows** 编写（PowerShell + 计划任务）；其他系统需另行适配。
