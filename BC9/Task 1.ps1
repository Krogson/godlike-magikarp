$auxModules = @("aux_datos_conexion.ps1", "aux_log_data_upgrade_debug.ps1", "aux_load_bc_14_admin.ps1", "aux_remove_file_line.ps1", "aux_convert_table_data_to_al_syntax.ps1", "aux_compilar_app.ps1", "aux_vs_code.ps1")

$auxModules | % {
    $auxModule = Join-Path -Path $PSScriptRoot -ChildPath $_

    Import-Module $auxModule -Force
    Write-Debug "Importado auxiliar $auxModule"
}

if (-not ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Log-DataUpgradeDebug "Debe ejecutar este script como administrador." -color Red
    exit
}

Log-DataUpgradeDebug -event "Generando extension masterdata para upgrade"

@($stdTableDataOnlyDir, $modTableDataOnlyDir, $deltaTableDataOnlyDir, "$alTableDataOnlyDir\.alpackages", "$alMSAppsDir\.alpackages", $emptyAppsFolder, $appsFolder) | % {    
    if(Test-Path -Path $_){
        Remove-Item -Path $_ -Recurse -Force
    }     

    New-Item -ItemType Directory -Path $_ | Out-Null
}

Log-DataUpgradeDebug -event  "Añadiendo usuario actual como super"

$stdCon = $stdDatabase.server
if ($($stdDatabase.instance) -ne "") {
$stdCon = "$($stdDatabase.server)\$($stdDatabase.instance)"
}

$modCon = $modDatabase.server
if ($($modDatabase.instance) -ne "") {
$modCon = "$($modDatabase.server)\$($modDatabase.instance)"
}

Log-DataUpgradeDebug -event "Exportando tableData (ESTANDAR)"
Export-NAVApplicationObject -DatabaseServer "$($stdCon)" -DatabaseName $stdDatabase.Name -ExportToNewSyntax -Path $(Join-Path -Path $stdTableDataOnlyDir -ChildPath "tableData.txt") -Filter 'Type=Table;Id=1..1999999999' | Out-Null

#Se exporta con ErrorAction=Continue porque algunos objetos (p.e. tabla TO-DO) fallan al exportarse y los demas objetos si lo hacen
Log-DataUpgradeDebug -event "Exportando tableData (CLIENTE)"
Export-NAVApplicationObject -DatabaseServer "$($modCon)" -DatabaseName $modDatabase.Name -ExportToNewSyntax -Path "$($modTableDataOnlyDir)\tableData.txt" -Filter 'Type=Table;Id=1..1999999999' -ErrorAction Continue | Out-Null 

Log-DataUpgradeDebug -event "Generando deltas"
Compare-NAVApplicationObject -OriginalPath $stdTableDataOnlyDir -ModifiedPath $modTableDataOnlyDir -DeltaPath $deltaTableDataOnlyDir -ExportToNewSyntax | Out-Null

Log-DataUpgradeDebug -event "Transformando deltas en AL Code"
Convert-TableDataToALSyntax -source $deltaTableDataOnlyDir -target $alTableDataOnlyDir -ErrorAction SilentlyContinue

Log-DataUpgradeDebug -event "Generando proyecto masterdata"
Get-ChildItem -Path $alMSAppsDir | % {
    Copy-Item -Path $_.FullName -Destination $(Join-Path -Path $(Join-Path $alTableDataOnlyDir -ChildPath ".alpackages") -ChildPath $_.Name)
}
  
Set-Content -Path $(Join-Path -Path $alTableDataOnlyDir -ChildPath "app.json") -Value $(ConvertTo-Json -InputObject $appJsonMasterData)

Copy-Item -Path $(Join-Path -Path $PSScriptRoot -ChildPath "masterDataReadme.md") -Destination $alTableDataOnlyDir

Copy-Item -Path $alTableDataOnlyDir -Destination "$emptyAppsFolder" -Recurse

Log-DataUpgradeDebug -event "Compilando masterdata"
if(-not($(Compilar-ExtensionAL -appPath $emptyAppsFolder$masterDataName))){
    Log-DataUpgradeDebug "No se ha podido compilar la masterData, se abrirá VSCode para que revise los errores de compilacion y compile la extension" -color Red
    Log-DataUpgradeDebug $emptyAppsFolder$masterDataName
    Run-VSCode -folder $emptyAppsFolder$masterDataName
}
Log-DataUpgradeDebug -event  "Extension masterdata para upgrade generada" -color Green
Log-DataUpgradeDebug -event  "Una vez se haya generado la masterdata y compilado, copiarla a la ruta $migrationDir$masterDataName" -color Yellow