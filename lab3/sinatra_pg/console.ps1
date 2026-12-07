Push-Location $PSScriptRoot
try {
    ruby -E UTF-8:UTF-8 -e "require 'bundler/setup'; require File.join(Dir.pwd, 'config/database'); require 'irb'; IRB.start"
} finally {
    Pop-Location
}
