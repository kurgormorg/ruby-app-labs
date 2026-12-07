namespace '/api/v1' do
  get '/geeks' do
    collection_to_api(Geek.order(:id).all)
  end
end
