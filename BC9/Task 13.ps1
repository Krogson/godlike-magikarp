$auxModules = @("aux_datos_conexion.ps1", "aux_log_data_upgrade_debug.ps1", "aux_load_bc_24_admin.ps1")

$auxModules | ForEach-Object {
    $auxModule = Join-Path -Path $PSScriptRoot -ChildPath $_

    Import-Module $auxModule -Force
    Write-Debug "Importado auxiliar $auxModule"
}

Log-DataUpgradeDebug -event "Sincronizando extensiones definitivas"

$finalVersionApps | ForEach-Object {
    $appName = $_

    $app = Get-NavAppInfo -ServerInstance $finalBCInstance -tenantSpecificProperties -tenant $tenant | Where-Object { $_.Name -eq "$appName" }

    #In the case of the migration app, there will be two versions published.
    #As the versions are ordered from highest to lowest, selecting the first one in the list
    #will select the correct version (v2).
    if($app.GetType().FullName -eq "System.Object[]"){
        $app = $app | Sort-Object -Property Version | Select-Object -Last 1
    }

    Log-DataUpgradeDebug -event "Sincronizando $($app.Name) v$($app.Version)"
    Sync-NavApp -ServerInstance $finalBCInstance -Name $app.Name -Version $app.Version
}

Log-DataUpgradeDebug -event "Sincronizando definitivas publicadas"

Log-DataUpgradeDebug -event "Sincronizando extension de migracion"

$app = Get-NavAppInfo -ServerInstance $finalBCInstance -tenantSpecificProperties -tenant $tenant | Where-Object { $_.Name -eq "$nameUpgrade" }

if($app.GetType().FullName -eq "System.Object[]"){
    $app = $app | Sort-Object -Property Version | Select-Object -Last 1
}

Log-DataUpgradeDebug -event "Sincronizando $($app.Name) v$($app.Version)"
Sync-NavApp -ServerInstance $finalBCInstance -Name $app.Name -Version $app.Version -Mode "ForceSync" # -Force

Log-DataUpgradeDebug -event "Extension de migracion sincronizada"