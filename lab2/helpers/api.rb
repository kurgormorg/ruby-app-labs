helpers do
  def collection_to_api(records)
    records.map(&:to_api).to_json
  end

  def company_attributes
    attributes = if request.media_type == 'application/json'
      begin
        JSON.parse(request.body.read)
      rescue JSON::ParserError
        halt 400, { message: 'Invalid JSON', status: 400 }.to_json
      end
    else
      params
    end
    unless attributes.is_a?(Hash)
      halt 400, { message: 'JSON object expected', status: 400 }.to_json
    end
    attributes = attributes.select { |key, _| %w[name location].include?(key) }
    errors = attributes.reject { |_, value| value.is_a?(String) }
                       .transform_values { |_| ['must be a string'] }
    unless errors.empty?
      halt 422, { message: 'Validation Failed', status: 422, errors: errors }.to_json
    end
    attributes
  end

  def find_document(model, id)
    record = model[id.to_i] if id.match?(/\A[0-9]+\z/) && id.to_i <= 2_147_483_647
    halt 404, { message: 'Document Not Found', status: 404, params_id: id }.to_json unless record
    record
  end
end

before do
  content_type :json unless request.path_info == '/'
end

error Sequel::ValidationFailed do
  status 422
  { message: 'Validation Failed', status: 422, errors: env['sinatra.error'].model.errors }.to_json
end

not_found do
  if response.body.empty?
    { message: 'Endpoint Not Found', status: 404 }.to_json
  else
    response.body
  end
end
