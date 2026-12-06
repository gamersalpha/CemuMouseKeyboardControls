#Requires AutoHotkey v2.0
#SingleInstance Force
SetTitleMatchMode 2  ; window titles match if they contain the text

; ============================================================================
; Mouse & Keyboard Control Script for Zelda: Breath of the Wild (Cemu)
; ============================================================================
; Hook-free: reads keys and buttons by polling (GetAsyncKeyState) and the scroll
; wheel through Raw Input, so no global keyboard/mouse hooks touch Cemu.
; Only acts while Cemu's game window is in front (title contains "FPS:").
; Hides only the standard arrow cursor and restores it from the cursor file on
; disk; never reloads all system cursors and never holds Ctrl/Alt (Ctrl+Q quits Cemu).
;
; CONTROLS (Paired with BotW_QWERTY_MouseKeyboard.xml):
; - F1 Key        : Lock / Unlock mouse cursor (Toggle for Cemu menus)
; - Mouse Move    : Camera (Right Stick: U, I, O, P)
; - X Key         : Switch Melee mode / Bow mode (no on-screen indicator)
;   Melee mode:
;   - Left Click  : Attack, hold to charge a spin attack (Y button -> L)
;   - Right Click : Hold to Lock-On / Raise Shield (ZL button -> Q)
;   Bow mode:
;   - Right Click : Hold to Draw & Aim (ZR button -> K); let go without shooting = lower the bow (B)
;   - Left Click  : While aiming, hold to keep the arrow drawn, release to shoot. Not aiming = attack
;   - 1 / 2       : Hold to aim and open the Bow (1) / Arrow (2) list
;   In menus (opened with F or Tab, closed with F, Tab or Shift):
;   - Left / Right Click : Previous / next tab (L -> J, R -> R)
; - Middle Click  : Use Sheikah Slate Rune (L button -> J)
; - Scroll Wheel  : While holding 1 / 2 / 3, step through the quick-select list.
;                   In menus, switch category left (up) / right (down) - the right stick
; - Q Key         : Hold to Lock-On / Raise Shield (ZL button -> Q, direct in Cemu profile)
; - WASD          : Move Link (Left Stick)
; - Space         : Jump / Paraglider (X button -> Space)
; - Left Shift    : Sprint / Cancel / Back (B button -> LShift)
; - E Key         : Interact / Pick Up / Confirm (A button -> E)
; - R Key         : Throw Weapon (R button -> R)
; - F Key         : Open Inventory / System Menu (+ button -> F)
; - Tab Key       : Open / Close Sheikah Slate Map (- button -> M)
; - V Key         : Crouch / Sneak (Left Stick Click -> C)
; - Z Key         : Sheikah Scope / Binoculars (Right Stick Click -> Y)
; - 1 / 2 / 3 / 4 : Quick-Select Weapons (1), Shields/Arrows (2), Runes (3), Whistle (4)
; - PgUp / PgDn   : Zoom In / Out on Map & Scope (D-Pad Up / Down)
; ============================================================================

SendMode "Input"
SetKeyDelay -1, -1
SetMouseDelay -1
InstallKeybdHook false
InstallMouseHook false
DllCall("SetThreadDpiAwarenessContext", "Ptr", -3, "Ptr")

; === CAMERA RESPONSIVENESS ===
global r := 100
global k := 0.0
global nnp := 0.85
global threshold := 0.5

; Global state
global holdTimer := Map()
global keys := Map("Up", false, "Down", false, "Left", false, "Right", false)
global isPaused := false
global isLocked := false
global cursorHidden := false

; Polling states
global prevF1Key := false
global prevLButton := false
global prevRButton := false
global prevMButton := false
global prevVKey := false
global prevZKey := false
global prevTabKey := false
global prev1Key := false
global prev2Key := false
global prev3Key := false
global prev4Key := false
global prevPgUp := false
global prevPgDn := false

; Toggle key to lock/unlock mouse
global togglePauseKey := "F1"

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
global wheelTapDir := "", wheelTapUntil := 0, wheelNextAt := 0, rawWheelOn := false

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

OnExit(UnlockOnExit)
OnMessage(0x00FF, OnRawInput)
try FileDelete(debugLogFile)
DebugLog("script started")  ; WM_INPUT: scroll wheel while 1 / 2 / 3 is held

; Repair an invisible arrow left by a previous crash / Task Manager kill
RestoreArrowOnly()

; Safe 16ms (~60Hz) polling loop
SetTimer(MainLoop, 16)

MainLoop()
{
    global isPaused, isLocked, cursorHidden, prevF1Key, togglePauseKey
    global prevLButton, prevRButton, prevMButton, prevVKey, prevZKey, prevTabKey
    global prev1Key, prev2Key, prev3Key, prev4Key, prevPgUp, prevPgDn
    global mouseLeftKey, mouseRightKey, mouseMiddleKey, shieldKey, crouchKey, scopeKey, sheikahTabletKey
    global dpadUpKey, dpadDownKey, dpadLeftKey, dpadRightKey, tabRightKey
    global bowMode, menuOpenedBy, aimHeld, arrowHeld, rearmAt, autoAim, autoAimReadyAt, leftOwner
    global prevXKey, prevFKey, prevTabMenu, prevShiftKey, wheelQueue

    ; Only act on Cemu's game window (its title shows "FPS:" while a game runs).
    ; Cemu's dialogs (Input settings, Graphic packs, game list) are ignored so
    ; the script never locks the cursor or sends keys into them.
    hwnd := 0
    try {
        hwnd := WinExist("FPS: ahk_exe Cemu.exe")
        if (!hwnd || !WinActive("ahk_id " hwnd))
        {
            ReleaseAll()
            ReleaseLockAndCursor()
            return
        }
    } catch {
        ReleaseLockAndCursor()
        return
    }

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
    GetClientCenter(hwnd, &centerX, &centerY)

    ; Lock cursor to a 120x120 box around client center so it never hits edges or menus
    RECT := Buffer(16, 0)
    NumPut("Int", centerX - 60, RECT, 0)
    NumPut("Int", centerY - 60, RECT, 4)
    NumPut("Int", centerX + 60, RECT, 8)
    NumPut("Int", centerY + 60, RECT, 12)
    DllCall("ClipCursor", "Ptr", RECT)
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
    curShiftKey := IsKeyDown(0xA0)
    if (curFKey && !prevFKey)
        ToggleMenu("F")
    if (curTabMenu && !prevTabMenu)
        ToggleMenu("Tab")
    if (curShiftKey && !prevShiftKey && menuOpenedBy != "")
        menuOpenedBy := ""
    prevFKey := curFKey, prevTabMenu := curTabMenu, prevShiftKey := curShiftKey

    ; === Quick-select (1 / 2 / 3) helpers ===
    cur1 := IsKeyDown(0x31), cur2 := IsKeyDown(0x32), cur3 := IsKeyDown(0x33)
    wheelWanted := cur1 || cur2 || cur3 || menuOpenedBy != ""
    SetRawWheel(wheelWanted)                   ; scroll wheel only listened to in quick-select or menus
    if !wheelWanted
        wheelQueue := 0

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

    ; === Camera Movement (a scroll-wheel step owns the right stick while it runs) ===
    if (!WheelStep())
        mouse2joystick(r, 0, centerX, centerY)

    for dir, time in holdTimer
    {
        if keys[dir] && (A_TickCount - time > 65)
        {
            Release(dir, getKeyForDirection(dir))
            holdTimer.Delete(dir)
        }
    }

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
        ; Menu: left click = previous tab (L), right click = next tab (R)
        Hold(mouseMiddleKey, (curLButton && leftOwner = "menu") || curMButton)
        Hold(tabRightKey, curRButton)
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

    ; Q Key -> ZL is read by Cemu directly from the profile (not sent by the script:
    ; holding Ctrl here made Cemu see Ctrl+Q = Quit while Q auto-repeated)

    ; V Key -> Crouch / Sneak (Left Stick Click)
    curVKey := (DllCall("GetAsyncKeyState", "Int", 0x56, "Short") & 0x8000) != 0
    if (curVKey && !prevVKey)
        SendInput("{" crouchKey " down}")
    else if (!curVKey && prevVKey)
        SendInput("{" crouchKey " up}")
    prevVKey := curVKey

    ; Z Key -> Sheikah Scope / Binoculars (Right Stick Click)
    curZKey := (DllCall("GetAsyncKeyState", "Int", 0x5A, "Short") & 0x8000) != 0
    if (curZKey && !prevZKey)
        SendInput("{" scopeKey " down}")
    else if (!curZKey && prevZKey)
        SendInput("{" scopeKey " up}")
    prevZKey := curZKey

    ; Tab Key -> Sheikah Slate Map (-)
    curTabKey := (DllCall("GetAsyncKeyState", "Int", 0x09, "Short") & 0x8000) != 0
    if (curTabKey && !prevTabKey)
        SendInput("{" sheikahTabletKey " down}")
    else if (!curTabKey && prevTabKey)
        SendInput("{" sheikahTabletKey " up}")
    prevTabKey := curTabKey

    ; 1 / 2 / 3 / 4 -> Quick-Select Weapons, Shields/Arrows, Runes, Whistle
    cur1Key := cur1 && dpadReady
    if (cur1Key && !prev1Key)
        SendInput("{" dpadRightKey " down}")
    else if (!cur1Key && prev1Key)
        SendInput("{" dpadRightKey " up}")
    prev1Key := cur1Key

    cur2Key := cur2 && dpadReady
    if (cur2Key && !prev2Key)
        SendInput("{" dpadLeftKey " down}")
    else if (!cur2Key && prev2Key)
        SendInput("{" dpadLeftKey " up}")
    prev2Key := cur2Key

    cur3Key := cur3
    if (cur3Key && !prev3Key)
        SendInput("{" dpadUpKey " down}")
    else if (!cur3Key && prev3Key)
        SendInput("{" dpadUpKey " up}")
    prev3Key := cur3Key

    cur4Key := (DllCall("GetAsyncKeyState", "Int", 0x34, "Short") & 0x8000) != 0
    if (cur4Key && !prev4Key)
        SendInput("{" dpadDownKey " down}")
    else if (!cur4Key && prev4Key)
        SendInput("{" dpadDownKey " up}")
    prev4Key := cur4Key

    ; PgUp / PgDn -> Zoom In / Out
    curPgUp := (DllCall("GetAsyncKeyState", "Int", 0x21, "Short") & 0x8000) != 0
    if (curPgUp && !prevPgUp)
        SendInput("{" dpadUpKey " down}")
    else if (!curPgUp && prevPgUp)
        SendInput("{" dpadUpKey " up}")
    prevPgUp := curPgUp

    curPgDn := (DllCall("GetAsyncKeyState", "Int", 0x22, "Short") & 0x8000) != 0
    if (curPgDn && !prevPgDn)
        SendInput("{" dpadDownKey " down}")
    else if (!curPgDn && prevPgDn)
        SendInput("{" dpadDownKey " up}")
    prevPgDn := curPgDn
}

GetClientCenter(hwnd, &centerX, &centerY)
{
    RECT := Buffer(16, 0)
    DllCall("GetClientRect", "Ptr", hwnd, "Ptr", RECT)
    PT := Buffer(8, 0)
    NumPut("Int", NumGet(RECT, 8, "Int") // 2, PT, 0)
    NumPut("Int", NumGet(RECT, 12, "Int") // 2, PT, 4)
    DllCall("ClientToScreen", "Ptr", hwnd, "Ptr", PT)
    centerX := NumGet(PT, 0, "Int")
    centerY := NumGet(PT, 4, "Int")
}

HideArrowOnly()
{
    AndMask := Buffer(128, 0xFF)
    XorMask := Buffer(128, 0x00)
    hCursor := DllCall("CreateCursor", "Ptr", 0, "Int", 0, "Int", 0, "Int", 32, "Int", 32, "Ptr", AndMask, "Ptr", XorMask, "Ptr")
    if (hCursor)
        DllCall("SetSystemCursor", "Ptr", hCursor, "UInt", 32512) ; OCR_NORMAL only
}

RestoreArrowOnly()
{
    ; Load the real arrow from its .cur/.ani file on disk. Loading the shared system
    ; arrow (LoadImage OCR_NORMAL + LR_SHARED) would return the blank cursor we set,
    ; leaving the arrow invisible system-wide. No SPI_SETCURSORS broadcast is used.
    path := ""
    try path := RegRead("HKCU\Control Panel\Cursors", "Arrow")
    path := Trim(StrReplace(path, "%SystemRoot%", A_WinDir))
    if (path = "" || !FileExist(path))
        path := A_WinDir "\Cursors\aero_arrow.cur"

    ; Match the user's cursor size setting (LR_LOADFROMFILE = 0x10)
    size := 0
    try size := RegRead("HKCU\Control Panel\Cursors", "CursorBaseSize")
    if (!size)
        size := DllCall("GetSystemMetrics", "Int", 13) ; SM_CXCURSOR

    hArrow := DllCall("LoadImageW", "Ptr", 0, "Str", path, "UInt", 2, "Int", size, "Int", size, "UInt", 0x10, "Ptr")
    if (!hArrow)
        hArrow := DllCall("LoadImageW", "Ptr", 0, "Str", A_WinDir "\Cursors\aero_arrow.cur", "UInt", 2, "Int", 0, "Int", 0, "UInt", 0x50, "Ptr")
    if (hArrow)
        DllCall("SetSystemCursor", "Ptr", hArrow, "UInt", 32512) ; takes ownership of hArrow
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
    ReleaseLockAndCursor()
}

; ==== MOUSE TO JOYSTICK MATH ====

mouse2joystick(r, dr, OX, OY)
{
    global k, nnp, pmX, pmY

    POINT := Buffer(8, 0)
    DllCall("GetCursorPos", "Ptr", POINT)
    rawX := NumGet(POINT, 0, "Int")
    rawY := NumGet(POINT, 4, "Int")

    X := rawX - OX
    Y := rawY - OY
    RR := sqrt(X**2 + Y**2)

    if (RR < 1)
    {
        Release("Right", keyRight)
        Release("Left", keyLeft)
        Release("Up", keyUp)
        Release("Down", keyDown)
        return
    }

    if (RR > r)
    {
        X := round(X * (r - dr) / RR)
        Y := round(Y * (r - dr) / RR)
        RR := sqrt(X**2 + Y**2)
        DllCall("SetCursorPos", "Int", X + OX, "Int", Y + OY)
    }

    phi := getAngle(X, Y)

    if (RR > k * r)
    {
        tilt := ((RR - k * r) / (r - k * r))**nnp
        action(phi, tilt)
    }
    else
    {
        Release("Right", keyRight)
        Release("Left", keyLeft)
        Release("Up", keyUp)
        Release("Down", keyDown)
    }

    DllCall("SetCursorPos", "Int", OX, "Int", OY)
}

action(phi, tilt)
{
    global pmX, pmY

    tilt := tilt > 1 ? 1 : tilt
    tilt := 1 - tilt <= 0.005 ? 1 : tilt

    pi := 4 * atan(1)

    lb := 3 * pi / 2
    ub := 7 * pi / 4
    if (phi >= lb && phi <= ub)
    {
        x := pmX * tilt * scale(phi, ub, lb)
        y := pmY * tilt
        setKeys(x, y)
        return
    }

    lb := 7 * pi / 4
    ub := 2 * pi
    if (phi >= lb && phi <= ub)
    {
        x := pmX * tilt
        y := pmY * tilt * scale(phi, lb, ub)
        setKeys(x, y)
        return
    }

    lb := 0
    ub := pi / 4
    if (phi >= lb && phi <= ub)
    {
        x := pmX * tilt
        y := -pmY * tilt * scale(phi, ub, lb)
        setKeys(x, y)
        return
    }

    lb := pi / 4
    ub := pi / 2
    if (phi >= lb && phi <= ub)
    {
        x := pmX * tilt * scale(phi, lb, ub)
        y := -pmY * tilt
        setKeys(x, y)
        return
    }

    lb := pi / 2
    ub := 3 * pi / 4
    if (phi >= lb && phi <= ub)
    {
        x := -pmX * tilt * scale(phi, ub, lb)
        y := -pmY * tilt
        setKeys(x, y)
        return
    }

    lb := 3 * pi / 4
    ub := pi
    if (phi >= lb && phi <= ub)
    {
        x := -pmX * tilt
        y := -pmY * tilt * scale(phi, lb, ub)
        setKeys(x, y)
        return
    }

    lb := pi
    ub := 5 * pi / 4
    if (phi >= lb && phi <= ub)
    {
        x := -pmX * tilt
        y := pmY * tilt * scale(phi, ub, lb)
        setKeys(x, y)
        return
    }

    lb := 5 * pi / 4
    ub := 3 * pi / 2
    if (phi >= lb && phi <= ub)
    {
        x := -pmX * tilt * scale(phi, lb, ub)
        y := pmY * tilt
        setKeys(x, y)
        return
    }

    Release("Right", keyRight)
    Release("Left", keyLeft)
    Release("Up", keyUp)
    Release("Down", keyDown)
}

setKeys(x, y)
{
    if (x > threshold / 10)
    {
        Press("Right", keyRight)
        holdTimer["Right"] := A_TickCount
        Release("Left", keyLeft)
    }
    else if (x < -threshold / 10)
    {
        Press("Left", keyLeft)
        holdTimer["Left"] := A_TickCount
        Release("Right", keyRight)
    }
    else
    {
        Release("Right", keyRight)
        Release("Left", keyLeft)
    }

    if (y > threshold / 10)
    {
        Press("Up", keyUp)
        holdTimer["Up"] := A_TickCount
        Release("Down", keyDown)
    }
    else if (y < -threshold / 10)
    {
        Press("Down", keyDown)
        holdTimer["Down"] := A_TickCount
        Release("Up", keyUp)
    }
    else
    {
        Release("Up", keyUp)
        Release("Down", keyDown)
    }
}

getAngle(x, y)
{
    pi := 4 * atan(1)
    if (x = 0)
        return 3 * pi / 2 - (y > 0) * pi
    phi := atan(y / x)
    if (x < 0 && y > 0)
        return phi + pi
    if (x < 0 && y <= 0)
        return phi + pi
    if (x > 0 && y < 0)
        return phi + 2 * pi
    return phi
}

scale(phi, lb, ub)
{
    return (phi - ub) / (lb - ub)
}

Press(dir, key)
{
    if !keys[dir]
    {
        SendInput("{" key " down}")
        keys[dir] := true
    }
}

Release(dir, key)
{
    if keys[dir]
    {
        SendInput("{" key " up}")
        keys[dir] := false
    }
}

; ==== BOW / MELEE / MENU HELPERS ====

IsKeyDown(vk)
{
    return (DllCall("GetAsyncKeyState", "Int", vk, "Short") & 0x8000) != 0
}

; Hold a game key down while state is true, release it when false (sends only on change)
Hold(key, state)
{
    global held
    if (state && !held.Has(key))
    {
        SendInput("{" key " down}")
        DebugLog("down " key)
        held[key] := true
    }
    else if (!state && held.Has(key))
    {
        SendInput("{" key " up}")
        DebugLog("up   " key)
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

; ==== SCROLL WHEEL (Raw Input: not a hook, only registered in quick-select or menus) ====

SetRawWheel(on)
{
    global rawWheelOn
    if (on = rawWheelOn)
        return
    rid := Buffer(8 + A_PtrSize, 0)
    NumPut("UShort", 1, rid, 0)                         ; generic desktop
    NumPut("UShort", 2, rid, 2)                         ; mouse
    NumPut("UInt", on ? 0x100 : 0x1, rid, 4)            ; RIDEV_INPUTSINK / RIDEV_REMOVE
    NumPut("Ptr", on ? A_ScriptHwnd : 0, rid, 8)
    if DllCall("RegisterRawInputDevices", "Ptr", rid, "UInt", 1, "UInt", 8 + A_PtrSize)
        rawWheelOn := on
}

OnRawInput(wParam, lParam, *)
{
    global wheelQueue
    hdr := 8 + 2 * A_PtrSize                            ; RAWINPUTHEADER size
    size := 0
    DllCall("GetRawInputData", "Ptr", lParam, "UInt", 0x10000003, "Ptr", 0, "UInt*", &size, "UInt", hdr)
    if (size = 0)
        return
    buf := Buffer(size, 0)
    if (DllCall("GetRawInputData", "Ptr", lParam, "UInt", 0x10000003, "Ptr", buf, "UInt*", &size, "UInt", hdr) <= 0)
        return
    if (NumGet(buf, 0, "UInt") != 0)                    ; RIM_TYPEMOUSE
        return
    if !(NumGet(buf, hdr + 4, "UShort") & 0x0400)       ; RI_MOUSE_WHEEL
        return
    delta := NumGet(buf, hdr + 6, "Short")
    notches := Max(1, Abs(delta) // 120)
    wheelQueue += (delta > 0) ? -notches : notches      ; wheel up = previous, down = next
    wheelQueue := Max(-5, Min(5, wheelQueue))
}

; Turns queued wheel notches into short right-stick taps. Returns true while it owns the stick.
WheelStep()
{
    global wheelQueue, wheelTapDir, wheelTapUntil, wheelNextAt, wheelTapMs, wheelGapMs, holdTimer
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
    if (wheelQueue = 0)
        return false
    if (now < wheelNextAt)
        return true
    dir := (wheelQueue > 0) ? "Right" : "Left"
    wheelQueue += (wheelQueue > 0) ? -1 : 1
    for d in ["Right", "Left", "Up", "Down"]
    {
        Release(d, getKeyForDirection(d))
        if holdTimer.Has(d)
            holdTimer.Delete(d)
    }
    Press(dir, getKeyForDirection(dir))
    wheelTapDir := dir
    wheelTapUntil := now + wheelTapMs
    return true
}

ReleaseAll()
{
    global prevLButton, prevRButton, prevMButton, prevVKey, prevZKey, prevTabKey
    global prev1Key, prev2Key, prev3Key, prev4Key, prevPgUp, prevPgDn
    global mouseLeftKey, mouseRightKey, mouseMiddleKey, shieldKey, crouchKey, scopeKey, sheikahTabletKey
    global dpadUpKey, dpadDownKey, dpadLeftKey, dpadRightKey

    global aimHeld, arrowHeld, rearmAt, autoAim, leftOwner, held, wheelQueue, wheelTapDir

    for dir, key in keys
        Release(dir, getKeyForDirection(dir))

    ; Mouse-driven game keys (attack, aim, lock-on, rune, tabs, cancel)
    SetTimer(CancelDrawEnd, 0)
    for key in [held*]
        Hold(key, false)
    aimHeld := false, arrowHeld := false, rearmAt := 0, autoAim := false, leftOwner := ""
    prevLButton := false, prevRButton := false, prevMButton := false

    ; Scroll wheel
    SetRawWheel(false)
    wheelQueue := 0, wheelTapDir := ""
    if (prevVKey) {
        SendInput("{" crouchKey " up}")
        prevVKey := false
    }
    if (prevZKey) {
        SendInput("{" scopeKey " up}")
        prevZKey := false
    }
    if (prevTabKey) {
        SendInput("{" sheikahTabletKey " up}")
        prevTabKey := false
    }
    if (prev1Key) {
        SendInput("{" dpadRightKey " up}")
        prev1Key := false
    }
    if (prev2Key) {
        SendInput("{" dpadLeftKey " up}")
        prev2Key := false
    }
    if (prev3Key) {
        SendInput("{" dpadUpKey " up}")
        prev3Key := false
    }
    if (prev4Key) {
        SendInput("{" dpadDownKey " up}")
        prev4Key := false
    }
    if (prevPgUp) {
        SendInput("{" dpadUpKey " up}")
        prevPgUp := false
    }
    if (prevPgDn) {
        SendInput("{" dpadDownKey " up}")
        prevPgDn := false
    }
}

getKeyForDirection(dir)
{
    return dir = "Right" ? keyRight
         : dir = "Left" ? keyLeft
         : dir = "Up" ? keyUp
         : dir = "Down" ? keyDown
         : ""
}
