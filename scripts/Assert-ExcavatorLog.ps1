#Requires -Version 7
<#
.SYNOPSIS
    Fail when the Excavate job of a workflow run logged any manifest failure.
.DESCRIPTION
    Excavator (ScoopInstaller/GithubActions) logs per-manifest failures such as a broken
    checkver but still exits 0. This downloads the finished Excavate job's log, reports
    each failure (see Get-ExcavatorError) as a workflow annotation and exits 1 if there
    were any.
.EXAMPLE
    $env:GITHUB_TOKEN = gh auth token
    .\scripts\Assert-ExcavatorLog.ps1 -Repository bruyeres/scoop -RunId 45315886639
#>
param(
    [Parameter(Mandatory)] [string] $Repository,
    [Parameter(Mandatory)] [long] $RunId,
    [int] $Attempt = 1,
    [string] $Token = $env:GITHUB_TOKEN
)

$JobName = 'Excavate'

$ErrorActionPreference = 'Stop'
Import-Module "$PSScriptRoot/ExcavatorLog.psm1" -Force

$headers = @{
    Authorization          = "Bearer $Token"
    Accept                 = 'application/vnd.github+json'
    'X-GitHub-Api-Version' = '2022-11-28'
}
$api = "https://api.github.com/repos/$Repository/actions"

$jobs = (Invoke-RestMethod -Headers $headers -Uri "$api/runs/$RunId/attempts/$Attempt/jobs?per_page=100").jobs
$job = $jobs | Where-Object name -EQ $JobName | Select-Object -First 1
if (-not $job) { throw "No '$JobName' job in run $RunId (attempt $Attempt)" }

# The log can lag behind the job finishing; a partial log could hide errors, so wait
# until the action's closing line is in it.
$log = ''
foreach ($try in 1..6) {
    try {
        # Redirects to a signed blob URL; PowerShell drops the Authorization header on that hop.
        $log = (Invoke-WebRequest -Headers $headers -Uri "$api/jobs/$($job.id)/logs").Content
        if ($log -is [byte[]]) { $log = [System.Text.Encoding]::UTF8.GetString($log) }
    } catch {
        Write-Host "Fetching the $JobName log failed (try $try): $($_.Exception.Message)"
    }
    if ($log -match 'INFO: Scheduled finished') { break }
    if ($try -eq 6) { throw "The $JobName log is missing or incomplete: $($job.html_url)" }
    Start-Sleep -Seconds 10
}

$errors = @(Get-ExcavatorError -Log ($log -split '\r?\n'))
if ($errors.Count -eq 0) {
    Write-Host "No errors in the $JobName log ($($job.html_url))"
    exit 0
}

foreach ($message in $errors) {
    Write-Host "::error title=Excavator::$message"
}
Write-Host "$($errors.Count) error(s) in the $JobName log: $($job.html_url)"
exit 1
