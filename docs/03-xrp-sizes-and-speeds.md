# Step 3: Give the robot real XRP sizes and speeds

## How maze size works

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

---

[← Step 2: Copy felix_sim into xrp_sim](02-copy-the-simulator.md) · [All steps](../README.md#the-steps) · [Step 4: XRP sensors →](04-xrp-sensors.md)
