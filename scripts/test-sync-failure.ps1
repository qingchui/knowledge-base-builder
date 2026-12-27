# ============================================================
# test-sync-failure.ps1 — 可观测性验收辅助（阶段 5 验收项 7）
# 故意制造一次失败：把 origin 临时指向不存在的路径 → 跑同步 → 日志应如实记 FAIL
# 随后【自动恢复】真实远端并再同步一次 → 日志应记 OK
# 前提：知识库工作区干净（无未提交改动），否则会先命中脏树 WARN
# 用法：powershell -NoProfile -ExecutionPolicy Bypass -File test-sync-failure.ps1
# ============================================================
param(
    [string]$Repo = 'D:\知识库'
)

$syncScript = Join-Path $PSScriptRoot 'sync-kb.ps1'
$log = Join-Path $env:LOCALAPPDATA 'kb-sync\sync.log'

$dirty = git -C $Repo status --porcelain
if ($dirty) {
    Write-Host '工作区有未提交改动，请先提交再跑本测试（否则会命中脏树保护，测不到失败路径）。' -ForegroundColor Yellow
    exit 1
}

$original = git -C $Repo remote get-url origin
$fake = 'file:///D:/__kb_sync_failure_test_nonexistent__'
Write-Host "临时把 origin 指向不存在的路径（测试专用，结束自动恢复）：$fake"

try {
    git -C $Repo remote set-url origin $fake
    & $syncScript -Repos @($Repo) -Retries 1 -RetryDelaySec 1
    Write-Host ''
    Write-Host '失败场景已触发。日志尾部应出现 FAIL 记录：' -ForegroundColor Cyan
    if (Test-Path $log) { Get-Content -LiteralPath $log -Tail 5 -Encoding UTF8 }
}
finally {
    git -C $Repo remote set-url origin $original
    Write-Host ''
    Write-Host "已恢复真实远端：$original" -ForegroundColor Green
}

& $syncScript -Repos @($Repo) -Retries 1 -RetryDelaySec 1
Write-Host ''
Write-Host '恢复后再次同步。日志尾部应出现 OK 记录：' -ForegroundColor Cyan
if (Test-Path $log) { Get-Content -LiteralPath $log -Tail 5 -Encoding UTF8 }
Write-Host ''
Write-Host '验收判据：FAIL 与 OK 都有时间戳留痕 = 可观测性合格（"任务结果 0"不代表成功，日志才是证据）。'
