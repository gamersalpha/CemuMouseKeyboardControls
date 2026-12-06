# Cemu Mouse & Keyboard Controls (QWERTY & Beginner-Friendly Edition)

Play **The Legend of Zelda: Breath of the Wild** on **Cemu** using only a **QWERTY keyboard and mouse**—with smooth analog-like camera movement, automatic cursor hiding, and a quick `F1` unlock toggle—without needing vJoy or a physical controller.

---

## What's New in This Updated Setup
* **Standard QWERTY (`WASD`) Layout:** Converted from the original French AZERTY layout (`ZQSD`) so you can walk with `W`, `A`, `S`, `D` right out of the box.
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
3. Copy **`BotW_QWERTY_MouseKeyboard.xml`** into `Cemu/controllerProfiles/`.
4. Open **Cemu** and go to **Options > Input settings** in the top menu bar.
5. Under **Controller 1**, set:
   * **Emulated controller:** `Wii U GamePad`
   * **Controller:** `Keyboard [Keyboard]`
6. Click the **Profile** dropdown at the top, select **`BotW_QWERTY_MouseKeyboard`**, and click **Load**.
7. Close the Input settings window.

### Step 3: Launch the Game & Activate the Script
1. Double-click **The Legend of Zelda: Breath of the Wild** in Cemu to start the game.
2. Press **`Alt + Tab`** (or the **Windows key**) to switch to your desktop/folder.
3. Double-click **`MouseToKey_Cemu_v2_QWERTY.ahk`** to start the mouse-and-keyboard script.
4. Click back into the Cemu game window. Your cursor will automatically lock and disappear so you can move the camera freely!

---

## Complete Control Layout

### Mouse & Camera Controls
| Input | GamePad Equivalent | In-Game Action |
| :--- | :--- | :--- |
| **Mouse Move** | Right Stick | Rotate camera |
| **Left Click (Hold)** | `Y` Button | Melee attack / Draw bow (release to shoot) |
| **Right Click (Hold)** | `ZL` Trigger | Raise shield / Target lock-on / Aim bow |
| **Middle Click** | `L` Bumper | Use Sheikah Slate rune (Magnesis, Bombs, etc.) |
| **`F1` Key** | *Script Toggle* | **Lock / Unlock mouse cursor** for menus |

### Keyboard Controls (QWERTY)
| Key | GamePad Equivalent | In-Game Action |
| :--- | :--- | :--- |
| **`W` / `A` / `S` / `D`** | Left Stick | Move Link |
| **`Space`** | `X` Button | Jump / Open Paraglider |
| **`Left Shift`** | `B` Button | Sprint / Put away weapon / Cancel in menus |
| **`E`** | `A` Button | Interact / Pick up / Talk / Confirm in menus |
| **`R`** | `R` Bumper | Throw weapon |
| **`F`** | `+` (Plus) | Open Inventory & System menu |
| **`Tab`** | `-` (Minus) | Open / Close Sheikah Slate Map |
| **`V`** | Left Stick Click | Crouch / Sneak |
| **`Up` / `Down` / `Left` / `Right` Arrows** | D-Pad | Quick-switch runes, shields, weapons, or whistle |
| **`PgUp` / `PgDn`** | D-Pad Up / Down | Zoom in / out with Sheikah Slate scope |

---

## Beginner Tips & Troubleshooting

* **How do I click Cemu's top menu bar (`File`, `Options`, etc.)?**
  Press **`F1`** once. Your mouse arrow will reappear and unlock so you can click menus normally. Press **`F1`** again when you are ready to play.
* **How do I navigate Breath of the Wild's inventory and map?**
  *Breath of the Wild* does not support a mouse cursor inside its inventory or map screens. Use **`W/A/S/D`** (or the **Arrow keys**) to highlight items, **`E`** to select, and **`Left Shift`** to go back.
* **Why is my mouse still stuck after closing Cemu?**
  Look at the bottom-right Windows system tray (near the clock), right-click the green **`H`** (AutoHotkey) icon, and click **Exit**. If needed, press **`Ctrl + Shift + Esc`** to open Task Manager and end any **AutoHotkey** tasks.
* **How do I change camera sensitivity?**
  Right-click **`MouseToKey_Cemu_v2_QWERTY.ahk`**, choose **Edit script** (open in Notepad), and adjust these values near the top:
  ```ahk
  global r := 50        ; Camera sensitivity (lower = faster/more sensitive, higher = slower/smoother)
  global k := 0.01      ; Deadzone (lower = more reactive to tiny mouse movements)
  global nnp := 1.0     ; Response curve (1.0 = linear)
  ```
  Save the file and double-click it again to reload your changes.

---

## Files Included

* **`BotW_QWERTY_MouseKeyboard.xml`** — Pre-configured QWERTY keyboard profile for Cemu (place inside `Cemu/controllerProfiles/`).
* **`MouseToKey_Cemu_v2_QWERTY.ahk`** — AutoHotkey v2 mouse-to-camera script with `F1` toggle and auto-hide cursor.
* **`README.md`** — This setup and troubleshooting guide.
