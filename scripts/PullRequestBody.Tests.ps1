BeforeAll {
    Import-Module "$PSScriptRoot/PullRequestBody.psm1" -Force
}

Describe 'Get-ClosedIssue' {
    It 'returns the issue a closing keyword points at' {
        Get-ClosedIssue -Body "Adds a check.`n`nCloses #21" | Should -Be '#21'
    }

    It 'accepts every keyword GitHub recognises, in any case, with an optional colon' {
        # https://docs.github.com/en/issues/tracking-your-work-with-issues/using-issues/linking-a-pull-request-to-an-issue
        $body = @(
            'close #1', 'closes #2', 'closed #3'
            'fix #4', 'FIXES #5', 'Fixed #6'
            'resolve #7', 'Resolves: #8', 'resolved:  #9'
        ) -join "`n"

        Get-ClosedIssue -Body $body | Should -Be @('#1', '#2', '#3', '#4', '#5', '#6', '#7', '#8', '#9')
    }

    It 'accepts issues in other repositories and full issue URLs' {
        $body = "Fixes octo-org/octo.repo#100`nResolves https://github.com/bruyeres/scoop/issues/21"

        Get-ClosedIssue -Body $body | Should -Be @(
            'octo-org/octo.repo#100'
            'https://github.com/bruyeres/scoop/issues/21'
        )
    }

    It 'ignores issue mentions that GitHub would not close' {
        $body = @(
            'Related to #3.'
            'Encloses #4, prefixes #5 and unresolved #6.'
            'Fixes #7abc'
            'See closes-#8'
        ) -join "`n"

        Get-ClosedIssue -Body $body | Should -BeNullOrEmpty
    }

    It 'ignores keywords that GitHub does not render as text' {
        # The PR template is mostly HTML comments; a keyword left in one closes nothing.
        $body = @(
            '<!-- Closes #5 -->'
            '<!--'
            '  Fixes #6'
            '-->'
            'Run `Fixes #7` to see.'
            '```'
            'Resolves #8'
            '```'
            'Fixes'
            '#9'
        ) -join "`r`n"

        Get-ClosedIssue -Body $body | Should -BeNullOrEmpty
    }

    It 'returns nothing for a pull request without a description' {
        Get-ClosedIssue -Body $null | Should -BeNullOrEmpty
        Get-ClosedIssue -Body '' | Should -BeNullOrEmpty
    }
}
