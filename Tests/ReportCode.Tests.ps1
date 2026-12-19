BeforeAll {
    . "$PSScriptRoot/../Private/Get-TestimoReportCode.ps1"
    Mock Get-Module {
        [pscustomobject]@{ ExportedCommands = @{ 'Get-PSRegistry' = $true } }
    } -ParameterFilter { $Name -eq 'PSSharedGoods' }
}

Describe 'Commands copied from Testimo reports' {
    It 'shows the prerequisite and imports it before a registry check' {
        $Example = 'Get-PSRegistry -ComputerName $DomainController'
        $Code = Get-TestimoReportCode -Code $Example
        $Lines = $Code -split '\r?\n'
        $Lines | Should -Contain '# Install-Module -Name PSSharedGoods -MinimumVersion 0.0.313 -Scope CurrentUser'
        $Lines[2] | Should -Be 'Import-Module -Name PSSharedGoods -MinimumVersion 0.0.313 -ErrorAction Stop'
        $Lines[-1] | Should -Be $Example
    }

    It 'leaves unrelated commands and strings unchanged' {
        $Example = 'Write-Output "Get-PSRegistry" # Get-PSRegistry'
        Get-TestimoReportCode -Code $Example | Should -BeExactly $Example
    }
}
