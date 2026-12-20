$NetworkCardSettings = @{
    Name   = 'DCNetworkCardSettings'
    Enable = $true
    Scope  = 'DC'
    Source = @{
        Name           = "Get all network interfaces and firewall status"
        Data           = {
            # Install-Module -Name PSSharedGoods -MinimumVersion 0.0.313 -Scope CurrentUser
            Get-ComputerNetwork -ComputerName $DomainController
        }
        Details        = [ordered] @{
            Area        = 'Network'
            Category    = 'Configuration'
            Importance  = 0
            Description = ''
            Resolution  = ''
            Resources   = @(

            )
        }
        ExpectedOutput = $true
    }
    Tests  = [ordered] @{
        NETBIOSOverTCPIP        = @{
            Enable     = $true
            Name       = 'NetBIOS over TCPIP should be disabled.'
            Parameters = @{
                Property      = 'NetBIOSOverTCPIP'
                ExpectedValue = 'Disabled'
                OperationType = 'eq'
            }
            Details    = @{
                Area        = 'Network'
                Category    = 'Configuration'
                Importance  = 9 # 10 is top
                Description = @'
                NetBIOS over TCP/IP is a networking protocol that allows legacy computer applications relying on the NetBIOS to be used on modern TCP/IP networks.
                Enabling NetBios might help an attackers access shared directories, files and also gain sensitive information such as computer name, domain, or workgroup.
'@
                Resolution  = 'Disable NetBIOS over TCPIP'
                Resources   = @(
                    'http://woshub.com/how-to-disable-netbios-over-tcpip-and-llmnr-using-gpo/'
                )
            }
        }
        Loopbackpresent        = @{
            Enable     = $true
            Name       = 'Loopback IP address should be list in DNS servers on network card'
            Parameters = @{
                Property      = 'DNSServerSearchOrder'
                ExpectedValue = '127.0.0.1'
                OperationType = 'Contains'
            }
        }
        WindowsFirewall        = @{
            Enable     = $true
            Name       = 'Windows Firewall should be enabled on network card'
            Parameters = @{
                Property      = 'FirewallStatus'
                ExpectedValue = $true
                OperationType = 'eq'
            }
        }
        WindowsFirewallProfile = @{
            Enable     = $true
            Name       = 'Windows Firewall should be set on domain network profile'
            Parameters = @{
                Property      = 'FirewallProfile'
                ExpectedValue = 'DomainAuthenticated'
                OperationType = 'eq'
            }
        }
        DHCPDisabled           = @{
            Enable     = $false
            Name       = 'DHCP should be disabled on network card'
            Parameters = @{
                Property      = 'DHCPEnabled'
                ExpectedValue = $false
                OperationType = 'eq'
            }
        }
    }
}
