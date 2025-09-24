$auxModules = @("aux_datos_conexion.ps1", "aux_log_data_upgrade_debug.ps1", "aux_load_bc_14_admin.ps1")

$auxModules | ForEach-Object {
    $auxModule = Join-Path -Path $PSScriptRoot -ChildPath $_

    Import-Module $auxModule -Force
    Write-Debug "Importado auxiliar $auxModule"
}
Log-DataUpgradeDebug -event "Preparando base de datos para upgrade"
Log-DataUpgradeDebug -event "Desinstalando extensiones"
Get-NAVAppInfo -ServerInstance $BCInstance -Tenant $tenant | ForEach-Object { Uninstall-NAVApp -ServerInstance $BCInstance -Tenant $tenant -Name $_.Name -Version $_.Version -Force}

Log-DataUpgradeDebug -event "Despublicando extensiones"
Get-NAVAppInfo -ServerInstance $BCInstance | ForEach-Object { Unpublish-NAVApp -ServerInstance $BCInstance -Name $_.Name -Version $_.Version}

Log-DataUpgradeDebug -event "Despublicando simbolos"
Get-NAVAppInfo -ServerInstance $BCInstance -SymbolsOnly | ForEach-Object { Unpublish-NAVApp -ServerInstance $BCInstance -Name $_.Name -Version $_.Version }

Log-DataUpgradeDebug -event "Parando instancia BC"
Stop-NAVServerInstance -ServerInstance $BCInstance

Log-DataUpgradeDebug -event "Limpiando referencias licencia FLF"
@('UPDATE [master].[dbo].[$ndo$srvproperty] SET [license] = null',`
  'UPDATE [model].[dbo].[$ndo$dbproperty] SET [license] = null'.Replace("model", $modDatabase.name),`
  'UPDATE [model].[dbo].[$ndo$tenantproperty] SET [license] = null'.Replace("model", $modDatabase.name)) | ForEach-Object {
    Log-DataUpgradeDebug -event "Ejecutando T-SQL: $_"
    Invoke-Sqlcmd -ServerInstance "$($modDatabase.server)\$($modDatabase.instance)" -Database $modDatabase.name -Query $_
}

Log-DataUpgradeDebug -event  "Base de datos preparada para upgrade"