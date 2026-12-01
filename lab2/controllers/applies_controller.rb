namespace '/api/v1' do
  get '/applies_read' do
    collection_to_api(Apply.read.order(:id))
  end

  get '/applies_unread' do
    collection_to_api(Apply.unread.order(:id))
  end
end
