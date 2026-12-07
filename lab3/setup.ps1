$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
    ./start_database.ps1
    foreach ($project in @('sinatra_pg', 'graphql_rails')) {
        Push-Location $project
        try {
            bundle install --quiet
            if ($LASTEXITCODE -ne 0) { throw "Dependencies failed: $project" }
            foreach ($environment in @('development', 'test', 'production')) {
                if ($project -eq 'sinatra_pg') {
                    bundle exec rake db:migrate RACK_ENV=$environment
                    if ($LASTEXITCODE -ne 0) { throw 'Sequel migrations failed' }
                    if ($environment -ne 'production') {
                        bundle exec rake db:seed RACK_ENV=$environment
                        if ($LASTEXITCODE -ne 0) { throw 'Sequel seeds failed' }
                    }
                } else {
                    ./rails.ps1 db:migrate RAILS_ENV=$environment
                }
            }
            if ($project -eq 'graphql_rails') { ./rails.ps1 db:seed }
        } finally {
            Pop-Location
        }
    }
} finally {
    Pop-Location
}
