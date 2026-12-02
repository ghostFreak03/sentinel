#!/bin/bash
# Measure a policy on the simulated ALOHA cube-transfer task.
#
# Usage: scripts/eval_policy.sh <policy_dir> [episodes]
#   policy_dir  a folder holding config.json and model.safetensors, for example
#               models/act_transfer_cube_pretrained
#               outputs/train/act_transfer_cube_v1/checkpoints/010000/pretrained_model
#   episodes    number of test episodes (default: 50)
#
# Prints the success rate with its 95% interval and saves one video per episode.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
POLICY="${1:?give a policy folder}"
N="${2:-50}"
NAME="eval_$(date +%Y%m%d_%H%M%S)"
OUT="$ROOT/outputs/eval/$NAME"

"$ROOT/.venv/bin/lerobot-eval" \
  --policy.path="$POLICY" \
  --policy.device=mps \
  --env.type=aloha \
  --env.task=AlohaTransferCube-v0 \
  --eval.n_episodes="$N" \
  --eval.batch_size=5 \
  --eval.use_async_envs=false \
  --output_dir="$OUT" 2>&1 | grep -E "Success rate|Traceback|Error" || true

echo "Policy:  $POLICY"
echo "Results: $OUT/eval_info.json"
echo "Videos:  $OUT/videos"
