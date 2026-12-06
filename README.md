# Breath of the Wild on Cemu: Mouse & Keyboard Controls

> [!NOTE]
> This fork has the **same, up-to-date version** as the main repo, **[gameanimeking-coder/Cemu-BotW-MouseKeyboard](https://github.com/gameanimeking-coder/Cemu-BotW-MouseKeyboard)**, where it is maintained. Both are kept in sync, so you can use the files right here. Star or watch the main repo for updates and to report issues.

Play **The Legend of Zelda: Breath of the Wild** on **Cemu** with a **mouse and a QWERTY keyboard**: mouse camera, sword on left click, bow on right click, and scroll-wheel weapon switching. No controller or vJoy needed.

**New here?** Do the [Setup](#setup-5-minutes) once, then keep the [Controls Cheat Sheet](#controls-cheat-sheet) open next to the game until the keys become muscle memory.

---

## Controls Cheat Sheet

Your left hand stays on **`W` `A` `S` `D`**; everything important is within reach of it. Your right hand is on the mouse.

### The 2 things to know first

1. **The mouse buttons change job with `X`.** The game starts in **Sword mode**. Press **`X`** to switch to **Bow mode**, and **`X`** again to go back. Nothing appears on screen when you switch: if right click does the wrong thing, you are in the other mode, so press `X` once.
2. **`F1` frees your mouse** so you can click Cemu's own menu bar (File, Options...). Press **`F1`** again to go back to playing.

### Moving around

| Key | What it does | Tip |
| :--- | :--- | :--- |
| **`W` `A` `S` `D`** | Walk / run | |
| **Move the mouse** | Turn the camera | Too slow? See [Setup step 4](#4-make-the-camera-faster-in-game) |
| **`Space`** | Jump | Press again in the air to **open the paraglider** |
| **`Left Shift`** (hold) | Sprint | Uses stamina (the green wheel) |
| **`V`** | Crouch / sneak | Press again to stand up |
| **`E`** | Talk, pick up, open, interact | Whatever the on-screen **A** prompt says |
| **`Q`** (tap) | **Center the camera** behind Link | If an enemy is close, it locks on instead |
| **`Z`** | Look through the Sheikah Scope (binoculars) | `PgUp` / `PgDn` zoom |
| **`4`** | Whistle (call your horse) | |

### Fighting with a sword: Sword mode (default)

| Input | What it does | Tip |
| :--- | :--- | :--- |
| **Left click** | Attack | Click repeatedly for a combo |
| **Left click** (hold, then let go) | Charged **spin attack** | |
| **Right click** (hold) | **Lock on** to an enemy and **raise your shield** | `Q` does the same |
| **Right click** (hold) + **`E`** just before a hit | **Parry** (reflect the attack) | Needs a shield |
| **Right click** (hold) + **`Space`** + direction | **Dodge**: backflip (`S`) or side hop (`A` / `D`) | Perfect dodge = flurry rush |
| **`R`** (hold, then let go) | Throw your weapon | |
| **Middle click** | Use your current rune (bombs, magnesis...) | Change rune with `3` |

### Shooting a bow: Bow mode (press `X`)

| Input | What it does | Tip |
| :--- | :--- | :--- |
| **Right click** (hold) | Take out the bow and **aim** | Move the mouse to aim |
| **Left click** (while aiming) | **Shoot** when you let go of the left button | Hold left to keep the arrow drawn |
| Keep holding **right click** after a shot | The next arrow is ready automatically | |
| Let go of **right click** without shooting | Lower the bow, no arrow wasted | |
| **Left click** (not aiming) | Sword attack, as in Sword mode | Quick way to switch from bow to sword |
| Aim while jumping or gliding | Slow motion aiming | |

### Changing weapons, shields, arrows and runes (quick-select)

Hold the number key, pick with the **scroll wheel** (or by moving the mouse), then let go of the key to equip.

| Key (hold) | Sword mode | Bow mode |
| :--- | :--- | :--- |
| **`1`** + scroll | Choose a **weapon** | Choose a **bow** |
| **`2`** + scroll | Choose a **shield** | Choose an **arrow type** (fire, ice...) |
| **`3`** + scroll | Choose a **rune** | Choose a **rune** |
| **`4`** (tap) | Whistle | Whistle |

* **Scroll up** = previous item, **scroll down** = next item.
* *Breath of the Wild* only lists bows and arrows while you are aiming. In Bow mode, `1` and `2` aim for you so the list opens.
* If `2` or `3` show nothing, you don't have any shields or runes yet.

### Menus and map

| Input | What it does |
| :--- | :--- |
| **`F`** | Open / close the **inventory** (gear, food, materials, system) |
| **`Tab`** | Open / close the **map** (Sheikah Slate) |
| **Left click** / **Right click** | Previous / next **page** (Adventure Log, Inventory, System) |
| **Scroll wheel** | Previous / next **category** (weapons, bows, shields, armor, materials, food, key items) |
| **`W` `A` `S` `D`** | Move between item slots |
| **`E`** | Select / use / equip (for example: pick a food, then **Eat**) |
| **`Left Shift`** | Back / close the menu |
| **Move the mouse** | Turn Link around in the inventory |

### Script keys

| Key | What it does |
| :--- | :--- |
| **`X`** | Switch **Sword mode** / **Bow mode** |
| **`F1`** | Free the mouse for Cemu's menu bar / go back to playing |

---

## How do I...?

* **...switch from sword to bow?** Press `X`, then hold right click to aim and use left click to shoot. Press `X` again for the sword.
* **...pick a different arrow (fire, ice, bomb)?** In Bow mode, hold `2` and scroll, then let go of `2`.
* **...change my sword or bow?** Hold `1` and scroll (Sword mode = weapons, Bow mode = bows).
* **...use a rune (bomb, magnesis, stasis, cryonis)?** Hold `3` and scroll to pick one, then middle click to use it.
* **...eat food to heal?** Press `F`, scroll to the food category, move to the food with `W` `A` `S` `D`, press `E`, choose **Eat**.
* **...fix the camera after spinning around?** Tap `Q` (or right click in Sword mode) with no enemy nearby.
* **...glide?** Jump with `Space`, then press `Space` again in the air.
* **...call my horse?** Tap `4`.
* **...click Cemu's menus (File, Options)?** Press `F1`, click what you need, press `F1` again.

---

## Setup (5 minutes)

### 1. Install AutoHotkey v2
Download and install **AutoHotkey v2** from [autohotkey.com](https://www.autohotkey.com/download/). It must be **v2.0 or newer**, not v1.1.

### 2. Add the controller profile to Cemu
1. Open Cemu's **`controllerProfiles`** folder:
   * Normal install: paste `%APPDATA%\Cemu\controllerProfiles` into the File Explorer address bar and press Enter.
   * Portable install: the `portable\controllerProfiles` folder next to `Cemu.exe`.
2. Copy **`BotW_QWERTY_MouseKeyboard.xml`** into that folder.
3. In Cemu, open **Options > Input settings**.
4. Under **Controller 1**, set **Emulated controller** to `Wii U GamePad` and **Controller** to `Keyboard [Keyboard]`.
5. In the **Profile** dropdown at the top, pick **`BotW_QWERTY_MouseKeyboard`** and click **Load**.
6. Close the Input settings window. Cemu remembers this, so you only do it once.

### 3. Start the game and the script
1. Start **Breath of the Wild** in Cemu.
2. Double-click **`MouseToKey_Cemu_QWERTY.ahk`**. A green **H** icon appears in the Windows tray (bottom right, near the clock).
3. Click into the game window. The mouse pointer disappears and the mouse now turns the camera.

You can start the script before or after Cemu. It only does something while the game window is in front, and leaves Cemu's settings windows alone.

### 4. Make the camera faster (in game)
Camera speed is set inside the game, not in the script:
1. Press **`F`**, then right click until you reach **System**.
2. Open **Options** and set **Camera Sensitivity** to **Fast** or **Very Fast**.

### Closing the script
Right-click the green **H** in the tray and choose **Exit**. Don't end it from Task Manager: that can leave your mouse pointer invisible (see Troubleshooting).

---

## Troubleshooting

* **Right click does the wrong thing (lock-on instead of aiming, or the other way).**
  You are in the other mode. Press `X` once.
* **Left / right click switch pages during play, or attack inside a menu.**
  The script tracks menus by the keys that open and close them (`F`, `Tab`, `Shift`). Press `Left Shift` once: it closes any open menu and puts the script back in game mode.
* **The mouse turns the camera but I can't click Cemu's menu bar.**
  Press `F1` to free the mouse, and `F1` again to go back to playing.
* **My mouse pointer is invisible or flickers in Windows after playing.**
  The script was ended from Task Manager or crashed while the pointer was hidden. Start the script again (it fixes the pointer when it starts) and close it from the tray icon. Or open **Settings > Accessibility > Mouse pointer and touch**, change the pointer style and change it back.
* **Nothing happens when I press keys or move the mouse.**
  Check the green **H** is in the tray (the script is running), and that you loaded the **`BotW_QWERTY_MouseKeyboard`** profile in Cemu (Setup step 2).
* **Holding `1`, `2` or `3` shows an empty list.**
  You don't have items of that type yet (shields, runes), or for bows and arrows, you are in Sword mode: press `X`.

---

## Files

* **`MouseToKey_Cemu_QWERTY.ahk`**: the AutoHotkey v2 script (mouse camera, Sword / Bow modes, menu controls, scroll-wheel quick-select, `F1` mouse toggle, pointer hiding).
* **`BotW_QWERTY_MouseKeyboard.xml`**: the Cemu controller profile the script is made for.
* **`README.md`**: this guide.

<details>
<summary><b>For tinkerers: how the script works</b></summary>

* Cemu sees a Wii U GamePad driven by keys. The profile maps those keys; the script turns the mouse into right-stick key presses and handles the mouse buttons.
* Behind the scenes the mouse buttons send **`K`** (ZR, bow), **`J`** (L, rune / previous page), **`Q`** (ZL, lock-on), **`L`** (Y, attack) and **`R`** (next page). You never press these yourself. None of them are keys the script also reads, so they can't trigger each other.
* **Hook-free:** keys and buttons are read by polling about 60 times a second, and the scroll wheel through Windows Raw Input only while you hold `1`/`2`/`3` or a menu is open. No global keyboard or mouse hooks, which crashed Cemu in older scripts.
* The script never holds `Ctrl` or `Alt`. Holding `Ctrl` while `Q` repeated used to send Cemu **Ctrl+Q (Quit)**.
* Only the standard arrow pointer is hidden, and it is restored from your cursor file when you leave the game or close the script.
* Settings at the top of the script: `r`, `k`, `nnp`, `threshold` (camera feel), `wheelTapMs` / `wheelGapMs` (scroll step timing), `logEnabled` (writes `input-log.txt` for troubleshooting).

</details>

---

## Why This Is Its Own Repo (Not a Fork)

This started as a fork of [gameanimeking-coder/CemuMouseKeyboardControlsEN](https://github.com/gameanimeking-coder/CemuMouseKeyboardControlsEN), an English/QWERTY version of [gamersalpha/CemuMouseKeyboardControls](https://github.com/gamersalpha/CemuMouseKeyboardControls). While tuning it to play properly with a mouse and keyboard, the script was rewritten so much that it no longer made sense as a fork:

* **Controls redesigned for mouse and keyboard** instead of copying the Wii U GamePad one button at a time: Sword and Bow modes, mouse buttons and scroll wheel in menus, scroll-wheel quick-select.
* **Bugs fixed:** random crouching (a camera key was also crouch), the bow cancelling itself (the script reacted to its own `1`/`2` presses), `Q` quitting Cemu (Ctrl+Q), and an invisible mouse pointer after the script ended.
* **Cemu stability:** removed the cursor handling that preceded a Cemu crash (reloading every system cursor on each focus change), and the script now ignores Cemu's settings windows.

## Credits

* Hook-free AutoHotkey v2 polling approach from [gamersalpha/CemuMouseKeyboardControls](https://github.com/gamersalpha/CemuMouseKeyboardControls).
* QWERTY layout, Sword / Bow and menu modes, scroll-wheel quick-select, and the pointer and Cemu-quit fixes added in this edition.
