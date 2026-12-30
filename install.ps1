#requires -Version 5.1
<#
.SYNOPSIS
Offline installer for dsh-plugin-kit (DeepSeek Harness 0.4.0-rc.2).
.DESCRIPTION
Verifies the bundled tarballs, checks the DSH version, then installs the plugins
into a DSH profile with pnpm offline mode. No network access is needed.
.EXAMPLE
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install.ps1 -DshCli "D:\DeepSeekHARNESS\resources\runtime\cli\bin\dsh.cmd"
#>
[CmdletBinding()]
param(
  [string]$Profile = 'desktop',
  [string]$DshCli = ''
)

$ExpectedDshVersion = '0.4.0-rc.2'
$RepoRoot = $PSScriptRoot
$TarballDir = Join-Path $RepoRoot 'tarballs'
$SumFile = Join-Path $TarballDir 'SHA256SUMS.txt'
$FirstTarballs = @(
  'dsh-claude-preset-1.0.4.tgz',
  'dsh-deep-ptc-mode-3.7.0.tgz',
  'dsh-ops-0.5.13.tgz'
)
$CompatTarball = 'local-dsh-claude-preset-compat-1.0.0.tgz'

function Fail([string]$Message) { throw $Message }

try {
  if ([string]::IsNullOrWhiteSpace($Profile)) { Fail 'Profile 不能为空。' }

  # Locate the DSH CLI.
  if ([string]::IsNullOrWhiteSpace($DshCli)) {
    if (-not [string]::IsNullOrWhiteSpace($env:DSH_CLI)) {
      $DshCli = $env:DSH_CLI
    } else {
      $found = Get-Command dsh.cmd -ErrorAction SilentlyContinue | Select-Object -First 1
      if (-not $found) { $found = Get-Command dsh -ErrorAction SilentlyContinue | Select-Object -First 1 }
      if ($found) { $DshCli = $found.Path }
    }
  }
  if ([string]::IsNullOrWhiteSpace($DshCli)) { Fail '未找到 DSH CLI。请用 -DshCli 指定 DSH 安装目录下的 resources\runtime\cli\bin\dsh.cmd，或把 dsh 加入 PATH。' }
  if (-not (Test-Path -LiteralPath $DshCli -PathType Leaf)) { Fail "找不到 DSH CLI：$DshCli" }
  $DshCli = (Resolve-Path -LiteralPath $DshCli).Path

  # Verify SHA-256 checksums before touching the profile.
  if (-not (Test-Path -LiteralPath $SumFile -PathType Leaf)) { Fail "找不到校验文件：$SumFile" }
  $expected = @{}
  foreach ($line in Get-Content -LiteralPath $SumFile) {
    if ($line -match '^\s*([0-9a-fA-F]{64})\s+\*?(.+?)\s*$') { $expected[$Matches[2]] = $Matches[1].ToLowerInvariant() }
  }
  foreach ($name in @($FirstTarballs + @($CompatTarball))) {
    $path = Join-Path $TarballDir $name
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { Fail "缺少离线包：$path" }
    if (-not $expected.ContainsKey($name)) { Fail "SHA256SUMS.txt 中缺少 $name 的校验值。" }
    $actual = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($actual -ne $expected[$name]) { Fail "校验失败：$name（文件可能损坏或被改动）。" }
    Write-Host "[dsh-plugin-kit] 校验通过：$name"
  }

  # Require the exact DSH version this kit was built and tested for.
  $versionLines = @(& $DshCli --version 2>$null | ForEach-Object { $_.ToString().Trim() } | Where-Object { $_ -ne '' })
  $versionExit = $LASTEXITCODE
  if ($versionExit -ne 0) { Fail "无法运行 DSH CLI 获取版本（退出码 $versionExit）：$DshCli" }
  $version = $versionLines | Select-Object -First 1
  if ($version -ne $ExpectedDshVersion) { Fail "DSH 版本不匹配：需要 $ExpectedDshVersion，检测到 '$version'。本离线包只验证了 $ExpectedDshVersion。" }
  Write-Host "[dsh-plugin-kit] DSH 版本：$version；目标 profile：$Profile"

  function Invoke-OfflineAdd([string[]]$Packages) {
    $pnpmArgs = @('plugin', '--profile', $Profile, 'add', '--offline', '--ignore-scripts', '--registry=http://127.0.0.1:9') + $Packages
    & $DshCli @pnpmArgs
    if ($LASTEXITCODE -ne 0) {
      Fail "DSH 离线安装失败（退出码：$LASTEXITCODE）。"
    }
  }

  Write-Host "[dsh-plugin-kit] 第 1 步：离线安装 Claude 预设、Deep PTC 与 OPS..."
  $firstPaths = @($FirstTarballs | ForEach-Object { Join-Path $TarballDir $_ })
  Invoke-OfflineAdd $firstPaths

  Write-Host "[dsh-plugin-kit] 第 2 步：离线安装 Claude 预设的 0.4.0-rc.2 兼容补丁..."
  Invoke-OfflineAdd @((Join-Path $TarballDir $CompatTarball))

  # Check the resulting bundle order. The compatibility patch must come after dsh-claude-preset.
  if ([string]::IsNullOrWhiteSpace($env:DSH_HOME)) {
    $dshHome = Join-Path $HOME '.dsh'
  } else {
    $dshHome = $env:DSH_HOME
  }
  $manifestPath = Join-Path (Join-Path (Join-Path $dshHome 'profiles') $Profile) 'package.json'
  if (Test-Path -LiteralPath $manifestPath -PathType Leaf) {
    $manifest = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $bundles = @($manifest.dsh.profile.bundles)
    foreach ($name in @('dsh-claude-preset', 'dsh-deep-ptc-mode', 'dsh-ops', '@local/dsh-claude-preset-compat')) {
      if ($bundles -notcontains $name) { Fail "安装后检查失败：bundles 中缺少 $name（$manifestPath）。" }
    }
    $idxClaude = [Array]::IndexOf($bundles, 'dsh-claude-preset')
    $idxCompat = [Array]::IndexOf($bundles, '@local/dsh-claude-preset-compat')
    if ($idxClaude -lt 0 -or $idxCompat -le $idxClaude) { Fail "安装后检查失败：兼容补丁必须排在 dsh-claude-preset 之后（$manifestPath）。请检查该文件的 dsh.profile.bundles。" }
    Write-Host "[dsh-plugin-kit] 已启用顺序：$($bundles -join ' -> ')"
  } else {
    Write-Host "[dsh-plugin-kit] 提示：未找到 $manifestPath 做安装后检查，请在重启 DSH 后到插件页确认。" -ForegroundColor Yellow
  }

  Write-Host "[dsh-plugin-kit] 安装完成。请完全退出并重新启动 DeepSeek Harness，然后到 设置 -> 插件 确认插件已启用；新会话中应可选择 Deep PTC 与 Claude Code 预设。" -ForegroundColor Green
} catch {
  Write-Host "[dsh-plugin-kit] 错误：$($_.Exception.Message)" -ForegroundColor Red
  exit 1
}
