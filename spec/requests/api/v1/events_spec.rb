require "rails_helper"

RSpec.describe "POST /api/v1/calendars/:calendar_id/events" do
  let(:calendar) { create_calendar_record }
  let(:invitees) { [{ name: "Invitee", email: "email@email.com" }] }

  def post_event(event = nil, calendar_id: calendar.id, event_type_ids: [], **attributes)
    event ||= attributes
    post "/api/v1/calendars/#{calendar_id}/events",
      params: { event: event, event_type_ids: event_type_ids },
      as: :json
  end

  it "creates the event and stores it" do
    event_id = SecureRandom.uuid
    type = create_event_type_record(calendar, duration: 30)

    post_event(
      { event_id: event_id, starts_at: "2026-12-14T07:00:00-03:00", invitees: invitees },
      event_type_ids: [type.id]
    )

    expect(response).to have_http_status(:created)
    expect(json_body.dig("data", "id")).to eq(event_id)
    expect(json_body.dig("data", "attributes")).to eq(
      "starts_at" => "2026-12-14T10:00:00Z",
      "location" => "Location"
    )
    record = EventRecord.find(event_id)
    expect(record.calendar_id).to eq(calendar.id)
    expect(record.starts_at).to eq(Time.utc(2026, 12, 14, 10, 0))
    expect(record.ends_at).to eq(Time.utc(2026, 12, 14, 10, 30))
    expect(record.what).to eq([{ "circumstance" => "Type", "duration" => 30, "cost" => 40 }])
    expect(record.invitees).to eq([{ "name" => "Invitee", "email" => "email@email.com" }])
  end

  it "ignores attributes it does not know" do
    post_event(
      event_id: SecureRandom.uuid,
      starts_at: "2026-12-14T10:00:00Z",
      invitees: [{ name: "Invitee", email: "email@email.com", admin: true }],
      state: "complete"
    )

    expect(response).to have_http_status(:created)
    expect(EventRecord.last.invitees).to eq([{ "name" => "Invitee", "email" => "email@email.com" }])
  end

  it "rejects a time that another event already takes" do
    type = create_event_type_record(calendar, duration: 30)
    post_event(
      { event_id: SecureRandom.uuid, starts_at: "2026-12-14T10:00:00Z", invitees: invitees },
      event_type_ids: [type.id]
    )

    post_event(
      { event_id: SecureRandom.uuid, starts_at: "2026-12-14T10:15:00Z", invitees: invitees },
      event_type_ids: [type.id]
    )

    expect(response).to have_http_status(422)
    expect(json_body).to eq("errors" => [{ "detail" => "Time is not available" }])
    expect(EventRecord.count).to eq(1)
  end

  it "answers with the same event when it is sent twice" do
    type = create_event_type_record(calendar, duration: 30)
    event = { event_id: SecureRandom.uuid, starts_at: "2026-12-14T10:00:00Z", invitees: invitees }
    post_event(event, event_type_ids: [type.id])

    post_event(event, event_type_ids: [type.id])

    expect(response).to have_http_status(:ok)
    expect(json_body.dig("data", "id")).to eq(event[:event_id])
    expect(EventRecord.count).to eq(1)
  end

  it "rejects an event type the calendar does not offer" do
    other_calendar = create_calendar_record
    foreign_type = create_event_type_record(other_calendar)

    post_event(
      { event_id: SecureRandom.uuid, starts_at: "2026-12-14T10:00:00Z", invitees: invitees },
      event_type_ids: [foreign_type.id]
    )

    expect(response).to have_http_status(422)
    expect(json_body).to eq(
      "errors" => [{ "detail" => "Event type is not offered by this calendar" }]
    )
    expect(EventRecord.count).to eq(0)
  end

  it "explains why an event cannot be scheduled" do
    post_event(event_id: SecureRandom.uuid, starts_at: "next tuesday", invitees: invitees)

    expect(response).to have_http_status(422)
    expect(json_body).to eq("errors" => [{ "detail" => "Time is not ISO 8601" }])
  end

  it "rejects an event with missing attributes" do
    post_event(event_id: SecureRandom.uuid)

    expect(response).to have_http_status(422)
    expect(json_body.dig("errors", 0, "detail")).to be_present
  end

  it "requires the event" do
    post "/api/v1/calendars/#{calendar.id}/events", params: {}, as: :json

    expect(response).to have_http_status(:bad_request)
  end

  it "does not find a calendar that does not exist" do
    post_event(
      { event_id: SecureRandom.uuid, starts_at: "2026-12-14T10:00:00Z", invitees: invitees },
      calendar_id: SecureRandom.uuid
    )

    expect(response).to have_http_status(:not_found)
    expect(json_body).to eq("errors" => [{ "detail" => "Calendar not found" }])
  end
end
