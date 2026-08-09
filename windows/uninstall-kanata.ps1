# windows/install-kanata.ps1'in tersi: Task Scheduler gorevini ve kurulum klasorunu kaldirir.
# Calistir: powershell -ExecutionPolicy Bypass -File uninstall-kanata.ps1

$taskName = "kanata"
$installDir = "$env:LOCALAPPDATA\kanata"

$task = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
if ($task) {
  Stop-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
  Unregister-ScheduledTask -TaskName $taskName -Confirm:$false
  Write-Host "Task Scheduler gorevi kaldirildi: $taskName"
} else {
  Write-Host "Task Scheduler gorevi zaten yok: $taskName"
}

Get-Process kanata* -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue

if (Test-Path $installDir) {
  Remove-Item $installDir -Recurse -Force
  Write-Host "Kurulum klasoru silindi: $installDir"
}

Write-Host "Tamam. kanata kaldirildi."
