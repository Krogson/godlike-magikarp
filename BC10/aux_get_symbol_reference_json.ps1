function Extraer-ArchivoApp7zip{
    param([Parameter(Mandatory=$true)][String]$appPath,
          [Parameter(Mandatory=$true)][String]$outputPath,
          [Parameter(Mandatory=$true)][String]$fileName)

    $7zExe = "C:\Program Files\7-Zip\7z.exe"

    $appPath = "$($appPath)"
    $outputPath = "$($outputPath)"    

    #$command = "$($7zExe) e $($appPath) -o $($outputPath) $fileName"
    $command = "`"$($7zExe)`" e `"$($appPath)`" -o`"$($outputPath)`" `"$fileName`""

    #$command | cmd > $null
    cmd.exe /c $command
}

function Get-SymbolReferenceJson{
    param([Parameter(Mandatory=$true)][System.IO.FileSystemInfo]$appDir)    
    
    $unzipTempDir = Join-Path -Path $(Get-Location) -ChildPath "unzip_temp_dir"
    $unzipTemp = Join-Path -Path $unzipTempDir -ChildPath $appDir.Name    

    Extraer-ArchivoApp7zip -appPath $appDir.FullName -outputPath $unzipTemp -fileName "SymbolReference.json"

    $SymbolReferenceJson = Join-Path -Path $unzipTemp -ChildPath "SymbolReference.json"
    if(Test-Path -Path $SymbolReferenceJson){
        
        $result = Get-Content -Path $SymbolReferenceJson | ConvertFrom-Json

        Remove-Item -Path $unzipTempDir -Recurse

        return $result
    }
}