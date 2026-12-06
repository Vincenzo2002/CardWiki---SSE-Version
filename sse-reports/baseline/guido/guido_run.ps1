<#
.SYNOPSIS
    Starts, stops or checks GUIDO (backend on port 5005, frontend on port 3000).

.DESCRIPTION
    GUIDO needs a classic GitHub personal access token with the scopes
    repo, write:discussion, project and user. Save it in a file next to this
    script, named .env (ignored by Git), with one line:

        GUIDO_PAT=<your token>

    The token is passed to the backend container through the environment of
    this PowerShell process (docker create -e PAT), so it never appears on the
    command line, in an image or in a committed file.

    WARNING: GUIDO itself sends the token to csDetector as a URL parameter
    (/getSmells?...&pat=<token>), so it appears in plain text in the backend
    log (docker logs guido-backend). Never share or commit that log, remove
    the containers with -Action stop when done, and revoke the token after
    the analysis.

.EXAMPLE
    .\sse-reports\baseline\guido\guido_run.ps1 -Action start
    .\sse-reports\baseline\guido\guido_run.ps1 -Action status
    .\sse-reports\baseline\guido\guido_run.ps1 -Action stop
#>
param(
    [ValidateSet('start', 'stop', 'status')]
    [string]$Action = 'start',
    [string]$EnvFile = (Join-Path $PSScriptRoot '.env'),
    # x86-64 images; on ARM64 (e.g. Apple Silicon) use leopoldotodisco/guido-*:1.0
    [string]$BackendImage = 'benedettoscala/guido-backend:1.0',
    [string]$FrontendImage = 'benedettoscala/guido-frontend:1.0',
    [int]$ReadyTimeoutSeconds = 600
)

$ErrorActionPreference = 'Stop'
$backend = 'guido-backend'
$frontend = 'guido-frontend'

function Remove-GuidoContainers {
    foreach ($name in $backend, $frontend) {
        if (docker ps -aq --filter "name=^$name$") { docker rm -f $name | Out-Null }
    }
}

switch ($Action) {
    'stop' {
        Remove-GuidoContainers
        Write-Host 'GUIDO containers removed.'
    }
    'status' {
        docker ps -a --filter 'name=guido-' --format 'table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}'
    }
    'start' {
        if (-not (Test-Path $EnvFile)) { throw "Token file not found: $EnvFile (expected a line GUIDO_PAT=<token>)" }
        $line = Get-Content $EnvFile | Where-Object { $_ -match '^\s*GUIDO_PAT\s*=' } | Select-Object -First 1
        if (-not $line) { throw "No GUIDO_PAT=... line in $EnvFile" }
        $env:PAT = ($line -replace '^\s*GUIDO_PAT\s*=\s*', '').Trim().Trim('"')
        if (-not $env:PAT) { throw 'GUIDO_PAT is empty' }

        try {
            Remove-GuidoContainers
            docker create --name $backend -e PAT -p 5005:5005 $BackendImage | Out-Null
        } finally {
            Remove-Item Env:PAT -ErrorAction SilentlyContinue
        }

        # Workaround: in the 1.0 backend image, csDetector clones every repository
        # with --branch=main (repoLoader.py), so repositories whose default branch is
        # not "main" (CardWiki uses "master") fail to clone. Removing that argument
        # makes git clone the repository's default branch. Nothing else is changed.
        $tmp = Join-Path ([IO.Path]::GetTempPath()) 'guido-repoLoader.py'
        docker cp "${backend}:/app/repoLoader.py" $tmp | Out-Null
        $src = [IO.File]::ReadAllText($tmp)
        $patched = $src -replace '(?m)^\s*branch="main",\r?\n', ''
        if ($patched -eq $src) { Write-Warning 'repoLoader.py: branch="main" not found, no patch applied' }
        [IO.File]::WriteAllText($tmp, $patched)
        docker cp $tmp "${backend}:/app/repoLoader.py" | Out-Null
        Remove-Item $tmp

        docker start $backend | Out-Null
        docker run -d --name $frontend -p 3000:3000 $FrontendImage | Out-Null

        # The backend downloads its language models from Hugging Face at start-up
        # (about 1 GB on the first start). The port mapping accepts connections
        # before the agent is ready, so wait for its log line instead.
        Write-Host "Waiting for the GUIDO agent on port 5005 (up to $ReadyTimeoutSeconds s)..."
        $deadline = (Get-Date).AddSeconds($ReadyTimeoutSeconds)
        $ready = $false
        while ((Get-Date) -lt $deadline) {
            if (-not (docker ps -q --filter "name=^$backend$")) {
                throw 'The backend container stopped; check: docker logs guido-backend'
            }
            # via cmd: in Windows PowerShell 5.1, stderr lines of a native command
            # become terminating errors under $ErrorActionPreference = 'Stop'
            if ((cmd /c "docker logs $backend 2>&1" | Out-String) -match 'Running on http://127\.0\.0\.1:5005') { $ready = $true; break }
            Start-Sleep -Seconds 5
        }
        if (-not $ready) { throw 'Timed out waiting for the backend; check: docker logs guido-backend' }
        Write-Host 'GUIDO is running: open http://localhost:3000'
    }
}
