function Get-ExcavatorError {
    <#
    .SYNOPSIS
        Extract the failures Scoop's checkver/auto-pr logged during an Excavator run.
    .DESCRIPTION
        Scoop reports per-manifest failures but keeps going, so the Excavate step still
        succeeds. Given the lines of the Excavate job log, return each failure without the
        runner timestamp. Two shapes are recognised:
        - "ERROR <message>" from Scoop's `error` helper (e.g. a checkver that can't be used).
        - "<app>: <message>" from checkver.ps1's `next` helper, when the version lookup
          fails (no match, missing JSONPath/XPath, unreachable URL, ...).
    #>
    param(
        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [AllowEmptyString()]
        [string[]] $Log
    )

    # Messages passed to `next` in ScoopInstaller/Scoop bin/checkver.ps1.
    $checkverFailure = "^\S+: (?:couldn't (?:match|find|retrieve) |'replace' requires )"

    $previous = ''
    foreach ($line in $Log) {
        $text = $line -creplace '^\S+Z ', ''
        if ($text -cmatch '^ERROR (?<message>.+)$') {
            $Matches.message
        } elseif ($text -cmatch $checkverFailure) {
            $text
        } elseif ($text -cmatch '^URL \S+ is not valid$') {
            # A failed download: the "<app>: <exception>" half is on the line before.
            "$previous ($text)"
        }
        $previous = $text
    }
}

Export-ModuleMember -Function Get-ExcavatorError
