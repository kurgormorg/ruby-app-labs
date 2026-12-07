class GraphqlRailsSchema < GraphQL::Schema
  query Types::QueryType
  mutation Types::MutationType

  rescue_from(ActiveRecord::RecordNotFound) do
    raise GraphQL::ExecutionError, 'Not found'
  end

  rescue_from(ActiveRecord::RecordInvalid) do |error|
    raise GraphQL::ExecutionError, error.record.errors.full_messages.join(', ')
  end
end
