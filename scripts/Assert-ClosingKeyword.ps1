#Requires -Version 7
<#
.SYNOPSIS
    Fail when a pull request description closes no issue.
.DESCRIPTION
    Every PR must close the issue it fixes (see CLAUDE.md). This looks for a GitHub
    closing keyword (see Get-ClosedIssue), e.g. "Closes #21", in the PR body and exits 1
    with a workflow annotation if there is none.
.EXAMPLE
    .\scripts\Assert-ClosingKeyword.ps1 -Body (gh pr view 26 --json body --jq .body)
#>
param(
    [AllowEmptyString()] [string] $Body = $env:PR_BODY
)

$ErrorActionPreference = 'Stop'
Import-Module "$PSScriptRoot/PullRequestBody.psm1" -Force

$issues = @(Get-ClosedIssue -Body $Body)
if ($issues.Count -gt 0) {
    Write-Host "The PR description closes $($issues -join ', ')"
    exit 0
}

Write-Host "::error title=Closing keyword::The PR description must close the issue it fixes, e.g. 'Closes #123'."
exit 1
