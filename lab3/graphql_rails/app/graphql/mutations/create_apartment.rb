module Mutations
  class CreateApartment < GraphQL::Schema::Mutation
    argument :resort_id, ID, required: true
    argument :room_type, String, required: true
    argument :description, String, required: false
    type Types::ApartmentType

    def resolve(resort_id:, room_type:, description: nil)
      Resort.find(resort_id).apartments.create!(room_type: room_type, description: description)
    end
  end
end
