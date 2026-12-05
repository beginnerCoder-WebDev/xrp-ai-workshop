# Step 6: Drive it yourself and run the checks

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

---

[← Step 5: Drivers, window and tests](05-drivers-window-and-tests.md) · [All steps](../README.md#the-steps) · [Step 7: Train the first XRP brain →](07-train-the-first-brain.md)
