require 'bundler/setup'
require_relative '../config/database'

dataset = DB[:companies]
dataset2 = dataset.select(:id, :name).order(:name).where { id < 3 }
puts dataset.sql
puts dataset2.sql
p dataset2.all
p companies: dataset.count, jobs: DB[:jobs].count, geeks: DB[:geeks].count, applies: DB[:applies].count
raise 'Unexpected dataset' unless dataset2.all.map { |row| row[:id] } == [1, 2]
raise 'Wrong schema version' unless DB[:schema_info].get(:version) == 4
raise 'Seeds missing' unless DB[:schema_seeds].count == 5
require_relative '../api_sinatra_postgres'
Sinatra::Application.set :run, false
raise 'Company association' unless Company[1].jobs.map(&:id) == [1, 4]
raise 'Job association' unless Job[1].company.id == 1
raise 'Apply association' unless Apply[1].geek.id == 1
puts 'Dataset, migrations, seeds and associations: OK'
