#Requires -Version 7
<#
.SYNOPSIS
    Fail when a pull request description closes no issue in this repository.
.DESCRIPTION
    Every PR must close the issue it fixes (see CLAUDE.md). This looks for a GitHub
    closing keyword (see Get-ClosedIssue), e.g. "Closes #21", in the PR body and exits 1
    with a workflow annotation if there is none. Issues in other repositories don't count.
.EXAMPLE
    .\scripts\Assert-ClosingKeyword.ps1 -Repository bruyeres/scoop -Body (gh pr view 26 --json body --jq .body)
#>
param(
    [AllowEmptyString()] [string] $Body = $env:PR_BODY,
    # "owner/repo"; GitHub Actions sets GITHUB_REPOSITORY.
    [string] $Repository = $env:GITHUB_REPOSITORY
)

$ErrorActionPreference = 'Stop'
Import-Module "$PSScriptRoot/PullRequestBody.psm1" -Force

if (-not $Repository) {
    throw 'Pass -Repository owner/repo, or set GITHUB_REPOSITORY.'
}

$issues = @(Get-ClosedIssue -Body $Body -Repository $Repository)
if ($issues.Count -gt 0) {
    Write-Host "The PR description closes $($issues -join ', ')"
    exit 0
}

Write-Host "::error title=Closing keyword::The PR description must close the issue in $Repository it fixes, e.g. 'Closes #123'."
exit 1
