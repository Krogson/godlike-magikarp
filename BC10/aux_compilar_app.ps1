function Compilar-ExtensionAL{
    param(        
        [String]$alcPath,
        [Parameter(Mandatory=$true)][String]$appPath
    )
    write-host "Comienza compilación"
    if ($alcPath -eq ""){

        $alcPath = (gci -Path "$env:USERPROFILE\.vscode\extensions\" -Filter "ms-dynamics-smb.al*").FullName
        $alcPath = Join-Path -Path $alcPath -ChildPath "bin\win32\alc.exe" 
    }    

    if(Test-Path -Path $appPath){
        $appSymbolsPath = Join-Path -Path $appPath -ChildPath ".alpackages"
        $appAssemblyProbingPath = Join-Path -Path $appPath -ChildPath ".netpackages"

        $appManifest = Get-Content -Path $(Join-Path -path $appPath -ChildPath "app.json") | ConvertFrom-Json

        $appFile = "$($appManifest.publisher)_$($appManifest.name)_$($appManifest.version).app"
        $appFile = Join-Path -Path $appPath -ChildPath $appFile        

        #The AssemblyProbingPath is required for OnPremise extensions that use .net.
        if (Test-Path -Path $appAssemblyProbingPath) {
            $appAssemblyProbingPath = '"' + $appAssemblyProbingPath + '"' + ",C:\Windows\assembly"
        } else {
            $appAssemblyProbingPath = '"C:\Windows\assembly"'
        }        

        #The command is prepared by enclosing the path in quotation marks to avoid problems with spaces.
        $appPath = '"' + $appPath + '"'
        $appSymbolsPath = '"' + $appSymbolsPath + '"'
        $appFile = '"' + $appFile + '"'        
        $alcCommandParameters = "/project:$($appPath) /packagecachepath:$($appSymbolsPath) /out:$($appFile) /assemblyprobingpaths:$($appAssemblyProbingPath)"

        Write-Debug "Usando ALC en la ruta: `n$($alcPath)"
        Write-Debug "Ejecutando con los parametros: `n$($alcCommandParameters)"        

        $result = cmd.exe /c "$($alcPath) $($alcCommandParameters)"

        return $result.Get($result.Length-2) -match "ended" #True if compiled successfully
    } else {
        Write-Error "No existe la ruta $appPath"
    }
}