<#
.SYNOPSIS
    GitVerse Disaster Recovery Lab Setup Script (PowerShell)
.DESCRIPTION
    Supported OS/Shell: Windows PowerShell 5.1+ / PowerShell 7+ (pwsh) with git installed.
    Safety: Creates an isolated temporary directory and never modifies global Git config
            or any repository outside the created sandbox directory.
.PARAMETER Scenario
    One of: wrong-commit, deleted-files, lost-commit, wrong-branch,
            merge-conflict, unwanted-changes, pushed-changes, exposed-secrets
.PARAMETER BaseDir
    Optional parent directory where the isolated sandbox directory should be created.
    Defaults to [System.IO.Path]::GetTempPath().
.EXAMPLE
    .\setup-lab.ps1 -Scenario lost-commit
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [ValidateSet(
        "wrong-commit",
        "deleted-files",
        "lost-commit",
        "wrong-branch",
        "merge-conflict",
        "unwanted-changes",
        "pushed-changes",
        "exposed-secrets"
    )]
    [string]$Scenario,

    [Parameter(Mandatory = $false)]
    [string]$BaseDir = [System.IO.Path]::GetTempPath()
)

$ErrorActionPreference = "Stop"

# Pre-flight verification
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    throw "git is not installed or not on PATH."
}

if (-not (Test-Path -Path $BaseDir)) {
    New-Item -ItemType Directory -Path $BaseDir -Force | Out-Null
}

$randomTag = [System.Guid]::NewGuid().ToString("N").Substring(0, 8)
$Sandbox = Join-Path $BaseDir "gitverse-lab-$Scenario-$randomTag"
New-Item -ItemType Directory -Path $Sandbox -Force | Out-Null

function Write-Utf8Lf {
    param([string]$Path, [string]$Content)
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($Path, $Content.Replace("`r`n", "`n"), $utf8NoBom)
}

function Invoke-Git {
    param(
        [string[]]$GitArgs,
        [switch]$AllowFailure
    )
    $prev = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    & git @GitArgs 2>&1 | Out-Null
    $code = $LASTEXITCODE
    $ErrorActionPreference = $prev
    if (-not $AllowFailure -and $code -ne 0) {
        throw "git command failed (exit $code): git $($GitArgs -join ' ')"
    }
}

function Init-LocalRepo {
    param([string]$RepoPath)
    New-Item -ItemType Directory -Path $RepoPath -Force | Out-Null
    Invoke-Git @("-C", $RepoPath, "init", "-b", "main")
    Invoke-Git @("-C", $RepoPath, "config", "--local", "user.name", "GitVerse Learner")
    Invoke-Git @("-C", $RepoPath, "config", "--local", "user.email", "learner@gitverse.local")
}

switch ($Scenario) {
    "wrong-commit" {
        $repo = Join-Path $Sandbox "repo"
        Init-LocalRepo $repo
        Write-Utf8Lf (Join-Path $repo "app.py") "def add(a, b): return a + b`n"
        Invoke-Git @("-C", $repo, "add", "app.py")
        Invoke-Git @("-C", $repo, "commit", "-m", "C1: initial calculator")
        Write-Utf8Lf (Join-Path $repo "app.py") "def add(a, b): return a + b`ndef sub(a, b): return a - b`n"
        Write-Utf8Lf (Join-Path $repo "debug.tmp") "TEMP_DEBUG=1`n"
        Invoke-Git @("-C", $repo, "add", "app.py", "debug.tmp")
        Invoke-Git @("-C", $repo, "commit", "-m", "Add subtratcion featre")
    }
    "deleted-files" {
        $repo = Join-Path $Sandbox "repo"
        Init-LocalRepo $repo
        Write-Utf8Lf (Join-Path $repo "README.md") "# Project`n"
        Write-Utf8Lf (Join-Path $repo "app.py") "print(`"critical logic`")`n"
        Write-Utf8Lf (Join-Path $repo "config.json") "{`"env`": `"prod`"}`n"
        Invoke-Git @("-C", $repo, "add", ".")
        Invoke-Git @("-C", $repo, "commit", "-m", "C1: initial project")
        Invoke-Git @("-C", $repo, "rm", "config.json")
        Invoke-Git @("-C", $repo, "commit", "-m", "C2: accidentally remove config.json")
        Write-Utf8Lf (Join-Path $repo "README.md") "# Project`nUpdated docs`n"
        Invoke-Git @("-C", $repo, "add", "README.md")
        Invoke-Git @("-C", $repo, "commit", "-m", "C3: update README")
        Remove-Item (Join-Path $repo "app.py")
    }
    "lost-commit" {
        $repo = Join-Path $Sandbox "repo"
        Init-LocalRepo $repo
        Write-Utf8Lf (Join-Path $repo "base.txt") "base`n"
        Invoke-Git @("-C", $repo, "add", "base.txt")
        Invoke-Git @("-C", $repo, "commit", "-m", "C1: base")
        Invoke-Git @("-C", $repo, "switch", "-c", "feat/critical")
        Write-Utf8Lf (Join-Path $repo "engine.py") "step 1`n"
        Invoke-Git @("-C", $repo, "add", "engine.py")
        Invoke-Git @("-C", $repo, "commit", "-m", "F1: engine core")
        Write-Utf8Lf (Join-Path $repo "engine.py") "step 1`nstep 2`n"
        Invoke-Git @("-C", $repo, "add", "engine.py")
        Invoke-Git @("-C", $repo, "commit", "-m", "F2: critical algorithm")
        Invoke-Git @("-C", $repo, "switch", "main")
        Invoke-Git @("-C", $repo, "branch", "-D", "feat/critical")
    }
    "wrong-branch" {
        $repo = Join-Path $Sandbox "repo"
        Init-LocalRepo $repo
        Write-Utf8Lf (Join-Path $repo "README.md") "# Shop`n"
        Invoke-Git @("-C", $repo, "add", "README.md")
        Invoke-Git @("-C", $repo, "commit", "-m", "C1: baseline main")
        Write-Utf8Lf (Join-Path $repo "payments.py") "pay()`n"
        Invoke-Git @("-C", $repo, "add", "payments.py")
        Invoke-Git @("-C", $repo, "commit", "-m", "C2: start payments")
        Write-Utf8Lf (Join-Path $repo "payments.py") "pay()`nrefund()`n"
        Invoke-Git @("-C", $repo, "add", "payments.py")
        Invoke-Git @("-C", $repo, "commit", "-m", "C3: add refund")
    }
    "merge-conflict" {
        $repo = Join-Path $Sandbox "repo"
        Init-LocalRepo $repo
        Write-Utf8Lf (Join-Path $repo "settings.py") "MAX_RETRIES = 3`nTIMEOUT = 10`n"
        Write-Utf8Lf (Join-Path $repo "legacy.py") "def old_fn(): return 1`n"
        Invoke-Git @("-C", $repo, "add", ".")
        Invoke-Git @("-C", $repo, "commit", "-m", "C1: initial config and legacy helper")
        Invoke-Git @("-C", $repo, "switch", "-c", "feat/cleanup")
        Write-Utf8Lf (Join-Path $repo "settings.py") "MAX_RETRIES = 5`nTIMEOUT = 10`n"
        Invoke-Git @("-C", $repo, "rm", "legacy.py")
        Invoke-Git @("-C", $repo, "add", "settings.py")
        Invoke-Git @("-C", $repo, "commit", "-m", "F1: bump retries and remove legacy.py")
        Invoke-Git @("-C", $repo, "switch", "main")
        Write-Utf8Lf (Join-Path $repo "settings.py") "MAX_RETRIES = 4`nTIMEOUT = 15`n"
        Write-Utf8Lf (Join-Path $repo "legacy.py") "def old_fn(): return 2`n"
        Invoke-Git @("-C", $repo, "add", ".")
        Invoke-Git @("-C", $repo, "commit", "-m", "C2: bump timeout and update legacy.py")
        Invoke-Git @("-C", $repo, "merge", "feat/cleanup") -AllowFailure
    }
    "unwanted-changes" {
        $repo = Join-Path $Sandbox "repo"
        Init-LocalRepo $repo
        Write-Utf8Lf (Join-Path $repo "app.conf") "PORT=8080`nHOST=localhost`n"
        Write-Utf8Lf (Join-Path $repo "main.py") "print(`"ok`")`n"
        Invoke-Git @("-C", $repo, "add", ".")
        Invoke-Git @("-C", $repo, "commit", "-m", "C1: clean baseline")
        Write-Utf8Lf (Join-Path $repo "app.conf") "PORT=9999`nHOST=broken`n"
        Invoke-Git @("-C", $repo, "add", "app.conf")
        Write-Utf8Lf (Join-Path $repo "main.py") "print(`"broken debug`")`n"
        Write-Utf8Lf (Join-Path $repo "junk.tmp") "junk`n"
    }
    "pushed-changes" {
        $origin = Join-Path $Sandbox "origin.git"
        $dev1 = Join-Path $Sandbox "dev1"
        $dev2 = Join-Path $Sandbox "dev2"
        Invoke-Git @("init", "--bare", "-b", "main", $origin)
        Invoke-Git @("clone", $origin, $dev1)
        Invoke-Git @("-C", $dev1, "config", "--local", "user.name", "Dev One")
        Invoke-Git @("-C", $dev1, "config", "--local", "user.email", "dev1@gitverse.local")
        Write-Utf8Lf (Join-Path $dev1 "math.py") "DIVISOR = 2`n"
        Invoke-Git @("-C", $dev1, "add", "math.py")
        Invoke-Git @("-C", $dev1, "commit", "-m", "C1: stable math")
        Write-Utf8Lf (Join-Path $dev1 "math.py") "DIVISOR = 0`n"
        Invoke-Git @("-C", $dev1, "add", "math.py")
        Invoke-Git @("-C", $dev1, "commit", "-m", "C2: buggy zero divisor")
        Write-Utf8Lf (Join-Path $dev1 "README.md") "# Math`n"
        Invoke-Git @("-C", $dev1, "add", "README.md")
        Invoke-Git @("-C", $dev1, "commit", "-m", "C3: add docs")
        Invoke-Git @("-C", $dev1, "push", "-u", "origin", "main")
        Invoke-Git @("clone", $origin, $dev2)
        Invoke-Git @("-C", $dev2, "config", "--local", "user.name", "Dev Two")
        Invoke-Git @("-C", $dev2, "config", "--local", "user.email", "dev2@gitverse.local")
    }
    "exposed-secrets" {
        $origin = Join-Path $Sandbox "origin.git"
        $app = Join-Path $Sandbox "app"
        Invoke-Git @("init", "--bare", "-b", "main", $origin)
        Invoke-Git @("clone", $origin, $app)
        Invoke-Git @("-C", $app, "config", "--local", "user.name", "GitVerse Learner")
        Invoke-Git @("-C", $app, "config", "--local", "user.email", "learner@gitverse.local")
        Write-Utf8Lf (Join-Path $app "README.md") "# App`n"
        Invoke-Git @("-C", $app, "add", "README.md")
        Invoke-Git @("-C", $app, "commit", "-m", "C1: init")
        Write-Utf8Lf (Join-Path $app ".env") "API_KEY=EXAMPLE_DUMMY_TOKEN_DO_NOT_USE`n"
        Invoke-Git @("-C", $app, "add", ".env")
        Invoke-Git @("-C", $app, "commit", "-m", "C2: oops committed .env")
        Write-Utf8Lf (Join-Path $app "main.py") "print(`"running`")`n"
        Invoke-Git @("-C", $app, "add", "main.py")
        Invoke-Git @("-C", $app, "commit", "-m", "C3: add main")
        Invoke-Git @("-C", $app, "push", "-u", "origin", "main")
    }
}

Write-Host "========================================"
Write-Host "GitVerse Disaster Recovery Lab Ready!"
Write-Host "Scenario : $Scenario"
Write-Host "Sandbox  : $Sandbox"
Write-Host "----------------------------------------"
if (Test-Path (Join-Path $Sandbox "repo")) {
    Write-Host "Enter repo : Set-Location `"$Sandbox\repo`""
} elseif (Test-Path (Join-Path $Sandbox "dev1")) {
    Write-Host "Enter dev1 : Set-Location `"$Sandbox\dev1`""
    Write-Host "Enter dev2 : Set-Location `"$Sandbox\dev2`""
} elseif (Test-Path (Join-Path $Sandbox "app")) {
    Write-Host "Enter app  : Set-Location `"$Sandbox\app`""
}
Write-Host "Cleanup    : Remove-Item -Recurse -Force `"$Sandbox`""
Write-Host "========================================"
