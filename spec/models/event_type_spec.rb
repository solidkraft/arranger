require "rails_helper"

RSpec.describe EventType do
  it "has a name, a duration in minutes and a cost" do
    event_type = EventType.new(name: "Consultation", duration: 60, cost: 40)

    expect(event_type.name).to eq("Consultation")
    expect(event_type.duration).to eq(60)
    expect(event_type.cost).to eq(40)
  end

  it "is the same event type when the id matches" do
    id = SecureRandom.uuid

    expect(EventType.new(id: id, name: "Call")).to eq(EventType.new(id: id, name: "Renamed"))
    expect(EventType.new(name: "Call")).not_to eq(EventType.new(name: "Call"))
  end
end
