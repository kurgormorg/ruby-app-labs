Sequel.migration do
  change do
    create_table(:applies) do
      primary_key :id
      foreign_key :job_id, :jobs, null: false, index: true
      foreign_key :geek_id, :geeks, null: false, index: true
      TrueClass :read, null: false, default: false
      TrueClass :invited, null: false, default: false
      DateTime :created_at
      DateTime :updated_at
    end
  end
end
