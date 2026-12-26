#!/usr/bin/env bash
# Dr RDM Hardware & Tooling Compatibility Checker (Linux / macOS, read-only, zero telemetry)
set -euo pipefail

echo ""
echo "=== DR RDM // LOCAL HARDWARE CHECK (10 OPEN-SOURCE REPOS) ==="

RAM_GB=0
OS_NAME="$(uname -s)"
ARCH_NAME="$(uname -m)"
if [[ "$OS_NAME" == "Darwin" ]]; then
  RAM_GB=$(( $(sysctl -n hw.memsize) / 1024 / 1024 / 1024 ))
elif [[ -r /proc/meminfo ]]; then
  RAM_GB=$(( $(awk '/MemTotal/ {print $2}' /proc/meminfo) / 1024 / 1024 ))
fi

NODE_VER="MISSING"
NODE_OK=0
if command -v node >/dev/null 2>&1; then
  NODE_VER="$(node -v 2>/dev/null || echo MISSING)"
  if [[ "$NODE_VER" =~ ^v([0-9]+)\.([0-9]+) ]]; then
    MAJ="${BASH_REMATCH[1]}"
    MIN="${BASH_REMATCH[2]}"
    if (( MAJ > 22 || (MAJ == 22 && MIN >= 19) )); then
      NODE_OK=1
    fi
  fi
fi

PY_VER="MISSING"
PY_OK=0
if command -v python3 >/dev/null 2>&1; then
  PY_VER="$(python3 --version 2>&1 | head -n1 || echo MISSING)"
  [[ "$PY_VER" == Python* ]] && PY_OK=1
elif command -v python >/dev/null 2>&1; then
  PY_VER="$(python --version 2>&1 | head -n1 || echo MISSING)"
  [[ "$PY_VER" == Python* ]] && PY_OK=1
fi

FF_OK=0
FF_VER="MISSING"
if command -v ffmpeg >/dev/null 2>&1; then
  FF_OK=1
  FF_VER="INSTALLED"
fi

echo "OS         : ${OS_NAME} (${ARCH_NAME})"
echo "System RAM : ${RAM_GB} GB"
echo "Node.js    : ${NODE_VER} (HyperFrames needs >= v22.19)"
echo "Python     : ${PY_VER}"
echo "FFmpeg     : ${FF_VER}"

HAS_GPU=0
VRAM_GB=0
if command -v nvidia-smi >/dev/null 2>&1; then
  VRAM_MB="$(nvidia-smi --query-gpu=memory.total --format=csv,noheader,nounits 2>/dev/null | head -n1 | tr -d '[:space:]' || true)"
  if [[ "$VRAM_MB" =~ ^[0-9]+$ ]]; then
    VRAM_GB=$(( (VRAM_MB + 512) / 1024 ))
    echo "NVIDIA GPU : ${VRAM_GB} GB VRAM (${VRAM_MB} MB)"
    HAS_GPU=1
  fi
elif command -v rocm-smi >/dev/null 2>&1; then
  echo "AMD ROCm   : Detected via rocm-smi"
  HAS_GPU=1
  VRAM_GB=8
elif [[ "$OS_NAME" == "Darwin" && "$ARCH_NAME" == "arm64" ]]; then
  echo "Apple GPU  : Apple Silicon Unified Memory (${RAM_GB} GB)"
  HAS_GPU=1
  VRAM_GB="$RAM_GB"
else
  echo "Dedicated  : Not detected via nvidia-smi / rocm-smi / Apple Silicon"
fi

echo ""
echo "--- LAPTOP & DESKTOP TOOLS (NO GPU REQUIRED) ---"
if [[ "$NODE_OK" -eq 1 && "$FF_OK" -eq 1 ]]; then
  echo "  [OK]      #1 HyperFrames      (Node >= 22.19 & FFmpeg ready)"
else
  echo "  [INSTALL] #1 HyperFrames      (needs Node >= 22.19 [got ${NODE_VER}] & FFmpeg [${FF_VER}])"
fi
echo "  [OK]      #2 OpenCut          (browser: https://opencut.app)"
if (( RAM_GB >= 8 )); then
  echo "  [OK]      #3 ClipMint         (browser: 8 GB+ RAM met)"
else
  echo "  [WARN]    #3 ClipMint         (short clips ok; 8 GB+ RAM advised for 1hr+)"
fi
echo "  [OK]      #8 TeleDrive        (Linux AppImage/.deb or Apple Silicon macOS DMG)"
if [[ "$PY_OK" -eq 1 ]]; then
  echo "  [OK]      #9 Ultralytics YOLO (YOLO26n runs fast on CPU; watch AGPL-3.0)"
  echo "  [OK]      #10 LiveKit Agents  (python myagent.py console)"
else
  echo "  [INSTALL] #9 Ultralytics YOLO (install Python 3.10+ first; AGPL-3.0)"
  echo "  [INSTALL] #10 LiveKit Agents  (install Python 3.10+ first)"
fi

echo ""
echo "--- GPU-HEAVY TOOLS ---"
if [[ "$HAS_GPU" -eq 1 && "$VRAM_GB" -ge 8 ]]; then
  echo "  [OK]      #4 VoxCPM2, #5 Invoke 7, #6 Deep-Live-Cam (check VRAM & licenses)"
  echo "  [CHECK]   #7 Project Maya -> https://mayaengine.dev/planner/"
elif [[ "$HAS_GPU" -eq 1 ]]; then
  echo "  [LIMITED] #4 VoxCPM2, #5 Invoke 7 (SD 1.5), #6 Deep-Live-Cam (~${VRAM_GB} GB VRAM)"
  echo "  [SKIP]    #7 Project Maya (starts at 8 GB+ VRAM + large RAM)"
else
  echo "  [SLOW]    #4 VoxCPM2 (try llama.cpp-omni GGUF)"
  echo "  [SKIP]    #5 Invoke 7, #6 Deep-Live-Cam, #7 Project Maya (need dedicated GPU)"
fi
echo ""
