# SENTINEL

**How few interactions does a robot need to adapt when the physical setup changes?**

A robot that learns a task from demonstrations often works in the setting it was taught in and fails when something changes: a heavier part, a slippery surface, a camera moved a few centimetres. SENTINEL is an independent research project that measures how quickly a learned robot model adapts to changes like these, and looks for ways to make that faster.

I am a software engineer learning robot learning in public. Every number here comes with its trial count and its 95% interval, including the unflattering ones.

## Background

SENTINEL is not where I started. In 2025 I studied neural networks from first principles with Andrew Trask's *Grokking Deep Learning*, writing each network by hand in NumPy: gradient descent, backpropagation, and a digit classifier on MNIST. The notes and code are in [AI Learning Journey: From Zero to Research](https://github.com/ghostFreak03/AI-Learning-Journey-From-Zero-to-Research). SENTINEL is where that study turns into experiments on robots.

## Where the project stands

| Stage | Status |
|---|---|
| Train and measure a first robot policy in simulation | Done, 16 November 2026 |
| Measure all three checkpoints over 50 trials each | Next |
| Experiment 001: how prediction error falls after 1, 5, 10 and 25 interactions in an unseen friction and mass | Next |
| Repeat the question on a real low-cost arm | Planned for early 2027 |
| A reliability report with 300 or more trials, with data, model and code open | Planned |

## Results so far

All rows use the simulated ALOHA cube-transfer task (`AlohaTransferCube-v0`): the right arm picks up a cube and hands it to the left arm. Every test used the same 20 starting positions.

| Date | Policy | Trials | Passed | 95% interval |
|---|---|---|---|---|
| 16 Nov 2026 | Ready-made ACT from the Hugging Face Hub | 20 | 13 (65%) | 43% to 82% |
| 16 Nov 2026 | My ACT, checkpoint at step 10,000 | 20 | 14 (70%) | 48% to 85% |
| 16 Nov 2026 | My ACT, checkpoint at step 20,000 | 20 | 8 (40%) | 22% to 61% |

<!-- Add a row for every new measurement. Name the exact checkpoint, never "last". -->

My policy is ACT (Action Chunking with Transformers, about 52 million parameters). I trained it from scratch for 30,000 steps at batch size 8 on `lerobot/aloha_sim_transfer_cube_human`, which holds 50 human demonstrations.

## What I have learned so far

**Twenty trials cannot separate two policies.** The intervals for 13 of 20 and 14 of 20 overlap almost completely. To see how large luck is, I simulated a policy whose true success rate is exactly 70% (`scripts/luck.py`). Across 30 sessions of 20 trials it scored anywhere from 9 to 19.

**A lower loss did not mean a better robot.** Between step 10,000 and step 20,000 the training loss fell from about 0.18 to about 0.11, so the policy copied the demonstrations more closely. On the same 20 starting positions its score went from 14 to 8. Seven positions changed from pass to fail and one from fail to pass. Twenty trials cannot prove the drop is real, which is why the 50-trial measurement comes next.

**A fixed seed makes a test repeatable, not right.** The evaluator starts every run from the same seed, so each run meets the same starting positions. That makes comparisons fair, but running the same test twice adds no new evidence.

**The low end of the interval is the claim.** A measured 95% over 300 trials supports only "above 92%". Claiming "above 95%" takes 293 passes out of 300.

## Reproduce it

The scripts were written on an Apple-silicon Mac. On other machines, change `--policy.device=mps` in the scripts to `cuda` or `cpu`, and remove `caffeinate -i` from the training script.

Set up, with Python 3.12:

```bash
python3.12 -m venv .venv
.venv/bin/pip install "lerobot[aloha,pusht]==0.7.0"
```

Train a policy. This took about 7.5 hours on an Apple M5 laptop with 16 GB, including three self-tests:

```bash
scripts/train_act_sim.sh act_transfer_cube_v1 30000
```

Watch a run:

```bash
scripts/progress.sh act_transfer_cube_v1
```

Measure a checkpoint over 50 trials. This prints the pass rate with its 95% Wilson interval and saves a video of every trial:

```bash
scripts/eval_policy.sh outputs/train/act_transfer_cube_v1/checkpoints/010000/pretrained_model 50
```

See how much pass rates scatter by luck. Change the true rate, the trials and the sessions inside the file:

```bash
.venv/bin/python scripts/luck.py
```

### Two pitfalls

- **Name the task.** The simulator's default task is peg insertion, and a cube-transfer policy scores 0% on it. Every command here passes `--env.task=AlohaTransferCube-v0`.
- **Older policies need converting.** LeRobot 0.7.0 will not load the ready-made policy until it is migrated:

```bash
.venv/bin/python -m lerobot.processor.migrate_policy_normalization --pretrained-path lerobot/act_aloha_sim_transfer_cube_human --output-dir models/act_transfer_cube_pretrained
```

## What is in this repository

| File | What it does |
|---|---|
| `scripts/train_act_sim.sh` | Trains an ACT policy on the simulated cube-transfer task |
| `scripts/progress.sh` | Shows the latest training step, the self-test results and the saved checkpoints |
| `scripts/eval_policy.sh` | Measures any checkpoint over a chosen number of trials |
| `scripts/luck.py` | Simulates repeated test sessions for a policy with a known true success rate |

Training outputs, models, logs and the Python environment are large and are left out of the repository.

## Built on

- [LeRobot](https://github.com/huggingface/lerobot) by Hugging Face, for training and evaluation.
- [ACT](https://arxiv.org/abs/2304.13705), from "Learning Fine-Grained Bimanual Manipulation with Low-Cost Hardware" by Zhao and colleagues.
- The simulated ALOHA environment, `gym-aloha`.
