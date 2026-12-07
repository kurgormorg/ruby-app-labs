class Apply < Sequel::Model(:applies)
  many_to_one :job
  many_to_one :geek

  def to_api
    values.reject { |key, _| [:created_at, :updated_at].include?(key) }
  end
end
