$auxModules = @("aux_datos_conexion.ps1", "aux_log_data_upgrade_debug.ps1", "aux_load_bc_24_admin.ps1")

$auxModules | ForEach-Object {
    $auxModule = Join-Path -Path $PSScriptRoot -ChildPath $_

    Import-Module $auxModule -Force
    Write-Debug "Importado auxiliar $auxModule"
}

Get-NAVAppInfo -ServerInstance $finalBCInstance | ForEach-Object {
    if ($_.Name -eq "System Application") {
        $BCVersion = $_.Version
    }
}
 
#Remove-navwebserverinstance -webserverinstance $finalBCInstance
New-navwebserverinstance -webserverinstance $finalBCInstance -server localhost -serverinstance $finalBCInstance -ClientServicesCredentialType $(Get-NAVServerConfiguration -serverinstance $finalBCInstance -key ClientServicesCredentialType)
Set-NAVWebServerInstanceConfiguration -webserverinstance $finalBCInstance -keyName ClientServicesPort -KeyValue $(Get-NAVServerConfiguration -serverinstance $finalBCInstance -key ClientServicesPort)
Set-NAVWebServerInstanceConfiguration -webserverinstance $finalBCInstance -keyName ManagementServicesPort -KeyValue $(Get-NAVServerConfiguration -serverinstance $finalBCInstance -key ManagementServicesPort)
Start-Process $($(Get-NAVWebServerInstance -WebServerInstance $finalBCInstance).Uri)
Log-DataUpgradeDebug "Puede acceder a BC con su explorador de internet a través de la dirección $($(Get-NAVWebServerInstance -WebServerInstance $finalBCInstance).Uri)" -color Green