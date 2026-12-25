# Runs the integration test suites of the packaged game at the same time; every suite must pass.
param(
    [string[]]$Suites=@('campaign1','battles_uk','battles_en','campaign2','screens_uk','screens_en','content','saga_uk','saga_en','core','sandbox','story'),
    [int]$Parallel=5,
    [int]$TimeoutSeconds=180
)
$ErrorActionPreference='Stop'
$projectRoot=Split-Path $PSScriptRoot -Parent
$package=Join-Path $projectRoot 'build\package'
$testDir=Join-Path $env:LOCALAPPDATA 'Wall_Protocol'
$outputDir=Join-Path $projectRoot 'build\verification'
New-Item -ItemType Directory -Force -Path $outputDir | Out-Null
# Real saves of older versions for the content suite.
New-Item -ItemType Directory -Force -Path $testDir | Out-Null
Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot 'fixtures') -Filter '*.json' | ForEach-Object {Copy-Item -LiteralPath $_.FullName -Destination (Join-Path $testDir "wp_test_content_$($_.Name)") -Force}
$queue=[Collections.Generic.Queue[string]]::new([string[]]$Suites)
$running=@();$failed=@();$checks=0
while($queue.Count -or $running.Count) {
    while($queue.Count -and $running.Count -lt $Parallel) {
        $suite=$queue.Dequeue();$started=Get-Date
        $process=Start-Process -FilePath (Join-Path $package 'Wall Protocol.exe') -WorkingDirectory $package -ArgumentList "--wp-test=$suite" -PassThru -WindowStyle Hidden -RedirectStandardOutput "$outputDir\$suite.log" -RedirectStandardError "$outputDir\$suite-errors.log"
        $null=$process.Handle
        $running+=[pscustomobject]@{Suite=$suite;Process=$process;Started=$started}
    }
    Start-Sleep -Milliseconds 150
    $still=@()
    foreach($job in $running) {
        $seconds=[int]((Get-Date)-$job.Started).TotalSeconds
        if(-not $job.Process.HasExited) {
            if($seconds -lt $TimeoutSeconds){$still+=$job;continue}
            # Only the process started above is stopped.
            Stop-Process -Id $job.Process.Id -Force -Confirm:$false
            Write-Output "=== $($job.Suite): TIMEOUT after $seconds s (build/verification/$($job.Suite).log)";$failed+=$job.Suite;continue
        }
        $file=Join-Path $testDir "wp_test_$($job.Suite)_results.json"
        if(-not(Test-Path -LiteralPath $file) -or (Get-Item -LiteralPath $file).LastWriteTime -lt $job.Started) {
            Write-Output "=== $($job.Suite): NO RESULT, exit code $($job.Process.ExitCode) (build/verification/$($job.Suite).log)";$failed+=$job.Suite;continue
        }
        $result=[IO.File]::ReadAllText($file) | ConvertFrom-Json
        Copy-Item -LiteralPath $file -Destination "$outputDir\results-$($job.Suite).json" -Force
        Get-ChildItem -LiteralPath $testDir -Filter "wp_test_$($job.Suite)_*.png" | Copy-Item -Destination $outputDir -Force
        Write-Output "=== $($job.Suite): $(if($result.passed){'passed'}else{'FAILED'}), $($result.checks) checks, $seconds s"
        if(-not $result.passed){Write-Output $result.log;$failed+=$job.Suite}
        $checks+=$result.checks
    }
    $running=$still
}
Write-Output "$checks checks in $($Suites.Count) suites"
if($failed.Count){throw "Failed suites: $($failed -join ', ')"}
