module Types
  class QueryType < BaseObject
    field :test_field, String, null: false
    field :all_resorts, [ResortType], null: false do
      argument :size, Integer, required: false, default_value: 15
    end
    field :resort, ResortType, null: true do
      argument :id, ID, required: true
    end
    field :all_apartments, [ApartmentType], null: false do
      argument :size, Integer, required: false, default_value: 15
    end
    field :apartment, ApartmentType, null: true do
      argument :id, ID, required: true
    end

    def test_field
      'Hello World!'
    end

    def all_resorts(size:)
      ordered(Resort.includes(:apartments), size)
    end

    def resort(id:)
      Resort.includes(:apartments).find(id)
    end

    def all_apartments(size:)
      ordered(Apartment.all, size)
    end

    def apartment(id:)
      Apartment.find(id)
    end

    private

    def ordered(scope, size)
      raise GraphQL::ExecutionError, 'size must be non-negative' if size.negative?
      scope.order(:id).limit(size)
    end
  end
end
