# Balance runs in the real game: scripted players fight many battles at the same time (scripts/scr_play).
#   good - uses the best foundations, all towers, paths and abilities; new - builds in order, between waves only.
# Usage: tools/balance.ps1 [-Players good,new] [-Difficulties 0,1,2] [-Endless] [-Health 100,150] [-Growth 100,200]
#   -Health and -Growth try tougher enemies (percent) without changing the rules.
param([string[]]$Players=@('good','new'),[int[]]$Difficulties=@(0,1,2),[switch]$Endless,[int[]]$Health=@(100),[int[]]$Growth=@(100),[int]$Parallel=8)
$root=Split-Path $PSScriptRoot -Parent
$names=@('Survival','I','II','III','IV','V')
$suites=foreach($d in $Difficulties){foreach($s in 5..0){foreach($p in $Players){if($s){"play_1_$($s-1)_${d}_$p"}else{"play_0_0_${d}_$p"}}}}
if($Endless){$suites=@($Difficulties | ForEach-Object {"play_2_0_${_}_good"})+@($suites)}
if("$Health $Growth" -ne '100 100'){$suites=@(foreach($h in $Health){foreach($g in $Growth){foreach($s in $suites){"${s}_${h}_$g"}}})}
$started=Get-Date
try {& "$PSScriptRoot\test.ps1" -Suites $suites -Parallel $Parallel -TimeoutSeconds 300 | Where-Object {$_ -notmatch ': passed'}} catch {"$_";$broken=$true}
$rows=foreach($suite in $suites) {
    $file="$root\build\verification\results-$suite.json"
    if(-not(Test-Path $file) -or (Get-Item $file).LastWriteTime -lt $started){continue}
    $r=[IO.File]::ReadAllText($file) | ConvertFrom-Json;$k=$suite.Split('_')
    $battle=if($k[1] -eq '2'){'Endless'}elseif($k[1] -eq '0'){$names[0]}else{$names[1+[int]$k[2]]}
    [pscustomobject]@{Battle=$battle;Difficulty=('calm','standard','relentless')[[int]$k[3]];Player=$k[4];Health=[int]($k+@('100','100'))[5];Growth=[int]($k+@('100','100'))[6];Won=$r.stats.won;Wave=[int]$r.stats.wave;Core=[int]$r.stats.hp;Towers=[int]$r.stats.towers;Levels=[int]$r.stats.levels;Gold=[int]$r.stats.gold;Minutes=[math]::Round($r.stats.time/60,1);Fire=[int]$r.stats.fire;Stop=[int]$r.stats.stop;CoreByWave=(($r.stats.wave_hp | ForEach-Object {[int]$_}) -join ' ')}
}
$rows | Sort-Object Player,Difficulty,Battle,Health,Growth | Format-Table Battle,Difficulty,Player,Health,Growth,Won,Wave,Core,Levels,Gold,Minutes,Fire,Stop,CoreByWave -AutoSize | Out-String -Width 220
"$([int]((Get-Date)-$started).TotalSeconds) s"
# Files of the scripted battles are not needed any more (test prefix only, never the player's own).
Get-ChildItem -LiteralPath (Join-Path $env:LOCALAPPDATA 'Wall_Protocol') -Filter 'wp_test_play_*' | Remove-Item -Force -Confirm:$false
if($broken){exit 1}
