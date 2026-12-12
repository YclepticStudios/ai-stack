#!/usr/bin/env bash
#
# Start the Basalt engine and mcp search, downloading any missing model first.

set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
MODEL_DIR="$DIR/.hf-cache/basalt"
mkdir -p "$MODEL_DIR"

# "<repo> <file>" - one line per model
MODELS=(
  "jesdga/Qwen3.8-Flash-Next-Basalt Qwen3.8-FN-NVFP4-DQ6_K.basalt"
  "jesdga/DeepSeek-V4.1-Flash-1017-Basalt DeepSeek-V4.1-Flash-1017-UD-IQ2_XXS.basalt"
  "jesdga/Qwen4-35B-A3B-Basalt Qwen4-35B-A3B-NVFP4.basalt"
  "jesdga/Hy4-flash-Basalt Hy4-flash-NVFP4.basalt"
  "jesdga/Inkling-2-Mini-Basalt Inkling-2-Mini-NVFP4-MX8.basalt"
  "florian862-art/ERNIE-5.5-Flash-Preview-Basalt ERNIE-5.5-Flash-Preview-MXFP4.basalt"
)

for entry in "${MODELS[@]}"; do
  read -r repo file <<<"$entry"
  [ -f "$MODEL_DIR/$file" ] && continue
  curl -fL -C - --retry 5 -o "$MODEL_DIR/$file.part" \
    "https://huggingface.co/$repo/resolve/main/$file"
  mv "$MODEL_DIR/$file.part" "$MODEL_DIR/$file"
done

exec docker compose -f "$DIR/docker-compose.yml" up --build --remove-orphans basalt mcp-search
