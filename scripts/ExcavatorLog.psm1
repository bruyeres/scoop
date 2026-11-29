function Get-ExcavatorError {
    <#
    .SYNOPSIS
        Extract the errors Scoop's checkver/auto-pr logged during an Excavator run.
    .DESCRIPTION
        Scoop reports per-manifest failures (e.g. a broken checkver) as "ERROR <message>"
        but keeps going, so the Excavate step still succeeds. Given the lines of the
        Excavate job log, return each such message without the runner timestamp.
    #>
    param(
        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [AllowEmptyString()]
        [string[]] $Log
    )

    foreach ($line in $Log) {
        if ($line -cmatch '^(?:\S+Z )?ERROR (?<message>.+)$') {
            $Matches.message
        }
    }
}

Export-ModuleMember -Function Get-ExcavatorError
