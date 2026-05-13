param(
    [string]$TaskName = "M365 PasswordNeverExpires Daily Check",
    [string]$ScriptPath = "C:\M365PasswordCheck\scripts\Check-M365PasswordNeverExpires.ps1",
    [string]$DailyTime = "08:00"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $ScriptPath)) {
    throw "Script not found: $ScriptPath"
}

$action = New-ScheduledTaskAction `
    -Execute "powershell.exe" `
    -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$ScriptPath`""

$trigger = New-ScheduledTaskTrigger `
    -Daily `
    -At $DailyTime

$principal = New-ScheduledTaskPrincipal `
    -UserId "SYSTEM" `
    -LogonType ServiceAccount `
    -RunLevel Highest

$settings = New-ScheduledTaskSettingsSet `
    -StartWhenAvailable `
    -AllowStartIfOnBatteries `
    -DontStopIfGoingOnBatteries `
    -ExecutionTimeLimit (New-TimeSpan -Minutes 10)

Register-ScheduledTask `
    -TaskName $TaskName `
    -Action $action `
    -Trigger $trigger `
    -Principal $principal `
    -Settings $settings `
    -Force

Write-Host "Scheduled task created:" -ForegroundColor Green
Write-Host $TaskName
Write-Host ""
Write-Host "Daily run time:"
Write-Host $DailyTime -ForegroundColor Cyan
