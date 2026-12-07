Push-Location $PSScriptRoot
try {
    ruby -E UTF-8:UTF-8 -e "load File.join(Dir.pwd, 'script/bootstrap_database.rb')"
    if ($LASTEXITCODE -ne 0) { throw 'PostgreSQL start failed' }
} finally {
    Pop-Location
}
