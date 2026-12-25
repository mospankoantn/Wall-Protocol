# Full verification: static checks and the build run side by side, then all runtime suites run in parallel.
param([string[]]$Suites,[switch]$NoTests)
$root=Split-Path $PSScriptRoot -Parent
$out=Join-Path $root 'build\verification'
New-Item -ItemType Directory -Force -Path $out | Out-Null
$steps=@(
    @('gml','python',"tools/check_gml.py"),
    @('metadata','python',"tools/validate_project.py"),
    @('gms-lint','gms',"--telemetry off maintenance lint"),
    @('gms-diagnostics','gms',"--telemetry off diagnostics --depth deep"),
    @('build','powershell',"-NoProfile -ExecutionPolicy Bypass -File tools/build.ps1")
) | Where-Object { Get-Command $_[1] -ErrorAction SilentlyContinue }
$jobs=foreach($s in $steps) {
    $p=Start-Process $s[1] -ArgumentList $s[2] -WorkingDirectory $root -PassThru -WindowStyle Hidden -RedirectStandardOutput "$out\$($s[0]).txt" -RedirectStandardError "$out\$($s[0]).err.txt"
    $null=$p.Handle;[pscustomobject]@{Name=$s[0];Process=$p}
}
$bad=@()
foreach($j in $jobs) {
    $j.Process.WaitForExit()
    # gms reports the .ico as missing although it exists (validate_project.py checks it); nothing else is excused.
    $only=$false
    if($j.Name -eq 'gms-diagnostics') {
        $errors=@(Get-Content "$out\gms-diagnostics.txt" -Encoding UTF8 | Select-String '^\s+error ')
        $only=(Test-Path "$root\options\windows\icons\icon.ico") -and $errors.Count -eq 1 -and $errors[0] -match 'GM004\s+options/windows/icons/icon\.ico'
    }
    if($j.Process.ExitCode -eq 0 -or $only){"[ok]   $($j.Name)"}
    else {
        $bad+=$j.Name;"[FAIL] $($j.Name)"
        Get-Content "$out\$($j.Name).txt","$out\$($j.Name).err.txt" -Encoding UTF8 | Select-String 'rror|FAIL|undefined|unknown|unclosed|mismatch|issing' | Select-Object -First 25
    }
}
if(($bad -contains 'build') -or $NoTests){if($bad){exit 1};exit 0}
$a=@{};if($Suites){$a.Suites=$Suites}
try {& "$PSScriptRoot\test.ps1" @a} catch {"$_";exit 1}
if($bad){exit 1}
