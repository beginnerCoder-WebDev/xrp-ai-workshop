# Step 4: Give it the XRP's real sensors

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

## 4a. New sensor variables

**Which file:** all of Step 4 (4a to 4e) is in `xrp_sim\scripts\sim_core.gd`, not `config.gd` from Step 3. Open it from `FELIX-AI` with `notepad xrp_sim\scripts\sim_core.gd`, and use Ctrl+F to find each line mentioned below.

Under `var speed := 0.0`, add:

```gdscript
var wheel_left := 0.0          # px/s (encoder)
var wheel_right := 0.0         # px/s (encoder)
var turn_rate := 0.0           # rad/s, positive = clockwise on screen (gyro)
var _prev_us_cm := 0.0         # ultrasonic reading at the start of the step (for its rate)
```

In `reset()`, set `wheel_left`, `wheel_right` and `turn_rate` back to `0.0` next to `speed = 0.0`, and add `_prev_us_cm = ultrasonic_cm()` after `_prev_mover_pos = movers.pos.duplicate()`.

## 4b. Two-wheel driving in step()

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

## 4c. The XRP observation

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

## 4d. Always use the map guide

F.E.L.I.X.'s no-GPS mode builds its map from 7 rays, which an XRP doesn't have. At the top of `uses_sensed()`, add `if obs_version == 1: return false`.

## 4e. A safe start spot and the mirror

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

---

[← Step 3: XRP sizes and speeds](03-xrp-sizes-and-speeds.md) · [All steps](../README.md#the-steps) · [Step 5: Drivers, window and tests →](05-drivers-window-and-tests.md)
