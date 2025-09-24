function Eliminar-ObjetosNAV{
    param(        
        [Parameter(Mandatory=$true)][String]$finsqlPath,
        [Parameter(Mandatory=$true)][String]$servername,
        [Parameter(Mandatory=$true)][String]$database,
        [Parameter(Mandatory=$true)][String]$navservermanagementport
    )
    Log-DataUpgradeDebug -event "Comienza la eliminación"
    $alcCommandParameters = "`"$finsqlPath`" command=deleteobjects,servername=$servername,database=$database,filter=`"Type=Codeunit|Page|Report|XMLport|Query|MenuSuite;Id=1..2147483647`""
    $command = $alcCommandParameters

    # Execute the command with cmd.exe
    $result = cmd.exe /c $command
    if($LASTEXITCODE -eq 0)
    {
        return "La eliminación se completó correctamente"
    } 
    else 
    {
        return "La eliminación ha fallado"
    }
}