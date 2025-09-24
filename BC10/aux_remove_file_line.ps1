function Remove-FileLine{
    param(
        [Parameter(Mandatory=$true)][string]$PathOrigen,
        [Parameter(Mandatory=$true)][string]$PathDestino,
        [Parameter(Mandatory=$true)][string]$lineContentRegex
    )

    $content = Get-Content -Path $PathOrigen | Where-Object { $_ -notmatch $lineContentRegex }
    $content | Set-Content -Path $PathDestino
}

function Remove-FileLines{
    param(
        [Parameter(Mandatory=$true)][string]$PathOrigen,
        [Parameter(Mandatory=$true)][string]$PathDestino,
        [Parameter(Mandatory=$true)][System.Array]$lineContentRegexes
    )

    $content = Get-Content -Path $PathOrigen

    $lineContentRegexes | % {
        $lineContentRegex = $_
            
        $content = $content | Where-Object { $_ -notmatch $lineContentRegex }
    }

    $content | Set-Content -Path $PathDestino
}