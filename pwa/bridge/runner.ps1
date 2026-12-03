# PUSANMART-RUNNER-V2
# PUSAN MART card reader: keeps the bridge running and up to date (Windows).
# install.ps1 saves this file as %LOCALAPPDATA%\PusanMartBridge\run-bridge.ps1 and starts it hidden at every
# sign-in (HKCU Run key). It
#   - starts acr122u-bridge.ps1 hidden and restarts it within seconds if it stops,
#   - every 30 minutes downloads the newest acr122u-bridge.ps1, runner.ps1 and icon from the site and,
#     when one changed, swaps it in by itself (bridge restarted, or this runner hands over to the new one).
# Nothing has to be reinstalled after a deploy. Offline it keeps using the files it has.
$ErrorActionPreference = 'Continue'
$dir = $PSScriptRoot
$m = New-Object System.Threading.Mutex($false, 'Local\PusanMartBridgeRunner')
$own = $false
try { $own = $m.WaitOne(15000) } catch [System.Threading.AbandonedMutexException] { $own = $true }
if (-not $own) { exit }

[Net.ServicePointManager]::SecurityProtocol = 'Tls12'
$base = 'https://smeag-estore.vercel.app/bridge'
$baseFile = Join-Path $dir 'base.txt'
if (Test-Path $baseFile) { $t = (Get-Content -Raw $baseFile).Trim(); if ($t) { $base = $t } }
$bridge = Join-Path $dir 'acr122u-bridge.ps1'
$self = Join-Path $dir 'run-bridge.ps1'
$log = Join-Path $dir 'bridge.log'

function Write-Log($msg) { try { Add-Content -Path (Join-Path $dir 'runner.log') -Value ((Get-Date -Format s) + ' ' + $msg) } catch { } }

# Download $name into $dest when the site has a different, sane copy. Returns $true when $dest changed.
function Update-File($name, $dest, $minBytes) {
  $tmp = "$dest.new"
  try {
    Invoke-WebRequest -UseBasicParsing -TimeoutSec 30 "$base/$name" -OutFile $tmp -ErrorAction Stop
    if ((Get-Item $tmp).Length -lt $minBytes) { throw "too small" }
    if ((Test-Path $dest) -and (Get-FileHash $tmp).Hash -eq (Get-FileHash $dest).Hash) { Remove-Item -Force $tmp; return $false }
    Move-Item -Force $tmp $dest
    Write-Log "updated $name"
    return $true
  } catch {
    Remove-Item -Force -ErrorAction SilentlyContinue $tmp
    return $false
  }
}

function Test-Bridge {
  try { Invoke-WebRequest -UseBasicParsing -TimeoutSec 2 'http://127.0.0.1:47321/status' -ErrorAction Stop | Out-Null; return $true } catch { return $false }
}

function Stop-Bridge {
  Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" |
    Where-Object { $_.CommandLine -like '*acr122u-bridge.ps1*' -and $_.CommandLine -like '*PusanMartBridge*' } |
    ForEach-Object { Stop-Process -Force -Id $_.ProcessId -ErrorAction SilentlyContinue }
}

function Start-Bridge {
  if ((Test-Path $log) -and (Get-Item $log).Length -gt 1MB) { Remove-Item -ErrorAction SilentlyContinue $log }
  # Through a hidden cmd so the bridge's console output lands in bridge.log.
  $line = '/c "powershell.exe -NoProfile -ExecutionPolicy Bypass -File "' + $bridge + '" >> "' + $log + '" 2>&1"'
  Start-Process cmd.exe -WindowStyle Hidden -ArgumentList $line | Out-Null
}

# Returns $true when this runner should hand over to a newer copy of itself.
function Update-All {
  if (Update-File 'acr122u-bridge.ps1' $bridge 1000) { Stop-Bridge }
  Update-File 'pusanmart.ico' (Join-Path $dir 'pusanmart.ico') 1000 | Out-Null
  return (Update-File 'runner.ps1' $self 1000)
}

# PCs upgraded from the old runner never ran the new install.ps1: give them the PUSAN MART icon once
# (shortcut.txt marks it done, so an icon the user deleted does not come back).
function Add-Shortcut {
  $flag = Join-Path $dir 'shortcut.txt'
  if (Test-Path $flag) { return }
  try {
    $site = $base -replace '/bridge$', ''
    $browser = @(
      (Join-Path ${env:ProgramFiles(x86)} 'Microsoft\Edge\Application\msedge.exe'),
      (Join-Path $env:ProgramFiles 'Microsoft\Edge\Application\msedge.exe'),
      (Join-Path $env:ProgramFiles 'Google\Chrome\Application\chrome.exe'),
      (Join-Path ${env:ProgramFiles(x86)} 'Google\Chrome\Application\chrome.exe'),
      (Join-Path $env:LOCALAPPDATA 'Google\Chrome\Application\chrome.exe')
    ) | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
    if (-not $browser) { return }
    $ico = Join-Path $dir 'pusanmart.ico'
    if (-not (Test-Path $ico)) { Update-File 'pusanmart.ico' $ico 1000 | Out-Null }
    $ws = New-Object -ComObject WScript.Shell
    foreach ($folder in @([Environment]::GetFolderPath('Desktop'), [Environment]::GetFolderPath('Programs'))) {
      $lnk = $ws.CreateShortcut((Join-Path $folder 'PUSAN MART.lnk'))
      $lnk.TargetPath = $browser
      $lnk.Arguments = '--app=' + $site + '/'
      $lnk.Description = 'PUSAN MART'
      if (Test-Path $ico) { $lnk.IconLocation = $ico + ',0' }
      $lnk.Save()
    }
    Set-Content -Path $flag -Value (Get-Date -Format s)
    Write-Log 'made PUSAN MART icon'
  } catch { Write-Log ('icon failed: ' + $_.Exception.Message) }
}
Add-Shortcut

$next = Get-Date
while ($true) {
  if ((Get-Date) -ge $next) {
    $next = (Get-Date).AddMinutes(30)
    if (Update-All) {
      # The new runner waits for this one's lock, then carries on (the bridge keeps running meanwhile).
      Start-Process powershell.exe -WindowStyle Hidden -ArgumentList @('-NoProfile', '-WindowStyle', 'Hidden', '-ExecutionPolicy', 'Bypass', '-File', ('"' + $self + '"')) | Out-Null
      $m.ReleaseMutex()
      exit
    }
  }
  if ((Test-Path $bridge) -and -not (Test-Bridge)) {
    Start-Bridge
    for ($i = 0; $i -lt 30 -and -not (Test-Bridge); $i++) { Start-Sleep -Seconds 1 }
  }
  Start-Sleep -Seconds 5
}
