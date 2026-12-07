class GraphqlController < ApplicationController
  def execute
    variables = params[:variables]
    variables = variables.present? ? JSON.parse(variables) : {} if variables.is_a?(String)
    variables = variables.to_unsafe_h if variables.is_a?(ActionController::Parameters)
    variables ||= {}
    unless variables.is_a?(Hash)
      return render json: { errors: [{ message: 'variables must be a JSON object' }] }, status: :bad_request
    end
    result = GraphqlRailsSchema.execute(params[:query], variables: variables, operation_name: params[:operationName])
    render json: result
  rescue JSON::ParserError
    render json: { errors: [{ message: 'Invalid variables JSON' }] }, status: :bad_request
  end
end
