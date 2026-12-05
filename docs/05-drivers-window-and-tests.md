# Step 5: Update the drivers, the window and the tests

Files that read the old 11 numbers now have to read the new 8. This step fixes each one.

## 5a. The connection rules (ai\_protocol.gd)

In the `hello` section, only accept observation version 1 and 2 actions, so a mistaken setting fails with a clear message instead of strange behaviour:

```gdscript
				if not _is_whole(version) or int(version) != 1:
					out.reply = _error("xrp_sim has one observation: \"obs_version\" 1 (8 XRP values); start felix_agent with --obs 1")
					return out
```

Do the same for `action_size`: only `2` is allowed, with the message "an XRP cannot strafe".

## 5b. The scripted driver (scripted\_policy.gd)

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

## 5c. The window (main.gd)

- **Draw the ultrasonic cone** instead of 7 rays. In `_draw()`, replace the block under the comment `What the AI "sees"` with three lines from the sensor (`US_FORWARD_CM` in front of the robot) along the `US_CONE_DEG` angles, each `core.ultrasonic_cm()` long.
- **Default to the map guide.** In `_parse_args()`, set `core.guide = "oracle"`, `core.gps_plain = true` and `core.gps_moving = true`.

## 5d. The maze generator (maze\_generator.gd)

The XRP is slower, so give the generator's test drive longer before it calls a maze stuck: `STUCK_STEPS := 200` (8 s).

## 5e. Tests and levels

| What | Action | Why |
| --- | --- | --- |
| `tests/` | Keep `maze_stress.gd` and `level_report.gd`; delete the rest (and their `.uid` files) | They check F.E.L.I.X.'s 11–112-value sensors |
| `tests/xrp_tests.gd` | Add, from [the starter zip](../starter/XRP-sim-starter.zip) | 46 checks: connection, driving, ultrasonic, value ranges, repeatability, every level and maze difficulty |
| `tests/imitation_data.gd` | Add, from [the starter zip](../starter/XRP-sim-starter.zip) | Records the scripted driver for Step 7 |
| `tests/level_report.gd` | Add `core.time_limit = "route"` after `SimCore.new()` | Level 6 needs more than 60 s at XRP speed |
| `levels/moving/movingNN.txt` | Delete the four levels | They were drawn for F.E.L.I.X.'s smaller robot; the XRP gets stuck behind their doors |

---

[← Step 4: XRP sensors](04-xrp-sensors.md) · [All steps](../README.md#the-steps) · [Step 6: Drive it and run the checks →](06-drive-and-check.md)
