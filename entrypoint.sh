#!/bin/bash
set -e

# =============================================================================
# Qwen3-TTS Entrypoint
# Downloads the selected model (if not already cached) and launches the demo
# =============================================================================

# --- Configuration via environment variables ---
MODEL="${QWEN_TTS_MODEL:-Qwen/Qwen3-TTS-12Hz-1.7B-CustomVoice}"
HOST="${QWEN_TTS_HOST:-0.0.0.0}"
PORT="${QWEN_TTS_PORT:-8000}"
EXTRA_ARGS="${QWEN_TTS_EXTRA_ARGS:-}"

echo "============================================="
echo " Qwen3-TTS Docker Container"
echo "============================================="
echo " Model:  ${MODEL}"
echo " Host:   ${HOST}"
echo " Port:   ${PORT}"
echo " HF Cache: ${HF_HOME}"
echo "============================================="

# --- Download the tokenizer (always needed) ---
echo "[1/2] Ensuring tokenizer is downloaded..."
hf download Qwen/Qwen3-TTS-Tokenizer-12Hz --quiet || true

# --- Download the selected model ---
echo "[2/2] Ensuring model is downloaded..."
hf download "${MODEL}" --quiet || true

echo ""
echo "Model ready. Starting Qwen3-TTS demo server..."
echo "Access the UI at: http://<your-ip>:${PORT}"
echo ""

# --- Launch the Gradio web UI ---
exec qwen-tts-demo "${MODEL}" \
    --ip "${HOST}" \
    --port "${PORT}" \
    ${EXTRA_ARGS}
