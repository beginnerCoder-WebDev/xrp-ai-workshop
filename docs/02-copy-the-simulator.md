# Step 2: Copy felix\_sim into xrp\_sim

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

---

[← Step 1: Set up the computer](01-setup.md) · [All steps](../README.md#the-steps) · [Step 3: XRP sizes and speeds →](03-xrp-sizes-and-speeds.md)
