ENV['RACK_ENV'] = 'test'
require 'bundler/setup'
require 'rack/mock'
require 'securerandom'
require_relative '../config/database'
require_relative '../db/seeds'
Sequel.extension :migration

checks = 0
assert = lambda do |condition, message|
  raise message unless condition
  checks += 1
end

# DDL and test data live in an isolated schema inside a rolled-back transaction.
# Neither migrations nor requests touch the application's existing tables.
DB.transaction(rollback: :always) do
  schema = "sinatra_check_#{Process.pid}_#{SecureRandom.hex(4)}"
  identifier = DB.literal(Sequel.identifier(schema))
  DB.run("CREATE SCHEMA #{identifier}")
  DB.run("SET LOCAL search_path TO #{identifier}")
  Sequel::Migrator.run(DB, File.expand_path('../db/migrations', __dir__))
  DemoSeeds.load(DB)

  require_relative '../api_sinatra_postgres'
  Sinatra::Application.set :run, false
  request = Rack::MockRequest.new(Sinatra::Application)
  fetch = lambda do |method, path, expected_status = 200, options = {}|
    response = request.request(method, path, { 'HTTP_HOST' => 'localhost' }.merge(options))
    assert.call(response.status == expected_status,
                "#{method} #{path}: expected #{expected_status}, got #{response.status}: #{response.body}")
    assert.call(response['content-type'].start_with?('application/json'), "#{path}: JSON content type expected")
    JSON.parse(response.body)
  end
  ids = ->(rows) { rows.map { |row| row.fetch('id') } }

  response = request.get('/', 'HTTP_HOST' => 'localhost')
  assert.call(response.status == 200 && response.body == "Hi! I am api_sinatra_postgres!\n\n", 'Root changed')
  companies = fetch.call('GET', '/api/v1/companies')
  assert.call(ids.call(companies) == [1, 2, 3, 4], 'Company fixtures differ')
  assert.call(companies.first == { 'id' => 1, 'name' => 'MoGo', 'location' => 'New York' }, 'Company serialization')
  {
    'name=Mo' => [1], 'name=mo' => [1], 'name=Q' => [],
    'location=lon' => [2, 4], 'name=Mo&location=Ne' => [1],
    'name=Mo;location=Ne' => [1], 'name=Mo;location=Si' => [],
    'name=Q&location=Ne' => [], 'name=' => [1, 2, 3, 4],
    'name=%25' => [], 'name=%27%20OR%201%3D1--' => []
  }.each do |query, expected|
    rows = fetch.call('GET', "/api/v1/companies?#{query}")
    assert.call(ids.call(rows) == expected, "Company filter: #{query}")
  end
  detail = fetch.call('GET', '/api/v1/company/2')
  assert.call(detail == { 'id' => 2, 'name' => 'Wirkkle', 'location' => 'London',
                         'created_at' => nil, 'updated_at' => nil }, 'Company details')
  %w[111 invalid 999999999999999999999999999999].each do |id|
    body = fetch.call('GET', "/api/v1/company/#{id}", 404)
    assert.call(body == { 'message' => 'Document Not Found', 'status' => 404, 'params_id' => id }, 'Company 404')
  end
  { '/api/v1/company_jobs?name=Mo' => [1, 4], '/api/v1/company_jobs?name=Q' => [],
    '/api/v1/company_jobs' => [] }.each do |path, expected|
    assert.call(ids.call(fetch.call('GET', path)) == expected, path)
  end

  read = fetch.call('GET', '/api/v1/applies_read')
  unread = fetch.call('GET', '/api/v1/applies_unread')
  assert.call(ids.call(read) == [1, 3, 6] && read.all? { |row| row['read'] == true }, 'Read applies')
  assert.call(ids.call(unread) == [2, 4, 5] && unread.all? { |row| row['read'] == false }, 'Unread applies')
  assert.call(unread.first == { 'id' => 2, 'read' => false, 'invited' => false, 'job_id' => 2, 'geek_id' => 3 },
              'Apply serialization')

  ['/api/v1', ''].each do |prefix|
    jobs = fetch.call('GET', "#{prefix}/jobs")
    assert.call(ids.call(jobs) == [1, 2, 3, 4, 5, 6, 7, 8, 11], 'Job fixtures')
    assert.call(jobs.first == { 'id' => 1, 'name' => 'Sinatra React', 'company_id' => 1, 'place' => 'Remote' },
                'Job serialization')
    { 'place=Remo' => [1, 3, 5, 8], 'name=react' => [1, 2, 3, 4],
      'name=React&place=Remote' => [1, 3], 'company=Mo' => [1, 4],
      'company=' => [1, 2, 3, 4, 5, 6, 7, 8, 11], 'place=Q' => [],
      'company=Spring' => [], 'name=%27C%2B%2B%27' => [11] }.each do |query, expected|
      assert.call(ids.call(fetch.call('GET', "#{prefix}/jobs?#{query}")) == expected, "Jobs filter: #{query}")
    end
    assert.call(ids.call(fetch.call('GET', "#{prefix}/jobs_company/MoGo")) == [1, 4], 'Company jobs')
    fetch.call('GET', "#{prefix}/jobs_company/Missing", 404)
    job = fetch.call('GET', "#{prefix}/job/11")
    assert.call(job['name'] == "'C++'" && job.key?('updated_at') && job['updated_at'].nil?, 'Job detail')
    body = fetch.call('GET', "#{prefix}/job/111", 404)
    assert.call(body == { 'message' => 'Document Not Found', 'status' => 404, 'params_id' => '111' }, 'Job 404')
    fetch.call('GET', "#{prefix}/job/invalid", 404)
  end

  created = fetch.call('POST', '/api/v1/companies?name=Dieter&location=Ubud', 201)
  assert.call(created['id'] > 4 && created['name'] == 'Dieter' && created['location'] == 'Ubud', 'POST query')
  assert.call(fetch.call('GET', "/api/v1/company/#{created['id']}") == created, 'Created company persists')
  json = fetch.call('POST', '/api/v1/companies', 201,
                    'CONTENT_TYPE' => 'application/json',
                    input: { name: 'JSON Company', location: 'Moscow', id: 999, created_at: 'forbidden' }.to_json)
  assert.call(json['id'] != 999 && json['created_at'].nil?, 'POST accepts only name and location')
  form = fetch.call('POST', '/api/v1/companies', 201,
                    'CONTENT_TYPE' => 'application/x-www-form-urlencoded', input: 'name=Form&location=Kazan')
  assert.call(form['name'] == 'Form' && form['location'] == 'Kazan', 'POST form')
  assert.call(fetch.call('GET', '/api/v1/jobs_company/Form') == [], 'Company with no jobs')
  fetch.call('POST', '/api/v1/companies', 400, 'CONTENT_TYPE' => 'application/json', input: '{')
  fetch.call('POST', '/api/v1/companies', 400, 'CONTENT_TYPE' => 'application/json', input: '[]')
  count = Company.count
  ['', 'name=Only', 'name=%20%20&location=Here', 'name[x]=bad&location=Here'].each do |input|
    fetch.call('POST', '/api/v1/companies', 422,
               'CONTENT_TYPE' => 'application/x-www-form-urlencoded', input: input)
  end
  fetch.call('POST', '/api/v1/companies', 422, 'CONTENT_TYPE' => 'application/json',
             input: { name: 123, location: 'Here' }.to_json)
  assert.call(Company.count == count, 'Invalid requests inserted records')
  special = fetch.call('POST', '/api/v1/companies', 201, 'CONTENT_TYPE' => 'application/json',
                       input: { name: 'Semi;Percent%Under_score', location: 'Here' }.to_json)
  ['name=Semi%3BPercent', 'name=Percent%25', 'name=Under_score'].each do |query|
    assert.call(ids.call(fetch.call('GET', "/api/v1/companies?#{query}")) == [special['id']], 'Literal filter')
  end
  fetch.call('GET', '/api/v1/missing', 404)

  count = Company.count
  DemoSeeds.load(DB)
  assert.call(Company.count == count && Job.count == 9 && Apply.count == 6, 'Seed is not idempotent')
end
puts "API: #{checks} checks OK (temporary schema rolled back)"
