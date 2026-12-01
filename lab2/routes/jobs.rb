# The jobs examples in Chapter 4 also use URLs without /api/v1.
['/api/v1', ''].each do |prefix|
  get "#{prefix}/jobs" do
    jobs = Job.dataset
    %w[place name company].each do |filter|
      jobs = jobs.public_send(filter, params[filter]) if params[filter]
    end
    collection_to_api(jobs.order(:id))
  end

  get "#{prefix}/jobs_company/:name" do
    company = Company.where(name: params[:name]).first
    unless company
      halt 404, { message: 'Company Document Not Found', status: 404, params_id: params[:name] }.to_json
    end
    collection_to_api(Job.company_jobs(company.id).order(:id))
  end

  get "#{prefix}/job/:id" do
    find_document(Job, params[:id]).values.to_json
  end
end
