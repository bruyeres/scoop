Function Get-ClosedIssue {
    <#
    .SYNOPSIS
        List the issues a pull request body closes through GitHub closing keywords.
    #>
    param(
        [Parameter(Mandatory)]
        [AllowEmptyString()]
        [string] $Body
    )

    $keyword = 'close[sd]?|fix(?:e[sd])?|resolve[sd]?'
    $issue = '#\d+|[\w.-]+/[\w.-]+#\d+|https://github\.com/[\w.-]+/[\w.-]+/issues/\d+'
    $pattern = "(?i)\b(?:$keyword)(?::\s*|\s+)(?<issue>$issue)\b"
    foreach ($match in [regex]::Matches($Body, $pattern)) {
        $match.Groups['issue'].Value
    }
}

Export-ModuleMember -Function Get-ClosedIssue
