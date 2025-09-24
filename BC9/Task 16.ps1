$auxModules = @("aux_datos_conexion.ps1", "aux_log_data_upgrade_debug.ps1", "aux_load_bc_24_admin.ps1", "aux_get_symbol_reference_json.ps1")

$auxModules | ForEach-Object {
    $auxModule = Join-Path -Path $PSScriptRoot -ChildPath $_

    Import-Module $auxModule -Force
    Write-Debug "Importado auxiliar $auxModule"
}
Log-DataUpgradeDebug -event "Actualizando e instalando extensiones finales"

foreach ($appPublished in $finalVersionApps) {
        $app = Get-NavAppInfo -ServerInstance $finalBCInstance -tenantSpecificProperties -tenant "default" | Where-Object { $_.Name -eq $appPublished }
        if($app.GetType().FullName -eq "System.Object[]"){
            $app = $app | Sort-Object -Property Version | Select-Object -Last 1

            $logMessage = "Actualizando $($app.Name) v$($app.Version) que tiene versiones previas publicadas"
            Log-DataUpgradeDebug -event $logMessage

            Start-NavAppDataUpgrade -ServerInstance $finalBCInstance -Name $app.Name -Version $app.Version
        } else {
            $logMessage = "Instalando $($app.Name) v$($app.Version) que no tiene versiones previas publicadas"
            Log-DataUpgradeDebug -event $logMessage
            try{
                Install-NavApp -ServerInstance $finalBCInstance -Name $app.Name -Version $app.Version
            }catch [System.InvalidOperationException]{
                #If it cannot be installed, an error message appears stating that a previous version was installed and must be upgraded.
                $earlyVersionInstalled = ".*Cannot install the extension.*because an earlier version was already installed"

                if ($_.Exception.Message -match $earlyVersionInstalled){
                    $app = $app | Sort-Object -Property Version | Select-Object -Last 1

                    $logMessage = "Actualizando $($app.Name) v$($app.Version) que tiene versiones previas publicadas"
                    Log-DataUpgradeDebug -event $logMessage

                    Start-NavAppDataUpgrade -ServerInstance $finalBCInstance -Name $app.Name -Version $app.Version
                }
                else {
                    throw $_.Exception
                }    
            }
        }
}