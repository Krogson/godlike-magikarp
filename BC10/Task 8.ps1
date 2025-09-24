$auxModules = @("aux_datos_conexion.ps1", "aux_log_data_upgrade_debug.ps1", "aux_load_bc_24_admin.ps1", "aux_get_symbol_reference_json.ps1")

$auxModules | ForEach-Object {
    $auxModule = Join-Path -Path $PSScriptRoot -ChildPath $_

    Import-Module $auxModule
    Write-Debug "Importado auxiliar $auxModule"
}

Log-DataUpgradeDebug -event "Configurando BC24 para ejecutar la migracion de datos"

#Remove-NAVServerInstance -ServerInstance $finalBCInstance

if($(Get-NAVServerInstance | Where-Object { $_.Version -match "24.*" } | Where-Object { $_.ServerInstance -match ".*" + $finalBCInstance }).Count -eq 0){
    Log-DataUpgradeDebug -event "No existe la instancia indicada ($finalBCInstance), se crea una nueva instancia"
    $ServiceAccountCredential = $(New-Object pscredential "NT AUTHORITY\Servicio de red", (new-object System.Security.SecureString))
    Log-DataUpgradeDebug -event "Creando instancia BC 24"
    New-NAVServerInstance -ServerInstance $finalBCInstance `
                        -ManagementServicesPort $finalMgtServicesPort `
                        -ClientServicesPort $finalClientServicesPort `
                        -ClientServicesCredentialType Windows `
                        -DatabaseInstance $finalDatabase.instance `
                        -DatabaseName $finalDatabase.name `
                        -DatabaseServer $finalDatabase.server `
                        -ServiceAccount "User" `
                        -ServiceAccountCredential $ServiceAccountCredential
}

Set-NAVServerConfiguration -ServerInstance $finalBCInstance -KeyName DatabaseName -KeyValue $finalDatabase.name

$migrationAppJson = Get-SymbolReferenceJson -appDir $(Get-Item -Path $migrationExtension)
$DestinationAppsForMigration = '[{"appId":"00000000-0000-0000-0000-000000000003", "name":"' + $masterDataName + '", "publisher":"' + $publisher + '", "version":"' + $versionTarget + '.0.0.0"}]'
Log-DataUpgradeDebug -event "Se configura app de migracion: $DestinationAppsForMigration"

Set-NAVServerConfiguration -ServerInstance $finalBCInstance -KeyName "DestinationAppsForMigration" -KeyValue $DestinationAppsForMigration

Set-NavServerConfiguration -ServerInstance $finalBCInstance -KeyName "EnableTaskScheduler" -KeyValue false

Set-NAVServerConfiguration -ServerInstance $finalBCInstance -KeyName "ManagementApiServicesEnabled" -KeyValue true

Restart-NAVServerInstance -ServerInstance $finalBCInstance

Import-NAVServerLicense -ServerInstance $finalBCInstance -LicenseFile $bc24PartnerLicense

Log-DataUpgradeDebug -event  "Añadiendo usuario actual como super"
$password = "P4ssw0rd" | ConvertTo-SecureString -AsPlainText -Force
New-NAVServerUser -ServerInstance $finalBCInstance -WindowsAccount "$Env:UserDomain\$Env:UserName" -Password $password -ErrorAction Stop
New-NAVServerUserPermissionSet -ServerInstance $finalBCInstance -WindowsAccount "$Env:UserDomain\$Env:UserName" -PermissionSetId "SUPER"

Restart-NAVServerInstance -ServerInstance $finalBCInstance

Log-DataUpgradeDebug -event  "BC24 configurada para ejecutar la migracion de datos"