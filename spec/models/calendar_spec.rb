require "rails_helper"

RSpec.describe Calendar do
  let(:ten_o_clock) { Time.utc(2026, 12, 14, 10, 0) }

  it "keeps the same account and organization" do
    calendar = build_calendar

    expect(calendar.account).to equal(calendar.account)
    expect(calendar.organization).to equal(calendar.organization)
  end

  it "takes its location from the organization" do
    organization = build_organization(location: "Room 4")
    calendar = build_calendar(organization: organization)

    expect(calendar.location).to eq("Room 4")
  end

  it "is a collection of events and nothing more" do
    calendar = build_calendar
    event = build_event(starts_at: ten_o_clock)
    calendar.add(event)

    expect(calendar.to_a).to eq([event])
    expect(calendar).not_to respond_to(:clear)
    expect(calendar).not_to respond_to(:<<)
  end

  it "finds its events and event types by id" do
    event = build_event(starts_at: ten_o_clock)
    event_type = EventType.new(name: "Call")
    calendar = Calendar.new(
      account: build_account,
      organization: build_organization,
      event_types: [event_type],
      events: [event]
    )

    expect(calendar.event(event.id)).to eq(event)
    expect(calendar.event(SecureRandom.uuid)).to be_nil
    expect(calendar.event_type(event_type.id)).to eq(event_type)
    expect(calendar.event_type(SecureRandom.uuid)).to be_nil
  end

  describe "#add" do
    it "adds events to calendar" do
      calendar = build_calendar
      event = build_event(starts_at: ten_o_clock)

      calendar.add(event)

      expect(calendar.events.last).to eq(event)
    end

    it "refuses an event that overlaps another one" do
      calendar = build_calendar
      calendar.add(build_event(starts_at: ten_o_clock, duration: 30))
      overlapping = build_event(starts_at: ten_o_clock + 15.minutes, duration: 30)

      expect { calendar.add(overlapping) }.to raise_error(Calendar::Overlap)
      expect(calendar.count).to eq(1)
    end
  end

  describe "#events" do
    it "does not let callers change the calendar" do
      calendar = build_calendar

      calendar.events << build_event(starts_at: ten_o_clock)

      expect(calendar.events).to be_empty
    end
  end

  describe "#available?" do
    it "is available when nothing is scheduled" do
      calendar = build_calendar

      result = calendar.available?(When(ten_o_clock).lasting(30))

      expect(result).to eq(true)
    end

    it "is not available during another event" do
      calendar = build_calendar
      calendar.add(build_event(starts_at: ten_o_clock, duration: 30))

      result = calendar.available?(When(ten_o_clock + 29.minutes).lasting(30))

      expect(result).to eq(false)
    end

    it "is available right after another event ends" do
      calendar = build_calendar
      calendar.add(build_event(starts_at: ten_o_clock, duration: 30))

      result = calendar.available?(When(ten_o_clock + 30.minutes).lasting(30))

      expect(result).to eq(true)
    end
  end

  describe "#includes_type?" do
    it "includes the event types it offers" do
      calendar = build_calendar
      event_type = double("event_type")
      calendar.event_types << event_type

      result = calendar.includes_type?([event_type])

      expect(result).to eq(true)
    end

    it "does not include other event types" do
      calendar = build_calendar
      event_type = double("event_type")

      result = calendar.includes_type?([event_type])

      expect(result).to eq(false)
    end
  end
end
