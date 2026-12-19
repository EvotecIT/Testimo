BeforeAll {
    $Module = Import-Module "$PSScriptRoot/../Testimo.psm1" -Force -PassThru
    $Registry = & $Module { $Script:TestimoConfiguration.ActiveDirectory }
}

Describe 'Testimo Active Directory configuration' {
    It 'lists the registered sources across all three scopes' {
        $Names = Get-TestimoSources -SourcesOnly
        $Names | Should -Not -BeNullOrEmpty
        Compare-Object @($Registry.Keys) @($Names) | Should -BeNullOrEmpty
        $Scopes = Get-TestimoSources | Select-Object -ExpandProperty Scope -Unique
        foreach ($Scope in 'Forest', 'Domain', 'DC') {
            $Scopes | Should -Contain $Scope
        }
    }

    It 'honors disabled sources when choosing default names and filtering explicit requests' {
        $Original = $Registry.ForestBackup.Enable
        try {
            $Registry.ForestBackup.Enable = $false
            $Defaults = Get-TestimoSources -Enabled -SourcesOnly
            $Defaults | Should -Not -Contain 'ForestBackup'
            $Defaults | Should -Contain 'DCDNSNameServers'
            $Selection = @('DCDNSNameServers', 'ForestBackup')
            (Get-TestimoSources -Sources $Selection -Enabled).Source | Should -Be 'DCDNSNameServers'
            (Get-TestimoSources -Sources $Selection).Source | Should -Contain 'ForestBackup'
        } finally {
            $Registry.ForestBackup.Enable = $Original
        }
    }

    It 'registers the enabled primary-zone name server check for domain controllers' {
        $Dns = Get-TestimoSources -Sources DCDNSNameServers -Advanced
        $Dns.Advanced.Name | Should -Be 'DCDNSNameServers'
        $Dns.Scope | Should -Be 'DC'
        $Dns.Advanced.Enable | Should -BeTrue
        $Dns.Advanced.Source.ExpectedOutput | Should -BeTrue
        $Check = $Dns.Advanced.Tests.DnsNameServersIdentical
        $Check.Enable | Should -BeTrue
        $Check.Parameters.Property | Should -Be 'Status'
        $Check.Parameters.OperationType | Should -Be 'eq'
        $Check.Parameters.ExpectedValue | Should -BeTrue
        $Check.Parameters.PropertyExtendedValue | Should -Be 'Comment'
    }

    It 'queries the selected domain and controller and preserves a mismatch for reporting' {
        $Result = & $Module {
            # Exercise the registered collector without contacting a directory or DNS server.
            function Test-DNSNameServers {
                param($Domain, $DomainController)
                [pscustomobject]@{ Status = $false; Comment = "Mismatch for $Domain on $DomainController" }
            }
            $Domain = 'example.test'
            $DomainController = 'dc1.example.test'
            & $Script:TestimoConfiguration.ActiveDirectory.DCDNSNameServers.Source.Data
        }
        $Result.Status | Should -BeFalse
        $Result.Comment | Should -BeExactly 'Mismatch for example.test on dc1.example.test'
    }
}
