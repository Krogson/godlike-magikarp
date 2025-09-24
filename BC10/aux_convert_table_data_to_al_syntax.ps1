function Convert-TableDataToALSyntax{
    param(
        [Parameter(Mandatory=$true)][string] $source,
        [Parameter(Mandatory=$true)][string] $target
    )
    # Escape paths properly to avoid problems with spaces or special characters.
    # $source = "`"$source`""
    # $target = "`"$target`""

    # Build the command with escaped paths
    $command = "--source=$source --target=$target --tableDataOnly"
    Write-Debug "Ejecutando el comando: $command"
    write-host "Ejecutando el comando: $command" -ForegroundColor Yellow
    try {
        & $txt2alPath --source=$source --target=$target --tableDataOnly
        Write-Host "Comando ejecutado exitosamente" -ForegroundColor Green
    } catch {
        Write-Host "Ocurrió un error al ejecutar el comando: $_" -ForegroundColor Red
    }    
}