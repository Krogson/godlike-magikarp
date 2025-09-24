$auxModules = @("aux_datos_conexion.ps1", "aux_log_data_upgrade_debug.ps1", "aux_load_bc_24_admin.ps1")

$auxModules | ForEach-Object {
    $auxModule = Join-Path -Path $PSScriptRoot -ChildPath $_

    Import-Module $auxModule -Force
    Write-Debug "Importado auxiliar $auxModule"
}
Log-DataUpgradeDebug -event "Ejecutando migracion de datos"

#Task 13
Log-DataUpgradeDebug -event "Publicando segunda version de apps de migracion"

Log-DataUpgradeDebug -event "Publicando app migracion V2"
Publish-NAVApp -ServerInstance $finalBCInstance -Path $migrationV2App -SkipVerification

foreach ($app in $fromApps) {
    if (Test-Path $app) {
        Log-DataUpgradeDebug -event "Publicando $($app)"
        Publish-NAVApp -ServerInstance $finalBCInstance -Path $app -SkipVerification
        Log-DataUpgradeDebug "Publicado: $app"
    } else {
        Log-DataUpgradeDebug "El archivo $app no existe."
    }
}

Restart-NAVServerInstance -ServerInstance $finalBCInstance

Log-DataUpgradeDebug -event  "Segunda version de las apps de migracion publicadas"