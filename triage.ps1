# triage.ps1 — the four-question OS triage pass for Chapter 2 (Windows).
# Asks the OS its own four questions: CPU, memory, storage, services.
# Read-only and safe.   Run:   pwsh code/triage.ps1
# (Works in Windows PowerShell 5.1 and PowerShell 7+.)

function Section($t) { Write-Host "`n=== $t ===" -ForegroundColor Cyan }

Section "1. CPU - top processes by CPU time"
$cores = (Get-CimInstance Win32_ComputerSystem).NumberOfLogicalProcessors
Write-Host "logical processors: $cores"
Get-Process | Sort-Object CPU -Descending | Select-Object -First 8 `
  Name, Id, CPU, @{N='WS(MB)';E={[math]::Round($_.WorkingSet64/1MB)}} |
  Format-Table -AutoSize

Section "2. MEMORY - usage and top RSS (WorkingSet) consumers"
$os = Get-CimInstance Win32_OperatingSystem
$totalMB = [math]::Round($os.TotalVisibleMemorySize/1KB)
$freeMB  = [math]::Round($os.FreePhysicalMemory/1KB)
Write-Host "RAM total: $totalMB MB   free: $freeMB MB   used: $($totalMB-$freeMB) MB"
Get-Process | Sort-Object WorkingSet64 -Descending | Select-Object -First 8 `
  Name, Id, @{N='WS(MB)';E={[math]::Round($_.WorkingSet64/1MB)}} |
  Format-Table -AutoSize

Section "3. STORAGE - per-volume free space (low free = pressure)"
Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" |
  Select-Object DeviceID,
    @{N='Size(GB)';E={[math]::Round($_.Size/1GB)}},
    @{N='Free(GB)';E={[math]::Round($_.FreeSpace/1GB)}},
    @{N='Free%';E={[math]::Round(($_.FreeSpace/$_.Size)*100)}} |
  Format-Table -AutoSize

Section "4. SERVICES - anything stopped that should be running?"
# The Service Control Manager logs failures to the System event log (Level 2 = Error).
Get-Service | Where-Object { $_.StartType -eq 'Automatic' -and $_.Status -ne 'Running' } |
  Select-Object Status, Name, DisplayName | Format-Table -AutoSize
Write-Host "-- last 5 System-log errors (the SCM writes service deaths here) --"
try {
  Get-WinEvent -FilterHashtable @{LogName='System'; Level=2} -MaxEvents 5 |
    Select-Object TimeCreated, Id, ProviderName | Format-Table -AutoSize
} catch { Write-Host "(no recent System errors, or insufficient rights)" }

Write-Host "`nDone. Four questions answered. Now read the app log."
