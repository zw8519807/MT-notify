' ASCII-ONLY VBS launcher: runs the toast script with a fully hidden window
' (powershell -WindowStyle Hidden still flashes a console; wscript does not).
' The shortcut "DSH Notify.lnk" points to this file via wscript.exe.
Set fso = CreateObject("Scripting.FileSystemObject")
scriptDir = fso.GetParentFolderName(WScript.ScriptFullName)
Set sh = CreateObject("WScript.Shell")
sh.Run "powershell.exe -NoProfile -ExecutionPolicy Bypass -File """ & scriptDir & "\dsh_toast.ps1""", 0, False
