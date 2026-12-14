class Account
  include Entity

  def initialize(name:, email:, id: SecureRandom.uuid)
    @id = id
    @name = name
    @email = email
  end

  attr_reader :name, :email

  def calendars
    (@calendars ||= [])
  end
end
