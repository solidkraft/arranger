require "rails_helper"

RSpec.describe "POST /api/v1/calendars/:calendar_id/events" do
  def post_event(event)
    post "/api/v1/calendars/#{SecureRandom.uuid}/events", params: { event: event }, as: :json
  end

  it "creates the event" do
    event_id = SecureRandom.uuid

    post_event(
      event_id: event_id,
      starts_at: "2026-12-14T07:00:00-03:00",
      invitees: [{ name: "Invitee", email: "email@email.com" }]
    )

    expect(response).to have_http_status(:created)
    expect(json_body.dig("data", "id")).to eq(event_id)
    expect(json_body.dig("data", "attributes")).to eq(
      "starts_at" => "2026-12-14T10:00:00Z",
      "location" => "Location"
    )
  end

  it "ignores attributes it does not know" do
    post_event(
      event_id: SecureRandom.uuid,
      starts_at: "2026-12-14T10:00:00Z",
      invitees: [{ name: "Invitee", email: "email@email.com", admin: true }],
      state: "complete"
    )

    expect(response).to have_http_status(:created)
  end

  it "explains why an event cannot be scheduled" do
    post_event(
      event_id: SecureRandom.uuid,
      starts_at: "next tuesday",
      invitees: [{ name: "Invitee", email: "email@email.com" }]
    )

    expect(response).to have_http_status(422)
    expect(json_body).to eq("errors" => [{ "detail" => "Time is not ISO 8601" }])
  end

  it "rejects an event with missing attributes" do
    post_event(event_id: SecureRandom.uuid)

    expect(response).to have_http_status(422)
    expect(json_body.dig("errors", 0, "detail")).to be_present
  end

  it "requires the event" do
    post "/api/v1/calendars/#{SecureRandom.uuid}/events", params: {}, as: :json

    expect(response).to have_http_status(:bad_request)
  end
end
