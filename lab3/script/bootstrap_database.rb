require 'fileutils'
require 'pg'

Dir.chdir(File.expand_path('..', __dir__))
data = File.expand_path('.local-postgres')
port = ENV.fetch('PGPORT', '5435')
FileUtils.mkdir_p(['log', 'tmp'])
unless File.exist?(File.join(data, 'PG_VERSION'))
  password_file = File.expand_path('tmp/postgres-password')
  File.write(password_file, "lab3_postgres\n")
  begin
    abort 'initdb failed' unless system('initdb', '-D', data, '-U', 'postgres', '-A', 'scram-sha-256', '--pwfile', password_file, '--encoding=UTF8', '--locale=C')
  ensure
    File.delete(password_file) if File.exist?(password_file)
  end
end
unless system('pg_ctl', '-D', data, 'status', out: File::NULL, err: File::NULL)
  abort 'pg_ctl failed' unless system('pg_ctl', '-D', data, '-l', File.expand_path('log/postgres.log'), '-o', "-p #{Integer(port)} -h 127.0.0.1", '-w', 'start')
end
PG.connect(host: '127.0.0.1', port: port, dbname: 'postgres', user: 'postgres', password: 'lab3_postgres') do |db|
  unless db.exec("SELECT 1 FROM pg_roles WHERE rolname = 'sinatra_admin'").ntuples.positive?
    db.exec("CREATE ROLE sinatra_admin WITH LOGIN PASSWORD 'password'")
  end
  %w[sinatra_seq_dev sinatra_seq_test sinatra_seq_prod lab3_graphql_development lab3_graphql_test lab3_graphql_production].each do |name|
    next if db.exec_params('SELECT 1 FROM pg_database WHERE datname = $1', [name]).ntuples.positive?
    db.exec("CREATE DATABASE #{db.quote_ident(name)} OWNER sinatra_admin")
  end
end
puts "Lab3 PostgreSQL ready on 127.0.0.1:#{port}"
