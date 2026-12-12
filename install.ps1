# Installs the harness from this repo into ~/.claude. Safe to re-run: backs up what it replaces, merges settings.json.
# Usage: powershell -ExecutionPolicy Bypass -File install.ps1 [-SkipPlugins] [-Force]
param([switch]$SkipPlugins, [switch]$Force)
$ErrorActionPreference = 'Continue'  # native tools write to stderr; failures are checked explicitly
$repo   = $PSScriptRoot
$src    = Join-Path $repo 'harness'
$target = Join-Path $env:USERPROFILE '.claude'
$ts     = Get-Date -Format 'yyyyMMdd-HHmmss'
$backup = Join-Path $target "backups\harness-$ts"
$utf8   = New-Object System.Text.UTF8Encoding($false)
function Say($m) { Write-Host "[harness] $m" }

# Tools: refresh PATH so freshly installed tools resolve in this process.
$env:Path = [Environment]::GetEnvironmentVariable('Path','User') + ';' + [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + (Join-Path $env:USERPROFILE '.local\bin')
$jq = (Get-Command jq -ErrorAction SilentlyContinue).Source
if (-not $jq) { $jq = Get-ChildItem "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\jqlang.jq_*\jq.exe" -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName }
if (-not $jq) { throw 'jq not found. Install it: winget install jqlang.jq' }
$claude = (Get-Command claude -ErrorAction SilentlyContinue).Source

New-Item -ItemType Directory -Force -Path $target, $backup | Out-Null

# 1. Copy managed files, file by file, tracked in a manifest of hashes.
#    - A file you edited in ~/.claude since the last install stops the install (unless -Force), so edits made by
#      /revise-claude-md or by hand are never silently overwritten: move them into the repo first.
#    - Files you added yourself are never touched. Files a previous harness version installed and this one
#      dropped are removed (after backup).
$manifestPath = Join-Path $target 'harness-manifest.json'
$old = @{}
if (Test-Path $manifestPath) { (Get-Content $manifestPath -Raw | ConvertFrom-Json).PSObject.Properties | ForEach-Object { $old[$_.Name] = $_.Value } }
function Hash($p) { (Get-FileHash $p -Algorithm SHA256).Hash }
$files = @('CLAUDE.md')
foreach ($dir in 'hooks','catalog','library','templates','skills','agents') {
  Get-ChildItem (Join-Path $src $dir) -Recurse -File | ForEach-Object { $files += $_.FullName.Substring($src.Length + 1) }
}
$new = @{}; $conflicts = @()
foreach ($rel in $files) {
  $s = Join-Path $src $rel; $d = Join-Path $target $rel; $new[$rel] = Hash $s
  if ((Test-Path $d) -and $old.ContainsKey($rel)) {
    $h = Hash $d
    if ($h -ne $old[$rel] -and $h -ne $new[$rel]) { $conflicts += $rel }
  }
}
if ($conflicts.Count -and -not $Force) {
  Say 'edited since last install (merge into the repo, or re-run with -Force to overwrite; a backup is kept):'
  $conflicts | ForEach-Object { Write-Host "  ~/.claude/$_" }
  exit 1
}
function Backup($rel) {
  $d = Join-Path $target $rel
  if (Test-Path $d) { $b = Join-Path $backup $rel; New-Item -ItemType Directory -Force -Path (Split-Path $b) | Out-Null; Copy-Item $d $b -Force }
}
foreach ($rel in $files) {
  $d = Join-Path $target $rel
  if ((Test-Path $d) -and ((Hash $d) -eq $new[$rel])) { continue }
  Backup $rel
  New-Item -ItemType Directory -Force -Path (Split-Path $d) | Out-Null
  Copy-Item (Join-Path $src $rel) $d -Force -ErrorAction Stop
}
foreach ($rel in $old.Keys) {
  if (-not $new.ContainsKey($rel) -and (Test-Path (Join-Path $target $rel))) { Backup $rel; Remove-Item (Join-Path $target $rel) -Force }
}
[IO.File]::WriteAllText($manifestPath, ($new | ConvertTo-Json), $utf8)
if (Test-Path (Join-Path $target 'settings.json')) { Backup 'settings.json' }
Say "files synced ($($files.Count) managed; backup: $backup)"

# 2. Plugins (before settings, so the merge decides what is enabled globally).
if (-not $SkipPlugins -and $claude) {
  & $claude plugin marketplace add anthropics/claude-plugins-official 2>&1 | Out-Null
  & $claude plugin marketplace add anthropics/skills 2>&1 | Out-Null
  $plugins = @('document-skills@anthropic-agent-skills','claude-md-management@claude-plugins-official',
               'skill-creator@claude-plugins-official','pyright-lsp@claude-plugins-official',
               'typescript-lsp@claude-plugins-official','frontend-design@claude-plugins-official',
               'playwright@claude-plugins-official','context7@claude-plugins-official')
  $installed = (& $claude plugin list 2>&1 | Out-String)
  foreach ($p in $plugins) {
    if ($installed -notmatch [regex]::Escape($p)) {
      $out = & $claude plugin install $p --yes 2>&1 | Out-String
      if ($LASTEXITCODE -eq 0) { Say "plugin installed: $p" } else { Say "plugin install FAILED: $p`n$out" }
    }
  }
} elseif (-not $claude) { Say 'claude CLI not found; skipped plugins' }

# 3. Merge settings.json: user keys kept, harness keys set, deny lists unioned, and per hook event the user's own
#    hook entries kept while harness entries (commands under ~/.claude/hooks/) are replaced by the current ones.
$settingsPath = Join-Path $target 'settings.json'
if (-not (Test-Path $settingsPath)) { [IO.File]::WriteAllText($settingsPath, '{}', $utf8) }
$filter = '.[0] as $a | .[1] as $b | ($a * $b)
  | .permissions.deny = ((($a.permissions.deny // []) + ($b.permissions.deny // [])) | unique)
  | .deniedMcpServers = ((($a.deniedMcpServers // []) + ($b.deniedMcpServers // [])) | unique)
  | .hooks = (($a.hooks // {}) as $ah | ($b.hooks // {}) as $bh
      | reduce ((($ah | keys) + ($bh | keys)) | unique[]) as $k ({};
          .[$k] = ((($ah[$k] // []) | map(select((tojson | test("\\.claude/hooks/")) | not))) + ($bh[$k] // []))))'
$filterFile = Join-Path $env:TEMP "harness-merge-$ts.jq"
[IO.File]::WriteAllText($filterFile, $filter, $utf8)
$merged = & $jq -s -f $filterFile $settingsPath (Join-Path $src 'settings.template.json')
if ($LASTEXITCODE -ne 0) { throw 'settings merge failed; nothing written' }
[IO.File]::WriteAllText($settingsPath, (($merged | Out-String).Trim() + "`n"), $utf8)
Remove-Item $filterFile -Force
Say 'settings.json merged'

# 4. Bookkeeping: where the source repo lives, version, projects folder.
[IO.File]::WriteAllText((Join-Path $target 'harness-source.txt'), $repo, $utf8)
Copy-Item (Join-Path $repo 'VERSION') (Join-Path $target 'harness-version.txt') -Force
New-Item -ItemType Directory -Force -Path (Join-Path $env:USERPROFILE 'Projects') | Out-Null

# LibreOffice's installer doesn't put soffice on PATH; the document skills and verify skill need it.
$lo = 'C:\Program Files\LibreOffice\program'
$userPath = [Environment]::GetEnvironmentVariable('Path','User')
if ((Test-Path $lo) -and ($userPath -notlike "*$lo*")) {
  [Environment]::SetEnvironmentVariable('Path', ($userPath.TrimEnd(';') + ";$lo"), 'User')
  Say 'added LibreOffice to user PATH'
}

# 5. Git identity: GitHub no-reply address, so personal email never lands in commits.
$gitName = (& git config --global user.name) 2>$null
$gh = (Get-Command gh -ErrorAction SilentlyContinue).Source
if (-not $gitName -and $gh) {
  $login = (& $gh api user --jq .login) 2>$null
  $id    = (& $gh api user --jq .id) 2>$null
  if ($login -and $id) {
    git config --global user.name $login
    git config --global user.email "$id+$login@users.noreply.github.com"
    Say "git identity set to $login (no-reply email)"
  } else { Say 'git identity not set: run gh auth login, then re-run install.ps1' }
}
git config --global init.defaultBranch main

Say "installed harness v$((Get-Content (Join-Path $repo 'VERSION')).Trim()). Restart Claude Code to load it."
