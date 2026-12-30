param(
    [Parameter(Mandatory = $true)][string]$Repo,
    [switch]$WithEslint,
    [switch]$EslintMjs
)

$ErrorActionPreference = 'Stop'

$kit = $PSScriptRoot
$target = (Resolve-Path $Repo).Path

New-Item -ItemType Directory -Force -Path (Join-Path $target '.semgrep') | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $target '.pre-commit-hooks') | Out-Null

Copy-Item (Join-Path $kit 'templates\semgrep\rules.yml') (Join-Path $target '.semgrep\rules.yml') -Force
Copy-Item (Join-Path $kit 'templates\gitleaks\gitleaks.toml') (Join-Path $target '.gitleaks.toml') -Force
Copy-Item (Join-Path $kit 'templates\hooks\gitleaks_hook.py') (Join-Path $target '.pre-commit-hooks\gitleaks_hook.py') -Force

if ($WithEslint) {
    $eslintName = if ($EslintMjs) { 'eslint.config.mjs' } else { 'eslint.config.js' }
    Copy-Item (Join-Path $kit 'templates\eslint\eslint.config.js') (Join-Path $target $eslintName) -Force
}

Write-Host "Prep kit synced into $target"
