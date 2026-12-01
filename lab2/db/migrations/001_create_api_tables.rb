Sequel.migration do
  change do
    create_table(:companies) do
      primary_key :id
      String :name, null: false
      String :location, null: false
      DateTime :created_at
      DateTime :updated_at
    end

    create_table(:geeks) do
      primary_key :id
      String :name, null: false
      String :stack, null: false
      String :resume, text: true
      DateTime :created_at
      DateTime :updated_at
    end

    create_table(:jobs) do
      primary_key :id
      String :name, null: false
      foreign_key :company_id, :companies, null: false, index: true
      String :place, null: false
      DateTime :created_at
      DateTime :updated_at
    end

    create_table(:applies) do
      primary_key :id
      TrueClass :read, null: false, default: false
      TrueClass :invited, null: false, default: false
      foreign_key :job_id, :jobs, null: false, index: true
      foreign_key :geek_id, :geeks, null: false, index: true
      DateTime :created_at
      DateTime :updated_at
    end
  end
end
