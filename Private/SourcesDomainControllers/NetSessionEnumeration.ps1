$NetSessionEnumeration = @{
    Name   = 'DCNetSessionEnumeration'
    Enable = $true
    Scope  = 'DC'
    Source = @{
        Name           = "Net Session Enumeration"
        Data           = {
            # Install-Module -Name PSSharedGoods -MinimumVersion 0.0.313 -Scope CurrentUser
            $Registry = Get-PSRegistry -RegistryPath "HKLM\SYSTEM\CurrentControlSet\Services\LanmanServer\DefaultSecurity" -ComputerName $DomainController
            $CSD = [System.Security.AccessControl.CommonSecurityDescriptor]::new($true, $false, $Registry.SrvsvcSessionInfo, 0)
            $CSD.DiscretionaryAcl.SecurityIdentifier | Where-Object { $_ -eq 'S-1-5-11' }
            # ConvertFrom-SID -sid $CSD.DiscretionaryAcl.SecurityIdentifier | Where-Object { $_.Name -eq 'Authenticated Users' }
        }
        Details        = [ordered] @{
            Category        = 'Security'
            Description = 'Net Session Enumeration is a method used to retrieve information about established sessions on a server. Any domain user can query a server for its established sessions.'
            Resolution  = 'Hardening Net Session Enumeration'
            Importance  = 10
            Resources   = @(
                'https://gallery.technet.microsoft.com/Net-Cease-Blocking-Net-1e8dcb5b'
            )
        }
        Requirements   = @{
            CommandAvailable = 'Get-PSRegistry'
        }
        ExpectedOutput = $false
    }
}