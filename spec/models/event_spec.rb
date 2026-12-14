require "rails_helper"

RSpec.describe Event do
  context "initialization" do
    context "when only the id is provided" do
      it "defaults to blank as value" do
        event = Event.new(id: nil)

        expect(event.where.to_s).to eq("")
        expect(event.when.to_s).to eq("")
        expect(event.what).to eq([])
        expect(event.invitees).to eq([])
        expect(event.host).to be_nil
        expect(event.where.class).to eq(Blank)
        expect(event.when.class).to eq(Blank)
        expect(event.who.class).to eq(Blank)
      end
    end
  end

  it "answers who, what, when and where with value objects" do
    who = Who(host: "Host", invitees: ["Invitee"])
    what = [What("Party", duration: 90)]
    starts_at = When("2026-12-14T10:00:00Z")
    location = Where("Somewhere")

    event = Event.new(
      id: SecureRandom.uuid,
      who: who,
      what: what,
      starts_at: starts_at,
      location: location
    )

    expect(event.who).to eq(who)
    expect(event.what).to eq(what)
    expect(event.when).to eq(starts_at)
    expect(event.where).to eq(location)
    expect(event.host).to eq("Host")
    expect(event.invitees).to eq(["Invitee"])
    expect(event.event_types).to eq(what)
    expect(event.starts_at).to eq(starts_at)
    expect(event.location).to eq(location)
  end

  describe "#period" do
    it "spans the duration of everything the event is about" do
      event = Event.new(
        id: SecureRandom.uuid,
        what: [What("Talk", duration: 45), What("Questions", duration: 15)],
        starts_at: When("2026-12-14T10:00:00Z")
      )

      expect(event.duration).to eq(60)
      expect(event.period).to eq(
        Time.utc(2026, 12, 14, 10, 0)...Time.utc(2026, 12, 14, 11, 0)
      )
    end
  end

  describe "#schedule" do
    it "schedules event" do
      event = Event.new(id: SecureRandom.uuid)

      result = event.schedule

      expect(result).to eq(:event_created)
    end
  end
end
