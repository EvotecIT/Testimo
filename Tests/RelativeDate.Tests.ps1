BeforeAll {
    . "$PSScriptRoot/../Private/Resolve-TestimoRelativeDate.ps1"
}

Describe 'Testimo relative date thresholds' {
    It 'evaluates the JSON threshold relative to the test date' {
        $Now = [datetime] '2026-03-01'
        Resolve-TestimoRelativeDate '(Get-Date).AddDays(-60)' -Now $Now | Should -Be $Now.AddDays(-60)
        Resolve-TestimoRelativeDate 'Get-Date' -Now $Now | Should -Be $Now
    }

    It 'rejects extra commands in a date threshold' {
        { Resolve-TestimoRelativeDate '(Get-Date).AddDays(-7); Get-Process' } | Should -Throw '*Unsupported relative date*'
    }
}
