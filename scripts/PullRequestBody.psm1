Function Get-ClosedIssue {
    <#
    .SYNOPSIS
        List the issues in a repository that a pull request body closes through GitHub
        closing keywords.
    #>
    param(
        [Parameter(Mandatory)]
        [AllowEmptyString()]
        [string] $Body,

        # The pull request's repository, as "owner/repo". Issues in others don't count.
        [Parameter(Mandatory)]
        [string] $Repository
    )

    # GitHub only acts on rendered text: drop HTML comments, fenced and inline code.
    $text = $Body -replace '(?s)<!--.*?-->', '' `
        -replace '(?ms)^[ \t]*(```|~~~).*?^[ \t]*\1', '' `
        -replace '`[^`\r\n]*`', ''

    $keywordPattern = 'close[sd]?|fix(?:e[sd])?|resolve[sd]?'
    $repoPattern = [regex]::Escape($Repository)
    $issuePattern = "#\d+|$repoPattern#\d+|https://github\.com/$repoPattern/issues/\d+"
    $pattern = "(?i)\b(?:$keywordPattern)(?::[ \t]*|[ \t]+)(?<issue>$issuePattern)\b"
    foreach ($match in [regex]::Matches($text, $pattern)) {
        $match.Groups['issue'].Value
    }
}

Export-ModuleMember -Function Get-ClosedIssue
