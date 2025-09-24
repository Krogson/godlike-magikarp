function Log-DataUpgradeDebug{
    param([Parameter(Mandatory=$true)][string] $event,
        [string] $color)
        $str = "[$(Get-Date -Format "yyyyMMdd-hh:mm:ss:fff")] $event"
        if ($color) {
            Write-Host $str -ForegroundColor $color
        } else {
            Write-Host $str
        }
}