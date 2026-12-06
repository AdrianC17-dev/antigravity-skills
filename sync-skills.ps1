param(
  [ValidateSet("pull", "push")]
  [string]$Mode = "pull",
  [string]$Message = "chore: sync Antigravity skills and plugins"
)

$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$repoSkills = Join-Path $repoRoot "skills"
$localSkills = Join-Path $env:USERPROFILE ".gemini\config\skills"
$repoPlugins = Join-Path $repoRoot "plugins"
$localPlugins = Join-Path $env:USERPROFILE ".gemini\config\plugins"

if ($Mode -eq "pull") {
  Write-Host "Pulling latest skills and plugins from GitHub..." -ForegroundColor Cyan
  git -C $repoRoot pull --rebase
  New-Item -ItemType Directory -Force -Path $localSkills | Out-Null
  robocopy $repoSkills $localSkills /MIR /NFL /NDL /NJH /NJS /NC /NS | Out-Null
  if ($LASTEXITCODE -ge 8) { throw "robocopy failed with exit code $LASTEXITCODE" }
  $count = (Get-ChildItem -Path $localSkills -Directory).Count
  Write-Host "Synced $count skills into $localSkills" -ForegroundColor Green

  if (Test-Path $repoPlugins) {
    New-Item -ItemType Directory -Force -Path $localPlugins | Out-Null
    robocopy $repoPlugins $localPlugins /MIR /XD .git node_modules __pycache__ .venv /NFL /NDL /NJH /NJS /NC /NS | Out-Null
    if ($LASTEXITCODE -ge 8) { throw "robocopy plugins failed with exit code $LASTEXITCODE" }
    $pluginCount = (Get-ChildItem -Path $localPlugins -Directory).Count
    Write-Host "Synced $pluginCount plugins into $localPlugins" -ForegroundColor Green
  }
} else {
  if (-not (Test-Path $localSkills)) { throw "Local skills folder not found: $localSkills" }
  New-Item -ItemType Directory -Force -Path $repoSkills | Out-Null
  robocopy $localSkills $repoSkills /MIR /XD .git node_modules __pycache__ .venv /NFL /NDL /NJH /NJS /NC /NS | Out-Null
  if ($LASTEXITCODE -ge 8) { throw "robocopy failed with exit code $LASTEXITCODE" }

  if (Test-Path $localPlugins) {
    New-Item -ItemType Directory -Force -Path $repoPlugins | Out-Null
    robocopy $localPlugins $repoPlugins /MIR /XD .git node_modules __pycache__ .venv /NFL /NDL /NJH /NJS /NC /NS | Out-Null
    if ($LASTEXITCODE -ge 8) { throw "robocopy plugins failed with exit code $LASTEXITCODE" }
  }

  git -C $repoRoot add -A
  $status = git -C $repoRoot status --porcelain
  if (-not $status) {
    Write-Host "No skill or plugin changes to push." -ForegroundColor Yellow
    exit 0
  }
  git -C $repoRoot commit -m $Message
  git -C $repoRoot push
  Write-Host "Pushed updated skills and plugins to GitHub!" -ForegroundColor Green
}
