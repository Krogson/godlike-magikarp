Get-Module | Where-Object { $_.Name -match "Microsoft.Dynamics*" } | Remove-Module #Remove BC modules to ensure they're imported as needed
. "C:\Program Files\Microsoft Dynamics 365 Business Central\140\Service\NavAdminTool.ps1" | Out-Null
. "C:\Program Files (x86)\Microsoft Dynamics 365 Business Central\140\RoleTailored Client\NavModelTools.ps1" -NavIde $finsql140 | Out-Null