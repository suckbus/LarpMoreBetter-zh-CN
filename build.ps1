#Requires -Version 5.1
<#
.SYNOPSIS
  克隆 LarpMoreBetter 指定版本的源码、套用汉化补丁，并编译汉化版 larp-launcher.exe。

.DESCRIPTION
  产物位于 <源码目录>/launcher/target/release/larp-launcher.exe。

.PARAMETER Version
  上游版本号，默认 0.8.1（对应 tag v0.8.1 与 v0.8.1/larp-launcher-zh-0.8.1.patch）。

.PARAMETER SourceDir
  已有源码目录（干净源码或已套用补丁均可）。省略时克隆到本仓库 .build/larp-more-better-<版本>。

.PARAMETER Mirror
  GitHub 克隆镜像前缀，例如 https://gh-proxy.com/ ；默认读取环境变量 LARP_MIRROR，未设置则直连。

.EXAMPLE
  pwsh -File build.ps1 -Version 0.8.1
  pwsh -File build.ps1 -Version 0.8.1 -SourceDir D:\src\larp-more-better-0.8.1
  pwsh -File build.ps1 -Version 0.8.1 -Mirror https://gh-proxy.com/
#>
param(
    [string]$Version = "0.8.1",
    [string]$SourceDir = "",
    [string]$Mirror = $env:LARP_MIRROR
)

$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$patch = Join-Path $repoRoot (Join-Path "v$Version" "larp-launcher-zh-$Version.patch")
if (-not (Test-Path -LiteralPath $patch)) {
    throw "找不到补丁：$patch"
}

function Find-RcExe {
    $cmd = Get-Command rc.exe -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $roots = @()
    if ($env:WindowsSdkDir) { $roots += $env:WindowsSdkDir }
    if (${env:ProgramFiles(x86)}) { $roots += (Join-Path ${env:ProgramFiles(x86)} "Windows Kits\10") }
    if ($env:ProgramFiles) { $roots += (Join-Path $env:ProgramFiles "Windows Kits\10") }
    foreach ($r in $roots) {
        $bin = Join-Path $r "bin"
        if (-not (Test-Path -LiteralPath $bin)) { continue }
        $versions = Get-ChildItem -LiteralPath $bin -Directory | Sort-Object Name -Descending
        foreach ($v in $versions) {
            foreach ($arch in @("x64", "x86", "arm64")) {
                $candidate = Join-Path (Join-Path $v.FullName $arch) "rc.exe"
                if (Test-Path -LiteralPath $candidate) { return $candidate }
            }
        }
    }
    return $null
}

$rc = Find-RcExe
if (-not $rc) {
    Write-Warning "未找到 rc.exe（Windows SDK）：exe 仍可编译，但不会嵌入图标 / DPI 清单 / 版本信息（资源管理器会显示空白图标）。"
} else {
    Write-Host "rc.exe: $rc"
}

if (-not $SourceDir) {
    $SourceDir = Join-Path $repoRoot (Join-Path ".build" "larp-more-better-$Version")
    if (-not (Test-Path -LiteralPath (Join-Path $SourceDir ".git"))) {
        $url = "https://github.com/larp-more-better/larp-more-better.git"
        if ($Mirror) { $url = "$($Mirror.TrimEnd('/'))/$url" }
        Write-Host "克隆 $url（tag v$Version）..."
        New-Item -ItemType Directory -Path (Split-Path -Parent $SourceDir) -Force | Out-Null
        git clone --depth 1 --branch "v$Version" $url $SourceDir
        if ($LASTEXITCODE -ne 0) { throw "git clone 失败（可尝试 -Mirror 或 -SourceDir）" }
    }
}
if (-not (Test-Path -LiteralPath $SourceDir)) { throw "源码目录不存在：$SourceDir" }
$SourceDir = (Resolve-Path -LiteralPath $SourceDir).Path

# 已套过补丁时跳过，避免重复 git apply 失败。
git -C $SourceDir apply --reverse --check --whitespace=nowarn $patch 2>$null
if ($LASTEXITCODE -eq 0) {
    Write-Host "补丁已在该源码树中，跳过 git apply。"
} else {
    Write-Host "套用补丁：$patch"
    git -C $SourceDir apply --whitespace=nowarn $patch
    if ($LASTEXITCODE -ne 0) { throw "git apply 失败（源码树版本是否与 v$Version 一致？）" }
}

$manifest = Join-Path $SourceDir "launcher\Cargo.toml"
if ($env:LARP_RUST_TOOLCHAIN) {
    $env:RUSTUP_TOOLCHAIN = $env:LARP_RUST_TOOLCHAIN
    Write-Host "Rust 工具链覆盖：$env:RUSTUP_TOOLCHAIN"
}

Push-Location $SourceDir
try {
    cargo build --locked --release -p larp-launcher --manifest-path $manifest
    if ($LASTEXITCODE -ne 0) { throw "cargo build 失败" }
} finally {
    Pop-Location
}

$exe = Join-Path $SourceDir "launcher\target\release\larp-launcher.exe"
if (-not (Test-Path -LiteralPath $exe)) { throw "未找到产物：$exe" }
$item = Get-Item -LiteralPath $exe
$sha = (Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash.ToLower()
Write-Host ""
Write-Host "产物：$exe"
Write-Host ("大小：{0:N0} 字节" -f $item.Length)
Write-Host "SHA-256：$sha"