# PUSAN MART for Windows: one-step installer (card reader bridge + "PUSAN MART" desktop icon).
# Started by install.bat / install.cmd, or this one line (Win+R, paste, Enter):
#   powershell -NoProfile -ExecutionPolicy Bypass -c "[Net.ServicePointManager]::SecurityProtocol='Tls12';sv b 'https://smeag-estore.vercel.app/bridge';irm 'https://smeag-estore.vercel.app/bridge/install.ps1'|iex"
# Installs for the signed-in user only (no administrator needed) into %LOCALAPPDATA%\PusanMartBridge:
#   - the card reader bridge, started hidden at every sign-in and kept running (run-bridge.ps1 = runner.ps1),
#   - automatic updates: the runner fetches newer files from the site every 30 minutes (see runner.ps1),
#   - a "PUSAN MART" icon on the desktop and in the Start menu that opens the site in its own Edge window
#     (the screens themselves always come from the site, so they are always the newest version).
# Undo: uninstall.ps1 (same line with uninstall.ps1).
$ErrorActionPreference = 'Stop'
try {
  [Net.ServicePointManager]::SecurityProtocol = 'Tls12'
  if (-not $b) { $b = 'https://smeag-estore.vercel.app/bridge' }
  $b = $b.TrimEnd('/')
  $dir = Join-Path $env:LOCALAPPDATA 'PusanMartBridge'
  New-Item -ItemType Directory -Force -Path $dir | Out-Null
  Write-Host ('PUSAN MART: installing for ' + $env:USERNAME + '...')

  # Stop an older runner/bridge first so the new files can be swapped in.
  Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" |
    Where-Object { $_.CommandLine -like '*PusanMartBridge*' -and $_.ProcessId -ne $PID } |
    ForEach-Object { Stop-Process -Force -Id $_.ProcessId -ErrorAction SilentlyContinue }
  Start-Sleep -Seconds 1

  Invoke-WebRequest -UseBasicParsing "$b/acr122u-bridge.ps1" -OutFile (Join-Path $dir 'acr122u-bridge.ps1')
  Invoke-WebRequest -UseBasicParsing "$b/runner.ps1" -OutFile (Join-Path $dir 'run-bridge.ps1')
  try { Invoke-WebRequest -UseBasicParsing "$b/pusanmart.ico" -OutFile (Join-Path $dir 'pusanmart.ico') } catch { }
  Set-Content -Path (Join-Path $dir 'base.txt') -Value $b

  $runner = Join-Path $dir 'run-bridge.ps1'
  $cmd = 'powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "' + $runner + '"'
  Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -Name 'PusanMartBridge' -Value $cmd

  # An older manual setup (Startup shortcut to start-bridge.cmd) would open a second window: remove it.
  $old = Join-Path ([Environment]::GetFolderPath('Startup')) 'PUSAN MART card bridge.lnk'
  if (Test-Path $old) { Remove-Item -Force $old }

  # The runner makes the "PUSAN MART" icon (desktop + Start menu) on its first start: ask it to (re)make it.
  Remove-Item -Force -ErrorAction SilentlyContinue (Join-Path $dir 'shortcut.txt')

  Start-Process powershell.exe -WindowStyle Hidden -ArgumentList @('-NoProfile', '-WindowStyle', 'Hidden', '-ExecutionPolicy', 'Bypass', '-File', ('"' + $runner + '"'))
  $ok = $false
  for ($i = 0; $i -lt 30 -and -not $ok; $i++) {
    Start-Sleep -Seconds 1
    try { Invoke-WebRequest -UseBasicParsing -TimeoutSec 2 'http://127.0.0.1:47321/status' | Out-Null; $ok = $true } catch { }
  }
  if ($ok) {
    Write-Host 'Done. Use the PUSAN MART icon on the desktop. The card reader starts by itself and updates itself.' -ForegroundColor Green
    Start-Sleep -Seconds 4
  } else {
    Write-Host "Installed, but the card reader did not answer yet. Log: $dir\bridge.log" -ForegroundColor Yellow
    Start-Sleep -Seconds 15
  }
} catch {
  Write-Host ('Install failed: ' + $_.Exception.Message) -ForegroundColor Red
  Read-Host 'Press Enter to close'
}
