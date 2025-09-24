$auxModules = @("aux_datos_conexion.ps1", "aux_log_data_upgrade_debug.ps1", "aux_compilar_app.ps1", "aux_remove_file_line.ps1", "aux_vs_code.ps1")

$auxModules | % {
    $auxModule = Join-Path -Path $PSScriptRoot -ChildPath $_

    Import-Module $auxModule -Force
    Write-Debug "Importado auxiliar $auxModule"
}

Log-DataUpgradeDebug -event  "emptyAppsFolder precondiciones"
if(-not(Test-Path -Path $tableMigrationAppV1Path)){
    Write-Error "Debe ejecutarse en primer lugar pre_1.ps1 para generar las extensiones vacias"
}
if(-not(Test-Path -Path $tableMigrationAppV1Path)){
    Write-Error "Debe ejecutarse en primer lugar pre_2.ps1 para generar la extension de migracion V1"
}
Log-DataUpgradeDebug -event  "Precondiciones comprobadas"


Log-DataUpgradeDebug -event  "Generando extension de migracion (V2)"
if(Test-Path -Path $tableMigrationAppV2Path){
    Remove-Item -Path $tableMigrationAppV2Path -Recurse
}
New-Item -ItemType Directory -Path $tableMigrationAppV2Path | Out-Null

Log-DataUpgradeDebug -event  "Generando migration.json"
$appRules = @()
Get-ChildItem -Path $emptyAppsFolder -Filter "app.json" -Recurse | % {
    $appRules += @{"id" = $(Get-Content $_.FullName | ConvertFrom-Json).id}
}
$migrationJson = @{"apprules" = $appRules}
Set-Content -Path $(Join-Path -Path $tableMigrationAppV2Path -ChildPath "migration.json") -Value $($migrationJson | ConvertTo-Json)

Log-DataUpgradeDebug -event  "Generando app.json (V2)"
$migrationExtensionAppJson.version = "2.0.0.0"
Set-Content -Path $(Join-Path -Path $tableMigrationAppV2Path -ChildPath "app.json") -Value $($migrationExtensionAppJson | ConvertTo-Json)

Log-DataUpgradeDebug -event  "Copiando tablas std a modificar"
$table = "BinContentBuffer.Table.al"
if (Test-Path -Path $(Join-Path -Path $tableMigrationAppV1Path -ChildPath $table)){
Remove-FileLine -PathOrigen "$(Join-Path -Path $tableMigrationAppV1Path -ChildPath $table)"`
                -PathDestino "$(Join-Path -Path $tableMigrationAppV2Path -ChildPath $table)"`
                -lineContentRegex "AccessByPermission = TableData ""Warehouse Source Filter"" = R;"
Remove-FileLine -PathOrigen "$(Join-Path -Path $tableMigrationAppV2Path -ChildPath $table)"`
                -PathDestino "$(Join-Path -Path $tableMigrationAppV2Path -ChildPath $table)"`
                -lineContentRegex "TableRelation = *"
}

$table = "DocumentEntry.Table.al"
if (Test-Path -Path $(Join-Path -Path $tableMigrationAppV1Path -ChildPath $table)){
Remove-FileLine -PathOrigen "$(Join-Path -Path $tableMigrationAppV1Path -ChildPath $table)"`
                -PathDestino "$(Join-Path -Path $tableMigrationAppV2Path -ChildPath $table)"`
                -lineContentRegex "TableRelation = *"
}

$table = "EntrySummary.Table.al"
if (Test-Path -Path $(Join-Path -Path $tableMigrationAppV1Path -ChildPath $table)){
Remove-FileLine -PathOrigen "$(Join-Path -Path $tableMigrationAppV1Path -ChildPath $table)"`
                -PathDestino "$(Join-Path -Path $tableMigrationAppV2Path -ChildPath $table)"`
                -lineContentRegex "AccessByPermission = TableData ""Warehouse Source Filter"" = R;"
Remove-FileLine -PathOrigen "$(Join-Path -Path $tableMigrationAppV2Path -ChildPath $table)"`
                -PathDestino "$(Join-Path -Path $tableMigrationAppV2Path -ChildPath $table)"`
                -lineContentRegex "TableRelation = *"
}

$table = "OptionLookupBuffer.Table.al"
if (Test-Path -Path $(Join-Path -Path $tableMigrationAppV1Path -ChildPath $table)){
Remove-FileLine -PathOrigen "$(Join-Path -Path $tableMigrationAppV1Path -ChildPath $table)"`
                -PathDestino "$(Join-Path -Path $tableMigrationAppV2Path -ChildPath $table)"`
                -lineContentRegex "TableRelation = *"
}

Log-DataUpgradeDebug -event  "Compilando extension migracion (V2)"
New-Item -ItemType Directory -Path $(Join-Path -Path $tableMigrationAppV2Path -ChildPath ".alpackages") | Out-Null
$alPackages = Get-Item -Path $(Join-Path -Path $tableMigrationAppV2Path -ChildPath ".alpackages")
Copy-Item -Path $systemAppSourcePath -Destination $alPackages
if(-not($(Compilar-ExtensionAL -appPath $tableMigrationAppV2Path | Out-Null))){
    Write-Host "No se ha podido compilar la extension de migracion V2, se abrir� VSCode para que revise los errores de compilacion y compile la extension" -ForegroundColor Red

    Run-VSCode -folder $tableMigrationAppV2Path
}
Copy-Item -Path $tableMigrationAppV2Path -Destination "$($emptyAppsFolder)apps\"
Log-DataUpgradeDebug -event  "Extension de migracion (V2) generada"