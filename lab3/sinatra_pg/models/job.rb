class Job < Sequel::Model
  many_to_one :company
  one_to_many :applies

  def to_api
    values.reject { |key, _| [:created_at, :updated_at].include?(key) }
  end
end
