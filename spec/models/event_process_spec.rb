require "rails_helper"

RSpec.describe EventProcess do
  let(:starts_at) { Time.utc(2026, 12, 14, 10, 0) }
  let(:event_type) { double("event_type", name: "Type", duration: 30, cost: 40) }
  let(:calendar) { build_calendar.tap { |c| c.event_types << event_type } }

  def process_for(**overrides)
    EventProcess.new(
      calendar: calendar,
      event_id: SecureRandom.uuid,
      event_types: [event_type],
      starts_at: starts_at,
      invitees: [{ name: "Invitee", email: "email@email.com" }],
      **overrides
    )
  end

  it "processes event" do
    event_id = SecureRandom.uuid
    process = process_for(event_id: event_id)

    result = process.submitted

    expect(process.state).to eq(:complete)
    expect(result).to be_an(Event)
    expect(result.id).to eq(event_id)
  end

  it "hands the event the value objects it built" do
    invitees = [{ name: "Invitee", email: "email@email.com" }]

    event = process_for(invitees: invitees).submitted

    expect(event.who).to eq(Who(host: calendar.account, invitees: invitees))
    expect(event.what).to eq([What("Type", duration: 30, cost: 40)])
    expect(event.when).to eq(When(starts_at))
    expect(event.where).to eq(Where(calendar.location))
  end

  it "adds the event to the calendar" do
    event = process_for.submitted

    expect(calendar.events).to eq([event])
  end

  it "accepts an ISO 8601 text as starting time" do
    event = process_for(starts_at: "2026-12-14T10:00:00Z").submitted

    expect(event.when).to eq(When(starts_at))
  end

  context "when the time is taken" do
    it "rejects with the reason and leaves the calendar alone" do
      first = process_for.submitted
      process = process_for(starts_at: starts_at + 10.minutes)

      result = process.submitted

      expect(process.state).to eq(:rejected)
      expect(result).to eq(Rejection.new(reason: "Time is not available"))
      expect(calendar.events).to eq([first])
    end
  end

  context "when the calendar does not offer the event type" do
    it "rejects with the reason" do
      other_type = double("event_type", name: "Other", duration: 30, cost: 0)
      process = process_for(event_types: [other_type])

      result = process.submitted

      expect(process.state).to eq(:rejected)
      expect(result.reason).to eq("Event type is not offered by this calendar")
      expect(calendar.events).to be_empty
    end
  end

  context "when a value cannot be converted" do
    it "rejects an unreadable starting time" do
      result = process_for(starts_at: "next tuesday").submitted

      expect(result).to eq(Rejection.new(reason: "Time is not ISO 8601"))
    end

    it "rejects missing invitees" do
      result = process_for(invitees: nil).submitted

      expect(result).to eq(Rejection.new(reason: "Missing host or invitees"))
    end

    it "rejects a missing event id" do
      result = process_for(event_id: nil).submitted

      expect(result).to eq(Rejection.new(reason: "Missing event id"))
    end
  end
end
