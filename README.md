# Tank Force — Enemy Tank Controller Plugin (`tankfrce_enemy`)

**English** | [繁體中文](README.zh-TW.md) | [简体中文](README.zh-CN.md) | [日本語](README.ja.md) | [한국어](README.ko.md)

![MAME](https://img.shields.io/badge/MAME-0.289%2B-blue)
![Version](https://img.shields.io/badge/Version-0.2.0-brightgreen)
![Language](https://img.shields.io/badge/Lua-MAME%20Plugin-2C2D72)
![Hardware](https://img.shields.io/badge/Arcade-Namco%20System%201-orange)
![License](https://img.shields.io/badge/License-GPL--3.0-green)

> **Play as the Enemy!**
> An experimental MAME Lua plugin for Namco's arcade classic ***Tank Force*** (`tankfrce`) that lets a player take over any active enemy tank on screen in real time—using MAME's built-in **Player 1–10** input bindings (supporting both **keyboard and joystick/gamepad**)!

![tankfrce_enemy Demo](assets/tankfrce_enemy_demo_en.gif)

---

## Why This Plugin Exists

Classic arcade games are unforgettable, and taking direct control of the **enemy forces** turns a familiar stage into an unpredictable, hilarious, and competitive battle.

Started as an experimental project (`v0.2.0`)—based on a simple gameplay concept and built entirely with **Antigravity CLI** (AI)—`tankfrce_enemy` still has plenty of room to grow, but it demonstrates a fun idea: **without modifying a single byte of the original ROM**, MAME's Lua plugin API can hand enemy control over to a human player while keeping the original game engine's physics, wall collisions, muzzle flashes, sound effects, and AI intact.

This concept isn't limited to *Tank Force*—players and developers around the world can apply the exact same pattern to build **enemy-control plugins for their own favorite arcade games**! (See [Bring This Idea to Your Favorite Arcade Games](#bring-this-idea-to-your-favorite-arcade-games) below.)

---

## Key Features

- **Native MAME P1–P10 Input & Joystick Support**: Binds directly to MAME's General Inputs for any configured player (`CONTROL_PLAYER = 3` by default to avoid conflicting with original P1/P2). Supports **keyboards, gamepads, and arcade sticks**, and reflects changes made in MAME's `Tab` menu immediately!
- **Instant Target Switching**: Cycle through every alive, active enemy vehicle on screen (green tanks, gray armored cars, and all later-stage enemy types). Automatically switches to the next available enemy if your current tank is destroyed.
- **Seamless Manual / AI Handoff**: Hold directional input to take over steering (with newest-key priority for smooth cornering). Release to hand control right back to the original AI. Native wall-collision rules are fully preserved.
- **Manual Throttled Fire**: Suppresses the selected tank's automatic AI firing and fires on demand using the game's native shot trigger—preserving authentic muzzle flash, audio, and bullet collision—with a configurable cooldown (~1 shot/sec by default).
- **Auto-Hiding Lock-On Box & Clean Screen**: Highlights the newly locked enemy tank for `1.0` second (`BOX_HIDE_SECONDS`, set `0` to keep always visible) before automatically hiding to keep gameplay unobstructed. Automatically hides both the box and HUD during title screens, stage transitions, and Game Over.
- **Zero ROM Modification & Bank-Switch Safe**: Reads and writes Namco System 1 physical memory via `:c117`, completely immune to MC6809 bank switching. Supports `tankfrce` and its clones (`^tankfrce`).

---

## Requirements & Installation

### Requirements
- **MAME**: `0.289` or later (tested on Windows 11)
- **Game ROM**: `tankfrce` (Namco System 1 — *Tank Force*, or compatible clones)
- Official MAME site: [https://www.mamedev.org/](https://www.mamedev.org/)
- MAME Documentation: [https://docs.mamedev.org/index.html](https://docs.mamedev.org/index.html)

### Installation
1. Clone or download this repository (or grab the zip from **Releases**).
2. Copy the `tankfrce_enemy` folder into your MAME `plugins` directory:
   ```text
   <MAME_DIR>\plugins\tankfrce_enemy\
   ├── init.lua
   └── plugin.json
   ```
3. Launch MAME with the plugin enabled:

   **Option A — Command Line**
   ```powershell
   mame tankfrce -plugins -plugin tankfrce_enemy
   ```

   **Option B — MAME UI / `plugin.ini`**
   - Open MAME → **Plugins** → enable **Tank Force Enemy Controller (MAME P1-P10 / Joystick Support)**, or
   - Add `tankfrce_enemy 1` to your `plugin.ini` file (with `plugins 1` in `mame.ini`).

---

## Controls & HUD

### Controls (MAME General Inputs — Default: Player 3)

By default, `tankfrce_enemy` binds to **MAME Player 3** (`CONTROL_PLAYER = 3`) so it never conflicts with P1 or P2 in 2-player *Tank Force*. You can change `CONTROL_PLAYER` to any slot `1..10` in [`tankfrce_enemy/init.lua`](tankfrce_enemy/init.lua).

| MAME Input (Default P3) | Action |
| :--- | :--- |
| **`P3 Joystick Up / Down / Left / Right`** | Hold to steer the selected enemy tank; release to hand back to native AI |
| **`P3 Button 1`** (`FIRE_BUTTON = 1`) | Manually fire a bullet from the selected enemy tank (throttled by cooldown) |
| **`P3 Button 2`** (`SWITCH_BUTTON = 2`) | Cycle lock-on to the next alive & controllable enemy tank (shows lock-on box) |

**How to customize keys or bind a joystick/gamepad:**
1. Press **`Tab`** inside MAME.
2. Go to **Input Settings → Input Assignments (general) → Player 3 Controls** (or whichever `CONTROL_PLAYER` you chose).
3. Bind **P3 Up / Down / Left / Right**, **P3 Button 1**, and **P3 Button 2** to your keyboard or gamepad/joystick. Changes take effect immediately!

### HUD Indicator (Top-Left)

Shown only during active combat (automatically hidden on title screens, stage transitions, and Game Over):
```text
P3:T1/4 ^[MAN] R:RDY
```
- `P3`: Bound MAME player number (`CONTROL_PLAYER`)
- `T1/4`: Currently controlling enemy slot `#1` out of `4` controllable enemy tanks on screen
- `^` / `>` / `v` / `<`: Current tank facing direction
- `[MAN]` / `[AI]`: Manual steering (`MAN`) vs native AI (`AI`)
- `R:RDY` / `R:42`: Fire ready (`RDY`) or remaining cooldown frames

---

## Configuration (`CFG`)

Edit the `CFG` table at the top of [`tankfrce_enemy/init.lua`](tankfrce_enemy/init.lua) (all comments are bilingual Traditional Chinese & English):

| Parameter | Default | Description |
| :--- | :--- | :--- |
| `CONTROL_PLAYER` | `3` | MAME player index (`1..10`) to read General Inputs from |
| `FIRE_BUTTON` | `1` | MAME button number (`1..16`, maps to `P<n>_BUTTON1`) for manual fire |
| `SWITCH_BUTTON` | `2` | MAME button number (`1..16`, maps to `P<n>_BUTTON2`) for target cycling |
| `BOX_HIDE_SECONDS` | `1.0` | Seconds before the lock-on box auto-hides after target selection (`0` = never hide) |
| `FIRE_COOLDOWN_FRAMES` | `61` | Cooldown between manual shots (~60.6 FPS → ~1 shot/sec) |
| `AUTO_FIRE_SUPPRESS` | `true` | `true` disables native AI auto-fire on the controlled tank |
| `SUPPRESS_TIMER_VAL` | `0x40` | Safe countdown value held while suppressing auto-fire (must be `>= 2`) |
| `FIRE_FLASH_FRAMES` | `8` | Frames to flash yellow on fire while the box is visible |
| `BOX_HALF_SIZE` | `9` | Half-size of the lock-on box in pixels (sprites are 16×16) |
| `BOX_COLOR` | `0xFF00FF66` | Lock-on box color (bright green, ARGB) |
| `BOX_OUTLINE_COLOR` | `0xCC000000` | Outer outline color (semi-transparent black, ARGB) |
| `BOX_FLASH_COLOR` | `0xFFFFEE33` | Flash color on manual shot (bright yellow, ARGB) |
| `SPRITE_OFFSET_X` / `Y` | `0` / `0` | Pixel offset fine-tuning for the lock-on box |
| `HUD_ENABLED` | `true` | Toggle the top-left compact HUD during active combat |
| `DEBUG` | `false` | Set to `true` to print debug logs to the console |

---

## Technical Architecture & Memory Map

### Execution Flow

```mermaid
flowchart LR
    A["on_reset<br/>Bind :c117 program space<br/>& MAME P1-P10 input types"] --> B["on_frame<br/>Check +0x04/+0x24 liveness &<br/>scan 12 slots (0x300A00)"]
    B --> C{"Active combat?<br/>+0x04 ticking"}
    C -- No --> Z["Clear target & hide<br/>box + HUD completely"]
    C -- Yes --> D["Switch Btn: Cycle slot<br/>& reset box auto-hide timer"]
    C -- Yes --> E["Joystick: Write +0x07 DIR<br/>& hold +0x09 TURN_TIMER"]
    C -- Yes --> F["Fire Btn: Write +0x21 = 0x01<br/>or suppress with 0x40"]
    G["on_frame_done"] --> H["Draw box (if timer > 0)<br/>& top-left HUD"]
```

### Namco System 1 (`:c117`) Enemy Object Memory Map

Accessed via `manager.machine.devices[":c117"].spaces["program"]`:

- **Base Address**: `0x300A00` (`0x300A00..0x300F80`)
- **Slots**: `12` (`0..11`)
- **Stride**: `0x80` (128 bytes per enemy slot)
- **Valid Playfield Bounds**: `X <= 272`, `Y <= 212` (288×224 screen; right side is the ENEMY counter panel)

| Offset | Constant | Description |
| :--- | :--- | :--- |
| `+0x01` | `OFF_DEAD_FLAG` | Bit 7 (`0x80`) = destroyed / inactive ghost slot (excluded) |
| `+0x03` | `OFF_TYPE_ACTIVE` | Bit 7 (`0x80`) = active enemy vehicle; low 7 bits = vehicle type ID |
| `+0x04` | `OFF_TICK` | Per-frame liveness ticker (ticks every frame during active combat; freezes on stage transition, title, or Game Over) |
| `+0x07` | `OFF_DIR` | Facing direction (low 2 bits: `0`=Up, `1`=Right, `2`=Down, `3`=Left; Bit 7 `0x80` = stationary burst-fire stance) |
| `+0x09` | `OFF_TURN_TIMER` | Native AI turn countdown (held at `0x10` when `<= 2` during manual steering) |
| `+0x0D` | `OFF_POS_X` | Screen X coordinate (8-bit integer) |
| `+0x10` | `OFF_POS_Y` | Screen Y coordinate (8-bit integer) |
| `+0x21` | `OFF_FIRE_TIMER` | Native fire countdown (`0x01 -> 0x00` triggers shot; held at `0x40` to suppress auto-fire) |
| `+0x22` | `OFF_ALIVE_FLAG` | Non-zero = alive and active in combat (`0` = destroyed or not yet spawned) |
| `+0x24` | `OFF_FIRE_ANIM` | Native fire/burst sequence timer (non-zero = firing recoil or burst charge in progress) |
| `+0x30` | `OFF_READY_FLAG` | Bit 7 (`0x80`) = spawn animation finished and ready to move/fight |

---

## Bring This Idea to Your Favorite Arcade Games!

The core idea behind `tankfrce_enemy` is reusable across hundreds of classic arcade games in MAME—imagine controlling ghosts, enemy fighters, boss minions, or rival racers!

Here is the 5-step blueprint to adapt this concept to another MAME game:

1. **Find the Right Address Space**: Use MAME's debugger (`mame <rom> -debug`) or Lua console to locate the main CPU or bus memory space (prefer a flat physical space like `:c117` if the hardware uses bank switching).
2. **Locate the Enemy Object Array**: Watch RAM while enemies spawn, move, and get destroyed to identify the base address, slot count, and fixed struct stride (commonly `0x20`, `0x40`, or `0x80` bytes).
3. **Identify Lifecycle & Liveness Flags**: Pinpoint `active/type`, `alive/dead`, `spawn-ready`, `(X, Y)` coordinates, and a per-frame ticker byte so your plugin cleanly hides overlays during transitions and Game Over.
4. **Cooperate with the Native Engine**: Instead of teleporting sprites manually, write to the enemy's **direction byte** and **attack/fire timer** (and hold the AI turn timer when steering). Let the original game engine handle walls, animations, audio, and hitboxes naturally!
5. **Bind MAME General Inputs & Add Visual Feedback**: Use `ioport:token_to_input_type` + `ioport:type_seq` + `input:seq_pressed` for native keyboard/joystick support, and `screen:draw_box` / `screen:draw_text` inside `emu.register_frame_done` for a clean HUD.

---

## Known Limitations & Roadmap

This plugin is still an experimental project (`v0.2.0`) with room for future improvements:

- **Direction Override Only**: Holding directional input overrides movement direction, so manually stopping an enemy tank in place is not supported yet.
- **Single Controlled Enemy**: Only one enemy tank can be controlled at a time (no simultaneous multi-enemy control yet).
- **In-MAME Plugin Config Menu**: Currently `CONTROL_PLAYER` and `BOX_HIDE_SECONDS` are edited in `init.lua` rather than an in-MAME plugin settings menu.
- **Edge Cases Across Stages**: Certain special enemy types or stage edge cases may still need further testing and tuning.

Feedback, bug reports, ideas, and Pull Requests are very welcome!

---

## Support

If you enjoy this project and want to help cover my AI/dev tool costs to bring enemy-control plugins to more classic games, consider buying me a coffee on Ko-fi:

[![Ko-fi](https://img.shields.io/badge/Ko--fi-Support%20this%20project-FF5E5B?logo=ko-fi&logoColor=white)](https://ko-fi.com/ycl0120)

---

## License & Disclaimer

This project is licensed under the **GNU General Public License v3.0 (GPL-3.0)** — see the [LICENSE](LICENSE) file for details.

- **Maintainer**: `ycl0120` (concept & testing)
- **Development**: Code & documentation generated with **Antigravity CLI** (AI)
- **Disclaimer**: This is an unofficial, non-commercial MAME Lua plugin created for personal entertainment and technical exploration. It contains **no game ROMs, binaries, or copyrighted assets**.
