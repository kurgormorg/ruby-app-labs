Push-Location $PSScriptRoot
try {
    bundle exec rackup -s puma -o 127.0.0.1 -p 4568 config.ru
    if ($LASTEXITCODE -ne 0) { throw 'Sinatra exited with an error' }
} finally {
    Pop-Location
}
