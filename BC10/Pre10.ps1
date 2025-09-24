$auxModules = @("aux_datos_conexion.ps1", "aux_log_data_upgrade_debug.ps1", "aux_load_bc_24_admin.ps1")

$auxModules | ForEach-Object {
    $auxModule = Join-Path -Path $PSScriptRoot -ChildPath $_

    Import-Module $auxModule -Force
    Write-Debug "Importado auxiliar $auxModule"
}

Log-DataUpgradeDebug -event "Publicando primera version de apps de migracion"

Log-DataUpgradeDebug -event "Publicando app migracion V1"
#Publish-NAVApp -ServerInstance $finalBCInstance -Path $migrationV1App -SkipVerification

Get-ChildItem -Path $emptyAppsFolder -Filter "*.app" -Recurse | Where-Object { $_.FullName -notmatch "\\apps($|\\)" -and $_.FullName -notmatch "\\.alpackage($|\\)" } |  ForEach-Object {
    $currentApp = $_
    Log-DataUpgradeDebug -event "Publicando $($currentApp.PSParentPath) $($currentApp.Name)" 
    
    #Publish-NAVApp -ServerInstance $finalBCInstance -Path $_.FullName -SkipVerification
}

#Restart-NAVServerInstance -ServerInstance $finalBCInstance

Log-DataUpgradeDebug -event  "Primera version de las apps de migracion publicadas"