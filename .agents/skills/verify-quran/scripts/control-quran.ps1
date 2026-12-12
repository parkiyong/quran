param(
    [Parameter(Mandatory = $true, Position = 0)]
    [ValidateSet("seed", "launch", "doctor", "drive", "db-check", "cleanup")]
    [string]$Action,

    [string]$RunId = "default",
    [int]$Port = 0,
    [string]$Sql = "",
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$Rest
)

$ErrorActionPreference = "Stop"

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..\..\..")).Path
$StateRoot = Join-Path $env:TEMP "quran-verify-$RunId"
$DataDir = Join-Path $StateRoot "data"
$InstanceFile = Join-Path $StateRoot "instance.json"
$LogFile = Join-Path $StateRoot "flutter_run.log"
$ErrLogFile = Join-Path $StateRoot "flutter_run.err.log"
$DriverScript = Join-Path $PSScriptRoot "drive_quran.py"
$SeederScript = Join-Path $PSScriptRoot "seed_verify_data.py"

function Read-SharedText([string]$Path) {
    if (-not (Test-Path $Path)) { return "" }
    $fs = [System.IO.File]::Open($Path, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
    try {
        $sr = New-Object System.IO.StreamReader($fs)
        return $sr.ReadToEnd()
    } finally {
        $fs.Dispose()
    }
}

function Read-Instance {
    if (-not (Test-Path $InstanceFile)) {
        throw "No verification instance found at $InstanceFile. Run 'launch' first."
    }
    return Get-Content $InstanceFile -Raw | ConvertFrom-Json
}

switch ($Action) {
    "seed" {
        python $SeederScript $DataDir
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    }

    "launch" {
        New-Item -ItemType Directory -Force -Path $StateRoot | Out-Null
        if (-not (Test-Path (Join-Path $DataDir "quran_settings.json"))) {
            python $SeederScript $DataDir
            if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
        }

        if ($Port -eq 0) {
            $listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Loopback, 0)
            $listener.Start()
            $Port = $listener.LocalEndpoint.Port
            $listener.Stop()
        }

        $env:QURAN_DATA_DIR = $DataDir
        $flutterCmd = (Get-Command flutter.bat -ErrorAction SilentlyContinue).Source
        if (-not $flutterCmd) { $flutterCmd = "flutter" }

        $args = @(
            "run", "-d", "windows",
            "-t", "test_driver/main_verify.dart",
            "--debug",
            "--host-vmservice-port", "$Port",
            "--disable-service-auth-codes",
            "--no-dds"
        )

        $stdinFile = Join-Path $StateRoot "stdin.empty"
        Set-Content -Path $stdinFile -Value "" -NoNewline

        $proc = Start-Process -FilePath $flutterCmd `
            -ArgumentList $args `
            -WorkingDirectory $RepoRoot `
            -RedirectStandardInput $stdinFile `
            -RedirectStandardOutput $LogFile `
            -RedirectStandardError $ErrLogFile `
            -PassThru `
            -WindowStyle Hidden

        $vmUrl = $null
        $deadline = (Get-Date).AddSeconds(120)
        while ((Get-Date) -lt $deadline) {
            if ($proc.HasExited) {
                $errOut = if (Test-Path $ErrLogFile) { Get-Content $ErrLogFile -Raw } else { "" }
                $stdOut = if (Test-Path $LogFile) { Get-Content $LogFile -Raw } else { "" }
                throw "flutter run exited early ($($proc.ExitCode)).`nSTDOUT:`n$stdOut`nSTDERR:`n$errOut"
            }
            if (Test-Path $LogFile) {
                $text = Read-SharedText $LogFile
                if ($text -match "(http://127\.0\.0\.1:\d+/\S*)") {
                    $vmUrl = $Matches[1].TrimEnd("/")
                    break
                }
            }
            Start-Sleep -Milliseconds 500
        }

        if (-not $vmUrl) {
            Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue
            throw "Timed out waiting for Flutter VM Service URL in $LogFile"
        }

        $wsUrl = ($vmUrl -replace "^http://", "ws://") + "/ws"

        # Find the spawned quran.exe child process so cleanup kills only our instance
        $appPid = $null
        $exePath = Join-Path $RepoRoot "build\windows\x64\runner\Debug\quran.exe"
        $childDeadline = (Get-Date).AddSeconds(15)
        while ((Get-Date) -lt $childDeadline -and -not $appPid) {
            $candidates = Get-CimInstance Win32_Process -Filter "Name = 'quran.exe'" |
                Where-Object { $_.ExecutablePath -eq $exePath }
            if ($candidates) {
                $appPid = ($candidates | Sort-Object CreationDate -Descending | Select-Object -First 1).ProcessId
            } else {
                Start-Sleep -Milliseconds 300
            }
        }

        $meta = [ordered]@{
            runId      = $RunId
            flutterPid = $proc.Id
            appPid     = $appPid
            vmUrl      = $vmUrl
            wsUrl      = $wsUrl
            dataDir    = $DataDir
            repoRoot   = $RepoRoot
            startedAt  = (Get-Date).ToString("o")
        }
        $meta | ConvertTo-Json | Set-Content -Path $InstanceFile -Encoding UTF8

        # Wait until Flutter Driver reports healthy
        $healthy = $false
        $hDeadline = (Get-Date).AddSeconds(30)
        while ((Get-Date) -lt $hDeadline) {
            $out = & python $DriverScript health --vm-url $vmUrl 2>&1
            if ($LASTEXITCODE -eq 0 -and ($out -match "health=ok")) {
                $healthy = $true
                break
            }
            Start-Sleep -Milliseconds 500
        }
        if (-not $healthy) {
            throw "App launched but Flutter Driver health check failed at $vmUrl"
        }

        Write-Output "READY runId=$RunId appPid=$appPid vmUrl=$vmUrl dataDir=$DataDir"
    }

    "doctor" {
        $inst = Read-Instance
        $appAlive = $false
        if ($inst.appPid) {
            $p = Get-Process -Id $inst.appPid -ErrorAction SilentlyContinue
            $appAlive = $null -ne $p -and -not $p.HasExited
        }
        if (-not $appAlive) {
            throw "Doctor failed: appPid $($inst.appPid) is not running."
        }
        if (-not (Test-Path $inst.dataDir)) {
            throw "Doctor failed: dataDir $($inst.dataDir) is missing."
        }
        $out = & python $DriverScript health --vm-url $inst.vmUrl 2>&1
        if ($LASTEXITCODE -ne 0 -or -not ($out -match "health=ok")) {
            throw "Doctor failed: driver health check returned: $out"
        }
        Write-Output "DOCTOR_OK runId=$($inst.runId) appPid=$($inst.appPid) vmUrl=$($inst.vmUrl) dataDir=$($inst.dataDir)"
    }

    "drive" {
        $inst = Read-Instance
        $driveArgs = @($DriverScript) + $Rest + @("--vm-url", $inst.vmUrl)
        & python @driveArgs
        exit $LASTEXITCODE
    }

    "db-check" {
        $inst = Read-Instance
        $bmDb = Join-Path $inst.dataDir "databases\quran_bookmarks.db"
        $settingsPath = Join-Path $inst.dataDir "quran_settings.json"
        if ($Sql) {
            python -c "import sqlite3, json, sys; c=sqlite3.connect(sys.argv[1]); print(json.dumps(c.execute(sys.argv[2]).fetchall()))" $bmDb $Sql
            exit $LASTEXITCODE
        } else {
            Write-Output "=== quran_settings.json ==="
            if (Test-Path $settingsPath) { Get-Content $settingsPath -Raw }
            Write-Output "=== quran_bookmarks.db ==="
            if (Test-Path $bmDb) {
                python -c "import sqlite3, json, sys; c=sqlite3.connect(sys.argv[1]); print(json.dumps({'bookmarks': c.execute('SELECT _id, sura, ayah, page FROM bookmarks').fetchall(), 'tags': c.execute('SELECT _id, name FROM tags').fetchall(), 'recent': c.execute('SELECT page FROM last_pages').fetchall()}))" $bmDb
            } else {
                Write-Output "bookmarks db not created yet"
            }
        }
    }

    "cleanup" {
        if (Test-Path $InstanceFile) {
            $inst = Get-Content $InstanceFile -Raw | ConvertFrom-Json
            if ($inst.appPid) {
                Stop-Process -Id $inst.appPid -Force -ErrorAction SilentlyContinue
            }
            if ($inst.flutterPid) {
                Stop-Process -Id $inst.flutterPid -Force -ErrorAction SilentlyContinue
            }
        }
        if (Test-Path $StateRoot) {
            Remove-Item -Recurse -Force $StateRoot -ErrorAction SilentlyContinue
        }
        Write-Output "CLEANED runId=$RunId"
    }
}
