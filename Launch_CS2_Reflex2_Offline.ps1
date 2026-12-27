param(
    [ValidateSet("dx11", "vulkan")]
    [string]$Renderer = "dx11",
    [switch]$ShowIndicator,
    [int]$NgxLogLevel = 0,
    [switch]$NoProxy,
    [switch]$CleanupOnly,
    [string]$Cs2BinDir = "",
    [string]$LateWarpDll = ""
)

$ErrorActionPreference = "Stop"

$ProxyD3D11Src   = Join-Path $PSScriptRoot "bin\d3d11_proxy.dll"
$ProxyVulkanSrc  = Join-Path $PSScriptRoot "bin\vulkan_proxy.dll"
$TuningIni       = Join-Path $PSScriptRoot "reflex2_tuning.ini"
$ProxyLog        = Join-Path $PSScriptRoot "reflex2_proxy.log"
$StatusFile      = Join-Path $PSScriptRoot "reflex2_status.txt"

function Get-SteamLibraries {
    $roots = New-Object System.Collections.Generic.List[string]
    $regChecks = @(
        @{ Path = "HKCU:\Software\Valve\Steam"; Name = "SteamPath" },
        @{ Path = "HKLM:\SOFTWARE\WOW6432Node\Valve\Steam"; Name = "InstallPath" },
        @{ Path = "HKLM:\SOFTWARE\Valve\Steam"; Name = "InstallPath" }
    )
    foreach ($rc in $regChecks) {
        try {
            $val = (Get-ItemProperty -LiteralPath $rc.Path -Name $rc.Name -ErrorAction SilentlyContinue).($rc.Name)
            if ($val) {
                $norm = ($val -replace '/', '\').TrimEnd('\')
                if ((Test-Path -LiteralPath $norm) -and -not ($roots -contains $norm)) {
                    $roots.Add($norm)
                }
            }
        } catch { }
    }
    $fallback = "C:\Program Files (x86)\Steam"
    if ((Test-Path -LiteralPath $fallback) -and -not ($roots -contains $fallback)) {
        $roots.Add($fallback)
    }

    $libs = New-Object System.Collections.Generic.List[string]
    foreach ($r in $roots) {
        if (-not ($libs -contains $r)) { $libs.Add($r) }
        $vdf = Join-Path $r "steamapps\libraryfolders.vdf"
        if (Test-Path -LiteralPath $vdf) {
            try {
                $txt = Get-Content -LiteralPath $vdf -Raw -ErrorAction SilentlyContinue
                $matches = [regex]::Matches($txt, '"path"\s+"([^"]+)"')
                foreach ($m in $matches) {
                    $p = ($m.Groups[1].Value -replace '\\\\', '\').TrimEnd('\')
                    if ((Test-Path -LiteralPath $p) -and -not ($libs -contains $p)) {
                        $libs.Add($p)
                    }
                }
            } catch { }
        }
    }
    return $libs
}

function Find-Cs2BinDir([string]$OverrideDir) {
    if ($OverrideDir) {
        $exe = Join-Path $OverrideDir "cs2.exe"
        if (Test-Path -LiteralPath $exe) { return $OverrideDir }
        return $null
    }
    foreach ($lib in (Get-SteamLibraries)) {
        $cand = Join-Path $lib "steamapps\common\Counter-Strike Global Offensive\game\bin\win64"
        if (Test-Path -LiteralPath (Join-Path $cand "cs2.exe")) {
            return $cand
        }
    }
    return $null
}

function Test-NvidiaSignedDll([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path)) { return $false }
    try {
        $sig = Get-AuthenticodeSignature -LiteralPath $Path
        return ($sig.Status -eq "Valid" -and $sig.SignerCertificate.Subject -like "*NVIDIA Corporation*")
    } catch {
        return $false
    }
}

function Find-SignedLateWarpDll([string]$OverridePath, [string]$RepoRoot) {
    if ($OverridePath) {
        if (Test-NvidiaSignedDll $OverridePath) { return $OverridePath }
        return $null
    }

    foreach ($localCand in @(
        (Join-Path $RepoRoot "dll\nvngx_latewarp.dll"),
        (Join-Path $RepoRoot "nvngx_latewarp.dll")
    )) {
        if (Test-NvidiaSignedDll $localCand) {
            return $localCand
        }
    }
    return $null
}

function Read-StatusMap([string]$Path) {
    $map = @{}
    if (-not (Test-Path -LiteralPath $Path)) { return $map }
    try {
        $fs = [System.IO.File]::Open($Path, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
        try {
            $sr = New-Object System.IO.StreamReader($fs)
            while (-not $sr.EndOfStream) {
                $line = $sr.ReadLine()
                $eq = $line.IndexOf('=')
                if ($eq -gt 0) {
                    $map[$line.Substring(0, $eq).Trim()] = $line.Substring($eq + 1).Trim()
                }
            }
            $sr.Close()
        } finally {
            $fs.Close()
        }
    } catch { }
    return $map
}

function Pad-RightTrunc([string]$Text, [int]$Width) {
    if ($null -eq $Text) { $Text = "" }
    if ($Text.Length -gt $Width) { return $Text.Substring(0, $Width - 3) + "..." }
    return $Text.PadRight($Width)
}

function Draw-DashboardLine([string]$Label, [string]$Value, [ConsoleColor]$ValColor) {
    $valWidth = 63
    Write-Host "  | " -NoNewline -ForegroundColor DarkCyan
    Write-Host ($Label.PadRight(18)) -NoNewline -ForegroundColor Gray
    Write-Host ": " -NoNewline -ForegroundColor DarkGray
    Write-Host (Pad-RightTrunc $Value $valWidth) -NoNewline -ForegroundColor $ValColor
    Write-Host " |" -ForegroundColor DarkCyan
}

function Render-LiveDashboard([hashtable]$S, [int]$TopRow, [bool]$InPlace, [string]$DefaultRenderer) {
    $rend    = if ($S.ContainsKey("Renderer")) { $S["Renderer"] } else { $DefaultRenderer.ToUpper() }
    $state   = if ($S.ContainsKey("State")) { $S["State"] } else { "WAITING" }
    $res     = if ($S.ContainsKey("Resolution") -and $S["Resolution"] -ne "0x0") { $S["Resolution"] } else { "--" }
    $fps     = if ($S.ContainsKey("Fps")) { $S["Fps"] } else { "0.0" }
    $okCnt   = if ($S.ContainsKey("EvalOk")) { [uint64]$S["EvalOk"] } else { [uint64]0 }
    $failCnt = if ($S.ContainsKey("EvalFail")) { [uint64]$S["EvalFail"] } else { [uint64]0 }
    $subCnt  = if ($S.ContainsKey("SubviewGuarded")) { [uint64]$S["SubviewGuarded"] } else { [uint64]0 }
    $lastRes = if ($S.ContainsKey("LastResult")) { $S["LastResult"] } else { "--" }
    $warpOn  = if ($S.ContainsKey("WarpEnabled")) { $S["WarpEnabled"] -ne "0" } else { $true }
    $trans   = if ($S.ContainsKey("TranslationScale")) { $S["TranslationScale"] } else { "1.00" }
    $rot     = if ($S.ContainsKey("RotationScale")) { $S["RotationScale"] } else { "1.00" }
    $osdMode = if ($S.ContainsKey("OverlayMode")) { $S["OverlayMode"] } else { "1" }
    $minW    = if ($S.ContainsKey("MinViewportWidth")) { $S["MinViewportWidth"] } else { "640" }
    $gpuName = if ($S.ContainsKey("GpuName")) { $S["GpuName"] } else { "Detecting GPU..." }
    $gpuIds  = if ($S.ContainsKey("GpuIds")) { $S["GpuIds"] } else { "--" }
    $vramMB  = if ($S.ContainsKey("VramMB")) { $S["VramMB"] } else { "0" }
    $fl      = if ($S.ContainsKey("FeatureLevel")) { $S["FeatureLevel"] } else { $rend }
    $ngxVer  = if ($S.ContainsKey("NgxVersion")) { $S["NgxVersion"] } else { "nvngx_latewarp" }
    $hPtr    = if ($S.ContainsKey("HandlePtr")) { $S["HandlePtr"] } else { "0x0" }
    $frameId = if ($S.ContainsKey("FrameId")) { $S["FrameId"] } else { "0" }
    $evalUs  = if ($S.ContainsKey("EvalUs")) { $S["EvalUs"] } else { "0.0" }
    $resSum  = if ($S.ContainsKey("ResourceSummary")) { $S["ResourceSummary"] } else { "pending" }
    $sfDeg   = if ($S.ContainsKey("SubframeDeg")) { $S["SubframeDeg"] } else { "0.00" }
    $sfPx    = if ($S.ContainsKey("SubframePx")) { $S["SubframePx"] } else { "0.0" }
    $pkDeg   = if ($S.ContainsKey("PeakDeg")) { $S["PeakDeg"] } else { "0.00" }
    $pkPx    = if ($S.ContainsKey("PeakPx")) { $S["PeakPx"] } else { "0.0" }
    $pkPos   = if ($S.ContainsKey("PeakPos")) { $S["PeakPos"] } else { "0.00" }
    $shPct   = if ($S.ContainsKey("ShiftedPct")) { $S["ShiftedPct"] } else { "0" }
    $lastEv  = if ($S.ContainsKey("LastEvent")) { $S["LastEvent"] } else { "Starting CS2..." }

    switch ($state) {
        "WARPING" {
            $engText = "ACTIVE - WARPING FRAMES ($rend $fl @ $res)"
            $engColor = [ConsoleColor]::Green
        }
        "BYPASS_AB" {
            $engText = "A/B BASELINE - UNWARPED ($rend $fl @ $res)"
            $engColor = [ConsoleColor]::Yellow
        }
        "FALLBACK_ERROR" {
            $engText = "FALLBACK / ERROR ($lastRes - Hudless copy)"
            $engColor = [ConsoleColor]::Red
        }
        default {
            $engText = "WAITING (Load map & run: r_csgo_test1 1)"
            $engColor = [ConsoleColor]::Yellow
        }
    }

    $warpText  = if ($warpOn) { "ON   (NVSDK_NGX_Result=$lastRes | Reflex 2 Active)" } else { "OFF  (0-Delta Unwarped A/B Baseline)" }
    $warpColor = if ($warpOn) { [ConsoleColor]::Green } else { [ConsoleColor]::Yellow }

    $transVal = 1.0
    [void][double]::TryParse($trans, [System.Globalization.NumberStyles]::Float, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$transVal)
    if ([Math]::Abs($transVal) -lt 0.001) {
        $transText  = "$trans [ROTATION-ONLY: No AK Strafe Warp!]"
        $transColor = [ConsoleColor]::Cyan
    } elseif ([Math]::Abs($transVal - 1.0) -lt 0.001) {
        $transText  = "$trans (Full 6-DOF: Strafe + Aim Default)"
        $transColor = [ConsoleColor]::White
    } else {
        $transText  = "$trans (Partial Positional Strafe Warp)"
        $transColor = [ConsoleColor]::Cyan
    }

    $rotVal = 1.0
    [void][double]::TryParse($rot, [System.Globalization.NumberStyles]::Float, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$rotVal)
    if ([Math]::Abs($rotVal - 1.0) -lt 0.001) {
        $rotText  = "${rot}x (Normal Mouse-Aim Warp)"
        $rotColor = [ConsoleColor]::White
    } elseif ($rotVal -gt 1.01) {
        $rotText  = "${rot}x [EXAGGERATED - Great for Edge Inspect]"
        $rotColor = [ConsoleColor]::Magenta
    } elseif ([Math]::Abs($rotVal) -lt 0.001) {
        $rotText  = "${rot}x [ROTATION WARP DISABLED]"
        $rotColor = [ConsoleColor]::Yellow
    } else {
        $rotText  = "${rot}x (Reduced Mouse-Aim Warp)"
        $rotColor = [ConsoleColor]::Yellow
    }

    $osdText = switch ($osdMode) {
        "1" { "ON - Left Below Radar (Composited by NGX CUDA)" }
        "2" { "ON - Top-Right Corner (Composited by NGX CUDA)" }
        default { "OFF (Hidden)" }
    }
    $osdColor = if ($osdMode -eq "0") { [ConsoleColor]::DarkGray } else { [ConsoleColor]::Green }

    $gpuText   = "$gpuName (PCI $gpuIds | ${vramMB}MB)"
    $ngxText   = "nvngx_latewarp.dll $ngxVer | FeatID=15 | H=$hPtr"
    $tputText  = "$fps FPS | Eval=${evalUs}us | FrameID=#$frameId | Ok=$($okCnt.ToString('N0'))"
    $tputColor = if ($failCnt -gt 0 -and $okCnt -eq 0) { [ConsoleColor]::Red } elseif ($okCnt -gt 0) { [ConsoleColor]::Green } else { [ConsoleColor]::DarkGray }
    $aimText   = "Now ${sfDeg}d(${sfPx}px) | Pk ${pkDeg}d(${pkPx}px) | Shifted=${shPct}% dP=${pkPos}u"
    $guardText = "ACTIVE (MinW=${minW}px | Guarded=$subCnt | Errors=$failCnt)"

    if ($InPlace) {
        try { [Console]::SetCursorPosition(0, $TopRow) } catch { }
    }

    Write-Host "  +========================= LIVE REFLEX 2 TECHNICAL TELEMETRY ==========================+" -ForegroundColor DarkCyan
    Draw-DashboardLine "Engine Status"      $engText   $engColor
    Draw-DashboardLine "GPU / API"          $gpuText   ([ConsoleColor]::White)
    Draw-DashboardLine "NGX LateWarp"       $ngxText   ([ConsoleColor]::Cyan)
    Draw-DashboardLine "Eval / FrameID"     $tputText  $tputColor
    Draw-DashboardLine "Bound Buffers"      $resSum    ([ConsoleColor]::DarkGray)
    Draw-DashboardLine "Sub-Frame Warp"     $aimText   ([ConsoleColor]::Cyan)
    Draw-DashboardLine "[F8] Frame Warp"    $warpText  $warpColor
    Draw-DashboardLine "[F7] Translation"   $transText $transColor
    Draw-DashboardLine "[F6] Rotation"      $rotText   $rotColor
    Draw-DashboardLine "[F9] In-Game OSD"   $osdText   $osdColor
    Draw-DashboardLine "Viewport Guard"     $guardText ([ConsoleColor]::DarkGreen)
    Draw-DashboardLine "Last Event"         $lastEv    ([ConsoleColor]::White)
    Write-Host "  +======================================================================================+" -ForegroundColor DarkCyan
}

function Remove-FileWithRetry([string]$Path, [int]$Attempts = 15, [int]$DelayMs = 200) {
    if (-not (Test-Path -LiteralPath $Path)) { return $true }
    for ($i = 0; $i -lt $Attempts; $i++) {
        Remove-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue
        if (-not (Test-Path -LiteralPath $Path)) { return $true }
        Start-Sleep -Milliseconds $DelayMs
    }
    return (-not (Test-Path -LiteralPath $Path))
}

# Prevent 80-column Windows 10 conhost.exe from line-wrapping the 90-col dashboard
try {
    if (-not [Console]::IsOutputRedirected) {
        if ([Console]::BufferWidth -lt 94) {
            [Console]::BufferWidth = [Math]::Max([Console]::BufferWidth, 100)
        }
        if ([Console]::WindowWidth -lt 94) {
            [Console]::WindowWidth = [Math]::Min(100, [Console]::LargestWindowWidth)
        }
    }
} catch { }

Write-Host "==============================================================================" -ForegroundColor Cyan
Write-Host "  CS2 NVIDIA Reflex 2 (LateWarp) Offline (-insecure) Enabler & Telemetry      " -ForegroundColor Cyan
function Remove-FileWithRetry([string]$Path, [int]$Attempts = 15, [int]$DelayMs = 200) {
    if (-not (Test-Path -LiteralPath $Path)) { return $true }
    for ($i = 0; $i -lt $Attempts; $i++) {
        Remove-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue
        if (-not (Test-Path -LiteralPath $Path)) { return $true }
        Start-Sleep -Milliseconds $DelayMs
    }
    return (-not (Test-Path -LiteralPath $Path))
}

# Prevent 80-column Windows 10 conhost.exe from line-wrapping the 90-col dashboard
try {
    if (-not [Console]::IsOutputRedirected) {
        if ([Console]::BufferWidth -lt 94) {
            [Console]::BufferWidth = [Math]::Max([Console]::BufferWidth, 100)
        }
        if ([Console]::WindowWidth -lt 94) {
            [Console]::WindowWidth = [Math]::Min(100, [Console]::LargestWindowWidth)
        }
    }
} catch { }

Write-Host "==============================================================================" -ForegroundColor Cyan
Write-Host ""

if ($CleanupOnly) {
    if (Get-Process -Name "cs2" -ErrorAction SilentlyContinue) {
        Write-Host "[WARNING] cs2.exe is currently running. Close CS2 first so locked DLLs can be removed." -ForegroundColor Yellow
    }
    $targets = New-Object System.Collections.Generic.List[string]
    if ($Cs2BinDir) {
        if (Test-Path -LiteralPath (Join-Path $Cs2BinDir "cs2.exe")) { $targets.Add($Cs2BinDir) }
    } else {
        foreach ($lib in (Get-SteamLibraries)) {
            $cand = Join-Path $lib "steamapps\common\Counter-Strike Global Offensive\game\bin\win64"
            if ((Test-Path -LiteralPath (Join-Path $cand "cs2.exe")) -and -not ($targets -contains $cand)) {
                $targets.Add($cand)
            }
        }
    }
    if ($targets.Count -eq 0) {
        Write-Host "[INFO] Could not auto-locate any CS2 installation." -ForegroundColor Yellow
        exit 0
    }
    $failed = $false
    foreach ($binDir in $targets) {
        Write-Host "Checking CS2 bin: $binDir" -ForegroundColor Cyan
        foreach ($f in @("nvngx_latewarp.dll", "d3d11.dll", "vulkan-1.dll", "reflex2_runtime_dir.txt")) {
            $fp = Join-Path $binDir $f
            if (Test-Path -LiteralPath $fp) {
                $removed = Remove-FileWithRetry $fp 8 150
                if (-not $removed) {
                    Write-Host "  [WARNING] Could not delete $fp (close CS2 or run as Administrator)" -ForegroundColor Red
                    $failed = $true
                } else {
                    Write-Host "  [CLEANUP OK] Deleted $f" -ForegroundColor Green
                }
            } else {
                Write-Host "  [CLEAN] $f not present" -ForegroundColor DarkGray
            }
        }
    }
    if ($failed) {
        exit 1
    }
    Write-Host ""
    Write-Host "[VERIFIED CLEAN] CS2 bin\win64 is 100% clean and safe for normal online VAC/FACEIT play." -ForegroundColor Green
    exit 0
}

# 1. Refuse to touch files if CS2 is already running, and verify Steam is open
if (Get-Process -Name "cs2" -ErrorAction SilentlyContinue) {
    Write-Host "[ABORT] cs2.exe is already running. Close CS2 completely first, then re-run this script." -ForegroundColor Red
    exit 1
}
if (-not (Get-Process -Name "steam" -ErrorAction SilentlyContinue)) {
    Write-Host "[ABORT] Steam is not running. Open Steam and sign in first, then re-run this launcher." -ForegroundColor Red
    exit 1
}

# Strip Mark-of-the-Web (Zone.Identifier) if extracted from a downloaded ZIP
try {
    Get-ChildItem -LiteralPath $PSScriptRoot -Recurse -File -ErrorAction SilentlyContinue |
        Unblock-File -ErrorAction SilentlyContinue
} catch { }

# Informational NVIDIA GPU & driver pre-flight check
try {
    $gpus = $null
    if (Get-Command Get-CimInstance -ErrorAction SilentlyContinue) {
        $gpus = Get-CimInstance -ClassName Win32_VideoController -ErrorAction SilentlyContinue
    } elseif (Get-Command Get-WmiObject -ErrorAction SilentlyContinue) {
        $gpus = Get-WmiObject -Class Win32_VideoController -ErrorAction SilentlyContinue
    }
    $nvGpus = @($gpus | Where-Object { $_.Name -like "*NVIDIA*" -or $_.AdapterCompatibility -like "*NVIDIA*" })
    if ($nvGpus.Count -gt 0) {
        $primaryNv = $nvGpus[0]
        Write-Host "[OK] Detected GPU: $($primaryNv.Name) (Driver $($primaryNv.DriverVersion))" -ForegroundColor Green
    } else {
        Write-Host "[WARNING] No NVIDIA RTX GPU detected. Reflex 2 (NGX LateWarp) requires an NVIDIA RTX 20/30/40/50 GPU." -ForegroundColor Yellow
    }
} catch { }

# 2. Auto-discover CS2 across all Steam library drives
$ResolvedCs2Bin = Find-Cs2BinDir $Cs2BinDir
if (-not $ResolvedCs2Bin) {
    Write-Host "[ERROR] Could not locate CS2 (cs2.exe) in any Steam library." -ForegroundColor Red
    Write-Host "        Pass -Cs2BinDir `"X:\Path\To\Counter-Strike Global Offensive\game\bin\win64`" explicitly." -ForegroundColor Yellow
    exit 1
}
$Cs2Exe          = Join-Path $ResolvedCs2Bin "cs2.exe"
$TargetLateWarp  = Join-Path $ResolvedCs2Bin "nvngx_latewarp.dll"
$TargetD3D11     = Join-Path $ResolvedCs2Bin "d3d11.dll"
$TargetVulkan    = Join-Path $ResolvedCs2Bin "vulkan-1.dll"
$TargetRuntimePt = Join-Path $ResolvedCs2Bin "reflex2_runtime_dir.txt"
Write-Host "[OK] Found CS2: $ResolvedCs2Bin" -ForegroundColor Green

# Verify write permissions to CS2 bin\win64 before staging
$WriteProbe = Join-Path $ResolvedCs2Bin ".reflex2_write_test"
try {
    [System.IO.File]::WriteAllText($WriteProbe, "ok")
    Remove-Item -LiteralPath $WriteProbe -Force -ErrorAction SilentlyContinue
} catch {
    Write-Host "[ERROR] Permission denied writing to CS2 bin\win64 ($ResolvedCs2Bin)." -ForegroundColor Red
    Write-Host "        Right-click the .cmd launcher and choose 'Run as administrator'." -ForegroundColor Yellow
    exit 1
}

# 3. Verify bundled official NVIDIA-signed dll\nvngx_latewarp.dll
$SourceDll = Find-SignedLateWarpDll $LateWarpDll $PSScriptRoot
if (-not $SourceDll) {
    Write-Host "[ERROR] Missing or invalid NVIDIA-signed nvngx_latewarp.dll in dll\nvngx_latewarp.dll." -ForegroundColor Red
    Write-Host "        Ensure an official NVIDIA-signed nvngx_latewarp.dll is present in dll\nvngx_latewarp.dll" -ForegroundColor Yellow
    Write-Host "        or pass -LateWarpDll <path> explicitly." -ForegroundColor Yellow
    exit 1
}
$LateWarpVer = "unknown"
try {
    $fi = (Get-Item -LiteralPath $SourceDll).VersionInfo
    $LateWarpVer = "{0}.{1}.{2}.{3}" -f $fi.FileMajorPart, $fi.FileMinorPart, $fi.FileBuildPart, $fi.FilePrivatePart
} catch { }
Write-Host "[OK] Verified bundled dll\nvngx_latewarp.dll (NVIDIA-signed v$LateWarpVer)" -ForegroundColor Green

$ProxySrc = if ($Renderer -eq "dx11") { $ProxyD3D11Src } else { $ProxyVulkanSrc }
$ProxyDst = if ($Renderer -eq "dx11") { $TargetD3D11 } else { $TargetVulkan }
if (-not $NoProxy -and -not (Test-Path -LiteralPath $ProxySrc)) {
    Write-Host "[ERROR] Missing compiled proxy DLL: $ProxySrc (run build_proxies.bat first)" -ForegroundColor Red
    exit 1
}

# 4. Build strictly offline (-insecure) launch arguments
$LaunchArgs = @(
    "-steam",
    "-insecure",
    "-rtest1",
    "-console",
    "+con_enable", "1",
    "+r_low_latency", "1",
    "+r_csgo_test1", "0"
)
if ($Renderer -eq "vulkan") {
    $LaunchArgs += "-vulkan"
} else {
    $LaunchArgs += @("-dx11", "+r_dx11_software_cmd_lists", "1")
}

$NgxLogDir = Join-Path $PSScriptRoot "ngx_logs"
if ($NgxLogLevel -gt 0) {
    New-Item -ItemType Directory -Path $NgxLogDir -Force | Out-Null
}

$dashTop = -1
$canInPlace = $false
$dashRows = 14
try {
    foreach ($stale in @($TargetD3D11, $TargetVulkan, $TargetRuntimePt)) {
        if (Test-Path -LiteralPath $stale) {
            Remove-Item -LiteralPath $stale -Force -ErrorAction SilentlyContinue
        }
    }
    foreach ($oldFile in @($ProxyLog, $StatusFile, "$StatusFile.tmp")) {
        if (Test-Path -LiteralPath $oldFile) {
            Remove-Item -LiteralPath $oldFile -Force -ErrorAction SilentlyContinue
        }
    }

    Copy-Item -LiteralPath $SourceDll -Destination $TargetLateWarp -Force
    Write-Host "[OK] Temporarily staged nvngx_latewarp.dll -> CS2 bin\win64" -ForegroundColor Green

    if (-not $NoProxy) {
        Copy-Item -LiteralPath $ProxySrc -Destination $ProxyDst -Force
        [System.IO.File]::WriteAllText($TargetRuntimePt, $PSScriptRoot, (New-Object System.Text.UTF8Encoding($false)))
        Write-Host "[OK] Temporarily staged $(Split-Path -Leaf $ProxySrc) -> $(Split-Path -Leaf $ProxyDst)" -ForegroundColor Green
    }
    if ($ShowIndicator) {
        Write-Host "[OK] NGX on-screen indicator enabled (__NGX_SHOW_INDICATOR=1024)" -ForegroundColor Green
    }

    Write-Host ""
    Write-Host "Renderer: $($Renderer.ToUpper())  |  Mode: OFFLINE (-insecure)  |  INI: reflex2_tuning.ini" -ForegroundColor Yellow
    Write-Host "In-Game : Load a local map (map de_dust2), run 'r_csgo_test1 1', set MSAA=None/CMAA2" -ForegroundColor DarkGray
    Write-Host "Hotkeys : [F6] RotScale | [F7] Trans (0.00=Rot-Only) | [F8] Warp ON/OFF | [F9] OSD Pos/Off | [F10] Log Proof" -ForegroundColor Cyan
    Write-Host ""

    $env:CS2_REFLEX2_INI = $TuningIni
    $env:CS2_REFLEX2_STATUS = $StatusFile

    if ($NgxLogLevel -gt 0) {
        $env:__NGX_ENABLE_OVERRIDE_LOG_PATH = "1"
        $env:__NGX_LOG_PATH_OVERRIDE = $NgxLogDir
        $env:__NGX_LOG_LEVEL = "$NgxLogLevel"
    } else {
        Remove-Item Env:\__NGX_ENABLE_OVERRIDE_LOG_PATH -ErrorAction SilentlyContinue
        Remove-Item Env:\__NGX_LOG_PATH_OVERRIDE -ErrorAction SilentlyContinue
        Remove-Item Env:\__NGX_LOG_LEVEL -ErrorAction SilentlyContinue
    }
    if ($ShowIndicator) {
        $env:__NGX_SHOW_INDICATOR = "1024"
    } else {
        Remove-Item Env:\__NGX_SHOW_INDICATOR -ErrorAction SilentlyContinue
    }

    $proc = Start-Process -FilePath $Cs2Exe -ArgumentList $LaunchArgs -WorkingDirectory $ResolvedCs2Bin -PassThru
    $launchTime = Get-Date

    try {
        $isRedir = $false
        try { $isRedir = [Console]::IsOutputRedirected } catch { $isRedir = $false }
        if (-not $isRedir) {
            for ($i = 0; $i -lt $dashRows; $i++) { Write-Host "" }
            $dashTop = [Math]::Max(0, [Console]::CursorTop - $dashRows)
            $canInPlace = $true
        }
    } catch {
        $canInPlace = $false
    }

    $lastSignature = ""
    $sawLongRunningCs2 = $false
    $initialExitElapsed = -1.0
    Render-LiveDashboard @{} $dashTop $canInPlace $Renderer

    while ($true) {
        Start-Sleep -Milliseconds 150
        $statusMap = Read-StatusMap $StatusFile
        $sigKey = ($statusMap.GetEnumerator() | Sort-Object Name | ForEach-Object { "$($_.Name)=$($_.Value)" }) -join ";"
        if ($sigKey -ne $lastSignature) {
            $lastSignature = $sigKey
            if ($canInPlace) {
                Render-LiveDashboard $statusMap $dashTop $true $Renderer
            } elseif ($statusMap.Count -gt 0) {
                Write-Host ("[{0}] State={1} FPS={2} Warp={3} Trans={4} Rot={5} Peak={6}px | {7}" -f (Get-Date -Format "HH:mm:ss"), $statusMap["State"], $statusMap["Fps"], $statusMap["WarpEnabled"], $statusMap["TranslationScale"], $statusMap["RotationScale"], $statusMap["PeakPx"], $statusMap["LastEvent"])
            }
        }

        $elapsedSec = ((Get-Date) - $launchTime).TotalSeconds
        $running = Get-Process -Name "cs2" -ErrorAction SilentlyContinue
        if ($proc.HasExited -and $initialExitElapsed -lt 0) {
            $initialExitElapsed = $elapsedSec
        }
        if ($running -and ($elapsedSec -gt 8 -or $proc.HasExited)) {
            $sawLongRunningCs2 = $true
        }
        if ($proc.HasExited -and -not $running) {
            if ($sawLongRunningCs2 -or $initialExitElapsed -ge 10 -or $elapsedSec -ge 60) {
                break
            }
        }
    }

    if ($canInPlace) {
        try { [Console]::SetCursorPosition(0, $dashTop + $dashRows) } catch { }
    }
}
finally {
    $allClean = $true
    foreach ($staged in @($TargetLateWarp, $TargetD3D11, $TargetVulkan, $TargetRuntimePt)) {
        if (-not (Remove-FileWithRetry $staged 15 200)) {
            $allClean = $false
            Write-Host "[WARNING] Could not remove $staged. Run Cleanup_Restore_CS2.cmd as Administrator before playing online!" -ForegroundColor Red
        }
    }
    if ($allClean) {
        Write-Host ""
        Write-Host "[CLEANUP OK] Removed all temporary staged files from CS2 bin\win64." -ForegroundColor Green
        Write-Host "             CS2 is 100% clean and safe for normal online VAC/FACEIT play." -ForegroundColor Green
    }
}
