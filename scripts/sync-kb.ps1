# ============================================================
# sync-kb.ps1 — 知识库跨机同步脚本（计划任务每小时兜底）
# 行为：pull --rebase + 领先则 push；【不自动 commit】
# 保护：脏树跳过并留痕 / 并发锁 / 冲突自动回滚 / 失败重试 / 全程日志
# 用法：powershell -NoProfile -ExecutionPolicy Bypass -File sync-kb.ps1
#       可选参数：-Repos @('D:\知识库','D:\工作日志')  -Retries 3  -RetryDelaySec 30
# 日志：%LOCALAPPDATA%\kb-sync\sync.log
# 本文件须保存为 UTF-8 带 BOM（Windows PowerShell 5.1 中文兼容）
# ============================================================
param(
    [string[]]$Repos = @('D:\知识库'),
    [int]$Retries = 3,
    [int]$RetryDelaySec = 30
)

$ErrorActionPreference = 'Continue'
# git 输出是 UTF-8；不设这条，PowerShell 5.1 按 GBK 解码，中文文件名会乱码
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

# ---------- 日志 ----------
$logDir = Join-Path $env:LOCALAPPDATA 'kb-sync'
if (-not (Test-Path $logDir)) { New-Item -ItemType Directory -Path $logDir -Force | Out-Null }
$log = Join-Path $logDir 'sync.log'
function Write-Log([string]$msg) {
    $line = '{0} {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $msg
    Add-Content -LiteralPath $log -Value $line -Encoding UTF8
}
# 日志简单瘦身：超过 1MB 只保留最近 500 行
if ((Test-Path $log) -and ((Get-Item $log).Length -gt 1MB)) {
    $tail = Get-Content -LiteralPath $log -Tail 500 -Encoding UTF8
    Set-Content -LiteralPath $log -Value $tail -Encoding UTF8
}

# ---------- 并发锁：取不到立即退出 ----------
# 手动触发撞上定时触发时，两份脚本并发操作同一仓库会静默丢 push
$mutex = New-Object System.Threading.Mutex($false, 'Local\KbSyncKnowledgeBase')
$acquired = $false
try { $acquired = $mutex.WaitOne(0) }
catch [System.Threading.AbandonedMutexException] { $acquired = $true }  # 上一持有者被杀，所有权已归本进程
if (-not $acquired) { Write-Log 'SKIP: 已有同步实例在运行（并发守卫），本次退出'; exit 0 }

try {
    # ---------- 注入 Git 运行时路径 ----------
    # 计划任务环境 ≠ 交互环境：Git 装在非标准位置时，任务里 git 可能启动失败(0xC0000142)
    $gitCmd = Get-Command git -ErrorAction SilentlyContinue
    if ($gitCmd -and $gitCmd.Source -match '^(.*)\\cmd\\git\.exe$') {
        $gitRoot = $Matches[1]
        $env:PATH = "$gitRoot\mingw64\bin;$gitRoot\cmd;$gitRoot\usr\bin;" + $env:PATH
    }
    # SSH 远端加连接超时（只加超时，不动主机密钥校验策略）
    if (-not $env:GIT_SSH_COMMAND) { $env:GIT_SSH_COMMAND = 'ssh -o ConnectTimeout=15' }

    foreach ($repo in $Repos) {
        if (-not (Test-Path (Join-Path $repo '.git'))) {
            Write-Log "WARN ($repo): 路径不存在或不是 git 仓库，跳过"
            continue
        }

        # ---------- 脏树保护 ----------
        # 有未提交改动 → 跳过 pull/push，防止 rebase 搅动正在编辑的内容。
        # 必须留痕：否则用户以为在同步，实际停摆多日都不知道（静默停摆）。
        $dirty = git -C $repo status --porcelain
        if ($dirty) {
            Write-Log "WARN ($repo): 检测到未提交改动，跳过 pull/push —— 请先提交（同步脚本不自动 commit）"
            continue
        }

        # ---------- pull --rebase（失败重试；冲突则回滚，不盲目重试） ----------
        $pulled = $false
        for ($i = 1; $i -le $Retries; $i++) {
            $pullOut = git -C $repo pull --rebase 2>&1 | Out-String
            if ($LASTEXITCODE -eq 0) { $pulled = $true; break }
            # 冲突不会靠重试自愈：检测到 rebase 进行中 → 自动 abort 回到干净状态，留给人处理
            $rebaseDir = Join-Path $repo '.git\rebase-merge'
            $rebaseDir2 = Join-Path $repo '.git\rebase-apply'
            if ((Test-Path $rebaseDir) -or (Test-Path $rebaseDir2)) {
                git -C $repo rebase --abort 2>&1 | Out-Null
                Write-Log "CONFLICT ($repo): pull --rebase 冲突，已自动回滚到 pull 前状态。请手动合并（见 skill references/04 §六）：$($pullOut.Trim())"
                break
            }
            Write-Log "FAIL ($repo): pull 第 $i 次失败：$($pullOut.Trim())"
            if ($i -lt $Retries) { Start-Sleep -Seconds $RetryDelaySec }
        }
        if (-not $pulled) {
            Write-Log "FAIL ($repo): 本轮 pull 未成功，跳过 push（下一周期自动再试）"
            continue
        }

        # ---------- 领先则 push ----------
        $ahead = git -C $repo rev-list --count '@{u}..HEAD' 2>$null
        if ($LASTEXITCODE -ne 0) {
            Write-Log "WARN ($repo): 没有上游分支，跳过 push（先 git push -u origin main 建立跟踪）"
            continue
        }
        if ([int]$ahead -gt 0) {
            $pushed = $false
            for ($i = 1; $i -le $Retries; $i++) {
                $pushOut = git -C $repo push 2>&1 | Out-String
                if ($LASTEXITCODE -eq 0) { $pushed = $true; break }
                Write-Log "FAIL ($repo): push 第 $i 次失败：$($pushOut.Trim())"
                if ($i -lt $Retries) { Start-Sleep -Seconds $RetryDelaySec }
            }
            if ($pushed) { Write-Log "OK ($repo): 已拉取远端更新，并推送本地 $ahead 个提交" }
            else { Write-Log "FAIL ($repo): push 连续 $Retries 次失败，$ahead 个提交滞留本地（下一周期自动再试）" }
        }
        else {
            Write-Log "OK ($repo): 与远端一致，无本地提交待推"
        }
    }
}
finally {
    $mutex.ReleaseMutex()
    $mutex.Dispose()
}
