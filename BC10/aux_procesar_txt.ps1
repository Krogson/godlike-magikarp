function Procesar-txt{
    param(
        [Parameter(Mandatory=$true)][string] $Path
    )
    write-host "Procesar txt"
    # Read the content of the txt file
    write-host $Path
    $modified = 0
    $accion = "eliminado"
    $content = Get-Content -Path $Path

    # Define a list of patterns of start and end
    $patterns = @(
        @{ start = "CalcFormula="; end = ";"; block = ""; type = "N" }
        @{ start = "CalcFormula="; end = "\)\)\)"; block = ""; type = "N" }
        @{ start = "ValidateTableRelation="; end = ";"; block = ""; type = "N" }
        @{ start = "                                                   TableRelation="; end = ";"; block = ""; type = "N" }
        @{ start = ";TableRelation="; end = ";"; block = ";"; type = "N" }
        #@{ start = ";TableRelation="; end = "\)\)"; block = ""; type = "N" }
        @{ start = ";TableRelation="; end = "\""ID vehiculo\"""; block = ""; type = "N" }
        @{ start = "TestTableRelation="; end = ";"; block = ""; type = "N" }
        @{ start = "{ false;                                       "; end = "}"; block = ""; type = "N" }
        @{ start = "InitValue="; end = ";"; block = ""; type = "N" }
        @{ start = ",Field"; end = "                       "; block = ""; type = "N" } 
    )

    
    # Initialize a counter for the pattern numbers
    $index = 0

    # Go through each pattern and check if the block exists
    foreach ($pattern in $patterns) {  
        $index++  # Increase the counter
        $blockPattern = "$($pattern.start)[\s\S]*?$($pattern.end)"
        $replacePattern = $($pattern.block)
        while ($content -match $blockPattern) {
            $modified = 1
                if ($pattern.type -eq "R") { 
                    $blockPattern = $pattern.start
                    $replacePattern = $pattern.block -replace '@@1', $matches[1]
                    $accion = "modificado"
                }
            # Modify the file by removing the block found
            $content = $content -replace $blockPattern, $replacePattern
            Write-Host "Bloque $index encontrado y $accion." -ForegroundColor Green
        }
    }

    if ($modified -eq 1) {
        # Save the modified content to the file
        Set-Content -Path $Path -Value $content
    }
}