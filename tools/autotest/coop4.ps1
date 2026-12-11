# Co-op with more than two players, headless, without Steam: a host and N-1 clients on one lobby. Every other co-op tool stops at two
# peers; the runs this mod is for have four or five. The scenario pair is <name>-host.txt and <name>-client.txt, CHARACTER in the
# client's script is replaced for each one. Pass: every peer reaches its end, the same enemy and run states on all, no divergence.
# A player-side turn start is compared on the peers that took it before any action of the turn ran (parlib.ps1's Get-TurnStates).
# Logs: results/<game version>/<name>-host.log, -client1.log...
#   powershell -ExecutionPolicy Bypass -File tools/autotest/coop4.ps1 -Name coop4 -GameDir C:\Games\StS2-public-0.111.1 [-Peers 4] [-Rendered]
# -Rendered: the host renders, off screen, for fps and frame times; the clients stay headless (one GPU). -RenderedClient: the first
# client renders and the host is headless, for what a player who is not hosting sees. Several at once (coop4 and coop4leak, both
# copies): each takes the first free test slot of 49-52, its own user data and port (34000 + slot); -Rendered ones want the GPU
# to themselves.
param([Parameter(Mandatory)][string]$Name, [string]$GameDir = "", [int]$Peers = 4, [int]$TimeoutSec = 1200, [int]$StallSec = 240, [switch]$Rendered, [switch]$RenderedClient)
$copy = $GameDir
. (Join-Path $PSScriptRoot "parlib.ps1")
# An error nothing catches ends this script with exit code 1 (common.ps1's Write-RunnerError), never with its work half done.
trap { Write-RunnerError $_; exit 1 }
$GameDir = Resolve-GameCopy $copy
$out = Get-VersionDir $GameDir
$exe = Join-Path $GameDir "SlayTheSpire2.exe"
Add-TestMods $GameDir
$folder = Join-Path $out "coop-scripts"
New-Item -ItemType Directory -Force $folder | Out-Null
$characters = "IRONCLAD", "SILENT", "DEFECT", "REGENT"
$realAppData = $env:APPDATA
$procs = [Collections.Generic.List[object]]::new()
$logs = [Collections.Generic.List[string]]::new()
# The first free slot of 49-52 (parcoop.ps1 uses 40 and up from its -Jobs), held until the end; its own port (parlib.ps1's
# Get-SlotPort): never one another series on another slot uses.
$slotNumber = $null
foreach ($candidate in 49..52) { if (Lock-Slot $candidate -Try) { $slotNumber = $candidate; break } }
if ($null -eq $slotNumber) { throw "Test slots 49-52 are all in use by other coop4.ps1 runs: wait for one to end." }
$port = Get-SlotPort $slotNumber
function Start-Peer([string]$log, [string]$script, [string[]]$mode) {
    Remove-Item $log -ErrorAction SilentlyContinue
    $logs.Add($log)
    $arguments = @("--force-steam", "off", "--bdport", $port, "--bdturnstates", "--bdmute", "--log-file", "`"$log`"", "--bdtest", "`"$script`"") + $mode + @(Get-ScenarioLaunchArgs $script)
    if (($Rendered -and $log -like "*-host.log") -or ($RenderedClient -and $log -like "*-client1.log")) { $procs.Add((Start-HiddenGame $exe $GameDir ($arguments + @("--bdhidden", "--windowed", "--resolution", "1920x1080")))) }
    else { $procs.Add((Start-Process -FilePath $exe -WorkingDirectory $GameDir -PassThru -WindowStyle Hidden -ArgumentList (@("--headless") + $arguments))) }
}
$started = Get-Date
$state = $null
$slotLocked = $true
try {
    $slot = Sync-Slot $slotNumber -Coop
    $profiles = Join-Path $slot "SlayTheSpire2\default"
    # The third peer and up: the first client's profile (2 peers: none; 2..1 would count down and mirror 1001 onto itself).
    if ($Peers -gt 2) {
        foreach ($i in 2..($Peers - 1)) {
            robocopy (Join-Path $profiles "1001") (Join-Path $profiles (1000 + $i)) /MIR /R:2 /W:1 /NFL /NDL /NJH /NJS | Out-Null
            if ($LASTEXITCODE -ge 8) { throw "robocopy of profile 1001 to $(1000 + $i) failed (exit code $LASTEXITCODE)" }
        }
    }
    $env:APPDATA = $slot
    Start-Peer (Join-Path $out "$Name-host.log") (Join-Path $Scenarios "$Name-host.txt") @("--fastmp", "host_standard")
    Start-Sleep 12
    foreach ($i in 1..($Peers - 1)) {
        $script = Join-Path $folder "$Name-client$i.txt"
        [IO.File]::WriteAllText($script, ([IO.File]::ReadAllText((Join-Path $Scenarios "$Name-client.txt")) -replace "CHARACTER", $characters[$i - 1]))
        Start-Peer (Join-Path $out "$Name-client$i.log") $script @("--fastmp", "join", "--clientId", (1000 + $i))
        Start-Sleep 4
    }
    $env:APPDATA = $realAppData
    while (-not $state) {
        Start-Sleep 2
        $age = ((Get-Date) - $started).TotalSeconds
        $silent = ($logs | Where-Object { Test-Path $_ } | ForEach-Object { ((Get-Date) - (Get-Item $_).LastWriteTime).TotalSeconds } | Measure-Object -Maximum).Maximum
        $alive = @($procs | Where-Object { -not $_.HasExited }).Count
        # The test runner never started (no Debug build in the copy, or it failed to load): nothing would ever run.
        if ($age -gt 90 -and (Test-Path $logs[0]) -and -not (Select-String -Path $logs[0] -Pattern "\] AutoTest " -Quiet)) { $state = "AUTOTEST NOT LOADED" }
        elseif ($alive -eq 0) { $state = "done" }
        elseif ($age -gt $TimeoutSec) { $state = "TIMEOUT" }
        elseif ($silent -gt $StallSec) { $state = "STALLED" }
        elseif ($alive -lt $procs.Count -and $silent -gt 40) { $state = "A PEER LEFT" }
    }
}
finally {
    $env:APPDATA = $realAppData
    foreach ($p in $procs) { if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue } }
    if ($slotLocked) { Unlock-Slot $slotNumber }
    Remove-TestMods $GameDir
}
$problems = @()
if ($state -ne "done") { $problems += $state }
# Every peer started (its log path is known from its start on): fewer would compare fewer peers and could agree.
if ($logs.Count -ne $Peers) { $problems += "only $($logs.Count) of $Peers peers started" }
$turnStates = @(); $roles = @(); $runs = @()
foreach ($log in $logs) {
    $role = [IO.Path]::GetFileNameWithoutExtension($log)
    $roles += $role
    # judge.py: not ended, a failed line, an error or a difference this mod found itself, a positive control that saw nothing...
    Invoke-Judge @($log) | Select-Object -First 3 | ForEach-Object { $problems += "$role`: " + ($_ -replace '^PROBLEM [^:]+: ', '') }
    # A peer without its log is judge.py's "no log" problem above; nothing more to read (Select-String throws on a missing file,
    # whatever -ErrorAction says), its empty turn starts make the comparison below differ.
    if (-not (Test-Path $log)) { $turnStates += ,(Get-TurnStates $log); $runs += ,@(); continue }
    Select-String -Path $log -CaseSensitive -Pattern "State divergence" -ErrorAction SilentlyContinue | Select-Object -First 1 | ForEach-Object { $problems += "$role`: $($_.Line.Trim())" }
    # The Workshop mods its game must have found (a test mods folder emptied by another series would go unseen).
    Get-MissingTestMods $log $GameDir | Select-Object -First 2 | ForEach-Object { $problems += "$role`: $_" }
    # The enemies at each turn start (--bdturnstates; each peer's own player and piles differ by design).
    $turnStates += ,(Get-TurnStates $log)
    $runs += ,@(Select-String -Path $log -Pattern "STATE (?![^:]*\(local\))[^:]+: (floor \d+, act |\S+ gold )" | ForEach-Object { $_.Line -replace '^.*?STATE ', '' })
}
# Enemy-side turn starts on every peer, player-side ones on the peers that took them before any action of the turn ran
# (parlib.ps1's Get-TurnStates: a faster player's first card may already have run on a slower peer, the game's checksums equal).
$enemyStates = Compare-PeerTurnStates $turnStates $roles { $_ -cmatch '^[^:]+: enemy ' }
$problems += @($enemyStates.Problems)
# Peers agreeing on nothing proves nothing: a session that logged no state at all is a problem.
if ($enemyStates.Lines -eq 0 -and $runs[0].Count -eq 0) { $problems += "no enemy or run state line" }
foreach ($i in 1..($logs.Count - 1)) {
    if (($runs[0] -join "`n") -ne ($runs[$i] -join "`n")) { $problems += "run states differ: host $($runs[0].Count) lines, peer $i $($runs[$i].Count)" }
}
$skippedText = if ($enemyStates.Skipped) { " ($($enemyStates.Skipped) player turn starts not compared: fewer than two peers took them before another player's action ran)" } else { "" }
Write-Output ("{0}: {1} peers, {2} in {3:F0} s, {4} enemy lines in {5} turn starts compared, {6} run state lines{7}{8}" -f $Name, $logs.Count, $state, ((Get-Date) - $started).TotalSeconds, $enemyStates.Lines, $enemyStates.Compared, $runs[0].Count, $skippedText, $(if ($problems.Count) { "`n  PROBLEMS: " + ($problems -join "`n  ") } else { ", agree" }))
exit $(if ($problems.Count) { 1 } else { 0 })
