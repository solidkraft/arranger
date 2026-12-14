require "rails_helper"

RSpec.describe CalendarRepository do
  let(:repository) { CalendarRepository.new }
  let(:ten_o_clock) { Time.utc(2026, 12, 14, 10, 0) }

  def scheduled_event(starts_at:, duration: 30, id: SecureRandom.uuid)
    Event.new(
      id: id,
      who: Who(host: "Host", invitees: [Invitee.new(name: "Invitee", email: "email@email.com")]),
      what: [What("Type", duration: duration, cost: 40)],
      starts_at: When(starts_at),
      location: Where("Room 4")
    )
  end

  describe "#find" do
    it "returns nothing for an unknown or malformed id" do
      expect(repository.find(SecureRandom.uuid)).to be_nil
      expect(repository.find("not-an-id")).to be_nil
    end

    it "builds the calendar with its account, organization and event types" do
      record = create_calendar_record(location: "Room 4")
      type = create_event_type_record(record, name: "Type", duration: 30, cost: 40)

      calendar = repository.find(record.id)

      expect(calendar).to be_a(Calendar)
      expect(calendar.id).to eq(record.id)
      expect(calendar.account).to eq(Account.new(id: record.account_id, name: "", email: ""))
      expect(calendar.account.email).to eq(record.account.email)
      expect(calendar.location).to eq("Room 4")
      expect(calendar.event_types.map(&:id)).to eq([type.id])
      expect(calendar.event_type(type.id).duration).to eq(30)
      expect(calendar.event_type(type.id).cost).to eq(40)
    end
  end

  describe "#add_event" do
    it "stores the event so the next load of the calendar has it" do
      record = create_calendar_record
      calendar = repository.find(record.id)
      event = scheduled_event(starts_at: ten_o_clock)

      repository.add_event(calendar, event)
      stored = repository.find(record.id).event(event.id)

      expect(stored).to eq(event)
      expect(stored.when).to eq(When(ten_o_clock))
      expect(stored.where).to eq(Where("Room 4"))
      expect(stored.what).to eq([What("Type", duration: 30, cost: 40)])
      expect(stored.invitees).to eq([Invitee.new(name: "Invitee", email: "email@email.com")])
      expect(stored.host).to eq(calendar.account)
      expect(stored.period).to eq(ten_o_clock...(ten_o_clock + 30.minutes))
    end

    it "makes the reloaded calendar unavailable at that time" do
      record = create_calendar_record
      repository.add_event(repository.find(record.id), scheduled_event(starts_at: ten_o_clock))

      calendar = repository.find(record.id)

      expect(calendar.available?(When(ten_o_clock + 10.minutes).lasting(30))).to eq(false)
      expect(calendar.available?(When(ten_o_clock + 30.minutes).lasting(30))).to eq(true)
    end

    it "refuses an overlapping event even when the calendar in memory is stale" do
      record = create_calendar_record
      stale = repository.find(record.id)
      repository.add_event(stale, scheduled_event(starts_at: ten_o_clock))

      expect {
        repository.add_event(stale, scheduled_event(starts_at: ten_o_clock + 10.minutes))
      }.to raise_error(Calendar::Overlap)
      expect(EventRecord.where(calendar_id: record.id).count).to eq(1)
    end

    it "lets two calendars use the same time" do
      first = repository.find(create_calendar_record.id)
      second = repository.find(create_calendar_record.id)

      repository.add_event(first, scheduled_event(starts_at: ten_o_clock))
      repository.add_event(second, scheduled_event(starts_at: ten_o_clock))

      expect(EventRecord.count).to eq(2)
    end
  end
end
