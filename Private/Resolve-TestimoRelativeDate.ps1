function Resolve-TestimoRelativeDate {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string] $Expression,
        [datetime] $Now = (Get-Date)
    )

    # JSON stores relative thresholds as text. Never execute configuration text.
    if ($Expression -match '^\s*Get-Date\s*$') {
        return $Now
    }
    if ($Expression -notmatch '^\s*\(\s*Get-Date\s*\)\s*\.Add(Days|Hours|Minutes|Seconds|Months|Years)\(\s*([+-]?\d+)\s*\)\s*$') {
        throw 'Unsupported relative date. Use Get-Date or an expression such as (Get-Date).AddDays(-60).'
    }
    $Offset = [int] $Matches[2]
    switch ($Matches[1]) {
        'Days'    { $Now.AddDays($Offset) }
        'Hours'   { $Now.AddHours($Offset) }
        'Minutes' { $Now.AddMinutes($Offset) }
        'Seconds' { $Now.AddSeconds($Offset) }
        'Months'  { $Now.AddMonths($Offset) }
        'Years'   { $Now.AddYears($Offset) }
    }
}
