class Calendar
  include Entity
  include Enumerable

  Overlap = Class.new(StandardError)

  def initialize(account:, organization:, id: SecureRandom.uuid, event_types: [], events: [])
    @id = id
    @account = account
    @organization = organization
    @event_types = event_types.to_a
    @events = events.to_a
  end

  attr_reader :account, :organization, :event_types

  delegate :location, to: :organization
  delegate :each, to: :@events

  def events
    @events.dup
  end

  def event(id)
    find { |event| event.id == id }
  end

  def event_type(id)
    event_types.find { |event_type| event_type.id == id }
  end

  def add(event)
    fail Overlap, "#{event.when} is already taken" unless available?(event.period)

    @events << event
    self
  end

  # +period+ is a range of times. A period with no length never collides.
  def available?(period)
    none? { |event| event.period.overlap?(period) }
  end

  def includes_type?(types)
    Array(types).all? { |type| event_types.include?(type) }
  end
end
