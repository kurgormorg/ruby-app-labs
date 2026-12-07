require 'bundler/setup'
require 'sinatra'
require 'sinatra/namespace'
require 'multi_json'
require_relative 'config/database'

set :server, :puma

before { content_type :json }

helpers do
  def collection_to_api(collection)
    MultiJson.dump(collection.map(&:to_api))
  end
end

%w[models routes].each do |dir|
  Dir.glob(File.join(__dir__, dir, '*.rb')).sort.each { |file| require file }
end
