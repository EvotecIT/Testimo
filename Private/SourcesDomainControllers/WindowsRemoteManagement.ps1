$WindowsRemoteManagement = @{
    Name   = 'DCWindowsRemoteManagement'
    Enable = $true
    Scope  = 'DC'
    Source = @{
        Name           = 'Windows Remote Management'
        Data           = {
            # Install-Module -Name PSSharedGoods -MinimumVersion 0.0.313 -Scope CurrentUser
            Test-WinRM -ComputerName $DomainController
        }
        Details        = [ordered] @{
            Area        = ''
            Description = ''
            Resolution  = ''
            Importance  = 10
            Resources   = @(

            )
        }
        ExpectedOutput = $true
    }
    Tests  = [ordered] @{
        WindowsRemoteManagement = @{
            Enable    = $true
            Name       = 'Test submits an identification request that determines whether the WinRM service is running.'
            Parameters = @{
                Property      = 'Status'
                ExpectedValue = $true
                OperationType = 'eq'
            }
        }
    }
}