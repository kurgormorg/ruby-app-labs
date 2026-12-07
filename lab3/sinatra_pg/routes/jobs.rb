namespace '/api/v1' do
  get '/jobs' do
    collection_to_api(Job.order(:id).all)
  end
end
