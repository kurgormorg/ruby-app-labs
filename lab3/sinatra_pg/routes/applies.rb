namespace '/api/v1' do
  get '/applies' do
    collection_to_api(Apply.order(:id).all)
  end
end
