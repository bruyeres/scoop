# CLAUDE.md

## Workflow

- Every change starts with an issue. Open the issue first, then open a PR that fixes it.
- Put `Closes #<issue>` in the PR description so merging the PR closes the issue. The Closing Keyword check fails the PR until it does, and reruns when the description is edited.

## Manifests

- Commit messages follow Scoop's style: `<app>: Add version <x.y.z>`, `<app>: Fix checkver`, etc.
- Before pushing, run the checks locally in PowerShell (`pwsh`): `bin/test.ps1` for every change, plus `bin/checkver.ps1 <app>` and `bin/checkhashes.ps1 <app>` for each changed manifest. They need Scoop installed (or `$env:SCOOP_HOME` pointing at a Scoop checkout); `bin/test.ps1` also needs the `BuildHelpers` and `Pester` 5+ modules (`Install-Module BuildHelpers, Pester -Scope CurrentUser -SkipPublisherCheck`). If the session has no `pwsh`, say so instead of skipping the checks silently.
- The PR bot runs Lint, Description, License, Hashes, Checkver and Autoupdate checks. If a check fails, push a fix to the PR branch and the checks rerun automatically. Comment `/verify` to rerun them by hand; PRs from forks always need this.
