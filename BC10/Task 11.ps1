$auxModules = @("aux_datos_conexion.ps1", "aux_log_data_upgrade_debug.ps1", "aux_load_bc_24_admin.ps1")

$auxModules | ForEach-Object {
    $auxModule = Join-Path -Path $PSScriptRoot -ChildPath $_

    Import-Module $auxModule -Force
    Write-Debug "Importado auxiliar $auxModule"
}
Log-DataUpgradeDebug -event "Ejecutando migracion de datos"

#Task 12-1
Log-DataUpgradeDebug -event "Iniciando migracion de datos"
Start-NAVDataUpgrade -ServerInstance $finalBCInstance -Tenant $tenant -FunctionExecutionMode Serial -SkipAppVersionCheck -Force


Get-NAVDataUpgrade -ServerInstance $finalBCInstance -Tenant $tenant -Detailed | ForEach-Object {
    Write-Host $_.ModuleName + " : " + $_.State
}


#Task 12-3
Get-ChildItem -Path $emptyAppsFolder -Filter "app.json" -Recurse | ForEach-Object {    
    $appJson = Get-Content -Path $_.FullName -Raw | ConvertFrom-Json

    Log-DataUpgradeDebug -event "Instalando $($appJson.Name) v$($appJson.Version)"
    Install-NAVApp -ServerInstance $finalBCInstance -Name $appJson.Name #-Version <extension version>
}

Install-NAVApp -ServerInstance $finalBCInstance -Name $nameUpgrade #-Version <extension version>

Get-NAVAppInfo -ServerInstance $finalBCInstance -Tenant $tenant -TenantSpecificProperties | Format-Table -Property Name,Version,IsInstalled

Log-DataUpgradeDebug -event "Migracion de datos ejecutada"