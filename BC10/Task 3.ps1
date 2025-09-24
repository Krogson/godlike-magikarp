$auxModules = @("aux_datos_conexion.ps1", "aux_procesar_txt.ps1", "aux_log_data_upgrade_debug.ps1", "aux_load_bc_14_admin.ps1", "aux_convert_table_data_to_al_syntax.ps1", "aux_compilar_app.ps1", "aux_vs_code.ps1")

$auxModules | % {
    $auxModule = Join-Path -Path $PSScriptRoot -ChildPath $_

    Import-Module $auxModule -Force
    Write-Debug "Importado auxiliar $auxModule"
}

Log-DataUpgradeDebug -event  "Comprobando precondiciones"
if(-not(Test-Path -Path $emptyAppsFolder)){
    Write-Error "Debe ejecutarse en primer lugar pre_1.ps1 para generar las extensiones vacias"
}
Log-DataUpgradeDebug -event  "Precondiciones comprobadas"


Log-DataUpgradeDebug -event  "Generando extension de migracion (V1)"
Log-DataUpgradeDebug -event  "Generando ficheros table data AL"
@($bctablesonly, $alTableDataOnlyDir, $tableMigrationAppV1Path) | % {    
    if(Test-Path -Path $_){
        Remove-Item -Path $_ -Recurse -Force
    }

    New-Item -ItemType Directory -Path $_ | Out-Null
}


$modCon = $modDatabase.server
if ($($modDatabase.instance) -ne "") {
$modCon = "$($modDatabase.server)\$($modDatabase.instance)"
}

$allTablesBC14 = ""

if ($allTablesBC14 -eq "") {
    Export-NAVApplicationObject -DatabaseServer "$($modCon)" -DatabaseName $modDatabase.Name -ExportToNewSyntax -Path $bctablestxt -Filter 'Type=Table;Id=1..1999999999' | Out-Null
}else{
    Copy-Item -Path $allTablesBC14 -Destination $bctablesonly
    $bctablestxt = $allTablesBC14
}
#Copy-Item -Path $bctablestxt -Destination $bctablesonly
Procesar-txt -Path $bctablestxt
Convert-TableDataToALSyntax -source $bctablesonly -target $alTableDataOnlyDir -ErrorAction SilentlyContinue #Se añade que continue por que, por algun motivo, la conversion termina pero da error

Move-Item -Path "$alTableDataOnlyDir\*" -Destination $tableMigrationAppV1Path
Remove-Item -Path $alTableDataOnlyDir

Log-DataUpgradeDebug -event  "Generando proyecto extension migracion (V1)"

Set-Content -Path $(Join-Path -Path $tableMigrationAppV1Path -ChildPath "app.json") -Value $($migrationExtensionAppJson | ConvertTo-Json)

$alPackagesPath = New-Item -ItemType Directory -Path $(Join-Path -Path $tableMigrationAppV1Path -ChildPath ".alpackages")
$systemApp = Get-Item -Path $systemAppSourcePath
Copy-Item -Path $systemApp.FullName -Destination $(Join-Path -Path $alPackagesPath.FullName -ChildPath $systemApp.Name)

Log-DataUpgradeDebug -event  "Compilando extension migracion (V1)"
if(-not($(Compilar-ExtensionAL -appPath $tableMigrationAppV1Path | Out-Null))){
    Write-Host "No se ha podido compilar la extension de migracion V1, se abrirá VSCode para que revise los errores de compilacion y compile la extension" -ForegroundColor Red

    Run-VSCode -folder $tableMigrationAppV1Path
}
Log-DataUpgradeDebug -event  "Extension de migracion (V1) generada"