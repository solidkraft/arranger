# Takes a request to schedule an event through its steps. Each step is named
# after what has just happened and either moves on to the next one or ends
# the process with a Rejection. #submitted returns the Event or the Rejection.
class EventProcess
  include Conversions

  def initialize(event_id:, calendar:, event_types:, starts_at:, invitees:)
    @event_id = event_id
    @calendar = calendar
    @event_types = event_types
    @starts_at = starts_at
    @invitees = invitees
  end

  attr_reader :state, :calendar, :event_id, :event_types, :starts_at, :invitees

  def submitted
    return reject("Missing event id") if event_id.blank?

    @who = Who(host: calendar.account, invitees: invitees)
    @what = Array(event_types).map do |event_type|
      What(event_type.name, duration: event_type.duration, cost: event_type.cost)
    end
    @when = When(starts_at)
    @where = Where(calendar.location)

    exceptional = [@who, *@what, @when, @where].find(&:exceptional?)
    return reject(exceptional.reason) if exceptional
    return reject("Time is not available") unless calendar.available?(period)

    self.state = :available

    availability_confirmed
  end

  def availability_confirmed
    return unless state == :available

    unless calendar.includes_type?(event_types)
      return reject("Event type is not offered by this calendar")
    end

    self.state = :type_selected

    event_types_checked
  end

  def event_types_checked
    return unless state == :type_selected

    @event = Event.new(
      id: event_id,
      who: @who,
      what: @what,
      starts_at: @when,
      location: @where
    )

    self.state = :scheduled

    scheduled
  end

  def scheduled
    return unless state == :scheduled

    calendar.add(@event)

    self.state = :complete

    @event
  end

  private

  attr_writer :state

  def period
    @when.lasting(@what.sum(&:duration))
  end

  def reject(reason)
    self.state = :rejected

    Rejection.new(reason: reason)
  end
end
