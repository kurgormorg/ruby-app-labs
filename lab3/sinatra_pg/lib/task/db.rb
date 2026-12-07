require 'rake'
require 'dotenv/tasks'

namespace :db do
  task environment: :dotenv do
    require_relative '../../config/database'
    Sequel.extension :migration
  end

  desc 'Show the schema version'
  task version: :environment do
    version = DB.table_exists?(:schema_info) ? DB[:schema_info].get(:version) : 0
    puts "Schema Version: #{version}"
  end

  desc 'Migrate to the latest or a specified version'
  task :migrate, [:version] => :environment do |_, args|
    options = args[:version] ? { target: Integer(args[:version]) } : {}
    Sequel::Migrator.run(DB, File.expand_path('../../db/migrations', __dir__), **options)
    puts 'Migrations applied'
  end

  desc 'Rollback to target (default: 0)'
  task :rollback, [:target] => :environment do |_, args|
    Sequel::Migrator.run(DB, File.expand_path('../../db/migrations', __dir__), target: Integer(args[:target] || 0))
    Rake::Task['db:version'].invoke
  end

  desc 'Drop and recreate the application tables'
  task reset: :environment do
    path = File.expand_path('../../db/migrations', __dir__)
    Sequel::Migrator.run(DB, path, target: 0)
    Sequel::Migrator.run(DB, path)
    Rake::Task['db:version'].invoke
  end

  desc 'Reset development/test data using timestamped Sequel seeds'
  task seed: :migrate do
    environment = ENV.fetch('RACK_ENV', 'development')
    abort 'Seeds are only for development and test' unless %w[development test].include?(environment)
    Sequel.extension :seed
    Sequel::Seed.setup(environment)
    DB.transaction do
      DB[:schema_seeds].delete if DB.table_exists?(:schema_seeds)
      Sequel::Seeder.apply(DB, File.expand_path('../../seeds', __dir__))
    end
    puts 'Seeds applied'
  end
end
