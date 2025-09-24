$auxModules = @("aux_datos_conexion.ps1", "aux_log_data_upgrade_debug.ps1", "aux_load_bc_24_admin.ps1", "aux_get_symbol_reference_json.ps1")

$auxModules | ForEach-Object {
    $auxModule = Join-Path -Path $PSScriptRoot -ChildPath $_

    Import-Module $auxModule -Force
    Write-Debug "Importado auxiliar $auxModule"
}

Log-DataUpgradeDebug -event "Sincronizando tenant BC24"

#Task 11-2
Sync-NAVTenant -ServerInstance $finalBCInstance -Mode Sync -Tenant $tenant -Force

#Task 11-3
Log-DataUpgradeDebug -event "Sincronizando app migracion"
Log-DataUpgradeDebug "Comienza Sync"
Sync-NAVApp -ServerInstance $finalBCInstance -Tenant $tenant -Name $nameUpgrade -Version "1.0.0.0"

#Task 11-4
Log-DataUpgradeDebug -event "Sincronizando apps vacias"
Get-ChildItem -Path $emptyAppsFolder -Filter "app.json" -Recurse | ForEach-Object {    
    $appJson = Get-Content -Path $_.FullName -Raw | ConvertFrom-Json

    Log-DataUpgradeDebug -event "Sincronizando $($appJson.Name) v$($appJson.Version)"
    Sync-NavApp -ServerInstance $finalBCInstance -Tenant $tenant -Name $appJson.Name -Version $appJson.Version
}

Log-DataUpgradeDebug -event "Tenant BC24 sincronizado"