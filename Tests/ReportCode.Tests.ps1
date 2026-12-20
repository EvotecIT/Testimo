Describe 'Standalone rule examples' {
    BeforeAll {
        Import-Module "$PSScriptRoot/../Testimo.psm1" -Force
        $Rules = Get-TestimoSources -Advanced
    }

    It 'shows the prerequisite before the registry check without installing anything' {
        $Check = ($Rules | Where-Object Source -EQ DCNTDSParameters).Advanced.Source.Data
        $Lines = $Check.ToString().Trim() -split '\r?\n'
        $Lines[0] | Should -Be '# Install-Module -Name PSSharedGoods -MinimumVersion 0.0.313 -Scope CurrentUser'
        $Lines[1].Trim() | Should -BeLike 'Get-PSRegistry *'
    }

    It 'keeps installation commands out of executable checks' {
        foreach ($Rule in $Rules) {
            $Rule.Advanced.Source.Data.ToString() | Should -Not -Match '(?im)^\s*Install-Module\b' -Because $Rule.Source
        }
    }

    It 'includes the setup step and correct parameter in the baseline example' {
        . "$PSScriptRoot/../Private/Add-TestimoBaselines.ps1"
        function Out-Informative {}
        $script:TestimoConfiguration = @{}
        Add-TestimoBaselines -BaseLineObjects @{ Scope = 'Demo'; Name = 'Sample' }
        $Example = $script:TestimoConfiguration.Demo.Sample.Source.DataCode
        $Example | Should -Match '^# Install-Module -Name PSSharedGoods'
        $Example | Should -Match '-ObjectsName '
    }

    It 'leaves unrelated examples alone' {
        $Check = ($Rules | Where-Object Source -EQ DCDNSNameServers).Advanced.Source.Data
        $Check.ToString() | Should -Not -Match 'Install-Module'
    }
}
