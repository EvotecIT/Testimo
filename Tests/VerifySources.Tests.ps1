BeforeDiscovery {
    # Load this checkout without resolving or installing the optional directory tools.
    $Module = Import-Module "$PSScriptRoot/../Testimo.psm1" -Force -PassThru
    $Ratings = & $Module {
        @{ Importance = $Script:Importance; Status = $Script:StatusTranslation; Action = $Script:ActionType }
    }
    $Cases = foreach ($Row in Get-TestimoSources -Advanced) {
        @{ Id = $Row.Source; Row = $Row; Ratings = $Ratings }
    }
}

Describe 'Testimo sources' {
    It '<Id> has a Boolean enable flag and a supported scope' -ForEach $Cases {
        $Row.Advanced.Enable | Should -BeOfType ([bool])
        $Row.Scope | Should -BeIn 'Forest', 'Domain', 'DC'
    }

    It '<Id> supplies a named data collector' -ForEach $Cases {
        $Row.Advanced.Source | Should -BeOfType ([System.Collections.IDictionary])
        $Row.Name | Should -Not -BeNullOrEmpty
        $Row.Advanced.Source.Data | Should -BeOfType ([scriptblock])
    }

    It '<Id> has report metadata with valid rating values' -ForEach $Cases {
        $Details = $Row.Advanced.Source.Details
        $Details | Should -BeOfType ([System.Collections.IDictionary])
        $Details.Description | Should -BeOfType ([string])
        ($Details.Contains('Area') -or $Details.Contains('Category')) | Should -BeTrue
        ($Details.Resources -is [array]) | Should -BeTrue
        $Ratings.Importance.ContainsKey($Details.Importance) | Should -BeTrue
        if ($Details.Contains('ActionType')) {
            $Ratings.Action.ContainsKey($Details.ActionType) | Should -BeTrue
        }
        if ($Details.Contains('StatusTrue') -or $Details.Contains('StatusFalse')) {
            $Ratings.Status.ContainsKey($Details.StatusTrue) | Should -BeTrue
            $Ratings.Status.ContainsKey($Details.StatusFalse) | Should -BeTrue
        }
    }
}
