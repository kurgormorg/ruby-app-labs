module Types
  class ResortType < BaseObject
    field :id, ID, null: false
    field :name, String, null: false
    field :email, String, null: false
    field :description, String, null: true
    field :apartments, [ApartmentType], null: false do
      argument :size, Integer, required: false, default_value: 15
    end

    def apartments(size:)
      raise GraphQL::ExecutionError, 'size must be non-negative' if size.negative?
      object.apartments.sort_by(&:id).first(size)
    end
  end
end
