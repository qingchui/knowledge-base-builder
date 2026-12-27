# 阶段 1：GitHub 扫盲与建仓（Windows）

> **给 agent**：本阶段面向零基础用户。顺序是"概念 → 账号 → 装 Git → 身份 → 建仓 → 认证克隆 → 验证"。每一步先解释再操作，操作后当场验证。所有下载 / 注册 / 建仓动作先征得用户同意。用户已有账号或已装 Git 的，验证后跳过对应步骤。

## 一、概念扫盲（5 分钟，讲给用户听）

用"相册"类比串起来：

| 名词 | 大白话 | 类比 |
|---|---|---|
| Git | 装在你电脑上的"版本记录器"，给文件夹的每次变化拍快照 | 相册的拍摄功能 |
| 仓库（repository / repo） | 被 Git 管理的文件夹，带完整变化历史 | 一本相册 |
| 提交（commit） | 给当前变化拍一张快照，附一句说明；历史可随时回看 | 相册里的一页 |
| 远端（remote） | 放在网上的仓库副本，本文指 GitHub 上的那个 | 云端相册 |
| 推送（push） | 把本地新提交上传到远端 | 把新拍的照片上传云端 |
| 拉取（pull） | 把远端的新提交下载到本地 | 从云端下载别人拍的新照片 |
| 克隆（clone） | 把远端仓库完整下载到本地，建立关联 | 把整本云相册下载到电脑 |
| 冲突（conflict） | 两台电脑改了同一处，Git 不敢自作主张，请人来定 | 两个人改了同一页相册，需要商量 |
| 私有仓（Private） | 只有你自己（和你授权的人）能看到的仓库 | 仅自己可见的相册 |

**为什么选 Git + GitHub 私有仓**：纯文本天然适合版本管理；有完整历史可回滚；零额外软件依赖；GitHub 私有仓免费，就是"云端备份 + 跨机中转站"。知识库本身是纯 Markdown，GitHub 网页上直接就能阅读。

三条新手必知的规矩（先种下印象，后面阶段会展开）：
1. **改了文件要"提交"才算数**——Git 不会自动记录，不提交的内容换台电脑就看不到。
2. **推送和拉取是手动或脚本触发的**——不是实时网盘同步。
3. **敏感信息永远不进仓库**——传上去就很难彻底删干净。

## 二、注册 GitHub 账号（先问再做）

1. 问用户：有没有 GitHub 账号？没有 → 征得同意后开始注册。
2. 浏览器打开 `https://github.com/signup`，用邮箱注册；用户名建议英文小写 + 数字（会出现在仓库网址里）。
3. 完成邮箱验证。提醒用户：**记住用户名和密码**，后面认证要用。
4. 验证：浏览器登录状态下能打开 `https://github.com/<用户名>` 个人主页。

> 网络提示：GitHub 网页在部分网络环境（如某些公司网络）可能打不开或很慢。**通不通按实测判，不按时间段猜**；打不开就换个网络出口（如手机热点）再试，不要反复干等。

## 三、安装 Git（先问再做）

1. 问用户是否已装：终端跑 `git --version`，有版本号就跳过安装。
2. 征得同意后，从官方 `https://git-scm.com/download/win` 下载安装包（64 位）。
3. 安装时关键选项（其余默认即可）：
   - 默认编辑器：选用户顺手的（如 Notepad++ / VS Code；没有就默认 Vim，但提醒用户"万一进了 Vim，按 `Esc` 输 `:q!` 回车退出"）；
   - PATH 环境：选 **"Git from the command line and also from 3rd-party software"**（默认项，保证任何终端都能用 git）；
   - 换行符：默认 "Checkout Windows-style, commit Unix-style"；
   - 凭据管理器：默认 **Git Credential Manager**（后面认证全靠它，务必保留）。
4. 验证：**新开**一个终端窗口，`git --version` 输出版本号（如 `git version 2.4x.x.windows.1`）。

## 四、设置提交身份（不是登录，是署名）

解释：每次提交要署名"谁改的"，这个名字和邮箱会写进历史。它**不是**登录凭据，只是标签。

```powershell
git config --global user.name "你的名字或昵称"
git config --global user.email "你的邮箱"
```

**隐私建议**：不想暴露真实邮箱的话，用 GitHub 的 noreply 隐私邮箱——GitHub 网页 → Settings → Emails → 勾选 "Keep my email addresses private"，页面会显示形如 `12345678+用户名@users.noreply.github.com` 的地址，把它填进 `user.email`。

验证：`git config --global user.name` 与 `git config --global user.email` 回显正确。

> 纪律：只设置这两项。**不要改用户已有的其他 git 全局配置**，除非用户明确要求。

## 五、创建私有仓库（先问再做）

1. 征得同意后，GitHub 网页右上角 **+** → **New repository**。
2. 填写：
   - Repository name：`my-knowledge`（或用户定的名字；英文小写 + 连字符）；
   - 可见性：**Private（私有）——必选**，向用户强调这是知识库的安全底线；
   - 勾选 **Add a README file**（先给仓库一个初始提交，后面克隆更顺）；
   - .gitignore 与 license 都选 None（知识库有自己的 .gitignore，阶段 2 再放）。
3. Create repository。
4. 验证：仓库页面存在，网址形如 `https://github.com/<用户名>/my-knowledge`，页面有 README 内容，右上角可见 **Private** 标识。

## 六、认证 + 克隆到本地（关键一步）

解释：克隆私有仓需要证明"你是你"。本 skill 推荐 **HTTPS + Git Credential Manager**：第一次会弹浏览器让你登录授权，之后凭据存进 Windows 凭据管理器，**不用再输密码**。这是对新手最省心的方式。（SSH 密钥方式更 geek，新手不推荐，日后想换再说。）

```powershell
git clone https://github.com/<用户名>/my-knowledge.git D:\知识库
```

- 路径用阶段 0 定的知识库路径（建议各台机器统一 `D:\知识库`）。
- 弹出浏览器 / 登录窗口 → 用 GitHub 账号授权。
- 成功标志：输出 `Cloning into 'D:\知识库'... done.`。

验证（三连）：
```powershell
git -C D:\知识库 status          # 应显示 On branch main / nothing to commit
git -C D:\知识库 remote -v       # 应显示 origin 指向你的仓库网址
git -C D:\知识库 log --oneline   # 应有一条初始提交（README）
```

## 七、常见坑速查（排障用，不提前灌输）

| 症状 | 多半是 | 处置 |
|---|---|---|
| 网页打不开 / 下载极慢 | 当前网络出口对 GitHub 不友好 | 换出口（手机热点等）实测；不按钟点猜 |
| `repository not found` | 网址拼错 / 未登录私有仓 | 核对用户名与仓库名；重跑克隆触发登录 |
| 认证弹窗不出现、命令行卡住 | 凭据管理器没装好 | `git config --global credential.helper` 应回显 `manager`；没有则修复安装 Git |
| 提交时提示 `Please tell me who you are` | 没设身份 | 回到 §四 |
| 中文文件名显示成 `\346\226\207` | git 默认转义显示 | `git config --global core.quotepath false`（仅显示问题，不影响内容） |
| 仓库放在 OneDrive / 坚果云同步目录里 | 网盘同步会搅坏 `.git` | **知识库不要放网盘同步目录**，同步交给 Git |
| agent 里跑 git 报奇怪错误（如 0xC0000142 / 权限拒绝），系统终端里却正常 | agent 沙箱限制 | 换系统终端执行，或给 agent 会话提权；先排除这层再怀疑网络 |

## 八、阶段 1 验收（全过才进阶段 2）

- [ ] 用户能用自己的话说出"提交 / 推送 / 拉取"各是什么
- [ ] GitHub 账号可登录，私有仓已建（网页可见 Private 标识）
- [ ] `git --version` 正常
- [ ] `git config user.name / user.email` 已设
- [ ] `D:\知识库` 克隆成功，`status / remote -v / log` 三连验证通过
- [ ] 用户明确同意进入阶段 2
