namespace '/api/v1' do
  get '/companies' do
    collection_to_api(Company.order(:id).all)
  end
end
