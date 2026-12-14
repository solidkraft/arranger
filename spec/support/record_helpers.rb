module RecordHelpers
  def create_calendar_record(location: "Location")
    organization = OrganizationRecord.create!(name: "Name", bio: "Bio", location: location)
    account = AccountRecord.create!(
      organization: organization,
      name: "Name",
      email: "#{SecureRandom.hex(4)}@email.com"
    )

    CalendarRecord.create!(account: account, organization: organization)
  end

  def create_event_type_record(calendar, name: "Type", duration: 30, cost: 40)
    EventTypeRecord.create!(calendar: calendar, name: name, duration: duration, cost: cost)
  end
end

RSpec.configure do |config|
  config.include RecordHelpers
end
