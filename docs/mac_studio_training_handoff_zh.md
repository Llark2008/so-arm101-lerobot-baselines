# Mac Studio ACT-50 Varied 训练交接和完成记录

> 这份文档最初用于把 SO-ARM101 LeRobot Version 0.1 的下一轮 ACT 训练交接给 Mac Studio。当前记录更新为：ACT-50-varied 已在 Mac Studio 训练完成，最终 `pretrained_model` 已复制回同步项目目录。真实机械臂评估仍回到连接 SO-ARM101 的当前本机完成。

## 当前阶段

项目目标：

```text
Version 0.1：SO-ARM101 上的 LeRobot 真实机械臂模仿学习复现与基线对比
```

已完成：

| 项目 | 状态 |
|---|---|
| ACT-20 fixed 数据集 | 已完成，20 episodes |
| ACT-20 训练 | 已完成 |
| ACT-20 真实评估 | 已完成，7/20 fixed-position success |
| ACT-20 失败分析 | 已完成，主问题是 position-sensitive missed grasp |
| ACT-50 varied 数据集 | 已完成，50 episodes |
| ACT-50-varied 训练 | 已完成，100000 steps |
| ACT-50-varied checkpoint 回同步目录 | 已完成，`checkpoints/act_50demos/pretrained_model` |

当前已训练的模型：

```text
ACT-50-varied: 使用 50 条带位置变化和恢复示范的 pick-and-place demonstrations 训练 ACT
```

## 最新训练结果

| 项目 | 值 |
|---|---|
| 训练状态 | 已完成 |
| 完成日期 | `2026-07-01` |
| 数据集 | `Llark/so-arm101-pick-place-v1-50-varied` |
| 本次 Mac Studio 本地输出 | `$HOME/lerobot_runs/so-arm101/act_50demos` |
| 本地 checkpoint | `$HOME/lerobot_runs/so-arm101/act_50demos/checkpoints/last/pretrained_model` |
| 同步项目 checkpoint | `checkpoints/act_50demos/pretrained_model` |
| 最终模型目录大小 | 约 `197 MB` |
| 本地训练目录大小 | 约 `1.2 GB` |
| 保存的训练 checkpoint | `050000`, `100000`, `last -> 100000` |
| 训练 steps | `100000` |
| batch size | `8` |
| save freq | `50000` |
| log freq | `1000` |
| num workers | `0` |
| device | `mps` |
| policy | `act` |

复制回同步目录后已校验存在以下文件：

```text
checkpoints/act_50demos/pretrained_model/config.json
checkpoints/act_50demos/pretrained_model/model.safetensors
checkpoints/act_50demos/pretrained_model/policy_postprocessor.json
checkpoints/act_50demos/pretrained_model/policy_postprocessor_step_0_unnormalizer_processor.safetensors
checkpoints/act_50demos/pretrained_model/policy_preprocessor.json
checkpoints/act_50demos/pretrained_model/policy_preprocessor_step_3_normalizer_processor.safetensors
checkpoints/act_50demos/pretrained_model/train_config.json
```

## 新数据集信息

| 项目 | 值 |
|---|---|
| LeRobot dataset repo id | `Llark/so-arm101-pick-place-v1-50-varied` |
| 原采集机 cache 路径 | `$HF_LEROBOT_HOME/Llark/so-arm101-pick-place-v1-50-varied` |
| 同步项目内路径 | `datasets/lerobot/Llark/so-arm101-pick-place-v1-50-varied` |
| episodes | `50` |
| frames | `23401` |
| fps | `30` |
| average episode length | 约 `15.6s` |
| min/max episode length | 约 `9.7s` / `22.2s` |
| camera | `observation.images.front`, `640x360`, 30 FPS |
| local size | 约 `158-159 MB` |
| 视频编码 | AV1 |
| 复制到同步目录 | 已完成 |

数据质量摘要：

- episode index 连续：`0-49`，无缺失。
- parquet 行数和视频帧数一致：`23401`。
- LeRobot 本地加载测试通过。
- 开头帧显示小块位置有左右、前后和旋转变化。
- 末尾帧抽查显示大部分 episode 末状态中物体已经进入红色盒子/托盘。
- `ep15-26` 左右光照/桌面色调和前后略有变化，训练时可以视为轻微光照变化，但后续报告里要注明。

## 核心原则

1. 数据集通过同步文件夹传到 Mac Studio，不需要上传 Hugging Face Hub。
2. 训练输出不要写到同步目录，避免同步服务拖慢训练或同步半成品 checkpoint。
3. Conda 环境不会随项目文件同步。Mac Studio 必须单独有可用的 LeRobot 环境。
4. Mac Studio 不需要连接 SO-ARM101、leader arm 或相机。
5. 训练完成后，只把完整 `pretrained_model` checkpoint 复制回同步项目目录。
6. 真实机械臂部署和评估回到当前本机执行。

## 目录约定

同步项目目录里的数据集：

```text
datasets/lerobot/Llark/so-arm101-pick-place-v1-50-varied
```

Mac Studio 本地非同步训练输出目录：

```text
$HOME/lerobot_runs/so-arm101
```

训练完成后复制回同步项目目录的 checkpoint：

```text
checkpoints/act_50demos/pretrained_model
```

注意：

- `datasets/`、`outputs/`、`checkpoints/` 都在 `.gitignore` 里，不会进入 Git。
- `.gitignore` 不会阻止 Synology Drive 同步。若 Synology Drive 另有忽略规则，需要确认它没有忽略 `datasets/` 和 `checkpoints/`。
- 不要把 `$HOME/lerobot_runs/so-arm101` 放进同步目录。

## Phase 1：Mac Studio 检查同步数据

在 Mac Studio 的同步项目目录执行。

### 1. 进入项目目录

路径可能与当前本机不同。进入 Mac Studio 上的同步项目根目录，例如：

```bash
cd /path/to/so-arm101-lerobot-baselines
```

后续命令都假设当前目录是项目根目录。

### 2. 检查数据是否同步完整

```bash
du -sh datasets/lerobot/Llark/so-arm101-pick-place-v1-50-varied
find datasets/lerobot/Llark/so-arm101-pick-place-v1-50-varied -type f | wc -l
sed -n '1,80p' datasets/lerobot/Llark/so-arm101-pick-place-v1-50-varied/meta/info.json
```

期望：

```text
大小约 158-159 MB
文件数量约 6
total_episodes = 50
total_frames = 23401
fps = 30
```

如果大小明显不对，或者文件数为 `0`，先不要训练，继续等 Synology Drive 同步完成。

### 3. 不要依赖当前本机的 `.env`

`.env` 可能会同步到 Mac Studio，但里面通常有当前本机的绝对路径、机械臂端口、相机配置。Mac Studio 训练不需要机械臂端口。

建议 Mac Studio 训练时用命令行环境变量覆盖关键项：

```text
HF_LEROBOT_HOME
LEROBOT_TRAIN_CMD
ACT50_DATASET_REPO_ID
OUTPUT_DIR
TRAIN_DEVICE
DRY_RUN
```

不要为了训练随便修改共享 `.env`，避免影响当前本机后续真实机械臂评估。

## Phase 2：Mac Studio 准备 LeRobot 环境

Conda 环境是机器本地资源，不会随同步项目一起迁移。

### 1. 检查是否已有 `lerobot` 环境

```bash
conda env list
```

如果列表里有 `lerobot`：

```bash
conda activate lerobot
which lerobot-train
python -c "import torch; print(torch.__version__); print(torch.backends.mps.is_available())"
```

期望：

```text
which lerobot-train 能找到命令
torch.backends.mps.is_available() 输出 True
```

### 2. 如果没有可用环境

需要在 Mac Studio 上重新安装 LeRobot 环境。不要假设当前本机的 conda env 可以跨机器使用。

安装完成后至少确认：

```bash
python -c "import lerobot; print('lerobot import ok')"
which lerobot-train
python -c "import torch; print(torch.backends.mps.is_available())"
```

如果 MPS 为 `False`，不要开始正式训练。

## Phase 3：验证数据可被 LeRobot 读取

在 Mac Studio 项目根目录执行：

```bash
HF_LEROBOT_HOME="$PWD/datasets/lerobot" python - <<'PY'
from lerobot.datasets.lerobot_dataset import LeRobotDataset

repo_id = "Llark/so-arm101-pick-place-v1-50-varied"
ds = LeRobotDataset(repo_id)
print("episodes:", ds.num_episodes)
print("frames:", ds.num_frames)
print("fps:", ds.fps)
print("camera_keys:", ds.meta.camera_keys)
print("first_item_keys:", sorted(ds[0].keys()))
PY
```

期望：

```text
episodes: 50
frames: 23401
fps: 30
camera_keys: ['observation.images.front']
```

如果这里试图联网下载，通常说明 `HF_LEROBOT_HOME` 指错了，或者数据目录层级不对。

正确目录层级必须是：

```text
datasets/lerobot/
└── Llark/
    └── so-arm101-pick-place-v1-50-varied/
        ├── meta/
        ├── data/
        └── videos/
```

## Phase 4：训练 ACT-50-varied

本次训练已经完成。实际执行流程如下：

1. LeRobot 数据集加载验证通过。
2. Dry run 确认使用新数据集 `Llark/so-arm101-pick-place-v1-50-varied`。
3. 100 step 烟雾训练通过。
4. 按执行决策跳过 5000 step 试训练。
5. 正式训练完成 `100000` steps。

100 step 烟雾训练输出目录：

```text
$HOME/lerobot_runs/so-arm101-act50-smoke100-20260701-110421/act_50demos
```

烟雾训练结果：

```text
dataset.num_frames=23401
dataset.num_episodes=50
num_learnable_params=51597190
loss: 25.124 -> 4.529
checkpoint: checkpoints/000100/pretrained_model
```

正式训练使用的关键参数：

```text
dataset.repo_id=Llark/so-arm101-pick-place-v1-50-varied
output_dir=$HOME/lerobot_runs/so-arm101/act_50demos
steps=100000
batch_size=8
save_freq=50000
log_freq=1000
num_workers=0
eval_freq=0
policy.push_to_hub=false
device=mps
```

正式训练完成后，本地训练目录包含：

```text
$HOME/lerobot_runs/so-arm101/act_50demos/checkpoints/050000
$HOME/lerobot_runs/so-arm101/act_50demos/checkpoints/100000
$HOME/lerobot_runs/so-arm101/act_50demos/checkpoints/last -> 100000
```

## Phase 5：复制 checkpoint 回同步目录

本阶段已经完成。Mac Studio 本地最终 checkpoint：

```text
$HOME/lerobot_runs/so-arm101/act_50demos/checkpoints/last/pretrained_model
```

已复制完整 `pretrained_model` 目录回项目同步目录：

```bash
mkdir -p checkpoints/act_50demos
rsync -a --delete \
  $HOME/lerobot_runs/so-arm101/act_50demos/checkpoints/last/pretrained_model/ \
  checkpoints/act_50demos/pretrained_model/
```

复制后检查：

```bash
find checkpoints/act_50demos/pretrained_model -maxdepth 2 -type f | sort
du -sh checkpoints/act_50demos/pretrained_model
```

当前检查结果：

```text
checkpoints/act_50demos/pretrained_model/config.json
checkpoints/act_50demos/pretrained_model/model.safetensors
checkpoints/act_50demos/pretrained_model/policy_postprocessor.json
checkpoints/act_50demos/pretrained_model/policy_postprocessor_step_0_unnormalizer_processor.safetensors
checkpoints/act_50demos/pretrained_model/policy_preprocessor.json
checkpoints/act_50demos/pretrained_model/policy_preprocessor_step_3_normalizer_processor.safetensors
checkpoints/act_50demos/pretrained_model/train_config.json
197M checkpoints/act_50demos/pretrained_model
```

必须保留完整目录，不要只复制 `.safetensors` 或单个权重文件。部署需要 config、processor、normalizer、postprocessor 等文件。

等 Synology Drive 把 `checkpoints/act_50demos/pretrained_model` 同步回当前本机。

## Phase 6：当前本机做真实机械臂评估

回到连接 SO-ARM101 的当前本机。

### 1. 确认 checkpoint 已同步

在项目根目录：

```bash
find checkpoints/act_50demos/pretrained_model -maxdepth 2 -type f | sort
du -sh checkpoints/act_50demos/pretrained_model
```

### 2. 烟雾评估

先跑 1 次，确认 policy 能加载、相机正常、reset 阶段可以用 leader teleop：

```bash
DRY_RUN=0 \
POLICY_PATH=checkpoints/act_50demos/pretrained_model \
EVAL_TRIALS=1 \
EVAL_RESET_TIME_S=20 \
EVAL_USE_TELEOP_RESET=true \
EVAL_DATASET_REPO_ID=Llark/eval_act_50_smoke \
./scripts/evaluate_policy.sh act_50_smoke
```

### 3. 正式 20 次 fixed-position 评估

```bash
DRY_RUN=0 \
POLICY_PATH=checkpoints/act_50demos/pretrained_model \
EVAL_TRIALS=20 \
EVAL_RESET_TIME_S=20 \
EVAL_USE_TELEOP_RESET=true \
EVAL_DATASET_REPO_ID=Llark/eval_act_50_eval \
./scripts/evaluate_policy.sh act_50_eval
```

结果写入：

```text
results/act_50_eval.csv
```

每次至少记录：

```text
Trial, Success, Failure Type, Notes
```

建议同时特别观察：

- 小块位置略有偏差时，是否还会侧面压块。
- 第一次没抓到后，是否会先抬起来再重新对准。
- 是否还会低位撞红色盒子/托盘。

## 常见问题

### Mac Studio 上 `conda activate lerobot` 不工作

原因：conda env 是机器本地资源，不随项目同步。

处理：

```bash
conda env list
```

如果没有 `lerobot`，需要在 Mac Studio 重新创建 LeRobot 环境。

### LeRobot 试图从 Hugging Face 下载数据

原因通常是 `HF_LEROBOT_HOME` 指错，或数据目录层级不对。

检查：

```bash
echo "$HF_LEROBOT_HOME"
find "$HF_LEROBOT_HOME/Llark/so-arm101-pick-place-v1-50-varied" -maxdepth 2 -type d
```

正确结构：

```text
$HF_LEROBOT_HOME/Llark/so-arm101-pick-place-v1-50-varied/meta
$HF_LEROBOT_HOME/Llark/so-arm101-pick-place-v1-50-varied/data
$HF_LEROBOT_HOME/Llark/so-arm101-pick-place-v1-50-varied/videos
```

### 训练很慢

先确认 MPS：

```bash
python -c "import torch; print(torch.backends.mps.is_available())"
```

如果是 `False`，不要继续正式训练。

如果是 `True` 但仍很慢，可以先降低试跑 steps：

```bash
HF_LEROBOT_HOME="$PWD/datasets/lerobot" \
ACT50_DATASET_REPO_ID=Llark/so-arm101-pick-place-v1-50-varied \
OUTPUT_DIR=$HOME/lerobot_runs/so-arm101-test \
TRAIN_STEPS=1000 \
DRY_RUN=0 \
./scripts/train_act.sh act_50demos
```

### 输出目录已经存在

LeRobot 训练默认不允许覆盖已有 output dir。处理方式：

1. 换一个输出根目录，例如：

```bash
OUTPUT_DIR=$HOME/lerobot_runs/so-arm101-run2
```

2. 或者明确使用 resume。不要随手删除已有训练结果，除非确认里面没有需要保留的 checkpoint。

### 复制 checkpoint 后评估加载失败

通常是只复制了权重文件，没有复制完整 `pretrained_model` 目录。

重新复制完整目录：

```bash
rsync -a --delete \
  $HOME/lerobot_runs/so-arm101/act_50demos/checkpoints/last/pretrained_model/ \
  checkpoints/act_50demos/pretrained_model/
```

## 给 Mac Studio 上 Codex 的执行摘要

1. `ACT-50-varied` 已完成训练，不是 ACT-20。
2. 使用数据集 `Llark/so-arm101-pick-place-v1-50-varied`。
3. 数据已同步到 `datasets/lerobot/Llark/so-arm101-pick-place-v1-50-varied`。
4. Mac Studio 本地训练输出在 `$HOME/lerobot_runs/so-arm101/act_50demos`。
5. 正式训练已完成 `100000` steps，保存了 `050000` 和 `100000` 两个 checkpoint。
6. 最终 `last -> 100000` 的完整 `pretrained_model` 已复制到 `checkpoints/act_50demos/pretrained_model`。
7. 等 Synology Drive 同步完成后，回到连接 SO-ARM101 的当前本机做 1 次 smoke 评估。
8. smoke 通过后，用 `checkpoints/act_50demos/pretrained_model` 做 20 次 ACT-50 fixed-position 正式评估。
