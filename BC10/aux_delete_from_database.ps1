function Delete-From-Database{
    param(
        [string]$database,
        [string]$serverInstance
    )

    $query = @"
DELETE FROM [ddbb].[dbo].[Server Instance]
DELETE FROM [ddbb].[dbo].[Debugger Breakpoint]
"@.Replace("ddbb", $database)

    Log-DataUpgradeDebug -event "Ejecutando consulta SQL: $($query)"
    Invoke-Sqlcmd -ServerInstance "$serverInstance" -Database "$database" -Query $query
}