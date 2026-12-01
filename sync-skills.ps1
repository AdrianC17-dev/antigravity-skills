param(
  [ValidateSet("pull", "push")]
  [string]$Mode = "pull",
  [string]$Message = "chore: sync Antigravity skills"
)

$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$repoSkills = Join-Path $repoRoot "skills"
$localSkills = Join-Path $env:USERPROFILE ".gemini\config\skills"

if ($Mode -eq "pull") {
  Write-Host "Pulling latest skills from GitHub..." -ForegroundColor Cyan
  git -C $repoRoot pull --rebase
  New-Item -ItemType Directory -Force -Path $localSkills | Out-Null
  robocopy $repoSkills $localSkills /MIR /NFL /NDL /NJH /NJS /NC /NS | Out-Null
  if ($LASTEXITCODE -ge 8) { throw "robocopy failed with exit code $LASTEXITCODE" }
  $count = (Get-ChildItem -Path $localSkills -Directory).Count
  Write-Host "Synced $count skills into $localSkills" -ForegroundColor Green
} else {
  if (-not (Test-Path $localSkills)) { throw "Local skills folder not found: $localSkills" }
  New-Item -ItemType Directory -Force -Path $repoSkills | Out-Null
  robocopy $localSkills $repoSkills /MIR /XD .git __pycache__ .venv /NFL /NDL /NJH /NJS /NC /NS | Out-Null
  if ($LASTEXITCODE -ge 8) { throw "robocopy failed with exit code $LASTEXITCODE" }
  git -C $repoRoot add -A
  $status = git -C $repoRoot status --porcelain
  if (-not $status) {
    Write-Host "No skill changes to push." -ForegroundColor Yellow
    exit 0
  }
  git -C $repoRoot commit -m $Message
  git -C $repoRoot push
  Write-Host "Pushed updated skills to GitHub!" -ForegroundColor Green
}
