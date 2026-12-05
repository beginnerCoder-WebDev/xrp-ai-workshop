# Step 7: Train the first XRP brain

The fastest way to a working brain is to copy the scripted driver first. That took under a minute in testing and gave a brain that solved 130 of 130 unseen mazes and levels. F.E.L.I.X. has both tools for this already: a recorder (`imitation_data.gd`) and a copier (`felix_imitate`).

## 7a. Teach the helper scripts about xrp\_sim

The helper scripts start several hidden simulators for training. Each needs one line changed so `--sim xrp` points at your folder:

- `felix/with_sims.sh` (Mac/Linux):

```bash
    --sim) [ "$2" = frc ] && SIM=../frc_sim; [ "$2" = xrp ] && SIM=../xrp_sim; shift 2 ;;
```

- `felix/with_sims.ps1` (Windows):

```powershell
    "--sim"     { $i++; if ($args[$i] -eq "frc") { $sim = "..\frc_sim" } elseif ($args[$i] -eq "xrp") { $sim = "..\xrp_sim" } }
```

## 7b. Record the teacher

This drives the scripted driver through 300 new mazes and writes down, at every step, the 8 sensor numbers and what the driver did. Use a full path for `--out`:

```bash
mkdir felix/data_xrp
godot --headless --path xrp_sim --script res://tests/imitation_data.gd -- --out /full/path/to/FELIX-AI/felix/data_xrp/teacher.txt --episodes 300 --first-seed 1000
```

**Expect** about 20 seconds and `wrote 116687 rows from 300 episodes (300 reached the goal)`.

## 7c. Copy it into a brain

```bash
cd felix
./build/felix_imitate --data data_xrp/teacher.txt --hidden 16,16 --obs 8 --epochs 30 --out models/xrp_imitate.txt
```

**Expect** about 5 seconds, ending `Final error 0.00179. Saved models/xrp_imitate.txt`. That file is your first XRP brain: 8 inputs, two layers of 16, 2 outputs, 450 numbers.

## 7d. Optional: let it practice on its own

F.E.L.I.X.'s evolution trainer also works on xrp\_sim, from scratch or starting from the copied brain. Set where Godot is first: `GODOT=/path/to/godot` on Mac/Linux, `$env:GODOT = "C:\path\to\godot.exe"` in PowerShell, and use `.\with_sims.ps1` instead of `./with_sims.sh` on Windows.

```bash
# from scratch
./with_sims.sh --sim xrp --servers 4 --mode train --model models/xrp_scratch.txt --minutes 60
# starting from the copied brain, with small changes
./with_sims.sh --sim xrp --servers 4 --mode train --init models/xrp_imitate.txt --model models/xrp_tuned.txt --sigma 0.03 --target 1 --minutes 30
```

What happened when these were tested on a small 2-core computer:

| Run | Result | Takeaway |
| --- | --- | --- |
| From scratch, about 25 generations | Solved 7 of 20 Easy test mazes, still improving | It learns, but slowly; more CPU cores (`--servers`) help a lot |
| Fine-tuning the copied brain, 58 generations | Exam scores dropped to 87–95% | It traded safety for the speed bonus; the trainer only saves a model that beats the best exam, so the 100% brain was kept |

PPO (`--mode ppo`) also connects if you add `--obs 1`, but it was only checked to start, not trained.

A brain that copies its teacher is only as good as the teacher. That is fine for a first version; "What comes next" lists ways to go further.

---

[← Step 6: Drive it and run the checks](06-drive-and-check.md) · [All steps](../README.md#the-steps) · [Step 8: Watch it drive and grade it →](08-watch-and-grade.md)
