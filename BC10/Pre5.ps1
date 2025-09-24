$auxModules = @("aux_datos_conexion.ps1", "aux_log_data_upgrade_debug.ps1")

$auxModules | ForEach-Object {
    $auxModule = Join-Path -Path $PSScriptRoot -ChildPath $_

    Import-Module $auxModule
    Write-Debug "Importado auxiliar $auxModule"
}

Log-DataUpgradeDebug -event "Preparando BBDD para upgrade"

if($bakPath -ne ""){
  Log-DataUpgradeDebug -event "Restaurando BAK"
  Restore-SqlDatabase -ServerInstance "$($modDatabase.server)\$($modDatabase.instance)" -Database $modDatabase.name -BackupFile $bakPath
} else {
  Write-Host "No se ha indicado BAK a restaurar, se entiende que el BAK ya ha sido restaurado manualmente" -ForegroundColor Yellow
}

Log-DataUpgradeDebug -event "Configurando modo recuperacion simple"
$query = @"
USE [master];
GO
ALTER DATABASE [model]
SET RECOVERY FULL;
GO
"@.Replace("model", $modDatabase.name)
Invoke-Sqlcmd -ServerInstance "$($modDatabase.server)\$($modDatabase.instance)" -Database $modDatabase.name -Query $query

# Get the companies from the database
$companies = Invoke-Sqlcmd -ServerInstance "$($modDatabase.server)\$($modDatabase.instance)" -Database $modDatabase.name -Query "SELECT [Name] FROM [dbo].[Company]"

Log-DataUpgradeDebug -event "Limpiando log de cambios"
$companies | ForEach-Object {
    $companyName = $_.Name -replace '\.', '_'  # Obtain the company name by replacing . with _, since in the Cronus table they are replaced.
    $query = "TRUNCATE TABLE [$($modDatabase.name)].[dbo].[$companyName$" + "Change Log Entry]"
    Invoke-Sqlcmd -ServerInstance "$($modDatabase.server)\$($modDatabase.instance)" -Database $modDatabase.name -Query $query
}

Log-DataUpgradeDebug -event "Reduciendo BBDD"
$query = "DBCC SHRINKDATABASE(model)".Replace("model", $modDatabase.name)
Invoke-Sqlcmd -ServerInstance "$($modDatabase.server)\$($modDatabase.instance)" -Database $modDatabase.name -Query $query

Log-DataUpgradeDebug -event "Guardando BAK ($finalBakPath)"
Backup-SqlDatabase -ServerInstance "$($modDatabase.server)\$($modDatabase.instance)" -Database $modDatabase.name -BackupFile $finalBakPath
Log-DataUpgradeDebug -event  "BBDD para upgrade preparada"