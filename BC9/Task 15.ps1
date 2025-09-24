$auxModules = @("aux_datos_conexion.ps1", "aux_log_data_upgrade_debug.ps1", "aux_load_bc_24_admin.ps1")

$auxModules | ForEach-Object {
    $auxModule = Join-Path -Path $PSScriptRoot -ChildPath $_

    Import-Module $auxModule -Force
    Write-Debug "Importado auxiliar $auxModule"
}

$apps = $app = Get-NavAppInfo -ServerInstance $finalBCInstance -tenantSpecificProperties -tenant $tenant | Where-Object { $_.Name -eq "$nameUpgrade" }

if($app.GetType().FullName -eq "System.Object[]"){
    $app = $app | Sort-Object -Property Version | Select-Object -Last 1
}

Log-DataUpgradeDebug -event "Limpiando extension de migracion"

Log-DataUpgradeDebug -event "Desinstalando extension de migracion (V2)"
Uninstall-NavApp -ServerInstance $finalBCInstance -Name $app.Name -version $app.Version

Log-DataUpgradeDebug -event "Sincronizando extension de migracion (V2) en modo ""Clean"""
Sync-NAVApp -ServerInstance $finalBCInstance -Tenant "default" -Name $app.Name -Version $app.Version -Mode clean -Force

Log-DataUpgradeDebug -event "Despublicando extension de migracion"
$apps | Sort-Object -Property Version | ForEach-Object {
    $app = $_

    Log-DataUpgradeDebug -event "Despublicando version $($app.Version)"

    Unpublish-NAVApp -ServerInstance $finalBCInstance -Name $app.Name -Version $app.Version
}

Get-NAVAppInfo -ServerInstance $finalBCInstance | ForEach-Object {
    if ($_.Version.ToString().Split('.')[0] -eq $versionSource) {
        Log-DataUpgradeDebug -event "Desinstalando $($_.Name) v $($_.Version)"
        Uninstall-NavApp -ServerInstance $finalBCInstance -Name $_.Name -version $_.Version
        Log-DataUpgradeDebug -event "Despublicando $($_.Name) v $($_.Version)"
        Unpublish-NAVApp -ServerInstance $finalBCInstance -Name $_.Name -Version $_.Version
    }
}

if($(Get-NAVAppInfo -ServerInstance $finalBCInstance -tenant $tenant -TenantSpecificProperties | Where-Object { $_.Name -eq "$nameUpgrade" } | Measure-Object).Count -eq 0){
    Log-DataUpgradeDebug -event "Extension de migracion limpiada con exito"
} else {
    Write-Error "Extension de migracion limpiada con errores: la extension de migracion sigue apareciendo publicada, cuando no deberia aparecer ninguna de sus versiones (ni v1 ni v2)"
}