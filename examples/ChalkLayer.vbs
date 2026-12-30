Dim APP, MODULES, ROOT, HIDE
Dim shell, env, folder, runCmd, cmdLine, style, rc, i, arg
' .NET 8 app: silent launcher config. Put this file next to the exe.
' MODULES=dotnet8 auto-loads PlugLaunch\dotnet8 or
' PlugLaunch\runtimes\dotnet8, whichever exists (flat wins).

' ===== Edit only these four lines =====
APP = "ChalkLayer.exe"
MODULES = "dotnet8"
ROOT = "..\"
HIDE = 1

' ===== Do not edit below =====
' ROOT = relative path from this folder back to the portable root
' (the folder containing PlugLaunch\). Examples:
'   app folder next to PlugLaunch\ : ROOT = "..\"
'   config in the portable root    : ROOT = ".\"
'   app two levels deep            : ROOT = "..\..\"
' HIDE = 1 silent (no window), HIDE = 0 show window (for debugging).
folder = Left(WScript.ScriptFullName, InStrRev(WScript.ScriptFullName, "\"))
If Right(ROOT, 1) <> "\" Then ROOT = ROOT & "\"
runCmd = folder & ROOT & "PlugLaunch\run.cmd"
Set shell = CreateObject("WScript.Shell")
Set env = shell.Environment("Process")
env("APP") = APP
env("MODULES") = MODULES
env("CONFIG_DIR") = folder
If HIDE = 1 Then
    env("PLUGLAUNCH_SILENT") = "1"
    style = 0
Else
    style = 1
End If
cmdLine = "cmd /c """ & runCmd & """"
For i = 0 To WScript.Arguments.Count - 1
    arg = Replace(WScript.Arguments(i), """", """""")
    cmdLine = cmdLine & " """ & arg & """"
Next
rc = shell.Run(cmdLine, style, True)
If rc <> 0 Then
    MsgBox "PlugLaunch failed to start " & APP & "." & vbCrLf & _
        "Set HIDE = 0 in this file and run again to see the error.", _
        vbExclamation, "PlugLaunch"
End If
