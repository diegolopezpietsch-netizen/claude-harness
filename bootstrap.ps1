# Fresh-PC setup: installs the tools the harness relies on (skips what's already there), then runs install.ps1.
# Prereqs: Windows 10/11 with winget, Claude Code installed and logged in once (`claude`), this repo cloned.
# Usage: powershell -ExecutionPolicy Bypass -File bootstrap.ps1
$ErrorActionPreference = 'Continue'
function Say($m) { Write-Host "[bootstrap] $m" }
function Refresh-Path { $env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User') + ';' + (Join-Path $env:USERPROFILE '.local\bin') }

$tools = @(
  @{ id = 'Git.Git';                           cmd = 'git' },     # also provides Git Bash, which runs the hooks
  @{ id = 'jqlang.jq';                         cmd = 'jq' },
  @{ id = 'GitHub.cli';                        cmd = 'gh' },
  @{ id = 'OpenJS.NodeJS.LTS';                 cmd = 'node' },
  @{ id = 'Python.Python.3.13';                cmd = 'python' },
  @{ id = 'astral-sh.uv';                      cmd = 'uv' },
  @{ id = 'JohnMacFarlane.Pandoc';             cmd = 'pandoc' },
  @{ id = 'TheDocumentFoundation.LibreOffice'; path = 'C:\Program Files\LibreOffice\program\soffice.exe' }
)
Refresh-Path
foreach ($t in $tools) {
  $have = if ($t.path) { Test-Path $t.path } else {
    $c = Get-Command $t.cmd -ErrorAction SilentlyContinue
    $c -and ($c.Source -notlike '*WindowsApps*')   # the Store "python" alias is not a real install
  }
  if ($have) { Say "ok: $($t.id)"; continue }
  Say "installing $($t.id) ..."
  winget install --id $t.id -e --silent --accept-package-agreements --accept-source-agreements | Out-Null
  Refresh-Path
}

if (-not (Get-Command claude -ErrorAction SilentlyContinue)) {
  Say 'Claude Code not found. Install it (https://code.claude.com/docs/en/setup), run `claude` once to log in, then re-run this script.'
  exit 1
}
$gh = Get-Command gh -ErrorAction SilentlyContinue
if ($gh -and -not ((& gh auth status 2>&1 | Out-String) -match 'Logged in')) {
  Say 'GitHub CLI not logged in: running `gh auth login` (needed for git identity and private repos).'
  & gh auth login
}

& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'install.ps1')
Say 'done. Restart Claude Code (and any open terminals, so the new PATH applies).'
