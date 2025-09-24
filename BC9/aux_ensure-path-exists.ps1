# Function to verify and create folders in a path
function Ensure-PathExists {
    param (
        [string]$path
    )

    try {
        # Split the path into different directories
        $directories = $path -split '\\'
        $currentPath = ""

        # Iterate over each directory and check if it exists
        foreach ($directory in $directories) {
            if ($directory -ne "") {
                # Rebuild the current path
                $currentPath = Join-Path $currentPath $directory

                # If the directory does not exist, create it
                if (-not (Test-Path $currentPath)) {
                    Write-Host "La carpeta '$currentPath' no existe. Creando..." -ForegroundColor Yellow
                    New-Item -Path $currentPath -ItemType Directory
                } else {
                    Write-Host "La carpeta '$currentPath' ya existe." -ForegroundColor Green
                }
            }
        }
    } catch {
        # Capture any errors that happen during the process
        Write-Host "Ocurrió un error: $_" -ForegroundColor Red
    }
}

# Checks the path selected
$pathToCheck = "C:\Temp\CDT\stdTableDataOnly\"

# Calls the function to ensure the path exists
Ensure-PathExists -path $pathToCheck