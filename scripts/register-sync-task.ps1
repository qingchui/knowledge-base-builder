# ============================================================
# register-sync-task.ps1 — 注册「知识库同步」计划任务
# 机器无关、可重复执行（改配置后重跑即更新，自带回读校验）
# 触发器：每小时 + 登录时；动作：隐藏窗口跑 sync-kb.ps1
# 安全：只在用户登录时运行（Interactive，不需要保存 Windows 密码）
# 用法：powershell -NoProfile -ExecutionPolicy Bypass -File register-sync-task.ps1
#       可选：-TaskName '知识库同步'  -ScriptPath 'D:\...\sync-kb.ps1'
# ============================================================
param(
    [string]$TaskName = '知识库同步',
    [string]$ScriptPath = (Join-Path $PSScriptRoot 'sync-kb.ps1')
)

if (-not (Test-Path $ScriptPath)) {
    Write-Host "找不到同步脚本：$ScriptPath" -ForegroundColor Red
    exit 1
}

$me = $env:USERDOMAIN + '\' + $env:USERNAME

# 动作：-ExecutionPolicy Bypass 仅对本进程生效，绕过机器级脚本策略限制
$action = New-ScheduledTaskAction -Execute 'powershell.exe' `
    -Argument ('-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "' + $ScriptPath + '"')

# 触发器 1：每小时（从今天 0 点起算，重复 10 年 ≈ 长期）
$tHourly = New-ScheduledTaskTrigger -Once -At (Get-Date).Date `
    -RepetitionInterval (New-TimeSpan -Hours 1) -RepetitionDuration (New-TimeSpan -Days 3650)
# 触发器 2：登录时（补上关机/注销期间错过的同步）
$tLogon = New-ScheduledTaskTrigger -AtLogOn -User $me

$settings = New-ScheduledTaskSettingsSet -MultipleInstances IgnoreNew `
    -ExecutionTimeLimit (New-TimeSpan -Minutes 30) -StartWhenAvailable `
    -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries

# Interactive：只在用户登录时运行，不存密码
$principal = New-ScheduledTaskPrincipal -UserId $me -LogonType Interactive -RunLevel Limited

Register-ScheduledTask -TaskName $TaskName -Action $action `
    -Trigger @($tHourly, $tLogon) -Settings $settings -Principal $principal -Force | Out-Null

# ---------- 回读校验（注册成功 ≠ 配置正确） ----------
$task = Get-ScheduledTask -TaskName $TaskName
Write-Host "已注册任务：$TaskName"
Write-Host ('触发器数量：' + $task.Triggers.Count + '（应为 2：每小时 + 登录）')
Write-Host ('动作：' + $task.Actions[0].Execute + ' ' + $task.Actions[0].Arguments)
Write-Host ('运行身份：' + $task.Principal.UserId + '（LogonType=' + $task.Principal.LogonType + '）')
Write-Host ''
Write-Host '下一步：手动触发一次验证 ——'
Write-Host "  Start-ScheduledTask -TaskName '$TaskName'"
Write-Host ('然后看日志尾部（应有 OK/WARN/FAIL 记录）：' + (Join-Path $env:LOCALAPPDATA 'kb-sync\sync.log'))
