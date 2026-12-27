# ============================================================
# build-single-file.ps1 — 生成「单文件合并版」（维护用）
# 文件夹是源；改动内容后重跑本脚本，单文件版随之更新。
# 合并顺序：SKILL.md → references 01–05 → templates → scripts
# 用法：powershell -NoProfile -ExecutionPolicy Bypass -File build-single-file.ps1
# ============================================================
param(
    [string]$Root = (Split-Path $PSScriptRoot -Parent)
)

$outFile = Join-Path $Root 'knowledge-base-builder-单文件版.md'

# 原样并入的 Markdown（SKILL.md 的 frontmatter 保持在文件最顶部）
$mdParts = @(
    'SKILL.md',
    'references\01-github扫盲与建仓.md',
    'references\02-知识库建设标准.md',
    'references\03-日常使用纪律.md',
    'references\04-跨机同步.md',
    'references\05-进阶机制.md'
)
# 以代码块并入的附属文件（相对路径 => 语言标签）
$wrappedParts = [ordered]@{
    'templates\AGENTS.md.tpl'             = 'markdown'
    'templates\README.md.tpl'             = 'markdown'
    'templates\gitignore.tpl'             = 'text'
    'templates\sessions\task_plan.md.tpl' = 'markdown'
    'templates\sessions\notes.md.tpl'     = 'markdown'
    'templates\sessions\INDEX.md.tpl'     = 'markdown'
    'templates\sessions\README.md.tpl'    = 'markdown'
    'scripts\sync-kb.ps1'                 = 'powershell'
    'scripts\register-sync-task.ps1'      = 'powershell'
    'scripts\test-sync-failure.ps1'       = 'powershell'
}

$sb = New-Object System.Text.StringBuilder
foreach ($rel in $mdParts) {
    $p = Join-Path $Root $rel
    if (-not (Test-Path $p)) { Write-Host "缺少文件：$p" -ForegroundColor Red; exit 1 }
    $text = [System.IO.File]::ReadAllText($p, [System.Text.Encoding]::UTF8)
    if ($rel -ne 'SKILL.md') {
        [void]$sb.AppendLine("`n---`n")
        [void]$sb.AppendLine("<!-- ===== 合并自：$rel ===== -->`n")
    }
    [void]$sb.AppendLine($text.TrimEnd())
}

[void]$sb.AppendLine("`n---`n")
[void]$sb.AppendLine("<!-- ===== 以下为附属文件：使用时按标注路径落盘 ===== -->`n")
[void]$sb.AppendLine("> 生成时间：$(Get-Date -Format 'yyyy-MM-dd HH:mm')。本文件由 build-single-file.ps1 从文件夹合并生成，勿手改；改动请改文件夹后重新生成。")

foreach ($rel in $wrappedParts.Keys) {
    $p = Join-Path $Root $rel
    if (-not (Test-Path $p)) { Write-Host "缺少文件：$p" -ForegroundColor Red; exit 1 }
    $text = [System.IO.File]::ReadAllText($p, [System.Text.Encoding]::UTF8)
    $lang = $wrappedParts[$rel]
    $relUnix = $rel -replace '\\', '/'
    [void]$sb.AppendLine("`n## 附属文件：``$relUnix``（使用时按此路径落盘）`n")
    # 四反引号外框：内容里可能含三反引号代码块
    [void]$sb.AppendLine('````' + $lang)
    [void]$sb.AppendLine($text.TrimEnd())
    [void]$sb.AppendLine('````')
}

[System.IO.File]::WriteAllText($outFile, $sb.ToString(), (New-Object System.Text.UTF8Encoding($false)))
$size = (Get-Item $outFile).Length
Write-Host "已生成：$outFile（$([math]::Round($size/1KB,1)) KB）"

# ---------- SHA-256 清单（覆盖全部交付文件；清单自身与签名除外） ----------
$manifest = Join-Path $Root 'SHA256SUMS.txt'
$deliverables = Get-ChildItem -LiteralPath $Root -Recurse -File | Where-Object {
    $_.FullName -notmatch '\\\.git\\' -and $_.Name -notin @('SHA256SUMS.txt', 'SHA256SUMS.txt.sig')
} | Sort-Object FullName
$lines = foreach ($f in $deliverables) {
    $rel = $f.FullName.Substring($Root.Length + 1) -replace '\\', '/'
    $h = (Get-FileHash -Algorithm SHA256 -LiteralPath $f.FullName).Hash.ToLower()
    "$h  $rel"
}
[System.IO.File]::WriteAllText($manifest, ($lines -join "`n") + "`n", (New-Object System.Text.UTF8Encoding($false)))
Write-Host "已生成：$manifest（$($deliverables.Count) 个文件）"

# ---------- SSH 签名（只有作者私钥能产出；他人改内容后无法重签，此即防伪） ----------
$key = Join-Path $env:USERPROFILE '.ssh\id_ed25519'
if (Test-Path $key) {
    # 先删旧签名：ssh-keygen 遇已存在的 .sig 会交互式询问覆盖，非交互环境下会静默失败
    $sigFile = "$manifest.sig"
    if (Test-Path $sigFile) { Remove-Item -LiteralPath $sigFile -Force }
    ssh-keygen -Y sign -f $key -n file $manifest
    if ($LASTEXITCODE -eq 0) { Write-Host '已签名：SHA256SUMS.txt.sig' }
    else { Write-Host '签名失败（私钥口令或 ssh-keygen 缺失）；清单已生成但未签名' -ForegroundColor Yellow }
}
else { Write-Host '未找到作者私钥，清单未签名（只有作者本人能签名）' -ForegroundColor Yellow }
