function Backup-Database{
    param(
        [string]$database,
        [string]$serverInstance,
        [string]$backupPath
    )

    $query = @"
BACKUP DATABASE [ddbb] TO  DISK = N'backupPath' WITH NOFORMAT, NOINIT,  NAME = N'ddbb-Full Database Backup', SKIP, NOREWIND, NOUNLOAD,  STATS = 10
GO
"@.Replace("ddbb", $database).Replace("backupPath", $backupPath)

    Write-Debug "Ejecutando consulta SQL: $($query)"
    Invoke-Sqlcmd -ServerInstance $serverInstance -Database $database -Query $query -QueryTimeout 0
}