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

    # GitHub only acts on rendered text: drop HTML comments, fenced and inline code.
    $text = $Body -replace '(?s)<!--.*?-->', '' `
        -replace '(?ms)^[ \t]*(```|~~~).*?^[ \t]*\1', '' `
        -replace '`[^`\r\n]*`', ''

    $keywordPattern = 'close[sd]?|fix(?:e[sd])?|resolve[sd]?'
    $issuePattern = '#\d+|[\w.-]+/[\w.-]+#\d+|https://github\.com/[\w.-]+/[\w.-]+/issues/\d+'
    $pattern = "(?i)\b(?:$keywordPattern)(?::[ \t]*|[ \t]+)(?<issue>$issuePattern)\b"
    foreach ($match in [regex]::Matches($text, $pattern)) {
        $match.Groups['issue'].Value
    }
}

Export-ModuleMember -Function Get-ClosedIssue
