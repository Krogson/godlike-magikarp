$auxModules = @("aux_datos_conexion.ps1", "aux_log_data_upgrade_debug.ps1", "aux_compilar_app.ps1", "aux_get_symbol_reference_json.ps1")

$auxModules | % {
    $auxModule = Join-Path -Path $PSScriptRoot -ChildPath $_

    Import-Module $auxModule -Force
    Write-Debug "Importado auxiliar $auxModule"
}

Log-DataUpgradeDebug -event "Generando extensiones vacias"

# Init a counter for the pattern numbers
$index = 0

foreach ($extensionVacia in $extensionesVacias) {
    Log-DataUpgradeDebug -event "Generando proyecto $extensionVacia"
    $index++  # Increase the counter
    $path = "$($emptyAppsFolder)$($extensionVacia.name)"
    if(Test-Path -Path $path){
        Remove-Item -Path $path -Recurse
    }

    New-Item -ItemType Directory -Path "$path\.alpackages" | Out-Null
    Set-Content -Path $(Join-Path -Path $path -ChildPath "app.json") -Value $(ConvertTo-Json -InputObject $extensionVacia)

    Log-DataUpgradeDebug -event  "Compilando $path"
    Compilar-ExtensionAL -appPath $path | Out-Null
}

Log-DataUpgradeDebug -event  "Copiando $msSystemApplicationDir a $appsFolder"
Copy-Item -Path $msSystemApplicationDir -Destination $appsFolder
Log-DataUpgradeDebug -event  "Copiando $msBusinessDir a $appsFolder"
Copy-Item -Path $msBusinessDir -Destination $appsFolder
Log-DataUpgradeDebug -event  "Copiando $msBaseApplicationDir a $appsFolder"
Copy-Item -Path $msBaseApplicationDir -Destination $appsFolder
Log-DataUpgradeDebug -event  "Copiando $msApplicationDir a $appsFolder"
Copy-Item -Path $msApplicationDir -Destination $appsFolder

Log-DataUpgradeDebug -event  "Compilando extensiones vacias"
Get-ChildItem -Path $emptyAppsFolder -Exclude "Apps" | ForEach-Object {
    Log-DataUpgradeDebug -event  "Compilando $_"
    
    Compilar-ExtensionAL -appPath $_.FullName | Out-Null
}
Log-DataUpgradeDebug -event  "Extensiones vacias compiladas" -color Green