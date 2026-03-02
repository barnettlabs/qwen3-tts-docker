# =============================================================================
# Qwen3-TTS Docker Image
# Optimized for NVIDIA RTX 3060Ti / 3080 (Ampere, SM 86)
# WITH FlashAttention 2 support via prebuilt wheels
# =============================================================================
# Official PyTorch image — has PyTorch + CUDA already matched and working
FROM pytorch/pytorch:2.5.1-cuda12.4-cudnn9-devel

ENV DEBIAN_FRONTEND=noninteractive
ENV PYTHONUNBUFFERED=1

# ---- System dependencies ----
RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    wget \
    curl \
    sox \
    libsox-dev \
    libsndfile1 \
    ffmpeg \
    build-essential \
    ninja-build \
    && rm -rf /var/lib/apt/lists/*

# ---- Upgrade pip ----
RUN pip install --upgrade pip setuptools wheel

# ---- Install FlashAttention 2 via official prebuilt wheel ----
# This wheel matches: Python 3.11, CUDA 12, PyTorch 2.5, cxx11abi=FALSE
# The pytorch/pytorch Docker images use the new CXX11 ABI
# RTX 3060Ti and 3080 (SM 86 / Ampere) are fully supported
RUN pip install https://github.com/Dao-AILab/flash-attention/releases/download/v2.8.3/flash_attn-2.8.3+cu12torch2.5cxx11abiFALSE-cp311-cp311-linux_x86_64.whl

# ---- Install Qwen3-TTS ----
RUN pip install qwen-tts

# ---- Install HuggingFace CLI for model downloads ----
RUN pip install "huggingface_hub[cli]"

# ---- Working directory ----
WORKDIR /app

# ---- Copy entrypoint script ----
COPY entrypoint.sh /app/entrypoint.sh
RUN chmod +x /app/entrypoint.sh

# ---- Create directories for models and outputs ----
RUN mkdir -p /models /app/outputs

# ---- Expose the Gradio web UI port ----
EXPOSE 8000

# ---- Set HuggingFace cache to persistent volume ----
ENV HF_HOME=/models/huggingface

ENTRYPOINT ["/app/entrypoint.sh"]
