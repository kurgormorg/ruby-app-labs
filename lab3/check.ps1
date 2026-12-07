$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
    Push-Location sinatra_pg
    try {
        foreach ($task in @('db:rollback[2]', 'db:migrate[3]', 'db:reset', 'db:seed')) {
            bundle exec rake $task RACK_ENV=test
            if ($LASTEXITCODE -ne 0) { throw "Sequel check failed: $task" }
        }
        $previousRackEnv = $env:RACK_ENV
        try {
            $env:RACK_ENV = 'test'
            ruby -E UTF-8:UTF-8 -e "load File.join(Dir.pwd, 'script/dataset_checks.rb')"
            if ($LASTEXITCODE -ne 0) { throw 'Dataset checks failed' }
        } finally {
            $env:RACK_ENV = $previousRackEnv
        }
    } finally {
        Pop-Location
    }
    Push-Location graphql_rails
    try {
        ./rails.ps1 test
        ./rails.ps1 zeitwerk:check
    } finally {
        Pop-Location
    }
} finally {
    Pop-Location
}
