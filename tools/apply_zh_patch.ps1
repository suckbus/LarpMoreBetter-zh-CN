#requires -Version 5.1
[CmdletBinding()]
param(
    [string]$InstallDir = "",
    [string]$PayloadDir = "",
    [switch]$Restore
)

$ErrorActionPreference = "Stop"
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}
$OutputEncoding = [System.Text.Encoding]::UTF8

$MANIFEST = "larp-manifest.json"
$MANIFEST_SHA = "larp-manifest.sha256"
$JOURNAL = "moonshot-setup.json"
$RELEASE = "release-manifest.json"
$LAUNCHER = "larp-launcher.exe"
$RUNTIME = "larp_runtime.dll"
$ZN5_RUNTIME = "larp_runtime_znver5.dll"
$HAL = "larp_hal.dll"
$NATIVE_EXE = "larp.exe"
$TOOLS = "tools"
$BACKUP_DIR = "zh_backup"
$UTF8NoBom = New-Object System.Text.UTF8Encoding($false)

function Fail([string]$Message) {
    Write-Host ""
    Write-Host ("错误：" + $Message) -ForegroundColor Red
    Write-Host ""
    exit 1
}

function Write-Info([string]$Message) { Write-Host $Message }
function Write-Warn([string]$Message) { Write-Host ("提示：" + $Message) -ForegroundColor Yellow }

function Get-Sha256Bytes([byte[]]$Bytes) {
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try {
        $hash = $sha.ComputeHash($Bytes)
        return ([System.BitConverter]::ToString($hash).Replace("-", "").ToLowerInvariant())
    } finally { $sha.Dispose() }
}

function Get-Sha256File([string]$Path) {
    $sha = [System.Security.Cryptography.SHA256]::Create()
    $fs = [System.IO.File]::OpenRead($Path)
    try { $hash = $sha.ComputeHash($fs); return ([System.BitConverter]::ToString($hash).Replace("-", "").ToLowerInvariant()) }
    finally { $fs.Dispose(); $sha.Dispose() }
}

function Get-JsonFile([string]$Path) {
    $text = [System.IO.File]::ReadAllText($Path, [System.Text.Encoding]::UTF8)
    return ($text | ConvertFrom-Json)
}

function Get-JsonText($Object) {
    return ($Object | ConvertTo-Json -Depth 100)
}

function Write-BytesAtomic([string]$Path, [byte[]]$Bytes) {
    $dir = Split-Path -Parent $Path
    if ($dir -and -not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
    $tmp = Join-Path $dir ("." + (Split-Path -Leaf $Path) + "." + [Guid]::NewGuid().ToString("N") + ".tmp")
    try {
        [System.IO.File]::WriteAllBytes($tmp, $Bytes)
        if (Test-Path -LiteralPath $Path) { [System.IO.File]::Replace($tmp, $Path, [NullString]::Value) }
        else { [System.IO.File]::Move($tmp, $Path) }
    } finally {
        if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue }
    }
}

function Write-TextAtomic([string]$Path, [string]$Text) {
    Write-BytesAtomic $Path ($UTF8NoBom.GetBytes($Text))
}

function Has-Prop($Object, [string]$Name) {
    if ($null -eq $Object) { return $false }
    return ($Object.PSObject.Properties.Name -contains $Name)
}

function Test-InstallRoot([string]$Dir) {
    if ([string]::IsNullOrWhiteSpace($Dir)) { return $false }
    if (-not (Test-Path -LiteralPath $Dir -PathType Container)) { return $false }
    foreach ($f in @($NATIVE_EXE, $MANIFEST, $MANIFEST_SHA)) {
        if (-not (Test-Path -LiteralPath (Join-Path $Dir $f) -PathType Leaf)) { return $false }
    }
    return $true
}

function Get-MissingForRoot([string]$Dir) {
    $missing = @()
    foreach ($f in @($NATIVE_EXE, $MANIFEST, $MANIFEST_SHA)) {
        if (-not (Test-Path -LiteralPath (Join-Path $Dir $f) -PathType Leaf)) { $missing += $f }
    }
    return ($missing -join "、")
}

function Resolve-InstallDir([string]$Requested) {
    if (-not [string]::IsNullOrWhiteSpace($Requested)) {
        $p = $Requested.Trim().Trim('"')
        if (-not (Test-Path -LiteralPath $p -PathType Container)) {
            Fail ("指定的安装目录不存在：" + $p)
        }
        if (-not (Test-InstallRoot $p)) {
            $miss = Get-MissingForRoot $p
            Fail ("指定的目录不是已完成 Native Setup（原生模式设置）的安装根目录：" + $p + "（缺少 " + $miss + "）。如果尚未运行 Native Setup，请不要用本自动包，改用手动覆盖包在运行设置前覆盖到官方原版目录。")
        }
        return (Resolve-Path -LiteralPath $p).Path
    }

    # 自动识别候选：脚本所在目录（按要求解压到安装根目录时可直接命中）、脚本目录的上一级（解压到子文件夹时）、当前工作目录
    $candidates = New-Object System.Collections.Generic.List[string]
    $candidates.Add($PSScriptRoot)
    $parent = Split-Path -Parent $PSScriptRoot
    if ($parent) { $candidates.Add($parent) }
    try { $candidates.Add((Get-Location).Path) } catch {}
    foreach ($c in $candidates) {
        if (Test-InstallRoot $c) {
            Write-Info ("已自动识别安装目录：" + (Resolve-Path -LiteralPath $c).Path)
            return (Resolve-Path -LiteralPath $c).Path
        }
    }

    Write-Host ""
    Write-Host "================================================================================"
    Write-Host " 未在脚本所在目录识别到已完成 Native Setup 的安装目录。"
    Write-Host (" 需要该目录根下同时存在：" + $NATIVE_EXE + "、" + $MANIFEST + "、" + $MANIFEST_SHA)
    Write-Host ""
    Write-Host " 说明："
    Write-Host "   - 如果你还没运行过 Native Setup（全新安装 / 重装 v0.9.1）：不要用本自动包。"
    Write-Host "     请使用 Release 里的“手动覆盖包” LarpMoreBetter-0.9.1-zh-manual.zip，"
    Write-Host "     把它直接解压到官方原版 LarpMoreBetter-0.9.1.zip 的根目录覆盖，再启动启动器走原生模式设置。"
    Write-Host "   - 如果已经完成 Native Setup：请把本自动包解压到安装根目录再双击“安装汉化.cmd”，"
    Write-Host "     或者在下方的文件夹选择窗口/输入框里指定安装根目录。"
    Write-Host "================================================================================"
    Write-Host ""

    for ($attempt = 1; $attempt -le 3; $attempt++) {
        $inputPath = ""
        try {
            $inputPath = Read-Host "请输入安装根目录（可把文件夹拖进窗口后回车；留空打开文件夹选择窗口；输入 Q 退出）"
        } catch { $inputPath = "Q" }
        $inputPath = $inputPath.Trim().Trim('"').Trim()
        if ($inputPath -ieq "Q") { Fail "已取消，未做任何更改。" }

        if ($inputPath -eq "") {
            try {
                Add-Type -AssemblyName System.Windows.Forms | Out-Null
                $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
                $dlg.Description = "请选择 LarpMoreBetter 安装根目录（需包含 larp.exe、larp-manifest.json、larp-manifest.sha256）"
                $dlg.ShowNewFolderButton = $false
                if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) { $inputPath = $dlg.SelectedPath }
            } catch {
                Write-Host "无法打开文件夹选择窗口，请直接在窗口里输入或拖入安装目录路径。"
            }
        }
        if ([string]::IsNullOrWhiteSpace($inputPath)) {
            if ($attempt -ge 3) { Fail "未选择安装目录，已取消。" }
            continue
        }
        if (-not (Test-Path -LiteralPath $inputPath -PathType Container)) {
            Write-Host ("目录不存在：" + $inputPath + " 请重新输入。") -ForegroundColor Yellow
            continue
        }
        if (Test-InstallRoot $inputPath) { return (Resolve-Path -LiteralPath $inputPath).Path }
        $miss = Get-MissingForRoot $inputPath
        Write-Host ("该目录不是已完成 Native Setup 的安装根目录（缺少 " + $miss + "）。") -ForegroundColor Yellow
        Write-Host "如果尚未运行 Native Setup，请改用手动覆盖包；否则请选择安装根目录重试。"
    }
    Fail "未能识别有效安装目录，已退出，未做任何更改。"
}

function Get-RunningLarpPids() {
    $ids = @()
    foreach ($n in @("larp", "larp-launcher")) {
        try {
            Get-Process -Name $n -ErrorAction SilentlyContinue | ForEach-Object { $ids += $_.Id }
        } catch {}
    }
    return $ids
}

function Test-PeImage([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return $false }
    $fi = Get-Item -LiteralPath $Path
    if ($fi.Length -lt 1000000) { return $false }
    $fs = [System.IO.File]::OpenRead($Path)
    try {
        $buf = New-Object byte[] 2
        $n = $fs.Read($buf, 0, 2)
        return ($n -eq 2 -and $buf[0] -eq 0x4D -and $buf[1] -eq 0x5A)
    } finally { $fs.Dispose() }
}

function Get-BackupContext([string]$Root) {
    $dir = Join-Path $Root $BACKUP_DIR
    $filesDir = Join-Path $dir "files"
    $indexPath = Join-Path $dir "backup-index.json"
    $index = $null
    if (Test-Path -LiteralPath $indexPath -PathType Leaf) {
        try { $index = Get-JsonFile $indexPath } catch { Fail ("备份索引损坏，无法读取：" + $indexPath) }
    }
    return @{ Root = $Root; Dir = $dir; FilesDir = $filesDir; IndexPath = $indexPath; Index = $index }
}

function Backup-File($Ctx, [string]$Rel) {
    $relNorm = $Rel.Replace("\", "/")
    if ($null -ne $Ctx.Index -and (Has-Prop $Ctx.Index $relNorm)) { return }
    $src = Join-Path $Ctx.Root $relNorm
    if (-not (Test-Path -LiteralPath $src -PathType Leaf)) { return }
    $bytes = [System.IO.File]::ReadAllBytes($src)
    Write-BytesAtomic (Join-Path $Ctx.FilesDir $relNorm) $bytes
    if ($null -eq $Ctx.Index) { $Ctx.Index = New-Object PSObject }
    $sha = Get-Sha256Bytes $bytes
    $Ctx.Index | Add-Member -NotePropertyName $relNorm -NotePropertyValue $sha -Force
    Write-TextAtomic $Ctx.IndexPath (Get-JsonText $Ctx.Index)
}

function Restore-AllBackups($Ctx) {
    if (-not (Test-Path -LiteralPath $Ctx.IndexPath -PathType Leaf)) {
        Fail ("未找到备份索引 " + $Ctx.IndexPath + "，无法还原。")
    }
    $index = Get-JsonFile $Ctx.IndexPath
    $restored = New-Object System.Collections.Generic.List[string]
    foreach ($p in $index.PSObject.Properties) {
        $relNorm = $p.Name
        $expected = [string]$p.Value
        $bpath = Join-Path $Ctx.FilesDir $relNorm
        if (-not (Test-Path -LiteralPath $bpath -PathType Leaf) -or (Get-Sha256File $bpath) -ne $expected.ToLowerInvariant()) {
            Fail ("备份文件损坏或缺失：" + $bpath)
        }
        $target = Join-Path $Ctx.Root $relNorm
        if ((Test-Path -LiteralPath $target -PathType Leaf) -and (Get-Sha256File $target) -eq $expected.ToLowerInvariant()) { continue }
        Write-BytesAtomic $target ([System.IO.File]::ReadAllBytes($bpath))
        $restored.Add($relNorm)
    }
    return $restored.ToArray()
}

function Load-Manifest([string]$Root) {
    $mPath = Join-Path $Root $MANIFEST
    $sPath = Join-Path $Root $MANIFEST_SHA
    if (-not (Test-Path -LiteralPath $mPath -PathType Leaf) -or -not (Test-Path -LiteralPath $sPath -PathType Leaf)) {
        Fail ($Root + " 下未找到 " + $MANIFEST + " / " + $MANIFEST_SHA + "。该目录可能尚未完成 Native Setup（原生模式设置），请改用手动覆盖包在运行设置前覆盖，或重新运行 Native Setup。")
    }
    $raw = [System.IO.File]::ReadAllBytes($mPath)
    $recText = [System.IO.File]::ReadAllText($sPath, [System.Text.Encoding]::UTF8)
    $recorded = @($recText.Trim() -split "\s+" | Where-Object { $_ -ne "" })
    if ($recorded.Count -eq 0 -or $recorded[0].ToLowerInvariant() -ne (Get-Sha256Bytes $raw)) {
        Fail ($MANIFEST + " 与 " + $MANIFEST_SHA + " 不一致，文件曾被外部改动。请先恢复官方清单或重新运行原生模式设置。")
    }
    try { $manifestObj = ([System.Text.Encoding]::UTF8.GetString($raw) | ConvertFrom-Json) }
    catch { Fail ("无法解析 " + $MANIFEST + "：" + $_.Exception.Message) }
    if ($manifestObj.schema_version -ne 1 -or -not (Has-Prop $manifestObj "flags") -or -not $manifestObj.flags.direct_boot) {
        Fail ($MANIFEST + " 不是受支持的 direct_boot 原生安装清单。")
    }
    if (-not (Has-Prop $manifestObj "output_sha256") -or -not (Has-Prop $manifestObj.output_sha256 $RUNTIME)) {
        Fail ($MANIFEST + " 的 output_sha256 缺少 " + $RUNTIME + "。")
    }
    return $manifestObj
}

function Verify-ReadyLikeLauncher([string]$Root) {
    $checks = New-Object System.Collections.Generic.List[string]
    $manifestObj = Load-Manifest $Root
    $outputs = $manifestObj.output_sha256
    $jPath = Join-Path $Root $JOURNAL
    $journal = $null
    if (Test-Path -LiteralPath $jPath -PathType Leaf) {
        try { $journal = Get-JsonFile $jPath } catch { Fail ("无法解析 " + $JOURNAL + "：" + $_.Exception.Message) }
    }

    foreach ($name in @($NATIVE_EXE, $HAL, $RUNTIME)) {
        $p = Join-Path $Root $name
        if (-not (Test-Path -LiteralPath $p -PathType Leaf)) { Fail ("根目录缺少 " + $name) }
        $actual = Get-Sha256File $p
        if (-not (Has-Prop $outputs $name) -or $outputs.$name -ne $actual) { Fail ("根目录 " + $name + " 哈希与清单不一致") }
    }
    $checks.Add("根目录 larp.exe / larp_hal.dll / larp_runtime.dll 与清单哈希一致")

    $halStaged = Join-Path $Root (Join-Path $TOOLS $HAL)
    if ((Test-Path -LiteralPath $halStaged -PathType Leaf) -and (Get-Sha256File $halStaged) -ne $outputs.$HAL) {
        Fail ($TOOLS + "\" + $HAL + " 与清单不一致")
    }

    $variant = "generic"
    if ($null -ne $journal -and (Has-Prop $journal "conversion") -and (Has-Prop $journal.conversion "runtime_variant")) {
        $v = [string]$journal.conversion.runtime_variant
        if ($v -eq "znver5" -or $v -eq "generic") { $variant = $v }
    }
    $stagedName = $RUNTIME
    if ($variant -eq "znver5") { $stagedName = $ZN5_RUNTIME }
    $stagedRuntime = Join-Path $Root (Join-Path $TOOLS $stagedName)
    if ((Test-Path -LiteralPath $stagedRuntime -PathType Leaf) -and (Get-Sha256File $stagedRuntime) -ne $outputs.$RUNTIME) {
        Fail ("暂存运行时 " + $stagedRuntime + " 哈希与清单不一致")
    }
    $checks.Add("当前变体 (" + $variant + ") 的暂存运行时与清单哈希一致")

    $rootRuntimeSha = Get-Sha256File (Join-Path $Root $RUNTIME)
    if ($null -ne $journal -and (Has-Prop $journal "conversion") -and $null -ne $journal.conversion) {
        if ((Has-Prop $journal "pending") -and $null -ne $journal.pending) {
            Fail "安装日志中存在未完成的 pending 操作，请先完成或恢复设置"
        }
        if ((Has-Prop $journal.conversion "runtime_sha256") -and $journal.conversion.runtime_sha256 -ne $rootRuntimeSha) {
            Fail "安装日志 conversion.runtime_sha256 与当前运行时不一致"
        }
        $checks.Add("moonshot-setup.json conversion.runtime_sha256 已同步")
    }

    if ($null -ne $journal -and (Has-Prop $journal "shaders") -and $null -ne $journal.shaders) {
        $shaders = $journal.shaders
        $state = ""
        if (Has-Prop $shaders "state") { $state = [string]$shaders.state }
        if ($state -eq "local-pack") {
            if (-not (Has-Prop $shaders "key")) { Fail "moonshot-setup.json 缺少 shaders.key" }
            $key = $shaders.key
            if (-not (Has-Prop $key "runtime_sha256") -or $key.runtime_sha256 -ne $rootRuntimeSha) {
                Fail "shaders.key.runtime_sha256 与当前运行时不一致"
            }
            $relManifest = Join-Path $Root $RELEASE
            if ((Has-Prop $key "cache_epoch") -and $null -ne $key.cache_epoch -and (Test-Path -LiteralPath $relManifest -PathType Leaf)) {
                $rm = Get-JsonFile $relManifest
                if ([string]$key.cache_epoch -ne [string]$rm.shader_cache_epoch) {
                    Fail ("着色器缓存 epoch 不一致（" + $key.cache_epoch + " != " + $rm.shader_cache_epoch + "）")
                }
            }
            $packDir = Join-Path $Root (Join-Path "cache" (Join-Path "baked" "shaders"))
            $dataF = Join-Path $packDir "shaders.data"
            $idxF = Join-Path $packDir "shaders.index"
            $minBytes = 0
            if ((Has-Prop $shaders "pack") -and (Has-Prop $shaders.pack "data_bytes")) { $minBytes = [int64]$shaders.pack.data_bytes }
            $sizeOk = $false
            if (Test-Path -LiteralPath $dataF -PathType Leaf) {
                $sizeOk = ((Get-Item -LiteralPath $dataF).Length -ge $minBytes)
            }
            if (-not (Test-Path -LiteralPath $idxF -PathType Leaf) -or -not $sizeOk) {
                Fail "本地预烘焙着色器包文件缺失或不完整"
            }
            if (Has-Prop $key "input_sha256" -and $null -ne $key.input_sha256) {
                foreach ($ip in $key.input_sha256.PSObject.Properties) {
                    $pStr = $ip.Name
                    $expSha = ([string]$ip.Value).ToLowerInvariant()
                    if (-not (Test-Path -LiteralPath $pStr -PathType Leaf) -or (Get-Sha256File $pStr) -ne $expSha) {
                        Fail ("着色器输入文件已变化：" + $pStr)
                    }
                }
            }
            $checks.Add("本地预烘焙着色器包关联校验通过")
        }
    }
    return $checks.ToArray()
}

function Invoke-ApplyPatch([string]$Root, [string]$Payload) {
    $manifestObj = Load-Manifest $Root

    $variant = "generic"
    $jPath = Join-Path $Root $JOURNAL
    if (Test-Path -LiteralPath $jPath -PathType Leaf) {
        try {
            $j = Get-JsonFile $jPath
            if ((Has-Prop $j "conversion") -and $null -ne $j.conversion -and (Has-Prop $j.conversion "runtime_variant") -and -not [string]::IsNullOrWhiteSpace([string]$j.conversion.runtime_variant)) {
                $variant = [string]$j.conversion.runtime_variant
            }
        } catch { Fail ("无法解析 " + $JOURNAL + "：" + $_.Exception.Message) }
    }
    if ($variant -ne "znver5" -and $variant -ne "generic") { $variant = "generic" }

    $payloadGeneric = Join-Path $Payload $RUNTIME
    $payloadZn5 = Join-Path $Payload $ZN5_RUNTIME
    if (-not (Test-PeImage $payloadGeneric)) { Fail ("未在 " + $Payload + " 找到有效的汉化 " + $RUNTIME + "（需为编译产出的 PE 文件）。请确认已把自动包完整解压。") }
    if (-not (Test-PeImage $payloadZn5)) { Fail ("未在 " + $Payload + " 找到有效的汉化 " + $ZN5_RUNTIME + "（需为编译产出的 PE 文件）。请确认已把自动包完整解压。") }

    $chosenRuntime = $payloadGeneric
    if ($variant -eq "znver5") { $chosenRuntime = $payloadZn5 }

    $pids = Get-RunningLarpPids
    if ($pids.Count -gt 0) {
        Fail ("检测到 larp 相关进程正在运行（PID: " + ($pids -join ", ") + "），请先关闭游戏和启动器再执行。")
    }

    $ctx = Get-BackupContext $Root
    $relTargets = @($RUNTIME, ($TOOLS + "/" + $RUNTIME), ($TOOLS + "/" + $ZN5_RUNTIME), $MANIFEST, $MANIFEST_SHA)
    if (Test-Path -LiteralPath (Join-Path $Payload $LAUNCHER) -PathType Leaf) { $relTargets += $LAUNCHER }
    if (Test-Path -LiteralPath $jPath -PathType Leaf) { $relTargets += $JOURNAL }
    if (Test-Path -LiteralPath (Join-Path $Root $RELEASE) -PathType Leaf) { $relTargets += $RELEASE }
    foreach ($rel in $relTargets) { Backup-File $ctx $rel }

    # 1. 放置运行时与启动器
    Write-BytesAtomic (Join-Path $Root $RUNTIME) ([System.IO.File]::ReadAllBytes($chosenRuntime))
    Write-BytesAtomic (Join-Path $Root (Join-Path $TOOLS $RUNTIME)) ([System.IO.File]::ReadAllBytes($payloadGeneric))
    Write-BytesAtomic (Join-Path $Root (Join-Path $TOOLS $ZN5_RUNTIME)) ([System.IO.File]::ReadAllBytes($payloadZn5))
    $payloadLauncher = Join-Path $Payload $LAUNCHER
    if (Test-Path -LiteralPath $payloadLauncher -PathType Leaf) {
        if (-not (Test-PeImage $payloadLauncher)) { Fail ($payloadLauncher + " 不是有效的可执行文件。") }
        Write-BytesAtomic (Join-Path $Root $LAUNCHER) ([System.IO.File]::ReadAllBytes($payloadLauncher))
    }

    # 2. 更新 larp-manifest.json 及旁路 sha256
    $newRootSha = Get-Sha256File (Join-Path $Root $RUNTIME)
    $manifestObj.output_sha256.$RUNTIME = $newRootSha
    $mText = Get-JsonText $manifestObj
    $mBytes = $UTF8NoBom.GetBytes($mText)
    Write-BytesAtomic (Join-Path $Root $MANIFEST) $mBytes
    $mShaBytes = [System.Text.Encoding]::ASCII.GetBytes((Get-Sha256Bytes $mBytes) + "`n")
    Write-BytesAtomic (Join-Path $Root $MANIFEST_SHA) $mShaBytes

    # 3. 更新 moonshot-setup.json（conversion 与 local-pack shaders.key）
    if (Test-Path -LiteralPath $jPath -PathType Leaf) {
        $j = Get-JsonFile $jPath
        if ((Has-Prop $j "conversion") -and $null -ne $j.conversion -and (Has-Prop $j.conversion "runtime_sha256")) {
            $j.conversion.runtime_sha256 = $newRootSha
        }
        if ((Has-Prop $j "shaders") -and $null -ne $j.shaders -and (Has-Prop $j.shaders "key") -and $null -ne $j.shaders.key -and (Has-Prop $j.shaders.key "runtime_sha256")) {
            $j.shaders.key.runtime_sha256 = $newRootSha
        }
        Write-TextAtomic $jPath (Get-JsonText $j)
    }

    # 4. 同步 release-manifest.json 的文件哈希表（不改版本号与 shader_cache_epoch）
    $rPath = Join-Path $Root $RELEASE
    if (Test-Path -LiteralPath $rPath -PathType Leaf) {
        try {
            $r = Get-JsonFile $rPath
            if ((Has-Prop $r "files") -and $null -ne $r.files) {
                $files = $r.files
                foreach ($rel in @($LAUNCHER, ($TOOLS + "/" + $RUNTIME), ($TOOLS + "/" + $ZN5_RUNTIME), $RUNTIME)) {
                    if ((Has-Prop $files $rel)) {
                        $target = Join-Path $Root $rel
                        if (Test-Path -LiteralPath $target -PathType Leaf) {
                            $entry = $files.$rel
                            $sha = Get-Sha256File $target
                            $len = (Get-Item -LiteralPath $target).Length
                            if ($null -ne $entry -and $entry -isnot [string] -and (Has-Prop $entry "sha256")) {
                                $entry.sha256 = $sha
                                if (Has-Prop $entry "size") { $entry.size = $len }
                            } else {
                                $files.$rel = $sha
                            }
                        }
                    }
                }
                Write-TextAtomic $rPath (Get-JsonText $r)
            }
        } catch {
            Write-Warn ("release-manifest.json 文件表未更新（不影响启动校验）：" + $_.Exception.Message)
        }
    }

    $checks = @(Verify-ReadyLikeLauncher $Root)
    Write-Host ""
    Write-Host "汉化补丁应用完成，自检通过：" -ForegroundColor Green
    foreach ($c in $checks) { Write-Host ("  - " + $c) }
    Write-Host ("原始文件已备份至：" + (Join-Path $Root $BACKUP_DIR))
    Write-Host "如需恢复官方英文版，请双击“还原英文.cmd”（或运行本脚本并加 -Restore 参数）。"
}

function Invoke-RestorePatch([string]$Root) {
    $pids = Get-RunningLarpPids
    if ($pids.Count -gt 0) {
        Fail ("检测到 larp 相关进程正在运行（PID: " + ($pids -join ", ") + "），请先关闭游戏和启动器再还原。")
    }
    $ctx = Get-BackupContext $Root
    $restored = @(Restore-AllBackups $ctx)
    $checks = @(Verify-ReadyLikeLauncher $Root)
    Write-Host ""
    Write-Host ("已还原 " + $restored.Count + " 个文件，自检通过：") -ForegroundColor Green
    foreach ($c in $checks) { Write-Host ("  - " + $c) }
}

try {
    $baseDir = $PSScriptRoot
    $root = Resolve-InstallDir $InstallDir

    $payload = $null
    if (-not [string]::IsNullOrWhiteSpace($PayloadDir)) {
        $payload = (Resolve-Path -LiteralPath $PayloadDir.Trim().Trim('"')).Path
    } elseif (Test-Path -LiteralPath (Join-Path $baseDir (Join-Path "zh_payload" $RUNTIME)) -PathType Leaf) {
        $payload = Join-Path $baseDir "zh_payload"
    } else {
        $payload = $baseDir
    }

    if ($Restore) { Invoke-RestorePatch $root }
    else { Invoke-ApplyPatch $root $payload }
    exit 0
} catch {
    Write-Host ""
    Write-Host ("错误：" + $_.Exception.Message) -ForegroundColor Red
    Write-Host ""
    exit 1
}