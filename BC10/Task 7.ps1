$auxModules = @("aux_datos_conexion.ps1", "aux_log_data_upgrade_debug.ps1", "aux_load_bc_24_admin.ps1")

$auxModules | ForEach-Object {
    $auxModule = Join-Path -Path $PSScriptRoot -ChildPath $_

    Import-Module $auxModule -Force
    Write-Debug "Importado auxiliar $auxModule"
}

Log-DataUpgradeDebug -event "Convirtiendo BBDD 14->24"

Invoke-NAVApplicationDatabaseConversion -DatabaseServer "$($finalDatabase.server)\$($finalDatabase.instance)"  -DatabaseName $finalDatabase.name -Force

Log-DataUpgradeDebug -event  "BBDD convertida 14->24"