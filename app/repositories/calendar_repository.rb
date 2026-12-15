# Loads calendars from the database as domain objects and stores what
# happens to them. The domain never sees a record.
class CalendarRepository
  include Conversions

  def find(id)
    record = CalendarRecord
      .includes(:account, :organization, :event_types, :events)
      .find_by(id: id)

    record && calendar_from(record)
  end

  # Stores an event the calendar has already accepted. The database has the
  # last word on overlaps, so a request that lost a race raises
  # Calendar::Overlap here.
  def add_event(calendar, event)
    EventRecord.create!(
      id: event.id,
      calendar_id: calendar.id,
      starts_at: event.period.begin,
      ends_at: event.period.end,
      location: event.where.to_s,
      what: event.what.map(&:to_h),
      invitees: event.invitees.map(&:to_h)
    )

    event
  rescue ActiveRecord::StatementInvalid => error
    raise unless error.cause.is_a?(PG::ExclusionViolation)

    raise Calendar::Overlap, "#{event.when} is already taken"
  end

  private

  def calendar_from(record)
    account = Account.new(
      id: record.account.id,
      name: record.account.name,
      email: record.account.email
    )
    organization = Organization.new(
      id: record.organization.id,
      name: record.organization.name,
      bio: record.organization.bio,
      location: record.organization.location
    )

    Calendar.new(
      id: record.id,
      account: account,
      organization: organization,
      event_types: record.event_types.map { |type| event_type_from(type) },
      events: record.events.map { |event| event_from(event, host: account) }
    )
  end

  def event_type_from(record)
    EventType.new(
      id: record.id,
      name: record.name,
      duration: record.duration,
      cost: record.cost
    )
  end

  def event_from(record, host:)
    invitees = record.invitees.map do |invitee|
      Invitee.new(name: invitee["name"], email: invitee["email"])
    end
    what = record.what.map do |item|
      What(item["circumstance"], duration: item["duration"], cost: item["cost"])
    end

    Event.new(
      id: record.id,
      who: Who(host: host, invitees: invitees),
      what: what,
      starts_at: When(record.starts_at),
      location: Where(record.location)
    )
  end
end
