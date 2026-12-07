class Apartment < ApplicationRecord
  belongs_to :resort
  validates :room_type, presence: true
end
