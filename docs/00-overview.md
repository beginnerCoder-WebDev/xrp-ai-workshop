# Overview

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

---

[All steps](../README.md#the-steps) · [Step 1: Set up the computer →](01-setup.md)
