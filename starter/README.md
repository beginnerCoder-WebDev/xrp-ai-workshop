# Starter zip

`XRP-sim-starter.zip` holds the finished result of Steps 2 to 7 of the guide. Use it to compare with your own work, or to skip ahead if you fall behind.

## What's inside

| File or folder | What it is |
| --- | --- |
| `xrp_sim/` | The finished XRP simulator (Steps 2 to 5, all changes made and tested) |
| `xrp_sim/tests/` | The tests: `xrp_tests.gd` (46 automatic checks), `maze_stress.gd` (checks many generated mazes), `level_report.gd` (level difficulty table) and `imitation_data.gd` (records the teacher for Step 7) |
| `felix/with_sims.sh` | F.E.L.I.X.'s Mac/Linux helper script, with one extra line so `--sim xrp` works (Step 7a) |
| `felix/with_sims.ps1` | The same for Windows PowerShell |
| `felix/models/xrp_imitate.txt` | A first trained XRP brain; it solved 130 of 130 unseen mazes and levels in testing |
| `README.txt` | A short summary of the above |
| `LICENSE-FELIX.txt` | The MIT license of F.E.L.I.X., which these files are based on |

## How to use it

You need F.E.L.I.X. downloaded and its trainer built first ([Step 1](../docs/01-setup.md)).

1. Download `XRP-sim-starter.zip` from this folder (click it, then the download button).
2. Unzip it into your `FELIX-AI` folder. In PowerShell, from the folder where the zip was downloaded:

```powershell
Expand-Archive XRP-sim-starter.zip -DestinationPath $HOME\FELIX-AI -Force
```

   This adds `xrp_sim` and replaces the two helper scripts. Everything else in `FELIX-AI` stays as it was.

3. Check it, from `FELIX-AI`:

```powershell
godot --headless --path xrp_sim --script res://tests/xrp_tests.gd
```

   Expect `46 checks, 0 failures` at the end.

If you already made your own `xrp_sim` and want to keep it, unzip into a different folder instead and compare the files side by side.

Tested with Godot 4.7.1 on 2026-12-04.
