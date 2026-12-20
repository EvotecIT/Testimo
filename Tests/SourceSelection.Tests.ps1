Describe 'Invoke-Testimo source selection' {
    BeforeAll {
        . "$PSScriptRoot/../Public/Invoke-Testimo.ps1"
        . "$PSScriptRoot/../Public/Get-TestimoSources.ps1"
        . "$PSScriptRoot/../Private/Import-TestimoConfiguration.ps1"
        function Get-GitHubLatestRelease { @{ Errors = $true } }
        function Out-Informative {}
        function Add-TestimoSources {}
        function Initialize-TestimoTests {}
        function Set-TestsStatus {
            param($Sources)
            $script:Selected = $Sources
            throw 'Stopped before scanning'
        }
    }

    BeforeEach {
        $script:DefaultSources = $null
        $script:Selected = $null
        $script:TestimoConfiguration = @{
            ActiveDirectory = @{
                DCLDAP = @{ Enable = $false }
                DCServices = @{ Enable = $true }
            }
            Debug = @{}
            Exclusions = @{}
            Inclusions = @{}
        }
        $OldProgress = $global:ProgressPreference
        $OldErrors = $global:ErrorActionPreference
    }

    AfterEach {
        $global:ProgressPreference = $OldProgress
        $global:ErrorActionPreference = $OldErrors
    }

    It 'applies enable and disable settings before choosing sources' {
        $Config = @{ DCLDAP = @{ Enable = $true }; DCServices = @{ Enable = $false } }
        { Invoke-Testimo -Configuration $Config } | Should -Throw '*Stopped before scanning*'
        $script:Selected | Should -Be 'DCLDAP'
        $script:DefaultSources | Should -Be 'DCServices'
    }

    It 'respects an explicit source selection' {
        { Invoke-Testimo -Sources DCLDAP } | Should -Throw '*Stopped before scanning*'
        $script:Selected | Should -Be 'DCLDAP'
    }
}
