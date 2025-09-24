$auxModules = @("aux_datos_conexion.ps1", "aux_log_data_upgrade_debug.ps1", "aux_load_bc_10_admin.ps1")

$auxModules | ForEach-Object {
    $auxModule = Join-Path -Path $PSScriptRoot -ChildPath $_

    Import-Module $auxModule -Force
    Write-Debug "Importado auxiliar $auxModule"
}
Get-Module
Log-DataUpgradeDebug -event "Preparando instancia NAV100 para upgrade"
$ServiceAccountCredential = $(New-Object pscredential "NT AUTHORITY\Servicio de red", (new-object System.Security.SecureString))
Log-DataUpgradeDebug -event "Creando instancia NAV100"

#Remove-NAVServerInstance $NAVInstance

New-NAVServerInstance -ServerInstance $NAVInstance `
                      -ManagementServicesPort $initialMgtServicesPort `
                      -ClientServicesPort $initialClientServicesPort `
                      -ClientServicesCredentialType Windows `
                      -DatabaseInstance $initialDatabase.instance `
                      -DatabaseName $initialDatabase.name `
                      -DatabaseServer $initialDatabase.server `
                      -ServiceAccount "User" `
                      -ServiceAccountCredential $ServiceAccountCredential

New-NetFirewallRule -DisplayName "Nav Service $NAVInstance" -Direction inbound -Profile Any -Action Allow -LocalPort $clientServicesPort -Protocol TCP
Enable-NetFirewallRule -DisplayName "Nav Service $NAVInstance"

Log-DataUpgradeDebug -event "Arrancando instancia NAV100"
$NAVInstanceStartTime = Get-Date
Restart-Service -Name $NAVService | Out-Null

Start-Sleep -Seconds 10

$startNavServerInstanceErrors = Get-EventLog -LogName Application -EntryType Error -Source $($NAVService + "*") -Newest 1 -After $NAVInstanceStartTime -ErrorAction SilentlyContinue
if($null -ne $startNavServerInstanceErrors){    
    Write-Host "No ha sido posible arrancar la instancia de NAV debido a los siguientes errores:" -ForegroundColor Red
    $startNavServerInstanceErrors | Format-Table
}


Log-DataUpgradeDebug -event  "Instancia NAV100 para upgrade preparada" -color Green