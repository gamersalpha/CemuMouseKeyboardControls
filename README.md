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
| **Move the mouse** | Turn the camera | Same distance = same angle. Set up once with `F2`, then `-` / `=` ([Setup step 4](#4-tune-the-camera)) |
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
| **Scroll up** / **Scroll down** | While holding something with Magnesis: **push** it away / **pull** it closer | Each notch moves it a bit; keep scrolling to keep it moving. Outside a rune, scroll down whistles and scroll up taps the rune menu |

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
| **Scroll wheel** | Inventory: previous / next **category** (weapons, bows, shields, armor, materials, food, key items). Map: **zoom** in / out |
| **`T`** / **`G`** or **Mouse 4** / **Mouse 5** (thumb buttons) | Previous / next **category**, also in **shops** (where the scroll wheel moves between slots) and the **Hyrule Compendium** (where the wheel zooms) |
| **Left click** / **Right click** in the `Tab` menu | Previous / next **page** of the Sheikah Slate: Map, Runes, Album, Hyrule Compendium |
| **`W` `A` `S` `D`** | Move between item slots |
| **`E`** | Select / use / equip (for example: pick a food, then **Eat**) |
| **Middle click** | **Sort** the items in the current category |
| **`Space`** | **Drop** the selected item |
| **`Left Shift`** | Back / close the menu |
| **Move the mouse** | Turn Link around in the inventory |

### Script keys (new keys the script adds)

| Key | What it does |
| :--- | :--- |
| **`X`** | Switch **Sword mode** / **Bow mode**. This changes what the mouse buttons do (see the table below). |
| **`F1`** | Free the mouse for Cemu's menu bar / go back to playing |
| *(optional label)* **MENU** / **MAP** | Off by default. With `ModeLabel=1` under `[Display]` in `settings.ini`, shown top-left while the script thinks the inventory / map is open. Wrong? `Left Shift` clears it, `F` / `Tab` set it |
| **`F2`** | **Calibrate the camera** once (see [Setup step 4](#4-tune-the-camera)) |
| **`-`** / **`=`** | Lower / raise **mouse sensitivity** (shown top-left, remembered) |
| **`[`** / **`]`** | Camera stops **sooner** / **later** after your hand stops (shown top-left, remembered) |
| **`T`** / **`G`** or **Mouse 4** / **Mouse 5** (thumb buttons) | Previous / next **category**, anywhere: **shops**, inventory, **Hyrule Compendium**. In normal play it just nudges the camera a little |
| **Scroll wheel** | While playing: **D-pad Up / Down** (Magnesis push / pull, Scope zoom). In the map: **zoom** (right stick up / down). While holding `1` / `2` / `3`: previous / next item. In the inventory: previous / next category |

### Every Wii U GamePad button, and what to press

![Where BotW's face-button actions sit on Wii U, Xbox and PS4 controllers](button-guide.svg)

The game's on-screen prompts show Wii U GamePad buttons, and the same button does different things depending on where you are. Find the button the game shows, then the situation you are in:

| GamePad button | Situation | What the game does | You press |
| :--- | :--- | :--- | :--- |
| **Y** | Playing | **Attack** with your weapon (hold, then let go = spin attack) | **Left click** (Sword mode, or Bow mode when not aiming) |
| **Y** | Inventory | **Sort** the items in the current category | **Middle click** |
| **A** | Playing | Talk, pick up, open, climb onto, interact | **`E`** |
| **A** | Shield raised (ZL), just before a hit | **Parry** | **Right click** (hold, Sword mode) + **`E`** |
| **A** | Riding a horse | Spur (speed up) | **`E`** |
| **A** | Menus | Select / equip / confirm | **`E`** |
| **B** | Playing | **Sprint** (hold), cancel | **`Left Shift`** |
| **B** | Aiming the bow | Put the bow away without shooting | Let go of **right click** (Bow mode) |
| **B** | Menus | Back / close | **`Left Shift`** |
| **X** | Playing | **Jump** | **`Space`** |
| **X** | In the air | Open / close the **paraglider** | **`Space`** |
| **X** | Locked on (ZL) + direction | **Dodge**: backflip (back) or side hop (left / right) | **Right click** (hold, Sword mode) + **`Space`** + `S` / `A` / `D` |
| **X** | Inventory | **Drop** the selected item | **`Space`** |
| **L** | Playing | Use the current **rune** | **Middle click** |
| **L** | Menus | Previous **page** (Adventure Log / Inventory / System) | **Left click** |
| **R** | Playing | **Throw** your weapon (hold, then let go) | **`R`** |
| **R** | Menus | Next **page** | **Right click** |
| **ZL** | Playing | **Lock on** and **raise shield** / center the camera | **Right click** hold (Sword mode) or **`Q`** |
| **ZR** | Playing | **Draw the bow and aim** | **Right click** hold (Bow mode) |
| **ZR** (let go) | Aiming | **Shoot** | Let go of **left click** while aiming (hold left to keep the arrow drawn) |
| **+** | Anywhere | Open / close the **inventory** | **`F`** |
| **−** | Anywhere | Open / close the **map** | **`Tab`** |
| **Left stick** | Playing / menus | Move Link / move between slots | **`W` `A` `S` `D`** |
| **Left stick click** | Playing | **Crouch** / sneak | **`V`** |
| **Right stick** | Playing | Turn the **camera** | **Move the mouse** |
| **Right stick** | Inventory | Turn Link around / switch category | **Move the mouse** / **scroll wheel** |
| **Right stick click** | Playing | **Sheikah Scope** (binoculars) | **`Z`** |
| **D-pad Right** | Playing | **Weapon** quick-select (bow while aiming) | Hold **`1`** + scroll |
| **D-pad Left** | Playing | **Shield** quick-select (arrow type while aiming) | Hold **`2`** + scroll |
| **D-pad Up** | Playing | **Rune** quick-select | Hold **`3`** + scroll |
| **D-pad Up** / **Down** | Magnesis (holding something) | **Push** away / **pull** closer | **Scroll up** / **scroll down** (or `3` / `4`) |
| **Right stick** up / down | Map | Zoom in / out | **Scroll up / down**, or move the mouse up / down |
| **D-pad Up** / **Down** | Scope | Zoom in / out | **`PgUp`** / **`PgDn`** or **scroll up / down** |
| **D-pad Down** | Playing | **Whistle** (call your horse) | **`4`** |

### Backup keys: every button, on every screen

The mouse buttons change job with the mode (Sword, Bow, menu), and the script can't see which screen you are on. If a prompt's button doesn't react, press its **backup key**: Cemu reads these straight from the profile, so they always work.

| GamePad button | Backup key |
| :--- | :--- |
| **Y** | **`L`** |
| **L** | **`J`** |
| **ZR** | **`K`** |
| **R** | **`R`** |
| **ZL** | **`Q`** |
| **−** | **`M`** (or `Tab`) |
| **D-pad** Up / Down / Left / Right | **arrow keys** |
| **Left stick click** / **Right stick click** | **`C`** / **`Y`** |

Careful: keyboard letters are not GamePad letters. The **Y button** is `L`; the **`Y` key** is the right stick click (Scope).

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
* **...switch item category in a shop?** Press **`T`** (previous) / **`G`** (next), or the mouse **thumb buttons**: **Mouse 4** (back) = previous, **Mouse 5** (forward) = next. Shops open by talking (`E`), so the scroll wheel there still moves between slots.

---

## Setup (5 minutes)

### 1. Install AutoHotkey v2
Download and install **AutoHotkey v2** from [autohotkey.com](https://www.autohotkey.com/download/). It must be **v2.0 or newer**, not v1.1.

### 2. Add the controller profile to Cemu
1. Open Cemu's **`controllerProfiles`** folder:
   * Normal install: paste `%APPDATA%\Cemu\controllerProfiles` into the File Explorer address bar and press Enter.
   * Portable install: the `portable\controllerProfiles` folder next to `Cemu.exe`.
2. Copy **`BotW_QWERTY_MouseKeyboard_DSU.xml`** (recommended) and **`BotW_QWERTY_MouseKeyboard.xml`** into that folder.
3. In Cemu, open **Options > Input settings**.
4. Under **Controller 1**, set **Emulated controller** to `Wii U GamePad`.
5. In the **Profile** dropdown at the top, pick **`BotW_QWERTY_MouseKeyboard_DSU`** and click **Load**. The controller list now shows **Keyboard** and **DSUController (Controller 1)**.
6. Close the Input settings window. Cemu remembers this, so you only do it once.

**Which profile?**
* **`_DSU` (smooth analog camera):** the keyboard does every button, and the script gives Cemu a real **analog** right stick through Cemu's built-in DSU controller type (over `127.0.0.1` on your own PC; no driver, nothing to install). Small mouse moves turn the camera slowly and smoothly, like a gently pushed stick.
* **Plain (keyboard camera):** the right stick is the `U` `I` `O` `P` keys, full tilt or nothing, so small turns are a little steppy. Use it if another program (DS4Windows, BetterJoy...) already uses port 26760; the script tells you when that happens.
* The script picks the right camera by itself: analog while Cemu asks it for DSU data, keys otherwise.

### 3. Start the game and the script
1. Start **Breath of the Wild** in Cemu.
2. Double-click **`MouseToKey_Cemu_QWERTY.ahk`**. A green **H** icon appears in the Windows tray (bottom right, near the clock).
3. Click into the game window. The mouse pointer disappears (it stays inside the game window, but is never pulled back to the middle) and the mouse now turns the camera.

You can start the script before or after Cemu. It only does something while the game window is in front, and leaves Cemu's settings windows alone.

### 4. Tune the camera
The mouse works like in a PC shooter: **the same mouse distance always turns the same angle**, no matter how fast you move it. Set it up once:

1. **Game speed:** press **`F`**, right click until you reach **System**, open **Options** and set **Camera Sensitivity** to **Very Fast**. Close the menu.
2. **Calibrate (`F2`):** stand somewhere open and note what is in the middle of the screen (a tree, a tower). Press **`F2`**: the camera starts turning right by itself. Press **`F2`** again the moment that same spot is back in the middle after **one full turn**. The script now knows how fast the game turns (saved in `settings.ini`). Do it again if you change the in-game Camera Sensitivity.
3. **Your sensitivity (`-` / `=`):** move the mouse and press **`=`** if it turns too little, **`-`** if it turns too much. Each press is about 10%. The top-left shows how many mouse counts (DPI units) make a full 360° turn. Default 2400; at 10250 DPI that is about 6 mm of mouse movement, so high-DPI mice will want a bigger number (for example 8000 = about 2 cm).
4. **Stop time (`[` / `]`):** if the camera keeps turning after your hand stops, press **`[`** (it stops sooner). If a swipe doesn't turn far enough, press **`]`**. Each press is 0.05 s; the top-left shows the value.

**How it works:** (keyboard camera) the script reads your mouse directly (Windows Raw Input), so every count of your DPI is used, and Windows pointer speed and the window edge make no difference. Cemu's keyboard right stick is either pushed all the way or not at all, and a fully pushed stick turns at the game's top speed. So each mouse movement becomes how long the stick is held, exactly like pushing a GamePad stick and holding it: one movement turns the camera smoothly, no need to repeat it. A clear move the other way drops what is left, so changing direction is instant. Each push lasts at least one game frame and is held until its turn is done, so slow, steady mouse movements turn the camera in steady pushes instead of the stick flicking on and off. (Tinkerers: `MinPulseMs` in `settings.ini`, default 20 for 60 FPS with FPS++; use 34 if the game runs at 30 FPS.)

**With the `_DSU` profile (analog):** the stick is tilted only as much as the movement needs: a slow mouse gives a small tilt and a slow, smooth turn; a fast mouse a big one. The total turn still matches the mouse distance. Two `settings.ini` values (under `[Camera]`) fine-tune it:
* `SmoothMs` (default 33): how much a movement is spread out. Higher = smoother, slightly more delay.
* `StickMin` (default 0.1): the smallest tilt the game reacts to. If the tiniest mouse moves do nothing, raise it (0.15, 0.2); if tiny moves turn too much, lower it (0.05).

**What it can't do:** the camera can never turn faster than the game's top speed, so a fast swipe queues up turning the camera still has to do. The **stop time** (step 4) limits that queue: the camera stops at most that long after your hand stops (default 0.2 s). Shorter = stops right away but big swipes turn less; longer = big swipes turn further but the camera keeps going a bit. Cemu's right-stick **Range** slider can't raise the top speed: Cemu caps a keyboard stick at 100% and ignores Range for keys. The same cap sets how fast you move an object with **Magnesis** (the "Move (R)" prompt): the script already pushes the stick fully, so that speed is the game's own.

**Small moves turn too little?** The game eases the camera in at the start of each move. Open `settings.ini` and add `StartBoostMs=30` under `[Camera]` (try 20 to 60), then restart the script.

### Closing the script
Right-click the green **H** in the tray and choose **Exit**. Don't end it from Task Manager: that can leave your mouse pointer invisible (see Troubleshooting).

---

## Playing with a PlayStation (DualShock-style) controller instead

**`BotW_PS4_Controller.xml`** is a Cemu profile for a **PS4 / DualShock-style controller**. It is not an Xbox layout: the actions are placed for PlayStation habits (Cross jumps, Circle goes back). It doesn't use the script at all.

![BotW actions on the Wii U GamePad, the same spots on Xbox and PS4 controllers, and where the BotW_PS4_Controller profile puts them](button-guide.svg)

Each color is one action. The first three pads show where the game's actions sit on each controller type (same positions, different letters); the last shows where this profile moves them.

| PS4 button | What it does in BotW (Wii U button) |
| :--- | :--- |
| **Triangle** | Accept, talk, pick up (A) |
| **Circle** | Back, sprint (B) |
| **Cross** | Jump, paraglider (X) |
| **Square** | Attack (Y) |
| **L1** / **R1** | Use rune (L) / throw weapon (R) |
| **L2** / **R2** | Lock on, shield (ZL) / draw bow (ZR) |
| **Options** / **Share** | Inventory, pause, skip cutscene (+) / map (−) |
| **L3** / **R3** | Crouch / Sheikah Scope |
| **D-pad** | Quick-select and whistle, as on the Wii U |

**Which controllers it works with:** PS4-style pads that Windows sees as an Xbox controller (most licensed PC-compatible pads, for example Nacon's wired PS4 controllers). An **original Sony DualShock 4** isn't seen that way on its own: run it through **DS4Windows** or **Steam Input** in Xbox controller mode first. Motion aiming (gyro) isn't available through this profile.

**Setup**
1. Copy **`BotW_PS4_Controller.xml`** into Cemu's `controllerProfiles` folder (same folder as in [Setup step 2](#2-add-the-controller-profile-to-cemu)).
2. In Cemu, open **Options > Input settings**, pick **`BotW_PS4_Controller`** in the **Profile** dropdown, click **Load**, and close the window. Do this from Cemu's game list, before starting the game.
3. Close the mouse and keyboard script (tray icon > **Exit**); it isn't needed with a controller.

**When to plug the controller in**
* **Start the game with the controller unplugged, and plug it in once you're in the game.** On some PCs Cemu freezes at "loading..." when a controller is connected while the game boots: it waits forever on Windows' controller list (seen with Microsoft GameInput and AMD controller emulation installed). Once the game runs, Cemu picks the controller up as soon as you plug it in.
* If your PC doesn't have that freeze, you can leave the controller plugged in.

**Back to mouse and keyboard:** load **`BotW_QWERTY_MouseKeyboard_DSU`** the same way and start the script again.

---

## Troubleshooting

* **Right click does the wrong thing (lock-on instead of aiming, or the other way).**
  You are in the other mode. Press `X` once.
* **Left / right click switch pages during play, the scroll wheel does the wrong thing, or clicks attack inside a menu.**
  The script can't see the screen: it guesses that a menu is open from the keys that open and close menus (`F`, `Tab`, `M`, `Left Shift`). To see its guess, turn on the label: add `ModeLabel=1` under `[Display]` in `settings.ini` and restart the script. A small **MENU** (inventory) or **MAP** label then shows in the top-left corner while the script thinks a menu is open. If it is missing in a menu, press `F` / `Tab`; if it shows during play (or the mouse buttons act like a menu), press `Left Shift` once. It gets out of step when, for example, `F` skips a cutscene or `Left Shift` only closes a pop-up inside the inventory.
* **The mouse turns the camera but I can't click Cemu's menu bar.**
  Press `F1` to free the mouse, and `F1` again to go back to playing.
* **My mouse pointer is invisible or flickers in Windows after playing.**
  The script was ended from Task Manager or crashed while the pointer was hidden. Start the script again (it fixes the pointer when it starts) and close it from the tray icon. Or open **Settings > Accessibility > Mouse pointer and touch**, change the pointer style and change it back.
* **The camera doesn't move with the `_DSU` profile.**
  Check the script is running (green **H** in the tray). If you restarted the script while Cemu was open, it reconnects to Cemu by itself within a second. If the camera still doesn't move, reload the profile once in **Options > Input settings**.
* **Nothing happens when I press keys or move the mouse.**
  Check the green **H** is in the tray (the script is running), and that you loaded the **`BotW_QWERTY_MouseKeyboard`** profile in Cemu (Setup step 2).
* **Holding `1`, `2` or `3` shows an empty list.**
  You don't have items of that type yet (shields, runes), or for bows and arrows, you are in Sword mode: press `X`.

---

## Files

* **`MouseToKey_Cemu_QWERTY.ahk`**: the AutoHotkey v2 script (mouse camera, Sword / Bow modes, menu controls, scroll-wheel quick-select, `F1` mouse toggle, pointer hiding).
* **`BotW_QWERTY_MouseKeyboard_DSU.xml`**: the Cemu controller profile with the smooth analog camera (keyboard + DSU right stick).
* **`BotW_QWERTY_MouseKeyboard.xml`**: the keyboard-only Cemu controller profile (camera on `U` `I` `O` `P`).
* **`BotW_PS4_Controller.xml`**: Cemu profile for a PS4 / DualShock-style controller (see [Playing with a PlayStation controller](#playing-with-a-playstation-dualshock-style-controller-instead)).
* **`button-guide.svg`**: the button picture used in this guide.
* **`README.md`**: this guide.
* **`settings.ini`** (created when you press `F2`, `-`, `=`, `[` or `]`): your saved camera calibration, sensitivity and stop time.

<details>
<summary><b>For tinkerers: how the script works</b></summary>

* Cemu sees a Wii U GamePad driven by keys. The profile maps those keys; the script turns the mouse into right-stick key presses and handles the mouse buttons.
* Behind the scenes the mouse buttons send **`K`** (ZR, bow), **`J`** (L, rune / previous page), **`Q`** (ZL, lock-on), **`L`** (Y, attack) and **`R`** (next page). You never press these yourself. None of them are keys the script also reads, so they can't trigger each other.
* **Hook-free:** keys and buttons are read by polling about 60 times a second, and mouse movement and the scroll wheel through Windows Raw Input while the game is in front (the wheel only counts while you hold `1`/`2`/`3` or a menu is open). No global keyboard or mouse hooks, which crashed Cemu in older scripts.
* The script never holds `Ctrl` or `Alt`. Holding `Ctrl` while `Q` repeated used to send Cemu **Ctrl+Q (Quit)**.
* **Gentle on Cemu:** every key goes through one place that sends only when a key actually changes (one event, never repeats), one state per game key (so `3` and `PgUp`, or `4` and `PgDn`, can't fight over D-pad Up / Down), your held `Shift` is never lifted and re-pressed around other keys, a key you are already holding yourself (like `Q` while right clicking) is never pressed twice or let go by the script, the script's own Shift (putting the bow away) never counts as closing a menu, the pointer is never moved, and every held key is let go when you leave the game window or close the script.
* Only the standard arrow pointer is hidden, and it is restored from your cursor file when you leave the game or close the script.
* Camera settings in `settings.ini`: `Turn360Ms` (set by `F2`), `MousePx360` (set by `-` / `=`), `StopMs` (set by `[` / `]`) and `StartBoostMs`. Settings at the top of the script: `wheelTapMs` / `wheelGapMs` (scroll step timing in lists), `wheelDpadMs` (how long each notch holds D-pad Up / Down while playing, default 0.15 s), `logEnabled` (writes `input-log.txt` for troubleshooting).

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
