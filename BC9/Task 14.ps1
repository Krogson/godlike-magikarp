$auxModules = @("aux_datos_conexion.ps1", "aux_log_data_upgrade_debug.ps1", "aux_load_bc_24_admin.ps1")

$auxModules | ForEach-Object {
    $auxModule = Join-Path -Path $PSScriptRoot -ChildPath $_

    Import-Module $auxModule -Force
    Write-Debug "Importado auxiliar $auxModule"
}

Log-DataUpgradeDebug -event "Ejecutando upgrade en la extension de migracion (V2)"

$app = Get-NavAppInfo -ServerInstance $finalBCInstance -tenantSpecificProperties -tenant $tenant | Where-Object { $_.Name -eq "$nameUpgrade" }

if($app.GetType().FullName -eq "System.Object[]"){
    $app = $app | Sort-Object -Property Version | Select-Object -Last 1
}

Start-NAVAppDataUpgrade -ServerInstance $finalBCInstance -Name $app.Name -version $app.Version

if($(Get-NAVAppInfo -ServerInstance $finalBCInstance -tenant $tenant -TenantSpecificProperties -Name $app.Name -Version $app.Version).IsInstalled -eq $true){
    Log-DataUpgradeDebug -event "Upgrade en la extension de migracion (V2) ejecutado"
} else {
    Write-Error "Upgrade en la extension de migracion (V2) ejecutado con errores: la extension no aparece como instalada, cuando deberia aparecer como instalada"
}