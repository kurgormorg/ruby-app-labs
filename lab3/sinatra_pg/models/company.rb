class Company < Sequel::Model
  one_to_many :jobs

  def to_api
    values.reject { |key, _| [:created_at, :updated_at].include?(key) }
  end
end
