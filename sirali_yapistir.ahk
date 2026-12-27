#Requires AutoHotkey v2.0
#SingleInstance Force
#MaxThreadsBuffer True

; F8: sıralı modu aç/kapat (her seferinde liste sıfırlanır)
global queue := []
global active := false
global busy := false
global lastCopy := 0
global lastCut := 0

OnClipboardChange(SaveCopy)

F8:: {
    global active, queue
    active := !active
    queue := []
    Notify(active ? "Sıralı mod AÇIK" : "Sıralı mod KAPALI")
}

; Kesilenler (Ctrl+X) sıraya girmez
~^x:: {
    global lastCut := A_TickCount
}
~^c:: {
    global lastCut := 0
}

SaveCopy(type) {
    global queue, lastCopy
    if (!active || busy || type = 0)
        return
    if (lastCut && A_TickCount - lastCut < 1000)
        return
    ; Bazı programlar tek kopyalamada panoyu iki kez günceller
    if (A_TickCount - lastCopy < 300)
        return
    lastCopy := A_TickCount
    queue.Push(ClipboardAll())   ; metin, görsel, biçim: hepsi
    Notify("Kopyalandı (" queue.Length ". sırada)")
}

#HotIf active && queue.Length > 0
$^v:: {
    global busy, queue
    if (queue.Length = 0) {
        Send "^v"
        return
    }
    busy := true
    A_Clipboard := queue.RemoveAt(1)
    Sleep 100
    Send "^v"
    Sleep 300                    ; program yapıştırmayı bitirsin
    busy := false
    KeyWait "v"                  ; basılı tutunca hepsini dökmesin
    Notify("Kalan: " queue.Length)
}
#HotIf

Notify(msg) {
    ToolTip msg
    SetTimer () => ToolTip(), -1200
}
