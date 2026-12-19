function Get-TestimoReportCode {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string] $Code
    )

    # Inspect the example without evaluating it or invoking the commands it contains.
    $Shared = Get-Module -Name PSSharedGoods -All
    $Syntax = [System.Management.Automation.Language.Parser]::ParseInput($Code, [ref] $null, [ref] $null)
    $UsesShared = $Syntax.Find({
        param($Node)
        if ($Node -is [System.Management.Automation.Language.CommandAst]) {
            $Name = $Node.GetCommandName()
            if ($Name -and ($Name -like 'PSSharedGoods\*' -or $Name -in $Shared.ExportedCommands.Keys)) {
                return $true
            }
        }
        return $false
    }, $true)
    if ($UsesShared) {
        @(
            '# If needed, install the prerequisite once for your account'
            '# Install-Module -Name PSSharedGoods -MinimumVersion 0.0.313 -Scope CurrentUser'
            'Import-Module -Name PSSharedGoods -MinimumVersion 0.0.313 -ErrorAction Stop'
            ''
            $Code
        ) -join [Environment]::NewLine
    } else {
        $Code
    }
}
