param([switch]$NoPause)

try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}
$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
$injectTag = '<script src="/capy-zh.js"></script>'
$injectPattern = '<script\s+src=["'']/capy-zh\.js["'']\s*></script>'

function Find-Renderer {
  $candidates = @()
  if ($env:LOCALAPPDATA) {
    $candidates += (Join-Path $env:LOCALAPPDATA "Programs\Capy\resources\renderer")
    $candidates += (Join-Path $env:LOCALAPPDATA "Capy\resources\renderer")
  }
  if ($env:ProgramFiles) {
    $candidates += (Join-Path $env:ProgramFiles "Capy\resources\renderer")
  }
  if (${env:ProgramFiles(x86)}) {
    $candidates += (Join-Path ${env:ProgramFiles(x86)} "Capy\resources\renderer")
  }
  foreach ($dir in $candidates) {
    if ($dir -and (Test-Path (Join-Path $dir "_shell.html"))) { return $dir }
  }
  $programs = if ($env:LOCALAPPDATA) { Join-Path $env:LOCALAPPDATA "Programs" } else { $null }
  if ($programs -and (Test-Path $programs)) {
    $match = Get-ChildItem $programs -Directory -Filter "Capy*" -ErrorAction SilentlyContinue |
      ForEach-Object { Join-Path $_.FullName "resources\renderer" } |
      Where-Object { Test-Path (Join-Path $_ "_shell.html") } |
      Select-Object -First 1
    if ($match) { return $match }
  }
  return $null
}

function Fail($message) {
  Write-Host ""
  Write-Host $message -ForegroundColor Red
  Write-Host ""
  if (-not $NoPause) { Read-Host "按回车键关闭" }
  exit 1
}

$renderer = Find-Renderer
if (-not $renderer) {
  Fail "找不到 Capy 客户端，请确认已经安装 Capy 桌面版。"
}
$shell = Join-Path $renderer "_shell.html"
$jsSource = Join-Path $root "capy-zh.js"
$dictSource = Join-Path $root "capy-zh-dict.json"
if (-not (Test-Path $jsSource) -or -not (Test-Path $dictSource)) {
  Fail "找不到 capy-zh.js 或 capy-zh-dict.json，请确认所有文件都在同一个文件夹中。"
}

$running = Get-Process -Name "Capy" -ErrorAction SilentlyContinue
if ($running) {
  Write-Host "检测到 Capy 正在运行。安装后请完全退出 Capy 再重新打开。" -ForegroundColor Yellow
}

try {
  $html = [System.IO.File]::ReadAllText($shell, [System.Text.Encoding]::UTF8)
  $clean = [regex]::Replace($html, $injectPattern, "", [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)

  $backupDir = Join-Path $root "backup"
  $backup = Join-Path $backupDir "_shell.html.orig"
  New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
  [System.IO.File]::WriteAllText($backup, $clean, (New-Object System.Text.UTF8Encoding($false)))

  Copy-Item $jsSource $renderer -Force
  Copy-Item $dictSource $renderer -Force

  if ($clean -notmatch "capy-zh\.js") {
    $index = $clean.LastIndexOf("</head>")
    if ($index -lt 0) { Fail "无法识别客户端页面结构，安装失败。" }
    $clean = $clean.Substring(0, $index) + $injectTag + $clean.Substring($index)
  }
  [System.IO.File]::WriteAllText($shell, $clean, (New-Object System.Text.UTF8Encoding($false)))
} catch {
  Fail ("安装失败：" + $_.Exception.Message + " 请退出 Capy 后重试。")
}

Write-Host ""
Write-Host "汉化包已安装成功！" -ForegroundColor Green
Write-Host "请右键任务栏右下角的 Capy 图标，选择“退出”(Quit)，然后重新打开 Capy，界面就会显示为中文。"
Write-Host ""
if (-not $NoPause) { Read-Host "按回车键关闭" }
