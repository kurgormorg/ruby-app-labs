Sequel.seed(:development, :test) do
  def run
    DB.run('TRUNCATE TABLE applies, jobs, geeks, companies RESTART IDENTITY')
  end
end
