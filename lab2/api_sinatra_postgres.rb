require 'bundler/setup'
require 'sequel'
require 'sequel/extensions/seed'
require 'pg'
require 'json'
require 'multi_json'
require 'sinatra'
require 'sinatra/namespace'
require_relative 'config/database'
require_relative 'lib/query_separators'

set :server, :puma
set :show_exceptions, false
use QuerySeparators

%w[helpers controllers models routes].each do |dir|
  Dir.glob(File.join(__dir__, dir, '*.rb')).sort.each { |file| require file }
end
