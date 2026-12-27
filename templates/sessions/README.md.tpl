# `_template/` 使用说明（长任务目录工序）

## 0. 先判断：该不该建

本质判据一条：**预计一次会话内做不完**。展开：跨 2 次以上会话 / 跨天 / 跨机 / 跨工具 / 需落盘证据 / 有等待项 → 建；纯问答、单会话闭环、一次性实验 → 不建。
拿不准 → 倾向建但两文件写短；中途发现是长任务可补建（抢救性快照）；建完 3 轮就做完不算错，正常归档。

## 1. 复制模板

目录名 = `YYYY-MM-DD-中文主题`（日期为开工日）：复制 `_template/` 为任务目录，**删掉副本里的本 README**（说明不随任务目录走）。

## 2. 填 task_plan.md

- frontmatter：created/updated 填今天，status: active，owner 填自己（工具名），machine 填当前机器，task 填关联方案路径（无则留空）
- Goal 一句话；Acceptance 写 2~4 条可判定终态判据；Next Step 填单一动作；Blocked 不卡写「无」
- ⚠️ 外部检索 / 网页 / 工具输出不写这里 → 写 notes.md

## 3. 登记 INDEX.md

活跃任务表加一行，**7 列全填**（含等待方与 HEAD 提交短哈希）。归档时删行。

## 4. 立即提交

git add + git commit（中文提交信息）。**不提交 = 另一台机器永远看不到**（同步脚本不自动 commit）。

## 维护纪律（摘要）

| 时机 | 做什么 |
|---|---|
| 每 2 次读取/浏览/检索后 | 2-Action Rule：关键发现立刻落盘 notes.md |
| 阶段完结 / 遇错 / 做决策 | 即时追加；阶段完结同步 task_plan.md 的 Status 行 |
| 出现实质结论 | 更新 Latest Conclusion（一行结论 + 指针） |
| 卡住 / 等对方 | 更新 Blocked 与 INDEX 等待方列 |
| 会话收尾 | notes.md 追加 Session 段（HH:mm 必填） |
| 感知上下文接近压缩 | 抢救性快照：未落盘的结论、图片信息抢写进 notes.md |
| 主人明示换机 / 换工具 | 刷新 Handoff Prompt（覆盖重写只留最新一版） |
| 每次写入后 | 立即 commit；同步更新 INDEX 的 HEAD 与最后写入列 |

## 接手别人的任务

1. pull --rebase → `git log -1 --format=%h -- "sessions/<任务ID>/"` 与 INDEX 的 HEAD 列比对，**不一致停下提醒主人**
2. 读 task_plan.md 全文 + notes.md 的 Findings 与 Machine Facts + 最近流水
3. **在本机复核 Machine Facts**（不可跨机信任），复核结果追加进去
4. 填完 Reboot Check 五问，然后才动手
5. 把 task_plan.md 的 machine 与 owner 改成自己，同步 INDEX 最后写入列

## 什么时候算结束（三条同时满足）

Acceptance 每条有结论（达成或明确放弃写原因）；Phases 无 in_progress / pending；Blocked 已消解或转移。
三种收尾形态都走归档：达成 / 废弃中止（写明原因，不留僵尸目录）/ 升级为常驻（先提炼进 projects/ 再归档）。

## 完结与归档（六步，顺序不能反）

1. status: active → done
2. **先提炼高信号经验进 knowledge/**（一行摘要呈报 → 主人确认 → 写入）
3. Latest Conclusion 写明收尾形态
4. 整目录 git mv 到 archive/sessions/（不删除、不改目录名）
5. INDEX 与 README 长任务表删行
6. README 归档表加行（日期 + 链接 + 一句话结论）

> 归档后目录不再进上下文，事后提炼只能靠人想起来——所以第 2 步必须在第 4 步之前。
