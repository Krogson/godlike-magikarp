$auxModules = @("aux_datos_conexion.ps1", "aux_log_data_upgrade_debug.ps1", "aux_load_bc_14_admin.ps1")

$auxModules | ForEach-Object {
    $auxModule = Join-Path -Path $PSScriptRoot -ChildPath $_

    Import-Module $auxModule -Force
    Write-Debug "Importado auxiliar $auxModule"
}
if (1 -eq 0)
{
Log-DataUpgradeDebug -event "Preparando instancia BC para upgrade"
$ServiceAccountCredential = $(New-Object pscredential "NT AUTHORITY\Servicio de red", (new-object System.Security.SecureString))
Log-DataUpgradeDebug -event "Creando instancia BC"

Remove-NAVServerInstance $BCInstance

New-NAVServerInstance -ServerInstance $BCInstance `
                      -ManagementServicesPort $mgtServicesPort `
                      -ClientServicesPort $clientServicesPort `
                      -ClientServicesCredentialType Windows `
                      -DatabaseInstance $modDatabase.instance `
                      -DatabaseName $modDatabase.name `
                      -DatabaseServer $modDatabase.server `
                      -ServiceAccount "User" `
                      -ServiceAccountCredential $ServiceAccountCredential

New-NetFirewallRule -DisplayName "Nav Service $BCInstance" -Direction inbound -Profile Any -Action Allow -LocalPort $clientServicesPort -Protocol TCP
Enable-NetFirewallRule -DisplayName "Nav Service $BCInstance"

Log-DataUpgradeDebug -event "Arrancando instancia BC"
$BCInstanceStartTime = Get-Date
Start-NAVServerInstance -ServerInstance $BCInstance | Out-Null

Start-Sleep -Seconds 10
$eventSource = "MicrosoftDynamicsNavServer$" + $BCInstance
$startNavServerInstanceErrors = Get-EventLog -LogName Application -EntryType Error -Source $($eventSource + "*") -Newest 1 -After $BCInstanceStartTime -ErrorAction SilentlyContinue
if($null -ne $startNavServerInstanceErrors){    
    Write-Host "No ha sido posible arrancar la instancia de BC debido a los siguientes errores:" -ForegroundColor Red
    $startNavServerInstanceErrors | Format-Table
    $star
}
}
Restart-NAVServerInstance -ServerInstance $BCInstance

Import-NAVServerLicense -ServerInstance $BCInstance -LicenseFile $bc14PartnerLicense
Restart-NAVServerInstance -ServerInstance $BCInstance

Sync-NAVTenant -ServerInstance $BCInstance

Log-DataUpgradeDebug -event  "A�adiendo usuario actual como super"
New-NAVServerUser -ServerInstance $BCInstance -WindowsAccount "$Env:UserDomain\$Env:UserName" -ErrorAction Stop
New-NAVServerUserPermissionSet -ServerInstance $BCInstance -WindowsAccount "$Env:UserDomain\$Env:UserName" -PermissionSetId "SUPER"

Log-DataUpgradeDebug -event  "Instancia BC para upgrade preparada" -color Green