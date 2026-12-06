#Requires AutoHotkey v2.0
#SingleInstance Force

; ============================================================================
; Mouse & Keyboard Control Script for Zelda: Breath of the Wild (Cemu)
; ============================================================================
; HOOK-FREE VERSION - uses polling (GetKeyState) instead of input hooks
; so Cemu never crashes.
;
; CONTROLS (Paired with BotW_QWERTY_MouseKeyboard-v2.xml):
; - F1 Key        : Lock / Unlock mouse cursor (Toggle for menus)
; - Mouse Move    : Camera (Right Stick: U, I, O, P)
; - Left Click    : Attack / Bow Fire (Y button -> L)
; - Right Click   : Shield / Lock-On / Bow Aim (ZL button -> LCtrl)
; - Middle Click  : Rune / Special Ability (L button -> 1)
; - WASD          : Move Link (Left Stick)
; - Space         : Jump / Paraglider (X button)
; - Left Shift    : Sprint / Cancel / Back (B button)
; - E Key         : Interact / Pick Up / Confirm (A button)
; - R Key         : Throw Weapon / Secondary Ability (R button)
; - F Key         : Open Inventory / Pause Menu (+ button)
; - Tab Key       : Open Sheikah Slate Map (- button -> M)
; - V Key         : Crouch / Sneak (Left Stick Click -> C)
; - Arrow Keys    : D-Pad (Up/Down/Left/Right for Quick-Select & Whistle)
; - PgUp / PgDn   : Zoom In / Zoom Out (Up/Down Arrow keys)
; ============================================================================

SendMode "Input"
SetKeyDelay -1, -1
SetMouseDelay -1
InstallKeybdHook false
InstallMouseHook false

; === MOUSE SENSITIVITY & DPI TUNING ===
; Adjust 'r' based on your mouse DPI so camera panning feels smooth and loose:
;   - 400 - 800 DPI  -> r := 45 to 60
;   - 1000 - 1600 DPI -> r := 90 to 120
;   - 2400 - 3200+ DPI -> r := 140 to 180
global r := 100
global k := 0.005       ; Deadzone (lower = more responsive to tiny movements)
global nnp := 0.85      ; Response curve (<1.0 = looser, faster response at small movements)
global threshold := 1   ; Directional activation threshold (lower = smoother diagonals)

; Global state
global holdTimer := Map()
global keys := Map("Up", false, "Down", false, "Left", false, "Right", false)
global isPaused := false
global cursorHidden := false

; Button polling states
global prevF1Key := false
global prevLButton := false
global prevRButton := false
global prevMButton := false
global prevVKey := false
global prevTabKey := false
global prevPgUp := false
global prevPgDn := false

; Toggle key to lock/unlock mouse
global togglePauseKey := "F1"

; Camera directions (Right Stick in Cemu)
global keyRight := "p"
global keyLeft := "o"
global keyUp := "u"
global keyDown := "i"

; Mouse button mappings (Matches BotW_QWERTY_MouseKeyboard-v2.xml)
global mouseLeftKey := "l"      ; Y button (Attack / Shoot Bow)
global mouseRightKey := "LCtrl" ; ZL button (Shield / Target / Aim)
global mouseMiddleKey := "1"    ; L button (Use Rune)

; Extra keyboard mappings (Fixed: Crouch uses 'c' instead of 'p' to avoid Right-Camera conflict)
global crouchKey := "c"         ; Left Stick Click (Crouch -> C)
global sheikahTabletKey := "m"  ; Minus (-) button (Sheikah Slate Map)
global zoomInKey := "Up"        ; D-Pad Up
global zoomOutKey := "Down"     ; D-Pad Down

; Axis inversion (0 = normal, 1 = inverted)
global invertedX := 0
global invertedY := 0
global pmX := invertedX ? -1 : 1
global pmY := invertedY ? -1 : 1

; Restore cursor automatically if script exits
OnExit(RestoreCursorOnExit)

; Single main loop timer (16ms ~ 60Hz)
SetTimer(MainLoop, 16)

; ==== MAIN LOOP (POLLING) ====

MainLoop()
{
    global isPaused, prevF1Key, togglePauseKey
    global prevLButton, prevRButton, prevMButton, prevVKey, prevTabKey
    global prevPgUp, prevPgDn
    global mouseLeftKey, mouseRightKey, mouseMiddleKey
    global crouchKey, sheikahTabletKey, zoomInKey, zoomOutKey

    ; Check if Cemu is the active window
    hwnd := 0
    try {
        hwnd := WinExist("ahk_exe Cemu.exe")
        if (!hwnd || !WinActive("ahk_id " hwnd))
        {
            ReleaseAll()
            UnlockAndShowCursor()
            return
        }
    } catch {
        UnlockAndShowCursor()
        return
    }

    ; === Toggle Lock / Unlock with F1 ===
    curF1Key := GetKeyState(togglePauseKey, "P") || (DllCall("GetAsyncKeyState", "Int", 0x70, "Short") & 0x8000)
    if (curF1Key && !prevF1Key)
    {
        isPaused := !isPaused
        if (isPaused)
        {
            ReleaseAll()
            UnlockAndShowCursor()
        }
        else
        {
            WinGetPos(&winX, &winY, &winW, &winH, "ahk_id " hwnd)
            DllCall("SetCursorPos", "Int", winX + (winW // 2), "Int", winY + (winH // 2))
        }
    }
    prevF1Key := curF1Key

    ; If unlocked/paused, keep cursor free and visible
    if (isPaused)
    {
        UnlockAndShowCursor()
        return
    }

    ; Lock cursor inside Cemu window and hide pointer
    WinGetPos(&winX, &winY, &winW, &winH, "ahk_id " hwnd)
    centerX := winX + (winW // 2)
    centerY := winY + (winH // 2)
    LockAndHideCursor(winX, winY, winW, winH)

    ; === Camera Movement ===
    mouse2joystick(r, 0, centerX, centerY)

    ; Release camera direction keys if movement stops
    for dir, time in holdTimer
    {
        if keys[dir] && (A_TickCount - time > 100)
        {
            Release(dir, getKeyForDirection(dir))
            holdTimer.Delete(dir)
        }
    }

    ; === Mouse & Extra Key Polling ===

    ; Left Click -> Attack (Y)
    curLButton := GetKeyState("LButton", "P")
    if (curLButton && !prevLButton)
        SendInput("{" mouseLeftKey " down}")
    else if (!curLButton && prevLButton)
        SendInput("{" mouseLeftKey " up}")
    prevLButton := curLButton

    ; Right Click -> Shield / Aim (ZL)
    curRButton := GetKeyState("RButton", "P")
    if (curRButton && !prevRButton)
        SendInput("{" mouseRightKey " down}")
    else if (!curRButton && prevRButton)
        SendInput("{" mouseRightKey " up}")
    prevRButton := curRButton

    ; Middle Click -> Rune (L)
    curMButton := GetKeyState("MButton", "P")
    if (curMButton && !prevMButton)
        SendInput("{" mouseMiddleKey " down}")
    else if (!curMButton && prevMButton)
        SendInput("{" mouseMiddleKey " up}")
    prevMButton := curMButton

    ; V Key -> Crouch (C -> Left Stick Click)
    curVKey := GetKeyState("v", "P")
    if (curVKey && !prevVKey)
        SendInput("{" crouchKey " down}")
    else if (!curVKey && prevVKey)
        SendInput("{" crouchKey " up}")
    prevVKey := curVKey

    ; Tab Key -> Sheikah Slate Map (-)
    curTabKey := GetKeyState("Tab", "P")
    if (curTabKey && !prevTabKey)
        SendInput("{" sheikahTabletKey " down}")
    else if (!curTabKey && prevTabKey)
        SendInput("{" sheikahTabletKey " up}")
    prevTabKey := curTabKey

    ; PgUp -> Zoom In (D-Pad Up)
    curPgUp := GetKeyState("PgUp", "P")
    if (curPgUp && !prevPgUp)
        SendInput("{" zoomInKey " down}")
    else if (!curPgUp && prevPgUp)
        SendInput("{" zoomInKey " up}")
    prevPgUp := curPgUp

    ; PgDn -> Zoom Out (D-Pad Down)
    curPgDn := GetKeyState("PgDn", "P")
    if (curPgDn && !prevPgDn)
        SendInput("{" zoomOutKey " down}")
    else if (!curPgDn && prevPgDn)
        SendInput("{" zoomOutKey " up}")
    prevPgDn := curPgDn
}

; ==== CURSOR LOCK & VISIBILITY ====

LockAndHideCursor(X, Y, W, H)
{
    global cursorHidden
    RECT := Buffer(16, 0)
    NumPut("Int", X, RECT, 0)
    NumPut("Int", Y, RECT, 4)
    NumPut("Int", X + W, RECT, 8)
    NumPut("Int", Y + H, RECT, 12)
    DllCall("ClipCursor", "Ptr", RECT)

    if (!cursorHidden)
    {
        SetBlankCursor()
        cursorHidden := true
    }
}

UnlockAndShowCursor()
{
    global cursorHidden
    DllCall("ClipCursor", "Ptr", 0)
    if (cursorHidden)
    {
        DllCall("SystemParametersInfo", "UInt", 0x0057, "UInt", 0, "Ptr", 0, "UInt", 0)
        cursorHidden := false
    }
}

SetBlankCursor()
{
    AndMask := Buffer(128, 0xFF)
    XorMask := Buffer(128, 0x00)
    for cursorID in [32512, 32513, 32514, 32515, 32516, 32642, 32643, 32644, 32645, 32646, 32648, 32649, 32650]
    {
        hCursor := DllCall("CreateCursor", "Ptr", 0, "Int", 0, "Int", 0, "Int", 32, "Int", 32, "Ptr", AndMask, "Ptr", XorMask, "Ptr")
        if (hCursor)
            DllCall("SetSystemCursor", "Ptr", hCursor, "UInt", cursorID)
    }
}

RestoreCursorOnExit(*)
{
    UnlockAndShowCursor()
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

; ==== UTILS ====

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

ReleaseAll()
{
    global prevLButton, prevRButton, prevMButton, prevVKey, prevTabKey, prevPgUp, prevPgDn
    global mouseLeftKey, mouseRightKey, mouseMiddleKey, crouchKey, sheikahTabletKey, zoomInKey, zoomOutKey

    for dir, key in keys
    {
        Release(dir, getKeyForDirection(dir))
    }

    if (prevLButton)
    {
        SendInput("{" mouseLeftKey " up}")
        prevLButton := false
    }
    if (prevRButton)
    {
        SendInput("{" mouseRightKey " up}")
        prevRButton := false
    }
    if (prevMButton)
    {
        SendInput("{" mouseMiddleKey " up}")
        prevMButton := false
    }
    if (prevVKey)
    {
        SendInput("{" crouchKey " up}")
        prevVKey := false
    }
    if (prevTabKey)
    {
        SendInput("{" sheikahTabletKey " up}")
        prevTabKey := false
    }
    if (prevPgUp)
    {
        SendInput("{" zoomInKey " up}")
        prevPgUp := false
    }
    if (prevPgDn)
    {
        SendInput("{" zoomOutKey " up}")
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
