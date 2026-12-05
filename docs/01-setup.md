# Step 1: Set up the computer

Install the tools, download F.E.L.I.X., build its trainer once, and watch F.E.L.I.X. drive. The commands are for Windows PowerShell; Mac and Linux differences are at the end of this step.

## 1a. Install the tools

| Tool | What it's for | How to get it |
| --- | --- | --- |
| Godot 4.7 (any 4.7.x) | Runs the simulators | Download from [godotengine.org/download](https://godotengine.org/download) and unzip everything |
| MinGW (with g++ and CMake) | Builds the trainer | `winget install -e --id BrechtSanders.WinLibs.POSIX.UCRT` |
| Git | Downloads F.E.L.I.X. | `winget install -e --id Git.Git` |

Close PowerShell, open a new one, and check that each of these prints a version: `g++ --version`, `mingw32-make --version`, `cmake --version`, `git --version`.

## 1b. Download F.E.L.I.X.

```powershell
cd $HOME
git clone https://github.com/Aeligal/FELIX-AI.git
```

## 1c. Build the trainer

The trainer (`felix_agent`) arrives as C++ code, so it has to be compiled into a program once.

```powershell
cd $HOME\FELIX-AI\felix
cmake -S . -B build -G "MinGW Makefiles"   # plan the build for MinGW
cmake --build build -j                     # compile: makes build\felix_agent.exe
ctest --test-dir build                     # test it
```

**Expect** the build to end with `[100%] Built target ...` and the tests to show 5 of 7 passing. The two failures are problems in F.E.L.I.X.'s own tests, not your build:

- `test_mlp` needs a file (`data/reference_model.txt`) that was never uploaded to GitHub.
- `test_remote_train` has one Windows-only check that expects "refused" but gets "timed out". Its line `corridor: ... trained success 100%` shows the trainer works.

## 1d. Set up the short commands `godot` and `felix`

Instead of typing full paths every time, run this workshop's setup script **once**. It makes two short commands that work in every new PowerShell window:

| Command | Runs |
| --- | --- |
| `godot` | The Godot simulator (the version ending in `_console.exe`, which shows results in PowerShell) |
| `felix` | The trainer, `felix\build\felix_agent.exe` |

1. Download [setup-shortcuts.ps1](../setup-shortcuts.ps1) from this repository (open it, then the download button) into your Downloads folder.
2. In PowerShell:

```powershell
cd $HOME\Downloads
powershell -ExecutionPolicy Bypass -File .\setup-shortcuts.ps1
```

   `-ExecutionPolicy Bypass` only lets this one script run; it changes no Windows setting. The script looks for Godot in your Downloads, Desktop and Documents folders and asks for the path if it can't find it.

3. Close PowerShell and open a new window. Check that both work: `godot --version` and `felix --help`.

From now on the guide's `.\build\felix_agent.exe` can be typed as just `felix`. Run it from the `felix` folder, because paths like `models/felix_general.txt` are looked up from the folder you're in.

**If the script can't be used**, set the short names by hand in each new window:

```powershell
Set-Alias godot "C:\path\to\Godot_v4.7.2-stable_win64_console.exe"
Set-Alias felix "$HOME\FELIX-AI\felix\build\felix_agent.exe"
```

If your Windows user name or the Godot folder has letters outside the English alphabet and `godot` doesn't start, move Godot to a simple folder such as `C:\Godot` and run the script again with `-GodotPath "C:\Godot\Godot_v4.7.2-stable_win64_console.exe"`.

## 1e. Watch F.E.L.I.X. drive

Use two PowerShell windows. The folder matters: Godot runs from `FELIX-AI`, the trainer from `FELIX-AI\felix`.

```powershell
# Window 1: the simulator waits on port 9090
cd $HOME\FELIX-AI
godot --path felix_sim -- --ai --realtime

# Window 2: the trainer drives (after window 1 says "listening on 0.0.0.0:9090")
cd $HOME\FELIX-AI\felix
.\build\felix_agent.exe --mode play --model models/felix_general.txt --difficulty 3 --episodes 5 --guide oracle
```

The robot drives in the Godot window, and window 2 prints one line per drive, then a summary like `success 100%`. Step 1 is done.

## 1f. What you can change when F.E.L.I.X. drives

All of these are options for `.\build\felix_agent.exe` in window 2, while window 1 waits with `-- --ai`. In `--mode play` the brain drives and you watch. To drive yourself, start the simulator without `--ai` (`godot --path felix_sim`) and press **F1**; **F2** switches back to AI mode.

**Modes (`--mode`): who drives, and why**

| Mode | What happens |
| --- | --- |
| `play` | A brain drives; you watch |
| `scripted` | The hand-written driver drives |
| `random` | Random moves (the "how bad is luck?" baseline) |
| `exam` | A brain is graded on unseen mazes and levels, with a score at the end |
| `sweep` | A driver runs every hand-made level and prints a table |
| `train` / `ppo` | Teach a new brain (two different learning methods) |

**Models (`--model`): which brain**

| Brain | Good at | Needs |
| --- | --- | --- |
| `models/felix_general.txt` | Mazes where nothing moves | `--guide oracle` |
| `models/felix_moving.txt` | Moving walls (older) | `--guide oracle` |
| `models/felix.txt` | Everything, without GPS; can slide sideways | Nothing extra |
| `models/per_level/felix_level01.txt` to `06` | One hand-made level each | `--level` with that number |

The other `felix_ppo_...` brains in the folder are experiments from the team's training history.

**Mazes: where it drives**

| Option | Values | Meaning |
| --- | --- | --- |
| `--difficulty` | `1` Easy, `2` Medium, `3` Narrow, `4` Hard, `5` Expert | Random mazes, harder as the number goes up |
| `--maze-seed` | Any number | Always the same maze (use with `--difficulty`) |
| `--level` | `1` to `6` | A hand-made level; 6 is The Gauntlet |
| `--moving` | Add it, with `--difficulty 1` to `3` | Random mazes with moving walls |
| `--moving-level` | `1` to `4` | A hand-made level with moving walls |
|  |  |  |

**Other useful options**

| Option | Values | Meaning |
| --- | --- | --- |
| `--episodes` | Any number (default 20) | How many drives |
| `--guide` | `oracle` or `sensed` | GPS-style arrow, or the robot builds its own map |
| `--goal` | `touch` or `center` | Touching the goal counts, or the centre must be inside it |
| `--time-limit` | `fixed`, `route` or `long` | 30 s, scaled to the maze, or 5 minutes |
| `--actions` | `2` or `3` | Forward and turn, or also slide sideways; must match the brain |

Examples (each one was run and works):

```powershell
.\build\felix_agent.exe --mode play --model models/felix_general.txt --difficulty 5 --episodes 10 --guide oracle
```

```powershell
# The best brain on hard mazes, no GPS
.\build\felix_agent.exe --mode play --model models/felix.txt --difficulty 4 --episodes 5

# The same maze (number 42) every time, to compare runs
.\build\felix_agent.exe --mode play --model models/felix_general.txt --difficulty 3 --maze-seed 42 --episodes 3 --guide oracle

# A hand-made level with the brain trained only for it
.\build\felix_agent.exe --mode play --model models/per_level/felix_level04.txt --level 4 --episodes 3 --guide oracle

# The Gauntlet (level 6) with the general brain
.\build\felix_agent.exe --mode play --model models/felix_general.txt --level 6 --episodes 3 --guide oracle

# Random mazes with moving walls
.\build\felix_agent.exe --mode play --model models/felix_moving.txt --moving --difficulty 2 --episodes 5 --guide oracle

# A hand-made moving-wall level
.\build\felix_agent.exe --mode play --model models/felix.txt --moving-level 1 --episodes 3

# Stricter rules: centre must reach the goal, 30-second limit
.\build\felix_agent.exe --mode play --model models/felix_general.txt --difficulty 2 --episodes 5 --guide oracle --goal center --time-limit fixed

# The hand-written driver, to compare with a brain
.\build\felix_agent.exe --mode scripted --difficulty 5 --episodes 5 --guide oracle --actions 2

# Random moves, to see how bad pure luck is
.\build\felix_agent.exe --mode random --difficulty 1 --episodes 5

# Every hand-made level, with a table at the end
.\build\felix_agent.exe --mode sweep --model models/felix_general.txt --episodes 5 --guide oracle

# The full exam: 20 new mazes per difficulty plus every level
.\build\felix_agent.exe --mode exam --model models/felix_general.txt --guide oracle
```

Two tips:

- **For `sweep` and `exam`, restart window 1 without `--realtime`.** They run over a hundred drives, which would take hours at normal speed.
- **After running `felix.txt`** (3 outputs), add `--actions 2` to the next command or restart window 1. Otherwise the simulator keeps 3 actions, and a 2-output brain or the scripted driver stops with an error.

## If something goes wrong

| Message | Fix |
| --- | --- |
| `Running 'nmake' '-?' failed` | The `-G "MinGW Makefiles"` part was missing. Run `Remove-Item -Recurse -Force build`, then the cmake commands again. |
| `g++` or `cmake` "not recognized" | MinGW isn't on your PATH. Open a new PowerShell window; if it still fails, reinstall with the winget command. |
| `Invalid project path specified: "felix_sim"` | PowerShell is in the wrong folder. Run `cd $HOME\FELIX-AI` first. |
| Window 2 can't connect | Window 1 isn't waiting. Start it with `-- --ai` and wait for "listening on 0.0.0.0:9090". |
| `model ... has 11 inputs / 2 outputs, but the game uses 11 / 3` | The simulator kept an earlier brain's settings. Add `--actions 2`, or restart window 1. |

**Mac and Linux:** install with Homebrew or apt (`brew install cmake` or `sudo apt install build-essential cmake`), leave out `-G "MinGW Makefiles"`, run `./build/felix_agent` instead of `.\build\felix_agent.exe`, and set the short name with `alias godot=/path/to/Godot`.

---

[← Overview](00-overview.md) · [All steps](../README.md#the-steps) · [Step 2: Copy felix_sim into xrp_sim →](02-copy-the-simulator.md)
