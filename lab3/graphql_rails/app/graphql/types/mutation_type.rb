module Types
  class MutationType < BaseObject
    field :create_resort, mutation: Mutations::CreateResort
    field :create_apartment, mutation: Mutations::CreateApartment
  end
end
