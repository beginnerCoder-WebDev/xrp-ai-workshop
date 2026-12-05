# XRP AI Workshop

Build a simulator for the XRP robot and train an AI that drives it, step by step, on your own computer. You don't need an XRP to start.

The workshop builds on [F.E.L.I.X.](https://github.com/Aeligal/FELIX-AI), an open AI made by FRC Team 4091 DRIFT that learns to drive robots in simulation. You copy its maze simulator, turn the simulated robot into an XRP (real size, speed and sensors), and train a first XRP brain with F.E.L.I.X.'s own trainer.

**By the end you will have:**

- `xrp_sim`, a simulator of an XRP driving through mazes, using only sensors a real XRP has
- a trained XRP brain that drives mazes it has never seen
- the tools to test it, watch it drive, and improve it

> **In this first version, the AI drives the route but does not find it.** The simulator knows the maze and gives the robot directions, like a car's GPS. The AI's job is the driving: steering a 20 cm robot through 40 cm corridors without hitting walls. Solving mazes without a map is a later step.

## What you need

- A Windows, Mac or Linux computer, about 2 GB of free space. No graphics card needed.
- An internet connection to download the tools in Step 1.
- No XRP robot. Everything runs in simulation. Step 3 explains how to measure a real XRP later.

The commands in the guide are for Windows PowerShell. Step 1 ends with the differences for Mac and Linux. On Windows, [setup-shortcuts.ps1](setup-shortcuts.ps1) sets up the short commands `godot` and `felix` once, so you don't have to type full paths (Step 1d).

## The steps

Work through them in order. Each page ends with links to the previous and next step.

| Step | What you do |
| --- | --- |
| [Overview](docs/00-overview.md) | How the project works and what changes |
| [1. Set up the computer](docs/01-setup.md) | Install Godot and MinGW, download F.E.L.I.X., build its trainer, set up the short commands, watch it drive |
| [2. Copy the simulator](docs/02-copy-the-simulator.md) | Make your own `xrp_sim` folder from `felix_sim` |
| [3. XRP sizes and speeds](docs/03-xrp-sizes-and-speeds.md) | How maze size works; set the XRP's real size, speed and sensor numbers in `config.gd` |
| [4. XRP sensors](docs/04-xrp-sensors.md) | Two-wheel driving and the XRP's 8 sensor values in `sim_core.gd` |
| [5. Drivers, window and tests](docs/05-drivers-window-and-tests.md) | Update the files that read the sensors |
| [6. Drive it and run the checks](docs/06-drive-and-check.md) | Drive the XRP yourself and run 46 automatic checks |
| [7. Train the first brain](docs/07-train-the-first-brain.md) | Record a teacher and copy it into an AI brain |
| [8. Watch it drive and grade it](docs/08-watch-and-grade.md) | Take the exam on unseen mazes and watch the AI drive |
| [What comes next](docs/09-whats-next.md) | Noise, line sensors, real XRPs, solving mazes without a map |

Prefer one long page, or want to print it? The whole guide is also in [guide/XRP-simulator-guide.md](guide/XRP-simulator-guide.md).

## The starter zip

[starter/XRP-sim-starter.zip](starter/XRP-sim-starter.zip) holds the finished `xrp_sim` with every change from Steps 2 to 7 made and tested, plus a first trained brain. Use it to check your own work, or to catch up if you fall behind. See [starter/README.md](starter/README.md) for how to use it.

It also includes the tests, in `xrp_sim/tests/`:

| Test | What it checks |
| --- | --- |
| `xrp_tests.gd` | 46 automatic checks: the connection, two-wheel driving, the ultrasonic sensor, value ranges, repeatability, every hand-made level and every maze difficulty |
| `maze_stress.gd` | Generates many mazes per difficulty and checks every one |
| `level_report.gd` | Prints the difficulty table of the hand-made levels |
| `imitation_data.gd` | Not a check: records the hand-written driver for training the first brain (Step 7) |

Run the main checks from the `FELIX-AI` folder with `godot --headless --path xrp_sim --script res://tests/xrp_tests.gd`. Expect `46 checks, 0 failures`. [Step 6](docs/06-drive-and-check.md) explains the output.

## What's in this repository

```
xrp-ai-workshop/
├── README.md                    this page
├── docs/                        the guide, one page per step
│   ├── 00-overview.md
│   ├── 01-setup.md
│   ├── ...
│   └── 09-whats-next.md
├── guide/
│   └── XRP-simulator-guide.md   the whole guide on one page
├── starter/
│   ├── README.md                how to use the zip
│   └── XRP-sim-starter.zip      finished xrp_sim (with its tests) + helper scripts + a trained brain
├── java/
│   └── FelixBrain.java          runs a trained brain in WPILib Java, for real XRPs later
└── setup-shortcuts.ps1          one-time Windows setup: makes the short commands godot and felix
```

## Credits

The simulator and trainer come from [F.E.L.I.X.](https://github.com/Aeligal/FELIX-AI) by FRC Team 4091 DRIFT (The Carol Morgan School), released under the MIT License. The starter zip includes that license as `LICENSE-FELIX.txt`; keep it with the files when you share them.
