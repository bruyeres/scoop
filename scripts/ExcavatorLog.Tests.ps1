BeforeAll {
    Import-Module "$PSScriptRoot/ExcavatorLog.psm1" -Force
}

Describe 'Get-ExcavatorError' {
    It 'returns the message of each ERROR line, without the timestamp' {
        # Excerpt of a real Excavate job log (run 45315886639, 2026-11-24).
        $log = @(
            '2026-11-24T02:56:14.5901234Z INFO: Scheduled initialized'
            '2026-11-24T02:56:14.6071866Z ERROR mkbrr-gui checkver expects homepage to be a valid GitHub repository URL'
            '2026-11-24T02:56:14.6083780Z ERROR mkbrr checkver expects homepage to be a valid GitHub repository URL'
            '2026-11-24T02:56:16.9376108Z HEAD is now at 4c6ae9e mkbrr: drop autoupdate hash url, scoop detects GitHub hashes'
        )

        Get-ExcavatorError -Log $log | Should -Be @(
            'mkbrr-gui checkver expects homepage to be a valid GitHub repository URL'
            'mkbrr checkver expects homepage to be a valid GitHub repository URL'
        )
    }

    It 'returns checkver failures that Scoop prints without an ERROR prefix' {
        # Format of checkver.ps1's `next`: "<app>: <message>".
        $log = @(
            '2026-11-24T02:56:14.0000000Z zed: 0.170.0'
            "2026-11-24T02:56:14.1000000Z osp-tracker: couldn't match 'v([\d.]+)' in https://example.org/releases"
            "2026-11-24T02:56:14.2000000Z mkbrr: couldn't find '$.tag_name' in https://api.github.com/repos/a/b/releases/latest"
            "2026-11-24T02:56:14.3000000Z foobar2000: couldn't find '/rss/item/title' in https://example.org/feed.xml"
            "2026-11-24T02:56:14.4000000Z zed: couldn't retrieve content from https://example.org/latest"
            "2026-11-24T02:56:14.5000000Z mkbrr-gui: couldn't find new version in https://example.org/latest"
            "2026-11-24T02:56:14.6000000Z crystaldiskinfo-aoi-edition: 'replace' requires 're' or 'regex'"
        )

        Get-ExcavatorError -Log $log | Should -Be @(
            "osp-tracker: couldn't match 'v([\d.]+)' in https://example.org/releases"
            "mkbrr: couldn't find '$.tag_name' in https://api.github.com/repos/a/b/releases/latest"
            "foobar2000: couldn't find '/rss/item/title' in https://example.org/feed.xml"
            "zed: couldn't retrieve content from https://example.org/latest"
            "mkbrr-gui: couldn't find new version in https://example.org/latest"
            "crystaldiskinfo-aoi-edition: 'replace' requires 're' or 'regex'"
        )
    }

    It 'joins a failed download with the URL that checkver reports on the next line' {
        # checkver.ps1 prints "<app>: <exception>`r`nURL <url> is not valid".
        $log = @(
            '2026-11-24T02:56:14.0000000Z zed: The remote server returned an error: (404) Not Found.'
            '2026-11-24T02:56:14.0000000Z URL https://example.org/latest is not valid'
        )

        Get-ExcavatorError -Log $log | Should -Be @(
            'zed: The remote server returned an error: (404) Not Found. (URL https://example.org/latest is not valid)'
        )
    }

    It 'returns nothing for a healthy run, even when other lines mention errors' {
        $log = @(
            '2026-11-29T13:29:14.3893308Z Pushing updates ...'
            '2026-11-29T13:29:14.4184771Z $ git push origin main'
            '2026-11-29T13:29:16.4944692Z Everything up-to-date'
            '2026-11-29T13:29:16.5000000Z zed: 0.170.0 (scoop version is 0.170.0) ERROR-free'
            '2026-11-29T13:29:16.5100000Z ##[error]not from scoop, reported by the runner itself'
            '2026-11-29T13:29:16.6885686Z INFO: Scheduled finished'
        )

        Get-ExcavatorError -Log $log | Should -BeNullOrEmpty
    }
}
