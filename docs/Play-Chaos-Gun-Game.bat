@echo off
rem Updates Chaos Gun Game from GitHub, then opens Plutonium.
set "SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$f = Get-Content -LiteralPath $env:SELF -Raw; iex $f.Substring($f.IndexOf('#PS#' + 'START'))"
exit /b
#PS#START
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$pluto  = Join-Path $env:LOCALAPPDATA 'Plutonium'
$t6     = Join-Path $pluto 'storage\t6'
$mod    = Join-Path $t6 'mods\chaos_gun_game'
$stamp  = Join-Path $t6 'chaos_gun_game_version.txt'
$old    = Join-Path $t6 'chaos_gun_game_old'
$tmp    = Join-Path $env:TEMP 'cgg_update'
$problem = $false

try {
    if (-not (Test-Path $t6)) { throw 'Plutonium was not found. Install it and start Black Ops II once first.' }
    if (Get-Process 'plutonium-bootstrapper-win32' -ErrorAction SilentlyContinue) { throw 'The game is already running. Close it, then run this again.' }

    Write-Host 'Checking for a new version of Chaos Gun Game...'
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $rel = Invoke-RestMethod 'https://api.github.com/repos/AKkingStudio/ChaosGunGame-BO2/releases/latest' -UseBasicParsing
    $asset = $rel.assets | Where-Object { $_.name -match '^ChaosGunGame-v[0-9.]+\.zip$' } | Select-Object -First 1
    if (-not $asset) { throw 'No download was found on GitHub.' }
    $new = "$($asset.name) $($asset.id)"

    if ((Test-Path "$mod\mod.ff") -and (Test-Path $stamp) -and ((Get-Content $stamp -Raw).Trim() -eq $new)) {
        Write-Host "You're up to date!" -ForegroundColor Green
    } else {
        Write-Host "Downloading $($asset.name) (about 30 MB)..."
        if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }
        New-Item $tmp -ItemType Directory | Out-Null
        Invoke-WebRequest $asset.browser_download_url -OutFile "$tmp\mod.zip" -UseBasicParsing
        if ((Get-Item "$tmp\mod.zip").Length -ne $asset.size) { throw 'The download was incomplete.' }
        Expand-Archive "$tmp\mod.zip" "$tmp\out"
        $src = "$tmp\out\chaos_gun_game"
        if (-not ((Test-Path "$src\mod.ff") -and (Test-Path "$src\scripts\mp\chaos_gun_game.gsc"))) { throw 'The download did not contain the mod.' }

        New-Item (Join-Path $t6 'mods') -ItemType Directory -Force | Out-Null
        if (Test-Path $old) { Remove-Item $old -Recurse -Force }
        if (Test-Path $mod) { Move-Item $mod $old }
        try { Move-Item $src $mod }
        catch { if (Test-Path $old) { Move-Item $old $mod }; throw }
        Set-Content $stamp $new
        Write-Host 'Installed the newest version!' -ForegroundColor Green
    }
}
catch {
    $problem = $true
    Write-Host "Could not update: $($_.Exception.Message)" -ForegroundColor Yellow
}

if ($problem) { Read-Host 'Press Enter to open Plutonium anyway' | Out-Null }
$launcher = Join-Path $pluto 'bin\plutonium-launcher-win32.exe'
if (Test-Path $launcher) { Start-Process $launcher -WorkingDirectory $pluto }
else { Read-Host 'Plutonium launcher not found. Open it yourself. Press Enter to close' | Out-Null }
