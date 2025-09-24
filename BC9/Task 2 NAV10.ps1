$auxModules = @("aux_datos_conexion.ps1", "aux_log_data_upgrade_debug.ps1", "aux_load_bc_10_admin.ps1")

$auxModules | ForEach-Object {
    $auxModule = Join-Path -Path $PSScriptRoot -ChildPath $_

    Import-Module $auxModule -Force
    Write-Debug "Importado auxiliar $auxModule"
}
Log-DataUpgradeDebug -event "Preparando base de datos para upgrade"
Log-DataUpgradeDebug -event "Desinstalando extensiones"
Get-NAVAppInfo -ServerInstance $NAVInstance -Tenant $tenant | ForEach-Object { Uninstall-NAVApp -ServerInstance $NAVInstance -Tenant $tenant -Name $_.Name -Version $_.Version -Force}

Log-DataUpgradeDebug -event "Despublicando extensiones"
Get-NAVAppInfo -ServerInstance $NAVInstance | ForEach-Object { Unpublish-NAVApp -ServerInstance $NAVInstance -Name $_.Name -Version $_.Version}


Log-DataUpgradeDebug -event  "Base de datos preparada para upgrade" -color Green