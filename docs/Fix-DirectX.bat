@echo off
title DirectX fixer
rem Repairs damaged or missing old DirectX files (the "Bad Image ... XINPUT1_3.dll" error).
rem It only downloads Microsoft's own installer, from microsoft.com, and checks its signature.
set "SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$f = Get-Content -LiteralPath $env:SELF -Raw; iex $f.Substring($f.IndexOf('#PS#' + 'START'))"
exit /b
#PS#START
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$url   = 'https://download.microsoft.com/download/8/4/a/84a35bf1-dafe-4ae8-82af-ad2ae20b6b14/directx_Jun2010_redist.exe'
$names = 'xinput1_3.dll', 'd3dx9_43.dll', 'd3dx11_43.dll', 'D3DCompiler_43.dll', 'XAudio2_7.dll', 'X3DAudio1_7.dll', 'XAPOFX1_5.dll'
$win   = $env:windir

# Changing files of Windows needs administrator rights
$me = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $me.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'Windows will ask for permission now. Click Yes.'
    try { Start-Process -FilePath $env:SELF -Verb RunAs }
    catch {
        Write-Host 'Permission was not given, so nothing was changed.' -ForegroundColor Yellow
        Read-Host 'Press Enter to close'
    }
    return
}

# Lets Windows really load every file, once as a 32-bit and once as a 64-bit program
function Test-Files($folder, $shell) {
    $code = @'
$t = Add-Type -PassThru -Name L -Namespace F -MemberDefinition '[DllImport("kernel32", CharSet=CharSet.Unicode, SetLastError=true)] public static extern IntPtr LoadLibraryW(string n); [DllImport("kernel32")] public static extern uint SetErrorMode(uint m);'
[void]$t::SetErrorMode(0x8003)
foreach ($n in 'LIST'.Split(',')) {
    $p = "$env:windir\System32\$n"
    if (-not (Test-Path -LiteralPath $p)) { "missing $n" }
    elseif ($t::LoadLibraryW($p) -eq [IntPtr]::Zero) { "broken $n" }
    else { "fine $n" }
}
'@.Replace('LIST', ($names -join ','))
    $enc = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($code))
    $out = & $shell -NoProfile -ExecutionPolicy Bypass -OutputFormat Text -EncodedCommand $enc
    foreach ($line in $out) {
        $w = "$line".Trim().Split(' ')
        if ($w.Count -eq 2 -and $names -contains $w[1]) {
            New-Object PSObject -Property @{ State = $w[0]; Name = $w[1]; Path = (Join-Path $folder $w[1]) }
        }
    }
}

function Test-All {
    # 64-bit Windows keeps its 32-bit files in SysWOW64. Black Ops 2 uses those.
    $ps = 'WindowsPowerShell\v1.0\powershell.exe'
    if ([IntPtr]::Size -eq 8) { Test-Files "$win\SysWOW64" "$win\SysWOW64\$ps" }
    Test-Files "$win\System32" "$win\System32\$ps"
}

$tmp   = Join-Path "$win\Temp" ('dxfix_' + [Guid]::NewGuid().ToString('N'))
$moved = @()
try {
    if ([Environment]::Is64BitOperatingSystem -and [IntPtr]::Size -eq 4) { throw 'Please start this file by double-clicking it in File Explorer.' }
    if (Get-Process 'plutonium*' -ErrorAction SilentlyContinue) { throw 'Plutonium is open. Close it, then run this again.' }

    Write-Host 'Checking the DirectX files...'
    $all = @(Test-All)
    if (-not $all.Count) { throw 'The files could not be checked.' }
    $bad = @($all | Where-Object { $_.State -ne 'fine' })
    foreach ($b in $bad) { Write-Host "  $($b.State): $($b.Path)" -ForegroundColor Yellow }

    if (-not $bad.Count) {
        Write-Host ''
        Write-Host 'All of these files are fine, so nothing was changed.' -ForegroundColor Green
        Write-Host 'If the error still shows up, send a new screenshot of it.'
    } else {
        Write-Host 'Downloading the DirectX installer from Microsoft (about 96 MB)...'
        New-Item $tmp -ItemType Directory | Out-Null
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        Invoke-WebRequest $url -OutFile "$tmp\dx.exe" -UseBasicParsing

        $sig = Get-AuthenticodeSignature -LiteralPath "$tmp\dx.exe"
        if ($sig.Status -ne 'Valid' -or $sig.SignerCertificate.Subject -notmatch 'O=Microsoft Corporation(,|$)') {
            throw "The download isn't signed by Microsoft, so it was not used."
        }

        Write-Host 'Unpacking...'
        Start-Process "$tmp\dx.exe" -ArgumentList '/Q', '/C', "/T:`"$tmp\dx`"" -Wait
        if (-not (Test-Path "$tmp\dx\DXSETUP.exe")) { throw 'The installer could not be unpacked.' }

        # The damaged ones are only renamed, never deleted
        foreach ($b in $bad) {
            if ($b.State -eq 'broken') {
                $old = "$($b.Path).broken_" + (Get-Date -Format 'yyyyMMdd_HHmmss')
                Move-Item -LiteralPath $b.Path -Destination $old
                $moved += ,@($b.Path, $old)
            }
        }

        Write-Host 'Installing (this can take a minute)...'
        $p = Start-Process "$tmp\dx\DXSETUP.exe" -ArgumentList '/silent' -Wait -PassThru
        Write-Host "  installer finished with code $($p.ExitCode)"

        Write-Host 'Checking again...'
        $left = @(Test-All | Where-Object { $_.State -ne 'fine' })
        Write-Host ''
        if ($left.Count) {
            foreach ($b in $left) { Write-Host "  still $($b.State): $($b.Path)" -ForegroundColor Yellow }
            Write-Host 'Not everything could be repaired. Restart the PC and run this once more.' -ForegroundColor Yellow
            Write-Host 'If it still says this, send a screenshot of this window.'
        } else {
            Write-Host 'Fixed! Restart the PC, then start the game.' -ForegroundColor Green
        }
    }
} catch {
    Write-Host ''
    Write-Host "It didn't work: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host 'Send a screenshot of this window.'
} finally {
    # Put a file back if the installer didn't bring a new one
    foreach ($m in $moved) { if (-not (Test-Path -LiteralPath $m[0])) { Move-Item -LiteralPath $m[1] -Destination $m[0] -ErrorAction SilentlyContinue } }
    if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue }
}
Write-Host ''
Read-Host 'Press Enter to close'
