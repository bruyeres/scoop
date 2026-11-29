# CLAUDE.md

## Workflow

- Every change starts with an issue. Open the issue first, then open a PR that fixes it.
- Put `Closes #<issue>` in the PR description so merging the PR closes the issue. The Closing Keyword check fails the PR until it does, and reruns when the description is edited.
- Work on a branch, never push directly to `main`.

## Manifests

- Manifests live in `bucket/<app>.json`.
- Commit messages follow Scoop's style: `<app>: Add version <x.y.z>`, `<app>: Fix checkver`, etc.
- The PR bot runs Lint, Description, License, Hashes, Checkver and Autoupdate checks. If a check fails, push a fix to the PR branch and the checks rerun automatically. Comment `/verify` to rerun them by hand; PRs from forks always need this.
