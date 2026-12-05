# Step 8: Watch it drive and grade it

Grade the brain on mazes it has never seen, then watch it drive in the window. On Windows, the programs are `.\build\felix_agent.exe` and `.\build\felix_imitate.exe`, and the helper is `.\with_sims.ps1`.

## 8a. The exam

From the `felix` folder:

```bash
./with_sims.sh --sim xrp --servers 3 --mode exam --model models/xrp_imitate.txt
```

The exam uses 20 new mazes per difficulty plus 5 drives on each hand-made level, none of them used in training. The copied brain's real result:

```
  random mazes, difficulty 1:  20/20  goals (100%)  wall hits 0  timeouts 0
  random mazes, difficulty 2:  20/20  goals (100%)  wall hits 0  timeouts 0
  random mazes, difficulty 3:  20/20  goals (100%)  wall hits 0  timeouts 0
  random mazes, difficulty 4:  20/20  goals (100%)  wall hits 0  timeouts 0
  random mazes, difficulty 5:  20/20  goals (100%)  wall hits 0  timeouts 0
  hand-made levels 1-6:         5/5 each  goals (100%)
  EXAM: random mazes 100%, hand-made levels 100%, overall 100.0% (130/130)
```

## 8b. Watch it

Use two terminals:

```bash
# terminal 1, in FELIX-AI: the simulator waits for the AI
godot --path xrp_sim -- --ai --realtime

# terminal 2, in FELIX-AI/felix: the brain drives
./build/felix_agent --mode play --model models/xrp_imitate.txt --difficulty 3 --episodes 5
```

`--realtime` runs at normal speed so you can follow it. The terminal prints one line per drive:

```
episode   1  seed 1  goal      steps 196  return   17.76  maze #1 (difficulty 3)
episode   2  seed 2  goal      steps 368  return   24.54  maze #2 (difficulty 3)
episode   3  seed 3  goal      steps 326  return   22.56  maze #3 (difficulty 3)
```

At 25 steps per second, 196 steps is about 8 seconds of driving. Try `--difficulty 5` for the hardest mazes, or `--level 6` for The Gauntlet.

---

[← Step 7: Train the first XRP brain](07-train-the-first-brain.md) · [All steps](../README.md#the-steps) · [What comes next →](09-whats-next.md)
