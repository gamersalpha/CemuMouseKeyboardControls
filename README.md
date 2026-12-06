# Cemu Mouse & Keyboard Controls (QWERTY & Beginner-Friendly Edition)

> [!IMPORTANT]
> **This fork has moved to its own repo: [gameanimeking-coder/Cemu-BotW-MouseKeyboard](https://github.com/gameanimeking-coder/Cemu-BotW-MouseKeyboard).**
>
> While tuning these controls for a real mouse and keyboard, the script was rewritten so much that it became a new project: separate melee and bow modes, right click to lock on or aim, left click to attack or shoot, mouse and scroll-wheel menu navigation, scroll-wheel quick-select, and fixes for random crouching, the bow cancelling itself, `Q` quitting Cemu, and an invisible mouse pointer after the script ends. Get the latest version there; the files below are the older v2 setup.

Play **The Legend of Zelda: Breath of the Wild** on **Cemu** using only a **QWERTY keyboard and mouse**—with smooth camera movement, automatic cursor hiding, and a quick `F1` unlock toggle—without needing vJoy or a physical controller.

---

## Features & Improvements

* **Standard QWERTY (`WASD`) Layout:** Pre-configured for standard `W`, `A`, `S`, `D` movement right out of the box.
* **`F1` Cursor Lock / Unlock Toggle:** Press `F1` at any time inside Cemu to unlock your mouse cursor and bring back the visible pointer for clicking Cemu's top menus.
* **Auto-Hide Cursor:** Automatically hides the Windows arrow while playing so it doesn't sit in the middle of your screen in windowed or fullscreen mode.
* **No Crouch Conflict:** Left Stick Click (Crouch) is mapped cleanly to `C` (triggered by the `V` key), avoiding any overlap with right-stick camera movement.
* **Hook-Free & Crash-Free:** Uses low-level polling instead of global keyboard/mouse hooks so Cemu won't crash during gameplay.

---

## Step-by-Step Setup Guide

### Step 1: Install AutoHotkey v2
1. Download and install **AutoHotkey v2** from [autohotkey.com](https://www.autohotkey.com/download/). *(Make sure it is **v2.0+**, not v1.1).*

### Step 2: Load the Controller Profile in Cemu
1. **Do NOT run the `.ahk` script yet** (so your mouse stays unlocked while you configure Cemu).
2. Open your Cemu folder and locate the **`controllerProfiles`** subfolder.
3. Copy **`BotW_QWERTY_MouseKeyboard-v2.xml`** into `Cemu/controllerProfiles/`.
4. Open **Cemu** and go to **Options > Input settings** in the top menu bar.
5. Under **Controller 1**, set:
   * **Emulated controller:** `Wii U GamePad`
   * **Controller:** `Keyboard [Keyboard]`
6. Open the **Profile** dropdown at the top, select **`BotW_QWERTY_MouseKeyboard-v2`**, and click **Load**.
7. Close the Input settings window.

### Step 3: Launch the Game & Activate the Script
1. Launch **The Legend of Zelda: Breath of the Wild** in Cemu.
2. Press **`Alt + Tab`** (or the **Windows key**) to switch back to your folder.
3. Double-click **`MouseToKey_Cemu_v2_QWERTY-v2.ahk`** to start the script.
4. Click back into the Cemu game window. Your cursor will lock and disappear automatically so you can look around with your mouse.

### Step 4: Increase In-Game Camera Speed
Because Cemu's keyboard controller profile translates mouse movement into digital stick inputs, camera turning speed is controlled directly inside the game:
1. In-game, press **`F`** to open your menu.
2. Go to **System > Options**.
3. Set **Camera Sensitivity** to **Fast** or **Very Fast**.

---

## Complete Control Layout

### Mouse & Camera Controls
| Input | GamePad Equivalent | In-Game Action |
| :--- | :--- | :--- |
| **Mouse Move** | Right Stick | Rotate camera |
| **Left Click (Hold)** | `Y` Button | Melee attack / Draw bow (release to shoot) |
| **Right Click (Hold)** | `ZL` Trigger | Raise shield / Target lock-on / Aim bow |
| **Middle Click** | `L` Bumper | Use Sheikah Slate rune (Magnesis, Bombs, etc.) |
| **`F1` Key** | *Script Toggle* | **Lock / Unlock mouse cursor** for Cemu menus |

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

## Troubleshooting

* **How do I click Cemu's top menu bar (`File`, `Options`, etc.)?**
  Press **`F1`** once. Your mouse cursor will unlock and reappear so you can use menus normally. Press **`F1`** again when you return to the game.
* **How do I navigate Breath of the Wild's inventory and map?**
  *Breath of the Wild* does not support a mouse cursor inside its inventory or map screens. Use **`W/A/S/D`** (or the **Arrow keys**) to highlight items, **`E`** to select, and **`Left Shift`** to go back.
* **How do I close the script?**
  Right-click the green **`H`** (AutoHotkey) icon in your Windows system tray (bottom-right near the clock) and select **Exit**, or press **`Ctrl + Shift + Esc`** to open Task Manager and end any **AutoHotkey** processes.

---

## Files Included

* **`BotW_QWERTY_MouseKeyboard-v2.xml`** — Pre-configured QWERTY keyboard profile for Cemu (place inside `Cemu/controllerProfiles/`).
* **`MouseToKey_Cemu_v2_QWERTY-v2.ahk`** — AutoHotkey v2 mouse-to-camera script with `F1` toggle and auto-hide cursor.
* **`README.md`** — Setup and control reference guide.

---

## Credits

* Based on the hook-free AutoHotkey v2 polling architecture from [gamersalpha/CemuMouseKeyboardControls](https://github.com/gamersalpha/CemuMouseKeyboardControls).
