# prep-kit

Shared building blocks for a local pre-commit preparation stage (gitleaks,
Semgrep, ESLint, and optional PHPStan/Psalm configs) that can be reused across
repos.

Each consuming repo commits its own `.pre-commit-config.yaml` (hooks differ by
stack) plus copies of the shared files below. Keep shared files in sync from
this kit so rules do not drift.

## Shared files

| Kit file | Repo destination | Typical use |
|---|---|---|
| `templates/semgrep/rules.yml` | `.semgrep/rules.yml` | all repos |
| `templates/gitleaks/gitleaks.toml` | `.gitleaks.toml` | all repos |
| `templates/hooks/gitleaks_hook.py` | `.pre-commit-hooks/gitleaks_hook.py` | all repos |
| `templates/eslint/eslint.config.js` | `eslint.config.js` | JS / PHP+JS repos |

Repo-specific files (not shared, because paths/levels differ):
`.pre-commit-config.yaml`, `phpstan.neon` / `phpstan.neon.dist`, `psalm.xml`.

Notes:
- `sync.ps1` overwrites the shared files in the target repo. Any repo-specific
  gitleaks allowlist entries or ESLint globals/overrides must be re-applied (or
  kept only in the repo copy) after syncing.
- For a CommonJS repo that needs `eslint.config.mjs`, pass `-EslintMjs`.

## Syncing

```powershell
# PHP + JS repo
.\sync.ps1 -Repo ..\my-php-js-repo -WithEslint

# CommonJS repo
.\sync.ps1 -Repo ..\my-commonjs-repo -WithEslint -EslintMjs

# docs / scripts repo (no ESLint)
.\sync.ps1 -Repo ..\my-scripts-repo
```

## Machine prerequisites (once)

- `pip install --user pre-commit semgrep` (Python Scripts dir on PATH)
- `winget install Gitleaks.Gitleaks`
- PHP + Composer, Node + npm as required by the consuming repo

## Per-repo activation

```bash
# as required by the repo:
composer install
npm ci

pre-commit install
pre-commit run --all-files
```

## Customizing per repo

- **gitleaks**: add repo-specific `[allowlist].paths`/`regexes` in the repo's
  `.gitleaks.toml` (e.g. a known committed placeholder, a project-specific false
  positive). Do not weaken the shared template for one project.
- **ESLint**: add project globals and file-pattern overrides in the repo's
  `eslint.config.js` (e.g. app globals, module folders).
- **Semgrep**: extend `.semgrep/rules.yml` in the repo only when a rule is
  genuinely project-specific; otherwise propose it here.
