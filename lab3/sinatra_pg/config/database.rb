require 'dotenv/load'
require 'sequel'
require 'yaml'
require 'erb'

environment = ENV.fetch('RACK_ENV', 'development')
path = File.join(__dir__, 'database.yml')
settings = YAML.safe_load(ERB.new(File.read(path)).result, aliases: true).fetch(environment)
DB = Sequel.connect(ENV.fetch('DATABASE_URL') { settings.transform_keys(&:to_sym) })
