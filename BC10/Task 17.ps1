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

$NAVApplication = Get-NAVApplication -ServerInstance $finalBCInstance

if ($NAVApplication.ApplicationVersion -lt $BCVersion) {

    Log-DataUpgradeDebug -event "Actualizando la version de la aplicacion en la base de datos"

    Log-DataUpgradeDebug -event "Fijando version $($BCVersion)"
    Set-NAVApplication -ServerInstance $finalBCInstance -ApplicationVersion $BCVersion -Force

    Log-DataUpgradeDebug -event "Sincronizando tenant"
    Sync-NAVTenant -ServerInstance $finalBCInstance -Mode Sync -Tenant $tenant -Force

    Log-DataUpgradeDebug -event "Ejecutando upgrade"
    Start-NAVDataUpgrade -ServerInstance $finalBCInstance -FunctionExecutionMode Serial -Tenant $tenant  -Force

    Log-DataUpgradeDebug -event "Actualizando la version de la aplicacion en las ventanas de ayuda y soporte en el cliente web"
    Set-NAVServerConfiguration -ServerInstance $finalBCInstance -KeyName SolutionVersionExtension -KeyValue "437dbf0e-84ff-417a-965d-ed2bb9650972" -ApplyTo All
    
    Restart-NAVServerInstance -ServerInstance $finalBCInstance

    Log-DataUpgradeDebug -event "Version de la aplicacion actualizada con exito" -color Green
}