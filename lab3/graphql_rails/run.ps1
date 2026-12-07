Push-Location $PSScriptRoot
try {
    ./rails.ps1 server -b 127.0.0.1 -p 3001
} finally {
    Pop-Location
}
