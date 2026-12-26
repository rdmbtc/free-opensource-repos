#!/usr/bin/env bash
# Dr RDM Hardware & Tooling Compatibility Checker (Linux / macOS, read-only, zero telemetry)
set -euo pipefail

echo ""
echo "=== DR RDM // LOCAL HARDWARE CHECK (10 OPEN-SOURCE REPOS) ==="

RAM_GB="unknown"
if [[ "$(uname)" == "Darwin" ]]; then
  RAM_GB=$(( $(sysctl -n hw.memsize) / 1024 / 1024 / 1024 ))
elif [[ -r /proc/meminfo ]]; then
  RAM_GB=$(( $(awk '/MemTotal/ {print $2}' /proc/meminfo) / 1024 / 1024 ))
fi

echo "OS         : $(uname -s) ($(uname -m))"
echo "System RAM : ${RAM_GB} GB"
echo "Node.js    : $(command -v node >/dev/null && node -v || echo MISSING) (HyperFrames needs >= v22.19)"
echo "Python     : $(command -v python3 >/dev/null && python3 --version || echo MISSING)"
echo "FFmpeg     : $(command -v ffmpeg >/dev/null && echo INSTALLED || echo MISSING)"

HAS_GPU=0
if command -v nvidia-smi >/dev/null 2>&1; then
  VRAM_MB=$(nvidia-smi --query-gpu=memory.total --format=csv,noheader,nounits | head -n1 | tr -d ' ')
  echo "NVIDIA GPU : ${VRAM_MB} MB VRAM"
  HAS_GPU=1
elif [[ "$(uname)" == "Darwin" && "$(uname -m)" == "arm64" ]]; then
  echo "Apple GPU  : Apple Silicon Unified Memory (${RAM_GB} GB)"
  HAS_GPU=1
else
  echo "Dedicated  : Not detected via nvidia-smi / Apple Silicon"
fi

echo ""
echo "--- READY ON ANY LAPTOP ---"
echo "  [OK] #1 HyperFrames      (needs Node 22.19+ & FFmpeg)"
echo "  [OK] #2 OpenCut          (browser: https://opencut.app)"
echo "  [OK] #3 ClipMint         (browser: 8GB+ RAM advised for long videos)"
echo "  [OK] #8 TeleDrive        (Linux AppImage/.deb or Apple Silicon macOS DMG)"
echo "  [OK] #9 Ultralytics YOLO (YOLO26n runs fast on CPU; AGPL-3.0)"
echo "  [OK] #10 LiveKit Agents  (python myagent.py console)"

echo ""
echo "--- GPU-HEAVY TOOLS ---"
if [[ "$HAS_GPU" -eq 1 ]]; then
  echo "  [OK] #4 VoxCPM2, #5 Invoke 7, #6 Deep-Live-Cam (check VRAM & licenses)"
  echo "  [CHECK] #7 Project Maya -> https://mayaengine.dev/planner/"
else
  echo "  [SLOW/SKIP] #4 VoxCPM2 (try llama.cpp-omni GGUF), #5 Invoke 7, #6 Deep-Live-Cam, #7 Project Maya"
fi
echo ""
