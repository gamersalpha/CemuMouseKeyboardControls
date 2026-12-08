#Requires AutoHotkey v2.0
#SingleInstance Force
SetTitleMatchMode 2  ; window titles match if they contain the text

; ============================================================================
; Mouse & Keyboard Control Script for Zelda: Breath of the Wild (Cemu)
; ============================================================================
; Hook-free: reads keys and buttons by polling (GetAsyncKeyState) and the mouse
; and scroll wheel through Raw Input, so no global keyboard/mouse hooks touch Cemu.
; Only acts while Cemu's game window is in front (title contains "FPS:").
; Sends a key only when it changes, never holds Ctrl/Alt (Ctrl+Q quits Cemu).
; Hides the arrow and the two busy pointers in game and restores them from their
; cursor files; never reloads all system cursors.
; Analog camera: with BotW_QWERTY_MouseKeyboard_DSU.xml the script is also a small
; DSU controller on 127.0.0.1:26760 (one 100-byte packet per tick); with the plain
; BotW_QWERTY_MouseKeyboard.xml the camera uses the U / I / O / P keys instead.
;
; CONTROLS:
; - F1 Key        : Lock / Unlock mouse cursor (Toggle for Cemu menus)
; - Mouse Move    : Camera (right stick), same mouse distance = same turn
; - - / = Keys    : Lower / raise mouse sensitivity (counts per 360° turn, saved in settings.ini)
; - [ / ] Keys    : Camera stops sooner / later after the mouse stops
; - F2 Key        : Calibrate: measure how long the game takes for a 360° turn
; - X Key         : Switch Melee mode / Bow mode (no on-screen indicator)
;   Melee mode:
;   - Left Click  : Attack, hold to charge a spin attack (Y button -> L)
;   - Right Click : Hold to Lock-On / Raise Shield (ZL button -> Q)
;   Bow mode:
;   - Right Click : Hold to Draw & Aim (ZR button -> K); let go without shooting = lower the bow (B)
;   - Left Click  : While aiming, hold to keep the arrow drawn, release to shoot. Not aiming = attack
;   - 1 / 2       : Hold to aim and open the Bow (1) / Arrow (2) list
;   In menus (inventory: F; map: Tab or M; closed with the same key or Shift):
;   - Left / Right Click : Previous / next page (L -> J, R -> R)
;   - Middle Click       : Sort items (Y -> L)
; - Middle Click  : Use Sheikah Slate Rune (L button -> J)
; - Scroll Wheel  : Playing: D-pad Up / Down (Magnesis push / pull, Scope zoom).
;                   Holding 1 / 2 / 3: step through the quick-select list.
;                   Inventory: category (right stick left / right). Map: zoom (right stick up / down)
; - T / G, Mouse 4 / 5 : Previous / next category anywhere (shops, inventory, Compendium)
; - Q Key         : Hold to Lock-On / Raise Shield (ZL button -> Q, direct in Cemu profile)
; - WASD          : Move Link (Left Stick)
; - Space         : Jump / Paraglider (X button -> Space)
; - Left Shift    : Sprint / Cancel / Back (B button -> LShift)
; - E Key         : Interact / Pick Up / Confirm (A button -> E)
; - R Key         : Throw Weapon (R button -> R)
; - F Key         : Open Inventory / System Menu (+ button -> F)
; - Tab / M Key   : Open / Close Sheikah Slate Map (- button -> M)
; - V Key         : Crouch / Sneak (Left Stick Click -> C)
; - Z Key         : Sheikah Scope / Binoculars (Right Stick Click -> Y)
; - 1 / 2 / 3 / 4 : Quick-Select Weapons (1), Shields/Arrows (2), Runes (3), Whistle (4)
; - PgUp / PgDn   : Zoom In / Out in the Scope (D-Pad Up / Down)
; ============================================================================

SendMode "Input"
SetKeyDelay -1, -1
SetMouseDelay -1
InstallKeybdHook false
InstallMouseHook false
DllCall("SetThreadDpiAwarenessContext", "Ptr", -3, "Ptr")

; === CAMERA ===
; All saved in settings.ini next to the script.
; turn360Ms       : how long the game needs for a full 360° turn with the stick fully tilted (F2 measures it)
; mousePx360      : mouse counts (DPI units) for a full 360° turn (- / = change it in game). 10250 DPI = ~4000 counts per cm
; camStopMs       : most turning queued: the camera stops this long after your hand stops ([ / ] change it)
; camMinPulseMs   : shortest stick push (about one game frame at 60 FPS with FPS++; use 34 at 30 FPS), stops the stick chattering
; camStartBoostMs : extra tilt at the start of each move, if small moves turn too little (game eases the camera in)
global settingsFile := A_ScriptDir "\settings.ini"
global turn360Ms := 2000, mousePx360 := 2400, camStartBoostMs := 0
try turn360Ms := Integer(IniRead(settingsFile, "Camera", "Turn360Ms", 2000))
try mousePx360 := Integer(IniRead(settingsFile, "Camera", "MousePx360", 2400))
try camStartBoostMs := Integer(IniRead(settingsFile, "Camera", "StartBoostMs", 0))
global camStopMs := 200
try camStopMs := Integer(IniRead(settingsFile, "Camera", "StopMs", 200))
global camBudgetX := 0.0, camBudgetY := 0.0, camLastTick := 0, camGraceX := 0, camGraceY := 0
global calibStart := 0
global camMinPulseMs := 20
try camMinPulseMs := Integer(IniRead(settingsFile, "Camera", "MinPulseMs", 20))
global prevMinusKey := false, prevPlusKey := false, prevF2Key := false, prevLBrKey := false, prevRBrKey := false
global prevX1Button := false, prevX2Button := false, prevMMap := false
global thumbQueue := 0                ; Mouse 4 / 5 category steps (separate from the wheel)
global gameHwnd := 0, labelGui := 0, labelText := 0, labelShown := ""
; MENU / MAP label (shows when the script thinks a menu is open). Off by default;
; turn on with ModeLabel=1 under [Display] in settings.ini.
global showModeLabel := false
try showModeLabel := IniRead(settingsFile, "Display", "ModeLabel", 0) = "1"
; Pointers hidden in game: [system cursor id, name in HKCU\Control Panel\Cursors, Windows default file]
global hiddenCursors := [[32512, "Arrow", "aero_arrow.cur"], [32650, "AppStarting", "aero_working.ani"], [32514, "Wait", "aero_busy.ani"]]
; Analog camera through Cemu's DSU controller (see "ANALOG RIGHT STICK" below)
; camSmoothMs : how smoothly a mouse movement is spread out (higher = smoother, a little more delay)
; stickMin    : smallest stick tilt the game reacts to; raise it (0.15, 0.2) if the tiniest moves do nothing
global dsuPort := 26760, dsuCemuDeadzone := 0.01   ; must match <rotation><deadzone> in the _DSU profile
global camSmoothMs := 33, stickMin := 0.1
try camSmoothMs := Integer(IniRead(settingsFile, "Camera", "SmoothMs", 33))
try stickMin := Float(IniRead(settingsFile, "Camera", "StickMin", 0.1))
global dsuOk := false, dsuSock := 0, dsuServerId := 0, dsuRecv := 0, dsuFrom := 0, dsuClient := 0
global dsuLastReq := 0, dsuSubAt := 0, dsuPacketNo := 0, dsuActive := false, dsuProbeUntil := 0, dsuSavedPort := 0
global camAnalogX := 0.0, camAnalogY := 0.0, camSentX := 0.0, camSentY := 0.0

; Global state
global keys := Map("Up", false, "Down", false, "Left", false, "Right", false)
global isPaused := false
global isLocked := false
global cursorHidden := false

; Polling states
global prevF1Key := false
global prevLButton := false
global prevRButton := false
global prevMButton := false

; Camera directions (Right Stick in Cemu)
global keyRight := "p"
global keyLeft := "o"
global keyUp := "u"
global keyDown := "i"

; Action mappings (Matches BotW_QWERTY_MouseKeyboard.xml)
global mouseLeftKey := "l"      ; Y button (Melee Attack)
global mouseRightKey := "k"     ; ZR button (Draw/Aim Bow -> release to shoot); K, not 2: the script polls 1-4
global mouseMiddleKey := "j"    ; L button (Use Rune)
global shieldKey := "q"         ; ZL button (Raise Shield / Target Lock-On)
global crouchKey := "c"         ; Left Stick Click (Crouch / Sneak)
global scopeKey := "y"          ; Right Stick Click (Sheikah Scope / Binoculars)
global sheikahTabletKey := "m"  ; Minus (-) button (Sheikah Slate Map)
global tabRightKey := "r"       ; R button (next tab in menus)
global cancelKey := "LShift"    ; B button (lowers the bow without shooting)

; === Bow / melee / menu modes ===
global bowMode := false         ; X toggles: false = melee (right click lock-on), true = bow (right click aim)
global menuOpenedBy := ""       ; "F" or "Tab" while a game menu is open, else ""
global aimHeld := false         ; ZR is held (bow drawn)
global arrowHeld := false       ; left click is holding the arrow, release shoots
global rearmAt := 0             ; time to nock the next arrow after a shot
global autoAim := false         ; bow mode: 1 / 2 are holding aim to open bow / arrow lists
global autoAimReadyAt := 0
global leftOwner := ""          ; what the current left press is for: melee / bow / menu
global held := Map()            ; game keys currently held down by the mouse buttons
global prevXKey := false, prevFKey := false, prevTabMenu := false, prevShiftKey := false

; === Scroll wheel in quick-select (Raw Input, no hooks) ===
global wheelTapMs := 60         ; how long each wheel notch tilts the right stick
global wheelGapMs := 50         ; pause between notches
global wheelQueue := 0          ; pending notches (+ = next item, - = previous)
global wheelTapDir := "", wheelTapUntil := 0, wheelNextAt := 0, rawMouseOn := false, rawWheelWanted := false
global wheelDpadMs := 150        ; while playing, how long each wheel notch holds D-pad Up / Down
global dpadWheelNotches := 0, dpadWheelUntil := 0, dpadWheelDir := ""
global wheelGuardUntil := 0, prevWheelWanted := false   ; ignore the wheel briefly after leaving a list, so a late notch never whistles
global rawDX := 0, rawDY := 0, rawHdr := 8 + 2 * A_PtrSize, rawBuf := Buffer(64, 0)

; === Diagnostics ===
global logEnabled := false        ; true = write input-log.txt next to the script (for troubleshooting)
global debugLogFile := A_ScriptDir "\input-log.txt"

; D-Pad mappings
global dpadUpKey := "Up"
global dpadDownKey := "Down"
global dpadLeftKey := "Left"
global dpadRightKey := "Right"

; Axis inversion (0 = normal, 1 = inverted)
global invertedX := 0
global invertedY := 0
global pmX := invertedX ? -1 : 1
global pmY := invertedY ? -1 : 1

OnExit(UnlockOnExit)          ; on exit or reload: let go of every key Cemu sees as held, restore the cursor
OnMessage(0x00FF, OnRawInput)
try FileDelete(debugLogFile)
DebugLog("script started")  ; WM_INPUT: scroll wheel while 1 / 2 / 3 is held

; Repair an invisible arrow left by a previous crash / Task Manager kill
RestoreArrowOnly()

DsuInit()
DllCall("winmm\timeBeginPeriod", "UInt", 1)   ; 1 ms timer while the script runs: steady ~60 ticks a second

; Safe 10 ms polling loop (~65 ticks a second with the 1 ms Windows timer)
SetTimer(MainLoop, 10)

; Every tick: read Cemu's DSU requests, run the controls, send the analog stick
MainLoop()
{
    global dsuActive, camSentX, camSentY
    DsuPoll()
    active := DsuIsActive()
    if (active != dsuActive)            ; switching keyboard <-> analog camera: let go of the old way first
    {
        for dir in ["Right", "Left", "Up", "Down"]
            Release(dir, getKeyForDirection(dir))
        dsuActive := active
        camSentX := 0.0, camSentY := 0.0
    }
    GameTick()
    UpdateModeLabel()
    DsuSendData()
}

GameTick()
{
    global gameHwnd
    global isPaused, isLocked, cursorHidden, prevF1Key
    global prevMinusKey, prevPlusKey, prevF2Key, calibStart, rawWheelWanted, prevLBrKey, prevRBrKey, dpadWheelNotches, dpadWheelUntil, dpadWheelDir, wheelDpadMs, wheelGuardUntil, prevWheelWanted
    global prevLButton, prevRButton, prevMButton
    global mouseLeftKey, mouseRightKey, mouseMiddleKey, shieldKey, crouchKey, scopeKey, sheikahTabletKey
    global dpadUpKey, dpadDownKey, dpadLeftKey, dpadRightKey, tabRightKey
    global bowMode, menuOpenedBy, aimHeld, arrowHeld, rearmAt, autoAim, autoAimReadyAt, leftOwner
    global prevXKey, prevFKey, prevTabMenu, prevShiftKey, wheelQueue, prevX1Button, prevX2Button, prevMMap, thumbQueue

    ; Only act on Cemu's game window (its title shows "FPS:" while a game runs).
    ; Cemu's dialogs (Input settings, Graphic packs, game list) are ignored so
    ; the script never locks the cursor or sends keys into them.
    hwnd := 0
    try {
        hwnd := WinActive("ahk_exe Cemu.exe")
        if (hwnd && !InStr(WinGetTitle("ahk_id " hwnd), "FPS:"))
            hwnd := 0
    }
    gameHwnd := 0
    if (!hwnd)
    {
        ReleaseAll()                ; sends nothing unless a key is still held
        ReleaseLockAndCursor()
        return
    }
    gameHwnd := hwnd                ; for the MENU / MAP label

    ; === Toggle Lock / Unlock with F1 ===
    curF1Key := (DllCall("GetAsyncKeyState", "Int", 0x70, "Short") & 0x8000) != 0
    if (curF1Key && !prevF1Key)
    {
        isPaused := !isPaused
        if (isPaused)
        {
            ReleaseAll()
            ReleaseLockAndCursor()
        }
        else
        {
            GetClientCenter(hwnd, &centerX, &centerY)
            DllCall("SetCursorPos", "Int", centerX, "Int", centerY)
        }
    }
    prevF1Key := curF1Key

    if (isPaused)
    {
        ReleaseLockAndCursor()
        return
    }

    ; Get true client area center (works identically in Windowed and Fullscreen)
    GetClientCenter(hwnd, &centerX, &centerY, &halfW, &halfH)

    ; Keep the (hidden) pointer inside the game window so clicks can't land on
    ; another window. It moves freely inside the window: the camera reads the
    ; mouse itself (Raw Input), so where the pointer is doesn't matter.
    RECT := Buffer(16, 0)
    NumPut("Int", centerX - halfW + 2, RECT, 0)
    NumPut("Int", centerY - halfH + 2, RECT, 4)
    NumPut("Int", centerX + halfW - 2, RECT, 8)
    NumPut("Int", centerY + halfH - 2, RECT, 12)
    ; (Only re-applied when it changed, e.g. after the window moved.)
    CUR := Buffer(16, 0)
    DllCall("GetClipCursor", "Ptr", CUR)
    loop 4
        if (NumGet(CUR, (A_Index - 1) * 4, "Int") != NumGet(RECT, (A_Index - 1) * 4, "Int"))
        {
            DllCall("ClipCursor", "Ptr", RECT)
            break
        }
    isLocked := true

    ; Hide cursor via single-cursor SetSystemCursor on OCR_NORMAL only (no broadcast)
    if (!cursorHidden)
    {
        HideArrowOnly()
        cursorHidden := true
    }

    ; === Mode keys ===
    ; X toggles bow mode / melee mode (a short sound tells you which)
    curXKey := IsKeyDown(0x58)
    if (curXKey && !prevXKey)
    {
        ReleaseMouseActions()
        bowMode := !bowMode
        DebugLog("X -> " (bowMode ? "bow" : "melee") " mode")
    }
    prevXKey := curXKey

    ; Menu mode: F (+) or Tab (-) opens a menu; the same key again, or Shift (B), closes it
    curFKey := IsKeyDown(0x46)
    curTabMenu := IsKeyDown(0x09)
    curMMap := IsKeyDown(0x4D)          ; M is the - button too (read by Cemu directly)
    scriptM := held.Has(sheikahTabletKey) && held[sheikahTabletKey] != "user"   ; the M the script sends for Tab
    curShiftKey := IsKeyDown(0xA0)
    if (curFKey && !prevFKey)
        ToggleMenu("F")
    if (curMMap && !prevMMap && !scriptM)
        ToggleMenu("Tab")
    if (curTabMenu && !prevTabMenu)
        ToggleMenu("Tab")
    ; Shift closes a menu - but not the Shift the script itself sends to put the bow away
    scriptShift := held.Has(cancelKey) && held[cancelKey] != "user"
    if (curShiftKey && !prevShiftKey && menuOpenedBy != "" && !scriptShift)
    {
        ReleaseMouseActions()       ; let go of page / sort buttons held in the menu
        menuOpenedBy := ""
        DebugLog("menu closed (Shift)")
    }
    prevFKey := curFKey, prevTabMenu := curTabMenu, prevShiftKey := curShiftKey, prevMMap := curMMap

    ; === Quick-select (1 / 2 / 3) helpers ===
    cur1 := IsKeyDown(0x31), cur2 := IsKeyDown(0x32), cur3 := IsKeyDown(0x33)
    ; Inventory (F): the wheel nudges the right stick left / right = category.
    ; Map (Tab): it nudges the right stick up / down = zoom (see WheelStep).
    wheelWanted := cur1 || cur2 || cur3 || menuOpenedBy != ""
    rawWheelWanted := wheelWanted              ; quick-select / menus: wheel steps the list; else it is the D-pad
    if (prevWheelWanted && !wheelWanted)
        wheelGuardUntil := A_TickCount + 200
    prevWheelWanted := wheelWanted

    ; Scroll wheel while playing = D-pad Up / Down (Magnesis push / pull, zoom).
    ; Each notch holds the button for wheelDpadMs; more notches the same way add on.
    now := A_TickCount
    if (wheelWanted)
        dpadWheelNotches := 0, dpadWheelUntil := 0
    else if (dpadWheelNotches)
    {
        n := dpadWheelNotches, dpadWheelNotches -= n
        dir := (n > 0) ? "up" : "down"
        base := (dir = dpadWheelDir && dpadWheelUntil > now) ? dpadWheelUntil : now
        dpadWheelDir := dir
        dpadWheelUntil := Min(base + Abs(n) * wheelDpadMs, now + 1000)
    }
    wheelDpadUp := dpadWheelDir = "up" && now < dpadWheelUntil
    wheelDpadDown := dpadWheelDir = "down" && now < dpadWheelUntil
    SetRawMouse(true)
    if !wheelWanted
        wheelQueue := 0

    ; Mouse 4 / Mouse 5 (thumb buttons) or T / G = previous / next category: one short
    ; right-stick tap each, anywhere (shops, inventory, map). Same taps as the
    ; scroll wheel in menus, so it works with the analog and the keyboard camera.
    ; (T / G do the same for mice without thumb buttons)
    curX1 := IsKeyDown(0x05) || IsKeyDown(0x54), curX2 := IsKeyDown(0x06) || IsKeyDown(0x47)
    if (curX1 && !prevX1Button)
        thumbQueue := Max(-5, thumbQueue - 1)
    if (curX2 && !prevX2Button)
        thumbQueue := Min(5, thumbQueue + 1)
    prevX1Button := curX1, prevX2Button := curX2

    ; Bow mode: holding 1 (bows) or 2 (arrows) aims for you, because BotW only
    ; lists bows/arrows while aiming. The D-Pad press waits until the aim is in.
    wantAutoAim := bowMode && (cur1 || cur2) && menuOpenedBy = ""
    if (wantAutoAim && !autoAim)
    {
        autoAim := true
        if (!aimHeld)
        {
            StartAim()
            autoAimReadyAt := A_TickCount + 120
        }
    }
    else if (!wantAutoAim && autoAim)
    {
        autoAim := false
        if (aimHeld && !IsKeyDown(0x02))
            CancelDraw()
    }
    dpadReady := !(autoAim && A_TickCount < autoAimReadyAt)

    ; === Camera: - / = sensitivity, F2 calibration ===
    curMinus := IsKeyDown(0xBD), curPlus := IsKeyDown(0xBB), curF2 := IsKeyDown(0x71)
    curLBr := IsKeyDown(0xDB), curRBr := IsKeyDown(0xDD)
    if (curMinus && !prevMinusKey)
        ChangeSensitivity(false)
    if (curPlus && !prevPlusKey)
        ChangeSensitivity(true)
    if (curF2 && !prevF2Key)
        ToggleCalibration()
    if (curLBr && !prevLBrKey)
        ChangeStopTime(false)
    if (curRBr && !prevRBrKey)
        ChangeStopTime(true)
    prevMinusKey := curMinus, prevPlusKey := curPlus, prevF2Key := curF2, prevLBrKey := curLBr, prevRBrKey := curRBr

    ; === Camera Movement (a scroll-wheel step or calibration owns the right stick) ===
    if (calibStart)                 ; (wheel notches during calibration are dropped)
    {
        wheelQueue := 0, thumbQueue := 0
        UpdateCamera(centerX, centerY, false)
    }
    else
        UpdateCamera(centerX, centerY, !WheelStep())

    ; === Mouse Buttons ===
    curLButton := IsKeyDown(0x01)
    curRButton := IsKeyDown(0x02)
    curMButton := IsKeyDown(0x04)
    if (curLButton != prevLButton || curRButton != prevRButton)
        DebugLog("mouse L=" curLButton " R=" curRButton " mode=" (bowMode ? "bow" : "melee") (menuOpenedBy != "" ? " menu" : ""))

    ; Decide what a left press is for when it starts, and keep it until release
    if (curLButton && !prevLButton)
        leftOwner := (menuOpenedBy != "") ? "menu" : (bowMode && (aimHeld || rearmAt)) ? "bow" : "melee"
    else if (!curLButton)
        leftOwner := ""

    if (menuOpenedBy != "")
    {
        ; Menu: left click = previous tab (L), right click = next tab (R), middle click = Sort (Y)
        Hold(mouseMiddleKey, curLButton && leftOwner = "menu")
        Hold(tabRightKey, curRButton)
        Hold(mouseLeftKey, curMButton)
    }
    else if (bowMode)
    {
        ; Bow mode: hold right click = aim (ZR), left click = shoot on release
        if (curRButton && !prevRButton && !aimHeld)
            StartAim()
        if (aimHeld && leftOwner = "bow" && curLButton && !prevLButton)
            arrowHeld := true                       ; hold left = keep the arrow drawn
        if (aimHeld && arrowHeld && !curLButton)
            Fire()                                  ; release left = shoot
        if (rearmAt && A_TickCount >= rearmAt)
        {
            rearmAt := 0
            if (curRButton || autoAim)
                StartAim()                          ; nock the next arrow
        }
        if (!curRButton && prevRButton && !autoAim)
        {
            if (aimHeld)
                CancelDraw()                        ; let go without shooting = lower the bow
            rearmAt := 0, arrowHeld := false
        }
        Hold(mouseLeftKey, curLButton && leftOwner = "melee")   ; left click without aiming = melee
        Hold(mouseMiddleKey, curMButton)
    }
    else
    {
        ; Melee mode: right click = lock-on / shield (ZL), left click = attack (hold to charge)
        Hold(shieldKey, curRButton)
        Hold(mouseLeftKey, curLButton && leftOwner = "melee")
        Hold(mouseMiddleKey, curMButton)
    }
    prevLButton := curLButton
    prevRButton := curRButton
    prevMButton := curMButton

    ; === Dedicated Single-Function Keyboard Keys ===
    ; All go through Hold(), which sends only when a key changes and keeps one
    ; state per game key: 3 and PgUp (both D-pad Up), or 4 and PgDn (both D-pad
    ; Down), can never release each other's press or send a double press.

    ; Q Key -> ZL is read by Cemu directly from the profile (not sent by the script:
    ; holding Ctrl here made Cemu see Ctrl+Q = Quit while Q auto-repeated)
    Hold(crouchKey, IsKeyDown(0x56))                            ; V   -> Crouch (Left Stick Click)
    Hold(scopeKey, IsKeyDown(0x5A))                             ; Z   -> Sheikah Scope (Right Stick Click)
    Hold(sheikahTabletKey, curTabMenu)                          ; Tab -> Map (-)
    Hold(dpadRightKey, cur1 && dpadReady)                       ; 1   -> weapons / bows
    Hold(dpadLeftKey, cur2 && dpadReady)                        ; 2   -> shields / arrows
    Hold(dpadUpKey, cur3 || IsKeyDown(0x21) || wheelDpadUp)                 ; 3 / PgUp / wheel up -> runes / zoom in / push
    Hold(dpadDownKey, IsKeyDown(0x34) || IsKeyDown(0x22) || wheelDpadDown)   ; 4 / PgDn / wheel down -> whistle / zoom out / pull
}


; ==== MENU / MAP LABEL ====
; The script can't see the screen: it guesses that a menu is open from the keys
; that open and close menus. This small label in the top-left corner of the game
; shows that guess, so you can tell when it is wrong (Left Shift clears it,
; F / Tab set it). Click-through, never takes focus, redrawn only on change.
UpdateModeLabel()
{
    global labelGui, labelText, labelShown, gameHwnd, menuOpenedBy, isPaused
    global showModeLabel
    want := (showModeLabel && gameHwnd && !isPaused && menuOpenedBy != "") ? (menuOpenedBy = "Tab" ? "MAP" : "MENU") : ""
    if (want = "")
    {
        if (labelShown != "")
            labelGui.Hide(), labelShown := ""
        return
    }
    if !IsObject(labelGui)
    {
        ; no caption, tool window, click-through (E0x20), never activated (E0x08000000)
        labelGui := Gui("+AlwaysOnTop -Caption +ToolWindow -DPIScale +E0x20 +E0x08000000")
        labelGui.BackColor := "1E1E1E"
        labelGui.MarginX := 10, labelGui.MarginY := 4
        labelGui.SetFont("s12 bold cFFFFFF", "Segoe UI")
        labelText := labelGui.AddText("w70 Center", "MENU")
    }
    GetClientCenter(gameHwnd, &cx, &cy, &hw, &hh)
    x := cx - hw + 12, y := cy - hh + 12
    key := want "|" x "|" y
    if (key = labelShown)
        return
    labelText.Value := want
    labelGui.Show("NA x" x " y" y " AutoSize")
    WinSetTransparent(200, labelGui)
    labelShown := key
}
GetClientCenter(hwnd, &centerX, &centerY, &halfW := 0, &halfH := 0)
{
    RECT := Buffer(16, 0)
    DllCall("GetClientRect", "Ptr", hwnd, "Ptr", RECT)
    PT := Buffer(8, 0)
    NumPut("Int", NumGet(RECT, 8, "Int") // 2, PT, 0)
    NumPut("Int", NumGet(RECT, 12, "Int") // 2, PT, 4)
    DllCall("ClientToScreen", "Ptr", hwnd, "Ptr", PT)
    centerX := NumGet(PT, 0, "Int")
    centerY := NumGet(PT, 4, "Int")
    halfW := NumGet(RECT, 8, "Int") // 2
    halfH := NumGet(RECT, 12, "Int") // 2
}

; The pointers hidden in game: the normal arrow plus Windows' two "busy" pointers
; (the arrow with the blue circle, and the plain blue circle), which Windows
; switches to while a program starts or works in the background.
; [system cursor id, name in HKCU\Control Panel\Cursors, Windows default file]

HideArrowOnly()
{
    global hiddenCursors
    AndMask := Buffer(128, 0xFF)
    XorMask := Buffer(128, 0x00)
    for c in hiddenCursors
    {
        hCursor := DllCall("CreateCursor", "Ptr", 0, "Int", 0, "Int", 0, "Int", 32, "Int", 32, "Ptr", AndMask, "Ptr", XorMask, "Ptr")
        if (hCursor)
            DllCall("SetSystemCursor", "Ptr", hCursor, "UInt", c[1])   ; one cursor at a time, no broadcast
    }
}

RestoreArrowOnly()
{
    ; Load each real pointer from its .cur/.ani file on disk. Loading the shared system
    ; cursor (LoadImage + LR_SHARED) would return the blank one we set, leaving it
    ; invisible system-wide. No SPI_SETCURSORS broadcast is used.
    global hiddenCursors
    ; Match the user's cursor size setting (LR_LOADFROMFILE = 0x10)
    size := 0
    try size := RegRead("HKCU\Control Panel\Cursors", "CursorBaseSize")
    if (!size)
        size := DllCall("GetSystemMetrics", "Int", 13) ; SM_CXCURSOR
    for c in hiddenCursors
    {
        path := ""
        try path := RegRead("HKCU\Control Panel\Cursors", c[2])
        path := Trim(StrReplace(path, "%SystemRoot%", A_WinDir))
        if (path = "" || !FileExist(path))
            path := A_WinDir "\Cursors\" c[3]
        h := DllCall("LoadImageW", "Ptr", 0, "Str", path, "UInt", 2, "Int", size, "Int", size, "UInt", 0x10, "Ptr")
        if (!h)
            h := DllCall("LoadImageW", "Ptr", 0, "Str", A_WinDir "\Cursors\" c[3], "UInt", 2, "Int", 0, "Int", 0, "UInt", 0x50, "Ptr")
        if (h)
            DllCall("SetSystemCursor", "Ptr", h, "UInt", c[1])           ; takes ownership of h
    }
}

ReleaseLockAndCursor()
{
    global isLocked, cursorHidden
    if (isLocked)
    {
        DllCall("ClipCursor", "Ptr", 0)
        isLocked := false
    }
    if (cursorHidden)
    {
        RestoreArrowOnly()
        cursorHidden := false
    }
}

UnlockOnExit(*)
{
    try ReleaseAll()             ; a key left held would keep the camera spinning in Cemu
    ReleaseLockAndCursor()
    try DsuClose()               ; centre the analog stick and free the port
    DllCall("winmm\timeEndPeriod", "UInt", 1)
}

; ==== ANALOG RIGHT STICK FOR CEMU (DSU, no driver) ====
; Cemu has a built-in "DSU" controller type that reads controller data from a
; program over UDP on this PC only (127.0.0.1:26760). The script answers like a
; tiny DSU controller with just a right stick, so the camera gets a real analog
; stick: slow mouse = small tilt, fast mouse = full tilt.
; Used automatically when the Cemu profile BotW_QWERTY_MouseKeyboard_DSU is
; loaded (Cemu then asks the script for data). With the keyboard-only profile,
; Cemu asks nothing and the script falls back to the U/I/O/P keys.
; Traffic: one 100-byte packet per tick (~60 per second) and the small replies
; Cemu's DSU client expects. Nothing leaves this PC.

DsuInit()
{
    global dsuSock, dsuOk, dsuServerId, dsuRecv, dsuFrom, dsuClient
    dsuOk := false
    wsa := Buffer(512, 0)
    if DllCall("ws2_32\WSAStartup", "UShort", 0x0202, "Ptr", wsa, "Int")
        return
    dsuSock := DllCall("ws2_32\socket", "Int", 2, "Int", 2, "Int", 17, "Ptr")   ; IPv4, UDP
    if (dsuSock = -1)
        return
    addr := Buffer(16, 0)
    NumPut("UShort", 2, addr, 0)                                             ; AF_INET
    NumPut("UShort", DllCall("ws2_32\htons", "UShort", dsuPort, "UShort"), addr, 2)
    NumPut("UInt", 0x0100007F, addr, 4)                                      ; 127.0.0.1 only
    if DllCall("ws2_32\bind", "Ptr", dsuSock, "Ptr", addr, "Int", 16, "Int")
    {
        DllCall("ws2_32\closesocket", "Ptr", dsuSock)
        ShowTip("Analog camera off: port " dsuPort " is used by another program (DS4Windows, BetterJoy...?)`nThe keyboard camera still works.", 6000)
        return
    }
    mode := 1
    DllCall("ws2_32\ioctlsocket", "Ptr", dsuSock, "Int", 0x8004667E, "UInt*", &mode)   ; non-blocking
    dsuServerId := Random(1, 0x7FFFFFFF)
    dsuRecv := Buffer(128, 0), dsuFrom := Buffer(16, 0), dsuClient := Buffer(16, 0)
    dsuOk := true
    DsuReconnect()
}

; Cemu's DSU client only asks for more data after it receives some (ping-pong).
; If the script restarts while Cemu runs, that chain breaks and Cemu never asks
; again. So the script remembers Cemu's port, and on start, if Windows confirms
; that port still belongs to Cemu.exe, it sends Cemu a few centred packets: Cemu
; answers, and the analog camera is back without touching Cemu.
DsuReconnect()
{
    global dsuClient, dsuProbeUntil, settingsFile, dsuSavedPort
    port := 0
    try port := Integer(IniRead(settingsFile, "DSU", "CemuPort", 0))
    cemuPid := ProcessExist("Cemu.exe")
    dsuSavedPort := port
    if (!port || !cemuPid || !DsuPortOwnedBy(port, cemuPid))
        return
    NumPut("UShort", 2, dsuClient, 0)
    NumPut("UShort", DllCall("ws2_32\htons", "UShort", port, "UShort"), dsuClient, 2)
    NumPut("UInt", 0x0100007F, dsuClient, 4)
    dsuProbeUntil := A_TickCount + 10000
}

; True if Windows lists this UDP port as opened by process pid
DsuPortOwnedBy(port, pid)
{
    size := 0
    DllCall("iphlpapi\GetExtendedUdpTable", "Ptr", 0, "UInt*", &size, "Int", 0, "UInt", 2, "Int", 1, "UInt", 0)
    if (!size)
        return false
    tbl := Buffer(size, 0)
    if DllCall("iphlpapi\GetExtendedUdpTable", "Ptr", tbl, "UInt*", &size, "Int", 0, "UInt", 2, "Int", 1, "UInt", 0)
        return false
    loop NumGet(tbl, 0, "UInt")
    {
        row := 4 + (A_Index - 1) * 12                    ; MIB_UDPROW_OWNER_PID: addr, port, pid
        p := NumGet(tbl, row + 4, "UInt") & 0xFFFF
        p := ((p & 0xFF) << 8) | (p >> 8)                 ; network -> host byte order
        if (p = port && NumGet(tbl, row + 8, "UInt") = pid)
            return true
    }
    return false
}

DsuClose()
{
    global dsuOk, dsuSock
    if (dsuOk)
    {
        DsuSendData(true)                                                    ; leave the stick centred
        DllCall("ws2_32\closesocket", "Ptr", dsuSock)
        dsuOk := false
    }
}

; Read every request Cemu sent since the last tick (never blocks)
DsuPoll()
{
    global dsuOk, dsuSock, dsuRecv, dsuFrom, dsuClient, dsuLastReq, dsuSubAt, dsuSavedPort, settingsFile
    if (!dsuOk)
        return
    loop 64
    {
        fromLen := 16
        n := DllCall("ws2_32\recvfrom", "Ptr", dsuSock, "Ptr", dsuRecv, "Int", dsuRecv.Size, "Int", 0, "Ptr", dsuFrom, "Int*", &fromLen, "Int")
        if (n = -1)
        {
            if (DllCall("ws2_32\WSAGetLastError", "Int") = 10035)            ; nothing more to read
                break
            continue                                                         ; e.g. Cemu closed: skip
        }
        if (n < 20 || NumGet(dsuRecv, 0, "UInt") != 0x43555344)              ; "DSUC"
            continue
        type := NumGet(dsuRecv, 16, "UInt")
        if (type = 0x100000)                                                 ; protocol version
        {
            buf := DsuPacket(24, 0x100000)
            NumPut("UShort", 1001, buf, 20)
            DsuSendTo(buf, dsuFrom)
        }
        else if (type = 0x100001 && n >= 24)                                 ; which slots exist
        {
            count := Min(NumGet(dsuRecv, 20, "Int"), 4)
            loop count
            {
                slot := NumGet(dsuRecv, 23 + A_Index, "UChar")
                if (slot < 8)
                {
                    buf := DsuPacket(32, 0x100001)
                    DsuSlotInfo(buf, slot)
                    DsuSendTo(buf, dsuFrom)
                }
            }
        }
        else if (type = 0x100002 && n >= 22)                                 ; send me pad data
        {
            flags := NumGet(dsuRecv, 20, "UChar"), slot := NumGet(dsuRecv, 21, "UChar")
            if (flags = 0 || (flags & 2) || ((flags & 1) && slot = 0))
            {
                if (A_TickCount - dsuLastReq > 2000)
                    dsuSubAt := A_TickCount
                dsuLastReq := A_TickCount
                DllCall("RtlMoveMemory", "Ptr", dsuClient, "Ptr", dsuFrom, "Ptr", 16)
                port := DllCall("ws2_32\ntohs", "UShort", NumGet(dsuFrom, 2, "UShort"), "UShort")
                if (port != dsuSavedPort)                        ; remember Cemu's port for DsuReconnect
                {
                    dsuSavedPort := port
                    try IniWrite(port, settingsFile, "DSU", "CemuPort")
                }
            }
        }
    }
}

; True while Cemu is actually reading our analog stick
DsuIsActive()
{
    global dsuOk, dsuLastReq
    return dsuOk && dsuLastReq && (A_TickCount - dsuLastReq < 1500)
}

DsuPacket(size, type)
{
    global dsuServerId
    buf := Buffer(size, 0)
    NumPut("UInt", 0x53555344, buf, 0)                                       ; "DSUS"
    NumPut("UShort", 1001, buf, 4)
    NumPut("UShort", size - 16, buf, 6)
    NumPut("UInt", dsuServerId, buf, 12)
    NumPut("UInt", type, buf, 16)
    return buf
}

DsuSlotInfo(buf, slot)
{
    NumPut("UChar", slot, buf, 20)
    if (slot != 0)
        return                                                               ; only slot 1 exists
    NumPut("UChar", 2, buf, 21)                                              ; connected
    NumPut("UChar", 2, buf, 22)                                              ; model
    NumPut("UChar", 1, buf, 23)                                              ; USB
    NumPut("UChar", 0x01, buf, 29)                                           ; MAC 00:00:00:00:00:01
    NumPut("UChar", 0x05, buf, 30)                                           ; battery full
    NumPut("UChar", 1, buf, 31)                                              ; active
}

DsuSendTo(buf, to)
{
    global dsuSock
    NumPut("UInt", DllCall("ntdll\RtlComputeCrc32", "UInt", 0, "Ptr", buf, "UInt", buf.Size, "UInt"), buf, 8)
    DllCall("ws2_32\sendto", "Ptr", dsuSock, "Ptr", buf, "Int", buf.Size, "Int", 0, "Ptr", to, "Int", 16, "Int")
}

; One pad-data packet per tick with the current right stick
DsuSendData(centre := false)
{
    global dsuOk, dsuClient, dsuLastReq, dsuSubAt, dsuPacketNo, camAnalogX, camAnalogY, stickMin, dsuCemuDeadzone, dsuProbeUntil
    subscribed := dsuLastReq && (A_TickCount - dsuLastReq <= 5000)
    if (!dsuOk || !(subscribed || A_TickCount < dsuProbeUntil))
        return
    ; stick = analog camera + full-tilt "keys" (scroll-wheel steps, F2 calibration)
    x := camAnalogX + (keys["Right"] ? 1 : 0) - (keys["Left"] ? 1 : 0)
    y := camAnalogY + (keys["Up"] ? 1 : 0) - (keys["Down"] ? 1 : 0)
    if (centre || !subscribed || A_TickCount - dsuSubAt < 500)            ; centred while reconnecting / Cemu calibrates
        x := 0, y := 0
    len := Sqrt(x * x + y * y)
    if (len > 1)
        x /= len, y /= len, len := 1
    if (len > 0.0001)
    {
        ; game deadzone (stickMin), then undo Cemu's own deadzone so Cemu outputs exactly this
        target := stickMin + len * (1 - stickMin)
        k := (dsuCemuDeadzone + target * (1 - dsuCemuDeadzone)) / len
        x *= k, y *= k
    }
    buf := DsuPacket(100, 0x100002)
    DsuSlotInfo(buf, 0)
    dsuPacketNo += 1
    NumPut("UInt", dsuPacketNo, buf, 32)
    NumPut("UChar", 128, buf, 40), NumPut("UChar", 128, buf, 41)             ; left stick centred
    NumPut("UChar", Max(0, Min(255, Round((x + 1) * 127.5))), buf, 42)       ; right stick X (+ = right)
    NumPut("UChar", Max(0, Min(255, Round((y + 1) * 127.5))), buf, 43)       ; right stick Y (+ = up)
    NumPut("Int64", A_TickCount * 1000, buf, 68)                             ; motion timestamp (µs)
    DsuSendTo(buf, dsuClient)
}

; ==== MOUSE CAMERA (works like a PC game mouse: same distance = same angle) ====
; Cemu's keyboard right stick is either fully tilted or centred, and a fully
; tilted stick turns the camera at a fixed top speed. So a mouse move becomes
; how LONG the stick stays tilted:
;   ms of tilt = mouse counts moved * turn360Ms / mousePx360
; turn360Ms  = how long the game takes for a full turn (measured with F2)
; mousePx360 = mouse counts (DPI units) you want for a full turn (- / = change it)
; Moving back the other way cancels what is still queued.

UpdateCamera(centerX, centerY, active)
{
    global camBudgetX, camBudgetY, camLastTick, camGraceX, camGraceY
    global turn360Ms, mousePx360, camStartBoostMs, pmX, pmY, rawDX, rawDY, camStopMs
    global camAnalogX, camAnalogY, camSentX, camSentY, camSmoothMs

    ; Mouse movement since the last tick, straight from the mouse (Raw Input)
    dx := rawDX, dy := rawDY
    rawDX -= dx, rawDY -= dy

    now := A_TickCount
    dt := camLastTick ? Min(now - camLastTick, 50) : 16
    camLastTick := now

    if (!active)            ; scroll-wheel step or calibration owns the stick: drop mouse movement
    {
        camBudgetX := 0.0, camBudgetY := 0.0
        camAnalogX := 0.0, camAnalogY := 0.0, camSentX := 0.0, camSentY := 0.0
        return
    }

    if (dsuActive)
    {
        ; === Analog camera (DSU) ===
        ; The budget is the same "ms of full tilt" as the keyboard camera, but instead
        ; of full tilt on / off, the stick is tilted by budget / camSmoothMs every tick.
        ; So a slow mouse gives a small tilt (slow, smooth turn), a fast mouse a big one,
        ; and the total turn still matches the mouse distance.
        used := camSentX * dt                           ; turning done since the last tick
        camBudgetX := (camBudgetX > 0) ? Max(camBudgetX - used, 0) : Min(camBudgetX - used, 0)
        used := camSentY * dt
        camBudgetY := (camBudgetY > 0) ? Max(camBudgetY - used, 0) : Min(camBudgetY - used, 0)

        msPerCount := turn360Ms / mousePx360
        addX := dx * msPerCount * pmX, addY := dy * msPerCount * pmY
        flip := turn360Ms / 100
        if (addX * camBudgetX < 0 && Abs(addX) > flip)
            camBudgetX := 0.0
        if (addY * camBudgetY < 0 && Abs(addY) > flip)
            camBudgetY := 0.0
        camBudgetX := Max(-camStopMs, Min(camStopMs, camBudgetX + addX))
        camBudgetY := Max(-camStopMs, Min(camStopMs, camBudgetY + addY))

        sx := camBudgetX / camSmoothMs, sy := camBudgetY / camSmoothMs
        len := Sqrt(sx * sx + sy * sy)
        if (len > 1)
            sx /= len, sy /= len
        if (Abs(sx) < 0.004)                            ; below one stick step: keep it queued
            sx := 0.0
        if (Abs(sy) < 0.004)
            sy := 0.0
        camSentX := sx, camSentY := sy
        camAnalogX := sx, camAnalogY := -sy             ; budget + = down, stick + = up
        return
    }
    camAnalogX := 0.0, camAnalogY := 0.0, camSentX := 0.0, camSentY := 0.0

    ; Turning already done since the last tick. The first camStartBoostMs of each
    ; push is free (the game eases the camera in), and the budget never goes past
    ; zero, so it can't bounce back the other way.
    if (keys["Right"] || keys["Left"])
    {
        used := Max(0, dt - camGraceX), camGraceX := Max(0, camGraceX - dt)
        camBudgetX := keys["Right"] ? Max(camBudgetX - used, 0) : Min(camBudgetX + used, 0)
    }
    if (keys["Down"] || keys["Up"])
    {
        used := Max(0, dt - camGraceY), camGraceY := Max(0, camGraceY - dt)
        camBudgetY := keys["Down"] ? Max(camBudgetY - used, 0) : Min(camBudgetY + used, 0)
    }

    ; New mouse movement, in raw mouse counts (your DPI, nothing lost at the window edge).
    ; A clear move the other way drops what is still queued, so changing direction is instant.
    ; At most camStopMs of turning is queued, so the camera stops that soon after your hand does.
    msPerCount := turn360Ms / mousePx360
    addX := dx * msPerCount * pmX, addY := dy * msPerCount * pmY
    flip := turn360Ms / 100                             ; ~3.6 degrees: ignores sensor noise
    if (addX * camBudgetX < 0 && Abs(addX) > flip)
        camBudgetX := 0.0
    if (addY * camBudgetY < 0 && Abs(addY) > flip)
        camBudgetY := 0.0
    camBudgetX := Max(-camStopMs, Min(camStopMs, camBudgetX + addX))
    camBudgetY := Max(-camStopMs, Min(camStopMs, camBudgetY + addY))

    if CamAxis(camBudgetX, "Right", "Left")
        camGraceX := camStartBoostMs
    if CamAxis(camBudgetY, "Down", "Up")
        camGraceY := camStartBoostMs
}

; [ / ] : the camera stops sooner / later after your hand stops (50 ms per press)
ChangeStopTime(later)
{
    global camStopMs, settingsFile
    camStopMs := Max(50, Min(1000, camStopMs + (later ? 50 : -50)))
    try IniWrite(camStopMs, settingsFile, "Camera", "StopMs")
    ShowTip("Camera stops " Format("{:.2f}", camStopMs / 1000) " s after your hand stops")
}

; Holds the axis key the budget asks for. Returns true when a push starts from centre.
; A push only starts once at least camMinPulseMs of turning is queued (about one
; game frame), and then stays held until that turning is done. So a slow, steady
; mouse movement gives steady pushes instead of the stick flicking between full
; tilt and centre every 16 ms.
CamAxis(budget, plusDir, minusDir)
{
    global camMinPulseMs
    plusHeld := keys[plusDir], minusHeld := keys[minusDir]
    if (plusHeld ? budget >= 8 : budget >= camMinPulseMs)
    {
        Release(minusDir, getKeyForDirection(minusDir))
        Press(plusDir, getKeyForDirection(plusDir))
        return !plusHeld && !minusHeld
    }
    if (minusHeld ? budget <= -8 : budget <= -camMinPulseMs)
    {
        Release(plusDir, getKeyForDirection(plusDir))
        Press(minusDir, getKeyForDirection(minusDir))
        return !plusHeld && !minusHeld
    }
    Release(plusDir, getKeyForDirection(plusDir))
    Release(minusDir, getKeyForDirection(minusDir))
    return false
}

; - / = : fewer / more mouse pixels per full turn (about 10% per press)
ChangeSensitivity(up)
{
    global mousePx360, settingsFile
    mousePx360 := Round(Max(100, Min(200000, up ? mousePx360 / 1.1 : mousePx360 * 1.1)))
    try IniWrite(mousePx360, settingsFile, "Camera", "MousePx360")
    ShowTip("Mouse: " mousePx360 " counts for a full 360° turn")
}

; F2 once: the camera starts turning right on its own. F2 again when the same
; spot is back in the middle of the screen: that time is the game's 360° turn.
ToggleCalibration()
{
    global calibStart, turn360Ms, settingsFile
    if (!calibStart)
    {
        calibStart := A_TickCount
        Release("Left", keyLeft), Release("Up", keyUp), Release("Down", keyDown)
        Press("Right", keyRight)
        ShowTip("Calibrating: note what is in the middle of the screen.`nPress F2 when it is back in the middle after one full turn.", 60000)
        return
    }
    t := A_TickCount - calibStart
    calibStart := 0
    Release("Right", keyRight)
    if (t < 500)
    {
        ShowTip("Calibration cancelled")
        return
    }
    turn360Ms := t
    try IniWrite(turn360Ms, settingsFile, "Camera", "Turn360Ms")
    ShowTip("Saved: the game turns 360° in " Format("{:.2f}", t / 1000) " s")
}

ShowTip(text, ms := 2000)
{
    ToolTip(text, 20, 20)
    SetTimer(HideTip, -ms)
}

HideTip()
{
    ToolTip()
}

; Every key the script sends to Cemu goes through here: one event per change.
; Without {Blind}, AutoHotkey would release a Shift you are holding (sprint)
; before each key and press it again after, i.e. 2 extra Shift events for every
; camera push. {Blind} leaves your Shift alone. If Ctrl or Alt is held, Blind is
; NOT used, so AutoHotkey lifts them first and Cemu can never see Ctrl+Q (Quit).
SendKey(key, down)
{
    blind := (IsKeyDown(0x11) || IsKeyDown(0x12)) ? "" : "{Blind}"
    SendInput(blind "{" key (down ? " down}" : " up}"))
}

; Right-stick directions. Keyboard camera: holds U / I / O / P. Analog (DSU)
; camera: only remembers the direction, DsuSendData turns it into a full tilt.
Press(dir, key)
{
    if !keys[dir]
    {
        if (!dsuActive)                 ; analog mode: the DSU stick carries it, no key
            SendKey(key, true)
        keys[dir] := true
    }
}

Release(dir, key)
{
    if keys[dir]
    {
        if (!dsuActive)
            SendKey(key, false)
        keys[dir] := false
    }
}

; ==== BOW / MELEE / MENU HELPERS ====

IsKeyDown(vk)
{
    return (DllCall("GetAsyncKeyState", "Int", vk, "Short") & 0x8000) != 0
}

; Hold a game key down while state is true, release it when false (sends only on change).
; If you are already holding that key yourself (Q for ZL, Shift for B, ...), Cemu
; already sees it: the script sends nothing and later doesn't release it either,
; so it can never let go of a key under your finger or press it twice.
Hold(key, state)
{
    global held
    if (state && !held.Has(key))
    {
        if GetKeyState(key)
        {
            held[key] := "user"
            DebugLog("user " key)
            return
        }
        SendKey(key, true)
        DebugLog("down " key)
        held[key] := true
    }
    else if (!state && held.Has(key))
    {
        if (held[key] != "user")
        {
            SendKey(key, false)
            DebugLog("up   " key)
        }
        held.Delete(key)
    }
}

StartAim()
{
    global aimHeld, mouseRightKey, cancelKey
    SetTimer(CancelDrawEnd, 0)      ; a pending cancel must not release the new aim
    Hold(cancelKey, false)
    Hold(mouseRightKey, true)
    aimHeld := true
}

Fire()
{
    global aimHeld, arrowHeld, rearmAt, mouseRightKey
    Hold(mouseRightKey, false)      ; releasing ZR shoots
    aimHeld := false, arrowHeld := false
    rearmAt := A_TickCount + 150
}

; Lower the bow without shooting: press B, then let go of ZR
CancelDraw()
{
    global aimHeld, arrowHeld, rearmAt, cancelKey
    aimHeld := false, arrowHeld := false, rearmAt := 0
    Hold(cancelKey, true)
    SetTimer(CancelDrawEnd, -80)
}

CancelDrawEnd()
{
    global mouseRightKey, cancelKey
    Hold(mouseRightKey, false)
    Sleep(30)
    Hold(cancelKey, false)
}

; Release everything the mouse buttons are holding (used when switching modes)
ReleaseMouseActions()
{
    global aimHeld, rearmAt, arrowHeld, autoAim, leftOwner
    global mouseLeftKey, mouseMiddleKey, shieldKey, tabRightKey
    if (aimHeld)
        CancelDraw()
    rearmAt := 0, arrowHeld := false, autoAim := false, leftOwner := "ignore"
    for key in [mouseLeftKey, mouseMiddleKey, shieldKey, tabRightKey]
        Hold(key, false)
}

DebugLog(msg)
{
    global logEnabled, debugLogFile
    if (logEnabled)
        try FileAppend(FormatTime(, "HH:mm:ss") "." A_MSec " " msg "`n", debugLogFile)
}

ToggleMenu(by)
{
    global menuOpenedBy
    ReleaseMouseActions()
    menuOpenedBy := (menuOpenedBy = by) ? "" : by
    DebugLog("menu " (menuOpenedBy = "" ? "closed" : "open (" by ")"))
}

; ==== RAW MOUSE INPUT (not a hook) ====
; Registered only while the game window is in front and the mouse is captured.
; Mouse movement is read straight from the mouse (counts at your DPI, no Windows
; pointer speed / acceleration, never cut off at a screen edge). The scroll
; wheel only counts in quick-select or menus.

SetRawMouse(on)
{
    global rawMouseOn, rawDX, rawDY
    if (on = rawMouseOn)
        return
    rid := Buffer(8 + A_PtrSize, 0)
    NumPut("UShort", 1, rid, 0)                         ; generic desktop
    NumPut("UShort", 2, rid, 2)                         ; mouse
    NumPut("UInt", on ? 0x100 : 0x1, rid, 4)            ; RIDEV_INPUTSINK / RIDEV_REMOVE
    NumPut("Ptr", on ? A_ScriptHwnd : 0, rid, 8)
    if DllCall("RegisterRawInputDevices", "Ptr", rid, "UInt", 1, "UInt", 8 + A_PtrSize)
        rawMouseOn := on
    rawDX := 0, rawDY := 0
}

OnRawInput(wParam, lParam, *)
{
    global wheelQueue, rawWheelWanted, rawDX, rawDY, rawBuf, rawHdr, dpadWheelNotches, wheelGuardUntil
    size := rawBuf.Size
    if (DllCall("GetRawInputData", "Ptr", lParam, "UInt", 0x10000003, "Ptr", rawBuf, "UInt*", &size, "UInt", rawHdr) <= 0)
        return
    if (NumGet(rawBuf, 0, "UInt") != 0)                 ; RIM_TYPEMOUSE
        return
    if !(NumGet(rawBuf, rawHdr, "UShort") & 1)          ; relative movement (not a tablet / remote desktop)
    {
        rawDX += NumGet(rawBuf, rawHdr + 12, "Int")
        rawDY += NumGet(rawBuf, rawHdr + 16, "Int")
    }
    if (NumGet(rawBuf, rawHdr + 4, "UShort") & 0x0400)  ; RI_MOUSE_WHEEL
    {
        delta := NumGet(rawBuf, rawHdr + 6, "Short")
        notches := Max(1, Abs(delta) // 120)
        if (rawWheelWanted)                             ; quick-select / menus: step through the list
        {
            wheelQueue += (delta > 0) ? -notches : notches  ; wheel up = previous, down = next
            wheelQueue := Max(-5, Min(5, wheelQueue))
        }
        else if (A_TickCount >= wheelGuardUntil)        ; playing: D-pad Up (wheel up) / Down (wheel down)
            dpadWheelNotches := Max(-10, Min(10, dpadWheelNotches + ((delta > 0) ? notches : -notches)))
    }
}

; Turns queued wheel notches into short right-stick taps. Returns true while it owns the stick.
WheelStep()
{
    global wheelQueue, wheelTapDir, wheelTapUntil, wheelNextAt, wheelTapMs, wheelGapMs, thumbQueue
    now := A_TickCount
    if (wheelTapDir != "")
    {
        if (now < wheelTapUntil)
            return true
        Release(wheelTapDir, getKeyForDirection(wheelTapDir))
        wheelTapDir := ""
        wheelNextAt := now + wheelGapMs
        return true
    }
    if (wheelQueue = 0 && thumbQueue = 0)
        return false
    if (now < wheelNextAt)
        return true
    if (wheelQueue != 0)
    {
        ; Wheel. Map menu (Tab): up / down = zoom in / out. Elsewhere: left / right = previous / next.
        if (menuOpenedBy = "Tab")
            dir := (wheelQueue > 0) ? "Down" : "Up"
        else
            dir := (wheelQueue > 0) ? "Right" : "Left"
        wheelQueue += (wheelQueue > 0) ? -1 : 1
    }
    else
    {
        ; Mouse 4 / 5: always left / right = previous / next category (also Hyrule Compendium)
        dir := (thumbQueue > 0) ? "Right" : "Left"
        thumbQueue += (thumbQueue > 0) ? -1 : 1
    }
    for d in ["Right", "Left", "Up", "Down"]
    {
        Release(d, getKeyForDirection(d))
    }
    Press(dir, getKeyForDirection(dir))
    wheelTapDir := dir
    wheelTapUntil := now + wheelTapMs
    return true
}

ReleaseAll()
{
    global prevLButton, prevRButton, prevMButton
    global mouseLeftKey, mouseRightKey, mouseMiddleKey, shieldKey, crouchKey, scopeKey, sheikahTabletKey
    global dpadUpKey, dpadDownKey, dpadLeftKey, dpadRightKey

    global aimHeld, arrowHeld, rearmAt, autoAim, leftOwner, held, wheelQueue, wheelTapDir, camBudgetX, camBudgetY, calibStart, dpadWheelNotches, dpadWheelUntil, thumbQueue
    global camAnalogX, camAnalogY, camSentX, camSentY
    camBudgetX := 0.0, camBudgetY := 0.0, calibStart := 0
    camAnalogX := 0.0, camAnalogY := 0.0, camSentX := 0.0, camSentY := 0.0   ; analog stick back to centre

    for dir, key in keys
        Release(dir, getKeyForDirection(dir))

    ; Mouse-driven game keys (attack, aim, lock-on, rune, tabs, cancel)
    SetTimer(CancelDrawEnd, 0)
    for key in [held*]
        Hold(key, false)
    aimHeld := false, arrowHeld := false, rearmAt := 0, autoAim := false, leftOwner := ""
    prevLButton := false, prevRButton := false, prevMButton := false

    ; Scroll wheel
    SetRawMouse(false)
    wheelQueue := 0, thumbQueue := 0, wheelTapDir := "", dpadWheelNotches := 0, dpadWheelUntil := 0
}

getKeyForDirection(dir)
{
    return dir = "Right" ? keyRight
         : dir = "Left" ? keyLeft
         : dir = "Up" ? keyUp
         : dir = "Down" ? keyDown
         : ""
}
