class Organization
  include Entity

  def initialize(name:, bio:, location:, id: SecureRandom.uuid)
    @id = id
    @name = name
    @bio = bio
    @location = location
  end

  attr_reader :name, :bio, :location

  def accounts
    (@accounts ||= [])
  end
end
