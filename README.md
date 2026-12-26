# 10 Free Open-Source GitHub Repos That Replace Paid Subscriptions

Companion cheat-sheet repository for the **Dr RDM (`@rdmdev`)** YouTube breakdown. Every link, license, hardware note, and install command below was verified directly against the upstream repositories on **2026-12-26**.

> **Note on updates:** Open-source projects ship fixes every week. Rough edges mentioned in the video (such as OpenCut's Rust rewrite or specific hardware backends) may already be updated when you read this, so always check each upstream GitHub repo for the latest release and license text.

---

## Quick Matrix (4 Stacks · 10 Verified Repos)

| # | Stack | Project | Replaces | License | Hardware Tier | Quick Start |
| :-: | :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | Video | [HyperFrames](https://github.com/heygen-com/hyperframes) | After Effects / Remotion Cloud | Apache-2.0 | Any Laptop (Node 22.19+ & FFmpeg) | `npx hyperframes init my-video` |
| 2 | Video | [OpenCut](https://github.com/OpenCut-app/OpenCut) | CapCut Pro | MIT | Any Laptop (Browser) | Open [opencut.app](https://opencut.app) |
| 3 | Video | [ClipMint](https://github.com/bennettc1213/clipmint-app) | OpusClip | MIT | Any Laptop (Browser / 8 GB RAM) | Open [Web App](https://bennettc1213.github.io/clipmint-app/) |
| 4 | Voice & Visuals | [VoxCPM2](https://github.com/OpenBMB/VoxCPM) | ElevenLabs | Apache-2.0 | GPU Recommended (2B model) | `pip install voxcpm` |
| 5 | Voice & Visuals | [Invoke 7](https://github.com/invoke-ai/InvokeAI) | Midjourney / Photoshop GenFill | Apache-2.0 | GPU (8–12 GB+ VRAM for FLUX/Wan) | [Invoke Launcher](https://invoke.ai/download/) |
| 6 | Voice & Visuals | [Deep-Live-Cam](https://github.com/hacksider/Deep-Live-Cam) | Paid Face-Swap SaaS | **AGPL-3.0** | GPU Required (CUDA/CoreML/DML) | `git clone` + `python run.py` |
| 7 | Infra & Cloud | [Project Maya](https://github.com/mw00/project-maya) | Cloud GPU Rentals | MIT *(+ Maya Attr. on Qwen4/Mistral5)* | 8 GB+ GPU + 64–256 GB RAM + NVMe | `./setup.sh` or `START-MAYA.bat` |
| 8 | Infra & Cloud | [TeleDrive](https://github.com/Mahmud0808/TeleDrive) | Google Drive / OneDrive | Apache-2.0 | Any Laptop / Android | [GitHub Releases](https://github.com/Mahmud0808/TeleDrive/releases) |
| 9 | Vision & Agents | [Ultralytics YOLO](https://github.com/ultralytics/ultralytics) | Cloud Vision APIs | **AGPL-3.0** *(or Enterprise)* | Any Laptop (YOLO26n CPU) or GPU | `pip install ultralytics` |
| 10 | Vision & Agents | [LiveKit Agents](https://github.com/livekit/agents) | Managed Voice AI Platforms | Apache-2.0 *(turn model: Model Lic.)* | Any Laptop (dev) + BYO/Local Models | `pip install "livekit-agents[openai,deepgram,cartesia]"` |

---

## Check Which Tools Fit Your PC

Run the included hardware checker before downloading large models:

**Windows (PowerShell):**
```powershell
.\scripts\check_my_hardware.ps1
```

**Linux / macOS:**
```bash
chmod +x ./scripts/check_my_hardware.sh
./scripts/check_my_hardware.sh
```

---

## Copy-Paste Commands & Honest Caveats

### Act 1 — Free Video & Editing Stack

#### 1. HyperFrames (`heygen-com/hyperframes` · Apache-2.0)
```bash
npx hyperframes init my-video && cd my-video
npx hyperframes preview
npx hyperframes render
# Optional: give Claude Code / Codex / Cursor the HyperFrames skills
npx skills add heygen-com/hyperframes
```
- **Caveat:** Local CLI needs Node.js 22.19+ and FFmpeg. HyperFrames Studio offers a paid Pro tier ($25/mo) for hosted AI video/music models; the open-source CLI and local rendering are completely free.

#### 2. OpenCut (`OpenCut-app/OpenCut` · MIT)
- **Live classic build:** [opencut.app](https://opencut.app) (`opencut-app/opencut-classic`)
- **Caveat:** The main repository is currently being rewritten onto a Rust core (`new.opencut.app`) with plugins, headless batch rendering, and an MCP server. Use `opencut.app` for stable edits today.

#### 3. ClipMint (`bennettc1213/clipmint-app` · MIT)
- **Live browser app (zero uploads):** [bennettc1213.github.io/clipmint-app](https://bennettc1213.github.io/clipmint-app/)
- **Desktop installers (adds `yt-dlp` downloads):** [Latest Releases](https://github.com/bennettc1213/clipmint-app/releases/latest)
- **Caveat:** Exports run at roughly real-time speed while the browser tab stays visible; 8 GB+ RAM is recommended for 1hr+ recordings. Optional free Groq or Google Gemini key sends transcript text only.

---

### Act 2 — Local Voice, Visuals & Real-Time Media

#### 4. VoxCPM2 (`OpenBMB/VoxCPM` · Apache-2.0)
```bash
pip install voxcpm
voxcpm clone --text "Hello from local 48kHz TTS." --reference-audio voice.wav --output out.wav
# OpenAI-compatible server via vLLM-Omni:
# vllm serve openbmb/VoxCPM2 --omni --port 8000
```
- **Caveat:** 2B diffusion model needs a GPU for fast streaming (Python 3.10–3.12, PyTorch 2.5+, CUDA 12+). For CPU/Metal/Vulkan without Python, see `llama.cpp-omni` linked in the upstream README.

#### 5. Invoke 7 (`invoke-ai/InvokeAI` · Apache-2.0)
- **One-click installer:** [invoke.ai/download](https://invoke.ai/download/) (Windows, macOS Apple Silicon, Linux — NVIDIA, AMD, Intel Arc)
- **Caveat:** 4 GB VRAM only handles older SD 1.5 models. FLUX.2, FLUX.3, SDXL, and Wan 2.2 video want 6–12 GB+ VRAM.

#### 6. Deep-Live-Cam (`hacksider/Deep-Live-Cam` · AGPL-3.0)
```bash
git clone --depth 1 https://github.com/hacksider/Deep-Live-Cam.git && cd Deep-Live-Cam
python -m venv venv
# Place gfpgan-1024.onnx and inswapper_128_fp16.onnx in models/
pip install -r requirements.txt
python run.py --execution-provider cuda   # or coreml / dml / openvino
```
- **Caveat:** Manual Python/ONNX setup can be finicky on Windows, CPU mode is slow, and the license is **AGPL-3.0**. Always get consent and label any synthetic output clearly.

---

### Act 3 — Local AI Infrastructure & Personal Cloud

#### 7. Project Maya (`mw00/project-maya` · MIT + Attribution on Qwen4/Mistral5)
```bash
git clone https://github.com/mw00/project-maya.git && cd project-maya
./setup.sh        # Linux (Windows: run START-MAYA.bat)
```
- **Check what fits your RAM/VRAM first:** [mayaengine.dev/planner](https://mayaengine.dev/planner/)
- **Caveat:** 8 GB VRAM starts smaller MoE models, while 200B–748B models require 64–256 GB of system RAM and a fast NVMe SSD. Qwen4 and Mistral 5 Nano engines use the Project Maya Attribution License 1.0.

#### 8. TeleDrive (`Mahmud0808/TeleDrive` · Apache-2.0)
- **Installers (Android, Windows, Linux, Apple Silicon macOS):** [Latest Releases](https://github.com/Mahmud0808/TeleDrive/releases)
- **Caveat:** Requires registering your own free `api_id` and `api_hash` at [my.telegram.org](https://my.telegram.org). Turn on per-drive AES-256-GCM encryption for private files, and never treat Telegram as your sole backup for irreplaceable data.

---

### Act 4 — Computer Vision & Real-Time Voice Agents

#### 9. Ultralytics YOLO (`ultralytics/ultralytics` · AGPL-3.0)
```bash
pip install ultralytics
yolo predict model=yolo26n.pt source='https://ultralytics.com/images/bus.jpg'
```
- **Caveat:** **AGPL-3.0** is free for personal, research, and open-source software. Closed-source commercial products require an Ultralytics Enterprise license.

#### 10. LiveKit Agents (`livekit/agents` · Apache-2.0)
```bash
pip install "livekit-agents[openai,deepgram,cartesia]"
python myagent.py console   # Talk to your agent locally in the terminal
python myagent.py dev       # Connect to LiveKit server / Playground
```
- **Caveat:** Framework is Apache-2.0 while LiveKit's turn-detection weights use the LiveKit Model License. You supply your own STT/LLM/TTS providers — or wire in local models like VoxCPM2 and Project Maya.

---

## Links
- **YouTube:** [Dr RDM (`@rdmdev`)](https://www.youtube.com/@rdmdev)
- **X / Twitter (AI news & practical local guides):** [https://x.com/rdmnad](https://x.com/rdmnad)
- **Machine-readable index:** [`repos.json`](./repos.json)
