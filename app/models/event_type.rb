# Something a calendar offers to be booked. +duration+ is in minutes.
class EventType
  include Entity

  def initialize(name:, duration: 0, cost: 0, id: SecureRandom.uuid)
    @id = id
    @name = name
    @duration = duration
    @cost = cost
  end

  attr_reader :name, :duration, :cost
end
