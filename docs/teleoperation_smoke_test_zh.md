# Teleoperation Smoke Test 中文操作说明

这一步不是正式采集数据，只是验证：

```text
leader arm -> follower arm
camera -> Rerun display
gripper -> open/close
workspace -> safe and repeatable
```

通过这个测试以后，才开始录 `dataset_v0_20_fixed`。

## 1. 启动命令

先 dry-run：

```bash
./scripts/teleoperate_smoke_test.sh
```

确认命令里有：

```text
--robot.port=/dev/tty.usbmodem5B140341201
--teleop.port=/dev/tty.usbmodem5B141139861
--robot.cameras='{"front": {"type": "opencv", "index_or_path": 0, ...}}'
```

然后真实运行：

```bash
DRY_RUN=0 ./scripts/teleoperate_smoke_test.sh
```

退出 teleoperation 可以在终端里按 `Ctrl+C`。

## 2. 你看到的界面是什么

LeRobot 使用 Rerun 显示实时数据。

你现在看到的大视频画面是相机 `front` 的画面，也就是 OpenCV-0。

左边一堆随动作变化的线通常是时间序列数据：

- `action.*`：leader arm 读到并发送给 follower arm 的动作目标。
- `observation.*`：follower arm 当前状态、关节位置或相机观测。
- 每条线对应一个关节、夹爪或一个状态维度。

这些线不是按钮，也不是采集控制界面。它们的作用是帮你判断数据是否在更新，例如你动 leader，线也变化，说明控制信号和状态显示在工作。

## 3. Smoke Test 时你应该做什么

先不要追求抓取成功，按这个顺序检查：

1. 小幅移动 leader 的一个关节。
2. 观察 follower 是否向同方向、合理幅度移动。
3. 测试夹爪打开和闭合。
4. 看相机画面是否稳定、是否能看到方块和盒子。
5. 让 follower 慢慢靠近方块，但先不要碰桌面。
6. 尝试一次完整 pick-and-place。

如果 follower 运动方向明显不对、突然大幅跳动、撞桌面，立刻停止，不要继续。

## 4. 通过标准

完成下面项目后，才进入正式数据采集：

- [ ] follower 能稳定跟随 leader。
- [ ] leader 静止时 follower 不明显漂移。
- [ ] 夹爪能稳定开合。
- [ ] 相机画面稳定，方块和盒子在画面里。
- [ ] 没有明显控制延迟。
- [ ] 没有撞桌面或线缆拉扯。
- [ ] 连续完成 5 次人工遥操作 pick-and-place。

## 5. Smoke Test 和正式采数据的区别

Smoke test 使用：

```bash
DRY_RUN=0 ./scripts/teleoperate_smoke_test.sh
```

它只控制机器人，不保存训练数据，也没有 episode / reset 阶段。这个模式下右箭头不会结束一轮录制，因为此时根本没有在录制 episode。

如果你提前完成了 smoke test 动作，例如已经确认 follower 能跟随、夹爪能开合、相机也正常，不需要等任何倒计时。直接在终端按 `Ctrl+C` 退出即可。

正式采数据使用：

```bash
DRY_RUN=0 ./scripts/record_dataset.sh dataset_v0_20_fixed 20
```

它会按 episode 保存：

- 相机图像
- follower 状态
- leader/follower 动作
- task 字段
- 时间戳

## 6. 正式采数据时的键盘控制

LeRobot recording 里有几个键会影响流程：

| 按键 | 作用 |
|---|---|
| 右箭头 | 提前结束当前 episode 或 reset 阶段 |
| 左箭头 | 当前 episode 失败，重新录这一条 |
| Esc | 停止整个 recording |

这些按键是由运行 `lerobot-record` 的 Python 进程监听的，不是 Rerun 左侧曲线面板里的按钮。按键被成功捕获时，终端会打印类似：

```text
Right arrow key pressed. Exiting loop...
```

Rerun 窗口通常不会弹出“本轮已完成”的横幅。你需要看终端里的文字来判断流程进入了 `Reset the environment` 还是下一条 episode。

如果 macOS 不允许终端监听键盘，这些按键可能没有反应。进入：

```text
System Settings -> Privacy & Security -> Accessibility
```

把你运行命令的应用加进去并打开权限，例如 Terminal、iTerm、VS Code 或 Codex。然后完全退出并重新打开这个终端应用，再重新运行 recording。

正式录制脚本默认会显式传入：

```text
--play_sounds=false
```

原因是 macOS 上 LeRobot 使用系统的 `say` 命令发声，并且语音播放是异步的。如果你很快按右箭头结束 episode，上一句还没播完，下一句可能已经开始，导致同时听到 `Recording episode` 和 `Reset the environment`。这不会直接损坏数据，但会干扰操作判断。正式采集时建议保持 `PLAY_SOUNDS=false`，只看终端文字。

## 7. 如果提前完成 episode 或 reset 怎么办

正式 recording 分成两个阶段：

1. `episode_time_s`：真正录这一条 demonstration。
2. `reset_time_s`：不保存训练 episode，用来把方块和机械臂恢复到下一条的初始状态。

当前 `.env` 配置是：

```bash
EPISODE_TIME_S=20
RESET_TIME_S=10
```

如果一条 demonstration 提前完成了：

1. 先让物体在盒子里稳定 0.5-1 秒。
2. 然后按右箭头。
3. LeRobot 会提前结束当前 episode，并进入 reset 阶段。
4. 这条 episode 会被保存。

如果 reset 提前完成了：

1. 确认方块已经回到标记位置。
2. 确认机械臂回到安全开始姿态。
3. 按右箭头。
4. LeRobot 会提前结束 reset，进入下一条 episode。

如果当前 episode 失败了，例如没抓到、掉了、撞了、相机被挡住：

1. 按左箭头。
2. LeRobot 会丢弃当前 episode。
3. 你重新录这一条。

如果你想停止整个录制：

```text
Esc
```

如果键盘监听不工作，先不要强行录 20 条。可以把 `.env` 里的时间调短，例如：

```bash
EPISODE_TIME_S=12
RESET_TIME_S=5
```

然后重新运行 recording。第一次正式采集前，建议先录 2 条测试数据确认流程。

## 8. 第一次 smoke test 建议流程

1. 不放方块，只测试空动作 1 分钟。
2. 放方块，但不抓，只靠近和离开 3 次。
3. 测试夹爪在方块旁开合 3 次。
4. 完成 1 次慢速 pick-and-place。
5. 连续完成 5 次 pick-and-place。

记录异常：

- 夹爪闭合太慢
- 抓取时偏左/偏右
- 相机被手臂挡住
- follower 有延迟
- 线缆被拉扯
- 方块滑落

这些先写进 `docs/setup.md` 或 `results/data_log.csv` 的备注里。正式训练前，先把机械问题解决掉。
