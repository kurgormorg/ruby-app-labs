namespace '/api/v1' do
  get '/companies' do
    companies = Company.by_name(params['name']).by_location(params['location']).order(:id)
    collection_to_api(companies)
  end

  get '/company/:id' do
    find_document(Company, params[:id]).values.to_json
  end

  get '/company_jobs' do
    collection_to_api(Company.company_jobs(params[:name]).order(:id))
  end

  post '/companies' do
    company = Company.create(company_attributes)
    status 201
    headers 'Location' => "/api/v1/company/#{company.id}"
    company.values.to_json
  end
end
