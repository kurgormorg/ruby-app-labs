class Apply < Sequel::Model(:applies)
  many_to_one :job
  many_to_one :geek

  def self.read
    where(read: true)
  end

  def self.unread
    where(read: false)
  end

  def to_api
    values.slice(:id, :read, :invited, :job_id, :geek_id)
  end
end
