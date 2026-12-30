param(
    [Parameter(Mandatory = $true)][string]$Repo,
    [switch]$WithEslint,
    [switch]$EslintMjs,
    [switch]$ForceGitleaks,
    [switch]$ForceEslint
)

$ErrorActionPreference = 'Stop'

$kit = $PSScriptRoot
$target = (Resolve-Path $Repo).Path

New-Item -ItemType Directory -Force -Path (Join-Path $target '.semgrep') | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $target '.pre-commit-hooks') | Out-Null

Copy-Item (Join-Path $kit 'templates\semgrep\rules.yml') (Join-Path $target '.semgrep\rules.yml') -Force
Copy-Item (Join-Path $kit 'templates\hooks\gitleaks_hook.py') (Join-Path $target '.pre-commit-hooks\gitleaks_hook.py') -Force

$gitleaksTarget = Join-Path $target '.gitleaks.toml'
if ((Test-Path $gitleaksTarget) -and -not $ForceGitleaks) {
    Write-Host "Skipped .gitleaks.toml (already exists; use -ForceGitleaks to overwrite - repo-specific allowlists will be lost)"
} else {
    Copy-Item (Join-Path $kit 'templates\gitleaks\gitleaks.toml') $gitleaksTarget -Force
}

if ($WithEslint) {
    $eslintName = if ($EslintMjs) { 'eslint.config.mjs' } else { 'eslint.config.js' }
    $eslintTarget = Join-Path $target $eslintName
    if ((Test-Path $eslintTarget) -and -not $ForceEslint) {
        Write-Host "Skipped $eslintName (already exists; use -ForceEslint to overwrite - repo-specific globals/overrides will be lost)"
    } else {
        Copy-Item (Join-Path $kit 'templates\eslint\eslint.config.js') $eslintTarget -Force
    }
}

Write-Host "Prep kit synced into $target"
