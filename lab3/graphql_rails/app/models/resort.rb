class Resort < ApplicationRecord
  has_many :apartments, dependent: :destroy
  validates :name, :email, presence: true
end
