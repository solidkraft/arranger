class Event
  include Entity

  def initialize(id:, who: nil, what: nil, starts_at: nil, location: nil)
    @id = id
    @who = who || Blank.new
    @what = what || []
    @when = starts_at || Blank.new
    @where = location || Blank.new
  end

  attr_reader :who, :what, :when, :where

  alias_method :event_types, :what
  alias_method :starts_at, :when
  alias_method :location, :where

  def host
    who.host if who.is_a?(Who)
  end

  def invitees
    who.is_a?(Who) ? who.invitees : []
  end

  # Total length in minutes, adding up everything the event is about.
  def duration
    what.sum(&:duration)
  end

  # The range of time the event takes up in a calendar.
  def period
    self.when.lasting(duration)
  end

  def schedule
    :event_created
  end
end
