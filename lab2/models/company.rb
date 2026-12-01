class Company < Sequel::Model
  plugin :validation_helpers
  one_to_many :jobs

  def validate
    super
    validates_presence [:name, :location]
    validates_type String, [:name, :location]
  end

  def self.by_name(name)
    return dataset if name.nil?

    where(Sequel.ilike(:name, "%#{dataset.escape_like(name)}%"))
  end

  dataset_module do
    def by_location(location)
      return self if location.nil?

      where(Sequel.ilike(:location, "%#{escape_like(location)}%"))
    end
  end

  def self.company_jobs(name)
    company_id = by_name(name).order(:id).get(:id) unless name.nil? || name.empty?
    Job.company_jobs(company_id)
  end

  def to_api
    values.slice(:id, :name, :location)
  end
end
