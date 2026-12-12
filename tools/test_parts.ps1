<#
.SYNOPSIS
Runs the headless Godot test suite in isolated parts under a single Godot lock,
with pre-run coverage verification, per-part logs, automatic result summation,
and resume support after interruption.

.DESCRIPTION
Runs tools/test.ps1 once per part so each Godot process stays within the 16 GB
RAM budget and order-sensitive suites (notably levels/test_t267) stay isolated.

Before acquiring the Godot lock, verifies that every test file under
game/tests/**/test_*.gd (excluding the base class res://tests/test_case.gd)
matches exactly one entry in $DefaultParts using Godot's exact substring rule
(path.contains(filter)). Directory parts use tests/<dir>/ so substrings such as
"ui" (matching "*building*") or "audio" (matching "*door_audio*") never
double-run tests. Short aliases (core, smoke, ui, audio, tools, player) are
accepted by -Only and -From.

Acquires the shared Godot lock (default: D:\GAME_WORK\GODOT_DANG_CHAY.txt) once
for the entire run with FileMode::CreateNew, polling every 10 seconds if held
by another session, and always releases the lock in a finally block (including
on errors or Ctrl+C). Restores game/default_bus_layout.tres at the end if Godot
modified a previously clean file.

.PARAMETER Only
Run only the specified parts (comma-separated or array). Accepts exact part
filters (e.g. levels/test_t28, tests/smoke/) or short suite aliases (core,
smoke, ui, audio, tools, player).

.PARAMETER From
Run from the specified part through the end of $DefaultParts.

.PARAMETER Resume
Resume a previous run under build/test_parts/<run-name> (or a full relative
path build/test_parts/<run-name>). Parts already marked PASS in state.json are
skipped; PENDING, RUNNING, or FAIL parts are executed and summed together with
previously passed parts.

.PARAMETER Check
Also run tools/check.ps1 after the test parts finish and record check.log and
its RESULT line in summary.txt.

.PARAMETER SuggestParts
Check coverage of game/tests/**/test_*.gd without acquiring the Godot lock or
running tests, and print suggested part filters for any uncovered files.

.PARAMETER RunName
Optional folder name under build/test_parts/ for a new run. Defaults to a
timestamp (yyyyMMdd-HHmmss).

.PARAMETER Lane
Optional runner label written to the Godot lock file. Defaults to "integrator"
for GAME_DEMO or the workspace folder name (e.g. lane-c2).

.PARAMETER LockPath
Override path for the shared Godot lock file.
Defaults to D:\GAME_WORK\GODOT_DANG_CHAY.txt.

.EXAMPLE
pwsh tools/test_parts.ps1
Run all parts and summarize totals in build/test_parts/<timestamp>/summary.txt.

.EXAMPLE
pwsh tools/test_parts.ps1 -Check
Run all parts, then run tools/check.ps1 under the same Godot lock.

.EXAMPLE
pwsh tools/test_parts.ps1 -Only levels/test_t28,smoke
Run only levels/test_t28 and tests/smoke/.

.EXAMPLE
pwsh tools/test_parts.ps1 -From levels/test_t264
Run from levels/test_t264 through levels/test_t27.

.EXAMPLE
pwsh tools/test_parts.ps1 -Resume 20261213-071000
Resume an interrupted run, skipping parts that already passed.

.EXAMPLE
pwsh tools/test_parts.ps1 -SuggestParts
Verify test file coverage and print suggested parts for any new uncovered files.
#>
param(
    [switch]$Check,
    [string]$From = '',
    [string]$Resume = '',
    [string[]]$Only = @(),
    [switch]$SuggestParts,
    [string]$RunName = '',
    [string]$Lane = '',
    [string]$LockPath = 'D:\GAME_WORK\GODOT_DANG_CHAY.txt'
)

$ErrorActionPreference = 'Stop'
if ($null -ne (Get-Variable -Name PSNativeCommandUseErrorActionPreference -ErrorAction SilentlyContinue)) {
    $PSNativeCommandUseErrorActionPreference = $false
}

$RepoRoot = Split-Path -Parent $PSScriptRoot
$GameDir = Join-Path $RepoRoot 'game'
$TestsDir = Join-Path $GameDir 'tests'
$TestScript = Join-Path $PSScriptRoot 'test.ps1'
$CheckScript = Join-Path $PSScriptRoot 'check.ps1'
$BaseOutputDir = Join-Path $RepoRoot 'build/test_parts'

# Default ordered part list.
# Directory filters are anchored as tests/<dir>/ so Godot's substring filter
# (path.contains(filter)) never double-runs files such as *building* (contains
# "ui") or *door_audio* (contains "audio"). levels/test_t267 is kept isolated
# because test_t267_a30 is order-sensitive when run in the same Godot process
# as test_t261..test_t266.
$DefaultParts = @(
    'levels/test_t28'
    'tests/core/'
    'tests/smoke/'
    'tests/ui/'
    'tests/audio/'
    'tests/tools/'
    'tests/player/'
    'levels/test_c'
    'levels/test_f'
    'levels/test_g'
    'levels/test_k'
    'levels/test_m'
    'levels/test_p'
    'levels/test_room'
    'levels/test_s'
    'levels/test_w'
    'levels/test_t25'
    'levels/test_t261'
    'levels/test_t262'
    'levels/test_t263'
    'levels/test_t264'
    'levels/test_t265'
    'levels/test_t266'
    'levels/test_t267'
    'levels/test_t27'
)

$BaseTestClassPath = 'res://tests/test_case.gd'

function Resolve-PartName {
    param(
        [Parameter(Mandatory)][string]$Token,
        [Parameter(Mandatory)][string[]]$Parts
    )
    $trimmed = $Token.Trim()
    if ([string]::IsNullOrEmpty($trimmed)) {
        return $null
    }
    if ($trimmed -in $Parts) {
        return $trimmed
    }
    $normalized = $trimmed.Replace('\', '/').Trim('/')
    $candidates = @(
        $normalized,
        "$normalized/",
        "tests/$normalized/",
        ($normalized -replace '^tests/', '')
    )
    foreach ($candidate in $candidates) {
        if ($candidate -in $Parts) {
            return $candidate
        }
    }
    return $null
}

function Get-AllTestResPaths {
    param([Parameter(Mandatory)][string]$RootTestsDir)
    $resolvedGame = (Resolve-Path -LiteralPath $GameDir).Path
    $files = Get-ChildItem -LiteralPath $RootTestsDir -Recurse -Filter 'test_*.gd' -File |
        ForEach-Object {
            'res://' + [IO.Path]::GetRelativePath($resolvedGame, $_.FullName).Replace('\', '/')
        } |
        Where-Object { $_ -ne $BaseTestClassPath } |
        Sort-Object
    return @($files)
}

function Get-SuggestedPart {
    param(
        [Parameter(Mandatory)][string]$ResPath,
        [Parameter(Mandatory)][string[]]$ExistingParts,
        [Parameter(Mandatory)][string[]]$CoveredFiles
    )
    $rel = $ResPath -replace '^res://tests/', ''
    if (-not $rel.Contains('/')) {
        return "tests/$rel"
    }
    $slashIndex = $rel.IndexOf('/')
    $topDir = $rel.Substring(0, $slashIndex)
    if ($topDir -ne 'levels') {
        return "tests/$topDir/"
    }

    $leaf = Split-Path -Leaf $rel
    $stem = $leaf -replace '\.gd$', ''
    $candidate = ''

    if ($leaf -match '^test_t26(\d)') {
        $candidate = "levels/test_t26$($Matches[1])"
    } elseif ($leaf -match '^test_t(\d{2})\d') {
        $candidate = "levels/test_t$($Matches[1])"
    } elseif ($leaf -match '^test_t(\d+)') {
        $candidate = "levels/test_t$($Matches[1])"
    } elseif ($leaf -match '^test_room') {
        $candidate = 'levels/test_room'
    } elseif ($leaf -match '^test_([a-z])') {
        $candidate = "levels/test_$($Matches[1])"
    } else {
        $candidate = "levels/$stem"
    }

    # Ensure the suggestion does not overlap any existing covered test file.
    $collides = $false
    if ($candidate -in $ExistingParts) {
        $collides = $true
    } else {
        foreach ($covered in $CoveredFiles) {
            if ($covered.Contains($candidate)) {
                $collides = $true
                break
            }
        }
    }
    if ($collides) {
        $candidate = "levels/$stem"
    }
    return $candidate
}

function Test-PartCoverage {
    param([Parameter(Mandatory)][string[]]$Parts)
    $duplicateParts = @($Parts | Group-Object | Where-Object { $_.Count -gt 1 } | ForEach-Object { $_.Name })
    $allFiles = Get-AllTestResPaths -RootTestsDir $TestsDir
    $uncovered = [System.Collections.Generic.List[string]]::new()
    $overlapping = [System.Collections.Generic.List[hashtable]]::new()
    $coveredFiles = [System.Collections.Generic.List[string]]::new()
    $countsByPart = @{}
    foreach ($p in $Parts) {
        $countsByPart[$p] = 0
    }

    foreach ($file in $allFiles) {
        $matched = @($Parts | Where-Object { $file.Contains($_) })
        if ($matched.Count -eq 0) {
            $uncovered.Add($file)
        } elseif ($matched.Count -gt 1) {
            $overlapping.Add(@{ file = $file; parts = $matched })
        } else {
            $coveredFiles.Add($file)
            $countsByPart[$matched[0]]++
        }
    }

    $emptyParts = @($Parts | Where-Object { $countsByPart[$_] -eq 0 })
    $suggestions = [ordered]@{}
    foreach ($file in $uncovered) {
        $suggested = Get-SuggestedPart -ResPath $file -ExistingParts $Parts -CoveredFiles $coveredFiles.ToArray()
        if (-not $suggestions.Contains($suggested)) {
            $suggestions[$suggested] = [System.Collections.Generic.List[string]]::new()
        }
        $suggestions[$suggested].Add($file)
    }

    return @{
        total_files     = $allFiles.Count
        duplicate_parts = $duplicateParts
        uncovered       = $uncovered.ToArray()
        overlapping     = $overlapping.ToArray()
        empty_parts     = $emptyParts
        suggestions     = $suggestions
        ok              = ($duplicateParts.Count -eq 0 -and $uncovered.Count -eq 0 -and $overlapping.Count -eq 0 -and $emptyParts.Count -eq 0)
    }
}

function Get-PartLogFileName {
    param(
        [Parameter(Mandatory)][string]$Part,
        [Parameter(Mandatory)][string[]]$AllParts
    )
    $index = [Array]::IndexOf($AllParts, $Part)
    $prefix = if ($index -ge 0) { '{0:D2}_' -f ($index + 1) } else { '00_' }
    $safe = ($Part.Trim('/') -replace '[^A-Za-z0-9._-]+', '_')
    return "$prefix$safe.log"
}

function Save-RunState {
    param(
        [Parameter(Mandatory)][hashtable]$State,
        [Parameter(Mandatory)][string]$StatePath
    )
    $tmpPath = "$StatePath.tmp"
    $json = $State | ConvertTo-Json -Depth 8
    [System.IO.File]::WriteAllText($tmpPath, $json + [Environment]::NewLine, [System.Text.UTF8Encoding]::new($false))
    [System.IO.File]::Move($tmpPath, $StatePath, $true)
}

function Format-SummaryLines {
    param([Parameter(Mandatory)][hashtable]$State)
    $lines = [System.Collections.Generic.List[string]]::new()
    $totalPassed = 0
    $totalFailed = 0
    $partsPassed = 0
    $partsFailed = 0
    $partsPending = 0

    foreach ($part in $State.selected_parts) {
        $entry = $State.parts[$part]
        $totalPassed += [int]$entry.passed
        $totalFailed += [int]$entry.failed
        switch ($entry.status) {
            'PASS' { $partsPassed++ }
            'FAIL' { $partsFailed++ }
            default { $partsPending++ }
        }
    }

    $lines.Add('=== test_parts summary ===')
    $lines.Add("Run: $($State.run_name)")
    $lines.Add("Started: $($State.created_at)")
    if ($State.updated_at) {
        $lines.Add("Updated: $($State.updated_at)")
    }
    $lines.Add("Parts: $partsPassed/$($State.selected_parts.Count) passed ($partsFailed failed, $partsPending pending)")
    $lines.Add('')

    foreach ($part in $State.selected_parts) {
        $entry = $State.parts[$part]
        $statusTag = $entry.status.PadRight(7)
        $partCol = $part.PadRight(18)
        $resText = if ($entry.result_line) { $entry.result_line } else { '(not finished)' }
        $durText = if ($null -ne $entry.duration_sec -and [double]$entry.duration_sec -gt 0) {
            '{0:F1}s' -f [double]$entry.duration_sec
        } else {
            '-'
        }
        $lines.Add("[$statusTag] $partCol | $resText | $durText | $($entry.log_file)")
    }

    if ($State.check_requested) {
        $chk = $State.check
        $chkTag = $chk.status.PadRight(7)
        $chkRes = if ($chk.result_line) { $chk.result_line } else { '(not run)' }
        $chkDur = if ($null -ne $chk.duration_sec -and [double]$chk.duration_sec -gt 0) {
            '{0:F1}s' -f [double]$chk.duration_sec
        } else {
            '-'
        }
        $lines.Add("[$chkTag] $('check'.PadRight(18)) | $chkRes | $chkDur | $($chk.log_file)")
    }

    $lines.Add('')
    $lines.Add("TOTAL: $totalPassed passed, $totalFailed failed")

    $allPartsOk = ($partsFailed -eq 0 -and $partsPending -eq 0 -and $totalFailed -eq 0)
    $checkOk = (-not $State.check_requested) -or ($State.check.status -eq 'PASS')
    if ($allPartsOk -and $checkOk) {
        $lines.Add("RESULT: $totalPassed passed, 0 failed")
        if ($State.check_requested) {
            $lines.Add($State.check.result_line)
        }
    } else {
        $reasons = [System.Collections.Generic.List[string]]::new()
        if ($partsFailed -gt 0) { $reasons.Add("$partsFailed failed part(s)") }
        if ($partsPending -gt 0) { $reasons.Add("$partsPending pending part(s)") }
        if ($State.check_requested -and $State.check.status -ne 'PASS') {
            $reasons.Add("check $($State.check.status)")
        }
        $reasonText = if ($reasons.Count -gt 0) { '; ' + ($reasons -join ', ') } else { '' }
        $lines.Add("RESULT: test_parts FAIL ($totalPassed passed, $totalFailed failed$reasonText)")
    }

    return $lines.ToArray()
}

function Write-SummaryFile {
    param(
        [Parameter(Mandatory)][hashtable]$State,
        [Parameter(Mandatory)][string]$SummaryPath
    )
    $lines = Format-SummaryLines -State $State
    [System.IO.File]::WriteAllLines($SummaryPath, $lines, [System.Text.UTF8Encoding]::new($false))
    return $lines
}

function Invoke-LoggedPwsh {
    param(
        [Parameter(Mandatory)][string]$ScriptPath,
        [string[]]$ScriptArgs = @(),
        [Parameter(Mandatory)][string]$LogPath
    )
    $lines = [System.Collections.Generic.List[string]]::new()
    $writer = [System.IO.StreamWriter]::new($LogPath, $false, [System.Text.UTF8Encoding]::new($false))
    $writer.AutoFlush = $true
    $prevEap = $ErrorActionPreference
    $exitCode = 1
    try {
        $ErrorActionPreference = 'Continue'
        & pwsh -NoProfile -File $ScriptPath @ScriptArgs 2>&1 | ForEach-Object {
            $text = if ($_ -is [System.Management.Automation.ErrorRecord]) {
                $_.Exception.Message
            } else {
                $_.ToString()
            }
            $lines.Add($text)
            $writer.WriteLine($text)
            Write-Host $text
        }
        $exitCode = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $prevEap
        $writer.Dispose()
    }
    return @{
        exit_code = $exitCode
        lines     = $lines.ToArray()
    }
}

# --- 1. Validate arguments ---
if ($Only.Count -gt 0 -and $From) {
    Write-Host 'ERROR: Cannot combine -Only with -From.'
    exit 1
}
if ($Only.Count -gt 0 -and $Resume) {
    Write-Host 'ERROR: Cannot combine -Only with -Resume.'
    exit 1
}
if ($From -and $Resume) {
    Write-Host 'ERROR: Cannot combine -From with -Resume.'
    exit 1
}
if ($RunName -and $Resume) {
    Write-Host 'ERROR: Cannot combine -RunName with -Resume.'
    exit 1
}
if ($RunName -and $RunName -notmatch '^[A-Za-z0-9._-]+$') {
    Write-Host "ERROR: -RunName '$RunName' contains unsupported characters (use A-Z, a-z, 0-9, ., _, -)."
    exit 1
}

# --- 2. Pre-run coverage check (before acquiring Godot lock) ---
$coverage = Test-PartCoverage -Parts $DefaultParts
if (-not $coverage.ok) {
    Write-Host "COVERAGE FAIL: checked $($coverage.total_files) test files across $($DefaultParts.Count) parts."
    foreach ($dup in $coverage.duplicate_parts) {
        Write-Host "  DUPLICATE PART: $dup"
    }
    foreach ($item in $coverage.overlapping) {
        Write-Host "  OVERLAP ($($item.parts.Count) parts): $($item.file) -> $($item.parts -join ', ')"
    }
    foreach ($file in $coverage.uncovered) {
        Write-Host "  UNCOVERED: $file"
    }
    foreach ($empty in $coverage.empty_parts) {
        Write-Host "  EMPTY PART (0 matching files): $empty"
    }
    if ($coverage.suggestions.Count -gt 0) {
        Write-Host ''
        Write-Host 'Suggested parts to add to $DefaultParts:'
        foreach ($suggested in $coverage.suggestions.Keys) {
            $forFiles = $coverage.suggestions[$suggested] -join ', '
            Write-Host "  '$suggested'  # covers: $forFiles"
        }
    }
    exit 1
}

Write-Host "COVERAGE OK: $($coverage.total_files) test files across $($DefaultParts.Count) parts (0 uncovered, 0 overlapping)."
if ($SuggestParts) {
    Write-Host 'No new parts needed.'
    exit 0
}

# --- 3. Initialize or load run state ---
New-Item -ItemType Directory -Path $BaseOutputDir -Force | Out-Null
$resolvedBaseOutput = (Resolve-Path -LiteralPath $BaseOutputDir).Path

$state = $null
$runDir = ''
$statePath = ''
$summaryPath = ''

if ($Resume) {
    $resumeToken = $Resume.Trim().Replace('\', '/').TrimEnd('/')
    $resumeToken = $resumeToken -replace '^(\./)?build/test_parts/', ''
    if ([string]::IsNullOrWhiteSpace($resumeToken) -or $resumeToken -notmatch '^[A-Za-z0-9._-]+$') {
        Write-Host "ERROR: Invalid -Resume run name '$Resume'."
        exit 1
    }
    $runDir = Join-Path $resolvedBaseOutput $resumeToken
    if (-not (Test-Path -LiteralPath $runDir -PathType Container)) {
        Write-Host "ERROR: Run directory not found: $runDir"
        exit 1
    }
    $resolvedRunDir = (Resolve-Path -LiteralPath $runDir).Path
    if ((Split-Path -Parent $resolvedRunDir) -ne $resolvedBaseOutput) {
        Write-Host "ERROR: Refusing -Resume path outside build/test_parts/: $resolvedRunDir"
        exit 1
    }
    $statePath = Join-Path $resolvedRunDir 'state.json'
    $summaryPath = Join-Path $resolvedRunDir 'summary.txt'
    if (-not (Test-Path -LiteralPath $statePath -PathType Leaf)) {
        Write-Host "ERROR: Missing state.json in $resolvedRunDir; cannot resume."
        exit 1
    }
    $state = Get-Content -LiteralPath $statePath -Raw | ConvertFrom-Json -AsHashtable
    $state.selected_parts = @($state.selected_parts)
    foreach ($savedPart in $state.selected_parts) {
        if ($savedPart -notin $DefaultParts) {
            Write-Host "ERROR: Saved part '$savedPart' in state.json is no longer in `$DefaultParts."
            exit 1
        }
        if (-not $state.parts.ContainsKey($savedPart)) {
            $state.parts[$savedPart] = @{
                status       = 'PENDING'
                passed       = 0
                failed       = 0
                exit_code    = $null
                result_line  = ''
                log_file     = Get-PartLogFileName -Part $savedPart -AllParts $DefaultParts
                started_at   = ''
                finished_at  = ''
                duration_sec = 0.0
            }
        }
    }
    if ($Check) {
        $state.check_requested = $true
    }
    if (-not $state.ContainsKey('check') -or $null -eq $state.check) {
        $state.check = @{
            status       = 'NOT_RUN'
            errors       = 0
            exit_code    = $null
            result_line  = ''
            log_file     = 'check.log'
            duration_sec = 0.0
        }
    }
    $runDir = $resolvedRunDir
    Write-Host "[RESUME] Loaded run '$($state.run_name)' from $runDir"
} else {
    $selectedParts = @()
    if ($Only.Count -gt 0) {
        $seen = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
        $resolvedList = [System.Collections.Generic.List[string]]::new()
        foreach ($rawItem in $Only) {
            foreach ($piece in ($rawItem -split ',')) {
                $token = $piece.Trim()
                if ([string]::IsNullOrEmpty($token)) { continue }
                $resolvedPart = Resolve-PartName -Token $token -Parts $DefaultParts
                if ($null -eq $resolvedPart) {
                    Write-Host "ERROR: Unknown part '$token' in -Only."
                    Write-Host "Valid parts: $($DefaultParts -join ', ')"
                    exit 1
                }
                if ($seen.Add($resolvedPart)) {
                    $resolvedList.Add($resolvedPart)
                }
            }
        }
        if ($resolvedList.Count -eq 0) {
            Write-Host 'ERROR: -Only did not specify any valid parts.'
            exit 1
        }
        $selectedParts = $resolvedList.ToArray()
    } elseif ($From) {
        $fromPart = Resolve-PartName -Token $From -Parts $DefaultParts
        if ($null -eq $fromPart) {
            Write-Host "ERROR: Unknown part '$From' in -From."
            Write-Host "Valid parts: $($DefaultParts -join ', ')"
            exit 1
        }
        $startIndex = [Array]::IndexOf($DefaultParts, $fromPart)
        $selectedParts = @($DefaultParts[$startIndex..($DefaultParts.Count - 1)])
    } else {
        $selectedParts = @($DefaultParts)
    }

    $runId = if ($RunName) { $RunName } else { Get-Date -Format 'yyyyMMdd-HHmmss' }
    $runDir = Join-Path $resolvedBaseOutput $runId
    if (Test-Path -LiteralPath $runDir) {
        if ($RunName) {
            Write-Host "ERROR: Run directory '$runDir' already exists. Use -Resume $RunName or choose a different -RunName."
            exit 1
        }
        $runId = "$runId-$PID"
        $runDir = Join-Path $resolvedBaseOutput $runId
    }
    New-Item -ItemType Directory -Path $runDir -Force | Out-Null
    $statePath = Join-Path $runDir 'state.json'
    $summaryPath = Join-Path $runDir 'summary.txt'

    $partsState = @{}
    foreach ($part in $selectedParts) {
        $partsState[$part] = @{
            status       = 'PENDING'
            passed       = 0
            failed       = 0
            exit_code    = $null
            result_line  = ''
            log_file     = Get-PartLogFileName -Part $part -AllParts $DefaultParts
            started_at   = ''
            finished_at  = ''
            duration_sec = 0.0
        }
    }

    $nowStr = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    $state = @{
        run_name        = $runId
        created_at      = $nowStr
        updated_at      = $nowStr
        check_requested = [bool]$Check.IsPresent
        selected_parts  = @($selectedParts)
        parts           = $partsState
        check           = @{
            status       = 'NOT_RUN'
            errors       = 0
            exit_code    = $null
            result_line  = ''
            log_file     = 'check.log'
            duration_sec = 0.0
        }
    }
    Save-RunState -State $state -StatePath $statePath
    Write-SummaryFile -State $state -SummaryPath $summaryPath | Out-Null
    Write-Host "[RUN] Created run '$runId' in $runDir ($($selectedParts.Count) part(s))"
}

# Check if any work remains before waiting for the Godot lock.
$remainingParts = @($state.selected_parts | Where-Object { $state.parts[$_].status -ne 'PASS' })
$needCheck = ($state.check_requested -and $state.check.status -ne 'PASS')
if ($remainingParts.Count -eq 0 -and -not $needCheck) {
    Write-Host "[DONE] All selected parts already passed in run '$($state.run_name)'."
    $finalLines = Write-SummaryFile -State $state -SummaryPath $summaryPath
    $finalLines | ForEach-Object { Write-Host $_ }
    exit 0
}

# Check whether game/default_bus_layout.tres was already dirty before running Godot.
$busLayoutWasDirty = $false
$prevGitEap = $ErrorActionPreference
try {
    $ErrorActionPreference = 'Continue'
    $busStatusBefore = (& git -C $RepoRoot status --porcelain -- game/default_bus_layout.tres 2>$null) -join ''
    $busLayoutWasDirty = -not [string]::IsNullOrWhiteSpace($busStatusBefore)
} finally {
    $ErrorActionPreference = $prevGitEap
}

$runnerLabel = if ($Lane) {
    $Lane
} else {
    $leafName = Split-Path -Leaf $RepoRoot
    if ($leafName -ieq 'GAME_DEMO') { 'integrator' } else { $leafName }
}

# --- 4. Acquire Godot lock once and execute remaining parts ---
$lockAcquired = $false
try {
    $lockDir = Split-Path -Parent $LockPath
    if ($lockDir -and -not (Test-Path -LiteralPath $lockDir)) {
        New-Item -ItemType Directory -Path $lockDir -Force | Out-Null
    }
    while (-not $lockAcquired) {
        try {
            $lockStream = [System.IO.File]::Open(
                $LockPath,
                [System.IO.FileMode]::CreateNew,
                [System.IO.FileAccess]::Write,
                [System.IO.FileShare]::Read
            )
            $lockAcquired = $true
            try {
                $lockStamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
                $lockLine = "$runnerLabel, test_parts, $lockStamp, PID=$PID"
                $lockBytes = [System.Text.Encoding]::UTF8.GetBytes($lockLine + [Environment]::NewLine)
                $lockStream.Write($lockBytes, 0, $lockBytes.Length)
                $lockStream.Flush()
            } finally {
                $lockStream.Dispose()
            }
            Write-Host "[LOCK] Acquired $LockPath ($lockLine)"
        } catch [System.IO.IOException] {
            if (-not (Test-Path -LiteralPath $LockPath)) {
                throw
            }
            $holder = (Get-Content -LiteralPath $LockPath -ErrorAction SilentlyContinue) -join ' | '
            if ([string]::IsNullOrWhiteSpace($holder)) { $holder = '(empty)' }
            $lockItem = Get-Item -LiteralPath $LockPath -ErrorAction SilentlyContinue
            $staleNote = ''
            if ($lockItem -and ((Get-Date) - $lockItem.LastWriteTime) -gt [TimeSpan]::FromMinutes(60)) {
                $godotRunning = @(Get-Process -Name 'godot*' -ErrorAction SilentlyContinue)
                $pidAlive = $false
                if ($holder -match 'PID=(\d+)') {
                    $pidAlive = $null -ne (Get-Process -Id ([int]$Matches[1]) -ErrorAction SilentlyContinue)
                }
                if ($godotRunning.Count -eq 0 -and -not $pidAlive) {
                    $staleNote = ' [lock >60 min old with no godot* process]'
                }
            }
            Write-Host "[LOCK] Waiting 10s for $LockPath (held by: $holder)$staleNote"
            Start-Sleep -Seconds 10
        }
    }

    $partNumber = 0
    $totalSelected = $state.selected_parts.Count
    foreach ($part in $state.selected_parts) {
        $partNumber++
        $entry = $state.parts[$part]
        if ($entry.status -eq 'PASS') {
            Write-Host "[SKIP $partNumber/$totalSelected] $part already PASS ($($entry.result_line))"
            continue
        }

        $logPath = Join-Path $runDir $entry.log_file
        $entry.status = 'RUNNING'
        $entry.passed = 0
        $entry.failed = 0
        $entry.exit_code = $null
        $entry.result_line = ''
        $entry.started_at = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
        $entry.finished_at = ''
        $entry.duration_sec = 0.0
        $state.updated_at = $entry.started_at
        Save-RunState -State $state -StatePath $statePath
        Write-SummaryFile -State $state -SummaryPath $summaryPath | Out-Null

        Write-Host ''
        Write-Host "=== [$partNumber/$totalSelected] Running part: $part ==="
        $sw = [System.Diagnostics.Stopwatch]::StartNew()
        $runResult = Invoke-LoggedPwsh -ScriptPath $TestScript -ScriptArgs @('-Filter', $part) -LogPath $logPath
        $sw.Stop()

        $exitCode = [int]$runResult.exit_code
        $matchedResult = $null
        $passedCount = 0
        $failedCount = 0
        foreach ($line in $runResult.lines) {
            if ($line -match '^RESULT:\s*(\d+)\s+passed,\s*(\d+)\s+failed$') {
                $matchedResult = $line.Trim()
                $passedCount = [int]$Matches[1]
                $failedCount = [int]$Matches[2]
            }
        }

        $entry.passed = $passedCount
        $entry.failed = $failedCount
        $entry.exit_code = $exitCode
        $entry.finished_at = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
        $entry.duration_sec = [Math]::Round($sw.Elapsed.TotalSeconds, 2)
        if ($null -ne $matchedResult) {
            if ($exitCode -eq 0 -and $failedCount -eq 0) {
                $entry.status = 'PASS'
                $entry.result_line = $matchedResult
            } else {
                $entry.status = 'FAIL'
                $entry.result_line = if ($exitCode -ne 0 -and $failedCount -eq 0) {
                    "$matchedResult (exit $exitCode, engine error)"
                } else {
                    $matchedResult
                }
            }
        } else {
            $entry.status = 'FAIL'
            $entry.result_line = "RESULT: FAIL (missing runner result, exit $exitCode)"
        }

        $state.updated_at = $entry.finished_at
        Save-RunState -State $state -StatePath $statePath
        Write-SummaryFile -State $state -SummaryPath $summaryPath | Out-Null
        Write-Host "=== [$partNumber/$totalSelected] $($entry.status): $part | $($entry.result_line) ($($entry.duration_sec)s) ==="
    }

    if ($state.check_requested) {
        if ($state.check.status -eq 'PASS') {
            Write-Host "[SKIP check] check already PASS ($($state.check.result_line))"
        } else {
            $checkLogPath = Join-Path $runDir $state.check.log_file
            $state.check.status = 'RUNNING'
            $state.check.errors = 0
            $state.check.exit_code = $null
            $state.check.result_line = ''
            $state.check.duration_sec = 0.0
            $state.updated_at = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
            Save-RunState -State $state -StatePath $statePath
            Write-SummaryFile -State $state -SummaryPath $summaryPath | Out-Null

            Write-Host ''
            Write-Host '=== Running tools/check.ps1 ==='
            $checkSw = [System.Diagnostics.Stopwatch]::StartNew()
            $checkResult = Invoke-LoggedPwsh -ScriptPath $CheckScript -LogPath $checkLogPath
            $checkSw.Stop()

            $checkExit = [int]$checkResult.exit_code
            $checkMatched = $null
            $checkErrors = 0
            foreach ($line in $checkResult.lines) {
                if ($line -match '^RESULT:\s*check\s+(\d+)\s+error\(s\)$') {
                    $checkMatched = $line.Trim()
                    $checkErrors = [int]$Matches[1]
                }
            }

            $state.check.exit_code = $checkExit
            $state.check.errors = $checkErrors
            $state.check.duration_sec = [Math]::Round($checkSw.Elapsed.TotalSeconds, 2)
            if ($null -ne $checkMatched -and $checkExit -eq 0 -and $checkErrors -eq 0) {
                $state.check.status = 'PASS'
                $state.check.result_line = $checkMatched
            } else {
                $state.check.status = 'FAIL'
                $state.check.result_line = if ($null -ne $checkMatched) {
                    $checkMatched
                } else {
                    "RESULT: check FAIL (missing check result, exit $checkExit)"
                }
            }

            $state.updated_at = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
            Save-RunState -State $state -StatePath $statePath
            Write-SummaryFile -State $state -SummaryPath $summaryPath | Out-Null
            Write-Host "=== check $($state.check.status): $($state.check.result_line) ($($state.check.duration_sec)s) ==="
        }
    }
} finally {
    if (-not $busLayoutWasDirty) {
        $prevCleanupEap = $ErrorActionPreference
        try {
            $ErrorActionPreference = 'Continue'
            $busStatusAfter = (& git -C $RepoRoot status --porcelain -- game/default_bus_layout.tres 2>$null) -join ''
            if (-not [string]::IsNullOrWhiteSpace($busStatusAfter)) {
                Write-Host '[CLEANUP] Restoring game/default_bus_layout.tres modified by Godot...'
                & git -C $RepoRoot checkout -- game/default_bus_layout.tres 2>$null
            }
        } finally {
            $ErrorActionPreference = $prevCleanupEap
        }
    } else {
        Write-Host '[CLEANUP] Skipped restoring game/default_bus_layout.tres (already modified before run).'
    }

    if ($lockAcquired) {
        if (Test-Path -LiteralPath $LockPath) {
            Remove-Item -LiteralPath $LockPath -Force -ErrorAction SilentlyContinue
        }
        Write-Host "[LOCK] Released $LockPath"
        $lockAcquired = $false
    }
}

$finalSummary = Write-SummaryFile -State $state -SummaryPath $summaryPath
Write-Host ''
$finalSummary | ForEach-Object { Write-Host $_ }
Write-Host "Logs: $runDir"
Write-Host "Summary: $summaryPath"

$anyFailed = $false
foreach ($part in $state.selected_parts) {
    if ($state.parts[$part].status -ne 'PASS') {
        $anyFailed = $true
        break
    }
}
if ($state.check_requested -and $state.check.status -ne 'PASS') {
    $anyFailed = $true
}

exit ([int]$anyFailed)
