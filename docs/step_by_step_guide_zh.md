# 中文逐步操作教程

这份教程对应 Version 0.1：

> SO-ARM101 上的 LeRobot 真实机械臂模仿学习复现与基线对比

这一阶段的目标不是做算法创新，而是完整跑通一次真实机器人模仿学习闭环：

```text
硬件校准 -> 遥操作采集 -> 数据集构建 -> ACT 训练 -> 真实部署 -> 多次评估 -> 结果展示
```

所有脚本默认都是 `DRY_RUN=1`，也就是只打印命令，不会真的执行。只有当你确认命令正确、机械臂周围安全时，才把 `DRY_RUN=0` 加到命令前面。

## 0. 开始前的安全检查

在机械臂通电或运行策略前，先做下面检查：

1. 清空桌面，只保留机械臂、方块、盒子和必要线缆。
2. 确认机械臂运动范围内没有手、工具、电脑、杯子或其他障碍物。
3. 确认电源稳定，USB 线没有被机械臂拖拽的风险。
4. 固定相机位置，不要手持相机采数据。
5. 用胶带或记号标出机械臂底座、方块初始位置、盒子位置。
6. 第一次运行任何真实动作时，手边要能快速断电或急停。

不要一上来训练模型。先证明机械臂可以被稳定控制。

## 1. 填写本地环境变量

先复制环境变量模板：

```bash
cp .env.example .env
```

然后编辑 `.env`。至少需要填写：

```text
ROBOT_PORT
ROBOT_ID
TELEOP_PORT
TELEOP_ID
DATASET_REPO_ID
ACT20_DATASET_REPO_ID
ACT50_DATASET_REPO_ID
TRAIN_DEVICE
```

你如果使用 `lerobot-find-cameras opencv` 发现目标相机是 `OpenCV-0`，可以这样配置：

```bash
CAMERA_NAME=front
CAMERA_TYPE=opencv
CAMERA_INDEX=0
CAMERA_WIDTH=640
CAMERA_HEIGHT=480
ROBOT_CAMERAS='{"front": {"type": "opencv", "index_or_path": 0, "width": 640, "height": 480, "fps": 30}}'
```

这里的 `front` 会成为数据集里的相机名称，后续通常对应 `observation.images.front`。

建议先保持：

```text
DRY_RUN=1
```

这样运行脚本时只会打印 LeRobot 命令，不会真的移动机械臂。

通过标准：

- `.env` 已存在。
- 端口和设备 ID 已填写。
- `DRY_RUN=1` 保持开启。
- `.env` 不会被 Git 提交。

## 2. 校准 SO-ARM101

先 dry-run：

```bash
./scripts/calibrate_so101.sh
```

检查打印出来的命令里这些字段是否正确：

- `--robot.type`
- `--robot.port`
- `--robot.id`

确认无误后再实际运行：

```bash
DRY_RUN=0 ./scripts/calibrate_so101.sh
```

校准完成后，把信息写到：

```text
docs/setup.md
```

记录内容包括：

- 日期
- 机械臂 ID
- 端口
- 校准是否成功
- 是否有某个关节异常
- 是否需要重新插拔或重启

通过标准：

- 每个关节都完成校准。
- 机械臂可以回到安全初始姿态。
- 没有明显抖动、卡顿或反向运动。

## 3. 遥操作烟雾测试

更详细的界面说明和操作流程见：

```text
docs/teleoperation_smoke_test_zh.md
```

先 dry-run：

```bash
./scripts/teleoperate_smoke_test.sh
```

确认命令正确后运行：

```bash
DRY_RUN=0 ./scripts/teleoperate_smoke_test.sh
```

这一阶段不要录正式训练数据，只测试控制是否稳定。

你需要连续完成 5 次遥操作 pick-and-place：

1. 从 home pose 开始。
2. 抓起方块。
3. 把方块放入盒子。
4. 回到安全位置。
5. 手动重置方块位置。

通过标准：

- 连续 5 次成功。
- 没有撞桌面。
- 没有明显延迟导致难以控制。
- 相机画面稳定。
- 夹爪能可靠闭合和张开。

保存一个 30 秒视频，并在之后填到：

```text
media/README.md
```

## 4. 固定任务定义

Version 0.1 只做一个任务：

> 把一个固定初始位置的方块抓起来，放进固定盒子里。

不要在第一轮加入复杂变化。先固定：

| 项目 | 规则 |
|---|---|
| 物体 | 一个方块、乐高块或小海绵块 |
| 目标 | 一个小盒子或碗 |
| 初始位置 | 固定一个位置 |
| 相机 | 一个固定 RGB 相机 |
| episode 长度 | 10-20 秒 |
| 数据量 | 先 20 条成功轨迹，再扩到 50 条 |

通过标准：

- 每次采集前方块和盒子位置一致。
- 任务开始和结束姿态一致。
- 你能清楚判断每条 episode 是否成功。

## 5. 采集第一个数据集：20 条成功 demonstrations

先 dry-run：

```bash
./scripts/record_dataset.sh dataset_v0_20_fixed 20
```

检查命令正确后运行：

```bash
DRY_RUN=0 ./scripts/record_dataset.sh dataset_v0_20_fixed 20
```

每录完一条 episode，就在下面文件里加一行：

```text
results/data_log.csv
```

需要记录：

```text
episode_id,dataset,success,object_position,lighting,camera_ok,gripper_issue,collision,slip_or_drop,notes,video_path
```

这一阶段训练只需要成功轨迹，但失败案例不要丢。失败视频和备注后面会用于 failure taxonomy。

通过标准：

- 至少 20 条成功 demonstrations。
- 每条成功轨迹都有 CSV 记录。
- 至少保存 3-5 个失败案例备注或视频。
- 相机没有在数据集中途移动。

## 6. 训练第一个 ACT baseline：ACT-20

如果本机训练速度太慢，并计划把数据同步到 Mac Studio 训练，请先阅读：

```text
docs/mac_studio_training_handoff_zh.md
```

该文档说明如何把 LeRobot 数据集复制到同步目录、如何在 Mac Studio 使用本地非同步输出目录训练、以及如何把训练好的 checkpoint 同步回当前连接机械臂的本机做真实评估。

先 dry-run：

```bash
./scripts/train_act.sh act_20demos
```

确认 dataset repo、设备和输出目录正确后运行：

```bash
DRY_RUN=0 ./scripts/train_act.sh act_20demos
```

预期输出位置：

```text
outputs/act_20demos/
```

训练结束后要记录：

- 数据集名称
- episode 数量
- policy 类型
- 训练设备
- 训练是否正常结束
- checkpoint 路径

通过标准：

- ACT 训练完成。
- 能找到 checkpoint。
- 没有数据字段不匹配错误。

## 7. 真实机械臂评估 ACT-20

先 dry-run：

```bash
POLICY_PATH=checkpoints/act_20demos/pretrained_model ./scripts/evaluate_policy.sh act_20_eval
```

确认 policy 路径和机器人端口正确后，先运行 1 次 smoke evaluation：

```bash
DRY_RUN=0 \
POLICY_PATH=checkpoints/act_20demos/pretrained_model \
EVAL_TRIALS=1 \
EVAL_DATASET_REPO_ID=Llark/eval_act_20_smoke \
./scripts/evaluate_policy.sh act_20_smoke
```

1 次 smoke 通过后，再运行 20 次正式评估：

```bash
DRY_RUN=0 \
POLICY_PATH=checkpoints/act_20demos/pretrained_model \
EVAL_TRIALS=20 \
EVAL_RESET_TIME_S=20 \
EVAL_USE_TELEOP_RESET=true \
EVAL_DATASET_REPO_ID=Llark/eval_act_20_eval \
./scripts/evaluate_policy.sh act_20_eval
```

评估命令默认会在 reset 阶段接入 leader arm。正式 episode 中仍然由 policy 控制 follower；进入 reset 阶段后，用 leader 把 follower 拉回安全起始姿态，并把方块放回固定初始位置。准备好以后可以按右键提前结束 reset，进入下一轮。

评估时做 20 次 trial。每次 trial 都填：

```text
results/act_20_eval.csv
```

失败类型只选一个主因：

```text
missed_grasp
dropped_object
wrong_placement
collision_or_unsafe_motion
camera_occlusion
hardware_or_latency_issue
other
```

通过标准：

- 完成 20 次真实评估。
- 每次都有成功或失败标签。
- 每个失败 trial 都有 failure type。
- 至少保存一个成功视频和几个失败视频。

## 8. 扩展到 50 条 demonstrations

接下来把数据扩到 50 条成功 demonstrations。

你可以选择：

1. 在原 20 条基础上再采 30 条。
2. 重新采一个更干净的 50 条数据集。

推荐命名：

```text
dataset_v1_50_fixed
```

继续更新：

```text
results/data_log.csv
```

通过标准：

- 总计 50 条成功 demonstrations。
- 数据采集条件和前 20 条基本一致。
- 没有混入明显失败轨迹。

## 9. 训练并评估 ACT-50

训练：

```bash
./scripts/train_act.sh act_50demos
```

实际运行：

```bash
DRY_RUN=0 ./scripts/train_act.sh act_50demos
```

评估：

```bash
DRY_RUN=0 POLICY_PATH=outputs/act_50demos/checkpoints/last/pretrained_model ./scripts/evaluate_policy.sh act_50_eval
```

填写：

```text
results/act_50_eval.csv
```

然后更新：

```text
results/summary_table.md
```

你要比较：

- ACT-20 成功率
- ACT-50 成功率
- 失败类型是否变化
- 动作是否更平滑
- 是否仍然只适合固定位置

通过标准：

- ACT-50 完成训练。
- ACT-50 完成至少 20 次真实评估。
- `summary_table.md` 里有 ACT-20 vs ACT-50 对比。

## 10. 轻微泛化测试

选择当前最好的 ACT policy，通常是 ACT-50。

测试条件：

| 条件 | 次数 |
|---|---:|
| 固定位置 | 20 |
| 左移 2-3 cm | 10 |
| 右移 2-3 cm | 10 |
| 前后移动 2-3 cm | 10 |
| 换同尺寸不同颜色方块 | 10 |
| 轻微改变光照 | 10 |

填写：

```text
results/generalization_eval.csv
```

这一部分要回答：

> policy 是真的学到任务，还是只记住了固定轨迹？

通过标准：

- 每个条件都有 trial 记录。
- 固定位置和轻微变化位置的成功率可以对比。
- 失败案例有视频或备注。

## 11. 第二模型可行性检查

只有在 ACT-50 已经完成后，才检查第二模型。

Version 0.1 优先候选是 Diffusion Policy，但不要让它阻塞 ACT 复现。

检查顺序：

1. 确认当前 LeRobot 安装是否支持 `--policy.type=diffusion`。
2. 如果支持，运行：

```bash
./scripts/train_diffusion.sh
```

3. 如果训练成功，用同样评估协议做 20 次 trial。
4. 如果不支持，把阻塞原因写进：

```text
results/summary_table.md
```

通过标准：

- 支持就完成 Diffusion-50 的训练和评估。
- 不支持就明确记录原因，不影响 Version 0.1 完成。

## 12. 整理最终展示

最后更新这些文件：

```text
README.md
results/summary_table.md
media/README.md
report/project_report_outline.md
docs/setup.md
```

README 里至少要有：

- 任务说明
- 硬件 setup
- 数据集规模
- policy 列表
- 评估协议
- 成功率表格
- 失败类型总结
- demo 视频链接
- limitations

最终 demo 视频建议 2-3 分钟：

| 时间 | 内容 |
|---:|---|
| 0:00-0:15 | 项目标题和硬件展示 |
| 0:15-0:40 | 遥操作采集 |
| 0:40-1:10 | 数据集和训练流程 |
| 1:10-1:50 | ACT 成功执行 |
| 1:50-2:20 | 第二模型，如果有 |
| 2:20-2:45 | 失败案例合集 |
| 2:45-3:00 | 结果表和下一步 |

不要只展示成功案例。失败案例会让项目更真实、更可信。

## 13. 每次实验结束后要做的事

每次采集、训练或评估结束后，都做这四件事：

1. 更新对应 CSV 或 Markdown。
2. 把关键视频路径写到 `media/README.md`。
3. 记录任何异常，例如夹爪延迟、相机遮挡、动作不稳定。
4. 提交 Git：

```bash
git status
git add README.md docs results media report configs scripts
git commit -m "docs: update experiment records"
```

## 14. Version 0.1 完成标准

必须完成：

- [ ] SO-ARM101 可以稳定校准。
- [ ] SO-ARM101 可以稳定遥操作。
- [ ] 完成一个固定 pick-and-place 任务。
- [ ] 采集至少 50 条成功 demonstrations。
- [ ] 训练 ACT-20。
- [ ] 训练 ACT-50。
- [ ] 每个主要 ACT 模型至少 20 次真实评估。
- [ ] 有 20 demos vs 50 demos 对比。
- [ ] 有成功率表格。
- [ ] 有失败类型分类。
- [ ] 有 README。
- [ ] 有 1-3 个 demo 视频。

选做：

- [ ] Diffusion Policy 对比。
- [ ] 100 条 demonstrations。
- [ ] Hugging Face Hub 数据集发布。
- [ ] 4-6 页 PDF report。
- [ ] 更细的 failure taxonomy。

暂时不做：

- SmolVLA。
- 多语言指令。
- 多任务。
- RL fine-tuning。
- 自动失败恢复。
- 论文级创新。
