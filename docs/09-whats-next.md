# What comes next

The simulator so far is a perfect world: sensors never lie and both wheels match. These next steps, roughly in order, make the brain ready for real XRPs.

1. **Add noise and randomness.** Real XRPs have noisy ultrasonic readings, gyro glitches like the dance robot's, wheels of slightly different strength and WiFi delay. Add each to `sim_core.gd`, picked at random every episode from the seed, and retrain. This is the most important step before real robots.
2. **Beat the teacher.** The recorder already supports DAgger: run it with `--student models/xrp_imitate.txt` so the brain drives and the teacher corrects it, then copy again. Or fine-tune with `--speed-bonus 0`, so evolution doesn't trade safety for speed.
3. **Add the line sensors.** The XRP's two reflectance sensors need lines on the floor, so this means a new kind of level with tape lines, and two more values in the observation.
4. **Measure a real XRP when you have one.** Replace the two "approximate" numbers in `config.gd` (robot size and sensor position) and check the real top speed and turning speed.
5. **Run the brain in Java on a real XRP.** [`FelixBrain.java`](../java/FelixBrain.java) reads the same brain file. Three rules: build the 8 numbers in the same order and scale as `_xrp_observation()`; drive with `arcadeDrive(forward, -turn, false)`, since WPILib counts turns the other way and squares inputs by default; decide every second loop (25 times a second).
6. **Several robots.** F.E.L.I.X.'s `frc_sim` shows how six robots learn together by self-play, the pattern for a multi-XRP version later.

**Version 2: solving the maze without a map.** Take the route guide away so the robot only knows where the goal is and where it is itself. It must build its own map as it drives, marking walls where the ultrasonic sensor hits them, and re-plan when it finds a dead end. F.E.L.I.X. did this in its later brains (`felix.txt`), with 7 distance beams. The XRP has only one sensor pointing forward, so it would have to turn to look around or rely more on memory, which makes this a harder second project.

---

[← Step 8: Watch it drive and grade it](08-watch-and-grade.md) · [All steps](../README.md#the-steps)
