#Remove-Item Function:Run-VSCode
function Run-VSCode{
    param([String]$folder)

    # Escape paths properly to avoid problems with spaces or special characters.
    $folder = "`"$folder`""
    #$command = """$vsCodeExePath"""
    
    if($folder -ne ""){
        $command = $folder
    }

    # USe Start-Process to execute the command
    try {
        Start-Process -FilePath $vsCodeExePath -ArgumentList $command -NoNewWindow -PassThru
        Write-Host "Comando ejecutado exitosamente" -ForegroundColor Green
    } catch {
        Write-Host "Ocurrió un error al ejecutar el comando: $_" -ForegroundColor Red
    } 
}