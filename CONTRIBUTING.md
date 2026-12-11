# Contributing to Ruta Viva

Thanks for your interest! This document describes how work flows in this repository.
The full engineering guidelines live in [`CLAUDE.md`](CLAUDE.md).

## Branches (simplified Git Flow)

| Branch | Purpose |
|---|---|
| `main` | Always releasable. Tagged `vX.Y.Z`. Only receives `release/*` and `hotfix/*`. |
| `develop` | Integration branch and default base for work. |
| `<type>/<scope>-<description>` | Short-lived work branches from `develop`, e.g. `feature/trips-crud`, `fix/budget-rounding`. |
| `release/X.Y.Z` | Release preparation, from `develop`. |
| `hotfix/X.Y.Z-<description>` | Urgent fixes, from `main`. |

Never push directly to `main` or `develop`. Open a pull request into `develop`; it is squash-merged.

## Commits

Use [Conventional Commits](https://www.conventionalcommits.org/):

```
feat(auth): add Google Sign-In
fix(budget): round minor units correctly
docs: add data model
chore(ci): run tests on pull requests
test(trips): cover date validation
```

Imperative mood, subject under 72 characters, and a body that explains *why* when it is not obvious.

## Before opening a pull request

```bash
dart format .
flutter analyze
flutter test
```

All three must be clean. CI runs the same checks.

Fill in the pull request template: summary, screenshots, test steps and checklist.
Update docs and `CHANGELOG.md` in the same pull request as the change.

## Code rules (short version)

- Code, comments and docs in English. User-facing text only in `lib/l10n/*.arb` (`es` and `en`).
- Feature-first architecture: `presentation` → `domain` → `data`. No Firebase, HTTP or platform calls inside widgets.
- Every async operation designs its loading, empty, error and offline states.
- Money is stored as integer minor units plus an ISO 4217 currency code.
- Never commit secrets (keystores, `key.properties`, `google-services.json`, `.env`, API keys).
- Ask before adding a dependency that is not listed in `CLAUDE.md`.
