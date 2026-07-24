<#
Office C2R Update + Hold Windows Update Services Stopped (except BITS)

- Keeps Windows Update-related services stopped while Office updates.
- Leaves BITS untouched.
- Triggers Office Click-to-Run update and waits until it really finishes (process monitoring).
- Restores original service startup types and running states after completion.

Run as Administrator.
#>

#Requires -RunAsAdministrator
$ErrorActionPreference = "Stop"

# =========================
# CONFIG
# =========================
$LoopIntervalSeconds = 5

# Services to keep stopped (BITS excluded)
$ServicesToHoldStopped = @(
    "wuauserv",      # Windows Update
    "UsoSvc",        # Update Orchestrator
    "WaaSMedicSvc",  # Windows Update Medic (may resist)
    "DoSvc"          # Delivery Optimization
)

# Office Click-to-Run client locations
$OfficeC2RPaths = @(
    "$env:ProgramFiles\Common Files\microsoft shared\ClickToRun\OfficeC2RClient.exe",
    "$env:ProgramFiles(x86)\Common Files\microsoft shared\ClickToRun\OfficeC2RClient.exe"
)

# =========================
# HELPERS
# =========================
function Set-ServiceStartMode {
    param(
        [Parameter(Mandatory)] [string]$Name,
        [Parameter(Mandatory)] [ValidateSet("Auto","Manual","Disabled")] [string]$Mode
    )
    $modeArg = switch ($Mode) {
        "Auto"     { "auto" }
        "Manual"   { "demand" }
        "Disabled" { "disabled" }
    }
    # sc.exe needs this exact spacing: start= auto|demand|disabled
    & sc.exe config $Name start= $modeArg | Out-Null
}

function Get-ServiceStateSnapshot {
    param([string[]]$Names)

    $snap = @{}
    foreach ($n in $Names) {
        $svc = Get-Service -Name $n -ErrorAction SilentlyContinue
        if ($null -eq $svc) { continue }

        $cim = Get-CimInstance Win32_Service -Filter "Name='$n'" -ErrorAction SilentlyContinue
        $snap[$n] = [pscustomobject]@{
            Name       = $n
            WasRunning = ($svc.Status -eq "Running")
            StartMode  = $cim.StartMode  # Auto, Manual, Disabled
        }
    }
    return $snap
}

function Find-OfficeC2RClient {
    foreach ($p in $OfficeC2RPaths) {
        if (Test-Path $p) { return $p }
    }
    return $null
}

function Wait-OfficeC2RUpdateComplete {
    param(
        [int]$PollSeconds = 5,
        [int]$StableRounds = 8
    )

    Write-Host "==> Menunggu update Office benar-benar selesai (monitor proses Click-to-Run)..." -ForegroundColor Cyan

    $stable = 0
    while ($true) {
        $procs = Get-Process -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -in @("OfficeC2RClient","OfficeClickToRun") }

        if (($null -eq $procs) -or ($procs.Count -eq 0)) {
            $stable++
        } else {
            $stable = 0
        }

        if ($stable -ge $StableRounds) { break }

        Start-Sleep -Seconds $PollSeconds
    }

    Write-Host "==> Tidak terdeteksi proses update Office aktif. Lanjut cleanup..." -ForegroundColor Green
}

# =========================
# MAIN
# =========================
Write-Host "Office Update helper starting..." -ForegroundColor Green

# Snapshot initial service state so we can restore later
$originalSnapshot = Get-ServiceStateSnapshot -Names $ServicesToHoldStopped

# Start holder job: keeps WU-related services stopped
$holderJob = Start-Job -ScriptBlock {
    param($Names, $IntervalSeconds)

    function Set-ServiceStartMode {
        param([string]$Name, [string]$Mode)
        $modeArg = switch ($Mode) {
            "Auto"     { "auto" }
            "Manual"   { "demand" }
            "Disabled" { "disabled" }
        }
        & sc.exe config $Name start= $modeArg | Out-Null
    }

    while ($true) {
        foreach ($n in $Names) {
            $svc = Get-Service -Name $n -ErrorAction SilentlyContinue
            if ($null -eq $svc) { continue }

            # Reduce auto-restart attempts (Medic may still fight; loop keeps winning)
            try { Set-ServiceStartMode -Name $n -Mode "Manual" } catch {}

            if ($svc.Status -ne "Stopped") {
                try { Stop-Service -Name $n -Force -ErrorAction SilentlyContinue } catch {}
            }
        }
        Start-Sleep -Seconds $IntervalSeconds
    }
} -ArgumentList ($ServicesToHoldStopped, $LoopIntervalSeconds)

try {
    Start-Sleep -Seconds 2

    # Find Office C2R client
    $c2r = Find-OfficeC2RClient
    if (-not $c2r) {
        throw "OfficeC2RClient.exe tidak ditemukan. Pastikan Office Click-to-Run terpasang."
    }

    Write-Host "==> Menjalankan update Office via Click-to-Run:" -ForegroundColor Yellow
    Write-Host "    $c2r" -ForegroundColor DarkYellow

    # Trigger update (often returns quickly; update continues in background)
    $args = "/update user"
    Start-Process -FilePath $c2r -ArgumentList $args | Out-Null

    # Wait until update completes (process monitoring)
    Wait-OfficeC2RUpdateComplete -PollSeconds 5 -StableRounds 8

    Write-Host "==> Office update (kemungkinan besar) sudah selesai." -ForegroundColor Green
}
finally {
    # Stop the holder job (NO Stop-Job -Force; not supported in Windows PowerShell 5.1)
    if ($holderJob) {
        try { Stop-Job -Job $holderJob -ErrorAction SilentlyContinue | Out-Null } catch {}
        try { Remove-Job -Job $holderJob -Force -ErrorAction SilentlyContinue | Out-Null } catch {}
    }

    Write-Host "==> Mengembalikan service ke kondisi semula..." -ForegroundColor Cyan

    foreach ($kv in $originalSnapshot.GetEnumerator()) {
        $name  = $kv.Key
        $state = $kv.Value

        # Restore startup mode
        try { Set-ServiceStartMode -Name $name -Mode $state.StartMode } catch {}

        # Restore running state
        try {
            if ($state.WasRunning) {
                Start-Service -Name $name -ErrorAction SilentlyContinue
            } else {
                Stop-Service -Name $name -Force -ErrorAction SilentlyContinue
            }
        } catch {}
    }

    Write-Host "Done. Windows Update services dikembalikan (BITS tidak pernah dimatikan)." -ForegroundColor Green
}