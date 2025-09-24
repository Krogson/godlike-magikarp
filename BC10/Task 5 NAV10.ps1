$auxModules = @("aux_datos_conexion.ps1", "aux_log_data_upgrade_debug.ps1", "aux_load_bc_14_admin.ps1")

$auxModules | ForEach-Object {
    $auxModule = Join-Path -Path $PSScriptRoot -ChildPath $_

    Import-Module $auxModule -Force
    Write-Debug "Importado auxiliar $auxModule"
}

Log-DataUpgradeDebug -event "Realizando Upgrade instancia BC"
write-host $BCInstance $tenant
Get-NAVTenant -ServerInstance $BCInstance -tenant $tenant
Sync-NAVTenant -ServerInstance $BCInstance
Start-NavDataUpgrade -ServerInstance $BCInstance -FunctionExecutionMode Serial -ContinueOnError
Get-NAVDataUpgrade -ServerInstance $BCInstance -ErrorOnly
Get-NAVTenant -ServerInstance $BCInstance -tenant $tenant
Log-DataUpgradeDebug -event  "Instancia BC sincronizada"