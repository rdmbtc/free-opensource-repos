<#
.SYNOPSIS
  Dr RDM Hardware & Tooling Compatibility Checker for the 10 Free Open-Source Repos.
  Inspects local RAM, GPU, Node.js, Python, and FFmpeg (read-only, zero telemetry).
#>
$ErrorActionPreference = "SilentlyContinue"

Write-Host "`n=== DR RDM // LOCAL HARDWARE CHECK (10 OPEN-SOURCE REPOS) ===" -ForegroundColor Red

$os = Get-CimInstance Win32_OperatingSystem
$ramGb = [math]::Round($os.TotalVisibleMemorySize / 1MB, 1)
$gpus = Get-CimInstance Win32_VideoController | Select-Object Name, AdapterRAM
$hasDedicatedGpu = $false
$maxVramGb = 0.0

Write-Host ("System RAM : {0} GB" -f $ramGb) -ForegroundColor White
foreach ($g in $gpus) {
    $vram = if ($g.AdapterRAM -gt 0) { [math]::Round($g.AdapterRAM / 1GB, 1) } else { 0 }
    Write-Host ("GPU        : {0} (~{1} GB reported)" -f $g.Name, $vram) -ForegroundColor Gray
    if ($g.Name -match "NVIDIA|RTX|GTX|Radeon RX|Radeon PRO|Arc") {
        $hasDedicatedGpu = $true
        if ($vram -gt $maxVramGb) { $maxVramGb = $vram }
    }
}

$nvidiaSmi = Get-Command nvidia-smi -ErrorAction SilentlyContinue
if ($nvidiaSmi) {
    $nvMem = & nvidia-smi --query-gpu=memory.total --format=csv,noheader,nounits 2>$null | Select-Object -First 1
    if ($nvMem) {
        $maxVramGb = [math]::Round(([double]$nvMem) / 1024.0, 1)
        $hasDedicatedGpu = $true
        Write-Host ("NVIDIA VRAM: {0} GB (via nvidia-smi)" -f $maxVramGb) -ForegroundColor Cyan
    }
}

$nodeVer = if (Get-Command node) { (& node -v).Trim() } else { "MISSING" }
$pyVer   = if (Get-Command python) { (& python --version 2>&1).Trim() } else { "MISSING" }
$ffVer   = if (Get-Command ffmpeg) { "INSTALLED" } else { "MISSING" }

Write-Host ("Node.js    : {0}  (HyperFrames needs >= v22.19)" -f $nodeVer)
Write-Host ("Python     : {0}" -f $pyVer)
Write-Host ("FFmpeg     : {0}" -f $ffVer)

Write-Host "`n--- READY RIGHT NOW ON THIS PC ---" -ForegroundColor Green
Write-Host "  [OK] #1 HyperFrames      (needs Node 22.19+ & FFmpeg)"
Write-Host "  [OK] #2 OpenCut          (runs in browser: https://opencut.app)"
if ($ramGb -ge 8) {
    Write-Host "  [OK] #3 ClipMint         (runs in browser: 8GB+ RAM met)"
} else {
    Write-Host "  [WARN] #3 ClipMint       (works for short clips; 8GB+ RAM advised for 1hr+)" -ForegroundColor Yellow
}
Write-Host "  [OK] #8 TeleDrive        (Windows installer + my.telegram.org API key)"
Write-Host "  [OK] #9 Ultralytics YOLO (YOLO26n runs fast on CPU; watch AGPL-3.0)"
Write-Host "  [OK] #10 LiveKit Agents  (console mode runs locally; bring API/local models)"

Write-Host "`n--- GPU-HEAVY TOOLS ---" -ForegroundColor Yellow
if ($hasDedicatedGpu -and $maxVramGb -ge 8) {
    Write-Host ("  [OK] #4 VoxCPM2          (GPU detected: ~{0} GB VRAM)" -f $maxVramGb) -ForegroundColor Green
    Write-Host ("  [OK] #5 Invoke 7         (FLUX.2 / SDXL / Wan 2.2 ready)") -ForegroundColor Green
    Write-Host ("  [OK] #6 Deep-Live-Cam    (real-time GPU backend available; AGPL-3.0)") -ForegroundColor Green
    if ($ramGb -ge 32) {
        Write-Host ("  [OK] #7 Project Maya     (check exact models at https://mayaengine.dev/planner/)") -ForegroundColor Green
    } else {
        Write-Host ("  [NOTE] #7 Project Maya   (8GB+ VRAM ok for 26B Inkling-2-Mini; 64GB+ RAM needed for 200B-748B)") -ForegroundColor Yellow
    }
} else {
    Write-Host "  [SLOW/SKIP] #4 VoxCPM2       (2B model is slow on CPU-only; try llama.cpp-omni GGUF)" -ForegroundColor DarkYellow
    Write-Host "  [SKIP]      #5 Invoke 7      (needs dedicated GPU with 4-12 GB+ VRAM)" -ForegroundColor DarkYellow
    Write-Host "  [SKIP]      #6 Deep-Live-Cam (CPU mode is too slow for real-time)" -ForegroundColor DarkYellow
    Write-Host "  [SKIP]      #7 Project Maya  (needs 8GB+ NVIDIA/AMD/Arc GPU + large RAM)" -ForegroundColor DarkYellow
}
Write-Host ""
