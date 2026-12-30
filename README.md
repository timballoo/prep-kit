# Prep kit

Shared building blocks for the local pre-commit preparation stage used by
`MEERTEC`, `exec`, `TIMBALLOO`, `tgames` and `COOKINGTOGETHERNESS`.

Each repo commits its own `.pre-commit-config.yaml` (the hooks differ by
stack), plus copies of the shared files below. Keep the shared files in sync
from here so rules do not drift between repos.

## Shared files copied into each repo

| Kit file | Repo destination | Used by |
|---|---|---|
| `templates/semgrep/rules.yml` | `.semgrep/rules.yml` | all repos |
| `templates/gitleaks/gitleaks.toml` | `.gitleaks.toml` | all repos |
| `templates/hooks/gitleaks_hook.py` | `.pre-commit-hooks/gitleaks_hook.py` | all repos |
| `templates/eslint/eslint.config.js` | `eslint.config.js` | JS + PHP/JS repos |

Repo-specific files (not shared, because paths/levels differ):
`phpstan.neon` / `phpstan.neon.dist`, `psalm.xml`, `.pre-commit-config.yaml`.

Notes:
- `COOKINGTOGETHERNESS` uses `eslint.config.mjs` (not `.js`) because its
  `package.json` is CommonJS (`lighthouserc.js` uses `module.exports`).
- Repo-specific gitleaks allowlist entries (e.g. the known local-only
  SonarQube token in COOKINGTOGETHERNESS) are appended below the shared
  `[allowlist]` entries in that repo's `.gitleaks.toml`; keep them when
  re-syncing. `sync.ps1` overwrites the shared file.

## Syncing

```powershell
# PHP + JS repo
.\sync.ps1 -Repo ..\TIMBALLOO -WithEslint

# CommonJS repo (COOKINGTOGETHERNESS)
.\sync.ps1 -Repo ..\COOKINGTOGETHERNESS -WithEslint -EslintMjs

# docs / scripts repo
.\sync.ps1 -Repo ..\exec
```

## Machine prerequisites (installed once)

- `pip install --user pre-commit semgrep` (Python Scripts dir on PATH)
- `winget install Gitleaks.Gitleaks`
- Composer + PHP, Node + npm (already present)

## Per-repo activation

```bash
composer install   # PHP repos (or: cd public_html && composer install for MEERTEC)
npm ci             # repos with package.json
pre-commit install # installs the git pre-commit hook
pre-commit run --all-files
```
