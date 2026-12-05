# Building an XRP Simulator with F.E.L.I.X.

## Overview

You will turn F.E.L.I.X.'s maze simulator (`felix_sim`) into an XRP simulator (`xrp_sim`) and train a first XRP brain with F.E.L.I.X.'s own trainer, all on one computer, without owning an XRP.

This works because F.E.L.I.X. keeps the brain and the world apart. The trainer (`felix_agent`) never knows what world it is in. It asks the simulator how many sensor numbers it will get, then learns. So you only change the *world*: the robot's size, speed and sensors. The trainer and the brain format stay exactly as they are.

**What changes and what stays:**

| Part | What happens to it |
| --- | --- |
| `felix_sim/` (the maze world) | Copied to `xrp_sim/`, then changed: XRP size and speed, XRP sensors, no sideways sliding |
| `felix/` (`felix_agent`, the trainers) | Used as it is; only the two helper scripts get one extra line each (Step 7) |
| Brain file format | Unchanged, so the same Java `FelixBrain` class can run it later on real XRPs |

**What you need:** a Windows, Mac or Linux computer, about 2 GB of free space, and a few evenings. No graphics card is needed.

**The first goal:** one simulated XRP that drives through mazes it has never seen, using only sensors a real XRP has.

**Important: in this first version, the AI drives the route but does not find it.** The simulator knows the maze and gives the robot the route, like a car's GPS saying "turn right in 40 cm". The AI's job is the driving: how hard to turn, when to slow down, and how to get a 20 cm robot through 40 cm corridors without hitting walls, using only the XRP's own sensors.

| Job | Done by |
| --- | --- |
| Finding the way through the maze | The route planner (ordinary path-finding on the known maze, not AI) |
| Driving that way without crashing | The AI brain |

On a real XRP, this means you type the real maze into a text file so the program knows the route. This is realistic for competitions (FRC teams know the field layout in advance), and it's how F.E.L.I.X. started too. A later version can take the map away so the AI must explore and solve the maze itself; see "What comes next".

## Step 1: Set up the computer

Install the tools, download F.E.L.I.X., build its trainer once, and watch F.E.L.I.X. drive. The commands are for Windows PowerShell; Mac and Linux differences are at the end of this step.

### 1a. Install the tools

| Tool | What it's for | How to get it |
| --- | --- | --- |
| Godot 4.7 (any 4.7.x) | Runs the simulators | Download from [godotengine.org/download](https://godotengine.org/download) and unzip everything |
| MinGW (with g++ and CMake) | Builds the trainer | `winget install -e --id BrechtSanders.WinLibs.POSIX.UCRT` |
| Git | Downloads F.E.L.I.X. | `winget install -e --id Git.Git` |

Close PowerShell, open a new one, and check that each of these prints a version: `g++ --version`, `mingw32-make --version`, `cmake --version`, `git --version`.

### 1b. Download F.E.L.I.X.

```powershell
cd $HOME
git clone https://github.com/Aeligal/FELIX-AI.git
```

### 1c. Build the trainer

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

### 1d. Set up the short commands `godot` and `felix`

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

### 1e. Watch F.E.L.I.X. drive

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

### 1f. What you can change when F.E.L.I.X. drives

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

### If something goes wrong

| Message | Fix |
| --- | --- |
| `Running 'nmake' '-?' failed` | The `-G "MinGW Makefiles"` part was missing. Run `Remove-Item -Recurse -Force build`, then the cmake commands again. |
| `g++` or `cmake` "not recognized" | MinGW isn't on your PATH. Open a new PowerShell window; if it still fails, reinstall with the winget command. |
| `Invalid project path specified: "felix_sim"` | PowerShell is in the wrong folder. Run `cd $HOME\FELIX-AI` first. |
| Window 2 can't connect | Window 1 isn't waiting. Start it with `-- --ai` and wait for "listening on 0.0.0.0:9090". |
| `model ... has 11 inputs / 2 outputs, but the game uses 11 / 3` | The simulator kept an earlier brain's settings. Add `--actions 2`, or restart window 1. |

**Mac and Linux:** install with Homebrew or apt (`brew install cmake` or `sudo apt install build-essential cmake`), leave out `-G "MinGW Makefiles"`, run `./build/felix_agent` instead of `.\build\felix_agent.exe`, and set the short name with `alias godot=/path/to/Godot`.

## Step 2: Copy felix\_sim into xrp\_sim

Make your own copy, so F.E.L.I.X.'s simulator stays untouched.

```powershell
cd $HOME\FELIX-AI
Copy-Item -Recurse felix_sim xrp_sim
Remove-Item -Recurse -Force xrp_sim\.godot -ErrorAction SilentlyContinue
```

This makes `xrp_sim` a **separate folder**, a full copy sitting next to `felix_sim` inside `FELIX-AI` (for example `C:\Users\<you>\FELIX-AI\xrp_sim`). From here on you only change `xrp_sim`; `felix_sim` stays as F.E.L.I.X. made it.

```
FELIX-AI\
├── felix\        the trainer (felix_agent.exe, brains in models\)
├── felix_sim\    F.E.L.I.X.'s maze simulator (unchanged)
├── xrp_sim\      your copy, which becomes the XRP simulator
└── ...           frc_sim\, vision\ and the rest of the repo
```

Then change three lines. Open each file with `notepad <file>` and find the text with Ctrl+F:

| File | Find | Change to |
| --- | --- | --- |
| `xrp_sim\project.godot` | `config/name="felix_sim"` | `config/name="xrp_sim"` |
| `xrp_sim\scripts\config.gd` | `"user://felix_settings.cfg"` | `"user://xrp_settings.cfg"` |
| `xrp_sim\scripts\main.gd` (optional) | `"F.E.L.I.X. Simulator"` and `brand_label.text = "F.E.L.I.X."` | `"XRP Simulator"` and `brand_label.text = "XRP"` |

**Check:** `godot --path xrp_sim` opens the same maze as F.E.L.I.X. Nothing else changes yet.

**Shortcut:** [XRP-sim-starter.zip](../starter/XRP-sim-starter.zip) holds the finished `xrp_sim` with Steps 2–5 done. Unzip it into `FELIX-AI` to compare with your work or to skip ahead to Step 6.

## Step 3: Give the robot real XRP sizes and speeds

### How maze size works

The generator builds a maze from **rooms**, not cells. Three numbers in each line of MAZE\_DIFFICULTIES (further down in this step) decide the size:

| Setting | Meaning |
| --- | --- |
| `cols` | How many rooms across |
| `rows` | How many rooms down |
| `width` | How wide each room and corridor is, in cells: 2 = 40 cm, 3 = 60 cm |

Neighbouring rooms are separated by a wall 1 cell thick. To make the maze, the generator knocks some of those walls down, so the rooms join into paths.

**Example: `cols 3`, `rows 2`, `width 2`.** That's 3 rooms across × 2 rooms down = 6 rooms, each 2 × 2 cells. Before any walls are knocked down:

```
##########
#..#..#..#   ← top row of rooms:    1, 2, 3
#..#..#..#
##########
#..#..#..#   ← bottom row of rooms: 4, 5, 6
#..#..#..#
##########
```

**Counting across.** Number the cells of one row. Each room is 2 floor cells with 1 wall cell before it, and one more wall closes the right side:

```
[#  .  .] [#  .  .] [#  .  .]  #
 room 1    room 2    room 3   closing wall
 3 cells   3 cells   3 cells  1 cell        → 3 × 3 + 1 = 10 cells
```

**Counting down.** Walk straight down one column. There are only 2 rooms stacked, one in the top row and one in the bottom row:

```
#   wall
.   room 1 (top row)
.
#   wall
.   room 4 (bottom row)
.
#   closing wall                           → 2 × 3 + 1 = 7 cells
```

**The rule:**

```
cells across = cols × (width + 1) + 1
cells down   = rows × (width + 1) + 1
size in cm   = cells × 20
```

The `+ 1` inside the brackets is each room's wall; the `+ 1` at the end is the closing wall. On screen, each cell is drawn as 32 pixels.

**The five XRP difficulties:**

| Difficulty | Rooms (cols × rows) | width | Cells | Floor size |
| --- | --- | --- | --- | --- |
| Easy | 4 × 3 | 3 | 17 × 13 | 3.4 m × 2.6 m |
| Medium | 5 × 4 | 3 | 21 × 17 | 4.2 m × 3.4 m |
| Narrow | 6 × 4 | 2 | 19 × 13 | 3.8 m × 2.6 m |
| Hard | 7 × 5 | 2 | 22 × 16 | 4.4 m × 3.2 m |
| Expert | 8 × 5 | 2 | 25 × 16 | 5.0 m × 3.2 m |

For Expert: 8 × (2 + 1) + 1 = 25 cells across, and 25 × 20 cm = 5.0 m. The XRP checks in Step 6 print these same sizes.

More rooms make a bigger maze with more turns and choices. A smaller `width` keeps the same layout but makes the corridors tighter, which is why Narrow feels harder than Easy at a similar size. The other settings shape the paths, not the size: `straight` (straight corridors vs zig-zags), `route` (how many rooms long the path from S to G is) and `dead_ends` (how many side branches lead nowhere).

All of the simulator's numbers live in one file, `xrp_sim/scripts/config.gd`, so this step only edits that file. The real XRP numbers come from WPILib's [Getting to know your XRP](https://docs.wpilib.org/en/stable/docs/xrp-robot/getting-to-know-xrp.html) page: 60 mm wheels, 155 mm between the wheels, motors at 90 RPM with no load, and an ultrasonic sensor that reads 2 cm to 4 m.

**The key decision: one maze cell = 20 cm.** The screen still draws a cell as 32 pixels, so 1 cm = 1.6 pixels. That makes the biggest maze about 5 m × 3 m, a size you could tape out on a floor later.

| Property | How to measure it | Setting in `config.gd` |
| --- | --- | --- |
| **Robot size** | Put the XRP on paper and mark the point between the two wheels (where it turns). Measure from there to the part that sticks out farthest, wheels included. That's the radius. | `ROBOT_RADIUS_CM` (now 10) |
| **Wheel spacing** | Measure from the middle of the left wheel's tread to the middle of the right wheel's tread. | `TRACK_WIDTH_CM` (now 15.5) |
| **Top speed (wheel max speed)** | Tape two lines 2 m apart on the floor. Start the robot 50 cm before the first line at full forward, and time it between the lines. Speed = 200 cm ÷ seconds. Do 3 runs and average them. | `WHEEL_MAX_SPEED_CM` (now 25: an estimate. The XRP docs give 60 mm wheels and 90 RPM motors with no load, so π × 6 cm × 90 ÷ 60 = 28 cm/s, rounded down for the robot's weight and floor friction) |
| **Reverse speed** | Same test, driving backwards. Divide by the forward speed. | `REVERSE_FACTOR` (now 1.0) |
| **Turning speed** | Spin in place at full turn for 5 seconds and read the gyro's total angle (in WPILib: `getAngleZ()`). Degrees ÷ 5 = degrees per second. Multiply by 0.01745 to get radians per second. | Check `MAX_TURN_RATE` (now 3.2). It's computed from speed and wheel spacing, so if it doesn't match, the wheels slip when turning. |
| **Sensor position** | Measure from the turning point (between the wheels) straight forward to the front of the ultrasonic sensor. | `US_FORWARD_CM` (now 8) |
| **Sensor range** | Put a box in front of the robot and print the ultrasonic reading (in WPILib: `getDistanceMeters() × 100`). Move the box from touching to far away, comparing each reading with your ruler. Note the closest and farthest distances it reads correctly. | `US_MIN_CM` (now 2) and `US_MAX_CM` (now 100) |
| **Sensor cone** | Stand a thin object, like a pen or a table leg, 50 cm straight ahead. Slide it sideways until the sensor stops seeing it, and measure how far you moved it. The half-angle in degrees = atan(sideways ÷ 50). | `US_CONE_DEG` (now ±7.5) |

Replace the "Robot motion" block in `config.gd` with this:

```gdscript
const CELL_SIZE := 32.0          # pixels per level cell (drawing scale)
const CM_PER_CELL := 20.0        # one maze cell is 20 cm on the floor
const PX_PER_CM := CELL_SIZE / CM_PER_CELL   # 1.6 px per cm
const ROBOT_RADIUS_CM := 10.0    # the XRP is about 20 cm across (approximate: measure yours)
const ROBOT_RADIUS := ROBOT_RADIUS_CM * PX_PER_CM   # 16 px

# --- Robot motion: an XRP has two driven wheels (differential drive) -------
const WHEEL_MAX_SPEED_CM := 25.0 # cm/s per wheel at full effort
const TRACK_WIDTH_CM := 15.5     # distance between the two wheels
const MAX_FORWARD_SPEED := WHEEL_MAX_SPEED_CM * PX_PER_CM          # 40 px/s
const MAX_TURN_RATE := 2.0 * WHEEL_MAX_SPEED_CM / TRACK_WIDTH_CM   # 3.2 rad/s
const REVERSE_FACTOR := 1.0      # an XRP reverses at full speed
const STRAFE_FACTOR := 0.0       # an XRP cannot slide sideways
```

Then change these other lines: `CONTROL_HZ := 25`, `TICKS_PER_STEP := 4`, `TICK_DT := 1.0 / 100.0`, `OBS_SIZE := 8`, `NAV_CLEARANCE := 24.0`, `MAX_EPISODE_STEPS := 1500` and `MOVER_MAX_SPEED_CELLS := 1.0`.

In `MOVING_DIFFICULTIES`, lower the three `"speed"` values from 1.0, 1.2, 1.5 to 0.6, 0.8, 1.0, so they stay under the new moving-wall limit.

Add the ultrasonic sensor's numbers under `WAYPOINT_LOOKAHEAD_CELLS`:

```gdscript
const US_MAX_CM := 100.0         # readings are capped here (the real sensor reaches 4 m)
const US_MIN_CM := 2.0           # the real sensor cannot measure closer than 2 cm
const US_CONE_DEG: Array[float] = [-7.5, 0.0, 7.5]   # three rays = a 15 degree cone (approximate)
const US_FORWARD_CM := 8.0       # the sensor sits about 8 cm in front of the robot's centre (approximate)
```

**Smaller mazes.** F.E.L.I.X.'s Expert maze would be 8 m long for an XRP. Replace the five lines in `MAZE_DIFFICULTIES` so every maze fits a room:

Reminder (from "How maze size works" at the top of this step): cells across = `cols × (width + 1) + 1`, cells down = `rows × (width + 1) + 1`, and each cell is 20 cm. For Expert: 8 × (2 + 1) + 1 = 25 cells = 5.0 m across, and 5 × (2 + 1) + 1 = 16 cells = 3.2 m down.

```gdscript
	{"name": "Easy", "width": 3, "cols": 4, "rows": 3, "straight": 0.8, "route": [2, 5], "dead_ends": 0.0},
	{"name": "Medium", "width": 3, "cols": 5, "rows": 4, "straight": 0.6, "route": [3, 7], "dead_ends": 0.3},
	{"name": "Narrow", "width": 2, "cols": 6, "rows": 4, "straight": 0.5, "route": [4, 8], "dead_ends": 0.5},
	{"name": "Hard", "width": 2, "cols": 7, "rows": 5, "straight": 0.35, "route": [6, 11], "dead_ends": 0.8},
	{"name": "Expert", "width": 2, "cols": 8, "rows": 5, "straight": 0.2, "route": [8, 14], "dead_ends": 1.0},
```

The two numbers marked "approximate" (robot size and sensor position) are guesses until you can measure a real XRP. Everything else comes from the WPILib page.

## Step 4: Give it the XRP's real sensors

This step changes `xrp_sim/scripts/sim_core.gd`, the physics heart, in five places. After it, the brain receives 8 numbers, and every one of them could come from a real XRP:

| Value | What it tells the brain | Formula | Range | On a real XRP |
| --- | --- | --- | --- | --- |
| **0. Distance ahead** | How far the nearest wall in front is | distance ÷ 100 cm | 0.02 (touching) to 1 (nothing within 1 m) | Ultrasonic rangefinder (`getDistanceMeters()`) |
| **1. Waypoint left or right** | Which side the next waypoint is on | sin(bearing) | −1 (left) to +1 (right) | Arena map + odometry |
| **2. Waypoint ahead or behind** | Whether the waypoint is in front | cos(bearing) | −1 (behind) to +1 (ahead) | Arena map + odometry |
| **3. Route left** | How much of the drive is still to go | route left ÷ route at start | 0 (at the goal) to 1 (at the start) | Arena map + odometry |
| **4. Left wheel speed** | How fast the left wheel turns | speed ÷ 25 cm/s | −1 (full reverse) to +1 (full forward) | Left wheel encoder |
| **5. Right wheel speed** | How fast the right wheel turns | speed ÷ 25 cm/s | −1 (full reverse) to +1 (full forward) | Right wheel encoder |
| **6. Turning** | How fast the robot is turning | turn rate ÷ 3.2 rad/s | −1 (left) to +1 (right) | Gyro (`getRateZ()`) |
| **7. Closing speed** | Whether the wall ahead is coming closer | change in distance per second ÷ 25 cm/s | −1 (closing in fast) to +1 (moving away) | Two ultrasonic readings in a row |

**How to get each value.** In `xrp_sim`, `_xrp_observation()` (in 4c below) computes all eight for you. On a real XRP, the Java robot program would get them like this. Every value ends up between −1 and 1, so cap anything outside that range.

| Value | How to get it on a real XRP |
| --- | --- |
| **0. Distance ahead** | Read the ultrasonic sensor in cm: `rangefinder.getDistanceMeters() * 100`. Cap it at 100, then divide by 100. |
| **1–2. Bearing** | Take the robot's position and heading from odometry (`odometry.getPoseMeters()`) and the waypoint from your route (see "How map + position give the direction" below). Angle to the waypoint = `Math.atan2(waypointY - y, waypointX - x)`. Bearing = that angle minus the heading, kept between −180° and 180°. Then value 1 = sin(bearing), value 2 = cos(bearing). |
| **3. Route left** | Measure the path from the robot to the goal on your map (the real maze you built on the floor, typed into a text file as a # and . grid like the level files), then divide by the same path's length at the start. |
| **4–5. Wheel speeds** | Read each encoder's speed: `leftEncoder.getRate()` and `rightEncoder.getRate()`. In the XRP template these are inches per second, so multiply by 2.54 for cm/s, then divide by 25. |
| **6. Turning** | Read the gyro's turn rate: `gyro.getRateZ()`, in degrees per second. Multiply by 0.01745 for radians per second, then divide by 3.2. |
| **7. Closing speed** | Keep the previous distance reading. Each decision: (distance now − previous distance) × 25 decisions per second ÷ 25 cm/s. |

**Watch the signs.** In the simulator, "right" and "clockwise" are positive. WPILib counts angles the other way (counterclockwise is positive), so flip the sign of values 1 and 6 on a real XRP: value 1 = −sin(bearing), value 6 = −turn rate ÷ 3.2.

**Why the route guide (values 1–3) is fair.** A real XRP has no GPS, but you build the arena, so you know its map. The robot's position comes from the encoders and gyro ("odometry"). Map + position = the direction to the next waypoint. F.E.L.I.X. also started with this guide before learning to drive without one.

**How map + position give the direction, step by step.** The simulator does these four steps for you. On a real XRP, the robot program on the laptop would do the same:

1. **Store the map.** You write down the arena as a grid of 20 cm cells, in the same `#` and `.` format as the level files: where the walls are, where the start and goal are.
2. **Track the position (odometry).** The robot starts on a known cell, facing a known direction. Every step, the encoders say how far the wheels moved, and the gyro says which way the robot faces. The program adds that movement to the last position:

```
x = x + distance × cos(heading)
y = y + distance × sin(heading)
```

WPILib has a ready-made class for this, `DifferentialDriveOdometry`.

3. **Plan the route and pick a waypoint.** On the map, find the shortest drivable path from the robot's cell to the goal. The waypoint is the point on that path 2 cells (40 cm) ahead of the robot. In `xrp_sim`, `nav_field.gd` does this, and `WAYPOINT_LOOKAHEAD_CELLS` sets the 40 cm.
4. **Turn it into the brain's numbers.** The bearing is the angle between where the robot faces and where the waypoint is. Value 1 = sin(bearing), value 2 = cos(bearing), and value 3 = path still to drive ÷ path at the start.

**Example.** The waypoint is 40 cm ahead and 40 cm to the right, so the bearing is 45° to the right. Value 1 = sin(45°) = 0.71 and value 2 = cos(45°) = 0.71: "turn right a bit while driving forward." If the waypoint were straight ahead, value 1 = 0 and value 2 = 1.

**One weakness.** Odometry slowly drifts: every bit of wheel slip adds a small error, so after a long drive the robot is a little off from where it thinks it is. In a small arena this works well enough. Adding that drift to the simulator is part of "What comes next."

### 4a. New sensor variables

**Which file:** all of Step 4 (4a to 4e) is in `xrp_sim\scripts\sim_core.gd`, not `config.gd` from Step 3. Open it from `FELIX-AI` with `notepad xrp_sim\scripts\sim_core.gd`, and use Ctrl+F to find each line mentioned below.

Under `var speed := 0.0`, add:

```gdscript
var wheel_left := 0.0          # px/s (encoder)
var wheel_right := 0.0         # px/s (encoder)
var turn_rate := 0.0           # rad/s, positive = clockwise on screen (gyro)
var _prev_us_cm := 0.0         # ultrasonic reading at the start of the step (for its rate)
```

In `reset()`, set `wheel_left`, `wheel_right` and `turn_rate` back to `0.0` next to `speed = 0.0`, and add `_prev_us_cm = ultrasonic_cm()` after `_prev_mover_pos = movers.pos.duplicate()`.

### 4b. Two-wheel driving in step()

F.E.L.I.X. turns and drives separately, like a swerve robot. An XRP turns by running its wheels at different speeds.

**Find these 11 lines** inside `func step(`. Ctrl+F for `speed = forward * Config.MAX_FORWARD_SPEED` takes you to the first one; the block ends with the line that starts `heading = wrapf(`:

```gdscript
	speed = forward * Config.MAX_FORWARD_SPEED
	if forward < 0.0:
		speed *= Config.REVERSE_FACTOR
	strafe_speed = strafe * Config.STRAFE_FACTOR * Config.MAX_FORWARD_SPEED
	var total := Vector2(speed, strafe_speed).length()
	if total > Config.MAX_FORWARD_SPEED:     # forward + sideways together: capped at max speed
		speed *= Config.MAX_FORWARD_SPEED / total
		strafe_speed *= Config.MAX_FORWARD_SPEED / total
	for t in Config.TICKS_PER_STEP:
		movers.advance(Config.TICK_DT, level)
		heading = wrapf(heading + turn * Config.MAX_TURN_RATE * Config.TICK_DT, -PI, PI)
```

**Delete all 11 lines and put these in their place:**

```gdscript
	_prev_us_cm = ultrasonic_cm()
	# XRP differential drive: mix [forward, turn] like WPILib's arcadeDrive (squareInputs = false).
	# turn > 0 turns clockwise on screen, so on a real XRP the brain's turn goes to arcadeDrive as -turn.
	var left := forward + turn
	var right := forward - turn
	var greater := maxf(absf(forward), absf(turn))
	if greater > 0.0:
		var saturated := (absf(forward) + absf(turn)) / greater
		left /= saturated
		right /= saturated
	wheel_left = left * Config.MAX_FORWARD_SPEED
	wheel_right = right * Config.MAX_FORWARD_SPEED
	speed = (wheel_left + wheel_right) * 0.5
	turn_rate = (wheel_left - wheel_right) / (Config.TRACK_WIDTH_CM * Config.PX_PER_CM)
	strafe_speed = 0.0                       # an XRP cannot slide sideways
	for t in Config.TICKS_PER_STEP:
		movers.advance(Config.TICK_DT, level)
		heading = wrapf(heading + turn_rate * Config.TICK_DT, -PI, PI)
```

**Leave everything after it as it is.** The line right below your new code should still be the one that starts `pos += (Vector2(cos(heading), sin(heading)) * speed`, followed by the wall checks. Keep the tabs at the start of each line exactly as shown: one tab for most lines, two inside the `if` and `for` blocks.

The mixing copies WPILib's `arcadeDrive` exactly, so a brain trained here sends the same numbers to a real XRP. The comment about `-turn` matters later: WPILib counts turns the other way round.

### 4c. The XRP observation

At the top of `build_observation()`, add `if obs_version == 1: return _xrp_observation()`. Then add these two functions below it:

**Why:**

- **`build_observation()` decides what the brain sees.** Every step, the simulator calls it to build the list of numbers sent to the brain. F.E.L.I.X.'s version builds 11 to 112 numbers from its 7 distance beams, which an XRP doesn't have.
- **The new first line is a shortcut.** It says: "in the XRP setup (observation version 1), skip F.E.L.I.X.'s code and send the 8 XRP numbers instead." F.E.L.I.X.'s code stays in the file, because other parts of the simulator still use pieces of it, so nothing else breaks.
- **`_xrp_observation()` builds those 8 numbers**, in the same order and with the same formulas as the table at the top of this step. The brain always gets them in this order, so the Java version on a real XRP must use it too.
- **`ultrasonic_cm()` imitates the real sensor.** A real ultrasonic sensor sends out a sound pulse in a narrow cone and reports the closest echo. The function copies that: it sends 3 rays from the sensor's position (8 cm in front of the centre) across a 15° cone, keeps the nearest wall, and limits the answer to 2–100 cm like the real sensor.

**Where exactly:** the shortcut goes on the line right after `func build_observation() -> Array[float]:`, indented with one tab. Paste the two functions just above the line `## Left-right mirror of the observation`.

```gdscript
func _xrp_observation() -> Array[float]:
	var obs: Array[float] = []
	var us := ultrasonic_cm()
	obs.append(us / Config.US_MAX_CM)                                          # 0
	var bearing := angle_difference(heading, (waypoint - pos).angle())
	obs.append(sin(bearing))                                                   # 1
	obs.append(cos(bearing))                                                   # 2
	obs.append(clampf(path_dist / start_path_dist, 0.0, 1.0))                  # 3
	obs.append(wheel_left / Config.MAX_FORWARD_SPEED)                          # 4
	obs.append(wheel_right / Config.MAX_FORWARD_SPEED)                         # 5
	obs.append(clampf(turn_rate / Config.MAX_TURN_RATE, -1.0, 1.0))            # 6
	obs.append(clampf((us - _prev_us_cm) * Config.CONTROL_HZ / Config.WHEEL_MAX_SPEED_CM, -1.0, 1.0))  # 7
	return obs


## The ultrasonic rangefinder in cm: the nearest wall in a narrow cone, measured from the front.
func ultrasonic_cm() -> float:
	var origin := pos + Vector2(cos(heading), sin(heading)) * Config.US_FORWARD_CM * Config.PX_PER_CM
	var max_px := Config.US_MAX_CM * Config.PX_PER_CM
	var nearest := max_px
	for a in Config.US_CONE_DEG:
		nearest = minf(nearest, cast_ray(origin, heading + deg_to_rad(a), max_px))
	return clampf(nearest / Config.PX_PER_CM, Config.US_MIN_CM, Config.US_MAX_CM)
```

`ultrasonic_cm()` reuses F.E.L.I.X.'s own ray caster (`cast_ray`), which already handles walls and moving walls.

### 4d. Always use the map guide

F.E.L.I.X.'s no-GPS mode builds its map from 7 rays, which an XRP doesn't have. At the top of `uses_sensed()`, add `if obs_version == 1: return false`.

### 4e. A safe start spot and the mirror

- **Start spot.** A 20 cm XRP starting in the middle of a 20 cm cell touches the wall in a 2-cell corridor, and the first move counts as a crash. In `start_position()`, try the cell centre and the 8 half-cell spots around it, and use the closest one where `circle_hits_wall(p, Config.NAV_CLEARANCE)` is false.

  **The problem.** F.E.L.I.X. starts the robot at the centre of the S cell. In a corridor 2 cells (40 cm) wide, that centre is only 10 cm from the wall on one side. The XRP's radius is also 10 cm, so its edge already touches the wall before it moves, and the first step counts as a crash:

  ```
  # # # #
  # S . #    ← S cell centre: 10 cm from the left wall
  # . . #      XRP radius: 10 cm  → touching the wall
  # # # #
  ```

  **The fix.** Start at a nearby spot where the robot has room, ideally the middle of the corridor. The code tries 9 spots, the S cell centre and the 8 spots half a cell (10 cm) away from it in every direction, and picks the closest one where the robot keeps at least 15 cm (`NAV_CLEARANCE`) from every wall. In the picture above, that's the point where the four floor cells meet, 20 cm from both walls.

  Find this function in `sim_core.gd` (Ctrl+F `func start_position`):

  ```gdscript
  func start_position() -> Vector2:
  	return (Vector2(level.start) + Vector2(0.5, 0.5)) * Config.CELL_SIZE
  ```

  Replace both lines with:

  ```gdscript
  func start_position() -> Vector2:
  	# The XRP (20 cm) is as wide as a whole cell, so the centre of the S cell can touch a wall
  	# in a 2-cell corridor. Start at the nearest spot around it with NAV_CLEARANCE all round.
  	var center := (Vector2(level.start) + Vector2(0.5, 0.5)) * Config.CELL_SIZE
  	var best := center
  	var best_d := INF
  	for dy in [-0.5, 0.0, 0.5]:
  		for dx in [-0.5, 0.0, 0.5]:
  			var p := center + Vector2(dx, dy) * Config.CELL_SIZE
  			var d := p.distance_to(center)
  			if d < best_d and not circle_hits_wall(p, Config.NAV_CLEARANCE):
  				best = p
  				best_d = d
  	return best
  ```
- **Mirror.** At the top of `mirror_spec()`, return the XRP version: the left and right wheels swap, and the bearing and turn rate flip sign. `perm = [0, 1, 2, 3, 5, 4, 6, 7]`, `sign = [1, -1, 1, 1, 1, 1, -1, 1]`, `action_sign = [1, -1]`.

The finished `sim_core.gd` in [the starter zip](../starter/XRP-sim-starter.zip) shows all five changes in place.

## Step 5: Update the drivers, the window and the tests

Files that read the old 11 numbers now have to read the new 8. This step fixes each one.

### 5a. The connection rules (ai\_protocol.gd)

In the `hello` section, only accept observation version 1 and 2 actions, so a mistaken setting fails with a clear message instead of strange behaviour:

```gdscript
				if not _is_whole(version) or int(version) != 1:
					out.reply = _error("xrp_sim has one observation: \"obs_version\" 1 (8 XRP values); start felix_agent with --obs 1")
					return out
```

Do the same for `action_size`: only `2` is allowed, with the message "an XRP cannot strafe".

### 5b. The scripted driver (scripted\_policy.gd)

The maze generator uses this driver to prove every maze can be solved, so it must read the new numbers. Replace the file's `act()` with:

```gdscript
static func act(obs: Array) -> Array[float]:
	var bearing := atan2(obs[1], obs[2])      # positive = waypoint to the right
	var turn := clampf(1.5 * bearing, -1.0, 1.0)
	var forward := 0.0
	if absf(bearing) < 0.35:
		forward = 1.0
	elif absf(bearing) < 1.0:
		forward = 0.4
	var front_cm: float = obs[0] * 100.0      # ultrasonic
	if front_cm < 15.0:
		forward = minf(forward, 0.3)
	return [forward, turn]
```

`reactive_policy.gd` (the moving-wall teacher) gets the same treatment: back up when `obs[0] * 100.0 < 30.0 and obs[7] < -0.15`, otherwise call `Scripted.act(obs)`.

**Don't use** `felix_agent --mode scripted` with xrp\_sim: its C++ copy of the scripted driver still reads F.E.L.I.X.'s 11 numbers.

### 5c. The window (main.gd)

- **Draw the ultrasonic cone** instead of 7 rays. In `_draw()`, replace the block under the comment `What the AI "sees"` with three lines from the sensor (`US_FORWARD_CM` in front of the robot) along the `US_CONE_DEG` angles, each `core.ultrasonic_cm()` long.
- **Default to the map guide.** In `_parse_args()`, set `core.guide = "oracle"`, `core.gps_plain = true` and `core.gps_moving = true`.

### 5d. The maze generator (maze\_generator.gd)

The XRP is slower, so give the generator's test drive longer before it calls a maze stuck: `STUCK_STEPS := 200` (8 s).

### 5e. Tests and levels

| What | Action | Why |
| --- | --- | --- |
| `tests/` | Keep `maze_stress.gd` and `level_report.gd`; delete the rest (and their `.uid` files) | They check F.E.L.I.X.'s 11–112-value sensors |
| `tests/xrp_tests.gd` | Add, from [the starter zip](../starter/XRP-sim-starter.zip) | 46 checks: connection, driving, ultrasonic, value ranges, repeatability, every level and maze difficulty |
| `tests/imitation_data.gd` | Add, from [the starter zip](../starter/XRP-sim-starter.zip) | Records the scripted driver for Step 7 |
| `tests/level_report.gd` | Add `core.time_limit = "route"` after `SimCore.new()` | Level 6 needs more than 60 s at XRP speed |
| `levels/moving/movingNN.txt` | Delete the four levels | They were drawn for F.E.L.I.X.'s smaller robot; the XRP gets stuck behind their doors |

## Step 6: Drive it yourself and run the checks

Before any AI touches it, check the simulator by hand and with the tests. Run everything from the `FELIX-AI` folder.

1. **Drive it.** Run `godot --path xrp_sim`, press **F1**, and drive with W/S or the up/down arrows, turning with Q/E or left/right. The robot is now slower and as wide as a cell, a short orange cone shows the ultrasonic sensor, and A/D (sideways) do nothing. Press **N** for a new maze and **\]** for harder ones.
2. **Run the XRP checks:**

```bash
godot --headless --path xrp_sim --script res://tests/xrp_tests.gd
```

3. **Stress the maze generator** (100 mazes per difficulty, about 30 seconds):

```bash
godot --headless --path xrp_sim --script res://tests/maze_stress.gd -- --count 100
```

**What you should see** from the XRP checks (this is the real output from the finished version):

```
== xrp_sim checks ==
  level 1 Level 1                  scripted 10/10, mean 1016 steps (40.6 s)
  level 2 Wide Serpentine          scripted 10/10, mean 1263 steps (50.5 s)
  level 3 Narrow Switchbacks       scripted 10/10, mean 1476 steps (59.0 s)
  level 4 Dead Ends                scripted 10/10, mean 1376 steps (55.1 s)
  level 5 Zig-Zags and Staircases  scripted 10/10, mean 1192 steps (47.7 s)
  level 6 The Gauntlet             scripted 10/10, mean 1711 steps (68.5 s)
  difficulty 1 Easy   : 30/30 valid, scripted 60/60, up to 3.4 m x 2.6 m
  difficulty 2 Medium : 30/30 valid, scripted 60/60, up to 4.2 m x 3.4 m
  difficulty 3 Narrow : 30/30 valid, scripted 60/60, up to 3.8 m x 2.6 m
  difficulty 4 Hard   : 30/30 valid, scripted 60/60, up to 4.4 m x 3.2 m
  difficulty 5 Expert : 30/30 valid, scripted 60/60, up to 5.0 m x 3.2 m
== 46 checks, 0 failures ==
```

The maze stress test should report 100/100 valid for every difficulty.

**If a check fails,** its `FAIL:` line says what broke. Two mistakes are common:

- **The robot crashes at step 1:** the start-spot fix from 4e is missing.
- **The scripted driver fails everywhere:** `scripted_policy.gd` still reads the old positions (`obs[7]`, `obs[8]`, `obs[3]`).

## Step 7: Train the first XRP brain

The fastest way to a working brain is to copy the scripted driver first. That took under a minute in testing and gave a brain that solved 130 of 130 unseen mazes and levels. F.E.L.I.X. has both tools for this already: a recorder (`imitation_data.gd`) and a copier (`felix_imitate`).

### 7a. Teach the helper scripts about xrp\_sim

The helper scripts start several hidden simulators for training. Each needs one line changed so `--sim xrp` points at your folder:

- `felix/with_sims.sh` (Mac/Linux):

```bash
    --sim) [ "$2" = frc ] && SIM=../frc_sim; [ "$2" = xrp ] && SIM=../xrp_sim; shift 2 ;;
```

- `felix/with_sims.ps1` (Windows):

```powershell
    "--sim"     { $i++; if ($args[$i] -eq "frc") { $sim = "..\frc_sim" } elseif ($args[$i] -eq "xrp") { $sim = "..\xrp_sim" } }
```

### 7b. Record the teacher

This drives the scripted driver through 300 new mazes and writes down, at every step, the 8 sensor numbers and what the driver did. Use a full path for `--out`:

```bash
mkdir felix/data_xrp
godot --headless --path xrp_sim --script res://tests/imitation_data.gd -- --out /full/path/to/FELIX-AI/felix/data_xrp/teacher.txt --episodes 300 --first-seed 1000
```

**Expect** about 20 seconds and `wrote 116687 rows from 300 episodes (300 reached the goal)`.

### 7c. Copy it into a brain

```bash
cd felix
./build/felix_imitate --data data_xrp/teacher.txt --hidden 16,16 --obs 8 --epochs 30 --out models/xrp_imitate.txt
```

**Expect** about 5 seconds, ending `Final error 0.00179. Saved models/xrp_imitate.txt`. That file is your first XRP brain: 8 inputs, two layers of 16, 2 outputs, 450 numbers.

### 7d. Optional: let it practice on its own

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

## Step 8: Watch it drive and grade it

Grade the brain on mazes it has never seen, then watch it drive in the window. On Windows, the programs are `.\build\felix_agent.exe` and `.\build\felix_imitate.exe`, and the helper is `.\with_sims.ps1`.

### 8a. The exam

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

### 8b. Watch it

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

## What comes next

The simulator so far is a perfect world: sensors never lie and both wheels match. These next steps, roughly in order, make the brain ready for real XRPs.

1. **Add noise and randomness.** Real XRPs have noisy ultrasonic readings, gyro glitches like the dance robot's, wheels of slightly different strength and WiFi delay. Add each to `sim_core.gd`, picked at random every episode from the seed, and retrain. This is the most important step before real robots.
2. **Beat the teacher.** The recorder already supports DAgger: run it with `--student models/xrp_imitate.txt` so the brain drives and the teacher corrects it, then copy again. Or fine-tune with `--speed-bonus 0`, so evolution doesn't trade safety for speed.
3. **Add the line sensors.** The XRP's two reflectance sensors need lines on the floor, so this means a new kind of level with tape lines, and two more values in the observation.
4. **Measure a real XRP when you have one.** Replace the two "approximate" numbers in `config.gd` (robot size and sensor position) and check the real top speed and turning speed.
5. **Run the brain in Java on a real XRP.** [`FelixBrain.java`](../java/FelixBrain.java) reads the same brain file. Three rules: build the 8 numbers in the same order and scale as `_xrp_observation()`; drive with `arcadeDrive(forward, -turn, false)`, since WPILib counts turns the other way and squares inputs by default; decide every second loop (25 times a second).
6. **Several robots.** F.E.L.I.X.'s `frc_sim` shows how six robots learn together by self-play, the pattern for a multi-XRP version later.

**Version 2: solving the maze without a map.** Take the route guide away so the robot only knows where the goal is and where it is itself. It must build its own map as it drives, marking walls where the ultrasonic sensor hits them, and re-plan when it finds a dead end. F.E.L.I.X. did this in its later brains (`felix.txt`), with 7 distance beams. The XRP has only one sensor pointing forward, so it would have to turn to look around or rely more on memory, which makes this a harder second project.
