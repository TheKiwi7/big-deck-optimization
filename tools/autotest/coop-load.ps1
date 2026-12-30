# A co-op run saved, both games closed, then loaded again (the game's own --fastmp load and join): the loaded run's lobby has a net
# service of its own, where CoopStateSync must agree again. Three sessions of two players in one test slot, headless, without Steam:
#   1. coopload-save-host/client: a fight, the map's next room (the game saves there), quit;
#   2. coopload-host/client: the loaded run's lobby, the client's options off and the host's on (the client follows), a fight;
#   3. coopload-changed-host/client: the same save again, the host's option turned off since, then on and off in the lobby.
# Pass: no problem in any log (judge.py), the run states before the save and after the load equal on both, the same enemy states,
# no divergence. Logs: results/<game version>/coopload-*.log.
#   powershell -ExecutionPolicy Bypass -File tools/autotest/coop-load.ps1 -GameDir C:\Games\StS2-public-0.111.1
param([string]$GameDir = "", [int]$TimeoutSec = 600)
$copy = $GameDir
. (Join-Path $PSScriptRoot "parlib.ps1")
trap { Write-RunnerError $_; exit 1 }
$GameDir = Resolve-GameCopy $copy
$out = Get-VersionDir $GameDir
$exe = Join-Path $GameDir "SlayTheSpire2.exe"
Add-TestMods $GameDir
$realAppData = $env:APPDATA
$procs = [Collections.Generic.List[object]]::new()
$problems = @()
$slotNumber = $null
# coop4.ps1's slots: the first free one.
foreach ($candidate in 49..52) { if (Lock-Slot $candidate -Try) { $slotNumber = $candidate; break } }
if ($null -eq $slotNumber) { throw "Test slots 49-52 are all in use: wait for a coop4.ps1 or coop-load.ps1 to end." }
$port = Get-SlotPort $slotNumber
function Start-Peer([string]$name, [string[]]$mode) {
    $log = Join-Path $out "$name.log"
    $script = Join-Path $Scenarios "$name.txt"
    Remove-Item $log -ErrorAction SilentlyContinue
    $procs.Add((Start-Process -FilePath $exe -WorkingDirectory $GameDir -PassThru -WindowStyle Hidden -ArgumentList (@("--headless", "--force-steam", "off", "--bdport", $port, "--bdturnstates", "--bdmute",
        "--log-file", "`"$log`"", "--bdtest", "`"$script`"") + $mode + @(Get-ScenarioLaunchArgs $script))))
}
function Wait-Pair([string]$what) {
    $until = (Get-Date).AddSeconds($TimeoutSec)
    while (@($procs | Where-Object { -not $_.HasExited }).Count -and (Get-Date) -lt $until) { Start-Sleep 1 }
    $left = @($procs | Where-Object { -not $_.HasExited })
    foreach ($p in $left) { Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue }
    $procs.Clear()
    if ($left.Count) { "$what`: TIMEOUT" }
}
try {
    $slot = Sync-Slot $slotNumber -Coop
    $env:APPDATA = $slot
    Start-Peer "coopload-save-host" @("--fastmp", "host_standard")
    Start-Sleep 10
    Start-Peer "coopload-save-client" @("--fastmp", "join", "--clientId", "1001")
    $problems += @(Wait-Pair "save")
    # The same slot as it is: the host's save is in it.
    $saves = @(Get-ChildItem (Join-Path $slot "SlayTheSpire2") -Recurse -Filter "current_run_mp.save*" -ErrorAction SilentlyContinue | ForEach-Object { [pscustomobject]@{ Path = $_.FullName; Bytes = [IO.File]::ReadAllBytes($_.FullName) } })
    if (-not $saves.Count) { $problems += "no co-op save made" }
    else {
        Start-Peer "coopload-host" @("--fastmp", "load")
        Start-Sleep 10
        Start-Peer "coopload-client" @("--fastmp", "join", "--clientId", "1001")
        $problems += @(Wait-Pair "load")
        # The save as session 1 left it: session 2 played on.
        foreach ($save in $saves) { [IO.File]::WriteAllBytes($save.Path, $save.Bytes) }
        # Both peers share one settings file: the options session 2's client turned off were saved for this host too.
        Remove-Item (Join-Path $slot "SlayTheSpire2\mod_configs\BigDeckOptimization.cfg") -Force -ErrorAction SilentlyContinue
        Start-Peer "coopload-changed-host" @("--fastmp", "load")
        Start-Sleep 10
        Start-Peer "coopload-changed-client" @("--fastmp", "join", "--clientId", "1001")
        $problems += @(Wait-Pair "changed")
    }
}
finally {
    $env:APPDATA = $realAppData
    foreach ($p in $procs) { if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue } }
    Unlock-Slot $slotNumber
    Remove-TestMods $GameDir
}
$names = "coopload-save-host", "coopload-save-client", "coopload-host", "coopload-client", "coopload-changed-host", "coopload-changed-client"
$states = @{}
foreach ($name in $names) {
    $log = Join-Path $out "$name.log"
    Invoke-Judge @($log) | Select-Object -First 3 | ForEach-Object { $problems += "$name`: " + ($_ -replace '^PROBLEM [^:]+: ', '') }
    if (-not (Test-Path $log)) { continue }
    Select-String -Path $log -CaseSensitive -Pattern "State divergence" | Select-Object -First 1 | ForEach-Object { $problems += "$name`: $($_.Line.Trim())" }
    # 'runstate saved' on both sides of the save: every player's gold, HP, potions, relics and deck.
    $states[$name] = @(Select-String -Path $log -CaseSensitive -Pattern "STATE saved" | ForEach-Object { $_.Line -replace '^.*?STATE ', '' }) -join "`n"
}
if (-not $states["coopload-save-host"]) { $problems += "no run state logged before the save" }
foreach ($name in $names) { if ($states[$name] -cne $states["coopload-save-host"]) { $problems += "$name`: run state differs from the host's before the save" } }
$lines = 0
foreach ($session in "coopload", "coopload-changed") {
    $turns = @("$session-host", "$session-client" | ForEach-Object { ,(Get-TurnStates (Join-Path $out "$_.log")) })
    $enemy = Compare-PeerTurnStates $turns @("host", "client") { $_ -cmatch '^[^:]+: enemy ' }
    $problems += @($enemy.Problems | Where-Object { $_ } | ForEach-Object { "$session`: $_" })
    if (-not $enemy.Lines) { $problems += "$session`: no enemy state compared after the load" }
    $lines += [int]$enemy.Lines
}
foreach ($p in $problems) { Write-Output "PROBLEM coop-load: $p" }
Write-Output "coop-load done: $lines enemy lines compared after the two loads, $($problems.Count) problem(s)"
exit $(if ($problems.Count) { 1 } else { 0 })
