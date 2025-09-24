$auxModules = @("aux_datos_conexion.ps1", "aux_log_data_upgrade_debug.ps1", "aux_load_bc_10_admin.ps1", "aux_eliminar_objetos.ps1", "aux_delete_from_database.ps1", "aux_backup_database.ps1")

$auxModules | ForEach-Object {
    $auxModule = Join-Path -Path $PSScriptRoot -ChildPath $_

    Import-Module $auxModule -Force
    Write-Debug "Importado auxiliar $auxModule"
}

Log-DataUpgradeDebug -event "Instalando licencia en la base de datos"

#Import-NAVServerLicense -ServerInstance $NAVInstance -LicenseFile $bc9PartnerLicense

#Restart-Service -Name $NAVService | Out-Null

#Start-Sleep -Seconds 10

#Log-DataUpgradeDebug -event  "Licencia importada correctamente"

Log-DataUpgradeDebug -event "Eliminando objetos no necesarios de NAV100 para la migracion de datos"

Eliminar-ObjetosNAV -finsqlPath $finsql100 -servername "$($initialDatabase.server)\$($initialDatabase.instance)" -database $initialDatabase.name -navservermanagementport $initialMgtServicesPort

Restart-Service -Name $NAVService | Out-Null

Start-Sleep -Seconds 10

Delete-From-Database -serverInstance "$($initialDatabase.server)\$($initialDatabase.instance)" -database $initialDatabase.name -Debug

Log-DataUpgradeDebug -event  "Objetos de NAV100 eliminados correctamente"

Log-DataUpgradeDebug -event "Guardando BAK ($initialBakPath)"
Backup-Database -serverInstance "$($initialDatabase.server)\$($initialDatabase.instance)" -database $initialDatabase.name -backupPath $initialBakPath -Debug
Log-DataUpgradeDebug -event "BAK guardado en ($initialBakPath). Restaurar la BAK en la base de datos de BC $versionSource" -color Green