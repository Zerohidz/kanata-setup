# kanata'yi indirir, config.kbd ile ayni klasore kurar, oturum acilinca sessizce
# baslamasi icin Task Scheduler görevi olusturur.
# Calistir: PowerShell'i normal kullanici olarak ac, bu scripti calistir.
#   powershell -ExecutionPolicy Bypass -File install-kanata.ps1
#   ... install-kanata.ps1 -LinkConfig   # config.kbd kopyalanmaz, repodaki dosyadan okunur
#                                        # (git pull ile guncellenir; repo klasoru silinmemeli).
#                                        # ~/.dotfiles/install.ps1 bu sekilde cagirir.

param([switch]$LinkConfig)

$ErrorActionPreference = "Stop"

$installDir = "$env:LOCALAPPDATA\kanata"
New-Item -ItemType Directory -Force -Path $installDir | Out-Null

$release = Invoke-RestMethod -Uri "https://api.github.com/repos/jtroo/kanata/releases/latest"
$asset = $release.assets | Where-Object { $_.name -eq "windows-binaries-x64.zip" }
$zipPath = Join-Path $installDir "kanata-release.zip"
Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $zipPath

$extractDir = Join-Path $installDir "extract"
Expand-Archive -Path $zipPath -DestinationPath $extractDir -Force

# winIOv2 = varsayilan low-level-hook modu, surucu kurulumu gerektirmez (Interception degil).
# cmd_allowed OLMAYAN surumu kullan (config.kbd zaten danger-enable-cmd no diyor).
Copy-Item (Join-Path $extractDir "kanata_windows_gui_winIOv2_x64.exe") (Join-Path $installDir "kanata.exe") -Force
if ($LinkConfig) {
  $cfg = (Resolve-Path (Join-Path $PSScriptRoot "..\config.kbd")).Path
} else {
  $cfg = Join-Path $installDir "config.kbd"
  Copy-Item (Join-Path $PSScriptRoot "..\config.kbd") $cfg -Force
}
Remove-Item $zipPath, $extractDir -Recurse -Force

# Oturum acilinca sessizce (pencere gostermeden) baslatan Task Scheduler gorevi.
$taskName = "kanata"
$action = New-ScheduledTaskAction -Execute (Join-Path $installDir "kanata.exe") `
  -Argument "--cfg `"$cfg`" --nodelay --no-wait" `
  -WorkingDirectory $installDir
$trigger = New-ScheduledTaskTrigger -AtLogOn
$settings = New-ScheduledTaskSettingsSet -Hidden -ExecutionTimeLimit ([TimeSpan]::Zero)
# RunLevel Highest KOYMADIK: normal kullanici izniyle calisir. Admin gerektiren
# uygulamalarda (baska bir admin programina ctrl/esc göndermek gibi) kanata
# calismayabilir - o durumda görevi elle "Run with highest privileges" yapip
# admin PowerShell'den bu scripti tekrar calistir.
Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger `
  -Settings $settings -Force | Out-Null

Write-Host "Kuruldu: $installDir\kanata.exe (config: $cfg)"
Write-Host "Simdi baslatmak icin: Start-ScheduledTask -TaskName kanata"
Write-Host "Oturum acildikca otomatik baslayacak. Kaldirmak icin:"
Write-Host "  Unregister-ScheduledTask -TaskName kanata -Confirm:`$false"
