# Qwen3-TTS Docker Setup

Docker setup for running Qwen3-TTS locally on a multi-GPU rig with RTX 3060Ti and RTX 3080 cards.

## Prerequisites

1. **NVIDIA Driver** — 535+ recommended (`nvidia-smi` to check)
2. **Docker** with Docker Compose v2
3. **NVIDIA Container Toolkit** — required for `--gpus` support

### Install NVIDIA Container Toolkit (if you don't have it)

```bash
# Add the NVIDIA repo
curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey | \
  sudo gpg --dearmor -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg

curl -s -L https://nvidia.github.io/libnvidia-container/stable/deb/nvidia-container-toolkit.list | \
  sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#g' | \
  sudo tee /etc/apt/sources.list.d/nvidia-container-toolkit.list

sudo apt-get update
sudo apt-get install -y nvidia-container-toolkit
sudo nvidia-ctk runtime configure --runtime=docker
sudo systemctl restart docker
```

## Quick Start

```bash
# Clone or copy this directory, then:
cd qwen3-tts-docker

# Build and launch (first build takes 15-30 min due to FlashAttention compilation)
docker compose up -d

# Watch logs — you'll see model download progress, then "Running on http://..."
docker compose logs -f

# Once ready, open in your browser:
# http://localhost:8000
```

## Choosing a Model

Edit `docker-compose.yml` and change the `QWEN_TTS_MODEL` environment variable, or set it inline:

```bash
QWEN_TTS_MODEL=Qwen/Qwen3-TTS-12Hz-1.7B-VoiceDesign docker compose up -d
```

### Available Models

| Model | VRAM Needed | Description |
|---|---|---|
| `Qwen/Qwen3-TTS-12Hz-1.7B-CustomVoice` | ~6-8 GB | 9 built-in voices + instruction control (**recommended start**) |
| `Qwen/Qwen3-TTS-12Hz-1.7B-VoiceDesign` | ~6-8 GB | Design voices from natural language descriptions |
| `Qwen/Qwen3-TTS-12Hz-1.7B-Base` | ~6-8 GB | Voice cloning from 3-second audio clips |
| `Qwen/Qwen3-TTS-12Hz-0.6B-CustomVoice` | ~3-4 GB | Lighter version, fits easily on 3060Ti |
| `Qwen/Qwen3-TTS-12Hz-0.6B-Base` | ~3-4 GB | Lighter voice cloning model |

Both the 3060Ti (8GB) and 3080 (10GB) can run any of the 1.7B models in bfloat16 comfortably.

## Choosing Which GPU

Run `nvidia-smi` to see your GPU indices:

```
+-------+------------------+-------+
| GPU 0 | NVIDIA RTX 3080  | 10 GB |
| GPU 1 | NVIDIA RTX 3060Ti| 8 GB  |
| GPU 2 | NVIDIA RTX 3060Ti| 8 GB  |
+-------+------------------+-------+
```

Then edit `device_ids` in `docker-compose.yml`:
```yaml
device_ids: ["0"]  # Use your 3080 for the 1.7B model
```

## Running Multiple Models on Different GPUs

The `docker-compose.yml` includes commented-out services for running multiple models simultaneously. Uncomment the ones you want:

- **Port 8000** — CustomVoice on GPU 0 (e.g., your 3080)
- **Port 8001** — VoiceDesign on GPU 1 (e.g., a 3060Ti)
- **Port 8002** — Base/Clone on GPU 2 (e.g., another 3060Ti)

All services share the same `models-cache` volume, so the tokenizer is only downloaded once.

## Model Persistence

Models are stored in a Docker named volume (`models-cache`) that persists across container rebuilds. First launch downloads ~3-7 GB depending on the model; subsequent starts are fast.

To use a local directory instead (so you can reuse models outside Docker too):

```yaml
volumes:
  - /path/to/your/huggingface-cache:/models
```

## Troubleshooting

**Build fails at FlashAttention:**
FlashAttention compilation is memory-hungry. The Dockerfile already limits to `MAX_JOBS=4`. If you have < 32GB RAM, try lowering it:
```dockerfile
ENV MAX_JOBS=2
```

Alternatively, you can skip FlashAttention entirely — the model will use PyTorch's native SDPA attention instead (slower but works):
```dockerfile
# Comment out or remove the flash-attn install line in the Dockerfile
# RUN pip install flash-attn --no-build-isolation
```

Then change `attn_implementation` from `"flash_attention_2"` to `"sdpa"` in your code.

**Out of VRAM on 3060Ti (8GB):**
Use the 0.6B models instead of 1.7B, or ensure no other processes are using the GPU.

**Container starts but no web UI:**
Check logs with `docker compose logs -f`. The model download can take a while on first run.

**CUDA version mismatch:**
The image uses CUDA 12.4. Your host driver just needs to be recent enough (535+). The CUDA toolkit version in the container doesn't need to match the host — only the driver matters.

## Stopping

```bash
docker compose down          # Stop containers (models stay cached)
docker compose down -v       # Stop AND delete cached models
```
