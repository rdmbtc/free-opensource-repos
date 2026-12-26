<#
.SYNOPSIS
  Dr RDM Hardware & Tooling Compatibility Checker for the 10 Free Open-Source Repos.
  Inspects local RAM, 64-bit GPU VRAM (NVIDIA, AMD, Intel Arc), Node.js, Python, and FFmpeg
  (read-only, zero telemetry).
#>
$ErrorActionPreference = "SilentlyContinue"

Write-Host "`n=== DR RDM // LOCAL HARDWARE CHECK (10 OPEN-SOURCE REPOS) ===" -ForegroundColor Red

$os = Get-CimInstance Win32_OperatingSystem
$ramGb = if ($os -and $os.TotalVisibleMemorySize) { [math]::Round($os.TotalVisibleMemorySize / 1MB, 1) } else { 0.0 }

# Collect 64-bit VRAM from registry (avoids Win32_VideoController.AdapterRAM 4 GB uint32 cap on AMD/Intel GPUs)
$regGpus = @{}
Get-ItemProperty -Path "HKLM:\SYSTEM\ControlSet001\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\0*" -ErrorAction SilentlyContinue | ForEach-Object {
    $desc = $_."DriverDesc"
    $qw = $_."HardwareInformation.qwMemorySize"
    if ($desc -and $qw -and [double]$qw -gt 0) {
        $gb = [math]::Round(([double]$qw) / 1GB, 1)
        if (-not $regGpus.ContainsKey($desc) -or $gb -gt $regGpus[$desc]) {
            $regGpus[$desc] = $gb
        }
    }
}

$gpus = Get-CimInstance Win32_VideoController | Select-Object Name, AdapterRAM
$hasDedicatedGpu = $false
$maxVramGb = 0.0

Write-Host ("System RAM : {0} GB" -f $ramGb) -ForegroundColor White
foreach ($g in $gpus) {
    $vram = 0.0
    if ($g.Name -and $regGpus.ContainsKey($g.Name)) {
        $vram = $regGpus[$g.Name]
    } elseif ($g.AdapterRAM -gt 0) {
        $vram = [math]::Round(([double]$g.AdapterRAM) / 1GB, 1)
    }
    Write-Host ("GPU        : {0} (~{1} GB VRAM)" -f $g.Name, $vram) -ForegroundColor Gray
    if ($g.Name -match "NVIDIA|GeForce|RTX|GTX|Quadro|Tesla|Radeon RX|Radeon PRO|Instinct|Intel.*Arc") {
        $hasDedicatedGpu = $true
        if ($vram -gt $maxVramGb) { $maxVramGb = $vram }
    }
}

$nvidiaSmi = Get-Command nvidia-smi -ErrorAction SilentlyContinue
if ($nvidiaSmi) {
    $nvMem = & nvidia-smi --query-gpu=memory.total --format=csv,noheader,nounits 2>$null | Select-Object -First 1
    if ($nvMem -and ($nvMem.Trim() -match '^\d+(\.\d+)?$')) {
        $nvGb = [math]::Round(([double]$nvMem.Trim()) / 1024.0, 1)
        if ($nvGb -gt $maxVramGb) { $maxVramGb = $nvGb }
        $hasDedicatedGpu = $true
        Write-Host ("NVIDIA VRAM: {0} GB (via nvidia-smi)" -f $nvGb) -ForegroundColor Cyan
    }
}

$nodeCmd = Get-Command node -ErrorAction SilentlyContinue
$nodeVer = if ($nodeCmd) { (& node -v 2>$null).Trim() } else { "MISSING" }
$nodeOk = $false
if ($nodeVer -match '^v(\d+)\.(\d+)') {
    $maj = [int]$Matches[1]; $min = [int]$Matches[2]
    $nodeOk = ($maj -gt 22) -or ($maj -eq 22 -and $min -ge 19)
}

$pyCmd = Get-Command python -ErrorAction SilentlyContinue
if (-not $pyCmd) { $pyCmd = Get-Command python3 -ErrorAction SilentlyContinue }
$pyVer = if ($pyCmd) { (& $pyCmd.Source --version 2>&1 | Select-Object -First 1).ToString().Trim() } else { "MISSING" }
$pyOk = ($pyVer -match 'Python\s+\d+\.\d+')

$ffOk = [bool](Get-Command ffmpeg -ErrorAction SilentlyContinue)
$ffVer = if ($ffOk) { "INSTALLED" } else { "MISSING" }

Write-Host ("Node.js    : {0}  (HyperFrames needs >= v22.19)" -f $nodeVer)
Write-Host ("Python     : {0}" -f $pyVer)
Write-Host ("FFmpeg     : {0}" -f $ffVer)

Write-Host "`n--- LAPTOP & DESKTOP TOOLS (NO GPU REQUIRED) ---" -ForegroundColor Green
if ($nodeOk -and $ffOk) {
    Write-Host "  [OK]      #1 HyperFrames      (Node >= 22.19 & FFmpeg ready)" -ForegroundColor Green
} else {
    Write-Host ("  [INSTALL] #1 HyperFrames      (needs Node >= 22.19 [got {0}] & FFmpeg [{1}])" -f $nodeVer, $ffVer) -ForegroundColor Yellow
}
Write-Host "  [OK]      #2 OpenCut          (runs in browser: https://opencut.app)" -ForegroundColor Green
if ($ramGb -ge 8) {
    Write-Host "  [OK]      #3 ClipMint         (runs in browser: 8 GB+ RAM met)" -ForegroundColor Green
} else {
    Write-Host "  [WARN]    #3 ClipMint         (short clips ok; 8 GB+ RAM advised for 1hr+)" -ForegroundColor Yellow
}
Write-Host "  [OK]      #8 TeleDrive        (Windows installer + my.telegram.org API key)" -ForegroundColor Green
if ($pyOk) {
    Write-Host "  [OK]      #9 Ultralytics YOLO (YOLO26n runs fast on CPU; watch AGPL-3.0)" -ForegroundColor Green
    Write-Host "  [OK]      #10 LiveKit Agents  (console mode runs locally; bring API/local models)" -ForegroundColor Green
} else {
    Write-Host "  [INSTALL] #9 Ultralytics YOLO (install Python 3.10+ first; AGPL-3.0)" -ForegroundColor Yellow
    Write-Host "  [INSTALL] #10 LiveKit Agents  (install Python 3.10+ first)" -ForegroundColor Yellow
}

Write-Host "`n--- GPU-HEAVY TOOLS ---" -ForegroundColor Yellow
if ($hasDedicatedGpu -and $maxVramGb -ge 8) {
    Write-Host ("  [OK]      #4 VoxCPM2          (GPU detected: ~{0} GB VRAM)" -f $maxVramGb) -ForegroundColor Green
    Write-Host ("  [OK]      #5 Invoke 7         (FLUX.2 / SDXL / Wan 2.2 ready)") -ForegroundColor Green
    Write-Host ("  [OK]      #6 Deep-Live-Cam    (real-time GPU backend available; AGPL-3.0)") -ForegroundColor Green
    if ($ramGb -ge 32) {
        Write-Host ("  [OK]      #7 Project Maya     (check exact models at https://mayaengine.dev/planner/)") -ForegroundColor Green
    } else {
        Write-Host ("  [NOTE]    #7 Project Maya     (8 GB+ VRAM ok for 26B Inkling-2-Mini; 64 GB+ RAM needed for 200B-748B)") -ForegroundColor Yellow
    }
} elseif ($hasDedicatedGpu -and $maxVramGb -ge 4) {
    Write-Host ("  [LIMITED] #4 VoxCPM2          (~{0} GB VRAM detected; 8 GB+ recommended, or use llama.cpp-omni GGUF)" -f $maxVramGb) -ForegroundColor Yellow
    Write-Host ("  [LIMITED] #5 Invoke 7         (~{0} GB VRAM covers SD 1.5; FLUX/Wan 2.2 want 6-12 GB+)" -f $maxVramGb) -ForegroundColor Yellow
    Write-Host ("  [OK]      #6 Deep-Live-Cam    (GPU backend available; AGPL-3.0)" -f $maxVramGb) -ForegroundColor Green
    Write-Host ("  [SKIP]    #7 Project Maya     (starts at 8 GB+ VRAM + large RAM)" -f $maxVramGb) -ForegroundColor DarkYellow
} else {
    Write-Host "  [SLOW]    #4 VoxCPM2          (2B model is slow on CPU-only; try llama.cpp-omni GGUF)" -ForegroundColor DarkYellow
    Write-Host "  [SKIP]    #5 Invoke 7         (needs dedicated GPU with 4-12 GB+ VRAM)" -ForegroundColor DarkYellow
    Write-Host "  [SKIP]    #6 Deep-Live-Cam    (CPU mode is too slow for real-time)" -ForegroundColor DarkYellow
    Write-Host "  [SKIP]    #7 Project Maya     (needs 8 GB+ NVIDIA/AMD/Arc GPU + large RAM)" -ForegroundColor DarkYellow
}
Write-Host ""
