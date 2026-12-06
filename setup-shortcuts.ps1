# One-time setup for Windows: makes the short commands `felix` and `godot` work in every new
# PowerShell or Command Prompt window, so nobody has to type the full paths or Set-Alias again.
#
# Run it ONCE, after Step 1c (the trainer must be built), from the folder this file is in:
#
#   powershell -ExecutionPolicy Bypass -File .\setup-shortcuts.ps1
#
# "-ExecutionPolicy Bypass" only lets this one script run; it changes no Windows setting.
# Options:
#   -GodotPath "C:\...\Godot_v4.7.2-stable_win64_console.exe"   if Godot isn't found by itself
#   -FelixRoot "D:\FELIX-AI"                                       if FELIX-AI isn't in your user folder
#
# What it does:
#   1. creates the folder FELIX-AI\bin with two tiny launchers, felix.cmd and godot.cmd
#   2. adds FELIX-AI\bin to YOUR user's PATH (not the whole computer's), once
# To undo: delete FELIX-AI\bin and remove it from Path in "Edit environment variables for your account".

param(
    [string]$GodotPath = "",
    [string]$FelixRoot = "$HOME\FELIX-AI"
)

$ErrorActionPreference = "Stop"

# 1. The trainer must already be built (Step 1c).
$agent = Join-Path $FelixRoot "felix\build\felix_agent.exe"
if (-not (Test-Path $agent)) {
    Write-Host "Can't find $agent" -ForegroundColor Red
    Write-Host "Build the trainer first (Step 1c), or tell this script where FELIX-AI is: -FelixRoot <folder>"
    exit 1
}

# 2. Find the console version of Godot 4.7.
if (-not $GodotPath) {
    $found = Get-ChildItem -Path "$HOME\Downloads", "$HOME\Desktop", "$HOME\Documents", "C:\Godot" `
        -Filter "Godot_v4.7*_win64_console.exe" -Recurse -Depth 3 -ErrorAction SilentlyContinue |
        Select-Object -First 1
    if ($found) {
        $GodotPath = $found.FullName
        Write-Host "Found Godot: $GodotPath"
    } else {
        $GodotPath = Read-Host "Paste the full path to Godot_v4.7..._win64_console.exe"
    }
}
$GodotPath = $GodotPath.Trim().Trim('"')
if (-not (Test-Path $GodotPath)) {
    Write-Host "Godot not found at: $GodotPath" -ForegroundColor Red
    exit 1
}
if ($GodotPath -notlike "*_console.exe") {
    Write-Host "Note: use the Godot file ending in _console.exe, so results show in PowerShell." -ForegroundColor Yellow
}

# 3. Write the two launchers into FELIX-AI\bin.
$bin = Join-Path $FelixRoot "bin"
New-Item -ItemType Directory -Force -Path $bin | Out-Null
# felix.cmd finds felix_agent.exe relative to its own folder (%~dp0 = the folder of felix.cmd).
Set-Content -Path (Join-Path $bin "felix.cmd") -Value '@"%~dp0..\felix\build\felix_agent.exe" %*' -Encoding Ascii
Set-Content -Path (Join-Path $bin "godot.cmd") -Value ('@"' + $GodotPath + '" %*') -Encoding Default

# 4. Add FELIX-AI\bin to this user's PATH, once.
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
if (-not $userPath) { $userPath = "" }
# @( ) keeps this a list even when PATH has only one entry; otherwise "+" below would glue two paths into one.
$parts = @($userPath -split ";" | Where-Object { $_ -ne "" })
if ($parts -notcontains $bin) {
    [Environment]::SetEnvironmentVariable("Path", (($parts + $bin) -join ";"), "User")
    Write-Host "Added $bin to your PATH."
} else {
    Write-Host "$bin is already on your PATH."
}

Write-Host ""
Write-Host "Done. Close this window, open a new PowerShell window, and try:" -ForegroundColor Green
Write-Host "  godot --version"
Write-Host "  felix --help"
