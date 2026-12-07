require 'test_helper'

class GraphqlTest < ActionDispatch::IntegrationTest
  setup do
    @resort = Resort.create!(name: 'Bahia Blanca Resorts', email: 'book@gmail.com')
    @room = @resort.apartments.create!(room_type: 'Superior Room')
    @resort.apartments.create!(room_type: 'Deluxe 2 bedrooms')
  end

  test 'REST index and show remain available' do
    get '/resorts'
    assert_response :ok
    assert_equal [@resort.id], response.parsed_body.map { |row| row['id'] }
    get "/apartments/#{@room.id}"
    assert_response :ok
    assert_equal 'Superior Room', response.parsed_body['room_type']
    get '/resorts/0'
    assert_response :not_found
  end

  test 'GET test query and field selection' do
    get '/graphql', params: { query: '{ testField }' }
    assert_response :ok
    assert_equal({ 'data' => { 'testField' => 'Hello World!' } }, response.parsed_body)
    post_query('{ allResorts { name } }')
    assert_equal [{ 'name' => @resort.name }], response.parsed_body.dig('data', 'allResorts')
  end

  test 'nested associations, aliases, arguments and variables' do
    post_query('query($id: ID!) { hotel: resort(id: $id) { name rooms: apartments(size: 1) { id roomType resortId } } }', { id: @resort.id })
    hotel = response.parsed_body.dig('data', 'hotel')
    assert_equal @resort.name, hotel['name']
    assert_equal [{ 'id' => @room.id.to_s, 'roomType' => 'Superior Room', 'resortId' => @resort.id.to_s }], hotel['rooms']
    get '/graphql', params: { query: '{ allApartments(size: 1) { id } }', variables: '{}' }
    assert_response :ok
    assert_equal [{ 'id' => @room.id.to_s }], response.parsed_body.dig('data', 'allApartments')
    post_query("{ apartment(id: #{@room.id}) { roomType } }")
    assert_equal 'Superior Room', response.parsed_body.dig('data', 'apartment', 'roomType')
  end

  test 'create resort then apartment as in the handout' do
    assert_difference('Resort.count', 1) do
      post_query('mutation { createResort(name: "Hannila", email: "anna@mail.ru") { id name description apartments { id } } }')
    end
    resort = response.parsed_body.dig('data', 'createResort')
    assert_equal 'Hannila', resort['name']
    assert_nil resort['description']
    assert_equal [], resort['apartments']
    assert_difference('Apartment.count', 1) do
      post_query('mutation($id: ID!) { createApartment(resortId: $id, roomType: "Single Room", description: "A very alone") { id resortId roomType } }', { id: resort['id'] })
    end
    assert_equal resort['id'], response.parsed_body.dig('data', 'createApartment', 'resortId')
    post_query("{ resort(id: #{resort['id']}) { apartments { roomType } } }")
    assert_equal [{ 'roomType' => 'Single Room' }], response.parsed_body.dig('data', 'resort', 'apartments')
  end

  test 'GraphQL errors are structured and invalid writes do not persist' do
    post_query('{ resort(id: 0) { id } }')
    assert_equal 'Not found', response.parsed_body['errors'].first['message']
    assert_no_difference('Resort.count') do
      post_query('mutation { createResort(name: "", email: "mail@example.com") { id } }')
    end
    assert response.parsed_body['errors'].any?
    assert_no_difference('Apartment.count') do
      post_query('mutation { createApartment(resortId: 0, roomType: "Single") { id } }')
    end
    assert_equal 'Not found', response.parsed_body['errors'].first['message']
    post_query('{ allResorts(size: -1) { id } }')
    assert response.parsed_body['errors'].any?
    post_query('{ allResorts { unknownField } }')
    assert response.parsed_body['errors'].any?
    post '/graphql', params: { query: '{ testField }', variables: '[1]' }, as: :json
    assert_response :bad_request
    post '/graphql', params: { query: '{ testField }', variables: '{' }, as: :json
    assert_response :bad_request
  end

  test 'nested lists preload apartments without one query per resort' do
    Resort.create!(name: 'Second resort', email: 'second@example.com').apartments.create!(room_type: 'Single')
    GraphqlRailsSchema.to_definition
    selects = []
    subscriber = ->(*args) do
      event = args.last
      selects << event[:sql] if event[:sql].match?(/\ASELECT/) && event[:name] != 'SCHEMA'
    end
    ActiveSupport::Notifications.subscribed(subscriber, 'sql.active_record') do
      post_query('{ allResorts { id apartments { id } } }')
    end
    assert_equal 2, selects.size, selects.inspect
  end

  private

  def post_query(query, variables = {})
    post '/graphql', params: { query: query, variables: variables }, as: :json
    assert_response :ok
    assert response.parsed_body.key?('data') || response.parsed_body.key?('errors')
  end
end
