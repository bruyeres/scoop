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
