class Calendar
  include Entity
  include Enumerable

  Overlap = Class.new(StandardError)

  def initialize(account:, organization:, id: SecureRandom.uuid)
    @id = id
    @account = account
    @organization = organization
    @events = []
  end

  attr_reader :account, :organization

  delegate :location, to: :organization
  delegate :each, to: :@events

  def events
    @events.dup
  end

  def event_types
    (@event_types ||= [])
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
