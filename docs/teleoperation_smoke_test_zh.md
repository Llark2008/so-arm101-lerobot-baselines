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

它只控制机器人，不保存训练数据。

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

如果 macOS 不允许终端监听键盘，这些按键可能没有反应。那时先用固定 episode 时间完成采集，必要时用 `Ctrl+C` 停止。

## 7. 第一次 smoke test 建议流程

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
