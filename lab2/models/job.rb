class Job < Sequel::Model
  many_to_one :company
  one_to_many :applies

  dataset_module do
    def name(value)
      where(Sequel.ilike(:name, "%#{escape_like(value)}%"))
    end

    def place(value)
      where(Sequel.ilike(:place, "%#{escape_like(value)}%"))
    end

    def company(value)
      where(company_id: Company.by_name(value).select(:id))
    end

    def company_jobs(company_id)
      where(company_id: company_id)
    end
  end

  def to_api
    values.slice(:id, :name, :company_id, :place)
  end
end
