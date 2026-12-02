#!/bin/bash
# Train an ACT policy on the simulated ALOHA cube-transfer task.
#
# Usage: scripts/train_act_sim.sh [run_name] [steps]
#   run_name  folder name under outputs/train/ (default: act_transfer_cube_v1)
#   steps     number of training steps (default: 30000)
#
# Every 10,000 steps it saves a checkpoint and runs 20 test episodes in the simulator.
# Output goes to logs/<run_name>.log. `caffeinate -i` keeps the Mac from idle-sleeping
# while training runs; closing the lid still pauses it.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
RUN="${1:-act_transfer_cube_v1}"
STEPS="${2:-30000}"

mkdir -p "$ROOT/logs"

exec caffeinate -i "$ROOT/.venv/bin/lerobot-train" \
  --policy.type=act \
  --policy.device=mps \
  --policy.push_to_hub=false \
  --dataset.repo_id=lerobot/aloha_sim_transfer_cube_human \
  --env.type=aloha \
  --env.task=AlohaTransferCube-v0 \
  --steps="$STEPS" \
  --batch_size=8 \
  --log_freq=500 \
  --env_eval_freq=10000 \
  --eval.n_episodes=20 \
  --eval.batch_size=5 \
  --eval.use_async_envs=false \
  --save_freq=10000 \
  --output_dir="$ROOT/outputs/train/$RUN" \
  --job_name="$RUN" \
  > "$ROOT/logs/$RUN.log" 2>&1
