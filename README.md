# VibeVoice Docker (CPU on macOS, optional GPU on Linux)

A minimal Docker setup to run the official microsoft/VibeVoice 1.5B Gradio demo.

- Defaults to CPU-only on Apple Silicon (macOS, ARM64) via Docker Desktop
- Optional CUDA GPU image for Linux (NVIDIA)
- Pulls the official repo at container build time and runs `demo/gradio_demo.py`

> Note: CPU inference is slow, and the first run can take several minutes to download and load model weights.

## What’s included
- `docker-compose.yml`: services and volumes; VibeVoice runs on port 7861 by default
- `Dockerfile`: CPU image that clones microsoft/VibeVoice and installs deps
- `Dockerfile.gpu`: CUDA runtime image for Linux + NVIDIA GPUs
- `requirements.txt`: minimal top-level deps (torch CPU + utilities)

## Quick start (macOS, Apple Silicon, CPU)
1) Ensure Docker Desktop is installed (and running)
2) Increase Docker Desktop resources for this model:
   - Settings > Resources
   - Memory: 16–20 GB (more if available)
   - Swap: 2–4 GB
   - Apply & Restart
3) Start the demo:
   - The service maps container 7860 to host 7861

```bash
# from this folder
docker compose up -d vibevoice
# follow logs until you see the server is running
docker logs -f vibevoice
```

Open http://localhost:7861

Tips
- First launch downloads several GB into a Docker volume; it’s slow on CPU.
- If the page resets initially, the server is still loading. Keep the logs open.

## GPU (Linux + NVIDIA only)
- Requires NVIDIA drivers and `--gpus all` support
- Switch the `vibevoice` service to build with `Dockerfile.gpu` and enable GPU in compose (uncomment the GPU lines)
- Then:
```bash
docker compose up --build -d vibevoice
```
Optional speed-up: install FlashAttention 2 in the image if supported by your CUDA/arch.

## Troubleshooting
- Port already allocated (7860/7861): Change the host port in `docker-compose.yml` (e.g., `"7862:7860"`) or stop the conflicting service.
- FlashAttention error on CPU: We set `TRANSFORMERS_USE_FLASH_ATTENTION_2=false` and `TRANSFORMERS_ATTENTION_IMPLEMENTATION=eager` in `docker-compose.yml`.
- OOM kill (Exit 137) during loading: Increase Docker Desktop Memory and Swap as above.
- Slow/inconsistent page loading on first run: normal while weights are downloading and models initialize. Give it time on CPU.

## File tree
- `docker-compose.yml` – run-time wiring, CPU ARM64 defaults, HF cache volume
- `Dockerfile` – CPU image (Python 3.11 slim), clones and installs VibeVoice, launches the demo
- `Dockerfile.gpu` – CUDA runtime image for Linux NVIDIA GPUs (optional)
- `requirements.txt` – torch CPU wheel + basic libs used by the demo
- `test_vibevoice.sh` – simple health check script for the Gradio endpoint

## FAQ
- What model is used? VibeVoice 1.5B from the official Microsoft repository.
- Why ARM64 only? This setup targets Apple Silicon for local experimentation; you can run x86_64 on Linux too (remove `platform: linux/arm64`).
- Can I use Apple Metal/MPS? Not inside Docker Desktop; for best performance on Mac, consider a native (non-Docker) run.

## Attribution and license
- This repository is a thin wrapper around the official VibeVoice project: https://github.com/microsoft/VibeVoice
- Model weights and the original code are provided by Microsoft under their terms (MIT license at source). This repo does not redistribute their weights or code; it clones them during container build.
- This template and documentation are provided under the MIT License (see `LICENSE`).

## Safety and responsible use
VibeVoice can generate realistic speech. Use responsibly; follow laws and platform policies. Avoid misuse for impersonation or deceptive content.
