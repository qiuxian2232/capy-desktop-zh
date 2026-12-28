param([switch]$NoPause)

try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}
$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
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

$running = Get-Process -Name "Capy" -ErrorAction SilentlyContinue
if ($running) {
  Write-Host "检测到 Capy 正在运行。卸载后请完全退出 Capy 再重新打开。" -ForegroundColor Yellow
}

try {
  $html = [System.IO.File]::ReadAllText($shell, [System.Text.Encoding]::UTF8)
  $clean = [regex]::Replace($html, $injectPattern, "", [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
  if ($clean -ne $html) {
    [System.IO.File]::WriteAllText($shell, $clean, (New-Object System.Text.UTF8Encoding($false)))
  }
  Remove-Item (Join-Path $renderer "capy-zh.js") -ErrorAction SilentlyContinue
  Remove-Item (Join-Path $renderer "capy-zh-dict.json") -ErrorAction SilentlyContinue
  $backupDir = Join-Path $root "backup"
  if (Test-Path $backupDir) {
    Remove-Item $backupDir -Recurse -Force -ErrorAction SilentlyContinue
  }
} catch {
  Fail ("卸载失败：" + $_.Exception.Message + " 请退出 Capy 后重试。")
}

Write-Host ""
Write-Host "汉化已卸载，Capy 将恢复英文界面（重新打开 Capy 后生效）。" -ForegroundColor Green
Write-Host ""
if (-not $NoPause) { Read-Host "按回车键关闭" }
