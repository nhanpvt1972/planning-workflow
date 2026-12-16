<#
Cài các skill trong thư mục skills\ của repo vào Claude Code trên máy hiện tại (Windows).

  powershell -ExecutionPolicy Bypass -File .\install.ps1                 # chỉ cài skill
  powershell -ExecutionPolicy Bypass -File .\install.ps1 -AddClaudeMd    # cài + thêm quy tắc vào CLAUDE.md
  powershell -ExecutionPolicy Bypass -File .\install.ps1 -Project C:\path\to\project   # cài riêng cho 1 project

- Copy mọi thư mục trong skills\ vào <đích>\.claude\skills\ (đích mặc định: %USERPROFILE%).
- Skill trùng tên đã có được chuyển sang <đích>\.claude\skills-backup\<tên>-<thời gian> trước khi cài đè
  (để ngoài thư mục skills, tránh bị nạp thành skill trùng tên).
- -AddClaudeMd: thêm CLAUDE-md-snippet.md vào <đích>\.claude\CLAUDE.md (bỏ qua nếu đã có; CLAUDE.md cũ được backup).
#>
param([switch]$AddClaudeMd, [string]$Project)

$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$root = if ($Project) { (Resolve-Path $Project).Path } else { $env:USERPROFILE }
$claudeDir = Join-Path $root '.claude'
$skillsDir = Join-Path $claudeDir 'skills'
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
New-Item -ItemType Directory -Force -Path $skillsDir | Out-Null

$skills = Get-ChildItem -Path (Join-Path $here 'skills') -Directory
if (-not $skills) { throw "Không thấy skill nào trong $here\skills" }

foreach ($s in $skills) {
    $target = Join-Path $skillsDir $s.Name
    if (Test-Path $target) {
        $bakDir = Join-Path $claudeDir 'skills-backup'
        New-Item -ItemType Directory -Force -Path $bakDir | Out-Null
        $bak = Join-Path $bakDir "$($s.Name)-$stamp"
        Move-Item -Path $target -Destination $bak
        Write-Host "Đã backup skill cũ: $bak"
    }
    Copy-Item -Path $s.FullName -Destination $target -Recurse
    if (-not (Test-Path (Join-Path $target 'SKILL.md'))) { throw "Cài $($s.Name) lỗi: không thấy SKILL.md" }
    Write-Host "Đã cài skill: $target"
}

if ($AddClaudeMd) {
    $snippet = Get-Content -Raw -Encoding UTF8 (Join-Path $here 'CLAUDE-md-snippet.md')
    $claudeMd = Join-Path $claudeDir 'CLAUDE.md'
    $marker = '<!-- plan-checklist-workflow -->'
    $current = if (Test-Path $claudeMd) { Get-Content -Raw -Encoding UTF8 $claudeMd } else { '' }
    if ($current -like "*$marker*") {
        Write-Host "CLAUDE.md đã có đoạn quy tắc, bỏ qua."
    } else {
        if (Test-Path $claudeMd) { Copy-Item $claudeMd "$claudeMd.bak-$stamp"; Write-Host "Đã backup CLAUDE.md: $claudeMd.bak-$stamp" }
        $utf8 = New-Object System.Text.UTF8Encoding($false)
        [IO.File]::WriteAllText($claudeMd, ($current.TrimEnd() + "`r`n`r`n" + $snippet).TrimStart(), $utf8)
        Write-Host "Đã thêm đoạn quy tắc vào $claudeMd"
    }
}

# Kiểm tra phụ thuộc
foreach ($cmd in @(@{n='node'; need='Node.js >= 18 (archify dựng file HTML)'},
                   @{n='python'; need='Python 3 (script checklist.py)'})) {
    if (Get-Command $cmd.n -ErrorAction SilentlyContinue) { Write-Host ("{0}: {1}" -f $cmd.n, (& $cmd.n --version)) }
    else { Write-Warning ("Chưa có {0}: cần cài {1}" -f $cmd.n, $cmd.need) }
}
Write-Host "Xong. Mở phiên Claude Code mới để skill được nạp."
