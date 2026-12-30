#Requires AutoHotkey v2.0
#SingleInstance Force
; ============================================================
;  مترجمي — Ctrl+C+C
;  حدد أي كلام في أي برنامج، اضغط Ctrl+C مرتين ورا بعض،
;  المترجم يفتح ويترجم الكلام اللي حددته.
;  لو المترجم مفتوح بالفعل، بيروح له ويترجم اللي نسخته.
;  للإيقاف: كليك يمين على أيقونة H جنب الساعة ← Exit
; ============================================================

APP := "https://ziadreda-study.github.io/motargem/"
GAP := 700          ; مدة اعتبار الضغطتين "ضغطة مزدوجة" (مللي ثانية)
MAXLEN := 1200      ; أقصى طول كلام يدخل في اللينك (أطول من كده بيروح بالكليبورد)
MAXURL := 12000     ; أقصى طول للينك نفسه بعد الترميز
WINTITLE := "مترجمي"

SetTitleMatchMode(2)   ; مطابقة جزء من عنوان النافذة

lastCopy := 0

A_TrayMenu.Delete()
A_TrayMenu.Add("افتح المترجم", (*) => Run(APP))
A_TrayMenu.Add("طريقة الاستخدام", (*) => MsgBox("حدد أي كلام في أي برنامج، واضغط Ctrl+C مرتين ورا بعض.`n`nللإيقاف: كليك يمين على أيقونة H دي ← Exit", "مترجمي", 0x40))
A_TrayMenu.Add("خروج", (*) => ExitApp())

TrayTip("حدد أي كلام واضغط Ctrl+C مرتين", "مترجمي شغال")

~^c:: {
    global lastCopy
    t := A_TickCount
    if (lastCopy && (t - lastCopy) <= GAP) {
        lastCopy := 0
        SetTimer(OpenTranslator, -150)
    } else {
        lastCopy := t
    }
}

OpenTranslator() {
    global APP, MAXLEN, MAXURL, WINTITLE
    txt := A_Clipboard
    if (txt = "")
        return
    txt := Trim(txt, " `t`r`n")

    ; نافذة المترجم مفتوحة؟ روح لها — البرنامج بيقرا اللي في الكليبورد لوحده لما ياخد التركيز
    if WinExist(WINTITLE) {
        WinActivate(WINTITLE)
        return
    }

    ; النص بيدخل في اللينك بس لو قصير. الطويل بيتساب في الكليبورد،
    ; والبرنامج بيقراه لوحده أول ما يفتح.
    if (StrLen(txt) > MAXLEN) {
        OpenApp(APP)
        return
    }
    enc := Enc(txt)
    if (StrLen(enc) > MAXURL) {
        OpenApp(APP)
        return
    }
    OpenApp(APP "#t=" . enc)
}

OpenApp(url) {
    exe := FindBrowser()
    if (exe)
        Run('"' exe '" --app="' url '"')
    else
        Run(url)
}

FindBrowser() {
    paths := []
    paths.Push(A_ProgramFiles "\Google\Chrome\Application\chrome.exe")
    pf86 := EnvGet("ProgramFiles(x86)")
    if (pf86)
        paths.Push(pf86 "\Google\Chrome\Application\chrome.exe")
    paths.Push(A_LocalAppData "\Google\Chrome\Application\chrome.exe")
    paths.Push(A_ProgramFiles "\Microsoft\Edge\Application\msedge.exe")
    if (pf86)
        paths.Push(pf86 "\Microsoft\Edge\Application\msedge.exe")
    for p in paths {
        if (p && FileExist(p))
            return p
    }
    return ""
}

Enc(s) {
    buf := Buffer(StrPut(s, "UTF-8"))
    StrPut(s, buf, "UTF-8")
    out := ""
    Loop buf.Size - 1 {
        b := NumGet(buf, A_Index - 1, "UChar")
        if ((b >= 0x30 && b <= 0x39) || (b >= 0x41 && b <= 0x5A) || (b >= 0x61 && b <= 0x7A) || b = 0x2D || b = 0x2E || b = 0x5F || b = 0x7E)
            out .= Chr(b)
        else
            out .= Format("%{:02X}", b)
    }
    return out
}
