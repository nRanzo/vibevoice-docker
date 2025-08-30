FROM python:3.11-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
	PYTHONUNBUFFERED=1 \
	PIP_NO_CACHE_DIR=1

WORKDIR /workspace

# System deps
RUN apt-get update && \
	apt-get install -y --no-install-recommends git ffmpeg && \
	rm -rf /var/lib/apt/lists/*

# Clone VibeVoice and install
RUN git clone https://github.com/microsoft/VibeVoice.git /workspace/VibeVoice
WORKDIR /workspace/VibeVoice

# Minimal deps; torch CPU by default. For GPU, build with Dockerfile.gpu
COPY requirements.txt /workspace/requirements.txt
# Patch demo to avoid requiring FlashAttention2 on CPU-only envs
RUN sed -i 's/attn_implementation="flash_attention_2"/attn_implementation="eager"/' demo/gradio_demo.py && \
	sed -i "s/device_map='cuda'/device_map='cpu'/" demo/gradio_demo.py && \
	sed -i 's/torch_dtype=torch.bfloat16/torch_dtype=torch.float32/' demo/gradio_demo.py && \
	pip install -r /workspace/requirements.txt && \
	pip install -e .

EXPOSE 7860

# Default: run Gradio demo with 1.5B model
CMD ["python", "demo/gradio_demo.py", "--model_path", "microsoft/VibeVoice-1.5B", "--share"]