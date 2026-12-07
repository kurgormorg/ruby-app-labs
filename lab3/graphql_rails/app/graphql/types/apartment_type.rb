module Types
  class ApartmentType < BaseObject
    field :id, ID, null: false
    field :room_type, String, null: false
    field :description, String, null: true
    field :resort_id, ID, null: false
  end
end
