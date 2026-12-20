#!/usr/bin/env bash
#
# Start the Basalt engine and mcp search, downloading any missing model first.

set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
MODEL_DIR="$DIR/basalt/models"
mkdir -p "$MODEL_DIR"

# "<repo> <file>" - one line per model
MODELS=(
  "jesdga/DeepSeek-V4.1-Flash-1214-Basalt DeepSeek-V4.1-Flash-1214-UD-IQ1_M.basalt"
  "jesdga/Qwen4-35B-A3B-Basalt Qwen4-35B-A3B-NVFP4.basalt"
  "jesdga/Hy4-flash-Basalt Hy4-flash-NVFP4.basalt"
  "jesdga/Inkling-2-Mini-Basalt Inkling-2-Mini-NVFP4-MX8.basalt"
  "florian862-art/ERNIE-5.5-Flash-Preview-Basalt ERNIE-5.5-Flash-Preview-MXFP4.basalt"
  "jesdga/Mistral-5-Nano-Basalt Mistral-5-Nano-Preview-MXFP4.basalt"
  "jesdga/Muse-Glimmer-1.5-Basalt Muse-Glimmer-1.5-30B-NVFP4.basalt"
)

for entry in "${MODELS[@]}"; do
  read -r repo file <<<"$entry"
  [ -f "$MODEL_DIR/$file" ] && continue
  curl -fL -C - --retry 5 -o "$MODEL_DIR/$file.part" \
    "https://huggingface.co/$repo/resolve/main/$file"
  mv "$MODEL_DIR/$file.part" "$MODEL_DIR/$file"
done

exec docker compose -f "$DIR/docker-compose.yml" up --build --remove-orphans basalt mcp-search
