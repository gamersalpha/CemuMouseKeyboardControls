# Cemu Mouse & Keyboard Controls (QWERTY & Beginner-Friendly Edition)

Play **The Legend of Zelda: Breath of the Wild** on **Cemu** using only a **QWERTY keyboard and mouse**—with smooth analog-like camera movement, tuned DPI responsiveness, automatic cursor hiding, and a quick `F1` unlock toggle—without needing vJoy or a physical controller.

---

## What's New in This Updated Setup
* **Standard QWERTY (`WASD`) Layout:** Converted from the original French AZERTY layout (`ZQSD`) so you can walk with `W`, `A`, `S`, `D` right out of the box.
* **No Random Crouching (`v2` Key Fix):** Fixed a keybind overlap from the original profile where moving the camera right (`P`) accidentally triggered Left Stick Click (`P`), causing Link to crouch randomly. Crouch is now cleanly isolated on `V` (`C` in Cemu).
* **Looser Camera Response & DPI Tuning:** Lowered Cemu's right-stick deadzone (`0.08`) and tuned the script's response curve (`r`, `k`, `nnp`, `threshold`) so camera movement feels fluid rather than tight or sticky, with clear presets for different mouse DPI settings.
* **`F1` Cursor Lock / Unlock Toggle:** Press `F1` at any time inside Cemu to freeze camera tracking and bring back your visible mouse pointer for navigating Cemu menus.
* **Auto-Hide Cursor:** Automatically hides the Windows arrow while playing so it doesn't sit in the middle of your screen in windowed or fullscreen mode.
* **Hook-Free & Crash-Free:** Uses low-level polling instead of global keyboard/mouse hooks so Cemu won't crash after a minute of play.

---

## Step-by-Step Setup Guide (First-Time Users)

### Step 1: Install AutoHotkey v2
1. Download and install **AutoHotkey v2** from [autohotkey.com](https://www.autohotkey.com/download/). *(Make sure it is **v2.0+**, not v1.1).*

### Step 2: Load the Controller Profile in Cemu
1. **Do NOT run the `.ahk` script yet** (otherwise your mouse will lock before you finish clicking Cemu's menus).
2. Open your Cemu folder and look for the **`controllerProfiles`** subfolder.
3. Copy **`BotW_QWERTY_MouseKeyboard-v2.xml`** into `Cemu/controllerProfiles/`.
4. Open **Cemu** and go to **Options > Input settings** in the top menu bar.
5. Under **Controller 1**, set:
   * **Emulated controller:** `Wii U GamePad`
   * **Controller:** `Keyboard [Keyboard]`
6. Click the **Profile** dropdown at the top, select **`BotW_QWERTY_MouseKeyboard-v2`**, and click **Load**.
7. Close the Input settings window.

### Step 3: Set In-Game Camera Speed (Recommended)
1. Launch **The Legend of Zelda: Breath of the Wild** in Cemu.
2. Once in-game, press **`F`** (or `+`) to open your inventory/system menu and go to **System > Options**.
3. Change **Camera Sensitivity** from *Normal* to **Fast** or **Very Fast** for the smoothest mouse feel.

### Step 4: Activate the Mouse & Keyboard Script
1. Press **`Alt + Tab`** (or the **Windows key**) to switch to your desktop/folder.
2. Double-click **`MouseToKey_Cemu_v2_QWERTY-v2.ahk`** to start the mouse-and-keyboard script.
3. Click back into the Cemu game window. Your cursor will automatically lock and disappear so you can move the camera freely!

---

## Complete Control Layout

### Mouse & Camera Controls
| Input | GamePad Equivalent | In-Game Action |
| :--- | :--- | :--- |
| **Mouse Move** | Right Stick (`U/I/O/P`) | Rotate camera |
| **Left Click (Hold)** | `Y` Button (`L`) | Melee attack / Draw bow (release to shoot) |
| **Right Click (Hold)** | `ZL` Trigger (`LCtrl`) | Raise shield / Target lock-on / Aim bow |
| **Middle Click** | `L` Bumper (`1`) | Use Sheikah Slate rune (Magnesis, Bombs, etc.) |
| **`F1` Key** | *Script Toggle* | **Lock / Unlock mouse cursor** for menus |

### Keyboard Controls (QWERTY)
| Key | GamePad Equivalent | In-Game Action |
| :--- | :--- | :--- |
| **`W` / `A` / `S` / `D`** | Left Stick | Move Link |
| **`Space`** | `X` Button | Jump / Open Paraglider |
| **`Left Shift`** | `B` Button | Sprint / Put away weapon / Cancel in menus |
| **`E`** | `A` Button (`E`) | Interact / Pick up / Talk / Confirm in menus |
| **`R`** | `R` Bumper (`R`) | Throw weapon |
| **`F`** | `+` (Plus) (`F`) | Open Inventory & System menu |
| **`Tab`** | `-` (Minus) (`M`) | Open / Close Sheikah Slate Map |
| **`V`** | Left Stick Click (`C`) | Crouch / Sneak |
| **`Up` / `Down` / `Left` / `Right` Arrows** | D-Pad | Quick-switch runes, shields, weapons, or whistle |
| **`PgUp` / `PgDn`** | D-Pad Up / Down | Zoom in / out with Sheikah Slate scope |

---

## Tuning Sensitivity & Mouse DPI

Because Cemu's keyboard controller API reads digital key presses (`U / I / O / P`) rather than raw analog values, your physical mouse DPI controls how far you move your hand to trigger camera rotation, while **in-game Camera Sensitivity** controls maximum turn speed.

To adjust the script for your mouse DPI, right-click **`MouseToKey_Cemu_v2_QWERTY-v2.ahk`**, choose **Edit script** (open in Notepad), and change `r` near the top:

```ahk
global r := 100       ; Virtual stick radius (adjust based on your mouse DPI)
global k := 0.005     ; Center deadzone (lower = more reactive to small movements)
global nnp := 0.85    ; Response curve (<1.0 = looser/faster initial response, 1.0 = linear)
global threshold := 1 ; Diagonal activation threshold (lower = smoother diagonal panning)
```

### Recommended `r` Values by Mouse DPI
* **400 – 800 DPI (Low DPI):** Set `r := 45` to `60`
* **1000 – 1600 DPI (Standard / Default):** Set `r := 90` to `120` *(Default: `100`)*
* **2400 – 3200+ DPI (High DPI):** Set `r := 140` to `180`

Save the file and double-click it again to apply your changes.

---

## Beginner Tips & Troubleshooting

* **How do I click Cemu's top menu bar (`File`, `Options`, etc.)?**
  Press **`F1`** once. Your mouse arrow will reappear and unlock so you can click menus normally. Press **`F1`** again when you are ready to play.
* **How do I navigate Breath of the Wild's inventory and map?**
  *Breath of the Wild* does not support a mouse cursor inside its inventory or map screens. Use **`W/A/S/D`** (or the **Arrow keys**) to highlight items, **`E`** to select, and **`Left Shift`** to go back.
* **Why is my mouse still stuck after closing Cemu?**
  Look at the bottom-right Windows system tray (near the clock), right-click the green **`H`** (AutoHotkey) icon, and click **Exit**. If needed, press **`Ctrl + Shift + Esc`** to open Task Manager and end any **AutoHotkey** tasks.

---

## Credits

* Based on the hook-free AutoHotkey v2 polling architecture from [gamersalpha/CemuMouseKeyboardControls](https://github.com/gamersalpha/CemuMouseKeyboardControls).
* Converted to QWERTY (`WASD`), fixed keybind conflicts, tuned for DPI responsiveness, and expanded with `F1` cursor lock/auto-hide controls.

---

## Files Included

* **`BotW_QWERTY_MouseKeyboard-v2.xml`** — Pre-configured QWERTY keyboard profile for Cemu with fixed crouch mapping and lowered right-stick deadzone (place inside `Cemu/controllerProfiles/`).
* **`MouseToKey_Cemu_v2_QWERTY-v2.ahk`** — AutoHotkey v2 mouse-to-camera script with `F1` toggle, auto-hide cursor, and DPI tuning parameters.
* **`README.md`** — This setup, DPI tuning, and troubleshooting guide.
