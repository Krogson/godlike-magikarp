function Procesar-txt{
    param(
        [string]$Path
    )
    write-host "Procesar txt"
    # Read the content of the txt file
    write-host $Path
    $modified = 0
    $content = Get-Content -Path $Path

    # Define a list of patterns of start and end
    $patterns = @(
        @{ start = "CalcFormula="; end = ";"; block = "" },
        @{ start = "CalcFormula="; end = "\)\)\)"; block = "" },
        @{ start = "ValidateTableRelation="; end = ";"; block = "" }
        @{ start = "                                                   TableRelation="; end = ";"; block = "" },
        @{ start = ";TableRelation="; end = ";"; block = ";" },
        @{ start = ";TableRelation="; end = "\)\)"; block = "" }
        @{ start = ";TableRelation="; end = "\""ID vehiculo\"""; block = "" },
        @{ start = "TestTableRelation="; end = ";"; block = "" },
        @{ start = "{ false;                                       "; end = "}"; block = "" }
        @{ start = "InitValue="; end = ";"; block = "" }
        @{ start = ",Field"; end = "                       "; block = "" }
    )

    
    # Init a counter for the pattern numbers
    $index = 0

    # Go through each pattern and verify if the block exists.
    foreach ($pattern in $patterns) {  
        $index++  # Increase the counter
        $blockPattern = "$($pattern.start)[\s\S]*?$($pattern.end)"
        Write-Host $blockPattern
        if ($content -match $blockPattern) {
            $modified = 1
            # Modify the file by removing the block found
            $content = $content -replace $blockPattern, $($pattern.block)
            Write-Host "Bloque $index encontrado y eliminado."
        }
    }


    if ($modified -eq 1) {
        # Save the modified content to the file
        Set-Content -Path $Path -Value $content
    }
}